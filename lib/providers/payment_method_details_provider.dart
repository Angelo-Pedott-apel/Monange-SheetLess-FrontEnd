import 'package:flutter/foundation.dart' hide Category;
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/transaction_set.dart';
import '../core/services/api_service.dart';

class PaymentMethodDetailsProvider extends ChangeNotifier {
  final Map<String, TransactionSet> _transactionSets = {};
  Map<String, String> _categoryDict = {};

  bool _isLoading = false;
  String? _error;

  // Getters for backward compatibility
  List<Transaction> get allTransactions => 
    _transactionSets['principal']?.transactions.cast<Transaction>() ?? [];
  
  Map<String, double> get categoryBreakdown => 
    _transactionSets['principal']?.categoryBreakdown ?? {};
  
  List<Transaction> get monthlyTransactions => 
    _transactionSets['monthly']?.transactions.cast<Transaction>() ?? [];
  
  List<Transaction> get annualTransactions => 
    _transactionSets['annual']?.transactions.cast<Transaction>() ?? [];
  
  List<Transaction> get customTransactions => 
    _transactionSets['custom']?.transactions.cast<Transaction>() ?? [];
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// Get transaction set by key
  TransactionSet getTransactionSet(String key) {
    return _transactionSets[key] ?? TransactionSet.empty();
  }

  Future<void> _loadCategories() async {
    if (_categoryDict.isNotEmpty) return; // Already loaded
    
    final response = await ApiService.get(
      '${ApiService.getBaseUrl()}/categories'
      '?groupId=${ApiService.getCurrentGroupID()}',
    );

    List categories = response
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
    _categoryDict = {for (var item in categories) item.id: item.name};
  }

  Future<void> loadTransactions({
    required String key,
    required String groupId,
    required String paymentMethodId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      ApiService.setCurrentGroup(groupId);
      ApiService.setCurrentPaymentMethod(paymentMethodId);

      String url = '${ApiService.getBaseUrl()}/transactions/list-by-payment'
          '?X-Payment-Method-Id=$paymentMethodId';
      
      if (startDate != null && endDate != null) {
        final fromStr = startDate.toIso8601String().split('T').first;
        final toStr = endDate.toIso8601String().split('T').first;
        url += '&startDate=$fromStr&endDate=$toStr';
      }

      final response = await ApiService.get(url, includeGroupId: true);

      List rawList = [];
      if (response is List) {
        rawList = response;
      } else if (response is Map) {
        if (response['transactions'] is List) {
          rawList = response['transactions'];
        } else if (response['data'] is List) {
          rawList = response['data'];
        } else if (response['items'] is List) {
          rawList = response['items'];
        }
      }

      await _loadCategories();

      final transactions = rawList
          .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
          .toList();

      for (final tx in transactions) {
        tx.categoryName = _categoryDict[tx.categoryId];
      }

      final breakdown = <String, double>{};
      for (final tx in transactions) {
        final categoryName = _categoryDict[tx.categoryId] ?? 'Unknown';
        breakdown[categoryName] = (breakdown[categoryName] ?? 0.0) + tx.amount;
      }

      _transactionSets[key] = TransactionSet(
        transactions: transactions,
        isLoading: false,
        categoryBreakdown: breakdown,
      );

      _error = null;
    } catch (e) {
      _error = e.toString();
      _transactionSets[key] = TransactionSet.error(_error!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllTransactionsForPaymentMethod(
    String groupId,
    String paymentMethodId,
  ) async {
    await loadTransactions(
      key: 'principal',
      groupId: groupId,
      paymentMethodId: paymentMethodId,
    );
  }

  Future<void> loadMonthlyTransactions(
    String groupId,
    String paymentMethodId,
    int year,
    int month,
  ) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0);
    
    await loadTransactions(
      key: 'monthly',
      groupId: groupId,
      paymentMethodId: paymentMethodId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<void> loadAnnualTransactions(
    String groupId,
    String paymentMethodId,
    int year,
  ) async {
    final startDate = DateTime(year, 1, 1);
    final endDate = DateTime(year, 12, 31);
    
    await loadTransactions(
      key: 'annual',
      groupId: groupId,
      paymentMethodId: paymentMethodId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<void> loadCustomTransactions(
    String groupId,
    String paymentMethodId,
    DateTime from,
    DateTime to,
  ) async {
    await loadTransactions(
      key: 'custom',
      groupId: groupId,
      paymentMethodId: paymentMethodId,
      startDate: from,
      endDate: to,
    );
  }

  /// Clear all data
  void clear() {
    _transactionSets.clear();
    _categoryDict.clear();
    _error = null;
    notifyListeners();
  }
}
