import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    bool isAuthenticated = false,
    bool isGuest = false,
    String authMethod = 'guest',
    String? registeredEmail,
    String? registeredPassword,
  }) : _isAuthenticated = isAuthenticated,
       _isGuest = isGuest,
       _authMethod = authMethod,
       _registeredEmail = registeredEmail,
       _registeredPassword = registeredPassword;

  bool _isAuthenticated;
  bool _isGuest;
  String _authMethod;
  String? _registeredEmail;
  String? _registeredPassword;

  bool get isAuthenticated => _isAuthenticated;
  bool get isGuest => _isGuest;
  String get authMethod => _authMethod;
  String? get registeredEmail => _registeredEmail;
  String? get registeredPassword => _registeredPassword;

  void setAuthenticated({required String authMethod}) {
    _isAuthenticated = true;
    _isGuest = false;
    _authMethod = authMethod;
    notifyListeners();
  }

  void continueAsGuest() {
    _isAuthenticated = false;
    _isGuest = true;
    _authMethod = 'guest';
    notifyListeners();
  }

  void signInWithGoogle() {
    _isAuthenticated = true;
    _isGuest = false;
    _authMethod = 'google';
    notifyListeners();
  }

  bool signInWithEmail({required String email, required String password}) {
    final canSignIn =
        _registeredEmail != null &&
        _registeredPassword != null &&
        _registeredEmail == email.trim() &&
        _registeredPassword == password.trim();

    if (!canSignIn) {
      return false;
    }

    _isAuthenticated = true;
    _isGuest = false;
    _authMethod = 'email';
    notifyListeners();
    return true;
  }

  void registerWithEmail({required String email, required String password}) {
    _registeredEmail = email.trim();
    _registeredPassword = password.trim();
    _isAuthenticated = true;
    _isGuest = false;
    _authMethod = 'email';
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    _isGuest = false;
    _authMethod = 'guest';
    notifyListeners();
  }
}
