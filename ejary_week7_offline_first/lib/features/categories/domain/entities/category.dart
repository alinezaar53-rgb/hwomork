import 'sync_status.dart';

class Category {
  final int localId;
  final int? serverId;
  final String name;
  final SyncStatus syncStatus;
  final String? previousName;
  final DateTime updatedAt;

  const Category({
    this.localId = 0,
    this.serverId,
    required this.name,
    this.syncStatus = SyncStatus.synced,
    this.previousName,
    required this.updatedAt,
  });

  int get effectiveId => serverId ?? localId;

  Category copyWith({
    int? localId,
    int? serverId,
    String? name,
    SyncStatus? syncStatus,
    String? previousName,
    bool clearPreviousName = false,
    DateTime? updatedAt,
  }) {
    return Category(
      localId: localId ?? this.localId,
      serverId: serverId ?? this.serverId,
      name: name ?? this.name,
      syncStatus: syncStatus ?? this.syncStatus,
      previousName: clearPreviousName ? null : (previousName ?? this.previousName),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Category.fromRemoteJson(Map<String, dynamic> json) {
    final parsedId = (json['id'] as num?)?.toInt();
    return Category(
      serverId: parsedId,
      name: (json['name'] ?? json['title'] ?? '').toString(),
      syncStatus: SyncStatus.synced,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toRemoteJson({bool includeId = false}) {
    final map = <String, dynamic>{
      'name': name,
    };
    if (includeId && serverId != null) {
      map['id'] = serverId;
    }
    return map;
  }

  Map<String, dynamic> toMap() {
    return {
      'localId': localId,
      'serverId': serverId,
      'name': name,
      'syncStatus': syncStatus.wireValue,
      'previousName': previousName,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Category.fromMap(Map<dynamic, dynamic> map) {
    return Category(
      localId: (map['localId'] as num?)?.toInt() ?? 0,
      serverId: (map['serverId'] as num?)?.toInt(),
      name: (map['name'] ?? '').toString(),
      syncStatus: SyncStatus.fromWireValue(map['syncStatus']?.toString()),
      previousName: map['previousName']?.toString(),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
