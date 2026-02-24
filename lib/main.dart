import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'core/services/supabase_service.dart';
import 'core/services/notification_service.dart';
import 'features/auth/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  await NotificationService.initialize();
  runApp(const ProviderScope(child: HealixApp()));
}

class HealixApp extends StatelessWidget {
  const HealixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Healix',
      debugShowCheckedModeBanner: false,
      theme: HealixTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
