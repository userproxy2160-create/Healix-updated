import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/models/health_metric_model.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/supabase_service.dart';

class BMRCalculatorScreen extends ConsumerStatefulWidget {
  const BMRCalculatorScreen({super.key});

  @override
  ConsumerState<BMRCalculatorScreen> createState() => _BMRCalculatorScreenState();
}

class _BMRCalculatorScreenState extends ConsumerState<BMRCalculatorScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = 'male';
  double? _bmr;

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _calculate() {
    final weight = double.tryParse(_weightController.text);
    final height = double.tryParse(_heightController.text);
    final age = int.tryParse(_ageController.text);

    if (weight == null || height == null || age == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values')),
      );
      return;
    }

    double bmr;
    if (_gender == 'male') {
      bmr = 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      bmr = 10 * weight + 6.25 * height - 5 * age - 161;
    }

    setState(() => _bmr = bmr);

    final metric = HealthMetricModel(
      userId: SupabaseService.userId ?? '',
      type: 'bmr',
      value: bmr,
      metadata: {'weight': weight, 'height': height, 'age': age, 'gender': _gender},
    );
    ref.read(healthMetricsProvider.notifier).addMetric(metric);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('BMR Calculator',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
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
            Container(
              padding: const EdgeInsets.all(20),
              decoration: HealixTheme.glassDecoration,
              child: Column(
                children: [
                  // Gender selection
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _gender = 'male'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: _gender == 'male'
                                  ? HealixTheme.primaryColor.withValues(alpha: 0.2)
                                  : HealixTheme.cardDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _gender == 'male'
                                    ? HealixTheme.primaryColor
                                    : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.male_rounded,
                                    color: _gender == 'male'
                                        ? HealixTheme.primaryColor
                                        : HealixTheme.textMuted,
                                    size: 28),
                                const SizedBox(height: 4),
                                Text('Male',
                                    style: GoogleFonts.poppins(
                                        color: _gender == 'male'
                                            ? HealixTheme.primaryColor
                                            : HealixTheme.textMuted,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _gender = 'female'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: _gender == 'female'
                                  ? HealixTheme.accentColor.withValues(alpha: 0.2)
                                  : HealixTheme.cardDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _gender == 'female'
                                    ? HealixTheme.accentColor
                                    : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.female_rounded,
                                    color: _gender == 'female'
                                        ? HealixTheme.accentColor
                                        : HealixTheme.textMuted,
                                    size: 28),
                                const SizedBox(height: 4),
                                Text('Female',
                                    style: GoogleFonts.poppins(
                                        color: _gender == 'female'
                                            ? HealixTheme.accentColor
                                            : HealixTheme.textMuted,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        prefixIcon: Icon(Icons.monitor_weight_outlined,
                            color: HealixTheme.primaryColor)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(
                        labelText: 'Height (cm)',
                        prefixIcon: Icon(Icons.height_rounded,
                            color: HealixTheme.primaryColor)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(
                        labelText: 'Age (years)',
                        prefixIcon: Icon(Icons.cake_outlined,
                            color: HealixTheme.primaryColor)),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _calculate,
                      child: Text('Calculate BMR',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            if (_bmr != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      HealixTheme.accentColor.withValues(alpha: 0.15),
                      HealixTheme.accentColor.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: HealixTheme.accentColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      '${_bmr!.toStringAsFixed(0)} cal/day',
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: HealixTheme.accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Basal Metabolic Rate',
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: HealixTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'This is the number of calories your body needs at complete rest.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: HealixTheme.textMuted, height: 1.5),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms),
            ],
          ],
        ),
      ),
    );
  }
}
