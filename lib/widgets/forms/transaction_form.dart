import 'package:flutter/material.dart';
import '../../models/transaction.dart';

class TransactionForm extends StatefulWidget {
  final Transaction? initial;
  final Set<String> locked;
  final Map<String, dynamic> defaultValues;
  final Future<void> Function(Transaction tx) onSubmit;

  const TransactionForm({
    super.key,
    this.initial,
    this.locked = const {},
    this.defaultValues = const {},
    required this.onSubmit,
  });

  bool isLocked(String field) => locked.contains(field);

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController amountCtrl;
  late TextEditingController dateCtrl;
  late TextEditingController descCtrl;

  String? categoryId;
  String? paymentMethodId;
  String type = "EXPENSE";
  String currency = "BRL";
  int? installmentTotal;

  @override
  void initState() {
    super.initState();
    final tx = widget.initial;

    amountCtrl = TextEditingController(text: tx?.amount.toString() ?? "");
    dateCtrl = TextEditingController(text: tx?.date ?? "");
    descCtrl = TextEditingController(text: tx?.description ?? "");

    categoryId = tx?.categoryId ?? widget.defaultValues["categoryId"];
    paymentMethodId =
        tx?.paymentMethodId ?? widget.defaultValues["paymentMethodId"];
    type = tx?.type ?? widget.defaultValues["type"] ?? "EXPENSE";
    currency = tx?.currency ?? widget.defaultValues["currency"] ?? "BRL";
    installmentTotal =
        tx?.installmentTotal ?? widget.defaultValues["installmentTotal"];
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    dateCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    final tx = Transaction(
      id: widget.initial?.id ?? "",
      amount: double.tryParse(amountCtrl.text) ?? 0,
      date: dateCtrl.text,
      categoryId: categoryId!,
      paymentMethodId: paymentMethodId!,
      currency: currency,
      type: type,
      status: (DateTime.parse(dateCtrl.text).isAfter(DateTime.now())) ? "SCHEDULED" : "REALIZED",
      description: descCtrl.text,
      installmentTotal: installmentTotal,
    );

    await widget.onSubmit(tx);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          // ---------------- AMOUNT ----------------
          TextFormField(
            controller: amountCtrl,
            decoration: const InputDecoration(
              labelText: "Amount",
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (v) => v == null || v.isEmpty ? "Required" : null,
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: dateCtrl,
            readOnly: widget.isLocked("date"),
            decoration: const InputDecoration(
              labelText: "Date",
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || v.isEmpty ? "Required" : null,
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: categoryId,
            items: [],
            onChanged: widget.isLocked("categoryId")
                ? null
                : (v) => setState(() => categoryId = v),
            decoration: const InputDecoration(
              labelText: "Category",
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null ? "Select a category" : null,
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: paymentMethodId,
            items: [],
            onChanged: widget.isLocked("paymentMethodId")
                ? null
                : (v) => setState(() => paymentMethodId = v),
            decoration: const InputDecoration(
              labelText: "Payment Method",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField(
            initialValue: type,
            items: const [
              DropdownMenuItem(value: "EXPENSE", child: Text("Expense")),
              DropdownMenuItem(value: "INCOME", child: Text("Income")),
            ],
            onChanged: widget.isLocked("type")
                ? null
                : (v) => setState(() => type = v.toString()),
            decoration: const InputDecoration(
              labelText: "Type",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: descCtrl,
            decoration: const InputDecoration(
              labelText: "Description",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            initialValue: installmentTotal?.toString(),
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Installments",
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => installmentTotal = int.tryParse(v),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: save,
              child: Text(widget.initial == null ? "Create" : "Update"),
            ),
          ),
        ],
      ),
    );
  }
}
