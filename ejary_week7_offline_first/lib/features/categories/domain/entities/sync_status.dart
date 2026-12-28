enum SyncStatus {
  synced,
  pendingCreate,
  pendingUpdate,
  pendingDelete;

  String get wireValue {
    switch (this) {
      case SyncStatus.synced:
        return 'synced';
      case SyncStatus.pendingCreate:
        return 'pendingCreate';
      case SyncStatus.pendingUpdate:
        return 'pendingUpdate';
      case SyncStatus.pendingDelete:
        return 'pendingDelete';
    }
  }

  static SyncStatus fromWireValue(String? value) {
    switch (value) {
      case 'pendingCreate':
        return SyncStatus.pendingCreate;
      case 'pendingUpdate':
        return SyncStatus.pendingUpdate;
      case 'pendingDelete':
        return SyncStatus.pendingDelete;
      case 'synced':
      default:
        return SyncStatus.synced;
    }
  }

  bool get isPending => this != SyncStatus.synced;
}
