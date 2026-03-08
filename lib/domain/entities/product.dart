import 'package:equatable/equatable.dart';

/// Product entity for business logic
class Product extends Equatable {
  final int id;
  final String title;
  final String description;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String category;
  final String thumbnail;
  final List<String> images;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.category,
    required this.thumbnail,
    required this.images,
  });

  /// Calculate final price after discount
  double get finalPrice {
    if (!hasValidPrice) {
      return price;
    }
    return price - (price * discountPercentage / 100);
  }

  /// Get discounted amount
  double get discountAmount => price * discountPercentage / 100;

  /// Check if price can be displayed safely.
  bool get hasValidPrice => price >= 0;

  /// Check if in stock
  bool get isInStock => stock > 0;

  /// Get stock status
  String get stockStatus {
    if (!isInStock) return 'Out of Stock';
    if (stock <= 5) return 'Limited Stock';
    return 'In Stock';
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    price,
    discountPercentage,
    rating,
    stock,
    brand,
    category,
    thumbnail,
    images,
  ];
}
