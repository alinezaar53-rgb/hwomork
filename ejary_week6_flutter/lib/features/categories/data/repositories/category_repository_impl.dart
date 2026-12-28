import 'package:dio/dio.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final DioClient _dioClient;

  CategoryRepositoryImpl(this._dioClient);

  @override
  Future<List<Category>> getCategories() async {
    try {
      final Response response = await _dioClient.dio.get('/api/Categories');
      final raw = response.data;

      final List<dynamic> list = raw is List
          ? raw
          : (raw is Map<String, dynamic> && raw['data'] is List)
              ? raw['data'] as List<dynamic>
              : <dynamic>[];

      return list
          .whereType<Map<String, dynamic>>()
          .map(Category.fromJson)
          .toList();
    } catch (e) {
      throw Exception(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<Category> createCategory(String name) async {
    try {
      final Response response = await _dioClient.dio.post(
        '/api/Categories',
        data: {'name': name.trim()},
      );
      if (response.data is Map<String, dynamic>) {
        return Category.fromJson(response.data as Map<String, dynamic>);
      }
      return Category(id: 0, name: name.trim());
    } catch (e) {
      throw Exception(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<void> updateCategory({required int id, required String name}) async {
    try {
      await _dioClient.dio.put(
        '/api/Categories/$id',
        data: {
          'id': id,
          'name': name.trim(),
        },
      );
    } catch (e) {
      throw Exception(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<void> deleteCategory(int id) async {
    try {
      await _dioClient.dio.delete('/api/Categories/$id');
    } catch (e) {
      throw Exception(ApiErrorHandler.handle(e));
    }
  }
}
