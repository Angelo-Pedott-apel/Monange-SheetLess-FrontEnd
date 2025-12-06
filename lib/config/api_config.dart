// ============================================================================
// CONFIG/API_CONFIG.DART - API Configuration
// ============================================================================

class ApiConfig {
  static const String baseUrl = 'http://localhost:8080/api/v1';
  
  // Auth endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String me = '$baseUrl/auth/me';
  static const String refresh = '$baseUrl/auth/refresh';
  static const String logout = '$baseUrl/auth/logout';
  
  // Groups
  static const String groups = '$baseUrl/groups';
  
  // Categories
  static const String categories = '$baseUrl/categories';
  
  // Payment Methods
  static const String paymentMethods = '$baseUrl/payment-methods';
  
  // Transactions
  static const String transactions = '$baseUrl/transactions';
  
  // Dashboard
  static const String dashboard = '$baseUrl/dashboard';
}