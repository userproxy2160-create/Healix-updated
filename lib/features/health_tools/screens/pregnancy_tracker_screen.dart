import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';
import '../../../core/services/ai_service.dart';

class PregnancyTrackerScreen extends StatefulWidget {
  const PregnancyTrackerScreen({super.key});

  @override
  State<PregnancyTrackerScreen> createState() => _PregnancyTrackerScreenState();
}

class _PregnancyTrackerScreenState extends State<PregnancyTrackerScreen> {
  DateTime? _selectedDate;
  String? _aiTips;
  bool _isLoading = false;

  void _calculatePregnancy() async {
    if (_selectedDate == null) return;

    setState(() => _isLoading = true);

    final edd = _selectedDate!.add(const Duration(days: 280));
    final diff = DateTime.now().difference(_selectedDate!).inDays;
    final weeks = (diff / 7).floor();
    final days = diff % 7;

    final prompt = '''
    Act as a helpful pregnancy guide.
    My Last Menstrual Period (LMP) was ${DateFormat('yMMMd').format(_selectedDate!)}.
    I am currently approximately $weeks weeks and $days days pregnant.
    
    Please provide:
    1. Key developmental milestones for the baby at this stage.
    2. 3 essential tips for the mother (nutrition, comfort, or health).
    3. What to expect at the next prenatal visit.
    
    Keep the tone supportive and informative.
    ''';

    try {
      final response = await AIService.sendChatMessage(
        userMessage: prompt,
        conversationHistory: [],
      );
      setState(() => _aiTips = response);
    } catch (e) {
      setState(() => _aiTips = "Couldn't fetch AI tips right now. Please check your connection.");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final edd = _selectedDate?.add(const Duration(days: 280));
    final diff = _selectedDate != null ? DateTime.now().difference(_selectedDate!).inDays : 0;
    final weeks = (diff / 7).floor();
    final days = diff % 7;

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Pregnancy Tracker', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildDateSelector(),
            if (_selectedDate != null) ...[
              const SizedBox(height: 24),
              _buildSummaryCard(weeks, days, edd!),
              const SizedBox(height: 24),
              if (_isLoading)
                const CircularProgressIndicator(color: HealixTheme.primaryColor)
              else if (_aiTips != null)
                _buildAITipsCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        children: [
          Text(
            'Enter your Last Menstrual Period (LMP)',
            style: GoogleFonts.poppins(color: HealixTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 300)),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _selectedDate = picked);
                _calculatePregnancy();
              }
            },
            icon: const Icon(Icons.calendar_month_rounded),
            label: Text(_selectedDate == null ? 'Select Date' : DateFormat('yMMMd').format(_selectedDate!)),
            style: ElevatedButton.styleFrom(
              backgroundColor: HealixTheme.primaryColor.withOpacity(0.2),
              foregroundColor: HealixTheme.primaryColor,
              elevation: 0,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildSummaryCard(int weeks, int days, DateTime edd) {
    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: HealixTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text('Current Stage', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            '$weeks Weeks, $days Days',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSimpleInfo('Due Date', DateFormat('MMM d, y').format(edd)),
              _buildSimpleInfo('Trimester', _getTrimester(weeks)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).scale();
  }

  Widget _buildSimpleInfo(String label, String value) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12)),
        Text(value, style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }

  String _getTrimester(int weeks) {
    if (weeks < 13) return '1st';
    if (weeks < 27) return '2nd';
    return '3rd';
  }

  Widget _buildAITipsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: HealixTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text('Healix Personal Guide', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          Text(_aiTips!, style: GoogleFonts.poppins(color: HealixTheme.textPrimary, fontSize: 14, height: 1.6)),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }
}
