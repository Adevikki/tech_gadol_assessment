import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tech_gadol_assessment/presentation/screens/responsive_product_layout.dart';

/// App router configuration
final appRouter = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: false,
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const ResponsiveProductLayout(),
    ),
    GoRoute(
      path: '/products/:id',
      name: 'product_detail',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        if (id == null || id <= 0) {
          return const ResponsiveProductLayout();
        }
        return ResponsiveProductLayout(selectedProductIdFromRoute: id);
      },
    ),
  ],
  errorBuilder: (context, state) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  },
);
