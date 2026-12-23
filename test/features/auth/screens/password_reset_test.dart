import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/routes/app_routes.dart';
import 'package:provider/provider.dart';

const email = 'name@domain.com';
const sizes = [
  (Size(320, 568), 1.0),
  (Size(360, 640), 1.0),
  (Size(390, 884), 1.0),
  (Size(430, 932), 1.0),
  (Size(844, 390), 1.0),
  (Size(320, 568), 2.0),
  (Size(390, 884), 2.0),
];

Future<GoRouter> open(
  WidgetTester tester,
  String path, {
  Object? extra,
  Size size = const Size(390, 884),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final router = createAppRouter()..go(path, extra: extra);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    Provider<GoRouter>.value(value: router, child: const HavenKeyApp()),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> tapVisible(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pump();
}

Future<void> send(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), email);
  await tapVisible(tester, 'Send Reset Link');
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

OutlinedButton resendButton(WidgetTester tester) =>
    tester.widget(find.widgetWithText(OutlinedButton, 'Resend Email'));

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  group('Forgot Password', () {
    for (final value in ['', 'name@domain']) {
      testWidgets('rejects "$value", then recovers', (tester) async {
        final router = await open(tester, AppRoutes.forgotPassword);
        await tester.enterText(find.byType(TextField), value);
        await tapVisible(tester, 'Send Reset Link');
        await tester.pumpAndSettle();
        final inline = find.text('Enter a valid registered email address.');
        final alert = find.textContaining('Please enter a valid email');
        expect(inline, findsOneWidget);
        expect(alert, findsOneWidget);
        expect(router.state.uri.path, AppRoutes.forgotPassword);
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.focusNode!.hasFocus, isTrue);

        await tester.enterText(find.byType(TextField), email);
        await tester.pumpAndSettle();
        expect(inline, findsNothing);
        expect(alert, findsNothing);
      });
    }

    testWidgets('loads, then opens Check Your Email with the address', (
      tester,
    ) async {
      final router = await open(tester, AppRoutes.forgotPassword);
      await tester.enterText(find.byType(TextField), ' $email ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Sending...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.checkEmail);
      expect(router.state.uri.toString(), isNot(contains(email)));
      expect(find.text('Check Your Email'), findsOneWidget);
      expect(find.text(email), findsOneWidget);
    });

    testWidgets('confirms the sent link after going back', (tester) async {
      final router = await open(tester, AppRoutes.forgotPassword);
      await send(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.forgotPassword);
      expect(find.textContaining('Reset link sent to $email'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'other@domain.com');
      await tester.pumpAndSettle();
      expect(find.textContaining('Reset link sent'), findsNothing);
    });

    testWidgets('leaving while sending does not navigate later', (
      tester,
    ) async {
      final router = await open(tester, AppRoutes.forgotPassword);
      await tester.enterText(find.byType(TextField), email);
      await tapVisible(tester, 'Send Reset Link');
      await tester.tap(find.text('Back to Login'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(router.state.uri.path, AppRoutes.login);
    });

    for (final (size, textScale) in sizes) {
      testWidgets('fits $size at text scale $textScale, with errors', (
        tester,
      ) async {
        await open(
          tester,
          AppRoutes.forgotPassword,
          size: size,
          textScale: textScale,
        );
        await tapVisible(tester, 'Send Reset Link');
        await tester.pumpAndSettle();
        await tapVisible(tester, 'Back to Login');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Welcome Back'), findsOneWidget);
      });
    }

    testWidgets('field and button stay reachable above the keyboard', (
      tester,
    ) async {
      await open(tester, AppRoutes.forgotPassword, size: const Size(360, 640));
      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.byType(TextField)).dy,
        lessThanOrEqualTo(360),
      );
      await tester.ensureVisible(find.text('Send Reset Link'));
      await tester.pumpAndSettle();
      expect(find.text('Send Reset Link').hitTestable(), findsOneWidget);
    });
  });

  group('Check Your Email', () {
    testWidgets('resend unlocks after 45 seconds, confirms and restarts', (
      tester,
    ) async {
      await open(tester, AppRoutes.checkEmail, extra: email);
      expect(resendButton(tester).onPressed, isNull);
      expect(find.textContaining('resend the email in'), findsOneWidget);

      await tester.pump(const Duration(seconds: 45));
      expect(resendButton(tester).onPressed, isNotNull);
      expect(find.textContaining('request a new email now'), findsOneWidget);

      await tester.tap(find.text('Resend Email'));
      await tester.pump();
      expect(
        find.text('A new password reset link has been sent to your email.'),
        findsOneWidget,
      );
      expect(find.textContaining('in 45s'), findsOneWidget);
      expect(resendButton(tester).onPressed, isNull);
    });

    testWidgets('Back to Login leaves the reset flow behind', (tester) async {
      final router = await open(tester, AppRoutes.forgotPassword);
      await send(tester);
      await tester.tap(find.text('Back to Login'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.login);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.welcome);
    });

    testWidgets('opened without an address, shows Forgot Password', (
      tester,
    ) async {
      final router = await open(tester, AppRoutes.checkEmail);
      expect(router.state.uri.path, AppRoutes.forgotPassword);
    });

    for (final (size, textScale) in sizes) {
      testWidgets('fits $size at text scale $textScale, with a long address', (
        tester,
      ) async {
        await open(
          tester,
          AppRoutes.checkEmail,
          extra: 'a.very.long.address.for.testing@subdomain.example.com',
          size: size,
          textScale: textScale,
        );
        await tester.pump(const Duration(seconds: 45));
        await tapVisible(tester, 'Resend Email');
        expect(tester.takeException(), isNull);
        await tapVisible(tester, 'Back to Login');
        await tester.pumpAndSettle();
        expect(find.text('Welcome Back'), findsOneWidget);
      });
    }
  });

  testWidgets('both screens meet touch target and label guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, AppRoutes.forgotPassword);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.getSize(find.widgetWithText(TextButton, 'Back to Login')).height,
      greaterThanOrEqualTo(48),
    );
    await send(tester);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
