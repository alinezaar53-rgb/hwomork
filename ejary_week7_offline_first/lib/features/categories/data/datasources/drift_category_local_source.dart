import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';
import 'category_local_source.dart';

class DriftCategoryLocalSource implements CategoryLocalSource {
  final AppDatabase _db;

  DriftCategoryLocalSource(this._db);

  Category _mapRow(CategoriesTableData row) {
    return Category(
      localId: row.localId,
      serverId: row.serverId,
      name: row.name,
      syncStatus: SyncStatus.fromWireValue(row.syncStatus),
      previousName: row.previousName,
      updatedAt: row.updatedAt,
    );
  }

  @override
  Future<List<Category>> getAllCategories() async {
    final rows = await (_db.select(_db.categoriesTable)
          ..orderBy([(t) => OrderingTerm.desc(t.localId)]))
        .get();
    return rows.map(_mapRow).toList();
  }

  @override
  Future<Category?> getByLocalId(int localId) async {
    final row = await (_db.select(_db.categoriesTable)
          ..where((t) => t.localId.equals(localId)))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<int> insertCategory(Category category) async {
    return _db.into(_db.categoriesTable).insert(
          CategoriesTableCompanion.insert(
            serverId: Value(category.serverId),
            name: category.name,
            syncStatus: Value(category.syncStatus.wireValue),
            previousName: Value(category.previousName),
            updatedAt: Value(category.updatedAt),
          ),
        );
  }

  @override
  Future<void> updateCategory(Category category) async {
    await (_db.update(_db.categoriesTable)
          ..where((t) => t.localId.equals(category.localId)))
        .write(
      CategoriesTableCompanion(
        serverId: Value(category.serverId),
        name: Value(category.name),
        syncStatus: Value(category.syncStatus.wireValue),
        previousName: Value(category.previousName),
        updatedAt: Value(category.updatedAt),
      ),
    );
  }

  @override
  Future<void> deleteByLocalId(int localId) async {
    await (_db.delete(_db.categoriesTable)
          ..where((t) => t.localId.equals(localId)))
        .go();
  }

  @override
  Future<void> replaceSyncedCategories(List<Category> remoteCategories) async {
    await _db.transaction(() async {
      final existing = await getAllCategories();
      final pendingServerIds = existing
          .where((c) => c.syncStatus.isPending && c.serverId != null)
          .map((c) => c.serverId!)
          .toSet();

      await (_db.delete(_db.categoriesTable)
            ..where((t) => t.syncStatus.equals(SyncStatus.synced.wireValue)))
          .go();

      for (final remote in remoteCategories) {
        if (remote.serverId != null && pendingServerIds.contains(remote.serverId)) {
          continue;
        }
        await _db.into(_db.categoriesTable).insert(
              CategoriesTableCompanion.insert(
                serverId: Value(remote.serverId),
                name: remote.name,
                syncStatus: Value(SyncStatus.synced.wireValue),
                updatedAt: Value(remote.updatedAt),
              ),
            );
      }
    });
  }
}
