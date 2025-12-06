import 'package:anual_project_2026/models/category.dart';
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../core/services/api_service.dart';

class TransactionsProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;
  Map<String, String> _categoryDict = {};

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCategories() async {
    try {
      final response = await ApiService.get(
        '${ApiService.getBaseUrl()}/categories'
        '?groupId=${ApiService.getCurrentGroupID()}',
      );

      List<Category> categories = (response as List)
          .map((json) => Category.fromJson(json as Map<String, dynamic>))
          .toList();
      
      _categoryDict = {for (var item in categories) item.id: item.name};
      notifyListeners();
    } catch (e) {
      _categoryDict = {};
    }
  }

  Future<void> loadTransactions() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await loadCategories();

      final data = await ApiService.get(
        '${ApiService.getBaseUrl()}/transactions',
        includeGroupId: true,
      );

      _transactions = (data as List)
          .map((json) => Transaction.fromJson(json))
          .toList();

      for (var tx in _transactions) {
        tx.categoryName = _categoryDict[tx.categoryId];
      }
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction t) async {
    final json = await ApiService.post(
      '${ApiService.getBaseUrl()}/transactions',
      t.toJson(),
      includeGroupId: true,
    );

    final newTransaction = Transaction.fromJson(json);
    newTransaction.categoryName = _categoryDict[newTransaction.categoryId];
    
    _transactions.add(newTransaction);
    notifyListeners();
  }

  Future<void> updateTransaction(String id, Transaction t) async {
    final json = await ApiService.put(
      '${ApiService.getBaseUrl()}/transactions/$id',
      t.toJson(),
      includeGroupId: true,
    );

    final index = _transactions.indexWhere((tx) => tx.id == id);
    if (index != -1) {
      final updatedTransaction = Transaction.fromJson(json);
      updatedTransaction.categoryName = _categoryDict[updatedTransaction.categoryId];
      
      _transactions[index] = updatedTransaction;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    await ApiService.delete(
      '${ApiService.getBaseUrl()}/transactions/$id',
      includeGroupId: true,
    );

    _transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();
  }
}
