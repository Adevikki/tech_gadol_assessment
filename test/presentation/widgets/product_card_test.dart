import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tech_gadol_assessment/core/theme/app_theme.dart';
import 'package:tech_gadol_assessment/domain/entities/product.dart';
import 'package:tech_gadol_assessment/presentation/design_system/cards/product_card.dart';

void main() {
  final tProduct = Product(
    id: 1,
    title: 'Test Product',
    description: 'Test Description',
    price: 100.0,
    discountPercentage: 10.0,
    rating: 4.5,
    stock: 50,
    brand: 'Test Brand',
    category: 'test-category',
    thumbnail: 'https://example.com/thumbnail.jpg',
    images: [],
  );

  group('ProductCard Widget', () {
    testWidgets('displays product information correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(product: tProduct, onTap: () {}),
            ),
          ),
        ),
      );

      expect(find.text('Test Product'), findsOneWidget);
      expect(find.text('Test Brand'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });

    testWidgets('displays discount badge when discount > 0', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(product: tProduct, onTap: () {}),
            ),
          ),
        ),
      );

      expect(find.text('-10.0%'), findsOneWidget);
    });

    testWidgets('displays in stock status when stock > 0', (
      WidgetTester tester,
    ) async {
      final inStockProduct = tProduct;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(product: inStockProduct, onTap: () {}),
            ),
          ),
        ),
      );

      expect(find.text('In Stock'), findsOneWidget);
    });

    testWidgets('displays out of stock status when stock = 0', (
      WidgetTester tester,
    ) async {
      final outOfStockProduct = Product(
        id: 1,
        title: 'Test Product',
        description: 'Test Description',
        price: 100.0,
        discountPercentage: 0.0,
        rating: 4.5,
        stock: 0,
        brand: 'Test Brand',
        category: 'test-category',
        thumbnail: 'https://example.com/thumbnail.jpg',
        images: [],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(product: outOfStockProduct, onTap: () {}),
            ),
          ),
        ),
      );

      expect(find.text('Out of Stock'), findsOneWidget);
    });

    testWidgets('calls onTap when card is tapped', (WidgetTester tester) async {
      var onTapCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(
                product: tProduct,
                onTap: () => onTapCalled = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();

      expect(onTapCalled, isTrue);
    });

    testWidgets('displays final price with discount applied', (
      WidgetTester tester,
    ) async {
      final productWithDiscount = Product(
        id: 1,
        title: 'Test Product',
        description: 'Test Description',
        price: 100.0,
        discountPercentage: 20.0,
        rating: 4.5,
        stock: 50,
        brand: 'Test Brand',
        category: 'test-category',
        thumbnail: 'https://example.com/thumbnail.jpg',
        images: [],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(product: productWithDiscount, onTap: () {}),
            ),
          ),
        ),
      );

      // Final price should be 80.0 (100 - 20% discount)
      expect(find.text('\$80.00'), findsOneWidget);
      expect(find.text('\$100.00'), findsOneWidget);
    });

    testWidgets('does not show brand when showBrand is false', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(
                product: tProduct,
                onTap: () {},
                showBrand: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test Brand'), findsNothing);
    });

    testWidgets('does not show rating when showRating is false', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 600,
              child: ProductCard(
                product: tProduct,
                onTap: () {},
                showRating: false,
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star_rounded), findsNothing);
    });
  });
}
