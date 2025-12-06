import 'package:anual_project_2026/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/dialog_helpers.dart';
import '../../providers/group_member_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/top_bar.dart';
import '../../widgets/common/list_row_actions.dart';
import '../../models/group_member.dart';

const List<String> roles = ['ADMIN', 'OWNER', 'VIEWER'];

class GroupMemberScreen extends StatefulWidget {
  const GroupMemberScreen({super.key});

  @override
  State<GroupMemberScreen> createState() => _GroupMemberScreenState();
}

class _GroupMemberScreenState extends State<GroupMemberScreen> {
  Map<String, String>? _userDict;

  Map<String, String>? get userDict => _userDict;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final group = context.read<GroupProvider>().selectedGroup;

      if (group != null) {
        context.read<GroupMemberProvider>().loadGroupMembers(group.id);

        final map = await buildUserMap(context);

        if (!mounted) return;
        setState(() {
          _userDict = map;
        });
      }
    });
  }

  void _openForm({GroupMember? member}) {
    showDialog(
      context: context,
      builder: (_) => GroupMemberForm(groupMember: member, userDict: userDict),
    ).then((_) {
      if (!mounted) return;
      final groupId = context.read<GroupProvider>().selectedGroupId;
      if (groupId != null) {
        context.read<GroupMemberProvider>().loadGroupMembers(groupId);
      }
    });
  }

  Future<Map<String, String>> buildUserMap(BuildContext context) async {
    final groupMembers = context.read<GroupMemberProvider>().groupMembers;
    final userProvider = context.read<UserProvider>();

    // Phase 2B: Use batch loading to avoid N+1 queries
    final userIds = groupMembers.map((gm) => gm.userId).toList();
    final userMap = await userProvider.loadUserNamesBatch(userIds);

    return userMap;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GroupMemberProvider>();

    if (_userDict == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text("Group Members"),
        actions: const [TopBar()],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.groupMembers.isEmpty
          ? const Center(child: Text("No members in this group"))
          : ListView.builder(
              itemCount: provider.groupMembers.length,
              itemBuilder: (_, i) {
                final member = provider.groupMembers[i];
                return ListTile(
                  title: Text(userDict![member.userId]!),
                  subtitle: Text("Role: ${member.role}"),
                  trailing: ListRowActions(
                    onEdit: () => _openForm(member: member),
                    onDelete: () {
                      context.read<GroupMemberProvider>().deleteGroupMember(
                        member.groupId,
                        member.userId,
                      );
                    },
                    deleteTitle: 'Delete Member',
                    deleteContent:
                        'Are you sure you want to remove ${member.userId} from this group?',
                  ),
                );
              },
            ),
    );
  }

  // Deletion is handled by ListRowActions which shows a confirmation
}

// ------------------ GROUP MEMBER FORM ------------------

class GroupMemberForm extends StatefulWidget {
  final GroupMember? groupMember;

  final Map<String, String>? userDict;

  const GroupMemberForm({super.key, this.groupMember, required this.userDict});

  @override
  State<GroupMemberForm> createState() => _GroupMemberFormState();
}

class _GroupMemberFormState extends State<GroupMemberForm> {
  late String? selectedRole;

  @override
  void initState() {
    super.initState();
    selectedRole = widget.groupMember?.role;
    if (selectedRole == null || !roles.contains(selectedRole)) {
      selectedRole = roles.isNotEmpty ? roles.first : null;
    }
  }

  void _save() async {
    if (selectedRole == null) {
      DialogHelpers.showError(context, 'Please select a role');
      return;
    }

    final provider = context.read<GroupMemberProvider>();
    final groupId = context.read<GroupProvider>().selectedGroupId;

    if (groupId == null || widget.groupMember == null) {
      if (mounted) {
        DialogHelpers.showError(context, 'Error: Invalid group or member');
      }
      return;
    }

    final updatedMember = GroupMember(
      id: widget.groupMember!.id,
      groupId: widget.groupMember!.groupId,
      userId: widget.groupMember!.userId,
      role: selectedRole!,
      joinedAt: widget.groupMember!.joinedAt,
    );

    try {
      await provider.updateGroupMember(
        groupId,
        widget.groupMember!.userId,
        updatedMember,
      );
      if (mounted) {
        Navigator.pop(context);
        DialogHelpers.showSuccess(context, 'Member role updated successfully');
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        DialogHelpers.showError(context, 'Failed to update member role: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Edit Member Role"),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Member: ${widget.userDict?[widget.groupMember!.userId] ?? 'Unknown'}",
            ),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) {
                return DropdownButton<String>(
                  isExpanded: true,
                  value: (selectedRole != null && roles.contains(selectedRole))
                      ? selectedRole
                      : null,
                  hint: const Text("Select a role"),
                  items: roles
                      .map(
                        (role) => DropdownMenuItem<String>(
                          value: role,
                          child: Text(role),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedRole = value;
                    });
                  },
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text("Cancel"),
        ),
        FilledButton(onPressed: _save, child: const Text("Save")),
      ],
    );
  }
}
