
class PaymentMethod {
  final String id;
  final String name;
  final String type;
  final String currency;
  final int? closingDay;
  final int? dueDay;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    this.closingDay,
    this.dueDay,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    // Validate required fields exist and are not null
    if (json['id'] == null) {
      throw FormatException('PaymentMethod missing required field: id');
    }
    if (json['name'] == null || json['name'].toString().isEmpty) {
      throw FormatException('PaymentMethod missing required field: name');
    }
    
    return PaymentMethod(
      id: json['id'].toString(),
      name: json['name'].toString(),
      type: json['type']?.toString() ?? 'DEBIT_CARD',
      currency: json['currency']?.toString() ?? 'BRL',
      closingDay: json['closingDay'] as int?,
      dueDay: json['dueDay'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'currency': currency,
      'closingDay': closingDay,
      'dueDay': dueDay,
    };
  }

  bool get isCreditCard => type == 'CREDIT_CARD';
}