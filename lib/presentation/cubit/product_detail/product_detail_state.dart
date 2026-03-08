import 'package:equatable/equatable.dart';
import 'package:tech_gadol_assessment/core/errors/failures.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';

/// Base state for ProductDetailCubit
abstract class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ProductDetailInitial extends ProductDetailState {
  const ProductDetailInitial();
}

/// Loading state
class ProductDetailLoading extends ProductDetailState {
  const ProductDetailLoading();
}

/// Loaded state with product details
class ProductDetailLoaded extends ProductDetailState {
  final Product product;

  const ProductDetailLoaded(this.product);

  @override
  List<Object?> get props => [product];
}

/// Error state
class ProductDetailError extends ProductDetailState {
  final Failure failure;

  const ProductDetailError(this.failure);

  @override
  List<Object?> get props => [failure];
}
