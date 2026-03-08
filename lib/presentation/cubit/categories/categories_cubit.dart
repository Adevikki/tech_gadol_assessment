import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_gadol_assessment/core/errors/failures.dart';
import 'package:tech_gadol_assessment/domain/repositories/product_repository.dart';

/// Base state for CategoriesCubit
abstract class CategoriesState extends Equatable {
  const CategoriesState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

/// Loading state
class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

/// Loaded state with categories
class CategoriesLoaded extends CategoriesState {
  final List<String> categories;

  const CategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

/// Error state
class CategoriesError extends CategoriesState {
  final Failure failure;

  const CategoriesError(this.failure);

  @override
  List<Object?> get props => [failure];
}

/// Cubit for managing categories
class CategoriesCubit extends Cubit<CategoriesState> {
  final ProductRepository repository;

  CategoriesCubit({required this.repository})
    : super(const CategoriesInitial()) {
    // Load initial data
    loadCategories();
  }

  /// Load all categories
  Future<void> loadCategories() async {
    emit(const CategoriesLoading());
    final result = await repository.getCategories();

    result.fold(
      (failure) => emit(CategoriesError(failure)),
      (categories) => emit(CategoriesLoaded(categories)),
    );
  }
}
