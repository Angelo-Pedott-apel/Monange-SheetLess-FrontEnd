import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/widgets/common/list_row_actions.dart';

void main() {
  group('ListRowActions Widget Tests', () {
    testWidgets('should show edit and delete icons', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Verify both icons are displayed
      expect(find.byIcon(Icons.edit), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('should call onEdit when edit button is tapped', (tester) async {
      var editPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () => editPressed = true,
              onDelete: () {},
            ),
          ),
        ),
      );

      // Tap edit button
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pump();

      // Verify callback was called
      expect(editPressed, true);
    });

    testWidgets('should show confirmation dialog when delete button is tapped', (tester) async {
      var deletePressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: () => deletePressed = true,
              deleteTitle: 'Delete Item',
              deleteContent: 'Are you sure?',
            ),
          ),
        ),
      );

      // Tap delete button
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      // Verify confirmation dialog is shown
      expect(find.text('Delete Item'), findsOneWidget);
      expect(find.text('Are you sure?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Verify onDelete not called yet
      expect(deletePressed, false);
    });

    testWidgets('should call onDelete when confirmed', (tester) async {
      var deletePressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: () => deletePressed = true,
              deleteTitle: 'Delete Item',
              deleteContent: 'Are you sure?',
            ),
          ),
        ),
      );

      // Tap delete button
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      // Find and tap the second TextButton (the confirm button)
      final textButtons = find.byType(TextButton);
      await tester.tap(textButtons.last);
      await tester.pumpAndSettle();

      // Verify callback was called
      expect(deletePressed, true);
    });

    testWidgets('should not call onDelete when cancelled', (tester) async {
      var deletePressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: () => deletePressed = true,
              deleteTitle: 'Delete Item',
              deleteContent: 'Are you sure?',
            ),
          ),
        ),
      );

      // Tap delete button
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      // Tap cancel button
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Verify callback was not called
      expect(deletePressed, false);
    });

    testWidgets('should use default delete dialog text when not provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Tap delete button
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      // Verify default text is shown (appears in both title and button)
      expect(find.text('Delete'), findsAtLeastNWidgets(1));
      expect(find.text('Are you sure?'), findsOneWidget);
    });

    testWidgets('should show actions in a Row', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Verify Row is used
      expect(find.byType(Row), findsOneWidget);
      
      // Verify both IconButtons are present
      expect(find.byType(IconButton), findsNWidgets(2));
    });
  });
}
