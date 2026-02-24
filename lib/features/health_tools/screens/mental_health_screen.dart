import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/services/ai_service.dart';

class MentalHealthScreen extends StatefulWidget {
  const MentalHealthScreen({super.key});

  @override
  State<MentalHealthScreen> createState() => _MentalHealthScreenState();
}

class _MentalHealthScreenState extends State<MentalHealthScreen> {
  String? _selectedMood;
  final List<String> _moods = ['Happy', 'Calm', 'Neutral', 'Sad', 'Stressed', 'Angry'];
  
  int _q1Score = 0;
  int _q2Score = 0;
  bool _showResult = false;
  String? _aiAdvice;
  bool _isLoading = false;

  void _getAIAdvice() async {
    setState(() => _isLoading = true);
    final totalScore = _q1Score + _q2Score;
    
    final prompt = '''
    Act as a supportive mental health assistant.
    User reports mood: $_selectedMood.
    PHQ-2/GAD-2 screening score: $totalScore/6.
    
    Please provide:
    1. A supportive message acknowledging their feelings.
    2. 3 simple relaxation or grounding exercises (e.g., box breathing, 5-4-3-2-1 technique).
    3. A gentle reminder that professional help is available if they feel they need it.
    
    Disclaimer: Start with "⚠️ This is not a clinical diagnosis."
    ''';

    try {
      final response = await AIService.sendChatMessage(
        userMessage: prompt,
        conversationHistory: [],
      );
      setState(() => _aiAdvice = response);
    } catch (e) {
      setState(() => _aiAdvice = "Unable to fetch advice right now. Take a deep breath and relax.");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Mental Wellness', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMoodTracker(),
            const SizedBox(height: 32),
            _buildQuickScreening(),
            if (_showResult) ...[
              const SizedBox(height: 32),
              if (_isLoading)
                const Center(child: CircularProgressIndicator(color: HealixTheme.primaryColor))
              else if (_aiAdvice != null)
                _buildAdviceCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMoodTracker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How are you feeling today?', 
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _moods.length,
            itemBuilder: (context, index) {
              final mood = _moods[index];
              final isSelected = _selectedMood == mood;
              return GestureDetector(
                onTap: () => setState(() => _selectedMood = mood),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? HealixTheme.primaryColor : HealixTheme.cardDark,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: isSelected ? HealixTheme.primaryColor : Colors.white10),
                  ),
                  alignment: Alignment.center,
                  child: Text(mood, style: GoogleFonts.poppins(color: isSelected ? Colors.white : HealixTheme.textSecondary)),
                ),
              );
            },
          ),
        ),
      ],
    ).animate().fadeIn().slideX();
  }

  Widget _buildQuickScreening() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: HealixTheme.accentColor),
              const SizedBox(width: 8),
              Text('Quick Check-in', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 20),
          _buildQuestion('Over the last 2 weeks, how often have you been bothered by feeling down, depressed, or hopeless?', (val) => _q1Score = val),
          const SizedBox(height: 24),
          _buildQuestion('Over the last 2 weeks, how often have you been bothered by feeling nervous, anxious, or on edge?', (val) => _q2Score = val),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() => _showResult = true);
                _getAIAdvice();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: HealixTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text('Get Analysis', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _buildQuestion(String question, Function(int) onSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: GoogleFonts.poppins(color: HealixTheme.textPrimary, fontSize: 14)),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          dropdownColor: HealixTheme.cardDark,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black26,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          style: GoogleFonts.poppins(color: Colors.white),
          items: const [
            DropdownMenuItem(value: 0, child: Text('Not at all')),
            DropdownMenuItem(value: 1, child: Text('Several days')),
            DropdownMenuItem(value: 2, child: Text('More than half the days')),
            DropdownMenuItem(value: 3, child: Text('Nearly every day')),
          ],
          onChanged: (val) {
            if (val != null) onSelected(val);
          },
        ),
      ],
    );
  }

  Widget _buildAdviceCard() {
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
              const Icon(Icons.favorite_rounded, color: Colors.pinkAccent),
              const SizedBox(width: 8),
              Text('Mindful Suggestions', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(color: Colors.white10, height: 32),
          Text(_aiAdvice!, style: GoogleFonts.poppins(color: HealixTheme.textPrimary, fontSize: 14, height: 1.6)),
        ],
      ),
    ).animate().fadeIn().scale();
  }
}
