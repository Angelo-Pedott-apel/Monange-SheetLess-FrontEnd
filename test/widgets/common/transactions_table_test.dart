import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/widgets/common/transactions_table.dart';
import 'package:anual_project_2026/models/transaction.dart';

void main() {
  group('TransactionsTable Widget Tests', () {
    final mockTransactions = [
      Transaction(
        id: '1',
        amount: 100.0,
        date: '2025-01-01',
        categoryId: 'cat1',
        categoryName: 'Food',
        paymentMethodId: 'pm1',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'COMPLETED',
        description: 'Grocery shopping',
      ),
      Transaction(
        id: '2',
        amount: 50.0,
        date: '2025-01-02',
        categoryId: 'cat2',
        categoryName: 'Transport',
        paymentMethodId: 'pm2',
        currency: 'BRL',
        type: 'EXPENSE',
        status: 'COMPLETED',
        description: 'Taxi fare',
      ),
    ];

    testWidgets('should render table with transactions', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
            ),
          ),
        ),
      );

      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Transport'), findsOneWidget);
      expect(find.text('Grocery shopping'), findsOneWidget);
      expect(find.text('Taxi fare'), findsOneWidget);
    });

    testWidgets('should have ScrollController attached to Scrollbar', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
            ),
          ),
        ),
      );

      final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
      expect(scrollbar.controller, isNotNull);
    });

    testWidgets('should have same ScrollController for Scrollbar and SingleChildScrollView', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
            ),
          ),
        ),
      );

      final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
      final scrollView = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );

      expect(scrollbar.controller, isNotNull);
      expect(scrollView.controller, isNotNull);
      expect(scrollbar.controller, equals(scrollView.controller));
    });

    testWidgets('should render sorting controls', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.sort), findsOneWidget);
      expect(find.byIcon(Icons.category), findsOneWidget);
      expect(find.byIcon(Icons.monetization_on), findsOneWidget);
    });

    testWidgets('should render action buttons when allowActions is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
              allowActions: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.edit), findsNWidgets(2));
      expect(find.byIcon(Icons.delete), findsNWidgets(2));
    });

    testWidgets('should not render action buttons when allowActions is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
              allowActions: false,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.edit), findsNothing);
      expect(find.byIcon(Icons.delete), findsNothing);
    });

    testWidgets('should call onEdit when edit button is pressed', (tester) async {
      Transaction? editedTransaction;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
              onEdit: (tx) async {
                editedTransaction = tx;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.edit).first);
      await tester.pumpAndSettle();

      expect(editedTransaction, isNotNull);
      expect(editedTransaction?.id, isIn(['1', '2']));
    });

    testWidgets('should handle empty transactions list', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: [],
            ),
          ),
        ),
      );

      expect(find.byType(Scrollbar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should dispose ScrollController properly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TransactionsTable(
              transactions: mockTransactions,
            ),
          ),
        ),
      );

      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));

      expect(tester.takeException(), isNull);
    });
  });
}
