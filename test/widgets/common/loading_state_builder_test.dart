import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/widgets/common/loading_state_builder.dart';

void main() {
  group('LoadingStateBuilder Widget Tests', () {
    testWidgets('should show loading indicator when isLoading is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: true,
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify loading indicator is displayed
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      
      // Verify success content is not displayed
      expect(find.text('Success Content'), findsNothing);
    });

    testWidgets('should show custom loading widget when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: true,
              loadingWidget: Text('Custom Loading'),
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify custom loading widget is displayed
      expect(find.text('Custom Loading'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('should show error widget when error is not null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              error: 'Something went wrong',
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify error is displayed
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      
      // Verify success content is not displayed
      expect(find.text('Success Content'), findsNothing);
    });

    testWidgets('should show custom error widget when errorBuilder is provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              error: 'Custom Error',
              errorBuilder: (error) => Text('Custom Error Widget: $error'),
              child: const Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify custom error widget is displayed
      expect(find.text('Custom Error Widget: Custom Error'), findsOneWidget);
      expect(find.text('Error'), findsNothing); // Default error widget not shown
    });

    testWidgets('should show retry button when onRetry is provided', (tester) async {
      var retryPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              error: 'Something went wrong',
              onRetry: () => retryPressed = true,
              child: const Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify retry button is displayed
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);

      // Tap retry button
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();

      // Verify callback was called
      expect(retryPressed, true);
    });

    testWidgets('should show empty message when isEmpty is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              isEmpty: true,
              emptyMessage: 'No items found',
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify empty message is displayed
      expect(find.text('No items found'), findsOneWidget);
      
      // Verify success content is not displayed
      expect(find.text('Success Content'), findsNothing);
    });

    testWidgets('should not show empty message when isEmpty is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              isEmpty: false,
              emptyMessage: 'No items found',
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify success content is displayed
      expect(find.text('Success Content'), findsOneWidget);
      
      // Verify empty message is not displayed
      expect(find.text('No items found'), findsNothing);
    });

    testWidgets('should show success content when no loading/error/empty state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify success content is displayed
      expect(find.text('Success Content'), findsOneWidget);
    });

    testWidgets('should prioritize loading state over error state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: true,
              error: 'Error message',
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify loading is displayed, not error
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Error message'), findsNothing);
    });

    testWidgets('should prioritize error state over empty state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              error: 'Error message',
              isEmpty: true,
              emptyMessage: 'No items',
              child: Text('Success Content'),
            ),
          ),
        ),
      );

      // Verify error is displayed, not empty state
      expect(find.text('Error message'), findsOneWidget);
      expect(find.text('No items'), findsNothing);
    });

    testWidgets('should handle complex child widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingStateBuilder(
              isLoading: false,
              child: Column(
                children: [
                  const Text('Item 1'),
                  const Text('Item 2'),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('Action'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Verify all child elements are rendered
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Action'), findsOneWidget);
    });
  });
}
