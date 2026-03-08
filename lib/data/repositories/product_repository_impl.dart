import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tech_gadol_assessment/core/errors/failures.dart';
import 'package:tech_gadol_assessment/core/utils/logger.dart';
import 'package:tech_gadol_assessment/data/datasources/api_service.dart';
import 'package:tech_gadol_assessment/data/models/product_model.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';
import 'package:tech_gadol_assessment/domain/repositories/product_repository.dart';

/// Implementation of ProductRepository
class ProductRepositoryImpl implements ProductRepository {
  final ApiService apiService;

  ProductRepositoryImpl({required this.apiService});

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    required int limit,
    required int skip,
  }) async {
    try {
      final response = await apiService.getProducts(limit: limit, skip: skip);
      final products = response.products.map(_mapProductModelToEntity).toList();
      return Right(products);
    } on DioException catch (e) {
      return Left(_mapDioExceptionToFailure(e));
    } catch (e) {
      AppLogger.error('Error fetching products', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    try {
      final response = await apiService.searchProducts(
        query: query,
        limit: limit,
        skip: skip,
      );
      final products = response.products.map(_mapProductModelToEntity).toList();
      return Right(products);
    } on DioException catch (e) {
      return Left(_mapDioExceptionToFailure(e));
    } catch (e) {
      AppLogger.error('Error searching products', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    try {
      final categories = await apiService.getCategories();
      return Right(categories);
    } on DioException catch (e) {
      return Left(_mapDioExceptionToFailure(e));
    } catch (e) {
      AppLogger.error('Error fetching categories', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getProductsByCategory({
    required String category,
    required int limit,
    required int skip,
  }) async {
    try {
      final response = await apiService.getProductsByCategory(
        category: category,
        limit: limit,
        skip: skip,
      );
      final products = response.products.map(_mapProductModelToEntity).toList();
      return Right(products);
    } on DioException catch (e) {
      return Left(_mapDioExceptionToFailure(e));
    } catch (e) {
      AppLogger.error('Error fetching products by category', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(int id) async {
    try {
      final productModel = await apiService.getProductById(id);
      final product = _mapProductModelToEntity(productModel);
      return Right(product);
    } on DioException catch (e) {
      return Left(_mapDioExceptionToFailure(e));
    } catch (e) {
      AppLogger.error('Error fetching product by id', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getTotalProductCount() async {
    try {
      final response = await apiService.getProducts(limit: 1, skip: 0);
      return Right(response.total);
    } on DioException catch (e) {
      return Left(_mapDioExceptionToFailure(e));
    } catch (e) {
      AppLogger.error('Error fetching total product count', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Map DioException to Failure
  Failure _mapDioExceptionToFailure(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return ServerFailure('Connection timeout. Please try again.');
      case DioExceptionType.badResponse:
        if (exception.response?.statusCode == 404) {
          return NotFoundFailure('Resource not found');
        }
        return ServerFailure('Server error: ${exception.response?.statusCode}');
      case DioExceptionType.cancel:
        return UnknownFailure('Request was cancelled');
      case DioExceptionType.unknown:
        return NetworkFailure('Network error. Please check your connection.');
      default:
        return UnknownFailure('Unknown error occurred: ${exception.message}');
    }
  }

  /// Convert ProductModel to Product entity
  Product _mapProductModelToEntity(ProductModel model) {
    return Product(
      id: model.id,
      title: model.title,
      description: model.description,
      price: model.price,
      discountPercentage: model.discountPercentage,
      rating: model.rating,
      stock: model.stock,
      brand: model.brand,
      category: model.category,
      thumbnail: model.thumbnail,
      images: model.images,
    );
  }
}
