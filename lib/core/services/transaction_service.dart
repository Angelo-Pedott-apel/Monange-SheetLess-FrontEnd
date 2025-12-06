
import 'api_service.dart';
import '../../models/transaction.dart';

class TransactionService {
  static Future<List<Transaction>> getTransactions() async {
    final data = await ApiService.get(
      '${ApiService.getBaseUrl()}/transactions',
      includeGroupId: true,
    );

    return (data as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  static Future<Transaction> createTransaction(Transaction tx) async {
    final json = await ApiService.post(
      '${ApiService.getBaseUrl()}/transactions',
      tx.toJson(),
      includeGroupId: true,
    );

    return Transaction.fromJson(json);
  }

  static Future<Transaction> updateTransaction(
      String id, Transaction tx) async {
    final json = await ApiService.put(
      '${ApiService.getBaseUrl()}/transactions/$id',
      tx.toJson(),
      includeGroupId: true,
    );

    return Transaction.fromJson(json);
  }

  static Future<void> deleteTransaction(String id) async {
    await ApiService.delete(
      '${ApiService.getBaseUrl()}/transactions/$id',
      includeGroupId: true,
    );
  }
}
