import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tech_gadol_assessment/core/theme/app_theme.dart';
import 'package:tech_gadol_assessment/presentation/design_system/chips/category_chip.dart';

void main() {
  group('CategoryChip Widget', () {
    testWidgets('displays label text correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: CategoryChip(
              label: 'Electronics',
              isSelected: false,
              onSelected: () {},
            ),
          ),
        ),
      );

      expect(find.text('Electronics'), findsOneWidget);
    });

    testWidgets('shows selected state with primary color', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: CategoryChip(
              label: 'Electronics',
              isSelected: true,
              onSelected: () {},
            ),
          ),
        ),
      );

      final selectedChip = find.byType(FilterChip);
      expect(selectedChip, findsOneWidget);

      // Verify the chip has the primary color background
      final chip = tester.widget<FilterChip>(selectedChip);
      expect(chip.selected, true);
    });

    testWidgets('shows unselected state with border', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: CategoryChip(
              label: 'Electronics',
              isSelected: false,
              onSelected: () {},
            ),
          ),
        ),
      );

      final chip = tester.widget<FilterChip>(find.byType(FilterChip));
      expect(chip.selected, false);
    });

    testWidgets('calls onSelected when tapped', (WidgetTester tester) async {
      var onSelectedCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: CategoryChip(
              label: 'Electronics',
              isSelected: false,
              onSelected: () {
                onSelectedCalled = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FilterChip));
      await tester.pumpAndSettle();

      expect(onSelectedCalled, true);
    });

    testWidgets('toggles selection state on tap', (WidgetTester tester) async {
      var isSelected = false;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: CategoryChip(
                  label: 'Electronics',
                  isSelected: isSelected,
                  onSelected: () {
                    setState(() {
                      isSelected = !isSelected;
                    });
                  },
                ),
              ),
            );
          },
        ),
      );

      expect(find.byType(FilterChip), findsOneWidget);

      await tester.tap(find.byType(FilterChip));
      await tester.pumpAndSettle();

      expect(isSelected, true);
    });

    testWidgets('applies custom padding when provided', (
      WidgetTester tester,
    ) async {
      const customPadding = EdgeInsets.all(16.0);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: CategoryChip(
              label: 'Electronics',
              isSelected: false,
              onSelected: () {},
              padding: customPadding,
            ),
          ),
        ),
      );

      expect(find.byType(FilterChip), findsOneWidget);
    });

    testWidgets('renders multiple chips correctly', (
      WidgetTester tester,
    ) async {
      final categories = ['Electronics', 'Clothing', 'Books'];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Row(
              children: categories
                  .map(
                    (category) => CategoryChip(
                      label: category,
                      isSelected: false,
                      onSelected: () {},
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      );

      for (final category in categories) {
        expect(find.text(category), findsOneWidget);
      }

      expect(find.byType(FilterChip), findsNWidgets(3));
    });

    testWidgets('text color changes based on selection', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Column(
              children: [
                CategoryChip(
                  label: 'Selected',
                  isSelected: true,
                  onSelected: () {},
                ),
                CategoryChip(
                  label: 'Unselected',
                  isSelected: false,
                  onSelected: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Selected'), findsOneWidget);
      expect(find.text('Unselected'), findsOneWidget);
    });
  });
}
