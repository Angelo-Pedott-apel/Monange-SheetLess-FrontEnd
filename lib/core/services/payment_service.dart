
import 'api_service.dart';
import '../../models/payment_method.dart';

class PaymentMethodService {
  static Future<List<PaymentMethod>> getMethods(String groupId) async {
    final data = await ApiService.get(
      '${ApiService.getBaseUrl()}/payment-methods?groupId=$groupId',
    );

    return (data as List)
        .map((json) => PaymentMethod.fromJson(json))
        .toList();
  }

  static Future<PaymentMethod> createMethod(PaymentMethod pm) async {
    final json = await ApiService.post(
      '${ApiService.getBaseUrl()}/payment-methods',
      pm.toJson(),
    );

    return PaymentMethod.fromJson(json);
  }

  static Future<PaymentMethod> updateMethod(
      String id, PaymentMethod pm) async {
    final json = await ApiService.put(
      '${ApiService.getBaseUrl()}/payment-methods/$id',
      pm.toJson(),
    );

    return PaymentMethod.fromJson(json);
  }

  static Future<void> deleteMethod(String id) async {
    await ApiService.delete(
      '${ApiService.getBaseUrl()}/payment-methods/$id',
    );
  }
}
