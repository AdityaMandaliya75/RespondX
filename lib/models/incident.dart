import 'package:hive/hive.dart';

// ─── Enums ───────────────────────────────────────────────────────────────────

class IncidentCategoryAdapter extends TypeAdapter<IncidentCategory> {
  @override
  final int typeId = 1;

  @override
  IncidentCategory read(BinaryReader reader) {
    return IncidentCategory.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, IncidentCategory obj) {
    writer.writeByte(obj.index);
  }
}

enum IncidentCategory {
  medical,
  fire,
  security,
  naturalDisaster,
  accident,
  infrastructure,
  other;

  String get label {
    switch (this) {
      case IncidentCategory.medical:
        return 'Medical';
      case IncidentCategory.fire:
        return 'Fire';
      case IncidentCategory.security:
        return 'Security';
      case IncidentCategory.naturalDisaster:
        return 'Natural Disaster';
      case IncidentCategory.accident:
        return 'Accident';
      case IncidentCategory.infrastructure:
        return 'Infrastructure';
      case IncidentCategory.other:
        return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case IncidentCategory.medical:
        return '🏥';
      case IncidentCategory.fire:
        return '🔥';
      case IncidentCategory.security:
        return '🛡️';
      case IncidentCategory.naturalDisaster:
        return '🌪️';
      case IncidentCategory.accident:
        return '🚗';
      case IncidentCategory.infrastructure:
        return '🏗️';
      case IncidentCategory.other:
        return '📋';
    }
  }
}

class IncidentPriorityAdapter extends TypeAdapter<IncidentPriority> {
  @override
  final int typeId = 2;

  @override
  IncidentPriority read(BinaryReader reader) {
    return IncidentPriority.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, IncidentPriority obj) {
    writer.writeByte(obj.index);
  }
}

enum IncidentPriority {
  low,
  medium,
  high,
  critical;

  String get label {
    switch (this) {
      case IncidentPriority.low:
        return 'Low';
      case IncidentPriority.medium:
        return 'Medium';
      case IncidentPriority.high:
        return 'High';
      case IncidentPriority.critical:
        return 'Critical';
    }
  }

  int get weight {
    switch (this) {
      case IncidentPriority.low:
        return 1;
      case IncidentPriority.medium:
        return 2;
      case IncidentPriority.high:
        return 3;
      case IncidentPriority.critical:
        return 4;
    }
  }
}

class IncidentStatusAdapter extends TypeAdapter<IncidentStatus> {
  @override
  final int typeId = 3;

  @override
  IncidentStatus read(BinaryReader reader) {
    return IncidentStatus.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, IncidentStatus obj) {
    writer.writeByte(obj.index);
  }
}

enum IncidentStatus {
  reported,
  inProgress,
  resolved;

  String get label {
    switch (this) {
      case IncidentStatus.reported:
        return 'Reported';
      case IncidentStatus.inProgress:
        return 'In Progress';
      case IncidentStatus.resolved:
        return 'Resolved';
    }
  }
}

// ─── Incident Model ──────────────────────────────────────────────────────────

class IncidentAdapter extends TypeAdapter<Incident> {
  @override
  final int typeId = 0;

  @override
  Incident read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return Incident(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      category: fields[3] as IncidentCategory,
      priority: fields[4] as IncidentPriority,
      status: fields[5] as IncidentStatus,
      location: fields[6] as String,
      latitude: fields[7] as double?,
      longitude: fields[8] as double?,
      reportedAt: DateTime.fromMillisecondsSinceEpoch(fields[9] as int),
      assignedResponder: fields[10] as String?,
      isSynced: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Incident obj) {
    writer.writeByte(12); // number of fields
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.title);
    writer.writeByte(2);
    writer.write(obj.description);
    writer.writeByte(3);
    writer.write(obj.category);
    writer.writeByte(4);
    writer.write(obj.priority);
    writer.writeByte(5);
    writer.write(obj.status);
    writer.writeByte(6);
    writer.write(obj.location);
    writer.writeByte(7);
    writer.write(obj.latitude);
    writer.writeByte(8);
    writer.write(obj.longitude);
    writer.writeByte(9);
    writer.write(obj.reportedAt.millisecondsSinceEpoch);
    writer.writeByte(10);
    writer.write(obj.assignedResponder);
    writer.writeByte(11);
    writer.write(obj.isSynced);
  }
}

class Incident {
  final String id;
  final String title;
  final String description;
  final IncidentCategory category;
  final IncidentPriority priority;
  IncidentStatus status;
  final String location;
  final double? latitude;
  final double? longitude;
  final DateTime reportedAt;
  String? assignedResponder;
  bool isSynced;

  Incident({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    this.status = IncidentStatus.reported,
    required this.location,
    this.latitude,
    this.longitude,
    required this.reportedAt,
    this.assignedResponder,
    this.isSynced = false,
  });

  Incident copyWith({
    String? id,
    String? title,
    String? description,
    IncidentCategory? category,
    IncidentPriority? priority,
    IncidentStatus? status,
    String? location,
    double? latitude,
    double? longitude,
    DateTime? reportedAt,
    String? assignedResponder,
    bool? isSynced,
  }) {
    return Incident(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      reportedAt: reportedAt ?? this.reportedAt,
      assignedResponder: assignedResponder ?? this.assignedResponder,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  String get shortId => id.substring(0, 8).toUpperCase();
}
