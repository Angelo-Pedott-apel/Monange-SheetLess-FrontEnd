import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/list_row_actions.dart';
import '../../widgets/common/screen_scaffold.dart';
import '../../widgets/common/loading_state_builder.dart';
import '../../models/category.dart';
import '../../core/mixins/provider_init_mixin.dart';
import '../../core/utils/dialog_helpers.dart';

/// EXAMPLE: Refactored CategoriesScreen using new utilities
///
/// This is a demonstration of how the new architecture improvements
/// can be applied to existing screens. Compare this with the original
/// categories_screen.dart to see the differences.
///
/// Key improvements:
/// 1. Uses ProviderInitMixin instead of manual Future.microtask
/// 2. Uses LoadingStateBuilder for state management
/// 3. Uses DialogHelpers for showing dialogs and messages
/// 4. More concise and readable code
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with ProviderInitMixin {
  // Using mixin - no need to override initState!
  @override
  void onProviderInit() {
    final group = context.read<GroupProvider>().selectedGroup;
    if (group != null) {
      context.read<CategoriesProvider>().loadCategories(group.id);
    }
  }

  Future<void> _openForm({Category? cat}) async {
    final groupId = context.read<GroupProvider>().selectedGroupId;
    if (groupId == null) {
      DialogHelpers.showError(context, 'No group selected');
      return;
    }

    await showDialog(
      context: context,
      builder: (dialogContext) => CategoryForm(category: cat, groupId: groupId),
    );

    // Reload categories after dialog closes
    if (mounted) {
      context.read<CategoriesProvider>().loadCategories(groupId);
    }
  }

  Future<void> _deleteCategory(Category cat) async {
    // Store context-dependent references before async operations
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final provider = context.read<CategoriesProvider>();
    
    final confirmed = await DialogHelpers.showConfirmation(
      context: context,
      title: 'Delete Category',
      message: 'Are you sure you want to delete ${cat.name}?',
      confirmLabel: 'Delete',
      isDangerous: true,
    );

    if (!confirmed) return;

    try {
      await provider.deleteCategory(cat.id);
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('Category deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('Failed to delete category: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoriesProvider>();

    return ScreenScaffold(
      title: 'Categories',
      showBackButton: true,
      onBack: () => Navigator.of(context).pop(),
      body: LoadingStateBuilder(
        isLoading: provider.isLoading,
        error: provider.error,
        isEmpty: provider.categories.isEmpty,
        emptyMessage: 'No categories found',
        onRetry: () {
          final groupId = context.read<GroupProvider>().selectedGroupId;
          if (groupId != null) {
            provider.loadCategories(groupId);
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Create New Category'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.categories.length,
                itemBuilder: (_, i) {
                  final cat = provider.categories[i];
                  return ListTile(
                    title: Text(cat.name),
                    subtitle: Text(cat.description ?? ""),
                    trailing: ListRowActions(
                      onEdit: () => _openForm(cat: cat),
                      onDelete: () => _deleteCategory(cat),
                      deleteTitle: 'Delete Category',
                      deleteContent:
                          'Are you sure you want to delete ${cat.name}?',
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------ CATEGORY FORM ------------------
// (Form dialog remains the same as original)

class CategoryForm extends StatefulWidget {
  final Category? category;
  final String groupId;

  const CategoryForm({super.key, this.category, required this.groupId});

  @override
  State<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<CategoryForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController description;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.category?.name ?? "");
    description = TextEditingController(
      text: widget.category?.description ?? "",
    );
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CategoriesProvider>();
    final groupId = widget.groupId;

    final cat = Category(
      id: widget.category?.id ?? '',
      name: name.text,
      description: description.text.isEmpty ? null : description.text,
    );

    try {
      if (widget.category == null) {
        await provider.addCategory(cat, groupId);
      } else {
        await provider.updateCategory(widget.category!.id, cat);
      }
      if (mounted) {
        Navigator.pop(context);
        DialogHelpers.showSuccess(
          context,
          widget.category == null
              ? 'Category created successfully'
              : 'Category updated successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        DialogHelpers.showError(context, 'Failed to save category: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? "New Category" : "Edit Category"),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: "Name"),
              validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
            ),
            TextFormField(
              controller: description,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(onPressed: _save, child: const Text("Save")),
      ],
    );
  }
}
