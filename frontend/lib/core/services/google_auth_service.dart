import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:glow_skin/core/services/api_service.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '387604768049-1liplfcmpkt5gqip36f7lkppofjc2h2a.apps.googleusercontent.com',
  );

  /// Opens Google account picker, sends the idToken to our backend.
  /// Returns: {success, is_new_user, error, cancelled}
  static Future<Map<String, dynamic>> signIn(BuildContext context) async {
    try {
      await _googleSignIn.signOut(); // يظهر اختيار الحساب كل مرة
      final account = await _googleSignIn.signIn();
      if (account == null) return {'success': false, 'cancelled': true};

      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null) {
        return {'success': false, 'error': 'No idToken (check serverClientId)'};
      }

      if (!context.mounted) return {'success': false, 'cancelled': true};
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final result = await ApiService.googleLogin(idToken);

      if (context.mounted) Navigator.pop(context); // يقفل الـ loading
      return result;
    } catch (e) {
      return {'success': false, 'error': 'Google sign-in error: $e'};
    }
  }
}
