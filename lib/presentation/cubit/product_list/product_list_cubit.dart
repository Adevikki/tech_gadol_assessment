import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_gadol_assessment/core/constants/app_constants.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';
import 'package:tech_gadol_assessment/domain/repositories/product_repository.dart';
import 'product_list_state.dart';

/// Cubit for managing product list state
class ProductListCubit extends Cubit<ProductListState> {
  final ProductRepository repository;

  ProductListCubit({required this.repository}) : super(const ProductListInitial());

  List<String> _categories = [];

  Future<void> loadProducts() async {
    await _loadFilteredProducts(
      query: '',
      category: null,
      isInitialLoad: true,
    );
  }

  Future<void> loadMoreProducts() async {
    final currentState = state;
    if (currentState is! ProductListLoaded || !currentState.hasMoreProducts) {
      return;
    }

    emit(
      ProductListLoadingMore(
        currentState.products,
        categories: currentState.categories,
        searchQuery: currentState.searchQuery,
        selectedCategory: currentState.selectedCategory,
      ),
    );

    final page = await _fetchProductsPage(
      skip: currentState.currentSkip,
      query: currentState.searchQuery ?? '',
      category: currentState.selectedCategory,
    );

    page.fold(
      (failure) => emit(ProductListError(failure)),
      (productsPage) {
        final combinedProducts = [...currentState.products, ...productsPage.products];

        emit(
          ProductListLoaded(
            products: combinedProducts,
            categories: _categories,
            hasMoreProducts: productsPage.hasMoreProducts,
            currentSkip: currentState.currentSkip + AppConstants.pageLimit,
            searchQuery: currentState.searchQuery,
            selectedCategory: currentState.selectedCategory,
          ),
        );
      },
    );
  }

  Future<void> searchProducts(String query) async {
    final trimmedQuery = query.trim();
    final selectedCategory = _selectedCategoryFromState();

    await _loadFilteredProducts(
      query: trimmedQuery,
      category: selectedCategory,
      isInitialLoad: true,
    );
  }

  Future<void> filterByCategory(String? category) async {
    final currentQuery = _searchQueryFromState();

    await _loadFilteredProducts(
      query: currentQuery,
      category: category,
      isInitialLoad: true,
    );
  }

  Future<void> clearFilters() async {
    await loadProducts();
  }

  Future<void> retry() async {
    final query = _searchQueryFromState();
    final category = _selectedCategoryFromState();

    await _loadFilteredProducts(
      query: query,
      category: category,
      isInitialLoad: true,
    );
  }

  Future<void> loadCategories() async {
    await _loadCategories();
    final currentState = state;
    if (currentState is ProductListLoaded) {
      emit(currentState.copyWith(categories: _categories));
    }
  }

  Future<void> _loadFilteredProducts({
    required String query,
    required String? category,
    required bool isInitialLoad,
  }) async {
    if (isInitialLoad) {
      emit(const ProductListLoading());
    }

    if (_categories.isEmpty) {
      await _loadCategories();
    }

    final page = await _fetchProductsPage(
      skip: AppConstants.initialSkip,
      query: query,
      category: category,
    );

    page.fold(
      (failure) => emit(ProductListError(failure)),
      (productsPage) {
        if (productsPage.products.isEmpty) {
          final hasQuery = query.isNotEmpty;
          final hasCategory = category != null && category.isNotEmpty;

          final message = hasQuery && hasCategory
              ? 'No products found for "$query" in $category'
              : hasQuery
              ? 'No products found for "$query"'
              : hasCategory
              ? 'No products found in $category'
              : 'No products found';

          emit(ProductListEmpty(message: message));
          return;
        }

        emit(
          ProductListLoaded(
            products: productsPage.products,
            categories: _categories,
            hasMoreProducts: productsPage.hasMoreProducts,
            currentSkip: AppConstants.pageLimit,
            searchQuery: query.isEmpty ? null : query,
            selectedCategory: category,
          ),
        );
      },
    );
  }

  Future<void> _loadCategories() async {
    final result = await repository.getCategories();
    result.fold(
      (_) {},
      (categories) => _categories = categories,
    );
  }

  Future<_PageResult> _fetchProductsPage({
    required int skip,
    required String query,
    required String? category,
  }) async {
    final hasQuery = query.isNotEmpty;
    final hasCategory = category != null && category.isNotEmpty;

    if (hasCategory) {
      final result = await repository.getProductsByCategory(
        category: category,
        limit: AppConstants.pageLimit,
        skip: skip,
      );

      return result.fold(
        _PageResult.failure,
        (products) {
          final filtered = hasQuery
              ? products.where((product) => _matchesQuery(product, query)).toList()
              : products;
          return _PageResult.success(
            products: filtered,
            hasMoreProducts: products.length >= AppConstants.pageLimit,
          );
        },
      );
    }

    if (hasQuery) {
      final result = await repository.searchProducts(
        query: query,
        limit: AppConstants.pageLimit,
        skip: skip,
      );

      return result.fold(
        _PageResult.failure,
        (products) => _PageResult.success(
          products: products,
          hasMoreProducts: products.length >= AppConstants.pageLimit,
        ),
      );
    }

    final result = await repository.getProducts(
      limit: AppConstants.pageLimit,
      skip: skip,
    );

    return result.fold(
      _PageResult.failure,
      (products) => _PageResult.success(
        products: products,
        hasMoreProducts: products.length >= AppConstants.pageLimit,
      ),
    );
  }

  bool _matchesQuery(Product product, String query) {
    final normalizedQuery = query.toLowerCase();
    return product.title.toLowerCase().contains(normalizedQuery) ||
        product.description.toLowerCase().contains(normalizedQuery);
  }

  String _searchQueryFromState() {
    final currentState = state;
    if (currentState is ProductListLoaded) {
      return currentState.searchQuery ?? '';
    }
    if (currentState is ProductListLoadingMore) {
      return currentState.searchQuery ?? '';
    }
    return '';
  }

  String? _selectedCategoryFromState() {
    final currentState = state;
    if (currentState is ProductListLoaded) {
      return currentState.selectedCategory;
    }
    if (currentState is ProductListLoadingMore) {
      return currentState.selectedCategory;
    }
    return null;
  }
}

class _PageResult {
  final List<Product> products;
  final bool hasMoreProducts;
  final Object? failure;

  const _PageResult._({
    required this.products,
    required this.hasMoreProducts,
    this.failure,
  });

  factory _PageResult.success({
    required List<Product> products,
    required bool hasMoreProducts,
  }) {
    return _PageResult._(
      products: products,
      hasMoreProducts: hasMoreProducts,
    );
  }

  factory _PageResult.failure(Object failure) {
    return _PageResult._(
      products: const [],
      hasMoreProducts: false,
      failure: failure,
    );
  }

  void fold(
    void Function(dynamic failure) onFailure,
    void Function(_PageResult value) onSuccess,
  ) {
    if (failure != null) {
      onFailure(failure);
      return;
    }
    onSuccess(this);
  }
}
