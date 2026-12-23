import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/features/auth/providers/google_auth_provider.dart';

typedef Status = GoogleAuthStatus;

// testWidgets is used for its fake timers.
void main() {
  const wait = Duration(seconds: 2);

  for (final (isSignUp, result) in [
    (false, Status.success),
    (true, Status.newUser),
  ]) {
    testWidgets('sign-up: $isSignUp ends in $result', (tester) async {
      final auth = GoogleAuthProvider(isSignUp: isSignUp);
      expect(auth.status, Status.loading);
      await tester.pump(wait);
      expect(auth.status, result);
      auth
        ..retry()
        ..cancel();
      expect(auth.status, result);
      auth.dispose();
    });
  }

  for (final result in [Status.cancelled, Status.failed]) {
    testWidgets('a mock ${result.name} attempt can be retried', (tester) async {
      final auth = GoogleAuthProvider(
        isSignUp: false,
        loginHint: 'name+${result.name}@domain.com',
      );
      await tester.pump(wait);
      expect(auth.status, result);
      auth.retry();
      expect(auth.status, Status.loading);
      await tester.pump(wait);
      expect(auth.status, Status.success);
      auth.dispose();
    });
  }

  testWidgets('a cancelled attempt does not finish later', (tester) async {
    final auth = GoogleAuthProvider(isSignUp: false)..cancel();
    await tester.pump(wait * 2);
    expect(auth.status, Status.cancelled);
    auth.dispose();
  });

  testWidgets('can be disposed while loading', (tester) async {
    GoogleAuthProvider(isSignUp: false).dispose();
    await tester.pump(wait);
  });

  test('uses the typed address only when it is valid', () {
    String email(String? hint) {
      final auth = GoogleAuthProvider(isSignUp: false, loginHint: hint);
      auth.dispose();
      return auth.email;
    }

    expect(email(' name@domain.com '), 'name@domain.com');
    expect(email(null), 'arjun.menon@gmail.com');
    expect(email('name@'), 'arjun.menon@gmail.com');
  });
}
