import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/models/group.dart';

void main() {
  group('Group Model Tests', () {
    test('fromJson should create Group from valid JSON', () {
      final json = {
        'id': 1,
        'name': 'Personal Budget',
        'ownerUserId': 123,
      };

      final group = Group.fromJson(json);

      expect(group.id, '1');
      expect(group.name, 'Personal Budget');
      expect(group.ownerUserId, '123');
    });

    test('fromJson should handle string id', () {
      final json = {
        'id': '456',
        'name': 'Family Budget',
        'ownerUserId': '789',
      };

      final group = Group.fromJson(json);

      expect(group.id, '456');
      expect(group.name, 'Family Budget');
      expect(group.ownerUserId, '789');
    });

    test('fromJson should handle null or empty name with default', () {
      final json = {
        'id': 1,
        'name': null,
        'ownerUserId': 1,
      };

      final group = Group.fromJson(json);

      expect(group.id, '1');
      expect(group.name, '');
      expect(group.ownerUserId, '1');
    });

    test('fromJson should handle missing ownerUserId with default', () {
      final json = {
        'id': 1,
        'name': 'Test Group',
        'ownerUserId': null,
      };

      final group = Group.fromJson(json);

      expect(group.id, '1');
      expect(group.name, 'Test Group');
      expect(group.ownerUserId, '');
    });
  });
}
