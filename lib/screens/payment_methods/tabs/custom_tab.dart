import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/payment_method.dart';
import '../../../providers/payment_method_details_provider.dart';
import '../../../widgets/common/payment_pie_breakdown.dart';
import '../../../widgets/common/paginated_transactions_table.dart';
import '../../../widgets/forms/create_transaction_dialog.dart';
import '../../../core/services/transaction_service.dart';

class CustomTab extends StatefulWidget {
  final PaymentMethod paymentMethod;
  final String groupId;

  const CustomTab({
    super.key,
    required this.paymentMethod,
    required this.groupId,
  });

  @override
  State<CustomTab> createState() => _CustomTabState();
}

class _CustomTabState extends State<CustomTab> {
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _hasQueried = false;

  void _quickThisMonth() {
    final now = DateTime.now();
    _fromDate = DateTime(now.year, now.month, 1);
    _toDate = DateTime(now.year, now.month + 1, 0);
    _loadCustom();
  }

  void _quickThisYear() {
    final now = DateTime.now();
    _fromDate = DateTime(now.year, 1, 1);
    _toDate = DateTime(now.year, 12, 31);
    _loadCustom();
  }

  void _loadCustom() {
    if (_fromDate == null || _toDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select both dates')));
      return;
    }

    setState(() => _hasQueried = true);
    Provider.of<PaymentMethodDetailsProvider>(
      context,
      listen: false,
    ).loadCustomTransactions(
      widget.groupId,
      widget.paymentMethod.id,
      _fromDate!,
      _toDate!,
    );
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _fromDate = picked);
  }

  Future<void> _pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _toDate = picked);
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
                child: FilledButton(
                  onPressed: _quickThisMonth,
                  child: const Text('This Month'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _quickThisYear,
                  child: const Text('This Year'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _fromDate == null
                        ? 'From'
                        : _fromDate!.toIso8601String().split('T').first,
                  ),
                  onPressed: _pickFromDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _toDate == null
                        ? 'To'
                        : _toDate!.toIso8601String().split('T').first,
                  ),
                  onPressed: _pickToDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _loadCustom, child: const Text('Query')),
          const SizedBox(height: 24),

          if (!_hasQueried)
            const Center(
              child: Text(
                'Select dates and click Query to load data',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else if (provider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (provider.customTransactions.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No transactions for this date range'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (_) => CreateTransactionDialog(
                          paymentMethod: widget.paymentMethod,
                          onCreated: (_) {
                            _loadCustom();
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
                  provider.customTransactions,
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
                          _loadCustom();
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
              transactions: provider.customTransactions,
              itemsPerPage: 20,
              onDelete: (tx) async {
                await TransactionService.deleteTransaction(tx.id);
                if (!mounted) return;
                _loadCustom();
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
                      _loadCustom();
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
