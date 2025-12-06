
import 'api_service.dart';
import '../../models/category.dart';

class CategoryService {
  static Future<List<Category>> getCategories(String groupId) async {
    final data = await ApiService.get(
      '${ApiService.getBaseUrl()}/categories?groupId=$groupId',
    );

    return (data as List)
        .map((json) => Category.fromJson(json))
        .toList();
  }

  static Future<Category> createCategory(Category category) async {
    final json = await ApiService.post(
      '${ApiService.getBaseUrl()}/categories',
      category.toJson(),
    );

    return Category.fromJson(json);
  }

  static Future<Category> updateCategory(String id, Category category) async {
    final json = await ApiService.put(
      '${ApiService.getBaseUrl()}/categories/$id',
      category.toJson(),
    );

    return Category.fromJson(json);
  }

  static Future<void> deleteCategory(String id) async {
    await ApiService.delete(
      '${ApiService.getBaseUrl()}/categories/$id',
    );
  }
}
