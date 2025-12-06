import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'login_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';
import '../../providers/payment_methods_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../models/group.dart';
import '../../providers/group_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/payment_method_details_provider.dart';
import '../payment_methods/payment_method_details_screen.dart';
import '../../widgets/common/navigation_sidebar.dart';
import '../../core/mixins/provider_init_mixin.dart';

class TestLandingScreen extends StatefulWidget {
  const TestLandingScreen({super.key});

  @override
  State<TestLandingScreen> createState() => _TestLandingScreenState();
}

class _TestLandingScreenState extends State<TestLandingScreen>
    with ProviderInitMixin {
  final int _currentYear = DateTime.now().year;

  @override
  void onProviderInit() async {
    final transactions = context.read<TransactionsProvider>();
    final groupProv = context.read<GroupProvider>();
    final catProv = context.read<CategoriesProvider>();
    final paymentProv = context.read<PaymentMethodsProvider>();

    if (groupProv.selectedGroup != null) {
      // Ensure other providers are aware of the selected group and load their data
      try {
        groupProv.selectGroupById(groupProv.selectedGroup!.id);
      } catch (e) {
        // ignore
      }

      try {
        await Future.wait([
          catProv.loadCategories(groupProv.selectedGroup!.id),
          paymentProv.loadMethods(groupProv.selectedGroup!.id),
          transactions.loadTransactions(),
        ]);
      } catch (e) {
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProv = context.watch<GroupProvider>();
    final groups = groupProv.groups;
    final currentGroup = groupProv.selectedGroup;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        centerTitle: false,
        elevation: 0,
        actions: [
          // User Avatar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _buildUserAvatar(auth),
          ),
          // Groups Dropdown
          if (groups.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: DropdownButton<Group>(
                value: currentGroup,
                underline: const SizedBox.shrink(),
                items: groups
                    .map((g) => DropdownMenuItem(value: g, child: Text(g.name)))
                    .toList(),
                onChanged: (g) {
                  if (g == null) return;
                  final groupProv = context.read<GroupProvider>();
                  final catProv = context.read<CategoriesProvider>();
                  final paymentProv = context.read<PaymentMethodsProvider>();
                  final transactionProv = context.read<TransactionsProvider>();

                  groupProv.selectGroup(g);
                  Future.wait([
                        catProv.loadCategories(g.id),
                        paymentProv.loadMethods(g.id),
                      ])
                      .then((_) {
                        transactionProv.loadTransactions();
                      })
                      .catchError((e) {});
                },
              ),
            )
          else
            const SizedBox.shrink(),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar with navigation links
          NavigationSidebar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Monthly expenses/income line chart
                  _buildMonthlyChart(context),
                  const SizedBox(height: 20),
                  // Payment Methods list
                  SizedBox(height: 500, child: PaymentMethodsList()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserAvatar(AuthProvider auth) {
    String avatarText = '?';
    if (auth.user != null) {
      final name = auth.user!.name;
      if (name.isNotEmpty) {
        avatarText = name
            .trim()
            .split(' ')
            .map((s) => s.isNotEmpty ? s[0] : '')
            .take(2)
            .join();
      }
    }
    return CircleAvatar(
      radius: 18,
      child: Text(avatarText, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildMonthlyChart(BuildContext context) {
    final transactions = context.watch<TransactionsProvider>();
    final allTxs = transactions.transactions;

    // Filter to current year only
    final yearTxs = allTxs.where((tx) {
      try {
        final txDate = DateTime.parse(tx.date);
        return txDate.year == _currentYear;
      } catch (e) {
        return false;
      }
    }).toList();

    // Group by month
    Map<int, double> monthlyExpense = {};
    Map<int, double> monthlyIncome = {};

    for (final tx in yearTxs) {
      try {
        final date = DateTime.parse(tx.date);
        final month = date.month;
        if (tx.isExpense) {
          monthlyExpense[month] = (monthlyExpense[month] ?? 0) + tx.amount;
        } else {
          monthlyIncome[month] = (monthlyIncome[month] ?? 0) + tx.amount;
        }
      } catch (e) {
        // Skip malformed dates
      }
    }

    // Create line chart spots
    List<FlSpot> expenseSpots = [];
    List<FlSpot> incomeSpots = [];

    for (int month = 1; month <= 12; month++) {
      final expense = monthlyExpense[month] ?? 0;
      final income = monthlyIncome[month] ?? 0;

      //final net = income - expense;

      expenseSpots.add(FlSpot(month.toDouble(), expense));
      incomeSpots.add(FlSpot(month.toDouble(), income));

      //netSpots.add(FlSpot(month.toDouble(), net));
    }

    // Calculate min/max for Y-axis with padding
    double minValue = 0;
    double maxValue = 0;
    for (final spot in [...incomeSpots, ...expenseSpots]) {
      if (spot.y < minValue) minValue = spot.y;
      if (spot.y > maxValue) maxValue = spot.y;
    }

    final range = maxValue - minValue;
    final padding = range * 0.2;
    final maxY = maxValue + padding;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_currentYear Monthly Overview',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY,
                    minX: 1,
                    maxX: 12,

                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: true,
                      verticalInterval: 1, // ⬅️ match X-axis (1–12)
                      drawHorizontalLine: true,
                      // optionally set horizontal interval
                      // horizontalInterval: yourYInterval,
                    ),

                    titlesData: FlTitlesData(
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: false,
                          reservedSize: 0,
                        ),
                      ),

                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: false,
                          reservedSize: 0,
                        ),
                      ),

                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            const months = [
                              '',
                              'J',
                              'F',
                              'M',
                              'A',
                              'M',
                              'J',
                              'J',
                              'A',
                              'S',
                              'O',
                              'N',
                              'D',
                            ];
                            final index = value.toInt();
                            if (index >= 1 && index <= 12) {
                              return Text(months[index]);
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) => Text(
                            'R\$${(value / 1000).toStringAsFixed(0)}k',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                    lineTouchData: LineTouchData(
                      enabled: true,
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                          return touchedBarSpots.map((barSpot) {
                            final label = [
                              'Income',
                              'Expense',
                            ][barSpot.barIndex];
                            final value = barSpot.y.toStringAsFixed(2);
                            return LineTooltipItem(
                              '$label: \$$value',
                              TextStyle(
                                color: [
                                  Colors.green,
                                  Colors.red,
                                  Colors.blue,
                                ][barSpot.barIndex],
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: incomeSpots,
                        isCurved: false,
                        color: Colors.green,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(show: false),
                      ),
                      LineChartBarData(
                        spots: expenseSpots,
                        isCurved: false,
                        color: Colors.red,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(show: false),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildLegend('Income', Colors.green),
                  _buildLegend('Expense', Colors.red),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}

class PaymentMethodsList extends StatelessWidget {
  const PaymentMethodsList({super.key});
  @override
  Widget build(BuildContext context) {
    final paymentMethods = context.watch<PaymentMethodsProvider>();
    final methods = paymentMethods.methods;
    final transactions = context.watch<TransactionsProvider>();
    final allTxs = transactions.transactions;
    final currentYear = DateTime.now().year;

    if (methods.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('No payment methods available'),
      );
    }

    Map<String, double> methodTotals = {};
    for (final tx in allTxs) {
      try {
        final txDate = DateTime.parse(tx.date);
        if (txDate.year == currentYear) {
          methodTotals[tx.paymentMethodId] =
              (methodTotals[tx.paymentMethodId] ?? 0) + tx.amount;
        }
      } catch (e) {
        // Ignore date parsing errors for this summary
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Methods',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: methods
                    .map(
                      (m) => _buildPaymentMethod(
                        context,
                        m.name,
                        m.id,
                        m,
                        methodTotals[m.id] ?? 0,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod(
    BuildContext context,
    String label,
    String id,
    dynamic paymentMethod,
    double yearTotal,
  ) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text('\$${yearTotal.toStringAsFixed(2)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => PaymentMethodDetailsProvider(),
                child: PaymentMethodDetailsScreen(paymentMethod: paymentMethod),
              ),
            ),
          ).then((_) {
            if (!context.mounted) return;
            context.read<TransactionsProvider>().loadTransactions();
          });
        },
      ),
    );
  }
}
