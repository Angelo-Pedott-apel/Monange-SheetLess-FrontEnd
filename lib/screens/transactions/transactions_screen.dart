import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/transactions_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/payment_methods_provider.dart';
import '../../providers/group_provider.dart';

import '../../widgets/common/screen_scaffold.dart';
import '../../widgets/common/paginated_transactions_table.dart';
import '../../widgets/forms/create_transaction_dialog.dart';
import '../../core/services/transaction_service.dart';
import '../../core/mixins/provider_init_mixin.dart';
import '../../widgets/common/loading_state_builder.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with ProviderInitMixin {
  @override
  void onProviderInit() {
    final group = context.read<GroupProvider>().selectedGroup;
    final categoriesProvider = context.read<CategoriesProvider>();
    final paymentMethodsProvider = context.read<PaymentMethodsProvider>();
    final transactionsProvider = context.read<TransactionsProvider>();

    _loadInitialData(
      group,
      categoriesProvider,
      paymentMethodsProvider,
      transactionsProvider,
    );
  }

  Future<void> _loadInitialData(
    dynamic group,
    dynamic categoriesProvider,
    dynamic paymentMethodsProvider,
    dynamic transactionsProvider,
  ) async {
    final groupProvider = context.read<GroupProvider>();
    if (group != null && groupProvider.selectedGroup != null) {
      await groupProvider.selectGroupAndLoadData(groupProvider.selectedGroup!);
    }
    await transactionsProvider.loadTransactions();
  }

  Future<void> _reload() async {
    await context.read<TransactionsProvider>().loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionsProvider>();
    final catProvider = context.watch<CategoriesProvider>();
    final payProvider = context.watch<PaymentMethodsProvider>();

    final isLoading =
        catProvider.isLoading || payProvider.isLoading || txProvider.isLoading;

    return ScreenScaffold(
      title: "Transactions",
      showBackButton: true,
      onBack: () => Navigator.pop(context),
      body: LoadingStateBuilder(
        isLoading: isLoading,
        error: txProvider.error,
        isEmpty: txProvider.transactions.isEmpty,
        emptyMessage: 'No transactions found',
        onRetry: _reload,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        await showDialog(
                          context: context,
                          builder: (dialogContext) => CreateTransactionDialog(
                            onCreated: (_) => _reload(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create New Transaction'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "All Transactions",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _reload,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: PaginatedTransactionsTable(
                  transactions: txProvider.transactions,
                  itemsPerPage: 25,
                  onDelete: (tx) async {
                    await TransactionService.deleteTransaction(
                      tx.id,
                    ).then((_) => _reload());
                  },
                  onEdit: (tx) async {
                    await showDialog(
                      context: context,
                      builder: (dialogContext) => CreateTransactionDialog(
                        transaction: tx,
                        onCreated: (_) => _reload(),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 64)),
          ],
        ),
      ),
    );
  }
}
