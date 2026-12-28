import 'package:get/get.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final CategoryRepository _repository;

  CategoryController(this._repository);

  final categories = <Category>[].obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final items = await _repository.getCategories();
      categories.assignAll(items);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال اسم القسم.', snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    isSubmitting.value = true;
    try {
      await _repository.createCategory(trimmed);
      await fetchCategories();
      Get.snackbar('تمت الإضافة', 'تم إضافة القسم بنجاح.', snackPosition: SnackPosition.BOTTOM);
      return true;
    } catch (e) {
      Get.snackbar(
        'خطأ',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> editCategory({required int id, required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال اسم القسم.', snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    isSubmitting.value = true;
    try {
      await _repository.updateCategory(id: id, name: trimmed);
      await fetchCategories();
      Get.snackbar('تم التعديل', 'تم تعديل اسم القسم بنجاح.', snackPosition: SnackPosition.BOTTOM);
      return true;
    } catch (e) {
      Get.snackbar(
        'خطأ',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> removeCategory(int id) async {
    isSubmitting.value = true;
    try {
      await _repository.deleteCategory(id);
      categories.removeWhere((item) => item.id == id);
      Get.snackbar('تم الحذف', 'تم حذف القسم بنجاح.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar(
        'خطأ',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}
