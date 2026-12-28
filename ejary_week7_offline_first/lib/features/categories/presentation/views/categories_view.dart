import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';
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
                          ? await controller.editCategory(existing, textController.text)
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

  Future<void> _showDualDeleteDialog(BuildContext context, Category item) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خيارات الحذف'),
        content: Text('كيف تريد حذف القسم "${item.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.phone_android),
            label: const Text('إزالة من الهاتف فقط'),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await controller.removeLocalOnly(item);
            },
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.delete_forever),
            label: const Text('حذف نهائي'),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await controller.removePermanent(item);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(SyncStatus status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case SyncStatus.synced:
        color = Colors.green;
        label = 'متزامن';
        icon = Icons.cloud_done;
        break;
      case SyncStatus.pendingCreate:
        color = Colors.amber.shade800;
        label = 'إضافة معلقة';
        icon = Icons.add_circle_outline;
        break;
      case SyncStatus.pendingUpdate:
        color = Colors.amber.shade800;
        label = 'تعديل معلق';
        icon = Icons.edit_note;
        break;
      case SyncStatus.pendingDelete:
        color = Colors.blue.shade700;
        label = 'حذف معلق';
        icon = Icons.delete_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final engineName = controller.useHive ? 'Hive' : 'Drift';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الأقسام ($engineName)'),
            if (authController.currentUserEmail.isNotEmpty)
              Text(authController.currentUserEmail, style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'مزامنة الآن',
              onPressed: controller.isSyncing.value ? null : () => controller.syncNow(),
              icon: controller.isSyncing.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
            ),
          ),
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
      body: Column(
        children: [
          // شريط الإحصائيات
          Obx(
            () => Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(label: Text('الإجمالي: ${controller.totalCount}')),
                  Chip(
                    backgroundColor: Colors.green.withOpacity(0.15),
                    label: Text('متزامن: ${controller.syncedCount}'),
                  ),
                  Chip(
                    backgroundColor: Colors.amber.withOpacity(0.2),
                    label: Text('معلق (إضافة/تعديل): ${controller.pendingCreateOrUpdateCount}'),
                  ),
                  Chip(
                    backgroundColor: Colors.blue.withOpacity(0.15),
                    label: Text('حذف معلق: ${controller.pendingDeleteCount}'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => controller.syncNow(),
              child: Obx(() {
                if (controller.isLoading.value && controller.categories.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value != null && controller.categories.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 110),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
                              const SizedBox(height: 12),
                              Text(controller.errorMessage.value!, textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: controller.loadLocalThenSync,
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

                if (controller.categories.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 130),
                      Center(
                        child: Column(
                          children: [
                            Icon(Icons.category_outlined, size: 52, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('لا توجد أقسام محلية. اضغط + لإضافة قسم جديد.'),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = controller.categories[index];
                    final isPendingDelete = item.syncStatus == SyncStatus.pendingDelete;

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${item.effectiveId}')),
                        title: Text(
                          item.name,
                          style: TextStyle(
                            decoration: isPendingDelete ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: _buildStatusBadge(item.syncStatus),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'تعديل',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: isPendingDelete
                                  ? null
                                  : () => _showCategoryDialog(context, existing: item),
                            ),
                            IconButton(
                              tooltip: 'حذف',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _showDualDeleteDialog(context, item),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
