import 'package:flutter/material.dart';

/// Mixin to handle safe provider initialization in initState
/// 
/// This mixin abstracts the common pattern of using Future.microtask
/// to safely access inherited widgets in initState.
/// 
/// Usage:
/// ```dart
/// class _MyScreenState extends State<MyScreen> with ProviderInitMixin {
///   @override
///   void onProviderInit() {
///     final provider = context.read<MyProvider>();
///     provider.loadData();
///   }
/// }
/// ```
mixin ProviderInitMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      onProviderInit();
    });
  }

  /// Override this method to initialize providers safely
  /// 
  /// This method is called after the first frame is built,
  /// so it's safe to access context and inherited widgets.
  void onProviderInit();
}

/// Mixin to handle safe async operations with mounted checks
/// 
/// Provides helper methods for executing async operations
/// that need to check if the widget is still mounted.
mixin SafeAsyncMixin<T extends StatefulWidget> on State<T> {
  /// Execute an async operation and check mounted state after
  Future<void> executeIfMounted(Future<void> Function() operation) async {
    await operation();
    if (!mounted) return;
  }

  /// Execute an async operation and run callback if still mounted
  Future<void> executeWithCallback(
    Future<void> Function() operation,
    VoidCallback callback,
  ) async {
    await operation();
    if (!mounted) return;
    callback();
  }

  /// Execute an async operation and show success message if still mounted
  Future<void> executeWithSuccess(
    Future<void> Function() operation,
    String successMessage,
  ) async {
    await operation();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(successMessage)),
    );
  }

  /// Execute an async operation and show error message on failure
  Future<void> executeWithErrorHandling(
    Future<void> Function() operation, {
    String? errorMessage,
  }) async {
    try {
      await operation();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage ?? 'An error occurred: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
