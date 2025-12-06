/// Utility class for parsing API responses in a consistent way
/// 
/// Handles various response formats:
/// - Direct list responses
/// - Wrapped responses with 'items' key
/// - Wrapped responses with 'data' key
/// - Single object responses (converted to list)
class ApiResponseParser {
  /// Parses a dynamic API response into a list of raw JSON objects
  /// 
  /// Supports multiple response formats:
  /// ```dart
  /// // Direct array
  /// [{"id": 1}, {"id": 2}]
  /// 
  /// // Wrapped in 'items'
  /// {"items": [{"id": 1}, {"id": 2}]}
  /// 
  /// // Wrapped in 'data'
  /// {"data": [{"id": 1}, {"id": 2}]}
  /// 
  /// // Single object (converted to list)
  /// {"id": 1} -> [{"id": 1}]
  /// ```
  static List<dynamic> parseListResponse(dynamic response) {
    // Direct array response
    if (response is List) {
      return response;
    }
    
    if (response is Map) {
      // Check for common list wrapper keys
      final commonKeys = ['items', 'data', 'results', 'list'];
      
      for (final key in commonKeys) {
        if (response[key] is List) {
          return response[key] as List;
        }
      }
      
      // Check if any value in the map is a list (flexible approach)
      // This handles cases like {"categories": [...]} or {"paymentMethods": [...]}
      for (final value in response.values) {
        if (value is List) {
          return value;
        }
      }
      
      // If no list found, check if this looks like a single object with an 'id' field
      // Only wrap single objects if they have an id (to avoid wrapping error responses)
      if (response.containsKey('id')) {
        return [response];
      }
      
      // Not a valid list response - return empty
      return [];
    }
    
    // Unknown format - return empty list
    return [];
  }
}
