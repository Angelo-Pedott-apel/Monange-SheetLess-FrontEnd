import 'package:flutter/material.dart';
import '../models/category.dart';
import '../core/mixins/crud_provider_mixin.dart';

class CategoriesProvider extends ChangeNotifier with CrudProviderMixin<Category> {
  @override
  String get endpoint => 'categories';
  
  @override
  Category Function(Map<String, dynamic>) get fromJson => Category.fromJson;

  List<Category> get categories => items;

  Future<void> loadCategories(String groupId) => loadItems(groupId);

  Future<void> addCategory(Category category, String groupId) {
    return createItem(category, groupId, (c) => c.toJson());
  }

  Future<void> updateCategory(String id, Category updated) {
    return updateItem(id, updated, (c) => c.toJson());
  }

  Future<void> deleteCategory(String id) => deleteItem(id);
}
