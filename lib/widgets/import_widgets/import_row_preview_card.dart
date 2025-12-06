import 'package:flutter/material.dart';

import '../../models/import_preview.dart';

class ImportRowPreviewCard extends StatelessWidget {
  final ImportRowPreview row;

  const ImportRowPreviewCard({
    super.key,
    required this.row,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        row.valid ? (row.duplicate ? Colors.orange : Colors.green) : Colors.red;
    final statusText = row.duplicate
        ? 'Duplicate'
        : (row.valid ? 'Valid' : 'Invalid');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        title: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Row ${row.rowNumber}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Chip(
              label: Text(statusText),
              backgroundColor: statusColor.withValues(alpha: 0.2),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            row.rawLine,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (row.errors.isNotEmpty) ...[
                  const Text(
                    'Errors:',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  ...row.errors.map((error) => Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Text('• $error', style: const TextStyle(fontSize: 12)),
                  )),
                  const SizedBox(height: 16),
                ],
                const Text(
                  'Parsed Data:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...row.parsed.entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Text(
                        '${entry.key}:',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entry.value?.toString() ?? 'null',
                          style: const TextStyle(color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
