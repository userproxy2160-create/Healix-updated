import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/models/medication_model.dart';
import '../../../core/providers/providers.dart';
import 'add_medication_screen.dart';

class MedicationsScreen extends ConsumerStatefulWidget {
  const MedicationsScreen({super.key});

  @override
  ConsumerState<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends ConsumerState<MedicationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(medicationProvider.notifier).loadMedications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final medications = ref.watch(medicationProvider);

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('💊 Medications',
            style: GoogleFonts.poppins(
                fontSize: 20, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMedicationScreen()),
          );
        },
        backgroundColor: HealixTheme.primaryColor,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Add Medication',
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: medications.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: medications.length,
              itemBuilder: (context, index) {
                return _buildMedicationCard(medications[index], index);
              },
            ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: HealixTheme.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.medication_rounded,
                size: 48, color: HealixTheme.warning),
          ),
          const SizedBox(height: 20),
          Text('No Medications',
              style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('Tap + to add your medications',
              style: GoogleFonts.poppins(fontSize: 14, color: HealixTheme.textSecondary)),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildMedicationCard(MedicationModel med, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: med.isActive
            ? HealixTheme.cardDark
            : HealixTheme.cardDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: med.isActive
              ? HealixTheme.primaryColor.withValues(alpha: 0.2)
              : Colors.transparent,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: HealixTheme.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.medication_rounded,
                      color: HealixTheme.warning, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: HealixTheme.textPrimary,
                          decoration: med.isActive ? null : TextDecoration.lineThrough,
                        ),
                      ),
                      Text(
                        '${med.dosage} • ${med.frequency}',
                        style: GoogleFonts.poppins(
                            fontSize: 13, color: HealixTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                // Actions
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert_rounded, color: HealixTheme.textMuted),
                  color: HealixTheme.surfaceDark,
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: Row(
                        children: [
                          Icon(
                            med.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: HealixTheme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(med.isActive ? 'Deactivate' : 'Activate',
                              style: GoogleFonts.poppins(color: HealixTheme.textPrimary)),
                        ],
                      ),
                      onTap: () =>
                          ref.read(medicationProvider.notifier).toggleActive(med.id),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.delete_rounded,
                              color: HealixTheme.error, size: 20),
                          const SizedBox(width: 8),
                          Text('Delete',
                              style: GoogleFonts.poppins(color: HealixTheme.error)),
                        ],
                      ),
                      onTap: () =>
                          ref.read(medicationProvider.notifier).deleteMedication(med.id),
                    ),
                  ],
                ),
              ],
            ),
            if (med.times.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: med.times
                    .map((t) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: HealixTheme.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('🕐 $t',
                              style: GoogleFonts.poppins(
                                  fontSize: 12, color: HealixTheme.primaryColor)),
                        ))
                    .toList(),
              ),
            ],
            if (med.isActive) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(medicationProvider.notifier).logMedication(med.id, 'taken');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${med.name} marked as taken ✅'),
                            backgroundColor: HealixTheme.success,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text('Taken', style: GoogleFonts.poppins(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: HealixTheme.success,
                        side: const BorderSide(color: HealixTheme.success),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(medicationProvider.notifier).logMedication(med.id, 'skipped');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${med.name} skipped'),
                            backgroundColor: HealixTheme.warning,
                          ),
                        );
                      },
                      icon: const Icon(Icons.skip_next_rounded, size: 18),
                      label: Text('Skip', style: GoogleFonts.poppins(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: HealixTheme.warning,
                        side: const BorderSide(color: HealixTheme.warning),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).slideX(begin: 0.05);
  }
}
