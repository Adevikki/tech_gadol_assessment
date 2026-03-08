import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide SearchBar;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tech_gadol_assessment/core/theme/app_theme.dart';
import 'package:tech_gadol_assessment/core/utils/extensions.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';
import 'package:tech_gadol_assessment/domain/repositories/product_repository.dart';
import 'package:tech_gadol_assessment/presentation/cubit/categories/categories_cubit.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_detail/product_detail_cubit.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_detail/product_detail_state.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_list/product_list_cubit.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_list/product_list_state.dart';
import 'package:tech_gadol_assessment/presentation/design_system/cards/product_card.dart';
import 'package:tech_gadol_assessment/presentation/design_system/chips/category_chip.dart';
import 'package:tech_gadol_assessment/presentation/design_system/inputs/search_bar.dart';
import 'package:tech_gadol_assessment/presentation/design_system/loaders/skeleton_loader.dart';
import 'package:tech_gadol_assessment/presentation/design_system/states/empty_state_widget.dart';
import 'package:tech_gadol_assessment/presentation/design_system/states/error_state_widget.dart';
import 'package:tech_gadol_assessment/presentation/screens/product_detail_screen.dart';

/// Responsive layout that switches between master-detail and navigation-based layout.
class ResponsiveProductLayout extends StatefulWidget {
  final int? selectedProductIdFromRoute;

  const ResponsiveProductLayout({
    super.key,
    this.selectedProductIdFromRoute,
  });

  @override
  State<ResponsiveProductLayout> createState() => _ResponsiveProductLayoutState();
}

class _ResponsiveProductLayoutState extends State<ResponsiveProductLayout> {
  int? _selectedProductId;

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.selectedProductIdFromRoute;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final listCubit = context.read<ProductListCubit>();
      final categoriesCubit = context.read<CategoriesCubit>();

      if (listCubit.state is ProductListInitial) {
        listCubit.loadProducts();
      }

