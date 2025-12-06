import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/import_provider.dart';

class ImportEmptyState extends StatelessWidget {
  final String itemType;
  final VoidCallback onPickFile;

  const ImportEmptyState({
    super.key,
    required this.itemType,
    required this.onPickFile,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ImportProvider>();
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.upload_file,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            Text(
              'Import $itemType',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              'Select a CSV file to preview and import $itemType',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: provider.isLoading ? null : onPickFile,
              icon: const Icon(Icons.folder_open),
              label: const Text('Select CSV File'),
            ),
          ],
        ),
      ),
    );
  }
}
