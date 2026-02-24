import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../config/constants.dart';

class AIService {
  static const String _baseUrl = AppConstants.openRouterBaseUrl;
  static const String _apiKey = AppConstants.openRouterKey;

  static Future<String> _makeOpenRouterRequest({
    required List<Map<String, dynamic>> messages,
    required String model,
    double temperature = 0.7,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chat/completions'),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://healix.ai',
        'X-Title': 'Healix App',
      },
      body: jsonEncode({
        'model': model,
        'messages': messages,
        'temperature': temperature,
        'max_tokens': 2048,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data['choices'][0]['message']['content'];
      return content.toString();
    } else {
      debugPrint('OpenRouter Error for $model: ${response.statusCode} - ${response.body}');
      final error = jsonDecode(response.body);
      throw Exception(error['error']?['message'] ?? 'Unknown OpenRouter error');
    }
  }

  static Future<String> _requestWithFallback({
    required List<Map<String, dynamic>> messages,
    List<String>? alternativeModels,
    double temperature = 0.7,
  }) async {
    final models = alternativeModels ?? AppConstants.openRouterModels;
    String lastError = 'No models tried';

    for (final modelName in models) {
      try {
        return await _makeOpenRouterRequest(
          messages: messages,
          model: modelName,
          temperature: temperature,
        );
      } catch (e) {
        lastError = e.toString();
        debugPrint('Fallback attempt failed for $modelName: $e');
        continue;
      }
    }
    throw Exception(lastError);
  }

  static Future<String> sendChatMessage({
    required String userMessage,
    required List<Map<String, String>> conversationHistory,
    String? medicalContext,
    bool isStudentMode = false,
  }) async {
    try {
      final systemPrompt = isStudentMode ? AppConstants.studentSystemPrompt : AppConstants.systemPrompt;
      final contextAddition = medicalContext != null && medicalContext.isNotEmpty
          ? '\n\nPatient Medical History on file:\n$medicalContext'
          : '';

      final List<Map<String, dynamic>> messages = [
        {'role': 'system', 'content': '$systemPrompt$contextAddition'},
      ];

      for (final msg in conversationHistory) {
        messages.add({
          'role': msg['role'] == 'user' ? 'user' : 'assistant',
          'content': msg['content'] ?? '',
        });
      }

      messages.add({'role': 'user', 'content': userMessage});

      return await _requestWithFallback(messages: messages);
    } catch (e) {
      return 'I apologize, but I am currently experiencing high demand or connectivity issues. Please try again in a moment.\n\n(Technical Details: ${e.toString()})';
    }
  }

  static Future<String> analyzeImage({
    required String base64Image,
    required String mimeType,
    String? userPrompt,
  }) async {
    try {
      final prompt = '${AppConstants.imageAnalysisPrompt}\n\nUser says: ${userPrompt ?? "Please analyze this image."}';
      
      final List<Map<String, dynamic>> messages = [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': prompt},
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:$mimeType;base64,$base64Image',
              }
            },
          ],
        }
      ];

      // Note: Only some models support vision. We specify vision-capable ones.
      final response = await _requestWithFallback(
        messages: messages,
        alternativeModels: AppConstants.openRouterVisionModels,
      );
      
      return response + '\n\n⚠️ Disclaimer: Not a diagnosis.';
    } catch (e) {
      debugPrint('Image analysis failed: $e');
      return 'Image analysis failed. Please try again.';
    }
  }

  static Future<String> generateFlashcards({required String topic}) async {
    try {
      final prompt = '${AppConstants.studentSystemPrompt}\n\nGenerate 5 flashcards about: $topic\n\nReturn ONLY a JSON array with objects having "question" and "answer" fields. No markdown, no extra text.';
      
      final messages = [
        {'role': 'user', 'content': prompt},
      ];

      final response = await _requestWithFallback(messages: messages);
      final cleanJson = response.replaceAll('```json', '').replaceAll('```', '').trim();
      return cleanJson;
    } catch (e) {
      debugPrint('Flashcard generation failed: $e');
      return '[]';
    }
  }

  static Future<String> generateQuiz({required String topic}) async {
    try {
      final prompt = '${AppConstants.studentSystemPrompt}\n\nGenerate a 5-question quiz about: $topic\n\nReturn ONLY a JSON array with objects having "question", "options" (array of 4 strings), and "correctIndex" (0-3) fields. No markdown, no extra text.';
      
      final messages = [
        {'role': 'user', 'content': prompt},
      ];

      final response = await _requestWithFallback(messages: messages);
      final cleanJson = response.replaceAll('```json', '').replaceAll('```', '').trim();
      return cleanJson;
    } catch (e) {
      debugPrint('Quiz generation failed: $e');
      return '[]';
    }
  }


  static bool containsEmergencyKeyword(String text) {
    final lowerText = text.toLowerCase();
    return AppConstants.emergencyKeywords.any((k) => lowerText.contains(k));
  }
}

