import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';

class VaccinationScheduleScreen extends StatefulWidget {
  const VaccinationScheduleScreen({super.key});

  @override
  State<VaccinationScheduleScreen> createState() => _VaccinationScheduleScreenState();
}

class _VaccinationScheduleScreenState extends State<VaccinationScheduleScreen> {
  DateTime? _dob;

  final List<Map<String, dynamic>> _standardVaccines = [
    {'name': 'BCG', 'age': 0, 'label': 'Birth', 'description': 'Tuberculosis prevention'},
    {'name': 'Hepatitis B', 'age': 0, 'label': 'Birth', 'description': '1st Dose'},
    {'name': 'OPV & Pentavalent', 'age': 42, 'label': '6 Weeks', 'description': '1st Dose'},
    {'name': 'OPV & Pentavalent', 'age': 70, 'label': '10 Weeks', 'description': '2nd Dose'},
    {'name': 'OPV & Pentavalent', 'age': 98, 'label': '14 Weeks', 'description': '3rd Dose'},
    {'name': 'Measles 1', 'age': 270, 'label': '9 Months', 'description': '1st Dose'},
    {'name': 'Measles 2', 'age': 450, 'label': '15 Months', 'description': '2nd Dose'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Vaccination Schedule', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildDobHeader(),
          Expanded(
            child: _dob == null
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: _standardVaccines.length,
                    itemBuilder: (context, index) {
                      final vaccine = _standardVaccines[index];
                      final dueDate = _dob!.add(Duration(days: vaccine['age']));
                      final isPast = dueDate.isBefore(DateTime.now());

                      return _buildVaccineCard(vaccine, dueDate, isPast, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDobHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: HealixTheme.surfaceDark,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Date of Birth', style: GoogleFonts.poppins(color: HealixTheme.textMuted, fontSize: 12)),
              Text(
                _dob == null ? 'Not Selected' : DateFormat('yMMMd').format(_dob!),
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 3650)),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _dob = picked);
            },
            icon: Icon(Icons.edit_calendar_rounded, color: HealixTheme.primaryColor),
            label: Text('Change', style: GoogleFonts.poppins(color: HealixTheme.primaryColor)),
          ),
        ],
      ),
    ).animate().slideY(begin: -0.1);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.child_care_rounded, size: 64, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text(
            'Select child\'s Date of Birth\nto see the schedule',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: HealixTheme.textMuted),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildVaccineCard(Map<String, dynamic> vaccine, DateTime dueDate, bool isPast, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: HealixTheme.glassDecoration.copyWith(
        border: Border.all(color: isPast ? Colors.green.withOpacity(0.3) : Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (isPast ? Colors.green : Colors.blue).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPast ? Icons.check_circle_rounded : Icons.pending_rounded,
              color: isPast ? Colors.green : Colors.blue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(vaccine['name'], style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
                    Text(vaccine['label'], style: GoogleFonts.poppins(color: HealixTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
                Text(vaccine['description'], style: GoogleFonts.poppins(color: HealixTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  'Due: ${DateFormat('MMM d, y').format(dueDate)}',
                  style: GoogleFonts.poppins(color: isPast ? Colors.white54 : Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.1);
  }
}
