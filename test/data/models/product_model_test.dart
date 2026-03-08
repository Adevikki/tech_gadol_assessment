import 'package:flutter_test/flutter_test.dart';
import 'package:tech_gadol_assessment/data/models/product_model.dart';

void main() {
  group('ProductModel', () {
    test('ProductModel.fromJson should parse JSON correctly', () {
      final json = {
        'id': 1,
        'title': 'Test Product',
        'description': 'Test Description',
        'price': 99.99,
        'discountPercentage': 10,
        'rating': 4.5,
        'stock': 50,
        'brand': 'Test Brand',
        'category': 'test-category',
        'thumbnail': 'https://example.com/thumbnail.jpg',
        'images': [
          'https://example.com/img1.jpg',
          'https://example.com/img2.jpg',
        ],
      };

      final product = ProductModel.fromJson(json);

      expect(product.id, 1);
      expect(product.title, 'Test Product');
      expect(product.description, 'Test Description');
      expect(product.price, 99.99);
      expect(product.discountPercentage, 10.0);
      expect(product.rating, 4.5);
      expect(product.stock, 50);
      expect(product.brand, 'Test Brand');
      expect(product.category, 'test-category');
      expect(product.thumbnail, 'https://example.com/thumbnail.jpg');
      expect(product.images.length, 2);
    });

    test('ProductModel should calculate finalPrice correctly', () {
      final product = ProductModel(
        id: 1,
        title: 'Test',
        description: 'Test',
        price: 100.0,
        discountPercentage: 10.0,
        rating: 4.5,
        stock: 50,
        brand: 'Brand',
        category: 'Category',
        thumbnail: 'https://example.com/thumb.jpg',
        images: [],
      );

      expect(product.finalPrice, 90.0);
    });

    test('ProductModel should calculate discountAmount correctly', () {
      final product = ProductModel(
        id: 1,
        title: 'Test',
        description: 'Test',
        price: 100.0,
        discountPercentage: 20.0,
        rating: 4.5,
        stock: 50,
        brand: 'Brand',
        category: 'Category',
        thumbnail: 'https://example.com/thumb.jpg',
        images: [],
      );

      expect(product.discountAmount, 20.0);
    });

    test('ProductModel should check isInStock correctly', () {
      final inStockProduct = ProductModel(
        id: 1,
        title: 'Test',
        description: 'Test',
        price: 100.0,
        discountPercentage: 0.0,
        rating: 4.5,
        stock: 50,
        brand: 'Brand',
        category: 'Category',
        thumbnail: 'https://example.com/thumb.jpg',
        images: [],
      );

      final outOfStockProduct = ProductModel(
        id: 1,
        title: 'Test',
        description: 'Test',
        price: 100.0,
        discountPercentage: 0.0,
        rating: 4.5,
        stock: 0,
        brand: 'Brand',
        category: 'Category',
        thumbnail: 'https://example.com/thumb.jpg',
        images: [],
      );

      expect(inStockProduct.isInStock, true);
      expect(outOfStockProduct.isInStock, false);
    });

    test('ProductModel should handle missing/null values gracefully', () {
      final json = {
        'id': 1,
        // Missing other fields
      };

      final product = ProductModel.fromJson(json);

      expect(product.title, 'Unknown Product');
      expect(product.brand, 'Unknown Brand');
      expect(product.price, -1.0);
      expect(product.hasValidPrice, false);
      expect(product.images.length, 0);
    });

    test('ProductModel should support equality comparison', () {
      final product1 = ProductModel(
        id: 1,
        title: 'Test',
        description: 'Test',
        price: 100.0,
        discountPercentage: 0.0,
        rating: 4.5,
        stock: 50,
        brand: 'Brand',
        category: 'Category',
        thumbnail: 'https://example.com/thumb.jpg',
        images: [],
      );

      final product2 = ProductModel(
        id: 1,
        title: 'Test',
        description: 'Test',
        price: 100.0,
        discountPercentage: 0.0,
        rating: 4.5,
        stock: 50,
        brand: 'Brand',
        category: 'Category',
        thumbnail: 'https://example.com/thumb.jpg',
        images: [],
      );

      expect(product1, product2);
    });

    test('ProductModel.toJson should convert to JSON correctly', () {
      final product = ProductModel(
        id: 1,
        title: 'Test',
        description: 'Test Desc',
        price: 99.99,
        discountPercentage: 10.0,
        rating: 4.5,
        stock: 50,
        brand: 'Brand',
        category: 'Category',
        thumbnail: 'https://example.com/thumb.jpg',
        images: ['https://example.com/img.jpg'],
      );

      final json = product.toJson();

      expect(json['id'], 1);
      expect(json['title'], 'Test');
      expect(json['price'], 99.99);
      expect(json['discountPercentage'], 10.0);
    });
  });
}
