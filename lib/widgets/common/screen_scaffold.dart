import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:anual_project_2026/widgets/common/top_bar.dart';

class ScreenScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool showAddButton;
  final VoidCallback? onAdd;
  final IconData addIcon;
  final bool showBackButton;
  final VoidCallback? onBack;

  const ScreenScaffold({
    super.key,
    required this.title,
    required this.body,
    this.showAddButton = false,
    this.onAdd,
    this.addIcon = Icons.add,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: onBack ?? () => context.pop(),
              )
            : null,
        title: Text(title),
        actions: [
          const TopBar(),
          if (showAddButton)
            IconButton(icon: Icon(addIcon), onPressed: onAdd),
        ],
      ),
      body: body,
    );
  }
}
