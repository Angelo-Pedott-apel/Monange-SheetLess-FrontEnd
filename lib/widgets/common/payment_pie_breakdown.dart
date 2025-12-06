import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PaymentPieBreakdown extends StatelessWidget {
  final Map<String, double> breakdown;
  final double total;
  final VoidCallback? onCreate;
  final bool showCreateButton;

  const PaymentPieBreakdown({
    super.key,
    required this.breakdown,
    required this.total,
    this.onCreate,
    this.showCreateButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 900;

      final chart = Column(
        children: [
          SizedBox(
            height: 300,
            child: PieChart(
              PieChartData(
                sections: _generatePieSections(breakdown),
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Total: \$${total.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      );

      final breakdownList = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Category Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...breakdown.entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Expanded(child: Text(e.key)), Text('\$${e.value.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))],
                ),
              )),
          if (showCreateButton) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('New Transaction'),
                onPressed: onCreate,
              ),
            )
          ]
        ],
      );

      if (isWide) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 1, child: chart),
            const SizedBox(width: 32),
            Expanded(flex: 1, child: breakdownList),
          ],
        );
      }

      return Column(children: [chart, const SizedBox(height: 24), breakdownList]);
    });
  }

  List<PieChartSectionData> _generatePieSections(Map<String, double> breakdown) {
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.cyan,
      Colors.pink,
      Colors.amber,
    ];

    final total = breakdown.values.fold<double>(0, (s, v) => s + v);
    int i = 0;
    return breakdown.entries.map((e) {
      final sec = PieChartSectionData(
        value: e.value,
        title: total > 0 ? '${((e.value / total) * 100).toStringAsFixed(1)}%' : '',
        color: colors[i % colors.length],
        radius: 100,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
      i++;
      return sec;
    }).toList();
  }
}
