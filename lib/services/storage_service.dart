import 'package:hive_flutter/hive_flutter.dart';
import '../models/incident.dart';

class StorageService {
  static const String _incidentsBoxName = 'incidents';
  static late Box<Incident> _incidentsBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(IncidentAdapter());
    Hive.registerAdapter(IncidentCategoryAdapter());
    Hive.registerAdapter(IncidentPriorityAdapter());
    Hive.registerAdapter(IncidentStatusAdapter());

    _incidentsBox = await Hive.openBox<Incident>(_incidentsBoxName);
  }

  // ─── CRUD Operations ──────────────────────────────────────────────────────

  static List<Incident> getAllIncidents() {
    return _incidentsBox.values.toList();
  }

  static Future<void> addIncident(Incident incident) async {
    await _incidentsBox.put(incident.id, incident);
  }

  static Future<void> updateIncident(Incident incident) async {
    await _incidentsBox.put(incident.id, incident);
  }

  static Future<void> deleteIncident(String id) async {
    await _incidentsBox.delete(id);
  }

  static Incident? getIncidentById(String id) {
    return _incidentsBox.get(id);
  }

  // ─── Sync helpers ─────────────────────────────────────────────────────────

  static List<Incident> getUnsyncedIncidents() {
    return _incidentsBox.values.where((i) => !i.isSynced).toList();
  }

  static Future<void> markAsSynced(String id) async {
    final incident = _incidentsBox.get(id);
    if (incident != null) {
      incident.isSynced = true;
      await _incidentsBox.put(id, incident);
    }
  }

  static Future<void> clearAll() async {
    await _incidentsBox.clear();
  }
}
