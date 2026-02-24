class AppConstants {
  // Supabase
  static const String supabaseUrl = 'https://wfeafkszgduoqhvzumrh.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndmZWFma3N6Z2R1b3Fodnp1bXJoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA4MDI1NDIsImV4cCI6MjA4NjM3ODU0Mn0.mtzu-rtAcodI9H8GbhJ_FUjrFym1Hv2DnZjvSftInjs';

  // Gemini AI (Old)
  static const String geminiApiKey = 'AIzaSyDYvOgvQOsuDVUyIn4yCEejQvtg22WxkvY';

  // OpenRouter AI
  static const String openRouterKey = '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';
  static const String openRouterBaseUrl = 'https://openrouter.ai/api/v1';
  
  // Verified free models (fetched from OpenRouter API)
  static const List<String> openRouterModels = [
    'meta-llama/llama-3.3-70b-instruct:free',
    'mistralai/mistral-small-3.1-24b-instruct:free',
    'google/gemma-3-27b-it:free',
    'deepseek/deepseek-r1-0528:free',
    'qwen/qwen3-4b:free',
  ];
  
  static const String openRouterModel = 'meta-llama/llama-3.3-70b-instruct:free';
  // Vision-capable free models
  static const List<String> openRouterVisionModels = [
    'nvidia/nemotron-nano-12b-v2-vl:free',
    'google/gemma-3n-e4b-it:free',
    'google/gemma-3-12b-it:free',
  ];






  // App
  static const String appName = 'Healix';
  static const String appTagline = 'Your AI Health Companion';
  static const int maxContextMessages = 10;

  // Medical Disclaimer
  static const String medicalDisclaimer =
      'This is for educational purposes only and is NOT a medical diagnosis. '
      'Always consult a qualified healthcare professional for medical advice.';

  // System Prompt for AI
  static const String systemPrompt = '''
You are Healix, a helpful AI medical assistant designed for EDUCATIONAL purposes only.

IMPORTANT RULES:
1. NEVER provide actual medical diagnoses.
2. ALWAYS recommend consulting a healthcare professional for serious concerns.
3. You can provide general health information, first-aid guidance, and educational content.
4. If someone describes an emergency (chest pain, unconsciousness, severe bleeding, stroke symptoms, difficulty breathing, seizure, choking), immediately tell them to CALL EMERGENCY SERVICES.
5. Always include a disclaimer that your information is educational and not a substitute for professional medical advice.
6. Be empathetic, clear, and helpful.
7. Provide structured responses with clear steps when giving first-aid guidance.
8. If asked about medications, provide general information but always say "consult your doctor/pharmacist."
9. Never recommend specific prescription medications.
10. Format responses with clear sections using markdown-style formatting.
''';

  // Student Mode System Prompt
  static const String studentSystemPrompt = '''
You are Healix in Student Mode - an educational AI tutor for medical and health sciences students.

RULES:
1. Explain medical topics in simple, easy-to-understand language.
2. Use step-by-step explanations.
3. Provide memory tricks and mnemonics when helpful.
4. Suggest YouTube search queries (NOT direct links) for visual learning.
5. When asked, generate flashcards in JSON format with "question" and "answer" fields.
6. When asked for a quiz, generate questions in JSON format with "question", "options" (array of 4), and "correctIndex" (0-3) fields.
''';

  // Image Analysis Prompt
  static const String imageAnalysisPrompt = '''
You are Healix, analyzing an image for EDUCATIONAL purposes only.
1. Describe what you observe in the image.
2. If it appears to be a medical/health-related image, provide GENERAL first-aid information.
3. ALWAYS state: "This is not a medical diagnosis."
''';

  // Emergency Keywords
  static const List<String> emergencyKeywords = [
    'unconscious', 'chest pain', 'heart attack', 'bleeding heavily', 'severe bleeding',
    'stroke', 'seizure', 'choking', 'not breathing', 'can\'t breathe',
    'difficulty breathing', 'anaphylaxis', 'suicidal', 'poisoning', 'severe burn'
  ];

  // Emergency Numbers by Country (New Structure)
  static const Map<String, Map<String, dynamic>> emergencyNumbers = {
    'PK': {
      'country': 'Pakistan',
      'services': [
        {'name': 'Police', 'number': '15', 'icon': 'local_police'},
        {'name': 'Rescue 1122', 'number': '1122', 'icon': 'medical_services'},
        {'name': 'Fire Brigade', 'number': '16', 'icon': 'local_fire_department'},
        {'name': 'Edhi Ambulance', 'number': '115', 'icon': 'ambulance'},
        {'name': 'Chhipa Ambulance', 'number': '1020', 'icon': 'ambulance'},
        {'name': 'Motorway Police', 'number': '130', 'icon': 'directions_car'},
        {'name': 'Women Helpline', 'number': '1043', 'icon': 'female'},
        {'name': 'Child Helpline', 'number': '1121', 'icon': 'child_care'},
        {'name': 'Cyber Crime', 'number': '1991', 'icon': 'security'},
        {'name': 'Bomb Disposal', 'number': '1332', 'icon': 'dangerous'},
        {'name': 'Terrorism Helpline', 'number': '1135', 'icon': 'warning'},
        {'name': 'Railway Police', 'number': '1332', 'icon': 'train'},
      ]
    },
    'US': {
      'country': 'United States',
      'services': [
        {'name': 'Emergency (All)', 'number': '911', 'icon': 'emergency'},
        {'name': 'Police', 'number': '911', 'icon': 'local_police'},
        {'name': 'Ambulance', 'number': '911', 'icon': 'ambulance'},
        {'name': 'Fire Dept', 'number': '911', 'icon': 'local_fire_department'},
        {'name': 'Poison Control', 'number': '1-800-222-1222', 'icon': 'warning'},
        {'name': 'Suicide Hotline', 'number': '988', 'icon': 'psychology'},
        {'name': 'Domestic Violence', 'number': '1-800-799-7233', 'icon': 'shield'},
      ]
    },
    'UK': {
      'country': 'United Kingdom',
      'services': [
        {'name': 'Emergency (All)', 'number': '999', 'icon': 'emergency'},
        {'name': 'Non-Emergency', 'number': '101', 'icon': 'info'},
        {'name': 'NHS Medical', 'number': '111', 'icon': 'medical_services'},
        {'name': 'Coastguard', 'number': '999', 'icon': 'sailing'},
      ]
    },
    'IN': {
      'country': 'India',
      'services': [
        {'name': 'Police', 'number': '100', 'icon': 'local_police'},
        {'name': 'Ambulance', 'number': '102', 'icon': 'ambulance'},
        {'name': 'Fire', 'number': '101', 'icon': 'local_fire_department'},
        {'name': 'Women Helpline', 'number': '1091', 'icon': 'female'},
        {'name': 'Child Helpline', 'number': '1098', 'icon': 'child_care'},
        {'name': 'Disaster Mgmt', 'number': '108', 'icon': 'flood'},
      ]
    },
     'CA': {
      'country': 'Canada',
      'services': [
        {'name': 'Emergency (All)', 'number': '911', 'icon': 'emergency'},
        {'name': 'Poison Control', 'number': '1-800-268-9017', 'icon': 'warning'},
        {'name': 'Crisis Service', 'number': '1-833-456-4566', 'icon': 'psychology'},
      ]
    },
    'AU': {
      'country': 'Australia',
      'services': [
        {'name': 'Emergency (All)', 'number': '000', 'icon': 'emergency'},
        {'name': 'Police', 'number': '131 444', 'icon': 'local_police'},
        {'name': 'Lifeline', 'number': '13 11 14', 'icon': 'psychology'},
      ]
    },
  };
}
