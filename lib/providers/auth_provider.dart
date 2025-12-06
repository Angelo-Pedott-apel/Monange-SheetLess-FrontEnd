

import 'package:anual_project_2026/config/api_config.dart';
import 'package:anual_project_2026/models/user.dart';
import 'package:anual_project_2026/core/services/api_service.dart';
import 'package:flutter/material.dart';

/// Phase 2D: Split responsibilities - AuthProvider now only handles authentication
/// Group management moved to GroupProvider for better separation of concerns
class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    await ApiService.loadTokens();
    if (ApiService.getAccessToken() != null) {
      await fetchCurrentUser();
      // Phase 2D: Group loading moved to GroupProvider
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(
        ApiConfig.login,
        {'email': email, 'password': password},
      );

      await ApiService.setTokens(
        response['accessToken'],
        response['refreshToken'],
      );

      await fetchCurrentUser();
      // Phase 2D: Group loading moved to GroupProvider

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
  String name,
  String email,
  String password, {
  bool generateDefaultCategories = true,
  bool generateDefaultPaymentMethods = true,
}) async {
  _isLoading = true;
  _error = null;
  notifyListeners();

  try {
    final response = await ApiService.post(
      ApiConfig.register,
      {
        'name': name,
        'email': email,
        'password': password,
        'generateDefaultCategories': generateDefaultCategories,
        'generateDefaultPaymentMethods': generateDefaultPaymentMethods
      },
    );

    await ApiService.setTokens(
      response['accessToken'],
      response['refreshToken'],
    );

    await fetchCurrentUser();
    // Phase 2D: Group loading moved to GroupProvider

    _isLoading = false;
    notifyListeners();
    return true;
  } catch (e) {
    _error = e.toString();
    _isLoading = false;
    notifyListeners();
    return false;
  }
}

  Future<void> fetchCurrentUser() async {
    try {
      final response = await ApiService.get(ApiConfig.me);
      _user = User.fromJson(response);
      ApiService.setCurrentUser(_user!.id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Phase 2D: fetchGroups() and setCurrentGroup() moved to GroupProvider

  Future<void> logout() async {
    try {
      await ApiService.post(ApiConfig.logout, {});
    } catch (e) {
      // Ignore logout errors
    } finally {
      await ApiService.clearTokens();
      _user = null;
      // Phase 2D: Group clearing handled by GroupProvider
      notifyListeners();
    }
  }
}
