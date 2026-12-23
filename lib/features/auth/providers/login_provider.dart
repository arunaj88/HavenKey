import 'package:flutter/foundation.dart';

import '../../../core/utils/validators.dart';

/// State of the Login form.
///
/// Sign-in is simulated: any valid entry succeeds after a short wait, and
/// nothing is sent or stored.
class LoginProvider extends ChangeNotifier {
  LoginProvider({this.mockDelay = const Duration(milliseconds: 1200)});

  final Duration mockDelay;

  String _email = '';
  String _password = '';
  bool _rememberMe = false;
  bool _isSubmitting = false;
  bool _showErrors = false;
  bool _isDisposed = false;

  String get email => _email.trim();
  bool get rememberMe => _rememberMe;
  bool get isSubmitting => _isSubmitting;

  /// Null until the first attempt to sign in, so that nobody is corrected
  /// while still typing. After that, errors update with every change.
  String? get emailError => _showErrors ? Validators.email(_email) : null;
  String? get passwordError =>
      _showErrors ? Validators.password(_password) : null;

  void setEmail(String value) {
    _email = value;
    if (_showErrors) notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    if (_showErrors) notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  /// Returns whether sign-in succeeded; false when the form has errors.
  Future<bool> signIn() async {
    if (_isSubmitting) return false;
    _showErrors = true;
    if (emailError != null || passwordError != null) {
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    notifyListeners();
    // Replace with the real sign-in request.
    await Future<void>.delayed(mockDelay);
    // The user may have left the screen in the meantime.
    if (_isDisposed) return false;
    _isSubmitting = false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
