import 'package:flutter_test/flutter_test.dart';
import '../test_helpers/mock_data.dart';

void main() {
  group('MockData Helper Tests', () {
    test('createCategory should create a valid Category', () {
      final category = MockData.createCategory();

      expect(category.id, '1');
      expect(category.name, 'Test Category');
      expect(category.description, 'Test Description');
    });

    test('createCategory should use custom values', () {
      final category = MockData.createCategory(
        id: '100',
        name: 'Custom Name',
        description: 'Custom Description',
      );

      expect(category.id, '100');
      expect(category.name, 'Custom Name');
      expect(category.description, 'Custom Description');
    });

    test('createUser should create a valid User', () {
      final user = MockData.createUser();

      expect(user.id, '1');
      expect(user.name, 'Test User');
      expect(user.email, 'test@example.com');
    });

    test('createGroup should create a valid Group', () {
      final group = MockData.createGroup();

      expect(group.id, '1');
      expect(group.name, 'Test Group');
      expect(group.ownerUserId, '1');
    });

    test('createPaymentMethod should create a valid PaymentMethod', () {
      final payment = MockData.createPaymentMethod();

      expect(payment.id, '1');
      expect(payment.name, 'Test Payment');
      expect(payment.type, 'DEBIT_CARD');
      expect(payment.currency, 'BRL');
    });

    test('createPaymentMethod should create credit card', () {
      final payment = MockData.createPaymentMethod(
        type: 'CREDIT_CARD',
        closingDay: 10,
        dueDay: 15,
      );

      expect(payment.type, 'CREDIT_CARD');
      expect(payment.closingDay, 10);
      expect(payment.dueDay, 15);
      expect(payment.isCreditCard, true);
    });

    test('categoriesListResponse should return valid structure', () {
      final response = MockData.categoriesListResponse();

      expect(response, containsPair('items', isA<List>()));
      expect(response['items'], hasLength(3));
      expect(response['items'][0]['name'], 'Food');
    });

    test('categoryResponse should return valid structure', () {
      final response = MockData.categoryResponse();

      expect(response, containsPair('id', isNotNull));
      expect(response, containsPair('name', isNotNull));
      expect(response, containsPair('description', isNotNull));
    });

    test('loginResponse should return tokens', () {
      final response = MockData.loginResponse();

      expect(response, containsPair('accessToken', isNotNull));
      expect(response, containsPair('refreshToken', isNotNull));
    });

    test('userResponse should return valid structure', () {
      final response = MockData.userResponse();

      expect(response, containsPair('id', isNotNull));
      expect(response, containsPair('name', isNotNull));
      expect(response, containsPair('email', isNotNull));
    });

    test('groupsListResponse should return valid structure', () {
      final response = MockData.groupsListResponse();

      expect(response, containsPair('items', isA<List>()));
      expect(response['items'], hasLength(2));
    });

    test('errorResponse should return error structure', () {
      final response = MockData.errorResponse(message: 'Test error');

      expect(response, containsPair('error', 'Test error'));
    });
  });
}
