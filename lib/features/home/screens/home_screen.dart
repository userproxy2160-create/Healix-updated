import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/providers/providers.dart';
import '../../chat/screens/chat_screen.dart';
import '../../student/screens/student_home_screen.dart';
import '../../health_tools/screens/health_tools_screen.dart';
import '../../health_tools/screens/find_hospitals_screen.dart';
import '../../medications/screens/medications_screen.dart';
import '../../medical_history/screens/medical_history_screen.dart';
import '../../emergency/screens/emergency_screen.dart';
import '../../analytics/screens/analytics_screen.dart';
import '../../auth/screens/login_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(medicationProvider.notifier).loadMedications();
      ref.read(medicalHistoryProvider.notifier).load();
      ref.read(healthMetricsProvider.notifier).loadMetrics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isStudentMode = ref.watch(studentModeProvider);
    final user = SupabaseService.currentUser;
    final userName = user?.userMetadata?['name'] ?? user?.email?.split('@').first ?? 'Guest';

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header
              _buildModernHeader(userName, isStudentMode),
              const SizedBox(height: 24),

              // 2. Health Overview (Horizontal Scroll)
              Text(
                'Health Overview',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: HealixTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _buildHealthOverview(),
              const SizedBox(height: 24),

              // 3. Quick Actions (Main Features)
              Text(
                'Quick Access',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: HealixTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _buildMainActions(),
              const SizedBox(height: 24),

              // 4. More Tools (Vertical List)
              Text(
                'Tools & Resources',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: HealixTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _buildToolsList(),
              
              const SizedBox(height: 24),
              // Disclaimer
              _buildDisclaimer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernHeader(String userName, bool isStudentMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $userName 👋',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: HealixTheme.textPrimary,
              ),
            ),
            Text(
              isStudentMode ? 'Student Mode Active' : 'How are you feeling today?',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isStudentMode ? HealixTheme.info : HealixTheme.textSecondary,
                fontWeight: isStudentMode ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            color: HealixTheme.cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: IconButton(
            icon: Icon(
              isStudentMode ? Icons.school_rounded : Icons.school_outlined,
              color: isStudentMode ? HealixTheme.info : HealixTheme.textSecondary,
            ),
            onPressed: () {
              ref.read(studentModeProvider.notifier).state = !isStudentMode;
            },
            tooltip: 'Toggle Student Mode',
          ),
        ),
      ],
    ).animate().fadeIn();
  }

  Widget _buildHealthOverview() {
    final metrics = ref.watch(healthMetricsProvider);
    // Get latest BMI from metrics list
    final bmiMetric = metrics.where((m) => m.type == 'bmi').firstOrNull;
    final bmi = bmiMetric?.value.toStringAsFixed(1) ?? '--';
    
    return SizedBox(
      height: 140,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          _buildSummaryCard(
            title: 'BMI Score',
            value: bmi,
            unit: 'Normal', // Logic needed for category
            icon: Icons.monitor_weight_rounded,
            color: Colors.blueAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthToolsScreen())),
          ),
          const SizedBox(width: 12),
          _buildSummaryCard(
            title: 'Medications',
            value: '${ref.watch(medicationProvider).length}',
            unit: 'Active',
            icon: Icons.medication_rounded,
            color: Colors.orangeAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicationsScreen())),
          ),
           const SizedBox(width: 12),
          _buildSummaryCard(
            title: 'Health Score',
            value: '85', // Mock or calculate
            unit: '/100',
            icon: Icons.favorite_rounded,
            color: Colors.greenAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen())),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX();
  }
  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: HealixTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: HealixTheme.textPrimary,
                  ),
                ),
                Text(
                  '$unit • $title',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: HealixTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            'AI Chat',
            Icons.chat_bubble_rounded,
            HealixTheme.primaryGradient,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            'Emergency',
            Icons.emergency_rounded,
            HealixTheme.emergencyGradient,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyScreen())),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            'Hospitals',
            Icons.local_hospital_rounded,
            const LinearGradient(colors: [Colors.pinkAccent, Colors.deepOrangeAccent]),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindHospitalsScreen())),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildActionButton(String label, IconData icon, Gradient gradient, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (gradient.colors.first).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolsList() {
    return Column(
      children: [
        _buildListTile(
          'Student Mode',
          'Learn medical concepts',
          Icons.school_rounded,
          HealixTheme.info,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentHomeScreen())),
        ),
        const SizedBox(height: 12),
        _buildListTile(
          'Health Tools',
          'BMI, BMR calculators',
          Icons.calculate_rounded,
          HealixTheme.success,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthToolsScreen())),
        ),
        const SizedBox(height: 12),
        _buildListTile(
          'Medical History',
          'Records & Allergies',
          Icons.history_edu_rounded,
          HealixTheme.accentColor,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicalHistoryScreen())),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildListTile(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: HealixTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: HealixTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: HealixTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: HealixTheme.textMuted, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HealixTheme.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: HealixTheme.warning.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: HealixTheme.warning,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Healix is for educational purposes only. Always consult a healthcare professional.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: HealixTheme.warning,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms);
  }
}


