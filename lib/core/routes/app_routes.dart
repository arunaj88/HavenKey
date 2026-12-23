/// Route paths. Add one here for each screen as it is built.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/';
  static const String login = '/login';

  /// "Continue with Google" from Login. Like [registrationGoogle], takes the
  /// email address typed so far as an optional `extra`.
  static const String loginGoogle = '/login/google';
  static const String forgotPassword = '/login/forgot-password';

  /// Pass the email address as `extra`, which keeps it out of the URL.
  static const String checkEmail = '/login/forgot-password/check-email';
  static const String registration = '/registration';
  static const String registrationGoogle = '/registration/google';

  /// Pass the email address as `extra`, which keeps it out of the URL.
  static const String emailVerification = '/registration/verify-email';
}
