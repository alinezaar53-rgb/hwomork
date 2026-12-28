import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/category.dart';
import '../controllers/category_controller.dart';

class CategoriesView extends GetView<CategoryController> {
  const CategoriesView({super.key});

  Future<void> _showCategoryDialog(BuildContext context, {Category? existing}) async {
    final textController = TextEditingController(text: existing?.name ?? '');
    final isEdit = existing != null;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'تعديل اسم القسم' : 'إضافة قسم جديد'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'اسم القسم',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          Obx(
            () => ElevatedButton(
              onPressed: controller.isSubmitting.value
                  ? null
                  : () async {
                      final ok = isEdit
                          ? await controller.editCategory(
                              id: existing.id,
                              name: textController.text,
                            )
                          : await controller.addCategory(textController.text);
                      if (ok && ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                    },
              child: Text(isEdit ? 'حفظ التعديل' : 'إضافة'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الأقسام (/api/Categories)'),
            if (authController.currentUserEmail.isNotEmpty)
              Text(
                authController.currentUserEmail,
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: authController.logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(context),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: controller.fetchCategories,
        child: Obx(() {
          // 1. حالة التحميل
          if (controller.isLoading.value && controller.categories.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. حالة الخطأ
          if (controller.errorMessage.value != null && controller.categories.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 120),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
                        const SizedBox(height: 12),
                        Text(
                          controller.errorMessage.value!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: controller.fetchCategories,
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          // 3. حالة الفراغ
          if (controller.categories.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 140),
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.category_outlined, size: 52, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('لا توجد أقسام حالياً. اسحب للأسفل أو اضغط + للإضافة.'),
                    ],
                  ),
                ),
              ],
            );
          }

          // 4. عرض القائمة مع إمكانية السحب للتحديث (Pull-to-Refresh)
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            itemCount: controller.categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = controller.categories[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${item.id}')),
                  title: Text(item.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'تعديل',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showCategoryDialog(context, existing: item),
                      ),
                      IconButton(
                        tooltip: 'حذف',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => controller.removeCategory(item.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
