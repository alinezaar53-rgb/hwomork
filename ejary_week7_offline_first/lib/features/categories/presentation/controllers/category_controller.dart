import 'package:get/get.dart';
import '../../../../core/network/network_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final CategoryRepository _repository;
  final NetworkService _networkService;
  final bool useHive;

  CategoryController({
    required CategoryRepository repository,
    required NetworkService networkService,
    required this.useHive,
  })  : _repository = repository,
        _networkService = networkService;

  final categories = <Category>[].obs;
  final isLoading = false.obs;
  final isSyncing = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = RxnString();

  int get totalCount => categories.length;
  int get syncedCount => categories.where((c) => c.syncStatus == SyncStatus.synced).length;
  int get pendingCreateOrUpdateCount => categories
      .where((c) => c.syncStatus == SyncStatus.pendingCreate || c.syncStatus == SyncStatus.pendingUpdate)
      .length;
  int get pendingDeleteCount =>
      categories.where((c) => c.syncStatus == SyncStatus.pendingDelete).length;

  @override
  void onInit() {
    super.onInit();
    loadLocalThenSync();

    // مزامنة تلقائية عند عودة الاتصال بالشبكة
    ever<bool>(_networkService.isOnline, (online) {
      if (online && !isSyncing.value) {
        syncNow(showSnackbar: false);
      }
    });
  }

  Future<void> loadLocalThenSync() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final localItems = await _repository.getLocalCategories();
      categories.assignAll(localItems);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }

    if (_networkService.isOnline.value) {
      await syncNow(showSnackbar: false);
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
      await _repository.createCategoryLocalFirst(trimmed);
      categories.assignAll(await _repository.getLocalCategories());

      if (_networkService.isOnline.value) {
        await syncNow(showSnackbar: false);
      } else {
        Get.snackbar(
          'محفوظ محلياً',
          'تمت إضافة القسم محلياً وسيُزامن عند توفر الإنترنت.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return true;
    } catch (e) {
      Get.snackbar('خطأ', e.toString().replaceFirst('Exception: ', ''), snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> editCategory(Category existing, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال اسم القسم.', snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    isSubmitting.value = true;
    try {
      await _repository.updateCategoryLocalFirst(existing, trimmed);
      categories.assignAll(await _repository.getLocalCategories());

      if (_networkService.isOnline.value) {
        await syncNow(showSnackbar: false);
      } else {
        Get.snackbar(
          'محدث محلياً',
          'تم تعديل القسم محلياً وسيُزامن عند عودة الاتصال.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return true;
    } catch (e) {
      Get.snackbar('خطأ', e.toString().replaceFirst('Exception: ', ''), snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> removeLocalOnly(Category category) async {
    isSubmitting.value = true;
    try {
      await _repository.deleteLocalOnly(category);
      categories.assignAll(await _repository.getLocalCategories());
      Get.snackbar('تمت الإزالة', 'تمت إزالة القسم من الهاتف فقط.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> removePermanent(Category category) async {
    isSubmitting.value = true;
    try {
      await _repository.deleteCategoryServerOrQueue(category);
      categories.assignAll(await _repository.getLocalCategories());
      Get.snackbar('تم الحذف', 'تم تنفيذ طلب الحذف النهائي.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      categories.assignAll(await _repository.getLocalCategories());
      Get.snackbar(
        'مزامنة الحذف',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> syncNow({bool showSnackbar = true}) async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      final report = await _repository.sync();
      categories.assignAll(await _repository.getLocalCategories());
      errorMessage.value = null;

      if (showSnackbar) {
        if (report.errorMessage != null) {
          Get.snackbar('تنبيه المزامنة', report.errorMessage!, snackPosition: SnackPosition.BOTTOM);
        } else {
          Get.snackbar(
            'اكتملت المزامنة',
            'تم رفع ${report.pushedCount} وسحب ${report.pulledCount} (تراجع 4xx: ${report.rolledBackCount}).',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } finally {
      isSyncing.value = false;
    }
  }
}
