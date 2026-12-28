import '../entities/category.dart';

class SyncReport {
  final int pushedCount;
  final int rolledBackCount;
  final int pulledCount;
  final String? errorMessage;

  const SyncReport({
    this.pushedCount = 0,
    this.rolledBackCount = 0,
    this.pulledCount = 0,
    this.errorMessage,
  });
}

abstract class CategoryRepository {
  Future<List<Category>> getLocalCategories();
  Future<Category> createCategoryLocalFirst(String name);
  Future<Category> updateCategoryLocalFirst(Category existing, String newName);
  Future<void> deleteLocalOnly(Category category);
  Future<void> deleteCategoryServerOrQueue(Category category);
  Future<SyncReport> sync();
}
