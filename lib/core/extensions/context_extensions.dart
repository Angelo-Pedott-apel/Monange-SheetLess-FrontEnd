import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Extension methods for BuildContext to simplify common operations
extension ContextExtensions on BuildContext {
  // ===== Provider Extensions =====

  /// Safely read a provider only if context is mounted
  T? readSafe<T>() {
    if (!mounted) return null;
    try {
      return read<T>();
    } catch (e) {
      return null;
    }
  }

  /// Safely watch a provider only if context is mounted
  T? watchSafe<T>() {
    if (!mounted) return null;
    try {
      return watch<T>();
    } catch (e) {
      return null;
    }
  }

  // ===== Navigation Extensions =====

  /// Pop the current route if possible
  void popSafe() {
    if (mounted && Navigator.canPop(this)) {
      Navigator.pop(this);
    }
  }

  /// Push a new route
  Future<T?> pushRoute<T>(Widget page) {
    return Navigator.push<T>(
      this,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  /// Replace the current route
  Future<T?> replaceRoute<T>(Widget page) {
    return Navigator.pushReplacement<T, void>(
      this,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  // ===== Snackbar Extensions =====

  /// Show an error message
  void showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// Show a success message
  void showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// Show an info message
  void showInfo(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ===== Theme Extensions =====

  /// Get the current theme
  ThemeData get theme => Theme.of(this);

  /// Get the current text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Get the current color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  // ===== MediaQuery Extensions =====

  /// Get screen size
  Size get screenSize => MediaQuery.of(this).size;

  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if device is mobile (width < 600)
  bool get isMobile => screenWidth < 600;

  /// Check if device is tablet (600 <= width < 1200)
  bool get isTablet => screenWidth >= 600 && screenWidth < 1200;

  /// Check if device is desktop (width >= 1200)
  bool get isDesktop => screenWidth >= 1200;

  /// Get safe area padding
  EdgeInsets get safeAreaPadding => MediaQuery.of(this).padding;

  /// Get view insets (keyboard height, etc)
  EdgeInsets get viewInsets => MediaQuery.of(this).viewInsets;
}
