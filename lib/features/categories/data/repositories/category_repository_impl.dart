import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;

  CategoryRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<CategoryEntity>> getCategories() => remoteDataSource.getCategories();

  @override
  Future<void> addCategory(String name) => remoteDataSource.addCategory(name);

  @override
  Future<void> updateCategory(String id, String name) =>
      remoteDataSource.updateCategory(id, name);

  @override
  Future<void> deleteCategory(String id) => remoteDataSource.deleteCategory(id);
}
