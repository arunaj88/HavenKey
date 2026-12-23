import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/core/utils/validators.dart';

void main() {
  test('email accepts valid addresses, ignoring outer spaces', () {
    for (final email in [
      'name@domain.com',
      ' name@domain.com ',
      'first.last+tag@mail.example.co.in',
    ]) {
      expect(Validators.email(email), isNull, reason: email);
    }
  });

  test('email rejects empty and malformed addresses', () {
    expect(Validators.email('  '), 'Enter your email address.');
    for (final email in [
      'name',
      'name@',
      '@domain.com',
      'name@domain',
      'name@domain.',
      'name@.com',
      'na me@domain.com',
      'a@b@domain.com',
    ]) {
      expect(Validators.email(email), contains('valid'), reason: email);
    }
  });

  test('password only needs to be present', () {
    expect(Validators.password(''), 'Enter your password.');
    expect(Validators.password('x'), isNull);
  });

  test('new password needs 8 characters, a letter and a number', () {
    expect(Validators.newPassword(''), 'Create a password.');
    for (final password in ['abc1234', 'abcdefgh', '12345678']) {
      expect(
        Validators.newPassword(password),
        Validators.newPasswordRule,
        reason: password,
      );
    }
    for (final password in ['abcd1234', 'pass word 1', 'കേരളം123456']) {
      expect(Validators.newPassword(password), isNull, reason: password);
    }
  });

  test('confirmation must match exactly', () {
    String? check(String value) =>
        Validators.confirmPassword(value, password: 'abcd1234');
    expect(check(''), 'Re-enter your password.');
    expect(check('ABCD1234'), 'The passwords do not match.');
    expect(check('abcd1234'), isNull);
  });

  test('full name cannot be blank', () {
    expect(Validators.fullName('  '), 'Enter your full name.');
    expect(Validators.fullName('Arjun'), isNull);
  });
}
