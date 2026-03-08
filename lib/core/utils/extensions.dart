import 'package:flutter/material.dart';

/// Extension methods for common types
extension PriceExtension on double {
  /// Format price as currency
  String toPrice() {
    if (this < 0) {
      return 'Price unavailable';
    }
    return '\$${toStringAsFixed(2)}';
  }

  /// Format with discount
  String priceWithDiscount(int discountPercent) {
    final discount = this * (discountPercent / 100);
    final finalPrice = this - discount;
    return finalPrice.toPrice();
  }

  /// Calculate discount amount
  double discountAmount(int discountPercent) {
    return this * (discountPercent / 100);
  }
}

extension DoubleExtension on double {
  /// Convert to rating display (0.0 - 5.0)
  String toRating() => toStringAsFixed(1);

  /// Check if valid rating
  bool isValidRating() => this >= 0.0 && this <= 5.0;
}

extension IntExtension on int {
  /// Format as percentage
  String toPercentage() => '$this%';

  /// Format as stock status
  String toStockStatus() {
    if (this <= 0) return 'Out of Stock';
    if (this <= 5) return 'Limited Stock';
    return 'In Stock';
  }
}

extension StringExtension on String {
  /// Capitalize first letter
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Check if valid URL
  bool isValidUrl() {
    try {
      Uri.parse(this);
      return startsWith('http://') || startsWith('https://');
    } catch (e) {
      return false;
    }
  }

  /// Truncate string to max length
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

extension ListExtension<T> on List<T> {
  /// Get item at index or null
  T? getOrNull(int index) {
    try {
      return this[index];
    } catch (e) {
      return null;
    }
  }

  /// Check if list is not empty
  bool get isNotEmpty => length > 0;
}

extension ContextExtension on BuildContext {
  /// Get screen size
  Size get screenSize => MediaQuery.of(this).size;

  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Get padding
  EdgeInsets get viewPadding => MediaQuery.of(this).viewPadding;

  /// Get if is dark mode
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Get if screen is portrait
  bool get isPortrait =>
      MediaQuery.of(this).orientation == Orientation.portrait;

  /// Get if screen is landscape
  bool get isLandscape =>
      MediaQuery.of(this).orientation == Orientation.landscape;

  /// Get if screen width is large (tablet)
  bool get isLargeScreen => screenWidth >= 768;

  /// Get if screen width is small (phone)
  bool get isSmallScreen => screenWidth < 768;

  /// Pop screen
  void pop<T>([T? result]) => Navigator.of(this).pop<T>(result);

  /// Show snackbar
  void showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    ScaffoldMessenger.of(
      this,
    ).showSnackBar(SnackBar(content: Text(message), duration: duration));
  }
}

extension DurationExtension on Duration {
  /// Format duration as readable string
  String toReadableString() {
    final minutes = inMinutes;
    final seconds = inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
