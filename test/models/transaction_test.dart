import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/models/transaction.dart';

void main() {
  group('Transaction Model Tests', () {
    test('fromJson should create Transaction with all fields', () {
      final json = {
        'id': 1,
        'amount': 150.50,
        'date': '2026-01-15',
        'categoryId': 10,
        'paymentMethodId': 5,
        'currency': 'USD',
        'type': 'EXPENSE',
        'status': 'REALIZED',
        'description': 'Grocery shopping',
        'installmentNumber': 1,
        'installmentTotal': 3,
        'categoryName': 'Food',
        'paymentMethodName': 'Credit Card',
      };

      final transaction = Transaction.fromJson(json);

      expect(transaction.id, '1');
      expect(transaction.amount, 150.50);
      expect(transaction.date, '2026-01-15');
      expect(transaction.categoryId, '10');
      expect(transaction.paymentMethodId, '5');
      expect(transaction.currency, 'USD');
      expect(transaction.type, 'EXPENSE');
      expect(transaction.status, 'REALIZED');
      expect(transaction.description, 'Grocery shopping');
      expect(transaction.installmentNumber, 1);
      expect(transaction.installmentTotal, 3);
      expect(transaction.categoryName, 'Food');
      expect(transaction.paymentMethodName, 'Credit Card');
    });

    test('fromJson should use default values for missing optional fields', () {
      final json = {
        'id': 1,
        'amount': 100.0,
      };

      final transaction = Transaction.fromJson(json);

      expect(transaction.id, '1');
      expect(transaction.amount, 100.0);
      expect(transaction.date, isNotEmpty); // Default to current date
      expect(transaction.categoryId, '');
      expect(transaction.paymentMethodId, '');
      expect(transaction.currency, 'BRL');
      expect(transaction.type, 'EXPENSE');
      expect(transaction.status, 'REALIZED');
      expect(transaction.description, '');
      expect(transaction.installmentNumber, null);
      expect(transaction.installmentTotal, null);
    });

    test('fromJson should handle double amount', () {
      final json = {
        'id': 1,
        'amount': 250.75,
      };

      final transaction = Transaction.fromJson(json);

      expect(transaction.amount, 250.75);
    });

    test('fromJson should handle integer amount', () {
      final json = {
        'id': 1,
        'amount': 200,
      };

      final transaction = Transaction.fromJson(json);

      expect(transaction.amount, 200.0);
    });

    test('toJson should not include id', () {
      final transaction = Transaction(
        id: '1',
        amount: 99.99,
        date: '2026-02-10',
        categoryId: '5',
        paymentMethodId: '3',
        currency: 'EUR',
        type: 'INCOME',
        status: 'PENDING',
        description: 'Salary',
      );

      final json = transaction.toJson();

      expect(json.containsKey('id'), false);
      expect(json['amount'], 99.99);
      expect(json['date'], '2026-02-10');
      expect(json['categoryId'], '5');
      expect(json['paymentMethodId'], '3');
      expect(json['currency'], 'EUR');
      expect(json['type'], 'INCOME');
      expect(json['status'], 'PENDING');
      expect(json['description'], 'Salary');
    });

    test('toJson should include installmentCount when installmentTotal exists', () {
      final transaction = Transaction(
        id: '1',
        amount: 300.0,
        date: '2026-03-01',
        categoryId: '1',
        paymentMethodId: '1',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'REALIZED',
        description: 'Installment purchase',
        installmentTotal: 12,
        installmentNumber: 1,
      );

      final json = transaction.toJson();

      expect(json['installmentCount'], 12);
    });

    test('toJson should set installmentCount to 0 when null', () {
      final transaction = Transaction(
        id: '1',
        amount: 50.0,
        date: '2026-01-01',
        categoryId: '1',
        paymentMethodId: '1',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'REALIZED',
        description: 'Single payment',
      );

      final json = transaction.toJson();

      expect(json['installmentCount'], 0);
    });

    test('isIncome should return true for INCOME type', () {
      final transaction = Transaction(
        id: '1',
        amount: 1000.0,
        date: '2026-01-01',
        categoryId: '1',
        paymentMethodId: '1',
        currency: 'BRL',
        type: 'INCOME',
        status: 'REALIZED',
        description: 'Income transaction',
      );

      expect(transaction.isIncome, true);
      expect(transaction.isExpense, false);
    });

    test('isExpense should return true for EXPENSE type', () {
      final transaction = Transaction(
        id: '1',
        amount: 100.0,
        date: '2026-01-01',
        categoryId: '1',
        paymentMethodId: '1',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'REALIZED',
        description: 'Expense transaction',
      );

      expect(transaction.isExpense, true);
      expect(transaction.isIncome, false);
    });

    test('hasInstallments should return true when installmentTotal > 1', () {
      final transaction = Transaction(
        id: '1',
        amount: 500.0,
        date: '2026-01-01',
        categoryId: '1',
        paymentMethodId: '1',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'REALIZED',
        description: 'Installment purchase',
        installmentTotal: 6,
        installmentNumber: 1,
      );

      expect(transaction.hasInstallments, true);
    });

    test('hasInstallments should return false when installmentTotal is 1', () {
      final transaction = Transaction(
        id: '1',
        amount: 100.0,
        date: '2026-01-01',
        categoryId: '1',
        paymentMethodId: '1',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'REALIZED',
        description: 'Single payment',
        installmentTotal: 1,
      );

      expect(transaction.hasInstallments, false);
    });

    test('hasInstallments should return false when installmentTotal is null', () {
      final transaction = Transaction(
        id: '1',
        amount: 100.0,
        date: '2026-01-01',
        categoryId: '1',
        paymentMethodId: '1',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'REALIZED',
        description: 'No installments',
      );

      expect(transaction.hasInstallments, false);
    });
  });
}
