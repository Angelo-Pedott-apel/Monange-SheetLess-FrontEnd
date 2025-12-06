import 'package:flutter/material.dart';

/// Centralized confirmation dialog widget.
/// Shows a title, message, and two action buttons (Cancel, Confirm).
class ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final bool isDangerous; // Red button if true

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    required this.onConfirm,
    this.onCancel,
    this.isDangerous = false,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onCancel?.call();
          },
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm.call();
          },
          style: TextButton.styleFrom(
            foregroundColor: isDangerous ? Colors.red : null,
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

/// Helper function to show a confirmation dialog.
Future<void> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  required VoidCallback onConfirm,
  VoidCallback? onCancel,
  bool isDangerous = false,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      onConfirm: onConfirm,
      onCancel: onCancel,
      isDangerous: isDangerous,
    ),
  );
}
