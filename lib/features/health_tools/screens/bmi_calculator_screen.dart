import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/models/health_metric_model.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/supabase_service.dart';

class BMICalculatorScreen extends ConsumerStatefulWidget {
  const BMICalculatorScreen({super.key});

  @override
  ConsumerState<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends ConsumerState<BMICalculatorScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  double? _bmi;
  String? _category;
  Color? _categoryColor;

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _calculate() {
    final weight = double.tryParse(_weightController.text);
    final heightCm = double.tryParse(_heightController.text);

    if (weight == null || heightCm == null || weight <= 0 || heightCm <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values')),
      );
      return;
    }

    final heightM = heightCm / 100;
    final bmi = weight / (heightM * heightM);

    String category;
    Color color;
    if (bmi < 18.5) {
      category = 'Underweight';
      color = HealixTheme.info;
    } else if (bmi < 25) {
      category = 'Normal';
      color = HealixTheme.success;
    } else if (bmi < 30) {
      category = 'Overweight';
      color = HealixTheme.warning;
    } else {
      category = 'Obese';
      color = HealixTheme.error;
    }

    setState(() {
      _bmi = bmi;
      _category = category;
      _categoryColor = color;
    });

    // Save metric
    final metric = HealthMetricModel(
      userId: SupabaseService.userId ?? '',
      type: 'bmi',
      value: bmi,
      metadata: {'weight': weight, 'height': heightCm, 'category': category},
    );
    ref.read(healthMetricsProvider.notifier).addMetric(metric);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('BMI Calculator',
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
                  TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.monitor_weight_outlined,
                          color: HealixTheme.primaryColor),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Height (cm)',
                      prefixIcon: Icon(Icons.height_rounded,
                          color: HealixTheme.primaryColor),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _calculate,
                      child: Text('Calculate BMI',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            if (_bmi != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _categoryColor!.withValues(alpha: 0.15),
                      _categoryColor!.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _categoryColor!.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      _bmi!.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: _categoryColor,
                      ),
                    ),
                    Text(
                      _category!,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _categoryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildBMIScale(),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.9, 0.9)),
            ],

            const SizedBox(height: 20),
            _buildInfoCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildBMIScale() {
    return Column(
      children: [
        Row(
          children: [
            _buildScaleItem('< 18.5', 'Underweight', HealixTheme.info),
            _buildScaleItem('18.5-24.9', 'Normal', HealixTheme.success),
            _buildScaleItem('25-29.9', 'Overweight', HealixTheme.warning),
            _buildScaleItem('30+', 'Obese', HealixTheme.error),
          ],
        ),
      ],
    );
  }

  Widget _buildScaleItem(String range, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            range,
            style: GoogleFonts.poppins(fontSize: 10, color: HealixTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: HealixTheme.info, size: 18),
              const SizedBox(width: 8),
              Text(
                'About BMI',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: HealixTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'BMI is a screening tool, not a diagnostic of body fatness or health. Consult a healthcare provider for a complete assessment.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: HealixTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
