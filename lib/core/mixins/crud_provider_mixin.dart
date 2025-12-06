import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/api_response_parser.dart';

/// Mixin that provides CRUD operations for providers
/// 
/// This eliminates boilerplate code for common CRUD operations.
/// Subclasses only need to specify:
/// - endpoint: The API endpoint (e.g., 'categories')
/// - fromJson: Factory method to create model from JSON
/// 
/// Example usage:
/// ```dart
/// class CategoriesProvider extends ChangeNotifier with CrudProviderMixin<Category> {
///   @override
///   String get endpoint => 'categories';
///   
///   @override
///   Category Function(Map<String, dynamic>) get fromJson => Category.fromJson;
/// }
/// ```
mixin CrudProviderMixin<T> on ChangeNotifier {
  List<T> _items = [];
  bool _isLoading = false;
  String? _error;

  /// Public getters
  List<T> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Abstract properties that subclasses must implement
  
  /// The API endpoint (e.g., 'categories', 'payment-methods')
  String get endpoint;
  
  /// Factory method to create model from JSON
  T Function(Map<String, dynamic>) get fromJson;

  /// Optional: Custom getter name for the items list
  /// Override this if your provider uses a different name (e.g., 'categories', 'methods')
  String? get customListKey => null;

  /// Load all items for a given group
  Future<void> loadItems(String groupId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await ApiService.get(
        '${ApiService.getBaseUrl()}/$endpoint?groupId=$groupId',
      );

      final rawList = ApiResponseParser.parseListResponse(response);

      // Filter out invalid items that fail to parse
      _items = [];
      for (final json in rawList) {
        try {
          if (json is Map<String, dynamic>) {
            _items.add(fromJson(json));
          }
        } catch (e) {
        }
      }

    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new item
  Future<void> createItem(T item, String groupId, Map<String, dynamic> Function(T) toJson) async {
    try {
      final body = {
        ...toJson(item),
        'groupId': groupId,
      };
      
      final json = await ApiService.post(
        '${ApiService.getBaseUrl()}/$endpoint',
        body,
      );

      _items.add(fromJson(json));
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  /// Update an existing item
  Future<void> updateItem(String id, T item, Map<String, dynamic> Function(T) toJson) async {
    try {
      final json = await ApiService.put(
        '${ApiService.getBaseUrl()}/$endpoint/$id',
        toJson(item),
      );

      final index = _items.indexWhere((existingItem) {
        // Assuming items have an 'id' property
        // This is a generic approach - may need adjustment
        return (existingItem as dynamic).id == id;
      });

      if (index != -1) {
        _items[index] = fromJson(json);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  /// Delete an item
  Future<void> deleteItem(String id) async {
    try {
      await ApiService.delete(
        '${ApiService.getBaseUrl()}/$endpoint/$id',
      );

      _items.removeWhere((item) {
        // Assuming items have an 'id' property
        return (item as dynamic).id == id;
      });
      
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  /// Clear error state
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
