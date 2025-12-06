import 'package:flutter/material.dart';

/// Widget to display payment method totals in a clean list format
/// 
/// Extracted from dashboard screen to improve separation of concerns.
class PaymentMethodsList extends StatelessWidget {
  final List<Map<String, dynamic>> paymentMethodTotals;
  final String currencySymbol;

  const PaymentMethodsList({
    super.key,
    required this.paymentMethodTotals,
    this.currencySymbol = '\$',
  });

  @override
  Widget build(BuildContext context) {
    if (paymentMethodTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'No payment methods data available',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Methods Breakdown',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...paymentMethodTotals.map((methodData) {
              final method = methodData['method'] as String;
              final amount = methodData['amount'] as double;
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        method,
                        style: Theme.of(context).textTheme.bodyLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '$currencySymbol${amount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: amount < 0 ? Colors.red : Colors.green,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
