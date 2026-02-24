import 'package:uuid/uuid.dart';

enum MessageRole { user, assistant, system }

class MessageModel {
  final String id;
  final String conversationId;
  final String content;
  final MessageRole role;
  final String? imageUrl;
  final bool isEmergency;
  final DateTime createdAt;

  MessageModel({
    String? id,
    required this.conversationId,
    required this.content,
    required this.role,
    this.imageUrl,
    this.isEmergency = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as String,
      conversationId: map['conversation_id'] as String,
      content: map['content'] as String,
      role: MessageRole.values.firstWhere(
        (e) => e.name == (map['role'] as String),
        orElse: () => MessageRole.user,
      ),
      imageUrl: map['image_url'] as String?,
      isEmergency: map['is_emergency'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'content': content,
      'role': role.name,
      'image_url': imageUrl,
      'is_emergency': isEmergency,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ConversationModel {
  final String id;
  final String userId;
  final String title;
  final bool isStudentMode;
  final DateTime createdAt;
  final DateTime updatedAt;

  ConversationModel({
    String? id,
    required this.userId,
    required this.title,
    this.isStudentMode = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      isStudentMode: map['is_student_mode'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'is_student_mode': isStudentMode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
