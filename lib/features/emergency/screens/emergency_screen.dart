import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/constants.dart';
import '../../../config/theme.dart';
import '../../../core/providers/providers.dart';

class EmergencyScreen extends ConsumerWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCountry = ref.watch(selectedCountryProvider);
    final emergencyInfo = AppConstants.emergencyNumbers[selectedCountry];

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.emergencyRed,
        title: Text('🚨 Emergency',
            style: GoogleFonts.poppins(
                fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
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
            // Emergency Services Grid
            Text(
              'Touch to Call',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: HealixTheme.textSecondary,
              ),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 16),
            
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemCount: (emergencyInfo?['services'] as List?)?.length ?? 0,
              itemBuilder: (context, index) {
                final service = (emergencyInfo?['services'] as List)[index];
                return _buildEmergencyCard(
                  title: service['name'],
                  number: service['number'],
                  icon: _getIcon(service['icon']),
                  color: _getColor(index),
                  delay: 100 * (index + 1),
                );
              },
            ),
            const SizedBox(height: 20),

            // Country selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: HealixTheme.glassDecoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Select Country',
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.emergencyNumbers.entries.map((e) {
                      final isSelected = e.key == selectedCountry;
                      return GestureDetector(
                        onTap: () =>
                            ref.read(selectedCountryProvider.notifier).state = e.key,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? HealixTheme.emergencyRed.withValues(alpha: 0.2)
                                : HealixTheme.cardDark,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? HealixTheme.emergencyRed
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            '${e.value['country']} (${e.value['number']})',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected
                                  ? HealixTheme.emergencyRed
                                  : HealixTheme.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 20),

            // Emergency protocols
            Text('Emergency Protocols',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
            const SizedBox(height: 12),

            _buildProtocol(
              title: 'Chest Pain / Heart Attack',
              icon: Icons.favorite_rounded,
              steps: [
                'Call emergency services immediately',
                'Have the person sit down and rest',
                'If available, give them aspirin to chew',
                'Loosen tight clothing',
                'Be ready to perform CPR if needed',
              ],
              delay: 400,
            ),
            _buildProtocol(
              title: 'Severe Bleeding',
              icon: Icons.water_drop_rounded,
              steps: [
                'Call emergency services',
                'Apply firm pressure with clean cloth',
                'Do NOT remove the cloth if blood soaks through - add more',
                'Elevate injured limb above heart if possible',
                'Keep the person warm and calm',
              ],
              delay: 500,
            ),
            _buildProtocol(
              title: 'Choking',
              icon: Icons.warning_rounded,
              steps: [
                'If person can cough, encourage coughing',
                'If they cannot breathe: stand behind them',
                'Perform 5 back blows between shoulder blades',
                'Perform 5 abdominal thrusts (Heimlich)',
                'If unresponsive, call emergency and start CPR',
              ],
              delay: 600,
            ),
            _buildProtocol(
              title: 'Unconscious Person',
              icon: Icons.person_off_rounded,
              steps: [
                'Call emergency services immediately',
                'Check for breathing',
                'If breathing: place in recovery position',
                'If NOT breathing: start CPR',
                'Do NOT move them unless in danger',
              ],
              delay: 700,
            ),
            _buildProtocol(
              title: 'Stroke (F.A.S.T.)',
              icon: Icons.psychology_rounded,
              steps: [
                'F - FACE: Ask to smile. Does one side droop?',
                'A - ARMS: Raise both arms. Does one drift down?',
                'S - SPEECH: Repeat a phrase. Is it slurred?',
                'T - TIME: Call emergency immediately!',
                'Note the time symptoms started',
              ],
              delay: 800,
            ),

            const SizedBox(height: 20),
            // Disclaimer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: HealixTheme.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HealixTheme.warning.withValues(alpha: 0.2)),
              ),
              child: Text(
                '⚠️ These are general guidelines only. Always call emergency services first. This app is NOT a substitute for professional emergency training.',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: HealixTheme.warning, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyCard({
    required String title,
    required String number,
    required IconData icon,
    required Color color,
    required int delay,
  }) {
    return GestureDetector(
      onTap: () => _callEmergency(number),
      child: Container(
        decoration: BoxDecoration(
          color: HealixTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: HealixTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).scale();
  }

  Widget _buildProtocol({
    required String title,
    required IconData icon,
    required List<String> steps,
    required int delay,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: HealixTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HealixTheme.emergencyRed.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: HealixTheme.emergencyRed.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: HealixTheme.emergencyRed, size: 22),
        ),
        title: Text(title,
            style: GoogleFonts.poppins(
                fontSize: 14, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
        iconColor: HealixTheme.textMuted,
        collapsedIconColor: HealixTheme.textMuted,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: steps.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: HealixTheme.emergencyRed.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text('${entry.key + 1}',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: HealixTheme.emergencyRed)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(entry.value,
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: HealixTheme.textPrimary,
                                height: 1.4)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay));
  }

  Future<void> _callEmergency(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'local_police': return Icons.local_police_rounded;
      case 'ambulance': return Icons.medical_services_rounded; // Fallback as ambulance_rounded might be missing
      case 'medical_services': return Icons.medical_services_rounded;
      case 'local_fire_department': return Icons.local_fire_department_rounded;
      case 'warning': return Icons.warning_rounded;
      case 'psychology': return Icons.psychology_rounded;
      case 'shield': return Icons.shield_rounded;
      case 'gavel': return Icons.gavel_rounded;
      case 'sailing': return Icons.sailing_rounded;
      case 'pets': return Icons.pets_rounded;
      case 'info': return Icons.info_outline_rounded;
      case 'directions_car': return Icons.directions_car_rounded;
      case 'female': return Icons.female_rounded;
      case 'child_care': return Icons.child_care_rounded;
      case 'security': return Icons.security_rounded;
      case 'traffic': return Icons.traffic_rounded;
      case 'dangerous': return Icons.dangerous_rounded;
      case 'local_hospital': return Icons.local_hospital_rounded;
      case 'flood': return Icons.flood_rounded;
      case 'train': return Icons.train_rounded;
      default: return Icons.emergency_rounded;
    }
  }

  Color _getColor(int index) {
    final colors = [
      Colors.blueAccent,
      Colors.redAccent,
      Colors.orangeAccent,
      Colors.greenAccent,
      Colors.purpleAccent,
      Colors.tealAccent,
      Colors.indigoAccent,
      Colors.pinkAccent,
    ];
    return colors[index % colors.length];
  }
}
