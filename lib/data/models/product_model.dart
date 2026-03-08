import 'package:equatable/equatable.dart';
import 'package:tech_gadol_assessment/core/utils/logger.dart';
import 'package:tech_gadol_assessment/core/utils/validators.dart';

/// Product model for API responses
class ProductModel extends Equatable {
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

  const ProductModel({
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

  /// Factory constructor to create ProductModel from JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int? ?? 0;
    final rawPrice = (json['price'] as num?)?.toDouble();
    final validatedPrice = _validatePrice(rawPrice, id);
    final validatedThumbnail = _validateImageUrl(
      value: json['thumbnail'] as String?,
      productId: id,
      fieldName: 'thumbnail',
    );
    final validatedImages = _validateImageList(
      json['images'] as List<dynamic>?,
      productId: id,
    );

    return ProductModel(
      id: id,
      title: json['title'] as String? ?? 'Unknown Product',
      description: json['description'] as String? ?? '',
      price: validatedPrice,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] as int? ?? 0,
      brand: json['brand'] as String? ?? 'Unknown Brand',
      category: json['category'] as String? ?? 'Unknown Category',
      thumbnail: validatedThumbnail,
      images: validatedImages,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'discountPercentage': discountPercentage,
    'rating': rating,
    'stock': stock,
    'brand': brand,
    'category': category,
    'thumbnail': thumbnail,
    'images': images,
  };

  /// Calculate final price after discount
  double get finalPrice {
    if (!hasValidPrice) {
      return price;
    }
    return price - (price * discountPercentage / 100);
  }

  /// Get discounted amount
  double get discountAmount {
    return price * discountPercentage / 100;
  }

  /// Check if in stock
  bool get isInStock => stock > 0;

  /// Check if price can be displayed safely.
  bool get hasValidPrice => price >= 0;

  static double _validatePrice(double? price, int productId) {
    if (price == null || price < 0) {
      AppLogger.error(
        'Invalid price detected for product id=$productId. Value="$price".',
      );
      return -1;
    }
    return price;
  }

  static String _validateImageUrl({
    required String? value,
    required int productId,
    required String fieldName,
  }) {
    if (Validators.isValidUrl(value)) {
      return value!;
    }
    AppLogger.warning(
      'Invalid image URL for product id=$productId field=$fieldName. Falling back to placeholder.',
    );
    return '';
  }

  static List<String> _validateImageList(List<dynamic>? rawImages, {required int productId}) {
    if (rawImages == null) {
      AppLogger.warning(
        'Missing images list for product id=$productId. Falling back to empty list.',
      );
      return const [];
    }

    return rawImages
        .whereType<String>()
        .where((url) {
          final isValid = Validators.isValidUrl(url);
          if (!isValid) {
            AppLogger.warning(
              'Invalid image URL in images list for product id=$productId. URL="$url".',
            );
          }
          return isValid;
        })
        .toList();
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
