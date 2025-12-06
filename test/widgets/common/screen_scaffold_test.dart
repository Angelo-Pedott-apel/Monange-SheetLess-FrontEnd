import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/widgets/common/screen_scaffold.dart';
import '../../test_helpers/widget_test_wrapper.dart';

void main() {
  group('ScreenScaffold Widget Tests', () {
    testWidgets('should render with required properties', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: ScreenScaffold(
            title: 'Test Screen',
            body: const Text('Body Content'),
          ),
        ),
      );

      // Verify title is displayed
      expect(find.text('Test Screen'), findsOneWidget);
      
      // Verify body content is displayed
      expect(find.text('Body Content'), findsOneWidget);
      
      // Verify no add button by default
      expect(find.byIcon(Icons.add), findsNothing);
      
      // Verify no back button by default
      expect(find.byIcon(Icons.arrow_back), findsNothing);
    });

    testWidgets('should show add button when showAddButton is true', (tester) async {
      var addButtonPressed = false;

      await tester.pumpWidget(
        createTestApp(
          child: ScreenScaffold(
            title: 'Test Screen',
            body: const Text('Body Content'),
            showAddButton: true,
            onAdd: () => addButtonPressed = true,
          ),
        ),
      );

      // Verify add button is displayed
      expect(find.byIcon(Icons.add), findsOneWidget);

      // Tap add button
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      // Verify callback was called
      expect(addButtonPressed, true);
    });

    testWidgets('should use custom add icon', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: ScreenScaffold(
            title: 'Test Screen',
            body: const Text('Body Content'),
            showAddButton: true,
            addIcon: Icons.create,
            onAdd: () {},
          ),
        ),
      );

      // Verify custom icon is displayed
      expect(find.byIcon(Icons.create), findsOneWidget);
      expect(find.byIcon(Icons.add), findsNothing);
    });

    testWidgets('should show back button when showBackButton is true', (tester) async {
      var backButtonPressed = false;

      await tester.pumpWidget(
        createTestApp(
          child: ScreenScaffold(
            title: 'Test Screen',
            body: const Text('Body Content'),
            showBackButton: true,
            onBack: () => backButtonPressed = true,
          ),
        ),
      );

      // Verify back button is displayed
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      // Tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();

      // Verify callback was called
      expect(backButtonPressed, true);
    });

    testWidgets('should show back button without custom handler', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: const ScreenScaffold(
            title: 'Test Screen',
            body: Text('Body Content'),
            showBackButton: true,
            // No onBack provided - uses context.pop()
          ),
        ),
      );

      // Verify back button is displayed
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      // Note: Can't easily test context.pop() without full GoRouter setup
      // This test verifies the button renders when onBack is not provided
    });

    testWidgets('should render complex body widget', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: ScreenScaffold(
            title: 'Test Screen',
            body: Column(
              children: [
                const Text('Line 1'),
                const Text('Line 2'),
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Button'),
                ),
              ],
            ),
          ),
        ),
      );

      // Verify all body elements are rendered
      expect(find.text('Line 1'), findsOneWidget);
      expect(find.text('Line 2'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Button'), findsOneWidget);
    });

    testWidgets('should show both add and back buttons together', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: ScreenScaffold(
            title: 'Test Screen',
            body: const Text('Body Content'),
            showAddButton: true,
            onAdd: () {},
            showBackButton: true,
            onBack: () {},
          ),
        ),
      );

      // Verify both buttons are displayed
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });
  });
}
