import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/models/user.dart';

void main() {
  group('User Model Tests', () {
    test('fromJson should create User from valid JSON', () {
      final json = {
        'id': 1,
        'name': 'John Doe',
        'email': 'john@example.com',
      };

      final user = User.fromJson(json);

      expect(user.id, '1');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
    });

    test('fromJson should handle string id', () {
      final json = {
        'id': '123',
        'name': 'Jane Smith',
        'email': 'jane@example.com',
      };

      final user = User.fromJson(json);

      expect(user.id, '123');
      expect(user.name, 'Jane Smith');
      expect(user.email, 'jane@example.com');
    });

    test('toJson should not include id', () {
      final user = User(
        id: '1',
        name: 'Test User',
        email: 'test@example.com',
      );

      final json = user.toJson();

      expect(json.containsKey('id'), false);
      expect(json['name'], 'Test User');
      expect(json['email'], 'test@example.com');
    });
  });
}
