import 'package:flutter/foundation.dart';

import '../../../core/utils/validators.dart';

/// State of the Forgot Password form.
///
/// Sending is simulated: any valid address succeeds after a short wait, and
/// no email is sent.
class ForgotPasswordProvider extends ChangeNotifier {
  ForgotPasswordProvider({this.mockDelay = const Duration(milliseconds: 1200)});

  final Duration mockDelay;

  String _email = '';
  String? _sentTo;
  bool _isSubmitting = false;
  bool _showErrors = false;
  bool _isDisposed = false;

  /// The address the last link went to, until the email is edited.
  String? get sentTo => _sentTo;
  bool get isSubmitting => _isSubmitting;

  /// As on Login, false until the first attempt, then updated live.
  bool get hasEmailError => _showErrors && Validators.email(_email) != null;

  void setEmail(String value) {
    if (value == _email) return;
    _email = value;
    _sentTo = null;
    notifyListeners();
  }

  /// Returns the address the link was sent to, or null when it was not sent.
  Future<String?> sendResetLink() async {
    if (_isSubmitting) return null;
    _showErrors = true;
    _sentTo = null;
    if (hasEmailError) {
      notifyListeners();
      return null;
    }

    final email = _email.trim();
    _isSubmitting = true;
    notifyListeners();
    // Replace with the real password reset request.
    await Future<void>.delayed(mockDelay);
    // The user may have left the screen in the meantime.
    if (_isDisposed) return null;
    _isSubmitting = false;
    // Not if the email was edited while sending.
    if (_email.trim() == email) _sentTo = email;
    notifyListeners();
    return email;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
