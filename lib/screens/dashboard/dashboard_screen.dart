
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/top_bar.dart';
import '../../providers/dashboard_provider.dart';
import '../../core/mixins/provider_init_mixin.dart';
import '../../widgets/common/loading_state_builder.dart';
import '../../widgets/dashboard/payment_methods_list.dart';
import '../../widgets/dashboard/financial_summary_cards.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with ProviderInitMixin {
  DateTimeRange? _selectedRange;

  @override
  void onProviderInit() {
    final groupProvider = context.read<GroupProvider>();
    if (groupProvider.groups.isEmpty) {
      groupProvider.loadGroups();
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (range != null) {
      setState(() => _selectedRange = range);
      _loadDashboard();
    }
  }

  void _loadDashboard() {
    final groupProvider = context.read<GroupProvider>();
    final dashboardProvider = context.read<DashboardProvider>();

    if (groupProvider.selectedGroup == null || _selectedRange == null) return;

    final groupId = groupProvider.selectedGroup!.id;

    final from = _selectedRange!.start.toIso8601String().split("T").first;
    final to = _selectedRange!.end.toIso8601String().split("T").first;

    dashboardProvider.loadDashboard(groupId: groupId, from: from, to: to);
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = context.watch<GroupProvider>();
    final dashboardProvider = context.watch<DashboardProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard"), actions: const [TopBar()]),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField(
              initialValue: groupProvider.selectedGroup,
              decoration: const InputDecoration(
                labelText: 'Select Group',
                border: OutlineInputBorder(),
              ),
              items: groupProvider.groups
                  .map((g) => DropdownMenuItem(value: g, child: Text(g.name)))
                  .toList(),
              onChanged: (group) {
                if (group != null) {
                  groupProvider.selectGroup(group);
                  _loadDashboard();
                }
              },
            ),
            const SizedBox(height: 16),

            OutlinedButton.icon(
              icon: const Icon(Icons.date_range),
              label: Text(
                _selectedRange == null
                    ? "Select Date Range"
                    : "${_selectedRange!.start.toString().split(' ').first} → ${_selectedRange!.end.toString().split(' ').first}",
              ),
              onPressed: _pickDateRange,
            ),

            const SizedBox(height: 20),

            Expanded(
              child: LoadingStateBuilder(
                isLoading: dashboardProvider.isLoading,
                error: dashboardProvider.error,
                isEmpty: dashboardProvider.dashboard == null,
                emptyMessage: 'No dashboard data available',
                onRetry: _loadDashboard,
                child: ListView(
                  children: [
                    FinancialSummaryCards(
                      totalIncome: dashboardProvider.getTotalIncome(),
                      totalExpenses: dashboardProvider.getTotalExpenses(),
                      netBalance: dashboardProvider.getNetBalance(),
                    ),
                    const SizedBox(height: 16),

                    PaymentMethodsList(
                      paymentMethodTotals: dashboardProvider.getPaymentMethodTotals(),
                    ),
                    const SizedBox(height: 16),

                    if (dashboardProvider.getCategoryChartData().isNotEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Category Breakdown',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              ...dashboardProvider.getCategoryChartData().map((data) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(data['category'].toString()),
                                      Text('\$${data['amount'].toStringAsFixed(2)}'),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
