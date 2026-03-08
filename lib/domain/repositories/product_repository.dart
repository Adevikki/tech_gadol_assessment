import 'package:tech_gadol_assessment/core/errors/failures.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';
import 'package:dartz/dartz.dart';

/// Abstract repository for product operations
abstract class ProductRepository {
  /// Get products with pagination
  /// [limit] - Number of products to fetch
  /// [skip] - Number of products to skip
  /// Returns `Either<Failure, List<Product>>`
  Future<Either<Failure, List<Product>>> getProducts({
    required int limit,
    required int skip,
  });

  /// Search products by query
  /// [query] - Search query
  /// [limit] - Number of products to fetch
  /// [skip] - Number of products to skip
  Future<Either<Failure, List<Product>>> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  /// Get all product categories
  Future<Either<Failure, List<String>>> getCategories();

  /// Get products by category
  /// [category] - Product category name
  /// [limit] - Number of products to fetch
  /// [skip] - Number of products to skip
  Future<Either<Failure, List<Product>>> getProductsByCategory({
    required String category,
    required int limit,
    required int skip,
  });

  /// Get single product by ID
  /// [id] - Product ID
  Future<Either<Failure, Product>> getProductById(int id);

  /// Get total product count
  Future<Either<Failure, int>> getTotalProductCount();
}
