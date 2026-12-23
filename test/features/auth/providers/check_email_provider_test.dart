import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/features/auth/providers/check_email_provider.dart';

void main() {
  // testWidgets is used for its fake timers.
  testWidgets('counts down, then allows one resend per countdown', (
    tester,
  ) async {
    final resend = CheckEmailProvider();
    expect(resend.secondsLeft, 45);
    resend.resend();
    expect(resend.hasResent, isFalse);

    await tester.pump(const Duration(seconds: 44));
    expect(resend.secondsLeft, 1);
    expect(resend.canResend, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(resend.canResend, isTrue);

    resend.resend();
    expect(resend.hasResent, isTrue);
    expect(resend.secondsLeft, 45);
    resend.dispose();
  });

  testWidgets('counts time spent outside the app', (tester) async {
    var time = DateTime(2026);
    final resend = CheckEmailProvider(now: () => time);
    time = time.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(resend.canResend, isTrue);
    resend.dispose();
  });
}
