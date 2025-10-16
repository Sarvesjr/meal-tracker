import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calorieapp/main.dart';

void main() {
  testWidgets('HomeScreen renders', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const CalorieApp());

    // Verify that the "Select Day" text exists
    expect(find.text('Select Day:'), findsOneWidget);

    // Verify that the meals are rendered
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Afternoon'), findsOneWidget);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);
  });
}
