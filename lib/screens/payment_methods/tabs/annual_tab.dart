import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/payment_method.dart';
import '../../../providers/payment_method_details_provider.dart';
import '../../../widgets/common/payment_pie_breakdown.dart';
import '../../../widgets/common/paginated_transactions_table.dart';
import '../../../widgets/forms/create_transaction_dialog.dart';
import '../../../core/services/transaction_service.dart';

class AnnualTab extends StatefulWidget {
  final PaymentMethod paymentMethod;
  final String groupId;

  const AnnualTab({
    super.key,
    required this.paymentMethod,
    required this.groupId,
  });

  @override
  State<AnnualTab> createState() => _AnnualTabState();
}

class _AnnualTabState extends State<AnnualTab> {
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    _selectedYear = DateTime.now().year;

    Future.microtask(() {
      if (!mounted) return;
      Provider.of<PaymentMethodDetailsProvider>(
        context,
        listen: false,
      ).loadAnnualTransactions(
        widget.groupId,
        widget.paymentMethod.id,
        _selectedYear,
      );
    });
  }

  void _loadTransactions() {
    Provider.of<PaymentMethodDetailsProvider>(
      context,
      listen: false,
    ).loadAnnualTransactions(
      widget.groupId,
      widget.paymentMethod.id,
      _selectedYear,
    );
  }

  Map<String, double> _calculateBreakdown(List<dynamic> txs) {
    final m = <String, double>{};
    for (final tx in txs) {
      final name = tx.categoryName ?? 'Unknown';
      m[name] = (m[name] ?? 0) + (tx.amount as double);
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PaymentMethodDetailsProvider>();

    return CustomScrollView(
      slivers: [
        // Year selector dropdown
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          sliver: SliverToBoxAdapter(
            child: DropdownButton<int>(
              value: _selectedYear,
              isExpanded: true,
              items: List.generate(10, (i) => DateTime.now().year - 5 + i)
                  .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                  .toList(),
              onChanged: (y) {
                if (y != null) {
                  setState(() => _selectedYear = y);
                  _loadTransactions();
                }
              },
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        if (provider.isLoading)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (provider.annualTransactions.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No transactions for this year'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => CreateTransactionDialog(
                          paymentMethod: widget.paymentMethod,
                          onCreated: (_) {
                            _loadTransactions();
                            // Reload principal tab data to keep it in sync
                            Provider.of<PaymentMethodDetailsProvider>(
                              context,
                              listen: false,
                            ).loadAllTransactionsForPaymentMethod(
                              widget.groupId,
                              widget.paymentMethod.id,
                            );
                          },
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Transaction'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Builder(
                builder: (context) {
                  final breakdown = _calculateBreakdown(
                    provider.annualTransactions,
                  );
                  final total = breakdown.values.fold<double>(
                    0,
                    (sum, v) => sum + v,
                  );

                  return PaymentPieBreakdown(
                    breakdown: breakdown,
                    total: total,
                    showCreateButton: true,
                    onCreate: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => CreateTransactionDialog(
                          paymentMethod: widget.paymentMethod,
                          onCreated: (_) {
                            _loadTransactions();
                            // Reload principal tab data to keep it in sync
                            Provider.of<PaymentMethodDetailsProvider>(
                              context,
                              listen: false,
                            ).loadAllTransactionsForPaymentMethod(
                              widget.groupId,
                              widget.paymentMethod.id,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: const SliverToBoxAdapter(
              child: Text(
                'Transactions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: PaginatedTransactionsTable(
                transactions: provider.annualTransactions,
                itemsPerPage: 20,
                onDelete: (tx) async {
                  await TransactionService.deleteTransaction(tx.id);
                  if (!mounted) return;
                  _loadTransactions();
                  // Reload principal tab data to keep it in sync
                  Provider.of<PaymentMethodDetailsProvider>(
                    context,
                    listen: false,
                  ).loadAllTransactionsForPaymentMethod(
                    widget.groupId,
                    widget.paymentMethod.id,
                  );
                },
                onEdit: (tx) async {
                  await showDialog(
                    context: context,
                    builder: (_) => CreateTransactionDialog(
                      paymentMethod: widget.paymentMethod,
                      transaction: tx,
                      onCreated: (_) {
                        _loadTransactions();
                        // Reload principal tab data to keep it in sync
                        Provider.of<PaymentMethodDetailsProvider>(
                          context,
                          listen: false,
                        ).loadAllTransactionsForPaymentMethod(
                          widget.groupId,
                          widget.paymentMethod.id,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ],
    );
  }
}
