import '../entities/category_entity.dart';

abstract class CategoryRepository {
  Future<List<CategoryEntity>> getCategories();
  Future<void> addCategory(String name);
  Future<void> updateCategory(String id, String name);
  Future<void> deleteCategory(String id);
}
