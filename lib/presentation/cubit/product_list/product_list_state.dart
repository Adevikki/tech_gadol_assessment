import 'package:equatable/equatable.dart';
import 'package:tech_gadol_assessment/core/errors/failures.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';

/// Base state for ProductListCubit
abstract class ProductListState extends Equatable {
  const ProductListState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ProductListInitial extends ProductListState {
  const ProductListInitial();
}

/// Loading state
class ProductListLoading extends ProductListState {
  const ProductListLoading();
}

/// Loading more products (pagination)
class ProductListLoadingMore extends ProductListState {
  final List<Product> previousProducts;
  final List<String> categories;
  final String? searchQuery;
  final String? selectedCategory;

  const ProductListLoadingMore(
    this.previousProducts, {
    this.categories = const [],
    this.searchQuery,
    this.selectedCategory,
  });

  @override
  List<Object?> get props => [
    previousProducts,
    categories,
    searchQuery,
    selectedCategory,
  ];
}

/// Loaded state with products
class ProductListLoaded extends ProductListState {
  final List<Product> products;
  final List<String> categories;
  final bool hasMoreProducts;
  final int currentSkip;
  final String? searchQuery;
  final String? selectedCategory;
  final bool isLoadingMore;

  const ProductListLoaded({
    required this.products,
    required this.categories,
    required this.hasMoreProducts,
    required this.currentSkip,
    this.searchQuery,
    this.selectedCategory,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [
    products,
    categories,
    hasMoreProducts,
    currentSkip,
    searchQuery,
    selectedCategory,
    isLoadingMore,
  ];

  /// Create a copy with updated fields
  ProductListLoaded copyWith({
    List<Product>? products,
    List<String>? categories,
    bool? hasMoreProducts,
    int? currentSkip,
    String? searchQuery,
    String? selectedCategory,
    bool? isLoadingMore,
  }) {
    return ProductListLoaded(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      hasMoreProducts: hasMoreProducts ?? this.hasMoreProducts,
      currentSkip: currentSkip ?? this.currentSkip,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// Empty state
class ProductListEmpty extends ProductListState {
  final String message;

  const ProductListEmpty({this.message = 'No products found'});

  @override
  List<Object?> get props => [message];
}

/// Error state
class ProductListError extends ProductListState {
  final Failure failure;

  const ProductListError(this.failure);

  @override
  List<Object?> get props => [failure];
}
