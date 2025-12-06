import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/models/payment_method.dart';

void main() {
  group('PaymentMethod Model Tests', () {
    test('fromJson should create PaymentMethod from valid JSON', () {
      final json = {
        'id': 1,
        'name': 'Visa Card',
        'type': 'CREDIT_CARD',
        'currency': 'USD',
        'closingDay': 10,
        'dueDay': 15,
      };

      final paymentMethod = PaymentMethod.fromJson(json);

      expect(paymentMethod.id, '1');
      expect(paymentMethod.name, 'Visa Card');
      expect(paymentMethod.type, 'CREDIT_CARD');
      expect(paymentMethod.currency, 'USD');
      expect(paymentMethod.closingDay, 10);
      expect(paymentMethod.dueDay, 15);
    });

    test('fromJson should use default values for missing optional fields', () {
      final json = {
        'id': 1,
        'name': 'Cash',
      };

      final paymentMethod = PaymentMethod.fromJson(json);

      expect(paymentMethod.id, '1');
      expect(paymentMethod.name, 'Cash');
      expect(paymentMethod.type, 'DEBIT_CARD'); // Default
      expect(paymentMethod.currency, 'BRL'); // Default
      expect(paymentMethod.closingDay, null);
      expect(paymentMethod.dueDay, null);
    });

    test('fromJson should throw FormatException when id is missing', () {
      final json = {
        'name': 'Test Payment',
        'type': 'DEBIT_CARD',
      };

      expect(
        () => PaymentMethod.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('fromJson should throw FormatException when name is missing', () {
      final json = {
        'id': 1,
        'type': 'DEBIT_CARD',
      };

      expect(
        () => PaymentMethod.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('toJson should not include id', () {
      final paymentMethod = PaymentMethod(
        id: '1',
        name: 'MasterCard',
        type: 'CREDIT_CARD',
        currency: 'EUR',
        closingDay: 5,
        dueDay: 20,
      );

      final json = paymentMethod.toJson();

      expect(json.containsKey('id'), false);
      expect(json['name'], 'MasterCard');
      expect(json['type'], 'CREDIT_CARD');
      expect(json['currency'], 'EUR');
      expect(json['closingDay'], 5);
      expect(json['dueDay'], 20);
    });

    test('isCreditCard should return true for CREDIT_CARD type', () {
      final paymentMethod = PaymentMethod(
        id: '1',
        name: 'Visa',
        type: 'CREDIT_CARD',
        currency: 'BRL',
      );

      expect(paymentMethod.isCreditCard, true);
    });

    test('isCreditCard should return false for non-CREDIT_CARD types', () {
      final paymentMethod = PaymentMethod(
        id: '1',
        name: 'Cash',
        type: 'DEBIT_CARD',
        currency: 'BRL',
      );

      expect(paymentMethod.isCreditCard, false);
    });
  });
}
