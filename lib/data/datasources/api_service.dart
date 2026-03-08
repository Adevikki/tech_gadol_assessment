import 'package:dio/dio.dart';
import 'package:tech_gadol_assessment/core/constants/app_constants.dart';
import 'package:tech_gadol_assessment/core/utils/logger.dart';
import '../models/product_model.dart';
import '../models/products_response_model.dart';

/// API service for DummyJSON API
class ApiService {
  final Dio _dio;

  ApiService({Dio? dio}) : _dio = dio ?? _createDio();

  /// Create and configure Dio instance
  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.apiTimeout,
        receiveTimeout: AppConstants.apiTimeout,
        contentType: 'application/json',
      ),
    );

    // Add interceptors
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          AppLogger.debug('API Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          AppLogger.debug(
            'API Response: ${response.statusCode} ${response.realUri}',
          );
          return handler.next(response);
        },
        onError: (error, handler) {
          AppLogger.error(
            'API Error: ${error.message}',
            error.error,
            error.stackTrace,
          );
          return handler.next(error);
        },
      ),
    );

    return dio;
  }

  /// Get products with pagination
  /// [limit] - Number of products to fetch (default 20)
  /// [skip] - Number of products to skip (default 0)
  Future<ProductsResponseModel> getProducts({
    int limit = AppConstants.pageLimit,
    int skip = AppConstants.initialSkip,
  }) async {
    try {
      final response = await _dio.get(
        AppConstants.productsEndpoint,
        queryParameters: {'limit': limit, 'skip': skip},
      );

      return ProductsResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  /// Search products by query
  /// [query] - Search query
  /// [limit] - Number of products to fetch (default 20)
  /// [skip] - Number of products to skip (default 0)
  Future<ProductsResponseModel> searchProducts({
    required String query,
    int limit = AppConstants.pageLimit,
    int skip = AppConstants.initialSkip,
  }) async {
    try {
      final response = await _dio.get(
        '${AppConstants.productsEndpoint}/search',
        queryParameters: {'q': query, 'limit': limit, 'skip': skip},
      );

      return ProductsResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  /// Get all product categories
  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get('${AppConstants.productsEndpoint}/categories');
      return _parseCategories(response.data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode ?? 0;
      if (statusCode == 400 || statusCode == 404) {
        AppLogger.warning(
          'Primary categories endpoint failed with status=$statusCode. Trying fallback endpoint.',
        );
        final fallback = await _dio.get('${AppConstants.productsEndpoint}/category-list');
        return _parseCategories(fallback.data);
      }
      _handleDioException(e);
      rethrow;
    }
  }

  List<String> _parseCategories(dynamic data) {
    if (data is List) {
      if (data.isEmpty) {
        return [];
      }

      if (data.first is String) {
        return List<String>.from(data);
      }

      if (data.first is Map<String, dynamic>) {
        return data
            .whereType<Map<String, dynamic>>()
            .map((item) => item['slug']?.toString() ?? item['name']?.toString() ?? '')
            .where((item) => item.isNotEmpty)
            .toList();
      }
    }

    if (data is Map<String, dynamic> && data['categories'] is List) {
      return List<String>.from(data['categories'] as List);
    }

    throw Exception('Unexpected response format for categories: $data');
  }

  /// Get products by category
  /// [category] - Product category
  /// [limit] - Number of products to fetch (default 20)
  /// [skip] - Number of products to skip (default 0)
  Future<ProductsResponseModel> getProductsByCategory({
    required String category,
    int limit = AppConstants.pageLimit,
    int skip = AppConstants.initialSkip,
  }) async {
    try {
      final response = await _dio.get(
        '${AppConstants.productsEndpoint}/category/$category',
        queryParameters: {'limit': limit, 'skip': skip},
      );

      return ProductsResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  /// Get product by ID
  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _dio.get('${AppConstants.productsEndpoint}/$id');

      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  /// Handle DioException and log error details
  void _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        AppLogger.error('Connection timeout', e.error, e.stackTrace);
        break;
      case DioExceptionType.receiveTimeout:
        AppLogger.error('Receive timeout', e.error, e.stackTrace);
        break;
      case DioExceptionType.badResponse:
        AppLogger.error(
          'Bad response: ${e.response?.statusCode}',
          e.error,
          e.stackTrace,
        );
        break;
      case DioExceptionType.cancel:
        AppLogger.error('Request cancelled', e.error, e.stackTrace);
        break;
      default:
        AppLogger.error('API Error: ${e.message}', e.error, e.stackTrace);
    }
  }
}
