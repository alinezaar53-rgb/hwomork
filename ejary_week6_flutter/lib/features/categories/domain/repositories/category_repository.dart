import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories();
  Future<Category> createCategory(String name);
  Future<void> updateCategory({required int id, required String name});
  Future<void> deleteCategory(int id);
}
