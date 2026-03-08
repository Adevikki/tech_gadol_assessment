import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tech_gadol_assessment/presentation/design_system/states/empty_state_widget.dart';

void main() {
  testWidgets('EmptyStateWidget renders action and text', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            message: 'No Products Found',
            subMessage: 'Try another filter',
            onAction: () {},
          ),
        ),
      ),
    );

    expect(find.text('No Products Found'), findsOneWidget);
    expect(find.text('Try another filter'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
