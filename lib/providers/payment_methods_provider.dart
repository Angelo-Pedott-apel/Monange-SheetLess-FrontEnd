import 'package:flutter/material.dart';
import '../models/payment_method.dart';
import '../core/mixins/crud_provider_mixin.dart';

class PaymentMethodsProvider extends ChangeNotifier with CrudProviderMixin<PaymentMethod> {
  @override
  String get endpoint => 'payment-methods';
  
  @override
  PaymentMethod Function(Map<String, dynamic>) get fromJson => PaymentMethod.fromJson;

  List<PaymentMethod> get methods => items;

  Future<void> loadMethods(String groupId) => loadItems(groupId);

  Future<void> addMethod(PaymentMethod pm, String groupId) {
    return createItem(pm, groupId, (m) => m.toJson());
  }

  Future<void> updateMethod(String id, PaymentMethod updated) {
    return updateItem(id, updated, (m) => m.toJson());
  }

  Future<void> deleteMethod(String id) => deleteItem(id);
}
