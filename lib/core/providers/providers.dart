import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../models/medication_model.dart';
import '../models/medical_history_model.dart';
import '../models/health_metric_model.dart';
import '../models/flashcard_model.dart';
import '../services/ai_service.dart';
import '../services/supabase_service.dart';

// Auth state
final authStateProvider = StreamProvider((ref) {
  return SupabaseService.client.auth.onAuthStateChange;
});

// Student mode toggle
final studentModeProvider = StateProvider<bool>((ref) => false);

// Selected country for emergency
final selectedCountryProvider = StateProvider<String>((ref) => 'PK');

// ==================== CHAT ====================

class ChatNotifier extends StateNotifier<List<MessageModel>> {
  ChatNotifier() : super([]);

  String? _conversationId;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? get conversationId => _conversationId;

  Future<void> loadConversation(String conversationId) async {
    _conversationId = conversationId;
    try {
      final messages = await SupabaseService.getMessages(conversationId);
      state =
          messages.map((m) => MessageModel.fromMap(m)).toList();
    } catch (e) {
      // If offline, start with empty
      state = [];
    }
  }

  Future<void> startNewConversation({bool isStudentMode = false}) async {
    try {
      final conv = await SupabaseService.createConversation(
        title: 'New Chat - ${DateTime.now().toString().substring(0, 16)}',
        isStudentMode: isStudentMode,
      );
      _conversationId = conv['id'] as String;
    } catch (e) {
      _conversationId = const Uuid().v4();
    }
    state = [];
  }

  Future<({bool isEmergency, String response})> sendMessage(
    String content, {
    String? medicalContext,
    bool isStudentMode = false,
  }) async {
    if (_conversationId == null) {
      await startNewConversation(isStudentMode: isStudentMode);
    }

    // Check for emergency
    final isEmergency = AIService.containsEmergencyKeyword(content);

    // Add user message
    final userMsg = MessageModel(
      conversationId: _conversationId!,
      content: content,
      role: MessageRole.user,
      isEmergency: isEmergency,
    );
    state = [...state, userMsg];

    // Save to DB
    try {
      await SupabaseService.saveMessage(userMsg.toMap());
    } catch (_) {}

    _isLoading = true;
    state = [...state]; // trigger rebuild

    // Build conversation history for context
    final history = state
        .where((m) => m.role != MessageRole.system)
        .toList()
        .reversed
        .take(20)
        .toList()
        .reversed
        .map((m) => {'role': m.role.name, 'content': m.content})
        .toList();

    // Remove last (current) message from history
    if (history.isNotEmpty) history.removeLast();

    // Get AI response
    final response = await AIService.sendChatMessage(
      userMessage: content,
      conversationHistory: history,
      medicalContext: medicalContext,
      isStudentMode: isStudentMode,
    );

    _isLoading = false;

    // Add AI reply
    final aiMsg = MessageModel(
      conversationId: _conversationId!,
      content: response,
      role: MessageRole.assistant,
      isEmergency: isEmergency,
    );
    state = [...state, aiMsg];

    // Save to DB
    try {
      await SupabaseService.saveMessage(aiMsg.toMap());
    } catch (_) {}

    return (isEmergency: isEmergency, response: response);
  }

  Future<String> sendImageMessage(
    String base64Image,
    String mimeType, {
    String? userPrompt,
  }) async {
    if (_conversationId == null) await startNewConversation();

    final userMsg = MessageModel(
      conversationId: _conversationId!,
      content: userPrompt ?? '📷 Image uploaded for analysis',
      role: MessageRole.user,
    );
    state = [...state, userMsg];

    _isLoading = true;
    state = [...state];

    final response = await AIService.analyzeImage(
      base64Image: base64Image,
      mimeType: mimeType,
      userPrompt: userPrompt,
    );

    _isLoading = false;

    final aiMsg = MessageModel(
      conversationId: _conversationId!,
      content: response,
      role: MessageRole.assistant,
    );
    state = [...state, aiMsg];

    try {
      await SupabaseService.saveMessage(userMsg.toMap());
      await SupabaseService.saveMessage(aiMsg.toMap());
    } catch (_) {}

    return response;
  }
}

final chatProvider =
    StateNotifierProvider<ChatNotifier, List<MessageModel>>((ref) {
  return ChatNotifier();
});

final chatLoadingProvider = Provider<bool>((ref) {
  return ref.watch(chatProvider.notifier).isLoading;
});

// ==================== MEDICATIONS ====================

class MedicationNotifier extends StateNotifier<List<MedicationModel>> {
  MedicationNotifier() : super([]);

  Future<void> loadMedications() async {
    try {
      final data = await SupabaseService.getMedications();
      state = data.map((m) => MedicationModel.fromMap(m)).toList();
    } catch (e) {
      state = [];
    }
  }

  Future<void> addMedication(MedicationModel med) async {
    try {
      await SupabaseService.addMedication(med.toMap());
      state = [med, ...state];
    } catch (e) {
      state = [med, ...state]; // Add locally even if sync fails
    }
  }

