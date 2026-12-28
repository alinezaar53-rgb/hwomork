import '../models/category_model.dart';

abstract class CategoryRemoteDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<void> addCategory(String name);
  Future<void> updateCategory(String id, String name);
  Future<void> deleteCategory(String id);
}

class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final List<CategoryModel> _items = [
    const CategoryModel(id: '1', name: 'سيارات اقتصادية'),
    const CategoryModel(id: '2', name: 'سيارات عائلية'),
    const CategoryModel(id: '3', name: 'سيارات فاخرة'),
  ];

  @override
  Future<List<CategoryModel>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.from(_items);
  }

  @override
  Future<void> addCategory(String name) async {
    _items.add(CategoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    ));
  }

  @override
  Future<void> updateCategory(String id, String name) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _items[idx] = CategoryModel(id: id, name: name);
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    _items.removeWhere((e) => e.id == id);
  }
}
