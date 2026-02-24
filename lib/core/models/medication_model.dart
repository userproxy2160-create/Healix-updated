import 'package:uuid/uuid.dart';

class MedicationModel {
  final String id;
  final String userId;
  final String name;
  final String dosage;
  final String frequency;
  final List<String> times;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;

  MedicationModel({
    String? id,
    required this.userId,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
    this.notes,
    this.isActive = true,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory MedicationModel.fromMap(Map<String, dynamic> map) {
    return MedicationModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      frequency: map['frequency'] as String,
      times: List<String>.from(map['times'] as List),
      notes: map['notes'] as String?,
      isActive: map['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'times': times,
      'notes': notes,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  MedicationModel copyWith({
    String? name,
    String? dosage,
    String? frequency,
    List<String>? times,
    String? notes,
    bool? isActive,
  }) {
    return MedicationModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}

class MedicationLogModel {
  final String id;
  final String medicationId;
  final String userId;
  final String status; // taken, skipped, missed
  final DateTime scheduledTime;
  final DateTime? takenAt;
  final DateTime createdAt;

  MedicationLogModel({
    String? id,
    required this.medicationId,
    required this.userId,
    required this.status,
    required this.scheduledTime,
    this.takenAt,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory MedicationLogModel.fromMap(Map<String, dynamic> map) {
    return MedicationLogModel(
      id: map['id'] as String,
      medicationId: map['medication_id'] as String,
      userId: map['user_id'] as String,
      status: map['status'] as String,
      scheduledTime: DateTime.parse(map['scheduled_time'] as String),
      takenAt: map['taken_at'] != null
          ? DateTime.parse(map['taken_at'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'user_id': userId,
      'status': status,
      'scheduled_time': scheduledTime.toIso8601String(),
      'taken_at': takenAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
