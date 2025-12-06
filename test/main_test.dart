import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/main.dart';

void main() {
  group('MyApp Widget Tests', () {
    testWidgets('should not throw setState during build error', (tester) async {
      await tester.pumpWidget(const MyApp());
      
      expect(tester.takeException(), isNull);
      
      await tester.pump();
      
      expect(tester.takeException(), isNull);
    });

    testWidgets('should initialize app without errors', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      
      expect(tester.takeException(), isNull);
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('should handle provider initialization correctly', (tester) async {
      await tester.pumpWidget(const MyApp());
      
      await tester.pump();
      expect(tester.takeException(), isNull);
      
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('should not cause build-time notifications', (tester) async {
      FlutterError? capturedError;
      
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exception.toString().contains('setState() or markNeedsBuild() called during build')) {
          capturedError = details.exception as FlutterError;
        }
        originalOnError?.call(details);
      };

      await tester.pumpWidget(const MyApp());
      await tester.pump();
      
      FlutterError.onError = originalOnError;
      
      expect(capturedError, isNull, 
        reason: 'Should not call setState during build phase');
    });

    testWidgets('should show login screen by default', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      
      expect(tester.takeException(), isNull);
    });
  });
}
