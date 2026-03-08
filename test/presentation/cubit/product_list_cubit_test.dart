import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tech_gadol_assessment/core/errors/failures.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';
import 'package:tech_gadol_assessment/domain/repositories/product_repository.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_list/product_list_cubit.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_list/product_list_state.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late ProductListCubit productListCubit;
  late MockProductRepository mockProductRepository;

  setUp(() {
    mockProductRepository = MockProductRepository();

    // Mock categories loading
    when(
      () => mockProductRepository.getCategories(),
    ).thenAnswer((_) async => Right(['electronics', 'clothing']));
  });

  tearDown(() {
    productListCubit.close();
  });

  final tProduct = Product(
    id: 1,
    title: 'Test Product',
    description: 'Test Description',
    price: 99.99,
    discountPercentage: 10.0,
    rating: 4.5,
    stock: 50,
    brand: 'Test Brand',
    category: 'test-category',
    thumbnail: 'https://example.com/thumbnail.jpg',
    images: [],
  );

  group('ProductListCubit', () {
    group('loadProducts', () {
      blocTest<ProductListCubit, ProductListState>(
        'emits [Loading, Loaded] when loading products successfully',
        build: () {
          when(
            () => mockProductRepository.getProducts(
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => Right([tProduct]));
          productListCubit = ProductListCubit(
            repository: mockProductRepository,
          );
          return productListCubit;
        },
        act: (cubit) => cubit.loadProducts(),
        expect: () => [
          const ProductListLoading(),
          isA<ProductListLoaded>()
              .having((state) => state.products, 'products', [tProduct])
              .having((state) => state.categories, 'categories', [
                'electronics',
                'clothing',
              ])
              .having(
                (state) => state.hasMoreProducts,
                'hasMoreProducts',
                false,
              ),
        ],
      );

      blocTest<ProductListCubit, ProductListState>(
        'emits [Loading, Error] when loading products fails',
        build: () {
          when(
            () => mockProductRepository.getProducts(
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => Left(ServerFailure('Server error')));
          productListCubit = ProductListCubit(
            repository: mockProductRepository,
          );
          return productListCubit;
        },
        act: (cubit) => cubit.loadProducts(),
        expect: () => [
          const ProductListLoading(),
          isA<ProductListError>().having(
            (state) => state.failure.message,
            'message',
            'Server error',
          ),
        ],
      );

      blocTest<ProductListCubit, ProductListState>(
        'emits [Loading, Empty] when no products found',
        build: () {
          when(
            () => mockProductRepository.getProducts(
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => const Right([]));
          productListCubit = ProductListCubit(
            repository: mockProductRepository,
          );
          return productListCubit;
        },
        act: (cubit) => cubit.loadProducts(),
        expect: () => [const ProductListLoading(), isA<ProductListEmpty>()],
      );
    });

    group('searchProducts', () {
      blocTest<ProductListCubit, ProductListState>(
        'emits [Loading, Loaded] when searching successfully',
        build: () {
          when(
            () => mockProductRepository.searchProducts(
              query: any(named: 'query'),
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => Right([tProduct]));
          productListCubit = ProductListCubit(
            repository: mockProductRepository,
          );
          return productListCubit;
        },
        act: (cubit) => cubit.searchProducts('test'),
        expect: () => [
          const ProductListLoading(),
          isA<ProductListLoaded>()
              .having((state) => state.products, 'products', [tProduct])
              .having((state) => state.categories, 'categories', [
                'electronics',
                'clothing',
              ])
              .having((state) => state.searchQuery, 'searchQuery', 'test'),
        ],
      );

      blocTest<ProductListCubit, ProductListState>(
        'emits [Loading, Empty] when search returns no results',
        build: () {
          when(
            () => mockProductRepository.searchProducts(
              query: any(named: 'query'),
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => const Right([]));
          productListCubit = ProductListCubit(
            repository: mockProductRepository,
          );
          return productListCubit;
        },
        act: (cubit) => cubit.searchProducts('nonexistent'),
        expect: () => [
          const ProductListLoading(),
          isA<ProductListEmpty>().having(
            (state) => state.message,
            'message',
            contains('nonexistent'),
          ),
        ],
      );

      blocTest<ProductListCubit, ProductListState>(
        'applies search query within selected category',
        build: () {
          final matchingProduct = tProduct;
          final nonMatchingProduct = Product(
            id: 2,
            title: 'Another Product',
            description: 'Irrelevant Description',
            price: 49.99,
            discountPercentage: 0,
            rating: 4.1,
            stock: 30,
            brand: 'Brand',
            category: 'test-category',
            thumbnail: 'https://example.com/thumbnail2.jpg',
            images: const [],
          );

          when(
            () => mockProductRepository.getProductsByCategory(
              category: any(named: 'category'),
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => Right([matchingProduct, nonMatchingProduct]));

          productListCubit = ProductListCubit(repository: mockProductRepository);
          return productListCubit;
        },
        act: (cubit) async {
          await cubit.filterByCategory('test-category');
          await cubit.searchProducts('test');
        },
        expect: () => [
          const ProductListLoading(),
          isA<ProductListLoaded>().having(
            (state) => state.selectedCategory,
            'selectedCategory',
            'test-category',
          ),
          const ProductListLoading(),
          isA<ProductListLoaded>()
              .having((state) => state.products.length, 'products length', 1)
              .having((state) => state.searchQuery, 'searchQuery', 'test')
              .having(
                (state) => state.selectedCategory,
                'selectedCategory',
                'test-category',
              ),
        ],
      );
    });

    group('filterByCategory', () {
      blocTest<ProductListCubit, ProductListState>(
        'emits [Loading, Loaded] when filtering by category',
        build: () {
          when(
            () => mockProductRepository.getProductsByCategory(
              category: any(named: 'category'),
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => Right([tProduct]));
          productListCubit = ProductListCubit(
            repository: mockProductRepository,
          );
          return productListCubit;
        },
        act: (cubit) => cubit.filterByCategory('test-category'),
        expect: () => [
          const ProductListLoading(),
          isA<ProductListLoaded>()
              .having((state) => state.categories, 'categories', [
                'electronics',
                'clothing',
              ])
              .having(
                (state) => state.selectedCategory,
                'selectedCategory',
                'test-category',
              ),
        ],
      );
    });

    group('clearFilters', () {
      blocTest<ProductListCubit, ProductListState>(
        'clears search and category filters',
        build: () {
          when(
            () => mockProductRepository.getProducts(
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
            ),
          ).thenAnswer((_) async => Right([tProduct]));
          productListCubit = ProductListCubit(
            repository: mockProductRepository,
          );
          return productListCubit;
        },
        act: (cubit) => cubit.clearFilters(),
        expect: () => [
          const ProductListLoading(),
          isA<ProductListLoaded>()
              .having((state) => state.categories, 'categories', [
                'electronics',
                'clothing',
              ])
              .having((state) => state.searchQuery, 'searchQuery', null)
              .having(
                (state) => state.selectedCategory,
                'selectedCategory',
                null,
              ),
        ],
      );
    });
  });
}
