import 'package:flutter/foundation.dart';
import '../models/group.dart';
import '../core/services/api_service.dart';
import 'categories_provider.dart';
import 'payment_methods_provider.dart';

class GroupProvider extends ChangeNotifier {

  List<Group> _groups = [];
  String? _selectedGroupId;
  bool _isLoading = false;

  // Provider dependencies for orchestration
  CategoriesProvider? _categoriesProvider;
  PaymentMethodsProvider? _paymentMethodsProvider;
  bool _initialized = false;

  List<Group> get groups => _groups;
  String? get selectedGroupId => _selectedGroupId;
  bool get isLoading => _isLoading;
  Group? get selectedGroup {
    if (_selectedGroupId == null) return null;
    try {
      return _groups.firstWhere((g) => g.id == _selectedGroupId);
    } catch (_) {
      return null;
    }
  }

  /// Inject provider dependencies for orchestration
  void setProviderDependencies({
    required CategoriesProvider categoriesProvider,
    required PaymentMethodsProvider paymentMethodsProvider,
  }) {
    _categoriesProvider = categoriesProvider;
    _paymentMethodsProvider = paymentMethodsProvider;
  }

  /// Initialize groups on app startup if user is authenticated
  Future<void> initializeIfAuthenticated() async {
    if (!_initialized && ApiService.getAccessToken() != null) {
      _initialized = true;
      await loadGroups();
    }
  }

  



  /// Loads all groups from the backend API
  Future<void> loadGroups() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final response = await ApiService.get(
        '${ApiService.getBaseUrl()}/groups',
      );
      final data = response['groups'] as List; // adjust if API returns differently

      _groups = data.map((json) => Group.fromJson(json)).toList();

      // If nothing selected, pick the first group as default
      if ((_selectedGroupId == null ||
              !_groups.any((g) => g.id == _selectedGroupId)) &&
          _groups.isNotEmpty) {
        _selectedGroupId = _groups.first.id;
        // Set the API context for the selected group
        ApiService.setCurrentGroup(_selectedGroupId!);
      }

    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  void selectGroup(Group group) {
    if (group.id != _selectedGroupId) {
      _selectedGroupId = group.id;
      ApiService.setCurrentGroup(group.id);
      notifyListeners();
    }
  }

  /// Sets the current selected group by ID
  void selectGroupById(String id) {
    if (id != _selectedGroupId) {
      _selectedGroupId = id;
      ApiService.setCurrentGroup(id);
      notifyListeners();
    }
  }

  /// Orchestration method: Select a group and load all dependent data
  /// This reduces provider orchestration complexity in UI components
  Future<void> selectGroupAndLoadData(Group group) async {
    // First, select the group
    selectGroup(group);

    // Then load all group-dependent data in parallel
    if (_categoriesProvider != null && _paymentMethodsProvider != null) {
      await Future.wait([
        _categoriesProvider!.loadCategories(group.id),
        _paymentMethodsProvider!.loadMethods(group.id),
      ]);
    }
  }

  /// Optional: clears all data (e.g., when logging out)
  void clear() {
    _groups = [];
    _selectedGroupId = null;
    notifyListeners();
  }
}