  Future<void> deleteMedication(String id) async {
    try {
      await SupabaseService.deleteMedication(id);
    } catch (_) {}
    state = state.where((m) => m.id != id).toList();
  }

  Future<void> toggleActive(String id) async {
    state = state.map((m) {
      if (m.id == id) {
        final updated = m.copyWith(isActive: !m.isActive);
        try {
          SupabaseService.updateMedication(id, {'is_active': updated.isActive});
        } catch (_) {}
        return updated;
      }
      return m;
    }).toList();
  }

  Future<void> logMedication(String medicationId, String status) async {
    final log = MedicationLogModel(
      medicationId: medicationId,
      userId: SupabaseService.userId ?? '',
      status: status,
      scheduledTime: DateTime.now(),
      takenAt: status == 'taken' ? DateTime.now() : null,
    );
    try {
      await SupabaseService.logMedication(log.toMap());
    } catch (_) {}
  }
}

final medicationProvider =
    StateNotifierProvider<MedicationNotifier, List<MedicationModel>>((ref) {
  return MedicationNotifier();
});

// ==================== MEDICAL HISTORY ====================

class MedicalHistoryNotifier extends StateNotifier<MedicalHistoryModel?> {
  MedicalHistoryNotifier() : super(null);

  Future<void> load() async {
    try {
      final data = await SupabaseService.getMedicalHistory();
      if (data != null) {
        state = MedicalHistoryModel.fromMap(data);
      }
    } catch (_) {}
  }

  Future<void> save(MedicalHistoryModel history) async {
    state = history;
    try {
      await SupabaseService.saveMedicalHistory(history.toMap());
    } catch (_) {}
  }
}

final medicalHistoryProvider =
    StateNotifierProvider<MedicalHistoryNotifier, MedicalHistoryModel?>((ref) {
  return MedicalHistoryNotifier();
});

// ==================== HEALTH METRICS ====================

class HealthMetricsNotifier extends StateNotifier<List<HealthMetricModel>> {
  HealthMetricsNotifier() : super([]);

  Future<void> loadMetrics({String? type}) async {
    try {
      final data = await SupabaseService.getHealthMetrics(type: type);
      state = data.map((m) => HealthMetricModel.fromMap(m)).toList();
    } catch (_) {
      state = [];
    }
  }

  Future<void> addMetric(HealthMetricModel metric) async {
    try {
      await SupabaseService.saveHealthMetric(metric.toMap());
    } catch (_) {}
    state = [metric, ...state];
  }
}

final healthMetricsProvider =
    StateNotifierProvider<HealthMetricsNotifier, List<HealthMetricModel>>((ref) {
  return HealthMetricsNotifier();
});

// ==================== WATER INTAKE ====================

final waterIntakeProvider = StateProvider<double>((ref) => 0.0);
final waterGoalProvider = StateProvider<double>((ref) => 2500.0); // ml

// ==================== STUDENT / FLASHCARDS ====================

class FlashcardNotifier extends StateNotifier<List<FlashcardModel>> {
  FlashcardNotifier() : super([]);

  Future<void> loadFlashcards({String? topic}) async {
    try {
      final data = await SupabaseService.getFlashcards(topic: topic);
      state = data.map((f) => FlashcardModel.fromMap(f)).toList();
    } catch (_) {
      state = [];
    }
  }

  Future<List<FlashcardModel>> generateFlashcards(String topic) async {
    final raw = await AIService.generateFlashcards(topic: topic);
    try {
      // Clean the response - remove markdown code blocks if present
      String cleaned = raw.trim();
      if (cleaned.startsWith('```')) {
        cleaned = cleaned.replaceAll(RegExp(r'^```\w*\n?'), '');
        cleaned = cleaned.replaceAll(RegExp(r'\n?```$'), '');
      }
      final list = jsonDecode(cleaned) as List;
      final cards = list.map((item) {
        final card = FlashcardModel(
          id: const Uuid().v4(),
          userId: SupabaseService.userId ?? '',
          topic: topic,
          question: item['question'] as String,
          answer: item['answer'] as String,
        );
        return card;
      }).toList();

      // Save to DB
      for (final card in cards) {
        try {
          await SupabaseService.saveFlashcard(card.toMap());
        } catch (_) {}
      }

      state = [...cards, ...state];
      return cards;
    } catch (e) {
      return [];
    }
  }
}

final flashcardProvider =
    StateNotifierProvider<FlashcardNotifier, List<FlashcardModel>>((ref) {
  return FlashcardNotifier();
});

// Quiz state
final quizQuestionsProvider = StateProvider<List<QuizQuestion>>((ref) => []);
final quizScoreProvider = StateProvider<int>((ref) => 0);
final quizCurrentIndexProvider = StateProvider<int>((ref) => 0);

// ==================== ANALYTICS ====================

final messageCountProvider = FutureProvider<int>((ref) async {
  try {
    return await SupabaseService.getMessageCount();
  } catch (_) {
    return 0;
  }
});

final medicationAdherenceProvider = FutureProvider<double>((ref) async {
  try {
    return await SupabaseService.getMedicationAdherence();
  } catch (_) {
    return 0;
  }
});
