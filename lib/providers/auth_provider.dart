import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  GoogleSignInAccount? _user;
  bool _isLoading = false;
  String? _error;

  GoogleSignInAccount? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String? get displayName => _user?.displayName;
  String? get email => _user?.email;
  String? get photoUrl => _user?.photoUrl;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    _user = await _authService.currentUser;
    notifyListeners();
    _authService.authStateChanges.listen((account) {
      _user = account;
      notifyListeners();
    });
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final account = await _authService.signInWithGoogle();
      _user = account;
      if (account != null) {
        await _userService.saveUser(
          id: account.id,
          email: account.email,
          displayName: account.displayName ?? '',
          photoUrl: account.photoUrl,
        );
      }
      _isLoading = false;
      notifyListeners();
      return account != null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    await _userService.clearUser();
    _user = null;
    _error = null;
    notifyListeners();
  }

  Future<String?> getAccessToken() => _authService.getAccessToken();

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
