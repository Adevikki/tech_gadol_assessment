/// Application-wide constants
class AppConstants {
  // API Constants
  static const String baseUrl = 'https://dummyjson.com';
  static const String productsEndpoint = '/products';
  static const String categoriesEndpoint = '/products/categories';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Pagination
  static const int pageLimit = 20;
  static const int initialSkip = 0;

  // Debounce
  static const Duration searchDebounce = Duration(milliseconds: 500);

  // Images
  static const String placeholderImage = 'assets/images/placeholder.png';

  // Validation
  static const int minSearchLength = 1;
  static const int maxSearchLength = 100;
}
