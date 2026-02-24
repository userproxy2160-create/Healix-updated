import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/providers/providers.dart';

class WaterTrackerScreen extends ConsumerWidget {
  const WaterTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final intake = ref.watch(waterIntakeProvider);
    final goal = ref.watch(waterGoalProvider);
    final progress = (intake / goal).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('💧 Water Tracker',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: HealixTheme.textMuted),
            onPressed: () => ref.read(waterIntakeProvider.notifier).state = 0,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Circular progress
            SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      backgroundColor: HealixTheme.cardDark,
                      valueColor: AlwaysStoppedAnimation(
                        progress >= 1.0 ? HealixTheme.success : HealixTheme.info,
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.water_drop_rounded,
                        color: HealixTheme.info,
                        size: 32,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${intake.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: HealixTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '/ ${goal.toStringAsFixed(0)} ml',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: HealixTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 12),
            Text(
              progress >= 1.0 ? '🎉 Goal Reached!' : '${(progress * 100).toStringAsFixed(0)}% of daily goal',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: progress >= 1.0 ? HealixTheme.success : HealixTheme.textSecondary,
              ),
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 32),

            // Quick add buttons
            Text(
              'Quick Add',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: HealixTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAddButton(ref, 100, '100ml'),
                _buildAddButton(ref, 250, '250ml'),
                _buildAddButton(ref, 500, '500ml'),
                _buildAddButton(ref, 750, '750ml'),
              ],
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 32),

            // Goal setting
            Container(
              padding: const EdgeInsets.all(20),
              decoration: HealixTheme.glassDecoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Goal',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: HealixTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Slider(
                    value: goal,
                    min: 1000,
                    max: 5000,
                    divisions: 16,
                    activeColor: HealixTheme.info,
                    label: '${goal.toStringAsFixed(0)} ml',
                    onChanged: (val) =>
                        ref.read(waterGoalProvider.notifier).state = val,
                  ),
                  Center(
                    child: Text(
                      '${goal.toStringAsFixed(0)} ml / day',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: HealixTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 500.ms),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: HealixTheme.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HealixTheme.info.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_rounded, color: HealixTheme.info, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Adults should drink about 8 glasses (2L) of water daily. Adjust based on activity and climate.',
                      style: GoogleFonts.poppins(fontSize: 11, color: HealixTheme.info, height: 1.5),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(WidgetRef ref, double amount, String label) {
    return GestureDetector(
      onTap: () {
        ref.read(waterIntakeProvider.notifier).state += amount;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: HealixTheme.info.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HealixTheme.info.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.add_rounded, color: HealixTheme.info, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w600, color: HealixTheme.info)),
          ],
        ),
      ),
    );
  }
}
