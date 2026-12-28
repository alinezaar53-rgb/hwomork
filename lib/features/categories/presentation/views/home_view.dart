import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/storage/storage_service.dart';
import '../controllers/category_controller.dart';

class HomeView extends GetView<CategoryController> {
  const HomeView({super.key});

  void _toggleLanguage() {
    final nextLang = Get.locale?.languageCode == 'ar' ? 'en' : 'ar';
    StorageService.saveLanguage(nextLang);
    Get.updateLocale(Locale(nextLang));
  }

  void _toggleTheme() {
    final nextDark = !Get.isDarkMode;
    StorageService.saveTheme(nextDark);
    Get.changeThemeMode(nextDark ? ThemeMode.dark : ThemeMode.light);
  }

  void _showCategoryDialog({String? id, String initialName = ''}) {
    final textController = TextEditingController(text: initialName);
    Get.defaultDialog(
      title: id == null ? 'add_category'.tr : 'edit_category'.tr,
      content: TextField(
        controller: textController,
        decoration: InputDecoration(labelText: 'category_name'.tr),
      ),
      textConfirm: 'save'.tr,
      textCancel: 'cancel'.tr,
      onConfirm: () {
        if (id == null) {
          controller.addCategory(textController.text);
        } else {
          controller.updateCategory(id, textController.text);
        }
        Get.back();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('categories_title'.tr),
        actions: [
          IconButton(
            onPressed: _toggleTheme,
            icon: Icon(Get.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
          TextButton(
            onPressed: _toggleLanguage,
            child: Text(
              'toggle_lang'.tr,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            onPressed: () async {
              await StorageService.clearToken();
              Get.offAllNamed(AppRoutes.login);
            },
            icon: const Icon(Icons.logout),
            tooltip: 'logout'.tr,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.categories.isEmpty) {
          return Center(child: Text('empty_categories'.tr));
        }
        return ListView.builder(
          itemCount: controller.categories.length,
          itemBuilder: (_, index) {
            final item = controller.categories[index];
            return ListTile(
              title: Text(item.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showCategoryDialog(id: item.id, initialName: item.name),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => controller.deleteCategory(item.id),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
