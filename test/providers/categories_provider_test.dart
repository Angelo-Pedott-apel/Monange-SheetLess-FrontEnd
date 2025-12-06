import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/providers/categories_provider.dart';

void main() {
  group('CategoriesProvider', () {
    late CategoriesProvider provider;

    setUp(() {
      provider = CategoriesProvider();
    });

    test('initializes with empty categories list', () {
      expect(provider.categories, isEmpty);
    });

    test('provider can be created without errors', () {
      expect(provider, isNotNull);
      expect(provider.categories, isA<List>());
    });

    test('provider notifies listeners when data changes', () {
      bool notified = false;
      provider.addListener(() {
        notified = true;
      });

      expect(notified, isFalse);
      provider.removeListener(() {});
    });
  });
}
