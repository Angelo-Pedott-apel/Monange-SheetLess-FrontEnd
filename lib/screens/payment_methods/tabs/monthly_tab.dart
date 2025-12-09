import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/payment_method.dart';
import '../../../providers/payment_method_details_provider.dart';
import '../../../widgets/common/payment_pie_breakdown.dart';
import '../../../widgets/common/paginated_transactions_table.dart';
import '../../../widgets/forms/create_transaction_dialog.dart';
import '../../../core/services/transaction_service.dart';

class MonthlyTab extends StatefulWidget {
  final PaymentMethod paymentMethod;
  final String groupId;

  const MonthlyTab({
    super.key,
    required this.paymentMethod,
    required this.groupId,
  });

  @override
  State<MonthlyTab> createState() => _MonthlyTabState();
}

class _MonthlyTabState extends State<MonthlyTab> {
  late int _selectedYear;
  late int _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;

    Future.microtask(() {
      if (!mounted) return;
      Provider.of<PaymentMethodDetailsProvider>(
        context,
        listen: false,
      ).loadMonthlyTransactions(
        widget.groupId,
        widget.paymentMethod.id,
        _selectedYear,
        _selectedMonth,
      );
    });
  }

  void _loadTransactions() {
    Provider.of<PaymentMethodDetailsProvider>(
      context,
      listen: false,
    ).loadMonthlyTransactions(
      widget.groupId,
      widget.paymentMethod.id,
      _selectedYear,
      _selectedMonth,
    );
  }

  Map<String, double> _calculateBreakdown(List<dynamic> txs) {
    final m = <String, double>{};
    for (final tx in txs) {
      final name = (tx.categoryName ?? 'Unknown');
      m[name] = (m[name] ?? 0.0) + (tx.amount as double);
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PaymentMethodDetailsProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButton<int>(
                  value: _selectedMonth,
                  isExpanded: true,
                  items: List.generate(12, (i) => i + 1).map((m) {
                    return DropdownMenuItem(value: m, child: Text('Month $m'));
                  }).toList(),
                  onChanged: (m) {
                    if (m != null) setState(() => _selectedMonth = m);
                    _loadTransactions();
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButton<int>(
                  value: _selectedYear,
                  isExpanded: true,
                  items: List.generate(10, (i) => DateTime.now().year - 5 + i)
                      .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                      .toList(),
                  onChanged: (y) {
                    if (y != null) setState(() => _selectedYear = y);
                    _loadTransactions();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (provider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (provider.monthlyTransactions.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No transactions for this month'),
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
            )
          else ...[
            Builder(
              builder: (context) {
                final breakdown = _calculateBreakdown(
                  provider.monthlyTransactions,
                );
                final total = breakdown.values.fold<double>(0, (s, v) => s + v);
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
            const SizedBox(height: 32),
            const Text(
              'Transactions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            PaginatedTransactionsTable(
              transactions: provider.monthlyTransactions,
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
                    transaction: tx, // Pass the transaction for editing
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
          ],
        ],
      ),
    );
  }
}
