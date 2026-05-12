// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calcnest/main.dart';
import 'package:calcnest/screens/calculator_tab.dart';
import 'package:calcnest/services/monetization_service.dart';
import 'package:calcnest/services/theme_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App builds and shows calculator tab by default', (WidgetTester tester) async {
    // Mock SharedPreferences for Services
    SharedPreferences.setMockInitialValues({});
    
    // Pump the app
    await tester.pumpWidget(const CalcNestApp());

    // Allow FutureBuilder/Init to complete
    await tester.pumpAndSettle();

    // Verify Title
    expect(find.text('Standard Calculator'), findsOneWidget);
    
    // Verify Bottom Navigation Icon
    expect(find.byIcon(Icons.calculate), findsOneWidget);

    // Verify CalculatorTab is displayed
    expect(find.byType(CalculatorTab), findsOneWidget);
  });
}
