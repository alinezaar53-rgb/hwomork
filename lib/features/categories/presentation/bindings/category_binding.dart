import 'package:get/get.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../controllers/category_controller.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    final remote = CategoryRemoteDataSourceImpl();
    final CategoryRepository repo = CategoryRepositoryImpl(remote);
    Get.lazyPut<CategoryRepository>(() => repo);
    Get.lazyPut<GetCategoriesUseCase>(() => GetCategoriesUseCase(repo));
    Get.lazyPut<CategoryController>(
      () => CategoryController(Get.find<GetCategoriesUseCase>(), repo),
    );
  }
}
