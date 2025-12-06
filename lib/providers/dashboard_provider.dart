

import 'package:flutter/material.dart';
import '../core/services/api_service.dart';
import '../models/category.dart';

/// Provider for dashboard data and business logic
/// 
/// Separates data loading from calculation logic for better maintainability.
class DashboardProvider extends ChangeNotifier {
  Map<String, dynamic>? _dashboard;
  bool _isLoading = false;
  String? _error;
  Map<String, String> _categoryDict = {};

  Map<String, dynamic>? get dashboard => _dashboard;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load categories into dictionary for ID to name mapping
  Future<void> _loadCategories(String groupId) async {
    try {
      final url = '${ApiService.getBaseUrl()}/categories?groupId=$groupId';
      final response = await ApiService.get(url);
      
      if (response is! List) {
        _categoryDict = {};
        return;
      }

      List<Category> categories = response
          .map((json) => Category.fromJson(json as Map<String, dynamic>))
          .toList();
      
      _categoryDict = {for (var item in categories) item.id: item.name};
    } catch (e) {
      _categoryDict = {};
    }
  }

  /// Load dashboard data for a specific date range
  Future<void> loadDashboard({
    required String groupId,
    required String from,
    required String to,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _loadCategories(groupId);

      final url = '${ApiService.getBaseUrl()}/dashboard?groupId=$groupId&from=$from&to=$to';
      final response = await ApiService.get(url);

      if (response is Map<String, dynamic>) {
        _dashboard = response;
      } else {
        _error = 'Invalid response format from server';
      }

    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get chart data for categories breakdown
  /// Returns a list of maps with category name and total amount
  List<Map<String, dynamic>> getCategoryChartData() {
    if (_dashboard == null) return [];
    
    try {
      // Backend returns 'topCategories' array with id, total, count
      final categories = _dashboard!['topCategories'] as List?;
      if (categories == null) return [];
      
      return categories
          .map((item) {
                final categoryId = item['id'] as String?;
                final categoryName = categoryId != null 
                    ? _categoryDict[categoryId] ?? 'Unknown Category ($categoryId)'
                    : 'Unknown Category';
                
                return {
                  'category': categoryName,
                  'amount': (item['total'] ?? 0.0).toDouble(),
                };
              })
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get chart data for payment methods breakdown
  /// Returns a list of maps with payment method name and total amount
  List<Map<String, dynamic>> getPaymentMethodChartData() {
    if (_dashboard == null) {
      return [];
    }
    
    try {
      final methods = _dashboard!['paymentMethodBreakdown'] as List?;
      
      if (methods == null) {
        return [];
      }
      
      return methods
          .map((item) => {
                'method': item['paymentMethodName'] ?? 'Unknown',
                'amount': (item['total'] ?? 0.0).toDouble(),
              })
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get total income for the selected period
  double getTotalIncome() {
    if (_dashboard == null) return 0.0;
    try {
      // Calculate from trends data if available
      final trends = _dashboard!['trends'] as List?;
      if (trends == null || trends.isEmpty) return 0.0;
      
      double total = 0.0;
      for (var trend in trends) {
        total += (trend['income'] ?? 0.0).toDouble();
      }
      return total;
    } catch (e) {
      return 0.0;
    }
  }

  /// Get total expenses for the selected period
  double getTotalExpenses() {
    if (_dashboard == null) return 0.0;
    try {
      // Calculate from trends data if available
      final trends = _dashboard!['trends'] as List?;
      if (trends == null || trends.isEmpty) return 0.0;
      
      double total = 0.0;
      for (var trend in trends) {
        total += (trend['expense'] ?? 0.0).toDouble();
      }
      return total;
    } catch (e) {
      return 0.0;
    }
  }

  /// Get net balance (income - expenses)
  double getNetBalance() {
    if (_dashboard == null) return 0.0;
    try {
      // Backend provides balance directly
      return (_dashboard!['balance'] ?? 0.0).toDouble();
    } catch (e) {
      return getTotalIncome() - getTotalExpenses();
    }
  }

  /// Get payment method totals for display
  /// Note: Backend doesn't currently provide payment method breakdown in dashboard endpoint
  /// This returns an empty list until the backend adds this data
  List<Map<String, dynamic>> getPaymentMethodTotals() {
    return [];
  }
  
  /// Get monthly trends data
  List<Map<String, dynamic>> getTrendsData() {
    if (_dashboard == null) return [];
    
    try {
      final trends = _dashboard!['trends'] as List?;
      if (trends == null) return [];
      
      return trends.map((item) => {
        'period': item['period'] ?? '',
        'income': (item['income'] ?? 0.0).toDouble(),
        'expense': (item['expense'] ?? 0.0).toDouble(),
      }).toList();
    } catch (e) {
      return [];
    }
  }

  void clear() {
    _dashboard = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
