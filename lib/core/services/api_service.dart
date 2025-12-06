import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String? _accessToken;
  static String? _currentGroupId;
  static String? _currentUserId;
  static String? _currentPaymentMethodId;
  static String? _apiBaseUrl;

  // Default base URL
  static const String _defaultBaseUrl = 'http://localhost:8080/api/v1';

  /// Initialize the API base URL from environment or shared preferences
  /// Call this at app startup
  static Future<void> initializeBaseUrl() async {
    // Try to get from environment variables (loaded from .env via flutter_dotenv)
    String? envUrl = dotenv.env['API_BASE_URL'];
    if (envUrl != null && envUrl.isNotEmpty) {
      _apiBaseUrl = envUrl;
      return;
    }

    // Try to get from SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString('API_BASE_URL');
      if (stored != null && stored.isNotEmpty) {
        _apiBaseUrl = stored;
        return;
      }
    } catch (e) {
      // ignore errors
    }

    // Fall back to default
    _apiBaseUrl = _defaultBaseUrl;
  }

  /// Get the API base URL (synchronous)
  /// Returns the cached URL or default if not initialized
  static String getBaseUrl() {
    return _apiBaseUrl ?? _defaultBaseUrl;
  }

  /// Set the API base URL programmatically
  static Future<void> setBaseUrl(String url) async {
    _apiBaseUrl = url;
    // Also save to SharedPreferences for persistence
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('API_BASE_URL', url);
    } catch (e) {
      // ignore errors
    }
  }

  static String? getCurrentGroupID() {
    return _currentGroupId;
  }

  static String? getAccessToken() {
    return _accessToken;
  }

  static Future<void> setTokens(String accessToken, String refreshToken) async {
    _accessToken = accessToken;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', accessToken);
    await prefs.setString('refreshToken', refreshToken);
  }

  static Future<void> loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('accessToken');
  }

  static Future<void> clearTokens() async {
    _accessToken = null;
    _currentGroupId = null;
    _currentUserId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
  }

  static void setCurrentGroup(String groupId) {
    _currentGroupId = groupId;
  }

  static void setCurrentUser(String userId) {
    _currentUserId = userId;
  }

  static void setCurrentPaymentMethod(String paymentMethodId) {
    _currentPaymentMethodId = paymentMethodId;
  }

  static void clearCurrentPaymentMethod() {
    _currentPaymentMethodId = null;
  }

  static Map<String, String> _getHeaders({bool includeGroupId = false}) {
    final headers = {'Content-Type': 'application/json'};

    if (_accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }

    if (includeGroupId && _currentGroupId != null) {
      headers['X-Group-Id'] = _currentGroupId!;
    }

    if (_currentUserId != null) {
      headers['X-User-Id'] = _currentUserId!;
    }

    if (_currentPaymentMethodId != null) {
      headers['X-Payment-Method-Id'] = _currentPaymentMethodId!;
    }

    return headers;
  }

  static Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body, {
    bool includeGroupId = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _getHeaders(includeGroupId: includeGroupId),
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          jsonDecode(response.body)['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<dynamic> get(String url, {bool includeGroupId = false}) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: _getHeaders(includeGroupId: includeGroupId),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          jsonDecode(response.body)['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> delete(String url, {bool includeGroupId = false}) async {
    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: _getHeaders(includeGroupId: includeGroupId),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          jsonDecode(response.body)['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> put(
    String url,
    Map<String, dynamic> body, {
    bool includeGroupId = false,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: _getHeaders(includeGroupId: includeGroupId),
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          jsonDecode(response.body)['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> uploadMultipart(
    String url,
    String fileParamName,
    List<int> fileBytes,
    String fileName,
    Map<String, String> queryParameters, {
    bool includeGroupId = false,
  }) async {
    try {
      final uri = Uri.parse(url).replace(queryParameters: queryParameters);
      final request = http.MultipartRequest('POST', uri);

      final headers = _getHeaders(includeGroupId: includeGroupId);
      headers.remove('Content-Type'); 
      request.headers.addAll(headers);

      request.files.add(
        http.MultipartFile.fromBytes(
          fileParamName,
          fileBytes,
          filename: fileName,
        ),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(responseBody);
      } else {
        throw Exception(
          jsonDecode(responseBody)['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
