import 'package:flutter/material.dart';
import 'navigation_sidebar.dart';

void main() {
  runApp(const _PreviewApp());
}

class _PreviewApp extends StatelessWidget {
  const _PreviewApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('NavigationSidebar Preview')),
        body: Row(
          children: const [
            NavigationSidebar(),
            Expanded(
              child: Center(
                child: Text('Main content area'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
