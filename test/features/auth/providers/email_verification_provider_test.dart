import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/features/auth/providers/email_verification_provider.dart';

typedef Status = EmailVerificationStatus;

EmailVerificationProvider create(String email, {DateTime Function()? now}) =>
    EmailVerificationProvider(
      email: email,
      mockDelay: Duration.zero,
      now: now ?? DateTime.now,
    );

void main() {
  test('verifies once', () async {
    final verification = create('name@domain.com');
    expect(verification.status, Status.pending);
    final result = verification.verify();
    expect(verification.isVerifying, isTrue);
    expect(verification.canResend, isFalse);
    await result;
    expect(verification.isVerifying, isFalse);
    expect(verification.isVerified, isTrue);
    expect(verification.canResend, isFalse);
  });

  test('a failed check succeeds on retry', () async {
    final verification = create('name+failed@domain.com');
    await verification.verify();
    expect(verification.status, Status.failed);
    await verification.verify();
    expect(verification.status, Status.verified);
  });

  test('an expired link needs a new one', () async {
    final verification = create('name+expired@domain.com');
    await verification.verify();
    await verification.verify();
    expect(verification.status, Status.expired);
    verification.resend();
    expect(verification.status, Status.resent);
    await verification.verify();
    expect(verification.status, Status.verified);
    verification.dispose();
  });

  test('can be disposed while verifying', () async {
    final verification = create('name@domain.com');
    final result = verification.verify();
    verification.dispose();
    await result;
  });

  // testWidgets is used for its fake timers.
  testWidgets('allows one resend per 45 seconds', (tester) async {
    final verification = create('name@domain.com')..resend();
    expect(verification.secondsLeft, 45);
    expect(verification.canResend, isFalse);
    await tester.pump(const Duration(seconds: 44));
    expect(verification.secondsLeft, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(verification.canResend, isTrue);
    verification.dispose();
  });

  testWidgets('counts time spent outside the app', (tester) async {
    var time = DateTime(2026);
    final verification = create('name@domain.com', now: () => time)..resend();
    time = time.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(verification.canResend, isTrue);
    verification.dispose();
  });
}
