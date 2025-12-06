/// Application-wide constants
class AppConstants {
  // Prevent instantiation
  AppConstants._();
  
  // ===== API Configuration =====
  static const String apiBaseUrl = 'http://localhost:8080/api/v1';
  static const Duration apiTimeout = Duration(seconds: 30);
  
  // ===== UI Spacing =====
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // ===== UI Sizing =====
  static const double borderRadius = 8.0;
  static const double dialogWidth = 400.0;
  static const double dialogWidthLarge = 600.0;
  static const double iconSize = 24.0;
  static const double iconSizeSmall = 16.0;
  static const double iconSizeLarge = 32.0;
  
  // ===== Messages =====
  static const String errorGeneric = 'An error occurred. Please try again.';
  static const String errorNetworkTitle = 'Network Error';
  static const String errorNetwork = 'Please check your internet connection.';
  static const String noGroupSelected = 'No group selected';
  static const String loadingMessage = 'Loading...';
  static const String noItemsFound = 'No items found';
  static const String deleteConfirmTitle = 'Confirm Delete';
  static const String deleteConfirmMessage = 'Are you sure you want to delete this item?';
  
  // ===== Button Labels =====
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String retry = 'Retry';
  static const String logout = 'Logout';
  
  // ===== Date Formats =====
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'MMM dd, yyyy';
  static const String displayDateTimeFormat = 'MMM dd, yyyy HH:mm';
  
  // ===== Validation =====
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int maxNameLength = 100;
  static const int maxDescriptionLength = 500;
  
  // ===== Animation Durations =====
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // ===== Breakpoints =====
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
}
