import 'package:anual_project_2026/providers/auth_provider.dart';
import 'package:anual_project_2026/providers/group_member_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/top_bar.dart';
import 'group_member_screen.dart';
import '../../core/mixins/provider_init_mixin.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> with ProviderInitMixin {
  @override
  void onProviderInit() async {
    final groupProvider = context.read<GroupProvider>();
    final groupMemberProvider = context.read<GroupMemberProvider>();
    final authProvider = context.read<AuthProvider>();
    
    final group = groupProvider.selectedGroup;
    if (group == null) {
      await groupProvider.loadGroups();
    }
    
    // Now load group members to get the current user's role
    final selectedGroup = groupProvider.selectedGroup;
    if (selectedGroup != null && authProvider.user != null) {
      await groupMemberProvider.loadGroupMembers(selectedGroup.id);
      groupMemberProvider.loadSelectGroupMemberRole(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = context.watch<GroupProvider>();
    final groupMemberProvider = context.watch<GroupMemberProvider>();
    final role = groupMemberProvider.selectedGroupMemberRole;
    final group = groupProvider.selectedGroup;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text("Group Details"),
        actions: const [
          TopBar(),
        ],
      ),
      body: group == null
          ? const Center(
              child: Text("No group selected"),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Group Name
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Group Name",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              group.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // User Role in this group
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Your Role",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Chip(
                              label: Text(role ?? 'Loading...'),
                              backgroundColor: _getRoleColor(role ?? 'VIEWER'),
                              labelStyle: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Button to manage members
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GroupMemberScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.people),
                        label: const Text("Manage Members"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'ADMIN':
        return Colors.red;
      case 'OWNER':
        return Colors.orange;
      case 'VIEWER':
      default:
        return Colors.blue;
    }
  }
}
