import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static const String webClientId =
    '992171289451-pl8fuvgq0b4ejiat602fq0jgp6t4klho.apps.googleusercontent.com';
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static Future<void>? _initialization;
  static Future<void> _initializeGoogle() {
    _initialization ??= _googleSignIn.initialize(
      serverClientId: webClientId,
    );
    return _initialization!;
  }

  static Future<AuthResponse> signInWithGoogle() async {
    await _initializeGoogle();
    final googleUser = await _googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      throw const AuthException(
        'google did not provide an id token',
      );
    }

    const scopes = ['email', 'profile'];
    final authorization =
        await googleUser.authorizationClient.authorizationForScopes(scopes) ??
        await googleUser.authorizationClient.authorizeScopes(scopes);

    final response = await Supabase.instance.client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: authorization.accessToken,
    );
    return response;
  }

  static Future<void> signOutFromGoogle() async {
    await _googleSignIn.signOut();
  }

  static Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
    try {
      if (_initialization != null) {
        await _googleSignIn.signOut();
      }
    } catch (_) {
      // Ignore if Google Sign-In was not used for this session.
    }
  }
}
