import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';

class CalorieScreen extends StatefulWidget {
  const CalorieScreen({super.key});

  @override
  State<CalorieScreen> createState() => _CalorieScreenState();
}

class _CalorieScreenState extends State<CalorieScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = 'male';
  String _activity = 'moderate';
  double? _calories;
  double? _bmr;

  final Map<String, Map<String, dynamic>> _activityLevels = {
    'sedentary': {'label': 'Sedentary', 'desc': 'Little to no exercise', 'factor': 1.2},
    'light': {'label': 'Light', 'desc': 'Exercise 1-3 days/week', 'factor': 1.375},
    'moderate': {'label': 'Moderate', 'desc': 'Exercise 3-5 days/week', 'factor': 1.55},
    'active': {'label': 'Active', 'desc': 'Exercise 6-7 days/week', 'factor': 1.725},
    'extra': {'label': 'Very Active', 'desc': 'Hard exercise daily', 'factor': 1.9},
  };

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

    final factor = _activityLevels[_activity]!['factor'] as double;
    final calories = bmr * factor;

    setState(() {
      _bmr = bmr;
      _calories = calories;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('Calorie Estimator',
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
                  // Gender
                  Row(
                    children: [
                      Expanded(child: _genderButton('male', Icons.male_rounded, 'Male')),
                      const SizedBox(width: 12),
                      Expanded(child: _genderButton('female', Icons.female_rounded, 'Female')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(labelText: 'Height (cm)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                    decoration: const InputDecoration(labelText: 'Age (years)'),
                  ),
                  const SizedBox(height: 16),
                  // Activity level
                  ...(_activityLevels.entries.map((e) {
                    final key = e.key;
                    final info = e.value;
                    return GestureDetector(
                      onTap: () => setState(() => _activity = key),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: _activity == key
                              ? HealixTheme.primaryColor.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _activity == key
                                ? HealixTheme.primaryColor
                                : HealixTheme.cardDark,
                          ),
                        ),
                        child: Row(
                          children: [
                            Radio<String>(
                              value: key,
                              groupValue: _activity,
                              onChanged: (v) => setState(() => _activity = v!),
                              activeColor: HealixTheme.primaryColor,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(info['label'] as String,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: HealixTheme.textPrimary,
                                    )),
                                Text(info['desc'] as String,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: HealixTheme.textMuted,
                                    )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  })),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _calculate,
                      child: Text('Calculate',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            if (_calories != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      HealixTheme.warning.withValues(alpha: 0.15),
                      HealixTheme.warning.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: HealixTheme.warning.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Text('${_calories!.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                            fontSize: 42, fontWeight: FontWeight.w700, color: HealixTheme.warning)),
                    Text('calories/day',
                        style: GoogleFonts.poppins(fontSize: 16, color: HealixTheme.textSecondary)),
                    const SizedBox(height: 12),
                    Text('BMR: ${_bmr!.toStringAsFixed(0)} cal/day',
                        style: GoogleFonts.poppins(fontSize: 13, color: HealixTheme.textMuted)),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms),
            ],
          ],
        ),
      ),
    );
  }

  Widget _genderButton(String value, IconData icon, String label) {
    final isSelected = _gender == value;
    final color = value == 'male' ? HealixTheme.primaryColor : HealixTheme.accentColor;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : HealixTheme.cardDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? color : Colors.transparent),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : HealixTheme.textMuted, size: 24),
            const SizedBox(height: 4),
            Text(label, style: GoogleFonts.poppins(
                color: isSelected ? color : HealixTheme.textMuted, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
