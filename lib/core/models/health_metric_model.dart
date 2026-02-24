import 'package:uuid/uuid.dart';

class HealthMetricModel {
  final String id;
  final String userId;
  final String type; // bmi, bmr, calories, water
  final double value;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  HealthMetricModel({
    String? id,
    required this.userId,
    required this.type,
    required this.value,
    this.metadata,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory HealthMetricModel.fromMap(Map<String, dynamic> map) {
    return HealthMetricModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      type: map['type'] as String,
      value: (map['value'] as num).toDouble(),
      metadata: map['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'value': value,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
