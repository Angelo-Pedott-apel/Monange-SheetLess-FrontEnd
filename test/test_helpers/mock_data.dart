/// Test data and helper functions for tests

import 'package:anual_project_2026/models/category.dart';
import 'package:anual_project_2026/models/user.dart';
import 'package:anual_project_2026/models/group.dart';
import 'package:anual_project_2026/models/payment_method.dart';

/// Mock data factory class
class MockData {
  /// Create a test category
  static Category createCategory({
    String? id,
    String? name,
    String? description,
  }) {
    return Category(
      id: id ?? '1',
      name: name ?? 'Test Category',
      description: description ?? 'Test Description',
    );
  }

  /// Create a test user
  static User createUser({
    String? id,
    String? name,
    String? email,
  }) {
    return User(
      id: id ?? '1',
      name: name ?? 'Test User',
      email: email ?? 'test@example.com',
    );
  }

  /// Create a test group
  static Group createGroup({
    String? id,
    String? name,
    String? ownerUserId,
  }) {
    return Group(
      id: id ?? '1',
      name: name ?? 'Test Group',
      ownerUserId: ownerUserId ?? '1',
    );
  }

  /// Create a test payment method
  static PaymentMethod createPaymentMethod({
    String? id,
    String? name,
    String? type,
    String? currency,
    int? closingDay,
    int? dueDay,
  }) {
    return PaymentMethod(
      id: id ?? '1',
      name: name ?? 'Test Payment',
      type: type ?? 'DEBIT_CARD',
      currency: currency ?? 'BRL',
      closingDay: closingDay,
      dueDay: dueDay,
    );
  }

  /// Mock API response for list of categories
  static Map<String, dynamic> categoriesListResponse() {
    return {
      'items': [
        {'id': 1, 'name': 'Food', 'description': 'Food expenses'},
        {'id': 2, 'name': 'Transport', 'description': 'Transport expenses'},
        {'id': 3, 'name': 'Utilities', 'description': null},
      ],
    };
  }

  /// Mock API response for single category
  static Map<String, dynamic> categoryResponse({String? id, String? name}) {
    return {
      'id': id ?? 1,
      'name': name ?? 'Test Category',
      'description': 'Test Description',
    };
  }

  /// Mock API response for user login
  static Map<String, dynamic> loginResponse() {
    return {
      'accessToken': 'test_access_token',
      'refreshToken': 'test_refresh_token',
    };
  }

  /// Mock API response for current user
  static Map<String, dynamic> userResponse({String? id, String? name, String? email}) {
    return {
      'id': id ?? 1,
      'name': name ?? 'Test User',
      'email': email ?? 'test@example.com',
    };
  }

  /// Mock API response for groups
  static Map<String, dynamic> groupsListResponse() {
    return {
      'items': [
        {'id': 1, 'name': 'Personal', 'description': 'Personal budget'},
        {'id': 2, 'name': 'Family', 'description': 'Family budget'},
      ],
    };
  }

  /// Mock API error response
  static Map<String, dynamic> errorResponse({String? message}) {
    return {
      'error': message ?? 'Test error message',
    };
  }
}
