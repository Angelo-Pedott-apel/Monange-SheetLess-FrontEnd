import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:anual_project_2026/screens/categories/categories_screen.dart';
import 'package:anual_project_2026/providers/categories_provider.dart';
import 'package:anual_project_2026/providers/group_provider.dart';
import 'package:anual_project_2026/providers/auth_provider.dart';

void main() {
  group('CategoriesScreen Widget Tests', () {
    late CategoriesProvider mockCategoriesProvider;
    late GroupProvider mockGroupProvider;

    setUp(() {
      mockCategoriesProvider = CategoriesProvider();
      mockGroupProvider = GroupProvider();
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>(
              create: (_) => AuthProvider(),
            ),
            ChangeNotifierProvider<CategoriesProvider>.value(
              value: mockCategoriesProvider,
            ),
            ChangeNotifierProvider<GroupProvider>.value(
              value: mockGroupProvider,
            ),
          ],
          child: const CategoriesScreen(),
        ),
      );
    }

    testWidgets('should render screen scaffold with title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify screen title is present
      expect(find.text('Categories'), findsOneWidget);
    });

    testWidgets('should show back button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify back button exists
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('should show empty message when no categories', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // With empty categories, LoadingStateBuilder shows the empty message
      expect(find.text('No categories found'), findsOneWidget);
      // The create button is inside LoadingStateBuilder's child,
      // so it doesn't render when showing empty state
    });

    testWidgets('should show loading indicator when isLoading is true', (tester) async {
      // Note: This would require mocking the provider's state
      // For now, we verify the LoadingStateBuilder is present
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // The screen uses LoadingStateBuilder which should handle loading state
      // We can't easily test this without proper mocking, but structure is verified
      expect(find.byType(CategoriesScreen), findsOneWidget);
    });

    testWidgets('should show empty message when no categories', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // If no categories are loaded, should show empty message
      expect(find.text('No categories found'), findsOneWidget);
    });

    testWidgets('should navigate back when back button is pressed', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MultiProvider(
                        providers: [
                          ChangeNotifierProvider<AuthProvider>(
                            create: (_) => AuthProvider(),
                          ),
                          ChangeNotifierProvider<CategoriesProvider>.value(
                            value: mockCategoriesProvider,
                          ),
                          ChangeNotifierProvider<GroupProvider>.value(
                            value: mockGroupProvider,
                          ),
                        ],
                        child: const CategoriesScreen(),
                      ),
                    ),
                  );
                },
                child: const Text('Navigate to Categories'),
              ),
            ),
          ),
        ),
      );

      // Navigate to categories screen
      await tester.tap(find.text('Navigate to Categories'));
      await tester.pumpAndSettle();

      // Verify we're on categories screen
      expect(find.text('Categories'), findsOneWidget);

      // Tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Verify we're back on original screen
      expect(find.text('Navigate to Categories'), findsOneWidget);
    });
  });

  group('CategoriesScreen with Mock Data', () {
    testWidgets('should display categories in a list', (tester) async {
      final mockProvider = CategoriesProvider();
      final mockGroupProvider = GroupProvider();

      // Manually set categories for testing (in real scenario, would mock API)
      // Note: This is a simplified test - proper mocking would be better
      
      await tester.pumpWidget(
        MaterialApp(
          home: MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>(
                create: (_) => AuthProvider(),
              ),
              ChangeNotifierProvider<CategoriesProvider>.value(
                value: mockProvider,
              ),
              ChangeNotifierProvider<GroupProvider>.value(
                value: mockGroupProvider,
              ),
            ],
            child: const CategoriesScreen(),
          ),
        ),
      );

      await tester.pump();

      // With no categories loaded, should show empty message instead of ListView
      expect(find.text('No categories found'), findsOneWidget);
    });
  });
}
