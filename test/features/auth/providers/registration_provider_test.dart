import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/core/constants/countries.dart';
import 'package:havenkey/features/auth/providers/registration_provider.dart';

RegistrationProvider filledIn() =>
    RegistrationProvider(mockDelay: Duration.zero)
      ..setFullName('Test Owner')
      ..setEmail('name@domain.com')
      ..setPassword('kerala2026')
      ..setConfirmPassword('kerala2026')
      ..setCountry(Countries.common.first)
      ..setHasAcceptedTerms(true);

void main() {
  test('shows no errors before the first attempt, then all of them', () async {
    final form = RegistrationProvider(mockDelay: Duration.zero);
    List<String?> errors() => [
      form.fullNameError,
      form.emailError,
      form.passwordError,
      form.confirmPasswordError,
      form.countryError,
      form.termsError,
    ];
    expect(errors(), everyElement(isNull));
    expect(await form.createAccount(), isFalse);
    expect(errors(), everyElement(isNotNull));
  });

  test('each invalid field blocks registration by itself', () async {
    for (final (name, spoil) in <(String, void Function(RegistrationProvider))>[
      ('name', (form) => form.setFullName('  ')),
      ('email', (form) => form.setEmail('name@domain')),
      ('password', (form) => form.setPassword('short1')),
      ('confirmation', (form) => form.setConfirmPassword('kerala2027')),
      ('terms', (form) => form.setHasAcceptedTerms(false)),
    ]) {
      final form = filledIn();
      spoil(form);
      expect(await form.createAccount(), isFalse, reason: name);
      expect(form.isSubmitting, isFalse, reason: name);
    }
  });

  test('changing the password afterwards rechecks the confirmation', () async {
    final form = filledIn()..setHasAcceptedTerms(false);
    await form.createAccount();
    expect(form.confirmPasswordError, isNull);
    form.setPassword('kerala2027');
    expect(form.confirmPasswordError, contains('do not match'));
  });

  test('submits once and reports success', () async {
    final form = filledIn();
    final first = form.createAccount();
    expect(form.isSubmitting, isTrue);
    expect(await form.createAccount(), isFalse);
    expect(await first, isTrue);
    expect(form.isSubmitting, isFalse);
  });

  test('can be disposed while submitting', () async {
    final form = filledIn();
    final result = form.createAccount();
    form.dispose();
    expect(await result, isFalse);
  });
}
