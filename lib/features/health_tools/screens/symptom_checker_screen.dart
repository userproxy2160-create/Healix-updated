import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/services/ai_service.dart';

class SymptomCheckerScreen extends ConsumerStatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  ConsumerState<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends ConsumerState<SymptomCheckerScreen> {
  final _symptomController = TextEditingController();
  final _durationController = TextEditingController();
  final _severityController = TextEditingController();
  
  bool _isLoading = false;
  String? _analysisResult;

  Future<void> _analyzeSymptoms() async {
    if (_symptomController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _analysisResult = null;
    });

    final prompt = '''
    Act as a professional medical symptom checker.
    Patient reports:
    - Symptoms: ${_symptomController.text}
    - Duration: ${_durationController.text}
    - Severity: ${_severityController.text}
    
    Provide a structured analysis in the following format:
    1. **Potential Causes**: List 3-5 possible causes.
    2. **Recommendation**: Suggest immediate actions (e.g., see doctor, home rest).
    3. **Warning Signs**: What to watch out for.
    
    Disclaimer: Start with "⚠️ This is not a diagnosis."
    ''';

    final response = await AIService.sendChatMessage(
      userMessage: prompt,
      conversationHistory: [],
      medicalContext: null,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _analysisResult = response;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Symptom Checker', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInputCard(),
            const SizedBox(height: 24),
            _buildActionBtn(),
            const SizedBox(height: 24),
            if (_isLoading)
               const Center(child: CircularProgressIndicator(color: HealixTheme.primaryColor))
            else if (_analysisResult != null)
              _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Describe your condition', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
          const SizedBox(height: 16),
          
          _buildTextField('Main Symptoms', 'e.g., Headache, Fever', _symptomController, maxLines: 3),
          const SizedBox(height: 12),
          _buildTextField('Duration', 'e.g., 2 days', _durationController),
          const SizedBox(height: 12),
          _buildTextField('Severity (1-10)', 'e.g., 7', _severityController),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: HealixTheme.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.poppins(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.white24),
            filled: true,
            fillColor: Colors.black12,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildActionBtn() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _analyzeSymptoms,
      style: ElevatedButton.styleFrom(
        backgroundColor: HealixTheme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
      ),
      child: Text(
        'Analyze Symptoms',
        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: HealixTheme.cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: HealixTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: HealixTheme.primaryColor),
              const SizedBox(width: 12),
              Text('AI Analysis', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
          const Divider(color: Colors.white10, height: 32),
          Text(
            _analysisResult!,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white, height: 1.6),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }
}
