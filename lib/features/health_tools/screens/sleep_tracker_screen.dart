import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';

class SleepTrackerScreen extends StatefulWidget {
  const SleepTrackerScreen({super.key});

  @override
  State<SleepTrackerScreen> createState() => _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends State<SleepTrackerScreen> {
  TimeOfDay? _bedTime;
  TimeOfDay? _wakeTime;

  @override
  Widget build(BuildContext context) {
    String duration = '--:--';
    if (_bedTime != null && _wakeTime != null) {
      final bedMinutes = _bedTime!.hour * 60 + _bedTime!.minute;
      var wakeMinutes = _wakeTime!.hour * 60 + _wakeTime!.minute;
      
      if (wakeMinutes < bedMinutes) wakeMinutes += 24 * 60;
      
      final diff = wakeMinutes - bedMinutes;
      final hours = diff ~/ 60;
      final mins = diff % 60;
      duration = '${hours}h ${mins}m';
    }

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Sleep Tracker', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildLogCard(),
            const SizedBox(height: 24),
            if (_bedTime != null && _wakeTime != null) _buildResultCard(duration),
            const SizedBox(height: 32),
            _buildSleepTips(),
          ],
        ),
      ),
    );
  }

  Widget _buildLogCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        children: [
          Text('Log Your Sleep', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildTimePicker('Sleep Time', _bedTime, (t) => setState(() => _bedTime = t), Icons.bedtime_rounded)),
              const SizedBox(width: 16),
              Expanded(child: _buildTimePicker('Wake Time', _wakeTime, (t) => setState(() => _wakeTime = t), Icons.wb_sunny_rounded)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildTimePicker(String label, TimeOfDay? time, Function(TimeOfDay) onSelected, IconData icon) {
    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time ?? TimeOfDay.now());
        if (picked != null) onSelected(picked);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(icon, color: HealixTheme.primaryColor),
            const SizedBox(height: 8),
            Text(label, style: GoogleFonts.poppins(color: HealixTheme.textMuted, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              time?.format(context) ?? '--:--',
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(String duration) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: HealixTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: HealixTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text('Sleep Duration', style: GoogleFonts.poppins(color: HealixTheme.textMuted, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            duration,
            style: GoogleFonts.poppins(color: HealixTheme.primaryColor, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
           const Divider(color: Colors.white10),
          const SizedBox(height: 16),
          _buildAnalysisRow(duration),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildAnalysisRow(String duration) {
    final hours = int.tryParse(duration.split('h')[0]) ?? 0;
    String status = 'Near Ideal';
    Color color = Colors.orangeAccent;
    
    if (hours >= 7 && hours <= 9) {
      status = 'Excellent';
      color = Colors.greenAccent;
    } else if (hours < 6) {
      status = 'Short Sleep';
      color = Colors.redAccent;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.info_outline_rounded, size: 16, color: color),
        const SizedBox(width: 8),
        Text(status, style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildSleepTips() {
    final tips = [
      'Maintain a consistent sleep wake schedule.',
      'Keep your bedroom dark, quiet, and cool.',
      'Avoid screens at least 1 hour before bed.',
      'Limit caffeine 6 hours before sleeping.'
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hygiene Tips', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        ...tips.map((tip) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline_rounded, size: 16, color: HealixTheme.primaryColor),
              const SizedBox(width: 12),
              Expanded(child: Text(tip, style: GoogleFonts.poppins(color: HealixTheme.textSecondary, fontSize: 13))),
            ],
          ),
        )),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }
}
