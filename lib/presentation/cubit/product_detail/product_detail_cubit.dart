import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_gadol_assessment/domain/repositories/product_repository.dart';
import 'product_detail_state.dart';

/// Cubit for managing product detail state
class ProductDetailCubit extends Cubit<ProductDetailState> {
  final ProductRepository repository;

  ProductDetailCubit({required this.repository})
    : super(const ProductDetailInitial());

  /// Load product details by ID
  Future<void> loadProductDetail(int id) async {
    if (isClosed) return;
    emit(const ProductDetailLoading());
    final result = await repository.getProductById(id);
    if (isClosed) return;

    result.fold(
      (failure) {
        if (!isClosed) {
          emit(ProductDetailError(failure));
        }
      },
      (product) {
        if (!isClosed) {
          emit(ProductDetailLoaded(product));
        }
      },
    );
  }

  /// Retry loading product details
  Future<void> retry(int id) async {
    await loadProductDetail(id);
  }
}
