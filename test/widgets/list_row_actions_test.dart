import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/widgets/common/list_row_actions.dart';

void main() {
  group('ListRowActions Widget', () {
    testWidgets('renders edit and delete icons when callbacks provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: () {},
              deleteTitle: 'Delete Item',
              deleteContent: 'Are you sure?',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.edit), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('edit icon is not rendered when onEdit is null',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: null,
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.edit), findsNothing);
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('delete icon is not rendered when onDelete is null',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowActions(
              onEdit: () {},
              onDelete: null,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.edit), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsNothing);
    });
  });
}
