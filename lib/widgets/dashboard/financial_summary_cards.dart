import 'package:flutter/material.dart';

/// Widget to display financial summary cards (Income, Expenses, Balance)
/// 
/// Extracted from dashboard screen for reusability.
class FinancialSummaryCards extends StatelessWidget {
  final double totalIncome;
  final double totalExpenses;
  final double netBalance;
  final String currencySymbol;

  const FinancialSummaryCards({
    super.key,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netBalance,
    this.currencySymbol = '\$',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: 'Income',
            amount: totalIncome,
            color: Colors.green,
            icon: Icons.trending_up,
            currencySymbol: currencySymbol,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: 'Expenses',
            amount: totalExpenses,
            color: Colors.red,
            icon: Icons.trending_down,
            currencySymbol: currencySymbol,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: 'Balance',
            amount: netBalance,
            color: netBalance >= 0 ? Colors.blue : Colors.orange,
            icon: Icons.account_balance_wallet,
            currencySymbol: currencySymbol,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final IconData icon;
  final String currencySymbol;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$currencySymbol${amount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
