import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../models/transaction.dart';
import '../../core/services/transaction_service.dart';

typedef OnTransactionAction = Future<void> Function(Transaction tx);

/// Optimized paginated transactions table with better performance
class PaginatedTransactionsTable extends StatefulWidget {
  final List<Transaction> transactions;
  final bool allowActions;
  final OnTransactionAction? onEdit;
  final OnTransactionAction? onDelete;
  final int itemsPerPage;

  const PaginatedTransactionsTable({
    super.key,
    required this.transactions,
    this.allowActions = true,
    this.onEdit,
    this.onDelete,
    this.itemsPerPage = 50,
  });

  @override
  State<PaginatedTransactionsTable> createState() =>
      _PaginatedTransactionsTableState();
}

class _PaginatedTransactionsTableState
    extends State<PaginatedTransactionsTable> {
  late List<Transaction> _sortedItems;
  String _sortKey = 'date';
  bool _ascending = false;
  int _currentPage = 0;
  bool _isSorting = false;

  @override
  void initState() {
    super.initState();
    _sortedItems = List.from(widget.transactions);
    _performSort();
  }

  @override
  void didUpdateWidget(covariant PaginatedTransactionsTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transactions != widget.transactions) {
      _sortedItems = List.from(widget.transactions);
      _currentPage = 0;
      _performSort();
    }
  }

  /// Perform sorting in compute isolate for better performance
  Future<void> _performSort() async {
    if (_sortedItems.isEmpty) {
      setState(() {});
      return;
    }

    setState(() => _isSorting = true);

    try {
      // Use sync sort for small datasets or test environments
      if (_sortedItems.length < 50 || !kReleaseMode) {
        _sortItemsSync();
        if (mounted) {
          setState(() => _isSorting = false);
        }
        return;
      }

      final result = await compute(
        _sortTransactions,
        _SortParams(
          transactions: _sortedItems,
          sortKey: _sortKey,
          ascending: _ascending,
        ),
      );

      if (mounted) {
        setState(() {
          _sortedItems = result;
          _isSorting = false;
        });
      }
    } catch (e) {
      // Fallback to sync sort if compute fails
      _sortItemsSync();
      if (mounted) {
        setState(() => _isSorting = false);
      }
    }
  }

  void _sortItemsSync() {
    _sortedItems.sort((a, b) {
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
  }

  void _changeSort(String key) {
    if (_sortKey == key) {
      _ascending = !_ascending;
    } else {
      _sortKey = key;
      _ascending = false;
    }
    _performSort();
  }

  Future<void> _handleDelete(Transaction tx) async {
    if (widget.onDelete != null) {
      await widget.onDelete!(tx);
      return;
    }

    await TransactionService.deleteTransaction(tx.id);
    setState(() => _sortedItems.removeWhere((t) => t.id == tx.id));
  }

  Future<void> _handleEdit(Transaction tx) async {
    if (widget.onEdit != null) {
      await widget.onEdit!(tx);
    }
  }

  int get _totalPages =>
      (_sortedItems.length / widget.itemsPerPage).ceil();

  List<Transaction> get _currentPageItems {
    final startIndex = _currentPage * widget.itemsPerPage;
    final endIndex = (startIndex + widget.itemsPerPage)
        .clamp(0, _sortedItems.length);
    
    if (startIndex >= _sortedItems.length) return [];
    return _sortedItems.sublist(startIndex, endIndex);
  }

  void _goToPage(int page) {
    setState(() {
      _currentPage = page.clamp(0, _totalPages - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sortedItems.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text('No transactions found'),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sorting controls
          _buildSortingControls(),
          const SizedBox(height: 12),

          // Loading indicator during sort
          if (_isSorting)
            const LinearProgressIndicator()
          else
            const SizedBox(height: 4),

          // Table
          _buildTable(context),

          const SizedBox(height: 16),

          // Pagination controls
          _buildPaginationControls(),
        ],
      ),
    );
  }

  Widget _buildSortingControls() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _SortButton(
          label: 'Date',
          icon: Icons.calendar_today,
          isActive: _sortKey == 'date',
          ascending: _ascending,
          onPressed: () => _changeSort('date'),
        ),
        _SortButton(
          label: 'Category',
          icon: Icons.category,
          isActive: _sortKey == 'category',
          ascending: _ascending,
          onPressed: () => _changeSort('category'),
        ),
        _SortButton(
          label: 'Amount',
          icon: Icons.monetization_on,
          isActive: _sortKey == 'amount',
          ascending: _ascending,
          onPressed: () => _changeSort('amount'),
        ),
      ],
    );
  }

  Widget _buildTable(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - 32,
          ),
          child: DataTable(
            columns: [
              const DataColumn(label: Text('Date')),
              const DataColumn(label: Text('Category')),
              const DataColumn(label: Text('Description')),
              const DataColumn(label: Text('Amount')),
              if (widget.allowActions)
                const DataColumn(label: Text('Actions')),
            ],
            rows: _currentPageItems.map((tx) {
              return DataRow(
                cells: [
                  DataCell(Text(tx.date)),
                  DataCell(Text(tx.categoryName ?? '-')),
                  DataCell(
                    SizedBox(
                      width: 200,
                      child: Text(
                        tx.description,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      '\$${tx.amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  if (widget.allowActions)
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _handleEdit(tx),
                            tooltip: 'Edit',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () => _confirmDelete(context, tx),
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationControls() {
    if (_totalPages <= 1) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.first_page),
          onPressed: _currentPage > 0 ? () => _goToPage(0) : null,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed:
              _currentPage > 0 ? () => _goToPage(_currentPage - 1) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Page ${_currentPage + 1} of $_totalPages',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: _currentPage < _totalPages - 1
              ? () => _goToPage(_currentPage + 1)
              : null,
        ),
        IconButton(
          icon: const Icon(Icons.last_page),
          onPressed: _currentPage < _totalPages - 1
              ? () => _goToPage(_totalPages - 1)
              : null,
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, Transaction tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: Text('Delete transaction: ${tx.description}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(c).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _handleDelete(tx);
    }
  }
}

class _SortButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final bool ascending;
  final VoidCallback onPressed;

  const _SortButton({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.ascending,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (isActive) ...[
            const SizedBox(width: 4),
            Icon(
              ascending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 16,
            ),
          ],
        ],
      ),
      style: FilledButton.styleFrom(
        backgroundColor: isActive
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
      ),
    );
  }
}

// Isolate function for sorting
class _SortParams {
  final List<Transaction> transactions;
  final String sortKey;
  final bool ascending;

  _SortParams({
    required this.transactions,
    required this.sortKey,
    required this.ascending,
  });
}

List<Transaction> _sortTransactions(_SortParams params) {
  final sorted = List<Transaction>.from(params.transactions);
  
  sorted.sort((a, b) {
    int cmp;
    switch (params.sortKey) {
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
    return params.ascending ? cmp : -cmp;
  });
  
  return sorted;
}
