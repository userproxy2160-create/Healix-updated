import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../core/models/medication_model.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/services/notification_service.dart';

class AddMedicationScreen extends ConsumerStatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  ConsumerState<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends ConsumerState<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  String _frequency = 'Once daily';
  final List<String> _times = [];
  final _notesController = TextEditingController();

  final List<String> _frequencies = [
    'Once daily',
    'Twice daily',
    'Three times daily',
    'Every 8 hours',
    'Every 12 hours',
    'Weekly',
    'As needed',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: HealixTheme.darkTheme.copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: HealixTheme.surfaceDark,
              dialHandColor: HealixTheme.primaryColor,
              hourMinuteColor: HealixTheme.cardDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        _times.add(time.format(context));
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one time')),
      );
      return;
    }

    final med = MedicationModel(
      userId: SupabaseService.userId ?? '',
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      frequency: _frequency,
      times: _times,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    await ref.read(medicationProvider.notifier).addMedication(med);

    // Schedule notification
    await NotificationService.showNotification(
      id: med.hashCode,
      title: '💊 Medication Reminder',
      body: 'Time to take ${med.name} (${med.dosage})',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${med.name} added successfully!'),
          backgroundColor: HealixTheme.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('Add Medication',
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Name
              TextFormField(
                controller: _nameController,
                style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Medication Name',
                  prefixIcon: Icon(Icons.medication_rounded, color: HealixTheme.warning),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),

              // Dosage
              TextFormField(
                controller: _dosageController,
                style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Dosage (e.g., 500mg, 1 tablet)',
                  prefixIcon: Icon(Icons.science_outlined, color: HealixTheme.info),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter dosage' : null,
              ),
              const SizedBox(height: 16),

              // Frequency
              DropdownButtonFormField<String>(
                value: _frequency,
                dropdownColor: HealixTheme.surfaceDark,
                style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Frequency',
                  prefixIcon: Icon(Icons.repeat_rounded, color: HealixTheme.primaryColor),
                ),
                items: _frequencies
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (v) => setState(() => _frequency = v!),
              ),
              const SizedBox(height: 16),

              // Times
              Container(
                padding: const EdgeInsets.all(16),
                decoration: HealixTheme.glassDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Reminder Times',
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: HealixTheme.textPrimary)),
                        IconButton(
                          onPressed: _addTime,
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: HealixTheme.primaryColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add_rounded,
                                color: HealixTheme.primaryColor, size: 20),
                          ),
                        ),
                      ],
                    ),
                    if (_times.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('Tap + to add reminder times',
                            style: GoogleFonts.poppins(
                                fontSize: 13, color: HealixTheme.textMuted)),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _times
                            .map((t) => Chip(
                                  label: Text('🕐 $t',
                                      style: GoogleFonts.poppins(
                                          fontSize: 13, color: HealixTheme.textPrimary)),
                                  deleteIcon: const Icon(Icons.close, size: 16),
                                  onDeleted: () =>
                                      setState(() => _times.remove(t)),
                                  backgroundColor: HealixTheme.cardDark,
                                ))
                            .toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  prefixIcon: Icon(Icons.notes_rounded, color: HealixTheme.textMuted),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: Text('Save Medication',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
