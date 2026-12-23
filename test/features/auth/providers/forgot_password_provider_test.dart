import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/features/auth/providers/forgot_password_provider.dart';

void main() {
  test('shows no error before the first attempt, then keeps it live', () async {
    final form = ForgotPasswordProvider(mockDelay: Duration.zero)
      ..setEmail('wrong');
    expect(form.hasEmailError, isFalse);
    expect(await form.sendResetLink(), isNull);
    expect(form.hasEmailError, isTrue);
    form.setEmail('name@domain.com');
    expect(form.hasEmailError, isFalse);
  });

  test('sends once, trims the address and forgets it after an edit', () async {
    final form = ForgotPasswordProvider(mockDelay: Duration.zero)
      ..setEmail(' name@domain.com ');
    final first = form.sendResetLink();
    expect(form.isSubmitting, isTrue);
    expect(await form.sendResetLink(), isNull);
    expect(await first, 'name@domain.com');
    expect(form.isSubmitting, isFalse);
    expect(form.sentTo, 'name@domain.com');
    form.setEmail('other@domain.com');
    expect(form.sentTo, isNull);
  });

  test('can be disposed while sending', () async {
    final form = ForgotPasswordProvider(mockDelay: Duration.zero)
      ..setEmail('name@domain.com');
    final result = form.sendResetLink();
    form.dispose();
    expect(await result, isNull);
  });
}
