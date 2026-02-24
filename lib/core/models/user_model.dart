class UserModel {
  final String id;
  final String email;
  final String? fullName;
  final String? avatarUrl;
  final bool isStudentMode;
  final String? selectedCountry;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.avatarUrl,
    this.isStudentMode = false,
    this.selectedCountry = 'PK',
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      email: map['email'] as String,
      fullName: map['full_name'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      isStudentMode: map['is_student_mode'] as bool? ?? false,
      selectedCountry: map['selected_country'] as String? ?? 'PK',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'is_student_mode': isStudentMode,
      'selected_country': selectedCountry,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? fullName,
    String? avatarUrl,
    bool? isStudentMode,
    String? selectedCountry,
  }) {
    return UserModel(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isStudentMode: isStudentMode ?? this.isStudentMode,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      createdAt: createdAt,
    );
  }
}
