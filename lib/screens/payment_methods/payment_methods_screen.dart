import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/payment_methods_provider.dart';
import '../../providers/payment_method_details_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/list_row_actions.dart';
import '../../widgets/common/screen_scaffold.dart';
import '../../models/payment_method.dart';
import 'payment_method_details_screen.dart';
import '../../core/mixins/provider_init_mixin.dart';
import '../../widgets/common/loading_state_builder.dart';
import '../../core/utils/dialog_helpers.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen>
    with ProviderInitMixin {
  @override
  void onProviderInit() {
    final group = context.read<GroupProvider>().selectedGroup;
    if (group != null) {
      context.read<PaymentMethodsProvider>().loadMethods(group.id);
    }
  }

  void _openForm({PaymentMethod? pm}) {
    final groupId = context.read<GroupProvider>().selectedGroupId;
    if (groupId == null) {
      DialogHelpers.showError(context, 'No group selected');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) =>
          PaymentMethodForm(method: pm, groupId: groupId),
    ).then((_) {
      if (!mounted) return;
      context.read<PaymentMethodsProvider>().loadMethods(groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PaymentMethodsProvider>();

    return ScreenScaffold(
      title: 'Payment Methods',
      showBackButton: true,
      onBack: () => Navigator.of(context).pop(),
      body: LoadingStateBuilder(
        isLoading: provider.isLoading,
        error: provider.error,
        isEmpty: provider.methods.isEmpty,
        emptyMessage: 'No payment methods found',
        onRetry: () {
          final group = context.read<GroupProvider>().selectedGroup;
          if (group != null) {
            provider.loadMethods(group.id);
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Create New Payment Method'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.methods.length,
                itemBuilder: (_, i) {
                  final m = provider.methods[i];
                  return ListTile(
                    title: Text(m.name),
                    subtitle: Text(m.type),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider(
                            create: (_) => PaymentMethodDetailsProvider(),
                            child: PaymentMethodDetailsScreen(paymentMethod: m),
                          ),
                        ),
                      );
                    },
                    trailing: ListRowActions(
                      onEdit: () => _openForm(pm: m),
                      onDelete: () => provider.deleteMethod(m.id),
                      deleteTitle: 'Delete Payment Method',
                      deleteContent:
                          'Are you sure you want to delete ${m.name}?',
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------ PAYMENT METHOD FORM ------------------

class PaymentMethodForm extends StatefulWidget {
  final PaymentMethod? method;
  final String groupId;

  const PaymentMethodForm({super.key, this.method, required this.groupId});

  @override
  State<PaymentMethodForm> createState() => _PaymentMethodFormState();
}

class _PaymentMethodFormState extends State<PaymentMethodForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController currency;
  late TextEditingController closingDay;
  late TextEditingController dueDay;

  static const List<String> availableTypes = [
    "CASH",
    "DEBIT_CARD",
    "CREDIT_CARD",
    "PIX",
  ];

  String type = "CASH";

  @override
  void initState() {
    super.initState();

    final pm = widget.method;

    name = TextEditingController(text: pm?.name ?? "");
    currency = TextEditingController(text: pm?.currency ?? "BRL");
    closingDay = TextEditingController(text: pm?.closingDay?.toString() ?? "");
    dueDay = TextEditingController(text: pm?.dueDay?.toString() ?? "");

    // Sanitize type: if it's not in availableTypes, default to CASH
    final pmType = pm?.type ?? "CASH";
    type = availableTypes.contains(pmType) ? pmType : "CASH";
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    int? closing = int.tryParse(closingDay.text);
    int? due = int.tryParse(dueDay.text);

    final pm = PaymentMethod(
      id: widget.method?.id ?? "",
      name: name.text,
      type: type,
      currency: currency.text,
      closingDay: type == "CREDIT_CARD" ? closing : null,
      dueDay: type == "CREDIT_CARD" ? due : null,
    );

    final provider = context.read<PaymentMethodsProvider>();
    final groupId = widget.groupId;

    try {
      if (widget.method == null) {
        await provider.addMethod(pm, groupId);
      } else {
        await provider.updateMethod(widget.method!.id, pm);
      }
      if (mounted) {
        Navigator.pop(context);
        DialogHelpers.showSuccess(
          context,
          widget.method == null
              ? 'Payment method created successfully'
              : 'Payment method updated successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        DialogHelpers.showError(context, 'Failed to save payment method: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCreditCard = type == "CREDIT_CARD";

    return AlertDialog(
      title: Text(
        widget.method == null ? "New Payment Method" : "Edit Payment Method",
      ),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // NAME
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: "Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 16),

              // TYPE
              DropdownButtonFormField(
                initialValue: type,
                items: const [
                  DropdownMenuItem(value: "CASH", child: Text("Cash")),
                  DropdownMenuItem(
                    value: "DEBIT_CARD",
                    child: Text("Debit Card"),
                  ),
                  DropdownMenuItem(
                    value: "CREDIT_CARD",
                    child: Text("Credit Card"),
                  ),
                  DropdownMenuItem(value: "PIX", child: Text("PIX")),
                ],
                onChanged: (v) => setState(() => type = v!),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Type",
                ),
              ),
              const SizedBox(height: 16),

              // CURRENCY
              TextFormField(
                controller: currency,
                decoration: const InputDecoration(
                  labelText: "Currency",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // CREDIT CARD FIELDS
              if (isCreditCard)
                Column(
                  children: [
                    TextFormField(
                      controller: closingDay,
                      decoration: const InputDecoration(
                        labelText: "Closing Day",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: dueDay,
                      decoration: const InputDecoration(
                        labelText: "Due Day",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text("Cancel"),
        ),
        FilledButton(onPressed: _save, child: const Text("Save")),
      ],
    );
  }
}
