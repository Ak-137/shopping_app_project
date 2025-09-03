import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/main.dart';
import 'package:shopping_app/services/auth_service.dart';

void main() {
  testWidgets('App should build without crashing', (WidgetTester tester) async {
    // Initialize the auth service
    final authService = AuthService();

    // Build our app and trigger a frame.
    await tester.pumpWidget(ShoppingApp(authService: authService));

    // Verify that the app builds successfully
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
