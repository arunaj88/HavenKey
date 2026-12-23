/// Form validation rules. Each returns the message to show, or null when the
/// value is valid.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$');

  static String? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Enter your email address.';
    if (!_email.hasMatch(email)) {
      return 'Enter a valid email address, such as name@domain.com.';
    }
    return null;
  }

  static String? password(String value) =>
      value.isEmpty ? 'Enter your password.' : null;

  static const String newPasswordRule =
      'Use at least 8 characters, with a letter and a number.';

  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);
  static final RegExp _digit = RegExp(r'\d');

  /// For choosing a password; [password] is for entering an existing one.
  static String? newPassword(String value) {
    if (value.isEmpty) return 'Create a password.';
    final isValid =
        value.length >= 8 && _letter.hasMatch(value) && _digit.hasMatch(value);
    return isValid ? null : newPasswordRule;
  }

  static String? confirmPassword(String value, {required String password}) {
    if (value.isEmpty) return 'Re-enter your password.';
    return value == password ? null : 'The passwords do not match.';
  }

  static String? fullName(String value) =>
      value.trim().isEmpty ? 'Enter your full name.' : null;
}
