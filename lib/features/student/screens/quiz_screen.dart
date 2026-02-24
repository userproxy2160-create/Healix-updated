import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/models/flashcard_model.dart';

class QuizScreen extends StatefulWidget {
  final String topic;
  final List<QuizQuestion> questions;

  const QuizScreen({
    super.key,
    required this.topic,
    required this.questions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _quizComplete = false;

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == widget.questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  void _next() {
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
    } else {
      setState(() => _quizComplete = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_quizComplete) return _buildResults();

    final question = widget.questions[_currentIndex];

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text(
          '📝 Quiz: ${widget.topic}',
          style: GoogleFonts.poppins(
              fontSize: 16, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${_currentIndex + 1}/${widget.questions.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: HealixTheme.primaryColor,
                  ),
                ),
                Text(
                  'Score: $_score',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: HealixTheme.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.questions.length,
              backgroundColor: HealixTheme.cardDark,
              valueColor: const AlwaysStoppedAnimation(HealixTheme.primaryColor),
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 28),

            // Question
            Container(
              padding: const EdgeInsets.all(20),
              decoration: HealixTheme.glassDecoration,
              child: Text(
                question.question,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: HealixTheme.textPrimary,
                  height: 1.4,
                ),
              ),
            ).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 24),

            // Options
            ...List.generate(question.options.length, (index) {
              final isSelected = _selectedOption == index;
              final isCorrect = index == question.correctIndex;
              Color borderColor = HealixTheme.cardDark;
              Color? bgColor;

              if (_answered) {
                if (isCorrect) {
                  borderColor = HealixTheme.success;
                  bgColor = HealixTheme.success.withValues(alpha: 0.15);
                } else if (isSelected && !isCorrect) {
                  borderColor = HealixTheme.error;
                  bgColor = HealixTheme.error.withValues(alpha: 0.15);
                }
              } else if (isSelected) {
                borderColor = HealixTheme.primaryColor;
                bgColor = HealixTheme.primaryColor.withValues(alpha: 0.1);
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => _selectOption(index),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bgColor ?? HealixTheme.cardDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: borderColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              String.fromCharCode(65 + index),
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                color: borderColor == HealixTheme.cardDark
                                    ? HealixTheme.textSecondary
                                    : borderColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            question.options[index],
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: HealixTheme.textPrimary,
                            ),
                          ),
                        ),
                        if (_answered && isCorrect)
                          const Icon(Icons.check_circle_rounded,
                              color: HealixTheme.success, size: 22),
                        if (_answered && isSelected && !isCorrect)
                          const Icon(Icons.cancel_rounded,
                              color: HealixTheme.error, size: 22),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)),
              );
            }),

            const Spacer(),

            if (_answered)
              ElevatedButton(
                onPressed: _next,
                child: Text(
                  _currentIndex < widget.questions.length - 1
                      ? 'Next Question'
                      : 'See Results',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ).animate().fadeIn(duration: 300.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final percentage = (_score / widget.questions.length * 100).round();
    final emoji = percentage >= 80 ? '🎉' : percentage >= 60 ? '👍' : '📚';

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 64))
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut),
              const SizedBox(height: 24),
              Text(
                'Quiz Complete!',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: HealixTheme.textPrimary,
                ),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 8),
              Text(
                widget.topic,
                style: GoogleFonts.poppins(
                  fontSize: 16, color: HealixTheme.textSecondary),
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: HealixTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      '$percentage%',
                      style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$_score / ${widget.questions.length} correct',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.8, 0.8)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ).animate().fadeIn(delay: 600.ms),
            ],
          ),
        ),
      ),
    );
  }
}
