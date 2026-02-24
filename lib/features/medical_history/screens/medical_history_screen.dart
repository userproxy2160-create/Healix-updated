import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../../config/theme.dart';
import '../../../core/models/medical_history_model.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/supabase_service.dart';

class MedicalHistoryScreen extends ConsumerStatefulWidget {
  const MedicalHistoryScreen({super.key});

  @override
  ConsumerState<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends ConsumerState<MedicalHistoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _allergyController = TextEditingController();
  final _diseaseController = TextEditingController();
  final _medicationController = TextEditingController();
  final _surgeryController = TextEditingController();
  final _notesController = TextEditingController();

  String? _bloodGroup;
  List<String> _allergies = [];
  List<String> _diseases = [];
  List<String> _medications = [];
  List<String> _surgeries = [];

  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  void _loadExisting() {
    final history = ref.read(medicalHistoryProvider);
    if (history != null) {
      _allergies = List.from(history.allergies);
      _diseases = List.from(history.chronicDiseases);
      _medications = List.from(history.currentMedications);
      _surgeries = List.from(history.previousSurgeries);
      _bloodGroup = history.bloodGroup;
      _notesController.text = history.additionalNotes ?? '';
    }
  }

  @override
  void dispose() {
    _allergyController.dispose();
    _diseaseController.dispose();
    _medicationController.dispose();
    _surgeryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addItem(TextEditingController controller, List<String> list) {
    if (controller.text.trim().isNotEmpty) {
      setState(() {
        list.add(controller.text.trim());
        controller.clear();
      });
    }
  }

  Future<void> _save() async {
    final history = MedicalHistoryModel(
      id: ref.read(medicalHistoryProvider)?.id ?? const Uuid().v4(),
      userId: SupabaseService.userId ?? '',
      allergies: _allergies,
      chronicDiseases: _diseases,
      bloodGroup: _bloodGroup,
      currentMedications: _medications,
      previousSurgeries: _surgeries,
      additionalNotes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    await ref.read(medicalHistoryProvider.notifier).save(history);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical history saved! ✅'),
          backgroundColor: HealixTheme.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('🏥 Medical History',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('Save',
                style: GoogleFonts.poppins(
                    color: HealixTheme.primaryColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInfoBanner(),
              const SizedBox(height: 20),

              // Blood Group
              _buildSection(
                title: 'Blood Group',
                icon: Icons.bloodtype_rounded,
                color: HealixTheme.error,
                child: DropdownButtonFormField<String>(
                  value: _bloodGroup,
                  dropdownColor: HealixTheme.surfaceDark,
                  style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                  decoration: const InputDecoration(hintText: 'Select blood group'),
                  items: _bloodGroups
                      .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                      .toList(),
                  onChanged: (v) => setState(() => _bloodGroup = v),
                ),
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 16),

              // Allergies
              _buildListSection(
                title: 'Allergies',
                icon: Icons.warning_amber_rounded,
                color: HealixTheme.warning,
                controller: _allergyController,
                items: _allergies,
                hint: 'e.g., Penicillin, Peanuts',
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 16),

              // Chronic Diseases
              _buildListSection(
                title: 'Chronic Diseases',
                icon: Icons.medical_information_rounded,
                color: HealixTheme.accentColor,
                controller: _diseaseController,
                items: _diseases,
                hint: 'e.g., Diabetes, Hypertension',
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 16),

              // Current Medications
              _buildListSection(
                title: 'Current Medications',
                icon: Icons.medication_rounded,
                color: HealixTheme.info,
                controller: _medicationController,
                items: _medications,
                hint: 'e.g., Metformin 500mg',
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 16),

              // Previous Surgeries
              _buildListSection(
                title: 'Previous Surgeries',
                icon: Icons.local_hospital_rounded,
                color: HealixTheme.primaryColor,
                controller: _surgeryController,
                items: _surgeries,
                hint: 'e.g., Appendectomy (2020)',
              ).animate().fadeIn(delay: 500.ms),
              const SizedBox(height: 16),

              // Notes
              _buildSection(
                title: 'Additional Notes',
                icon: Icons.notes_rounded,
                color: HealixTheme.textSecondary,
                child: TextField(
                  controller: _notesController,
                  maxLines: 3,
                  style: GoogleFonts.poppins(color: HealixTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Any additional health information...',
                  ),
                ),
              ).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 24),

              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: Text('Save Medical History',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ).animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HealixTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HealixTheme.primaryColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, color: HealixTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your medical history is stored securely and used to provide personalized AI responses.',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: HealixTheme.primaryColor, height: 1.4),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: HealixTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildListSection({
    required String title,
    required IconData icon,
    required Color color,
    required TextEditingController controller,
    required List<String> items,
    required String hint,
  }) {
    return _buildSection(
      title: title,
      icon: icon,
      color: color,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: GoogleFonts.poppins(color: HealixTheme.textPrimary, fontSize: 14),
                  decoration: InputDecoration(hintText: hint),
                  onSubmitted: (_) => _addItem(controller, items),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _addItem(controller, items),
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.add_rounded, color: color, size: 20),
                ),
              ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items
                  .map((item) => Chip(
                        label: Text(item,
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: HealixTheme.textPrimary)),
                        deleteIcon: Icon(Icons.close, size: 14, color: color),
                        onDeleted: () =>
                            setState(() => items.remove(item)),
                        backgroundColor: color.withValues(alpha: 0.1),
                        side: BorderSide(color: color.withValues(alpha: 0.3)),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
