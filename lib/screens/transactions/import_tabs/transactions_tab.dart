import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/import_provider.dart';
import '../../../core/utils/dialog_helpers.dart';
import '../../../core/utils/file_picker_compat.dart';
import '../../../widgets/import_widgets/import_empty_state.dart';
import '../../../widgets/import_widgets/import_error_state.dart';
import '../../../widgets/import_widgets/import_file_info_card.dart';
import '../../../widgets/import_widgets/import_row_preview_card.dart';
import '../../../widgets/import_widgets/import_action_buttons.dart';

class TransactionsTab extends StatefulWidget {
  final String groupId;

  const TransactionsTab({
    super.key,
    required this.groupId,
  });

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  List<int>? _currentFileBytes;
  String? _currentFileName;

  Future<void> _pickAndPreviewFile() async {
    try {
      final result = await pickFileCompat();

      if (result != null && result['bytes'] != null) {
        final fileBytes = result['bytes'] as Uint8List;
        final fileName = result['name'] as String;

        setState(() {
          _currentFileBytes = fileBytes;
          _currentFileName = fileName;
        });

        if (mounted) {
          final provider = context.read<ImportProvider>();
          await provider.previewTransactionsCSV(
            fileBytes,
            fileName,
            widget.groupId,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        DialogHelpers.showError(context, 'Error picking file: $e');
      }
    }
  }

  Future<void> _commitImport() async {
    if (_currentFileBytes == null || _currentFileName == null) return;

    final provider = context.read<ImportProvider>();

    try {
      await provider.commitTransactionsCSV(
        _currentFileBytes!,
        _currentFileName!,
        widget.groupId,
        allOrNothing: false, // Managed by ImportActionButtons widget
      );

      if (mounted) {
        DialogHelpers.showSuccess(context, 'Transactions imported successfully!');
        provider.clearPreview();
        setState(() {
          _currentFileBytes = null;
          _currentFileName = null;
        });
      }
    } catch (e) {
      if (mounted) {
        DialogHelpers.showError(context, 'Error committing import: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ImportProvider>(
      builder: (context, provider, _) {
        if (provider.currentPreview == null) {
          return ImportEmptyState(
            itemType: 'Transactions',
            onPickFile: _pickAndPreviewFile,
          );
        }

        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return ImportErrorState(
            onReset: () {
              provider.clearPreview();
              setState(() {
                _currentFileBytes = null;
                _currentFileName = null;
              });
            },
          );
        }

        final preview = provider.currentPreview!;

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              ImportFileInfoCard(preview: preview),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: preview.rows.length,
                  itemBuilder: (context, index) {
                    return ImportRowPreviewCard(row: preview.rows[index]);
                  },
                ),
              ),
              const SizedBox(height: 16),
              ImportActionButtons(
                preview: preview,
                isLoading: provider.isLoading,
                itemType: 'transactions',
                onCancel: () {
                  provider.clearPreview();
                  setState(() {
                    _currentFileBytes = null;
                    _currentFileName = null;
                  });
                },
                onConfirmImport: _commitImport,
              ),
            ],
          ),
        );
      },
    );
  }
}
