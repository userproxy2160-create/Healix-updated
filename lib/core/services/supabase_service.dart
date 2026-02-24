import 'dart:math' as min;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/constants.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
  }

  static User? get currentUser => client.auth.currentUser;
  
  static String? _localGuestId;
  static String? get userId => currentUser?.id ?? _localGuestId;
  static bool get isLoggedIn => currentUser != null || _localGuestId != null;

  static void setGuestMode() {
    _localGuestId = min.Random().nextInt(10000000).toString(); // Simple session ID
  }

  // Auth
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );

    if (response.user != null) {
      await client.from('profiles').upsert({
        'id': response.user!.id,
        'email': email,
        'full_name': fullName,
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    return response;
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  // Profile
  static Future<Map<String, dynamic>?> getProfile() async {
    if (userId == null) return null;
    final response =
        await client.from('profiles').select().eq('id', userId!).maybeSingle();
    return response;
  }

  static Future<void> updateProfile(Map<String, dynamic> data) async {
    if (userId == null) return;
    await client.from('profiles').update(data).eq('id', userId!);
  }

  // Conversations
  static Future<List<Map<String, dynamic>>> getConversations() async {
    if (userId == null) return [];
    return await client
        .from('conversations')
        .select()
        .eq('user_id', userId!)
        .order('updated_at', ascending: false);
  }

  static Future<Map<String, dynamic>> createConversation({
    required String title,
    bool isStudentMode = false,
  }) async {
    final data = {
      'user_id': userId,
      'title': title,
      'is_student_mode': isStudentMode,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
    final response =
        await client.from('conversations').insert(data).select().single();
    return response;
  }

  // Messages
  static Future<List<Map<String, dynamic>>> getMessages(
      String conversationId) async {
    return await client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);
  }

  static Future<void> saveMessage(Map<String, dynamic> message) async {
    await client.from('messages').insert(message);
  }

  // Medications
  static Future<List<Map<String, dynamic>>> getMedications() async {
    if (userId == null) return [];
    return await client
        .from('medications')
        .select()
        .eq('user_id', userId!)
        .order('created_at', ascending: false);
  }

  static Future<void> addMedication(Map<String, dynamic> data) async {
    await client.from('medications').insert(data);
  }

  static Future<void> updateMedication(
      String id, Map<String, dynamic> data) async {
    await client.from('medications').update(data).eq('id', id);
  }

  static Future<void> deleteMedication(String id) async {
    await client.from('medications').delete().eq('id', id);
  }

  // Medication Logs
  static Future<void> logMedication(Map<String, dynamic> data) async {
    await client.from('medication_logs').insert(data);
  }

  static Future<List<Map<String, dynamic>>> getMedicationLogs({
    String? medicationId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (userId == null) return [];
    var query =
        client.from('medication_logs').select().eq('user_id', userId!);
    if (medicationId != null) {
      query = query.eq('medication_id', medicationId);
    }
    return await query.order('created_at', ascending: false);
  }

  // Medical History
  static Future<Map<String, dynamic>?> getMedicalHistory() async {
    if (userId == null) return null;
    return await client
        .from('medical_history')
        .select()
        .eq('user_id', userId!)
        .maybeSingle();
  }

  static Future<void> saveMedicalHistory(Map<String, dynamic> data) async {
    await client.from('medical_history').upsert(data);
  }

  // Health Metrics
  static Future<void> saveHealthMetric(Map<String, dynamic> data) async {
    await client.from('health_metrics').insert(data);
  }

  static Future<List<Map<String, dynamic>>> getHealthMetrics({
    String? type,
    int limit = 30,
  }) async {
    if (userId == null) return [];
    var query =
        client.from('health_metrics').select().eq('user_id', userId!);
    if (type != null) {
      query = query.eq('type', type);
    }
    return await query.order('created_at', ascending: false).limit(limit);
  }

  // Flashcards
  static Future<void> saveFlashcard(Map<String, dynamic> data) async {
    await client.from('flashcards').insert(data);
  }

  static Future<List<Map<String, dynamic>>> getFlashcards({
    String? topic,
  }) async {
    if (userId == null) return [];
    var query = client.from('flashcards').select().eq('user_id', userId!);
    if (topic != null) {
      query = query.eq('topic', topic);
    }
    return await query.order('created_at', ascending: false);
  }

  // Analytics
  static Future<int> getMessageCount() async {
    if (userId == null) return 0;
    final conversations = await getConversations();
    int count = 0;
    for (final conv in conversations) {
      final messages = await client
          .from('messages')
          .select()
          .eq('conversation_id', conv['id'])
          .eq('role', 'user');
      count += messages.length;
    }
    return count;
  }

  static Future<double> getMedicationAdherence() async {
    if (userId == null) return 0;
    final logs = await getMedicationLogs();
    if (logs.isEmpty) return 0;
    final taken = logs.where((l) => l['status'] == 'taken').length;
    return (taken / logs.length) * 100;
  }
}
