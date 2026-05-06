import '../services/storage_service.dart';

class SyncService {
  /// Simulates syncing unsynced incidents to a remote server.
  /// In a real app, this would POST to a REST API or Firebase.
  static Future<int> syncPendingIncidents() async {
    final unsynced = StorageService.getUnsyncedIncidents();
    int syncedCount = 0;

    for (final incident in unsynced) {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 200));
      await StorageService.markAsSynced(incident.id);
      syncedCount++;
    }

    return syncedCount;
  }

  static int getPendingSyncCount() {
    return StorageService.getUnsyncedIncidents().length;
  }
}
