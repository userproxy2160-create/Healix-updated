class MedicalHistoryModel {
  final String id;
  final String userId;
  final List<String> allergies;
  final List<String> chronicDiseases;
  final String? bloodGroup;
  final List<String> currentMedications;
  final List<String> previousSurgeries;
  final String? additionalNotes;
  final DateTime updatedAt;

  MedicalHistoryModel({
    required this.id,
    required this.userId,
    this.allergies = const [],
    this.chronicDiseases = const [],
    this.bloodGroup,
    this.currentMedications = const [],
    this.previousSurgeries = const [],
    this.additionalNotes,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory MedicalHistoryModel.fromMap(Map<String, dynamic> map) {
    return MedicalHistoryModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      allergies: List<String>.from(map['allergies'] as List? ?? []),
      chronicDiseases:
          List<String>.from(map['chronic_diseases'] as List? ?? []),
      bloodGroup: map['blood_group'] as String?,
      currentMedications:
          List<String>.from(map['current_medications'] as List? ?? []),
      previousSurgeries:
          List<String>.from(map['previous_surgeries'] as List? ?? []),
      additionalNotes: map['additional_notes'] as String?,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'allergies': allergies,
      'chronic_diseases': chronicDiseases,
      'blood_group': bloodGroup,
      'current_medications': currentMedications,
      'previous_surgeries': previousSurgeries,
      'additional_notes': additionalNotes,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  MedicalHistoryModel copyWith({
    List<String>? allergies,
    List<String>? chronicDiseases,
    String? bloodGroup,
    List<String>? currentMedications,
    List<String>? previousSurgeries,
    String? additionalNotes,
  }) {
    return MedicalHistoryModel(
      id: id,
      userId: userId,
      allergies: allergies ?? this.allergies,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      currentMedications: currentMedications ?? this.currentMedications,
      previousSurgeries: previousSurgeries ?? this.previousSurgeries,
      additionalNotes: additionalNotes ?? this.additionalNotes,
    );
  }

  String toContextString() {
    final parts = <String>[];
    if (allergies.isNotEmpty) parts.add('Allergies: ${allergies.join(", ")}');
    if (chronicDiseases.isNotEmpty)
      parts.add('Chronic Diseases: ${chronicDiseases.join(", ")}');
    if (bloodGroup != null) parts.add('Blood Group: $bloodGroup');
    if (currentMedications.isNotEmpty)
      parts.add('Current Medications: ${currentMedications.join(", ")}');
    if (previousSurgeries.isNotEmpty)
      parts.add('Previous Surgeries: ${previousSurgeries.join(", ")}');
    return parts.join('\n');
  }
}
