import 'package:flutter/material.dart';

/// A widget that handles loading, error, and success states
class LoadingStateBuilder extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final Widget child;
  final Widget? loadingWidget;
  final Widget Function(String error)? errorBuilder;
  final VoidCallback? onRetry;
  final String? emptyMessage;
  final bool isEmpty;

  const LoadingStateBuilder({
    super.key,
    required this.isLoading,
    this.error,
    required this.child,
    this.loadingWidget,
    this.errorBuilder,
    this.onRetry,
    this.emptyMessage,
    this.isEmpty = false,
  });

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (isLoading) {
      return loadingWidget ??
          const Center(
            child: CircularProgressIndicator(),
          );
    }

    // Error state
    if (error != null) {
      return errorBuilder?.call(error!) ??
          _DefaultErrorWidget(
            error: error!,
            onRetry: onRetry,
          );
    }

    // Empty state
    if (isEmpty && emptyMessage != null) {
      return Center(
        child: Text(
          emptyMessage!,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey,
              ),
        ),
      );
    }

    // Success state
    return child;
  }
}

class _DefaultErrorWidget extends StatelessWidget {
  final String error;
  final VoidCallback? onRetry;

  const _DefaultErrorWidget({
    required this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
