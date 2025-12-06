import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_method.dart';
import '../../models/transaction.dart';
import '../../providers/categories_provider.dart';
import '../../providers/payment_methods_provider.dart';
import '../../providers/group_provider.dart';
import '../../core/services/transaction_service.dart';

class CreateTransactionDialog extends StatefulWidget {
  final PaymentMethod? paymentMethod;
  final Transaction? transaction;
  final void Function(Transaction)? onCreated;

  const CreateTransactionDialog({
    super.key,
    this.paymentMethod,
    this.transaction,
    this.onCreated,
  });

  @override
  State<CreateTransactionDialog> createState() =>
      _CreateTransactionDialogState();
}

class _CreateTransactionDialogState extends State<CreateTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  DateTime? _selectedDate;
  String? _selectedCategoryId;
  String? _selectedPaymentMethodId;
  String _currency = 'BRL';
  String _type = 'EXPENSE';
  int? _installmentTotal;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
    _amountController = TextEditingController();
    _selectedDate = DateTime.now();

    if (widget.transaction != null) {
      _descriptionController.text = widget.transaction!.description;
      _amountController.text = widget.transaction!.amount.toString();
      _selectedDate = DateTime.parse(widget.transaction!.date);
      _selectedCategoryId = widget.transaction!.categoryId;
      _selectedPaymentMethodId = widget.transaction!.paymentMethodId;
      _type = widget.transaction!.type;
      _installmentTotal = widget.transaction!.installmentTotal;
      _currency = widget.transaction!.currency;
    } else if (widget.paymentMethod != null) {
      _selectedPaymentMethodId = widget.paymentMethod!.id;
    }

    final groupProv = Provider.of<GroupProvider>(context, listen: false);
    final catProv = Provider.of<CategoriesProvider>(context, listen: false);
    final payProv = Provider.of<PaymentMethodsProvider>(context, listen: false);
    if (groupProv.selectedGroup != null) {
      catProv.loadCategories(groupProv.selectedGroup!.id);
      payProv.loadMethods(groupProv.selectedGroup!.id);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() ||
        _selectedCategoryId == null ||
        _selectedPaymentMethodId == null) {
      if (_selectedPaymentMethodId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a payment method'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final amount = double.tryParse(_amountController.text) ?? 0.0;

    final tx = Transaction(
      id: widget.transaction?.id ?? '',
      amount: amount,
      date: _selectedDate!.toIso8601String().split('T').first,
      categoryId: _selectedCategoryId!,
      paymentMethodId: _selectedPaymentMethodId!,
      currency: _currency,
      type: _type,
      status:
          DateTime.parse(
            _selectedDate!.toIso8601String().split('T').first,
          ).isAfter(DateTime.now())
          ? "SCHEDULED"
          : "REALIZED",
      description: _descriptionController.text,
      installmentTotal: _installmentTotal,
    );

    // Call the service to either create or update the transaction
    try {
      if (widget.transaction == null) {
        // New transaction: Create it
        final created = await TransactionService.createTransaction(tx);
        if (widget.onCreated != null) widget.onCreated!(created);
      } else {
        // Edit existing transaction: Update it
        await TransactionService.updateTransaction(tx.id, tx);
        if (widget.onCreated != null) {
          widget.onCreated!(tx); // Return the updated transaction
        }
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('Failed to save transaction: $e')),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<CategoriesProvider>(context).categories;
    final paymentMethods = Provider.of<PaymentMethodsProvider>(context).methods;

    return AlertDialog(
      title: Text(
        widget.transaction == null ? 'New Transaction' : 'Edit Transaction',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Payment Method - dropdown if not pre-selected, read-only if pre-selected
              if (widget.paymentMethod != null)
                TextFormField(
                  initialValue: widget.paymentMethod?.name ?? '',
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Payment Method',
                    border: OutlineInputBorder(),
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: _selectedPaymentMethodId,
                  decoration: const InputDecoration(
                    labelText: 'Payment Method',
                    border: OutlineInputBorder(),
                  ),
                  items: paymentMethods
                      .map(
                        (pm) => DropdownMenuItem(
                          value: pm.id,
                          child: Text(pm.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedPaymentMethodId = v),
                  validator: (v) =>
                      v == null ? 'Please select a payment method' : null,
                ),
              const SizedBox(height: 12),

              // Category Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategoryId = v),
                validator: (v) => v == null ? 'Please select a category' : null,
              ),
              const SizedBox(height: 12),

              // Date Picker
              TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Date',
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.calendar_today),
                  hintText: _selectedDate?.toIso8601String().split('T').first,
                ),
                onTap: _pickDate,
              ),
              const SizedBox(height: 12),

              // Amount Input
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                  prefixText: '\$ ',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter an amount';
                  if (double.tryParse(v) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Currency & Type Row
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _currency,
                      decoration: const InputDecoration(
                        labelText: 'Currency',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => _currency = v,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'EXPENSE',
                          child: Text('Expense'),
                        ),
                        DropdownMenuItem(
                          value: 'INCOME',
                          child: Text('Income'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? 'EXPENSE'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Installments Input
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _installmentTotal?.toString(),
                      decoration: const InputDecoration(
                        labelText: 'Installments',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => _installmentTotal = int.tryParse(v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Description Input
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  hintText: 'Optional',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitForm,
          child: Text(widget.transaction == null ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
