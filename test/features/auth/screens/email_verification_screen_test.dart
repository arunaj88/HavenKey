import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/routes/app_routes.dart';
import 'package:provider/provider.dart';

Future<GoRouter> openVerification(
  WidgetTester tester, {
  String? email = 'arjun.menon@gmail.com',
  Size size = const Size(390, 884),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final router = createAppRouter()
    ..go(AppRoutes.emailVerification, extra: email);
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

Future<void> verify(
  WidgetTester tester, [
  String label = "I've Verified My Email",
]) async {
  await tapVisible(tester, label);
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  testWidgets('shows the design, with the address masked', (tester) async {
    final router = await openVerification(tester);
    expect(find.text('Verify Your Email'), findsOneWidget);
    expect(find.text('arjun.m***@gmail.com'), findsOneWidget);
    expect(find.text('Resend Verification Email'), findsOneWidget);
    expect(find.text('Preview state:'), findsNothing);
    expect(router.state.uri.toString(), isNot(contains('arjun')));
  });

  testWidgets('loads, verifies, then continues to Login', (tester) async {
    final router = await openVerification(tester);
    await tester.tap(find.text("I've Verified My Email"));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Email successfully verified'), findsOneWidget);
    expect(find.textContaining('Resend'), findsNothing);
    await tester.tap(find.text('Continue to HavenKey'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
  });

  testWidgets('a failed check can be retried', (tester) async {
    await openVerification(tester, email: 'name+failed@domain.com');
    await verify(tester);
    expect(find.text('Verification failed'), findsOneWidget);
    await verify(tester, 'Retry Verification');
    expect(find.text('Verification failed'), findsNothing);
    expect(find.text('Email successfully verified'), findsOneWidget);
  });

  testWidgets('an expired link asks for a new one', (tester) async {
    await openVerification(tester, email: 'name+expired@domain.com');
    await verify(tester);
    expect(find.text('Verification link expired'), findsOneWidget);
    await tapVisible(tester, 'Resend Verification Email');
    expect(find.text('Verification link expired'), findsNothing);
    expect(find.text('Verification email resent'), findsOneWidget);
  });

  testWidgets('resend confirms, then unlocks after 45 seconds', (tester) async {
    await openVerification(tester);
    await tapVisible(tester, 'Resend Verification Email');
    expect(
      find.text('A fresh verification link was sent to arjun.m***@gmail.com.'),
      findsOneWidget,
    );
    final locked = find.widgetWithText(
      OutlinedButton,
      'Resend Verification Email (45s)',
    );
    expect(tester.widget<OutlinedButton>(locked).onPressed, isNull);
    expect(find.text('You can request another link in 45s.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 45));
    expect(find.text('Resend Verification Email'), findsOneWidget);
    expect(find.textContaining('request another link'), findsNothing);
  });

  testWidgets('Change Email Address keeps what was entered in Registration', (
    tester,
  ) async {
    final router = await openVerification(tester);
    router.go(AppRoutes.registration);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Arjun Menon');
    router.go(AppRoutes.emailVerification, extra: 'arjun.menon@gmail.com');
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Change Email Address');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.registration);
    expect(find.text('Arjun Menon'), findsOneWidget);
  });

  testWidgets('system back returns to Registration, also while checking', (
    tester,
  ) async {
    final router = await openVerification(tester);
    await tester.tap(find.text("I've Verified My Email"));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(router.state.uri.path, AppRoutes.registration);
  });

  testWidgets('opened without an address, shows Registration', (tester) async {
    final router = await openVerification(tester, email: null);
    expect(router.state.uri.path, AppRoutes.registration);
  });

  for (final (size, textScale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 640), 1.0),
    (const Size(430, 932), 1.0),
    (const Size(844, 390), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(390, 884), 2.0),
  ]) {
    testWidgets('fits $size at text scale $textScale in every state', (
      tester,
    ) async {
      await openVerification(
        tester,
        email: 'a.very.long.address.for.testing+failed@subdomain.example.com',
        size: size,
        textScale: textScale,
      );
      await verify(tester);
      await tapVisible(tester, 'Resend Verification Email');
      expect(tester.takeException(), isNull);
      await verify(tester);
      expect(tester.takeException(), isNull);
      await tapVisible(tester, 'Continue to HavenKey');
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);
    });
  }

  testWidgets('meets touch target and label guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await openVerification(tester);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
