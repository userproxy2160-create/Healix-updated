import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/ai_service.dart';
import '../../../core/models/flashcard_model.dart';
import 'flashcard_screen.dart';
import 'quiz_screen.dart';

class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  ConsumerState<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends ConsumerState<StudentHomeScreen> {
  final _topicController = TextEditingController();
  final _questionController = TextEditingController();
  String? _explanation;
  bool _isLoading = false;
  bool _isGeneratingFlashcards = false;

  @override
  void dispose() {
    _topicController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _askQuestion() async {
    if (_questionController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);

    final response = await AIService.sendChatMessage(
      userMessage: _questionController.text.trim(),
      conversationHistory: [],
      isStudentMode: true,
    );

    setState(() {
      _explanation = response;
      _isLoading = false;
    });
  }

  Future<void> _generateFlashcards() async {
    if (_topicController.text.trim().isEmpty) return;
    setState(() => _isGeneratingFlashcards = true);

    final cards = await ref
        .read(flashcardProvider.notifier)
        .generateFlashcards(_topicController.text.trim());

    setState(() => _isGeneratingFlashcards = false);

    if (cards.isNotEmpty && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FlashcardScreen(
            topic: _topicController.text.trim(),
            flashcards: cards,
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to generate flashcards. Try again.')),
      );
    }
  }

  Future<void> _startQuiz() async {
    if (_topicController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);

    final raw = await AIService.generateQuiz(topic: _topicController.text.trim());

    setState(() => _isLoading = false);

    try {
      String cleaned = raw.trim();
      if (cleaned.startsWith('```')) {
        cleaned = cleaned.replaceAll(RegExp(r'^```\w*\n?'), '');
        cleaned = cleaned.replaceAll(RegExp(r'\n?```$'), '');
      }
      final list = jsonDecode(cleaned) as List;
      final questions = list.map((q) => QuizQuestion.fromMap(q as Map<String, dynamic>)).toList();

      if (questions.isNotEmpty && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuizScreen(
              topic: _topicController.text.trim(),
              questions: questions,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to generate quiz. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text(
          '📚 Student Mode',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: HealixTheme.textPrimary,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Topic Input
            _buildSection(
              title: 'Topic',
              icon: Icons.topic_rounded,
              child: TextField(
                controller: _topicController,
                style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'e.g., Nephron function, Mitosis, Heart anatomy',
                  hintStyle: GoogleFonts.poppins(color: HealixTheme.textMuted, fontSize: 13),
                ),
              ),
            ).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.style_rounded,
                    label: 'Flashcards',
                    color: HealixTheme.info,
                    isLoading: _isGeneratingFlashcards,
                    onTap: _generateFlashcards,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.quiz_rounded,
                    label: 'Quiz',
                    color: HealixTheme.success,
                    isLoading: false,
                    onTap: _startQuiz,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 28),

            // Ask a Question
            _buildSection(
              title: 'Ask a Question',
              icon: Icons.help_outline_rounded,
              child: Column(
                children: [
                  TextField(
                    controller: _questionController,
                    maxLines: 3,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'e.g., Explain nephron function simply',
                      hintStyle: GoogleFonts.poppins(color: HealixTheme.textMuted, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _askQuestion,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.auto_awesome_rounded),
                      label: Text(_isLoading ? 'Thinking...' : 'Get Explanation'),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 20),

            // Explanation Response
            if (_explanation != null) ...[
              _buildSection(
                title: 'Explanation',
                icon: Icons.lightbulb_outline_rounded,
                child: SelectableText(
                  _explanation!,
                  style: GoogleFonts.poppins(
                    color: HealixTheme.textPrimary,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ).animate().fadeIn(duration: 500.ms),
            ],
            const SizedBox(height: 20),

            // Suggestion chips for YouTube
            _buildSection(
              title: 'Suggested YouTube Searches',
              icon: Icons.play_circle_outline_rounded,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildYoutubeChip('Nephron function animation'),
                  _buildYoutubeChip('Heart anatomy 3D'),
                  _buildYoutubeChip('Mitosis explained simply'),
                  _buildYoutubeChip('Blood circulation pathway'),
                  _buildYoutubeChip('Digestive system overview'),
                ],
              ),
            ).animate().fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: HealixTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: HealixTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: color),
                  )
                : Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }



  Future<void> _launchYoutubeSearch(String query) async {
    final uri = Uri.parse('https://www.youtube.com/results?search_query=${Uri.encodeComponent(query)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildYoutubeChip(String query) {
    return ActionChip(
      avatar: Icon(Icons.play_circle_fill_rounded, size: 18, color: Colors.redAccent),
      label: Text(
        query,
        style: GoogleFonts.poppins(fontSize: 12, color: HealixTheme.textPrimary),
      ),
      backgroundColor: HealixTheme.cardDark,
      side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.3)),
      onPressed: () => _launchYoutubeSearch(query),
    );
  }
}