      if (categoriesCubit.state is CategoriesInitial) {
        categoriesCubit.loadCategories();
      }
    });
  }

  @override
  void didUpdateWidget(covariant ResponsiveProductLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedProductIdFromRoute != widget.selectedProductIdFromRoute) {
      _selectedProductId = widget.selectedProductIdFromRoute;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth >= 768;

        if (!isLargeScreen && widget.selectedProductIdFromRoute != null) {
          return ProductDetailScreen(productId: widget.selectedProductIdFromRoute!);
        }

        if (isLargeScreen) {
          return Scaffold(
            appBar: AppBar(title: const Text('Products'), elevation: 0),
            body: Row(
              children: [
                SizedBox(
                  width: 380,
                  child: _ProductListPane(
                    selectedProductId: _selectedProductId,
                    singleColumn: true,
                    onProductTap: (productId) {
                      setState(() => _selectedProductId = productId);
                      context.go('/products/$productId');
                    },
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(
                  child: _selectedProductId == null
                      ? const _EmptyDetailView()
                      : _ProductDetailMaster(productId: _selectedProductId!),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Products'), elevation: 0),
          body: _ProductListPane(
            selectedProductId: null,
            singleColumn: false,
            onProductTap: (productId) => context.push('/products/$productId'),
          ),
        );
      },
    );
  }
}

class _ProductListPane extends StatefulWidget {
  final ValueChanged<int> onProductTap;
  final int? selectedProductId;
  final bool singleColumn;

  const _ProductListPane({
    required this.onProductTap,
    required this.selectedProductId,
    required this.singleColumn,
  });

  @override
  State<_ProductListPane> createState() => _ProductListPaneState();
}

class _ProductListPaneState extends State<_ProductListPane> {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final state = context.read<ProductListCubit>().state;
    if (state is! ProductListLoaded) {
      return;
    }

    if (!state.hasMoreProducts) {
      return;
    }

    final shouldLoadMore =
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 400;

    if (shouldLoadMore) {
      context.read<ProductListCubit>().loadMoreProducts();
    }
  }

  String? _selectedCategoryFromState(ProductListState state) {
    if (state is ProductListLoaded) {
      return state.selectedCategory;
    }
    if (state is ProductListLoadingMore) {
      return state.selectedCategory;
    }
    return null;
  }

  String? _searchQueryFromState(ProductListState state) {
    if (state is ProductListLoaded) {
      return state.searchQuery;
    }
    if (state is ProductListLoadingMore) {
      return state.searchQuery;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductListCubit, ProductListState>(
      listener: (context, state) {
        final searchQuery = _searchQueryFromState(state) ?? '';
        if (_searchController.text != searchQuery) {
          _searchController.text = searchQuery;
        }
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.md),
            child: SearchBar(
              controller: _searchController,
              onSearch: (query) {
                context.read<ProductListCubit>().searchProducts(query);
              },
              onClear: () {
                context.read<ProductListCubit>().searchProducts('');
              },
            ),
          ),
          BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, categoryState) {
              if (categoryState is! CategoriesLoaded) {
                return const SizedBox.shrink();
              }

              final selectedCategory = _selectedCategoryFromState(
                context.read<ProductListCubit>().state,
              );

              return SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.md),
                  children: [
                    CategoryChip(
                      label: 'All',
                      isSelected: selectedCategory == null,
                      onSelected: () {
                        context.read<ProductListCubit>().filterByCategory(null);
                      },
                    ),
                    ...categoryState.categories.map(
                      (category) => CategoryChip(
                        label: category,
                        isSelected: selectedCategory == category,
                        onSelected: () {
                          context.read<ProductListCubit>().filterByCategory(category);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppTheme.md),
          Expanded(
            child: BlocBuilder<ProductListCubit, ProductListState>(
              builder: (context, state) {
                if (state is ProductListLoading) {
                  return _buildLoadingList();
                }

                if (state is ProductListError) {
                  return ErrorStateWidget(
                    message: state.failure.message,
                    onRetry: () => context.read<ProductListCubit>().retry(),
                  );
                }

                if (state is ProductListEmpty) {
                  return EmptyStateWidget(
                    message: 'No Products Found',
                    subMessage: state.message,
                    onAction: () => context.read<ProductListCubit>().clearFilters(),
                  );
                }

                if (state is ProductListLoadingMore) {
                  return _buildProductsGrid(
                    products: state.previousProducts,
                    hasBottomLoader: true,
                  );
                }

                if (state is ProductListLoaded) {
                  return _buildProductsGrid(
                    products: state.products,
                    hasBottomLoader: state.hasMoreProducts,
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingList() {
    if (widget.singleColumn) {
      return ListView.builder(
        padding: const EdgeInsets.all(AppTheme.md),
        itemCount: 6,
        itemBuilder: (context, index) => const Padding(
          padding: EdgeInsets.only(bottom: AppTheme.md),
          child: ProductCardSkeleton(),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(AppTheme.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppTheme.md,
        crossAxisSpacing: AppTheme.md,
        childAspectRatio: 0.7,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => const ProductCardSkeleton(),
    );
  }

  Widget _buildProductsGrid({
    required List<Product> products,
    required bool hasBottomLoader,
  }) {
    final crossAxisCount = widget.singleColumn ? 1 : 2;

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppTheme.md),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: AppTheme.md,
        crossAxisSpacing: AppTheme.md,
        childAspectRatio: 0.7,
      ),
      itemCount: products.length + (hasBottomLoader ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == products.length) {
          return const Center(child: CircularProgressIndicator());
        }

        final product = products[index];
        final isSelected = widget.selectedProductId == product.id;

        return Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: ProductCard(
            product: product,
            onTap: () => widget.onProductTap(product.id),
          ),
        );
      },
    );
  }
}

class _ProductDetailMaster extends StatelessWidget {
  final int productId;

  const _ProductDetailMaster({required this.productId});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<ProductRepository>();
    return BlocProvider(
      create: (_) => ProductDetailCubit(repository: repository)..loadProductDetail(productId),
      child: _ProductDetailPanel(productId: productId),
    );
  }
}

class _ProductDetailPanel extends StatelessWidget {
  final int productId;

  const _ProductDetailPanel({required this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        if (state is ProductDetailLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ProductDetailError) {
          return ErrorStateWidget(
            message: state.failure.message,
            onRetry: () => context.read<ProductDetailCubit>().retry(productId),
          );
        }

        if (state is ProductDetailLoaded) {
          final product = state.product;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: product.images.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 300,
                        margin: const EdgeInsets.only(right: AppTheme.md),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          color: Colors.grey[200],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          child: CachedNetworkImage(
                            imageUrl: product.images[index],
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const SkeletonLoader(),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppTheme.lg),
                Text(
                  product.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppTheme.sm),
                Text(
                  'by ${product.brand}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppTheme.lg),
                Row(
                  children: [
                    Text(
                      product.hasValidPrice ? product.finalPrice.toPrice() : 'Price unavailable',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    if (product.hasValidPrice && product.discountPercentage > 0) ...[
                      const SizedBox(width: AppTheme.md),
                      Text(
                        product.price.toPrice(),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                        const SizedBox(width: AppTheme.xs),
                        Text(
                          product.rating.toRating(),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.lg),
                Text(
                  product.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _EmptyDetailView extends StatelessWidget {
  const _EmptyDetailView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Select a product to view details',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
