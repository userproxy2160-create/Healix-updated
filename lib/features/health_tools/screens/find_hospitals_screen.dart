import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';

class FindHospitalsScreen extends ConsumerStatefulWidget {
  const FindHospitalsScreen({super.key});

  @override
  ConsumerState<FindHospitalsScreen> createState() => _FindHospitalsScreenState();
}

class _FindHospitalsScreenState extends ConsumerState<FindHospitalsScreen> {
  bool _isLoading = false;
  String? _error;

  Future<void> _openGoogleMaps(String query) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied';
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied, we cannot request permissions.';
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final lat = position.latitude;
      final lng = position.longitude;

      // Construct Google Maps URL
      // Use 'near' parameter or generic search query with coordinates context
      final uri = Uri.parse(
        'https://www.google.com/maps/search/$query/@$lat,$lng,14z',
      );

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch Google Maps';
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text(
          'Find Nearby Help',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: HealixTheme.textPrimary,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: HealixTheme.emergencyRed.withOpacity(0.1),
                  border: Border.all(color: HealixTheme.emergencyRed.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: HealixTheme.emergencyRed),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: GoogleFonts.poppins(color: HealixTheme.emergencyRed, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(),

            Text(
              'Locate medical services near you quickly using Google Maps.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: HealixTheme.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            
            _buildOptionCard(
              title: 'Hospitals',
              subtitle: 'Find general hospitals nearby',
              icon: Icons.local_hospital_rounded,
              color: Colors.redAccent,
              query: 'hospitals',
              delay: 0,
            ),
            const SizedBox(height: 16),
            _buildOptionCard(
              title: 'Emergency Rooms',
              subtitle: 'Urgent care & ER',
              icon: Icons.emergency_rounded,
              color: Colors.orangeAccent,
              query: 'emergency room',
              delay: 100,
            ),
            const SizedBox(height: 16),
            _buildOptionCard(
              title: 'Pharmacies',
              subtitle: 'Find medicine & supplies',
              icon: Icons.medication_rounded,
              color: Colors.greenAccent,
              query: 'pharmacy',
              delay: 200,
            ),
            const SizedBox(height: 16),
            _buildOptionCard(
              title: 'Clinics',
              subtitle: 'Outpatient & GP clinics',
              icon: Icons.medical_services_rounded,
              color: Colors.blueAccent,
              query: 'medical clinic',
              delay: 300,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String query,
    required int delay,
  }) {
    return GestureDetector(
      onTap: _isLoading ? null : () => _openGoogleMaps(query),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: HealixTheme.glassDecoration,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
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
                      fontSize: 13,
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
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX();
  }
}
