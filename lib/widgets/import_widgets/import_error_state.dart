import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/import_provider.dart';

class ImportErrorState extends StatelessWidget {
  final VoidCallback onReset;

  const ImportErrorState({
    super.key,
    required this.onReset,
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
              provider.error ?? 'An unknown error occurred',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onReset,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
