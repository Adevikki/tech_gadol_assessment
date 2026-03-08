import 'package:tech_gadol_assessment/core/constants/app_constants.dart';

/// Validation helper class
class Validators {
  // Private constructor to prevent instantiation
  Validators._();

  /// Validates search query
  static String? validateSearch(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Empty search is allowed
    }

    if (value.length < AppConstants.minSearchLength) {
      return 'Search must be at least ${AppConstants.minSearchLength} character';
    }

    if (value.length > AppConstants.maxSearchLength) {
      return 'Search must not exceed ${AppConstants.maxSearchLength} characters';
    }

    return null;
  }

  /// Validates email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Invalid email format';
    }

    return null;
  }

  /// Checks if URL is valid
  static bool isValidUrl(String? url) {
    if (url == null || url.isEmpty) {
      return false;
    }

    try {
      Uri.parse(url);
      return url.startsWith('http://') || url.startsWith('https://');
    } catch (e) {
      return false;
    }
  }
}
