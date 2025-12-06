

class Transaction {
  final String id;
  final double amount;
  final String date;
  final String categoryId;
  final String paymentMethodId;
  final String currency;
  final String type;
  final String status;
  final String description;
  final int? installmentNumber;
  final int? installmentTotal;
  
  // Populated fields
  String? categoryName;
  String? paymentMethodName;

  Transaction({
    required this.id,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.paymentMethodId,
    required this.currency,
    required this.type,
    required this.status,
    required this.description,
    this.installmentNumber,
    this.installmentTotal,
    this.categoryName,
    this.paymentMethodName,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'].toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date']?.toString() ?? DateTime.now().toIso8601String().split('T').first,
      categoryId: json['categoryId']?.toString() ?? '',
      paymentMethodId: json['paymentMethodId']?.toString() ?? '',
      currency: json['currency']?.toString() ?? 'BRL',
      type: json['type']?.toString() ?? 'EXPENSE',
      status: json['status']?.toString() ?? 'REALIZED',
      description: json['description']?.toString() ?? '',
      installmentNumber: json['installmentNumber'] as int?,
      installmentTotal: json['installmentTotal'] as int?,
      categoryName: json['categoryName']?.toString(),
      paymentMethodName: json['paymentMethodName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'date': date,
      'categoryId': categoryId,
      'paymentMethodId': paymentMethodId,
      'currency': currency,
      'type': type,
      'status': status,
      'description': description,
      'installmentCount': installmentTotal ?? 0,
    };
  }

  bool get isIncome => type == 'INCOME';
  bool get isExpense => type == 'EXPENSE';
  bool get hasInstallments => installmentTotal != null && installmentTotal! > 1;
}
