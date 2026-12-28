import 'package:dio/dio.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/network_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final DioClient _dioClient;
  final CategoryLocalSource _localSource;
  final NetworkService _networkService;

  CategoryRepositoryImpl({
    required DioClient dioClient,
    required CategoryLocalSource localSource,
    required NetworkService networkService,
  })  : _dioClient = dioClient,
        _localSource = localSource,
        _networkService = networkService;

  @override
  Future<List<Category>> getLocalCategories() {
    return _localSource.getAllCategories();
  }

  @override
  Future<Category> createCategoryLocalFirst(String name) async {
    final now = DateTime.now();
    final draft = Category(
      name: name.trim(),
      syncStatus: SyncStatus.pendingCreate,
      updatedAt: now,
    );
    final localId = await _localSource.insertCategory(draft);
    return draft.copyWith(localId: localId);
  }

  @override
  Future<Category> updateCategoryLocalFirst(Category existing, String newName) async {
    final previous = existing.syncStatus == SyncStatus.pendingUpdate
        ? (existing.previousName ?? existing.name)
        : existing.name;

    final nextStatus = existing.syncStatus == SyncStatus.pendingCreate
        ? SyncStatus.pendingCreate
        : SyncStatus.pendingUpdate;

    final updated = existing.copyWith(
      name: newName.trim(),
      syncStatus: nextStatus,
      previousName: previous,
      updatedAt: DateTime.now(),
    );
    await _localSource.updateCategory(updated);
    return updated;
  }

  @override
  Future<void> deleteLocalOnly(Category category) async {
    await _localSource.deleteByLocalId(category.localId);
  }

  @override
  Future<void> deleteCategoryServerOrQueue(Category category) async {
    // إذا كان لم يُرفع على الخادم بعد، نحذفه محلياً مباشرة
    if (category.syncStatus == SyncStatus.pendingCreate || category.serverId == null) {
      await _localSource.deleteByLocalId(category.localId);
      return;
    }

    final markedForDelete = category.copyWith(
      syncStatus: SyncStatus.pendingDelete,
      updatedAt: DateTime.now(),
    );
    await _localSource.updateCategory(markedForDelete);

    final online = await _networkService.refreshStatus();
    if (!online) {
      return;
    }

    try {
      await _dioClient.dio.delete('/api/Categories/${category.serverId}');
      await _localSource.deleteByLocalId(category.localId);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code != null && code >= 400 && code < 500) {
        // Rollback في حالة خطأ 4xx
        await _localSource.updateCategory(
          category.copyWith(syncStatus: SyncStatus.synced),
        );
      }
      throw Exception(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<SyncReport> sync() async {
    final online = await _networkService.refreshStatus();
    if (!online) {
      return const SyncReport(
        errorMessage: 'لا يوجد اتصال نشط بالخادم حالياً؛ تم الإبقاء على التغييرات المحلية.',
      );
    }

    int pushed = 0;
    int rolledBack = 0;

    // المرحلة 1: Push Pending (إرسال التغييرات المعلقة إلى الخادم)
    final allLocal = await _localSource.getAllCategories();

    for (final item in allLocal.reversed) {
      if (item.syncStatus == SyncStatus.pendingCreate) {
        try {
          final res = await _dioClient.dio.post(
            '/api/Categories',
            data: item.toRemoteJson(includeId: false),
          );
          final createdServerId = (res.data is Map<String, dynamic>)
              ? (res.data['id'] as num?)?.toInt()
              : null;

          await _localSource.updateCategory(
            item.copyWith(
              serverId: createdServerId ?? item.serverId,
              syncStatus: SyncStatus.synced,
              clearPreviousName: true,
              updatedAt: DateTime.now(),
            ),
          );
          pushed++;
        } on DioException catch (e) {
          final code = e.response?.statusCode;
          if (code != null && code >= 400 && code < 500) {
            // Rollback: إزالة العنصر الذي رفضه الخادم بخطأ 4xx
            await _localSource.deleteByLocalId(item.localId);
            rolledBack++;
          } else {
            return SyncReport(
              pushedCount: pushed,
              rolledBackCount: rolledBack,
              errorMessage: ApiErrorHandler.handle(e),
            );
          }
        }
      } else if (item.syncStatus == SyncStatus.pendingUpdate) {
        try {
          if (item.serverId != null) {
            await _dioClient.dio.put(
              '/api/Categories/${item.serverId}',
              data: item.toRemoteJson(includeId: true),
            );
          }
          await _localSource.updateCategory(
            item.copyWith(
              syncStatus: SyncStatus.synced,
              clearPreviousName: true,
              updatedAt: DateTime.now(),
            ),
          );
          pushed++;
        } on DioException catch (e) {
          final code = e.response?.statusCode;
          if (code != null && code >= 400 && code < 500) {
            // Rollback إلى الاسم السابق وحالة synced عند خطأ 4xx
            await _localSource.updateCategory(
              item.copyWith(
                name: item.previousName ?? item.name,
                syncStatus: SyncStatus.synced,
                clearPreviousName: true,
              ),
            );
            rolledBack++;
          } else {
            return SyncReport(
              pushedCount: pushed,
              rolledBackCount: rolledBack,
              errorMessage: ApiErrorHandler.handle(e),
            );
          }
        }
      } else if (item.syncStatus == SyncStatus.pendingDelete) {
        try {
          if (item.serverId != null) {
            await _dioClient.dio.delete('/api/Categories/${item.serverId}');
          }
          await _localSource.deleteByLocalId(item.localId);
          pushed++;
        } on DioException catch (e) {
          final code = e.response?.statusCode;
          if (code != null && code >= 400 && code < 500) {
            // Rollback: إعادة العنصر كمتزامن عند خطأ 4xx
            await _localSource.updateCategory(
              item.copyWith(syncStatus: SyncStatus.synced),
            );
            rolledBack++;
          } else {
            return SyncReport(
              pushedCount: pushed,
              rolledBackCount: rolledBack,
              errorMessage: ApiErrorHandler.handle(e),
            );
          }
        }
      }
    }

    // المرحلة 2: Pull & Merge (سحب أحدث البيانات من الخادم ودمجها محلياً)
    int pulled = 0;
    try {
      final response = await _dioClient.dio.get('/api/Categories');
      final raw = response.data;
      final List<dynamic> list = raw is List
          ? raw
          : (raw is Map<String, dynamic> && raw['data'] is List)
              ? raw['data'] as List<dynamic>
              : <dynamic>[];

      final remoteItems = list
          .whereType<Map<String, dynamic>>()
          .map(Category.fromRemoteJson)
          .toList();

      await _localSource.replaceSyncedCategories(remoteItems);
      pulled = remoteItems.length;
    } catch (e) {
      return SyncReport(
        pushedCount: pushed,
        rolledBackCount: rolledBack,
        pulledCount: pulled,
        errorMessage: ApiErrorHandler.handle(e),
      );
    }

    return SyncReport(
      pushedCount: pushed,
      rolledBackCount: rolledBack,
      pulledCount: pulled,
    );
  }
}
