class FlashcardModel {
  final String id;
  final String userId;
  final String topic;
  final String question;
  final String answer;
  final int reviewCount;
  final DateTime createdAt;

  FlashcardModel({
    required this.id,
    required this.userId,
    required this.topic,
    required this.question,
    required this.answer,
    this.reviewCount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory FlashcardModel.fromMap(Map<String, dynamic> map) {
    return FlashcardModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      topic: map['topic'] as String,
      question: map['question'] as String,
      answer: map['answer'] as String,
      reviewCount: map['review_count'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'topic': topic,
      'question': question,
      'answer': answer,
      'review_count': reviewCount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      question: map['question'] as String,
      options: List<String>.from(map['options'] as List),
      correctIndex: map['correctIndex'] as int,
    );
  }
}
