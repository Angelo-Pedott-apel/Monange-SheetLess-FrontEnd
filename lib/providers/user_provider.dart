import 'package:anual_project_2026/models/user.dart';
import 'package:anual_project_2026/core/services/api_service.dart';
import 'package:flutter/foundation.dart';

class UserProvider with ChangeNotifier {
  User? _user;
  
  // Phase 2B: Cache to fix N+1 query issue in group_member_screen
  final Map<String, String> _userNameCache = {};
  
  UserProvider() {
    _initUser();
  }

  Future<void> _initUser() async {
    await ApiService.loadTokens();
  }

  /// Fetches user name by ID with caching to avoid N+1 queries
  Future<String> findUserNameByUserId(String userId) async {
    // Return from cache if available
    if (_userNameCache.containsKey(userId)) {
      return _userNameCache[userId]!;
    }

    // Fetch from API
    try {
      final json = await ApiService.get(
        '${ApiService.getBaseUrl()}/users/$userId'
      );
    
      _user = User.fromJson(json);
      final name = _user!.name;
      
      // Cache the result
      _userNameCache[userId] = name;
      
      return name;
    } catch (e) {
      return 'Unknown User';
    }
  }

  /// Batch load user names for multiple user IDs (if backend supports batch endpoint)
  /// This would be even more efficient than caching individual requests
  Future<Map<String, String>> loadUserNamesBatch(List<String> userIds) async {
    final result = <String, String>{};
    
    // Filter out already cached IDs
    final uncachedIds = userIds.where((id) => !_userNameCache.containsKey(id)).toList();
    
    // Return cached results for already known IDs
    for (final id in userIds) {
      if (_userNameCache.containsKey(id)) {
        result[id] = _userNameCache[id]!;
      }
    }
    
    if (uncachedIds.isEmpty) {
      return result;
    }
    
    // TODO: If backend adds a batch endpoint like GET /users?ids=id1,id2,id3
    // we could fetch all uncached users in one request:
    // final json = await ApiService.get('${ApiService.getBaseUrl()}/users?ids=${uncachedIds.join(",")}');
    // For now, fall back to individual requests (still benefits from caching)
    
    for (final id in uncachedIds) {
      try {
        final name = await findUserNameByUserId(id);
        result[id] = name;
      } catch (e) {
        result[id] = 'Unknown User';
      }
    }
    
    return result;
  }

  /// Clear the cache (useful when logging out or refreshing data)
  void clearCache() {
    _userNameCache.clear();
    notifyListeners();
  }
}
