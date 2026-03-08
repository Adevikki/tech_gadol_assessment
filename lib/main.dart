import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_gadol_assessment/core/theme/app_theme.dart';
import 'package:tech_gadol_assessment/data/datasources/api_service.dart';
import 'package:tech_gadol_assessment/data/repositories/product_repository_impl.dart';
import 'package:tech_gadol_assessment/domain/repositories/product_repository.dart';
import 'package:tech_gadol_assessment/presentation/cubit/categories/categories_cubit.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_detail/product_detail_cubit.dart';
import 'package:tech_gadol_assessment/presentation/cubit/product_list/product_list_cubit.dart';
import 'package:tech_gadol_assessment/routing/app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize repositories
    final apiService = ApiService();
    final productRepository = ProductRepositoryImpl(apiService: apiService);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProductRepository>.value(value: productRepository),
        RepositoryProvider.value(value: apiService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ProductListCubit(repository: productRepository),
          ),
          BlocProvider(
            create: (_) => ProductDetailCubit(repository: productRepository),
          ),
          BlocProvider(
            create: (_) => CategoriesCubit(repository: productRepository),
          ),
        ],
        child: MaterialApp.router(
          title: 'Product Catalog',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
