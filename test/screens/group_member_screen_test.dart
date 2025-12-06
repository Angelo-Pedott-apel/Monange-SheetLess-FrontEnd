import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:anual_project_2026/screens/groups/group_member_screen.dart';
import 'package:anual_project_2026/providers/group_member_provider.dart';
import 'package:anual_project_2026/providers/group_provider.dart';
import 'package:anual_project_2026/providers/user_provider.dart';

void main() {
  group('GroupMemberScreen Widget', () {
    testWidgets('renders GroupMemberScreen without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => GroupProvider()),
            ChangeNotifierProvider(create: (_) => GroupMemberProvider()),
            ChangeNotifierProvider(create: (_) => UserProvider()),
          ],
          child: const MaterialApp(
            home: GroupMemberScreen(),
          ),
        ),
      );

      // Verify the screen rendered
      expect(find.byType(GroupMemberScreen), findsOneWidget);
    });
  });
}
