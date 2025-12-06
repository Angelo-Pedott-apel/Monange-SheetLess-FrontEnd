import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/widgets/forms/confirm_dialog.dart';

void main() {
  group('ConfirmDialog Widget', () {
    testWidgets('displays title, message, and action buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConfirmDialog(
              title: 'Confirm Delete',
              message: 'Are you sure?',
              onConfirm: () {},
            ),
          ),
        ),
      );

      expect(find.text('Confirm Delete'), findsOneWidget);
      expect(find.text('Are you sure?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
    });

    testWidgets('uses custom button labels when provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConfirmDialog(
              title: 'Delete?',
              message: 'Permanently remove?',
              confirmLabel: 'Remove',
              cancelLabel: 'Keep',
              onConfirm: () {},
            ),
          ),
        ),
      );

      expect(find.text('Remove'), findsOneWidget);
      expect(find.text('Keep'), findsOneWidget);
    });

    testWidgets('calls onConfirm callback when confirm button pressed',
        (WidgetTester tester) async {
      bool confirmCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConfirmDialog(
              title: 'Test',
              message: 'Test message',
              onConfirm: () => confirmCalled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(confirmCalled, isTrue);
    });

    testWidgets('calls onCancel callback when cancel button pressed',
        (WidgetTester tester) async {
      bool cancelCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConfirmDialog(
              title: 'Test',
              message: 'Test message',
              onConfirm: () {},
              onCancel: () => cancelCalled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(cancelCalled, isTrue);
    });
  });
}
