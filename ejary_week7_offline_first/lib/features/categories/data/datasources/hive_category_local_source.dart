import 'package:hive/hive.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';
import 'category_local_source.dart';

class HiveCategoryLocalSource implements CategoryLocalSource {
  final Box<Map> _box;
  int _nextKey = 1;

  HiveCategoryLocalSource(this._box) {
    final keys = _box.keys.whereType<int>().toList();
    if (keys.isNotEmpty) {
      keys.sort();
      _nextKey = keys.last + 1;
    }
  }

  @override
  Future<List<Category>> getAllCategories() async {
    final result = <Category>[];
    for (final key in _box.keys.whereType<int>()) {
      final raw = _box.get(key);
      if (raw != null) {
        final copy = Map<dynamic, dynamic>.from(raw);
        copy['localId'] = key;
        result.add(Category.fromMap(copy));
      }
    }
    result.sort((a, b) => b.localId.compareTo(a.localId));
    return result;
  }

  @override
  Future<Category?> getByLocalId(int localId) async {
    final raw = _box.get(localId);
    if (raw == null) return null;
    final copy = Map<dynamic, dynamic>.from(raw);
    copy['localId'] = localId;
    return Category.fromMap(copy);
  }

  @override
  Future<int> insertCategory(Category category) async {
    final id = _nextKey++;
    final item = category.copyWith(localId: id);
    await _box.put(id, item.toMap());
    return id;
  }

  @override
  Future<void> updateCategory(Category category) async {
    if (category.localId <= 0) return;
    await _box.put(category.localId, category.toMap());
  }

  @override
  Future<void> deleteByLocalId(int localId) async {
    await _box.delete(localId);
  }

  @override
  Future<void> replaceSyncedCategories(List<Category> remoteCategories) async {
    final all = await getAllCategories();
    final pendingServerIds = all
        .where((c) => c.syncStatus.isPending && c.serverId != null)
        .map((c) => c.serverId!)
        .toSet();

    for (final item in all) {
      if (item.syncStatus == SyncStatus.synced) {
        await _box.delete(item.localId);
      }
    }

    for (final remote in remoteCategories) {
      if (remote.serverId != null && pendingServerIds.contains(remote.serverId)) {
        continue;
      }
      await insertCategory(remote.copyWith(syncStatus: SyncStatus.synced));
    }
  }
}
