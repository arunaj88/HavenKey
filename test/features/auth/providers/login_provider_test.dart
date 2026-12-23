import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/features/auth/providers/login_provider.dart';

void main() {
  test(
    'shows no errors before the first attempt, then keeps them live',
    () async {
      final login = LoginProvider(mockDelay: Duration.zero);
      login.setEmail('wrong');
      expect(login.emailError, isNull);

      expect(await login.signIn(), isFalse);
      expect(login.emailError, isNotNull);
      expect(login.passwordError, isNotNull);

      login
        ..setEmail('name@domain.com')
        ..setPassword('secret');
      expect(login.emailError, isNull);
      expect(login.passwordError, isNull);
    },
  );

  test('submits once and reports success', () async {
    final login = LoginProvider(mockDelay: Duration.zero)
      ..setEmail('name@domain.com')
      ..setPassword('secret');

    final first = login.signIn();
    expect(login.isSubmitting, isTrue);
    expect(await login.signIn(), isFalse);
    expect(await first, isTrue);
    expect(login.isSubmitting, isFalse);
  });

  test('can be disposed while submitting', () async {
    final login = LoginProvider(mockDelay: Duration.zero)
      ..setEmail('name@domain.com')
      ..setPassword('secret');
    final result = login.signIn();
    login.dispose();
    expect(await result, isFalse);
  });
}
