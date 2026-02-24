import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import 'bmi_calculator_screen.dart';
import 'bmr_calculator_screen.dart';
import 'calorie_screen.dart';
import 'water_tracker_screen.dart';
import 'symptom_checker_screen.dart';
import 'pregnancy_tracker_screen.dart';
import 'vaccination_schedule_screen.dart';
import 'mental_health_screen.dart';
import 'sleep_tracker_screen.dart';

class HealthToolsScreen extends StatelessWidget {
  const HealthToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = [
      _ToolItem(
        icon: Icons.monitor_weight_rounded,
        title: 'BMI Calculator',
        subtitle: 'Body Mass Index',
        color: HealixTheme.primaryColor,
        screen: const BMICalculatorScreen(),
      ),
      _ToolItem(
        icon: Icons.local_fire_department_rounded,
        title: 'BMR Calculator',
        subtitle: 'Basal Metabolic Rate',
        color: HealixTheme.accentColor,
        screen: const BMRCalculatorScreen(),
      ),
      _ToolItem(
        icon: Icons.restaurant_rounded,
        title: 'Calorie Estimator',
        subtitle: 'Daily calorie needs',
        color: HealixTheme.warning,
        screen: const CalorieScreen(),
      ),
      _ToolItem(
        icon: Icons.personal_injury_rounded,
        title: 'Symptom Checker',
        subtitle: 'AI Diagnosis Aid',
        color: Colors.purpleAccent,
        screen: const SymptomCheckerScreen(),
      ),
      _ToolItem(
        icon: Icons.water_drop_rounded,
        title: 'Water Tracker',
        subtitle: 'Daily water intake',
        color: HealixTheme.info,
        screen: const WaterTrackerScreen(),
      ),
      _ToolItem(
        icon: Icons.pregnant_woman_rounded,
        title: 'Pregnancy Tracker',
        subtitle: 'Week-by-week guide',
        color: Colors.pinkAccent,
        screen: const PregnancyTrackerScreen(),
      ),
      _ToolItem(
        icon: Icons.vaccines_rounded,
        title: 'Vaccination Schedule',
        subtitle: 'Track immunizations',
        color: Colors.teal,
        screen: const VaccinationScheduleScreen(),
      ),
      _ToolItem(
        icon: Icons.psychology_rounded,
        title: 'Mental Health',
        subtitle: 'Mood & Anxiety check',
        color: Colors.indigoAccent,
        screen: const MentalHealthScreen(),
      ),
      _ToolItem(
        icon: Icons.bedtime_rounded,
        title: 'Sleep Tracker',
        subtitle: 'Analyze sleep patterns',
        color: Colors.deepPurpleAccent,
        screen: const SleepTrackerScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text(
          '🏥 Health Tools',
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
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: tools.length,
        itemBuilder: (context, index) {
          final tool = tools[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => tool.screen),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: tool.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: tool.color.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: tool.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(tool.icon, color: tool.color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tool.title,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: HealixTheme.textPrimary,
                          ),
                        ),
                        Text(
                          tool.subtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: HealixTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded,
                      color: tool.color.withValues(alpha: 0.5), size: 18),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(delay: Duration(milliseconds: 100 * index))
              .slideX(begin: 0.1, end: 0);
        },
      ),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget screen;

  _ToolItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.screen,
  });
}
