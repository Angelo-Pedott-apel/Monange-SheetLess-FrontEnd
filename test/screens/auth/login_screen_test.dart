import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:anual_project_2026/screens/auth/login_screen.dart';
import 'package:anual_project_2026/providers/auth_provider.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    late AuthProvider mockAuthProvider;

    setUp(() {
      mockAuthProvider = AuthProvider();
    });

    testWidgets('should render login form with email and password fields', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<AuthProvider>.value(
            value: mockAuthProvider,
            child: const LoginScreen(),
          ),
        ),
      );

      // Verify UI elements are present
      expect(find.text('Login'), findsAtLeastNWidgets(1));
      expect(find.byType(TextFormField), findsNWidgets(2)); // Email and password
      expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    });

    testWidgets('should have email and password text fields', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<AuthProvider>.value(
            value: mockAuthProvider,
            child: const LoginScreen(),
          ),
        ),
      );

      // Verify text fields exist
      final emailField = find.byType(TextFormField).first;
      final passwordField = find.byType(TextFormField).last;

      expect(emailField, findsOneWidget);
      expect(passwordField, findsOneWidget);
    });

    testWidgets('should allow text input in email and password fields', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<AuthProvider>.value(
            value: mockAuthProvider,
            child: const LoginScreen(),
          ),
        ),
      );

      // Enter text in email field
      await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
      expect(find.text('test@example.com'), findsOneWidget);

      // Enter text in password field
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      expect(find.text('password123'), findsOneWidget);
    });

    testWidgets('should have a link or button to register screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<AuthProvider>.value(
            value: mockAuthProvider,
            child: const LoginScreen(),
          ),
        ),
      );

      // Look for register link/button (uses TextButton with "Don't have an account? Register")
      expect(find.text('Don\'t have an account? Register'), findsOneWidget);
    });
  });
}
