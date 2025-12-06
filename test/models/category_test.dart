import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/models/category.dart';

void main() {
  group('Category Model Tests', () {
    test('fromJson should create Category from valid JSON', () {
      final json = {
        'id': 1,
        'name': 'Food',
        'description': 'Food expenses',
      };

      final category = Category.fromJson(json);

      expect(category.id, '1');
      expect(category.name, 'Food');
      expect(category.description, 'Food expenses');
    });

    test('fromJson should handle string id', () {
      final json = {
        'id': '123',
        'name': 'Transport',
      };

      final category = Category.fromJson(json);

      expect(category.id, '123');
      expect(category.name, 'Transport');
      expect(category.description, null);
    });

    test('fromJson should handle missing description', () {
      final json = {
        'id': 1,
        'name': 'Utilities',
      };

      final category = Category.fromJson(json);

      expect(category.id, '1');
      expect(category.name, 'Utilities');
      expect(category.description, null);
    });

    test('fromJson should handle empty name with default value', () {
      final json = {
        'id': 1,
        'name': null,
      };

      final category = Category.fromJson(json);

      expect(category.id, '1');
      expect(category.name, '');
    });

    test('toJson should not include id', () {
      final category = Category(
        id: '1',
        name: 'Entertainment',
        description: 'Fun activities',
      );

      final json = category.toJson();

      expect(json.containsKey('id'), false);
      expect(json['name'], 'Entertainment');
      expect(json['description'], 'Fun activities');
    });

    test('toJson should include null description', () {
      final category = Category(
        id: '1',
        name: 'Health',
      );

      final json = category.toJson();

      expect(json['name'], 'Health');
      expect(json['description'], null);
    });
  });
}
