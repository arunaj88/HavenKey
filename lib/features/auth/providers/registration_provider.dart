import 'package:flutter/foundation.dart';

import '../../../core/constants/countries.dart';
import '../../../core/utils/validators.dart';

/// State of the Registration form.
///
/// Registration is simulated: any valid form succeeds after a short wait, and
/// nothing is sent or stored.
class RegistrationProvider extends ChangeNotifier {
  RegistrationProvider({this.mockDelay = const Duration(milliseconds: 1200)});

  final Duration mockDelay;

  String _fullName = '';
  String _email = '';
  String _password = '';
  String _confirmPassword = '';
  Country? _country;
  bool _hasAcceptedTerms = false;
  bool _isSubmitting = false;
  bool _showErrors = false;
  bool _isDisposed = false;

  String get email => _email.trim();
  Country? get country => _country;
  bool get hasAcceptedTerms => _hasAcceptedTerms;
  bool get isSubmitting => _isSubmitting;

  // As on Login, errors are null until the first attempt to submit, and then
  // update with every change.
  String? get fullNameError => _ifShown(Validators.fullName(_fullName));
  String? get emailError => _ifShown(Validators.email(_email));
  String? get passwordError => _ifShown(Validators.newPassword(_password));
  String? get confirmPasswordError => _ifShown(
    Validators.confirmPassword(_confirmPassword, password: _password),
  );
  String? get countryError =>
      _ifShown(_country == null ? 'Select your country of residence.' : null);
  String? get termsError => _ifShown(
    _hasAcceptedTerms
        ? null
        : 'Agree to the Terms of Service and Privacy Policy to continue.',
  );

  bool get _hasErrors =>
      fullNameError != null ||
      emailError != null ||
      passwordError != null ||
      confirmPasswordError != null ||
      countryError != null ||
      termsError != null;

  String? _ifShown(String? error) => _showErrors ? error : null;

  void setFullName(String value) {
    _fullName = value;
    if (_showErrors) notifyListeners();
  }

  void setEmail(String value) {
    _email = value;
    if (_showErrors) notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    if (_showErrors) notifyListeners();
  }

  void setConfirmPassword(String value) {
    _confirmPassword = value;
    if (_showErrors) notifyListeners();
  }

  void setCountry(Country value) {
    _country = value;
    notifyListeners();
  }

  void setHasAcceptedTerms(bool value) {
    _hasAcceptedTerms = value;
    notifyListeners();
  }

  /// Returns whether registration succeeded; false when the form has errors.
  Future<bool> createAccount() async {
    if (_isSubmitting) return false;
    _showErrors = true;
    if (_hasErrors) {
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    notifyListeners();
    // Replace with the real registration request.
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
