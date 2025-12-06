import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/group_provider.dart';
import '../../widgets/common/screen_scaffold.dart';
import 'import_tabs/categories_tab.dart';
import 'import_tabs/payment_methods_tab.dart';
import 'import_tabs/transactions_tab.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Ensure groups are loaded when this screen is opened. If the app
    // navigated here before GroupProvider had a chance to load groups
    // (for example, when navigating directly to /import), trigger
    // a load so `selectedGroup` becomes available if possible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final groupProvider = context.read<GroupProvider>();
        if (groupProvider.groups.isEmpty || groupProvider.selectedGroup == null) {
          groupProvider.loadGroups().catchError((e) {});
        }
      } catch (e) {
        // If GroupProvider is not available in the ancestor tree, ignore.
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final group = context.watch<GroupProvider>().selectedGroup;

    if (group == null) {
      return ScreenScaffold(
        title: 'Import Data',
        showBackButton: true,
        onBack: () => Navigator.of(context).pop(),
        body: const Center(
          child: Text('No group selected'),
        ),
      );
    }

    return ScreenScaffold(
      title: 'Import Data',
      showBackButton: true,
      onBack: () => Navigator.of(context).pop(),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Categories'),
              Tab(text: 'Payment Methods'),
              Tab(text: 'Transactions'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                CategoriesTab(groupId: group.id),
                PaymentMethodsTab(groupId: group.id),
                TransactionsTab(groupId: group.id),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
