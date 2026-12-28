import '../../domain/entities/category.dart';

abstract class CategoryLocalSource {
  Future<List<Category>> getAllCategories();
  Future<Category?> getByLocalId(int localId);
  Future<int> insertCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteByLocalId(int localId);
  Future<void> replaceSyncedCategories(List<Category> remoteCategories);
}
