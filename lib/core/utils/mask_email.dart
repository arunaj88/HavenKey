import 'dart:math';

/// Hides the end of the name in an email address: `arjun.menon@gmail.com`
/// becomes `arjun.m***@gmail.com`.
String maskEmail(String email) {
  final at = email.lastIndexOf('@');
  if (at < 1) return email;
  final visible = max(1, at * 2 ~/ 3);
  return '${email.substring(0, visible)}***${email.substring(at)}';
}
