import 'package:flutter/material.dart';
import '../../models/transaction.dart';
import '../../core/services/transaction_service.dart';

typedef OnTransactionAction = Future<void> Function(Transaction tx);

class TransactionsTable extends StatefulWidget {
  final List<Transaction> transactions;
  final bool allowActions;
  final OnTransactionAction? onEdit;
  final OnTransactionAction? onDelete;

  const TransactionsTable({
    super.key,
    required this.transactions,
    this.allowActions = true,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<TransactionsTable> createState() => _TransactionsTableState();
}

class _TransactionsTableState extends State<TransactionsTable> {
  late List<Transaction> _items;
  String _sortKey = 'date';
  bool _ascending = false;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _items = List.from(widget.transactions);
    _sortItems();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TransactionsTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transactions != widget.transactions) {
      _items = List.from(widget.transactions);
      _sortItems();
    }
  }

  void _sortItems() {
    _items.sort((a, b) {
      int cmp;
      switch (_sortKey) {
        case 'amount':
          cmp = a.amount.compareTo(b.amount);
          break;
        case 'category':
          cmp = (a.categoryName ?? '').compareTo(b.categoryName ?? '');
          break;
        case 'date':
        default:
          cmp = a.date.compareTo(b.date);
          break;
      }
      return _ascending ? cmp : -cmp;
    });
    setState(() {});
  }

  void _changeSort(String key) {
    if (_sortKey == key) {
      _ascending = !_ascending;
    } else {
      _sortKey = key;
      _ascending = false;
    }
    _sortItems();
  }

  Future<void> _handleDelete(Transaction tx) async {
    if (widget.onDelete != null) {
      await widget.onDelete!(tx);
      return;
    }

    await TransactionService.deleteTransaction(tx.id);
    setState(() => _items.removeWhere((t) => t.id == tx.id));
  }

  Future<void> _handleEdit(Transaction tx) async {
    if (widget.onEdit != null) {
      await widget.onEdit!(tx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Sorting Buttons (unchanged) ---
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _changeSort('date'),
                  icon: const Icon(Icons.sort),
                  label: const Text('Date'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _changeSort('category'),
                  icon: const Icon(Icons.category),
                  label: const Text('Category'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _changeSort('amount'),
                  icon: const Icon(Icons.monetization_on),
                  label: const Text('Amount'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // ---------- HEADER (looks identical to DataTable) ----------
                      Container(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            _headerCell('Date'),
                            _headerCell('Category'),
                            _headerCell('Description'),
                            _headerCell('Amount'),
                            if (widget.allowActions)
                              _headerCell('Actions', flex: 2),
                          ],
                        ),
                      ),

                      // ---------- LAZY LOADED ROWS ----------
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final tx = _items[index];
                          return Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                _dataCell(Text(tx.date)),
                                _dataCell(Text(tx.categoryName ?? '-')),
                                _dataCell(Text(tx.description)),
                                _dataCell(
                                  Text('\$${tx.amount.toStringAsFixed(2)}'),
                                ),
                                if (widget.allowActions)
                                  _dataCell(
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit),
                                          onPressed: () => _handleEdit(tx),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete),
                                          onPressed: () async {
                                            final ok =
                                                await showDialog<bool>(
                                              context: context,
                                              builder: (c) => AlertDialog(
                                                title: const Text(
                                                    'Delete transaction?'),
                                                content: const Text(
                                                    'This action cannot be undone.'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(c)
                                                            .pop(false),
                                                    child:
                                                        const Text('Cancel'),
                                                  ),
                                                  FilledButton(
                                                    onPressed: () =>
                                                        Navigator.of(c)
                                                            .pop(true),
                                                    child:
                                                        const Text('Delete'),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (ok == true) {
                                              await _handleDelete(tx);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    flex: 2,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ---------- Helpers for layout, matching DataTable proportions ----------

  Widget _headerCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          text,
          style:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  Widget _dataCell(Widget child, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: child,
      ),
    );
  }
}
