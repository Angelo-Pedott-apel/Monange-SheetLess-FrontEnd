import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_method.dart';
import '../../providers/payment_method_details_provider.dart';
import '../../providers/group_provider.dart';
import 'tabs/principal_tab.dart';
import 'tabs/monthly_tab.dart';
import 'tabs/annual_tab.dart';
import 'tabs/custom_tab.dart';
import '../../core/mixins/provider_init_mixin.dart';

class PaymentMethodDetailsScreen extends StatefulWidget {
  final PaymentMethod paymentMethod;

  const PaymentMethodDetailsScreen({super.key, required this.paymentMethod});

  @override
  State<PaymentMethodDetailsScreen> createState() =>
      _PaymentMethodDetailsScreenState();
}

class _PaymentMethodDetailsScreenState extends State<PaymentMethodDetailsScreen>
    with SingleTickerProviderStateMixin, ProviderInitMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void onProviderInit() {
    final groupProv = context.read<GroupProvider>();
    final provider = context.read<PaymentMethodDetailsProvider>();
    if (groupProv.selectedGroup != null) {
      provider.loadAllTransactionsForPaymentMethod(
        groupProv.selectedGroup!.id,
        widget.paymentMethod.id,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.paymentMethod.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Principal'),
            Tab(text: 'Monthly'),
            Tab(text: 'Annual'),
            Tab(text: 'Custom'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Principal Tab
          PrincipalTab(paymentMethod: widget.paymentMethod),
          // Monthly Tab
          MonthlyTab(
            paymentMethod: widget.paymentMethod,
            groupId: context.read<GroupProvider>().selectedGroupId ?? '',
          ),
          // Annual Tab
          AnnualTab(
            paymentMethod: widget.paymentMethod,
            groupId: context.read<GroupProvider>().selectedGroupId ?? '',
          ),
          // Custom Tab
          CustomTab(
            paymentMethod: widget.paymentMethod,
            groupId: context.read<GroupProvider>().selectedGroupId ?? '',
          ),
        ],
      ),
    );
  }
}
