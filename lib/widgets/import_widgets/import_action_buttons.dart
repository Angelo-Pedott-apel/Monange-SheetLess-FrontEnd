import 'package:flutter/material.dart';

import '../../models/import_preview.dart';
import '../forms/confirm_dialog.dart';

class ImportActionButtons extends StatefulWidget {
  final ImportPreview preview;
  final bool isLoading;
  final String itemType;
  final VoidCallback onCancel;
  final VoidCallback onConfirmImport;

  const ImportActionButtons({
    super.key,
    required this.preview,
    required this.isLoading,
    required this.itemType,
    required this.onCancel,
    required this.onConfirmImport,
  });

  @override
  State<ImportActionButtons> createState() => _ImportActionButtonsState();
}

class _ImportActionButtonsState extends State<ImportActionButtons> {
  bool allOrNothing = false;

  @override
  Widget build(BuildContext context) {
    final hasInvalidRows = widget.preview.invalidRows > 0;

    return Column(
      children: [
        if (hasInvalidRows)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: CheckboxListTile(
              title: const Text('All or Nothing (fail if any invalid rows)'),
              value: allOrNothing,
              onChanged: (value) {
                setState(() {
                  allOrNothing = value ?? false;
                });
              },
            ),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: widget.onCancel,
                icon: const Icon(Icons.clear),
                label: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: widget.isLoading
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (_) => ConfirmDialog(
                            title: 'Confirm Import',
                            message:
                                'Are you sure you want to import ${widget.preview.validRows} valid ${widget.itemType}?${hasInvalidRows ? '\n\n⚠️ ${widget.preview.invalidRows} invalid rows will be skipped.' : ''}',
                            confirmLabel: 'Import',
                            onConfirm: widget.onConfirmImport,
                          ),
                        );
                      },
                icon: const Icon(Icons.cloud_upload),
                label: const Text('Import'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
