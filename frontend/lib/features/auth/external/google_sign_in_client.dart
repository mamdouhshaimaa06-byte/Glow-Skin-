import 'package:google_sign_in/google_sign_in.dart';

/// نتيجة اختيار حساب Google
class GoogleIdToken {
  const GoogleIdToken({this.idToken, this.cancelled = false, this.error});

  final String? idToken;
  final bool cancelled;
  final String? error;
}

/// Auth module → External layer: بيكلم Google بس (SD-04).
/// الباسورد بتاع Google بيفضل عند Google، وإحنا بناخد ID token بس (SEC).
class GoogleSignInClient {
  GoogleSignInClient._();

  static final GoogleSignIn _google = GoogleSignIn(
    serverClientId:
        '387604768049-1liplfcmpkt5gqip36f7lkppofjc2h2a.apps.googleusercontent.com',
  );

  static Future<GoogleIdToken> getIdToken() async {
    try {
      await _google.signOut(); // يظهر اختيار الحساب كل مرة
      final account = await _google.signIn();
      if (account == null) return const GoogleIdToken(cancelled: true);

      final token = (await account.authentication).idToken;
      if (token == null) {
        return const GoogleIdToken(error: 'No idToken (check serverClientId)');
      }
      return GoogleIdToken(idToken: token);
    } catch (e) {
      return GoogleIdToken(error: 'Google sign-in error: $e');
    }
  }
}
