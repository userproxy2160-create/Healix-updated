import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../config/theme.dart';
import '../../../core/models/flashcard_model.dart';

class FlashcardScreen extends StatefulWidget {
  final String topic;
  final List<FlashcardModel> flashcards;

  const FlashcardScreen({
    super.key,
    required this.topic,
    required this.flashcards,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  int _currentIndex = 0;
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.flashcards[_currentIndex];

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text(
          '📇 ${widget.topic}',
          style: GoogleFonts.poppins(
            fontSize: 18,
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
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Progress
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_currentIndex + 1} / ${widget.flashcards.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: HealixTheme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.flashcards.length,
              backgroundColor: HealixTheme.cardDark,
              valueColor: const AlwaysStoppedAnimation(HealixTheme.primaryColor),
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 32),

            // Card
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showAnswer = !_showAnswer),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Container(
                    key: ValueKey('$_currentIndex-$_showAnswer'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: _showAnswer
                          ? HealixTheme.primaryGradient
                          : HealixTheme.cardGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: (_showAnswer
                                  ? HealixTheme.primaryColor
                                  : Colors.black)
                              .withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _showAnswer
                              ? Icons.lightbulb_rounded
                              : Icons.help_outline_rounded,
                          size: 40,
                          color: _showAnswer
                              ? Colors.white.withValues(alpha: 0.8)
                              : HealixTheme.primaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _showAnswer ? 'Answer' : 'Question',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _showAnswer
                                ? Colors.white.withValues(alpha: 0.7)
                                : HealixTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _showAnswer ? card.answer : card.question,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: _showAnswer
                                ? Colors.white
                                : HealixTheme.textPrimary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Tap to ${_showAnswer ? 'see question' : 'reveal answer'}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: _showAnswer
                                ? Colors.white.withValues(alpha: 0.5)
                                : HealixTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _currentIndex > 0
                      ? () => setState(() {
                            _currentIndex--;
                            _showAnswer = false;
                          })
                      : null,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Previous'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HealixTheme.cardDark,
                    foregroundColor: HealixTheme.textPrimary,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed:
                      _currentIndex < widget.flashcards.length - 1
                          ? () => setState(() {
                                _currentIndex++;
                                _showAnswer = false;
                              })
                          : null,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
