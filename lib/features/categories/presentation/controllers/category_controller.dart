import 'package:get/get.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/get_categories_usecase.dart';

class CategoryController extends GetxController {
  final GetCategoriesUseCase getCategoriesUseCase;
  final CategoryRepository repository;

  CategoryController(this.getCategoriesUseCase, this.repository);

  final categories = <CategoryEntity>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    isLoading.value = true;
    categories.value = await getCategoriesUseCase();
    isLoading.value = false;
  }

  Future<void> addCategory(String name) async {
    if (name.trim().isEmpty) return;
    await repository.addCategory(name.trim());
    await fetchCategories();
  }

  Future<void> updateCategory(String id, String name) async {
    if (name.trim().isEmpty) return;
    await repository.updateCategory(id, name.trim());
    await fetchCategories();
  }

  Future<void> deleteCategory(String id) async {
    await repository.deleteCategory(id);
    await fetchCategories();
  }
}
