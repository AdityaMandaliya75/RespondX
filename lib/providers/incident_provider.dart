import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/incident.dart';
import '../services/storage_service.dart';

class IncidentProvider with ChangeNotifier {
  List<Incident> _incidents = [];
  final _uuid = const Uuid();

  List<Incident> get incidents => List.unmodifiable(_incidents);

  // ─── Initialization ────────────────────────────────────────────────────────

  Future<void> loadIncidents() async {
    _incidents = StorageService.getAllIncidents();
    _sortIncidents();
    notifyListeners();
  }

  // ─── CRUD ──────────────────────────────────────────────────────────────────

  Future<Incident> addIncident({
    required String title,
    required String description,
    required IncidentCategory category,
    required IncidentPriority priority,
    required String location,
    double? latitude,
    double? longitude,
  }) async {
    final incident = Incident(
      id: _uuid.v4(),
      title: title,
      description: description,
      category: category,
      priority: priority,
      location: location,
      latitude: latitude,
      longitude: longitude,
      reportedAt: DateTime.now(),
      isSynced: false,
    );

    await StorageService.addIncident(incident);
    _incidents.add(incident);
    _sortIncidents();
    notifyListeners();
    return incident;
  }

  Future<void> updateStatus(String id, IncidentStatus status) async {
    final index = _incidents.indexWhere((i) => i.id == id);
    if (index != -1) {
      _incidents[index] = _incidents[index].copyWith(status: status, isSynced: false);
      await StorageService.updateIncident(_incidents[index]);
      _sortIncidents();
      notifyListeners();
    }
  }

  Future<void> assignResponder(String id, String responder) async {
    final index = _incidents.indexWhere((i) => i.id == id);
    if (index != -1) {
      _incidents[index] = _incidents[index].copyWith(
        assignedResponder: responder,
        isSynced: false,
      );
      await StorageService.updateIncident(_incidents[index]);
      notifyListeners();
    }
  }

  Future<void> deleteIncident(String id) async {
    await StorageService.deleteIncident(id);
    _incidents.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  Incident? getById(String id) {
    try {
      return _incidents.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─── Priority Handling / Sorting ───────────────────────────────────────────

  void _sortIncidents() {
    _incidents.sort((a, b) {
      // Primary: priority weight descending (critical first)
      final priorityCompare = b.priority.weight.compareTo(a.priority.weight);
      if (priorityCompare != 0) return priorityCompare;
      // Secondary: newest first
      return b.reportedAt.compareTo(a.reportedAt);
    });
  }

  // ─── Filtered / Searched lists ─────────────────────────────────────────────

  List<Incident> search(String query) {
    if (query.isEmpty) return incidents;
    final q = query.toLowerCase();
    return _incidents.where((i) {
      return i.title.toLowerCase().contains(q) ||
          i.description.toLowerCase().contains(q) ||
          i.shortId.toLowerCase().contains(q) ||
          i.id.toLowerCase().contains(q) ||
          i.location.toLowerCase().contains(q);
    }).toList();
  }

  List<Incident> filter({
    IncidentStatus? status,
    IncidentPriority? priority,
    IncidentCategory? category,
  }) {
    return _incidents.where((i) {
      if (status != null && i.status != status) return false;
      if (priority != null && i.priority != priority) return false;
      if (category != null && i.category != category) return false;
      return true;
    }).toList();
  }

  List<Incident> searchAndFilter({
    String query = '',
    IncidentStatus? status,
    IncidentPriority? priority,
    IncidentCategory? category,
  }) {
    List<Incident> results = query.isEmpty ? incidents : search(query);
    return results.where((i) {
      if (status != null && i.status != status) return false;
      if (priority != null && i.priority != priority) return false;
      if (category != null && i.category != category) return false;
      return true;
    }).toList();
  }

  // ─── Dashboard Stats ──────────────────────────────────────────────────────

  int get totalCount => _incidents.length;

  int get activeCount =>
      _incidents.where((i) => i.status != IncidentStatus.resolved).length;

  int get resolvedCount =>
      _incidents.where((i) => i.status == IncidentStatus.resolved).length;

  int get criticalCount =>
      _incidents.where((i) => i.priority == IncidentPriority.critical).length;

  int get highCount =>
      _incidents.where((i) => i.priority == IncidentPriority.high).length;

  int get mediumCount =>
      _incidents.where((i) => i.priority == IncidentPriority.medium).length;

  int get lowCount =>
      _incidents.where((i) => i.priority == IncidentPriority.low).length;

  int get reportedCount =>
      _incidents.where((i) => i.status == IncidentStatus.reported).length;

  int get inProgressCount =>
      _incidents.where((i) => i.status == IncidentStatus.inProgress).length;

  int get unsyncedCount => _incidents.where((i) => !i.isSynced).length;

  Map<IncidentCategory, int> get categoryDistribution {
    final map = <IncidentCategory, int>{};
    for (final cat in IncidentCategory.values) {
      final count = _incidents.where((i) => i.category == cat).length;
      if (count > 0) map[cat] = count;
    }
    return map;
  }

  // ─── Sync ──────────────────────────────────────────────────────────────────

  Future<void> markAllSynced() async {
    for (int i = 0; i < _incidents.length; i++) {
      if (!_incidents[i].isSynced) {
        _incidents[i] = _incidents[i].copyWith(isSynced: true);
        await StorageService.updateIncident(_incidents[i]);
      }
    }
    notifyListeners();
  }
}
