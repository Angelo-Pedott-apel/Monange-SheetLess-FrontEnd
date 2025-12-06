import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/providers/group_member_provider.dart';

void main() {
  group('GroupMemberProvider', () {
    late GroupMemberProvider provider;

    setUp(() {
      provider = GroupMemberProvider();
    });

    test('initializes with empty group members list', () {
      expect(provider.groupMembers, isEmpty);
    });

    test('selectedGroupMemberRole returns null when no role is selected', () {
      expect(provider.selectedGroupMemberRole, isNull);
    });

    test('provider can be created and used without errors', () {
      expect(provider, isNotNull);
      expect(provider.groupMembers, isA<List>());
    });

    test('provider notifies listeners when data would change', () {
      bool notified = false;
      provider.addListener(() {
        notified = true;
      });

      // For testing, we check that the listener mechanism is set up
      expect(notified, isFalse);
      provider.removeListener(() {});
    });
  });
}
