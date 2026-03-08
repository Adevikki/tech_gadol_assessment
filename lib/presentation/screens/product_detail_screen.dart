import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_gadol_assessment/core/theme/app_theme.dart';
import 'package:tech_gadol_assessment/core/utils/extensions.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_detail/product_detail_cubit.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_detail/product_detail_state.dart';
import 'package:tech_gadol_assessment/presentation/design_system/loaders/skeleton_loader.dart';
import 'package:tech_gadol_assessment/presentation/design_system/states/error_state_widget.dart';

/// Product detail screen
class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late ScrollController _imageScrollController;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _imageScrollController = ScrollController();
    context.read<ProductDetailCubit>().loadProductDetail(widget.productId);
  }

  @override
  void dispose() {
    _imageScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        if (state is ProductDetailLoading) {
          return _buildLoadingView();
        }

        if (state is ProductDetailError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product Details')),
            body: ErrorStateWidget(
              message: state.failure.message,
              onRetry: () {
                context.read<ProductDetailCubit>().retry(widget.productId);
              },
            ),
          );
        }

        if (state is ProductDetailLoaded) {
          return _buildDetailView(state.product);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildLoadingView() {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonLoader(height: 300),
            const SizedBox(height: AppTheme.lg),
            const SkeletonLoader(height: 24, width: 200),
            const SizedBox(height: AppTheme.md),
            const SkeletonLoader(height: 16, width: 150),
            const SizedBox(height: AppTheme.md),
            const SkeletonLoader(height: 100),
            const SizedBox(height: AppTheme.lg),
            const SkeletonLoader(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailView(Product product) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details'), elevation: 0),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Gallery
            if (product.images.isNotEmpty)
              _buildImageGallery(product)
            else
              Container(
                width: double.infinity,
                height: 300,
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image_outlined, size: 64),
              ),
            // Product Info
            Padding(
              padding: const EdgeInsets.all(AppTheme.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    product.title,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppTheme.md),
                  // Brand
                  Text(
                    'Brand: ${product.brand}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppTheme.md),
                  // Rating and Stock
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 24,
                          ),
                          const SizedBox(width: AppTheme.sm),
                          Text(
                            '${product.rating.toRating()} (${product.stock} in stock)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.md,
                          vertical: AppTheme.sm,
                        ),
                        decoration: BoxDecoration(
                          color: product.isInStock
                              ? AppTheme.success
                              : AppTheme.error,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMd,
                          ),
                        ),
                        child: Text(
                          product.stockStatus,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.lg),
                  // Price section
                  _buildPriceSection(product),
                  const SizedBox(height: AppTheme.lg),
                  // Description
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.md),
                  Text(
                    product.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppTheme.lg),
                  // Category
                  Row(
                    children: [
                      const Icon(Icons.category, color: AppTheme.primary),
                      const SizedBox(width: AppTheme.md),
                      Text(
                        'Category: ${product.category}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.xl),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Added to cart!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text('Add to Cart'),
                        ),
                      ),
                      const SizedBox(width: AppTheme.md),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Added to favorites!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: const Icon(Icons.favorite_outline),
                          label: const Text('Favorite'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery(Product product) {
    return Column(
      children: [
        SizedBox(
          height: 300,
          child: CachedNetworkImage(
            imageUrl: product.images[_currentImageIndex],
            fit: BoxFit.cover,
            placeholder: (context, url) => const SkeletonLoader(height: 300),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        if (product.images.length > 1)
          SizedBox(
            height: 100,
            child: ListView.builder(
              controller: _imageScrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(AppTheme.md),
              itemCount: product.images.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() => _currentImageIndex = index);
                    _imageScrollController.animateTo(
                      index * 100.0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: AppTheme.sm),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _currentImageIndex == index
                            ? AppTheme.primary
                            : Colors.transparent,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: product.images[index],
                      fit: BoxFit.cover,
                      width: 80,
                      height: 80,
                      placeholder: (context, url) => const SkeletonLoader(),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPriceSection(Product product) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!product.hasValidPrice)
            Text(
              'Price unavailable',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.error,
                fontWeight: FontWeight.bold,
              ),
            )
          else ...[
            if (product.discountPercentage > 0) ...[
              Text(
                'Original Price: ${product.price.toPrice()}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: AppTheme.sm),
              Text(
                'Discount: ${product.discountPercentage}%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTheme.sm),
            ],
            Text(
              'Final Price: ${product.finalPrice.toPrice()}',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
