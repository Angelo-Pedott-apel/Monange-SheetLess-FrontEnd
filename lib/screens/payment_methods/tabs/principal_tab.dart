import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/payment_method.dart';
import '../../../providers/payment_method_details_provider.dart';
import '../../../providers/group_provider.dart';
import '../../../widgets/common/payment_pie_breakdown.dart';
import '../../../widgets/forms/create_transaction_dialog.dart';

class PrincipalTab extends StatelessWidget {
  final PaymentMethod paymentMethod;

  const PrincipalTab({super.key, required this.paymentMethod});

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
    if (provider.isLoading) return const Center(child: CircularProgressIndicator());
    
    if (provider.allTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No transactions for this payment method'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                final groupProv = Provider.of<GroupProvider>(context, listen: false);
                showDialog(
                  context: context,
                  builder: (_) => CreateTransactionDialog(
                    paymentMethod: paymentMethod,
                    onCreated: (_) {
                      if (groupProv.selectedGroup != null) {
                        Provider.of<PaymentMethodDetailsProvider>(context, listen: false)
                            .loadAllTransactionsForPaymentMethod(groupProv.selectedGroup!.id, paymentMethod.id);
                      }
                    },
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Transaction'),
            ),
          ],
        ),
      );
    }

    final breakdown = _calculateBreakdown(provider.allTransactions);
    final total = breakdown.values.fold<double>(0, (s, v) => s + v);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: PaymentPieBreakdown(
        breakdown: breakdown,
        total: total,
        showCreateButton: true,
        onCreate: () {
          final groupProv = Provider.of<GroupProvider>(context, listen: false);
          showDialog(
            context: context,
            builder: (_) => CreateTransactionDialog(paymentMethod: paymentMethod, onCreated: (_) {
              if (groupProv.selectedGroup != null) {
                Provider.of<PaymentMethodDetailsProvider>(context, listen: false)
                    .loadAllTransactionsForPaymentMethod(groupProv.selectedGroup!.id, paymentMethod.id);
              }
            }),
          );
        },
      ),
    );
  }
}
