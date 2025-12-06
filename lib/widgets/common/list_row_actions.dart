import 'package:flutter/material.dart';
import '../forms/confirm_dialog.dart';

class ListRowActions extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final String deleteTitle;
  final String deleteContent;

  const ListRowActions({
    super.key,
    this.onEdit,
    this.onDelete,
    this.deleteTitle = 'Delete',
    this.deleteContent = 'Are you sure?'
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onEdit != null)
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: onEdit,
          ),
        if (onDelete != null)
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await showConfirmDialog(
                context: context,
                title: deleteTitle,
                message: deleteContent,
                confirmLabel: 'Delete',
                isDangerous: true,
                onConfirm: onDelete!,
              );
            },
          ),
      ],
    );
  }
}
