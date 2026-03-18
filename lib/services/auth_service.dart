import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  static const String _googleServerClientId =
      '474528799780-g6rqo9nqv33vrm8e1ocqhe0u34g9tjpp.apps.googleusercontent.com';

  final FirebaseAuth? _firebaseAuth;
  bool _googleInitialized = false;

  FirebaseAuth? get _instance {
    if (_firebaseAuth != null) {
      return _firebaseAuth;
    }

    try {
      return FirebaseAuth.instance;
    } on FirebaseException {
      return null;
    }
  }

  User? get currentUser => _instance?.currentUser;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
    _googleInitialized = true;
  }

  Future<UserCredential> registerWithEmailPassword({
    required String email,
    required String password,
  }) {
    final auth = _instance;
    if (auth == null) {
      throw FirebaseAuthException(
        code: 'no-app',
        message: 'Firebase is not initialized.',
      );
    }

    return auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) {
    final auth = _instance;
    if (auth == null) {
      throw FirebaseAuthException(
        code: 'no-app',
        message: 'Firebase is not initialized.',
      );
    }

    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    final auth = _instance;
    if (auth == null) {
      throw FirebaseAuthException(
        code: 'no-app',
        message: 'Firebase is not initialized.',
      );
    }

    await _ensureGoogleInitialized();

    try {
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();
      final String? idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message: 'Google Sign-In did not return an ID token.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      return auth.signInWithCredential(credential);
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
        case GoogleSignInExceptionCode.uiUnavailable:
          return null;
        default:
          throw FirebaseAuthException(
            code: 'google-sign-in-failed',
            message: error.description ?? 'Google sign-in failed.',
          );
      }
    }
  }

  Future<void> signOut() async {
    final auth = _instance;
    if (_googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
    if (auth == null) return;
    await auth.signOut();
  }
}
