import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class AuthService {
  static User? get currentUser => SupabaseService.currentUser;
  static bool get isLoggedIn => SupabaseService.isLoggedIn;
  static String? get userId => SupabaseService.userId;

  static Future<({bool success, String? error})> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      await SupabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      return (success: true, error: null);
    } on AuthException catch (e) {
      return (success: false, error: e.message);
    } catch (e) {
      // ignore: avoid_print
      print('SignUp Error: $e');
      return (success: false, error: 'An unexpected error occurred: $e');
    }
  }

  static Future<({bool success, String? error})> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await SupabaseService.signIn(email: email, password: password);
      return (success: true, error: null);
    } on AuthException catch (e) {
      return (success: false, error: e.message);
    } catch (e) {
      return (success: false, error: 'An unexpected error occurred: $e');
    }
  }

  static Future<void> signOut() async {
    await SupabaseService.signOut();
  }

  static Future<({bool success, String? error})> signInWithGoogle() async {
    try {
      /// Web and Android flow using GoogleSignIn
      /// Note: This requires Google Cloud Console setup
      /*
      final googleSignIn = GoogleSignIn(
        serverClientId: 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com',
      );
      final googleUser = await googleSignIn.signIn();
      final googleAuth = await googleUser?.authentication;
      
      if (googleAuth == null) {
        return (success: false, error: 'Google Sign-In cancelled');
      }

      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null) {
        return (success: false, error: 'No Access Token found.');
      }

      await SupabaseService.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken ?? '',
        accessToken: accessToken,
      );
      */

      // Simple implementation for now using Supabase OAuth
      // This works on Web and Mobile by opening a browser window
      await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.healix://login-callback/',
      );
      
      return (success: true, error: null);
    } on AuthException catch (e) {
      return (success: false, error: e.message);
    } catch (e) {
      return (success: false, error: 'Google Sign-In failed: $e');
    }
  }

  static Stream<AuthState> get authStateChanges =>
      SupabaseService.client.auth.onAuthStateChange;
}
