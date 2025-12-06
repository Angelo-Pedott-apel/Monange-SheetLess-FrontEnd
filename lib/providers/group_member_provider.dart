import 'package:anual_project_2026/models/group_member.dart';
import 'package:anual_project_2026/core/services/api_service.dart';
import 'package:anual_project_2026/core/utils/api_response_parser.dart';
import 'package:flutter/material.dart';

/// Provider for managing group members
/// 
/// Note: Does not use CrudProviderMixin due to nested endpoint structure (groups/{id}/members)
class GroupMemberProvider extends ChangeNotifier {
  List<GroupMember> _groupMembers = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedGroupMemberId;
  String? _selectedGroupMemberRole;

  /// Public getters
  List<GroupMember> get groupMembers => _groupMembers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedGroupMemberId => _selectedGroupMemberId;
  String? get selectedGroupMemberRole => _selectedGroupMemberRole;
  
  GroupMember? get selectedGroupMember {
    if (_selectedGroupMemberId == null) return null;
    try {
      return _groupMembers.firstWhere((g) => g.id == _selectedGroupMemberId);
    } catch (_) {
      return null;
    }
  }

  /// Load group members for a group
  Future<void> loadGroupMembers(String groupId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await ApiService.get(
        '${ApiService.getBaseUrl()}/groups/$groupId/members',
      );

      final rawList = ApiResponseParser.parseListResponse(response);

      // Filter out invalid items that fail to parse
      _groupMembers = [];
      for (final json in rawList) {
        try {
          if (json is Map<String, dynamic>) {
            _groupMembers.add(GroupMember.fromJson(json));
          }
        } catch (e) {
        }
      }

      // Auto-select first member if none selected
      if ((_selectedGroupMemberId == null ||
              !_groupMembers.any((g) => g.id == _selectedGroupMemberId)) &&
          _groupMembers.isNotEmpty) {
        _selectedGroupMemberId = _groupMembers.first.id;
      }

    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void loadSelectGroupMemberRole(String userId) {
    _selectedGroupMemberRole = _groupMembers.firstWhere((m) => m.userId == userId).role; 
  }

  void selectGroupMember(GroupMember groupMember) {
    if (groupMember.id != _selectedGroupMemberId) {
      _selectedGroupMemberId = groupMember.id;
      notifyListeners();
    }
  }

  /// Update a group member (custom implementation for role updates)
  Future<void> updateGroupMember(String groupId, String userId, GroupMember updated) async {
    final json = await ApiService.put(
      '${ApiService.getBaseUrl()}/groups/$groupId/members/$userId',
      updated.roleToJson(),
    );

    final index = _groupMembers.indexWhere((c) => c.id == userId);
    if (index != -1) {
      _groupMembers[index] = GroupMember.fromJson(json);
      notifyListeners();
    }
  }

  /// Delete a group member (custom implementation)
  Future<void> deleteGroupMember(String groupId, String userId) async {
    await ApiService.delete(
      '${ApiService.getBaseUrl()}/groups/$groupId/members/$userId',
    );

    _groupMembers.removeWhere((m) => m.userId == userId);
    notifyListeners();
  }

  /// Sets the current selected group member by ID
  void selectGroupMemberById(String id) {
    if (id != _selectedGroupMemberId) {
      _selectedGroupMemberId = id;
      notifyListeners();
    }
  }

  /// Clears all data (e.g., when logging out)
  void clear() {
    _groupMembers.clear();
    _selectedGroupMemberId = null;
    _selectedGroupMemberRole = null;
    notifyListeners();
  }
}
