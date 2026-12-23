import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/routes/app_routes.dart';
import 'package:provider/provider.dart';

/// Stops at the loading state, which never settles.
Future<GoRouter> openGoogle(
  WidgetTester tester, {
  String path = AppRoutes.loginGoogle,
  String? email,
  Size size = const Size(390, 884),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final router = createAppRouter()..go(path, extra: email);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    Provider<GoRouter>.value(value: router, child: const HavenKeyApp()),
  );
  await tester.pump(const Duration(milliseconds: 500));
  return router;
}

Future<void> finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pump();
  await tester.tap(find.text(label));
  await tester.pump();
}

const states = [
  (
    AppRoutes.loginGoogle,
    'name+cancelled@domain.com',
    'Sign-In Cancelled',
    'No changes were made to your HavenKey account.',
    ['Retry Google Sign-In', 'Sign in with Email'],
  ),
  (
    AppRoutes.loginGoogle,
    'name+failed@domain.com',
    'Authentication Failed',
    'Please try again or choose an alternative login method.',
    ['Try Again', 'Use Email & Password'],
  ),
  (
    AppRoutes.loginGoogle,
    null,
    'Google Sign-In Successful',
    'Signed in as arjun.menon@gmail.com.',
    ['Continue to Dashboard'],
  ),
  (
    AppRoutes.registrationGoogle,
    'a.long.address.for.testing@subdomain.example.com',
    'Welcome to HavenKey',
    'Connected as a.long.address.for.testing@subdomain.example.com '
        '(New Account).',
    ['Continue to Basic Profile Setup'],
  ),
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  testWidgets('loading shows a spinner and no buttons', (tester) async {
    await openGoogle(tester);
    expect(find.text('Connecting to Google...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySubtype<ButtonStyleButton>(), findsNothing);
    expect(find.textContaining('Preview'), findsNothing);
  });

  for (final (path, email, title, alert, buttons) in states) {
    testWidgets('"$title" has its message, and its last button opens Login', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final router = await openGoogle(tester, path: path, email: email);
      await finish(tester);
      expect(find.text(title), findsOneWidget);
      expect(find.text(alert), findsOneWidget);
      expect(
        find.bySubtype<ButtonStyleButton>(),
        findsNWidgets(buttons.length),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();

      await tapVisible(tester, buttons.last);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.login);
      expect(find.text('Welcome Back'), findsOneWidget);
    });

    for (final (size, textScale) in [
      (const Size(320, 568), 1.0),
      (const Size(430, 932), 1.0),
      (const Size(844, 390), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('"$title" fits $size at text scale $textScale', (
        tester,
      ) async {
        await openGoogle(
          tester,
          path: path,
          email: email,
          size: size,
          textScale: textScale,
        );
        await finish(tester);
        await tester.ensureVisible(find.text(buttons.last));
        await tester.pumpAndSettle();
        expect(find.text(buttons.last).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    if (buttons.length > 1) {
      testWidgets('"${buttons.first}" connects again and succeeds', (
        tester,
      ) async {
        await openGoogle(tester, path: path, email: email);
        await finish(tester);
        await tapVisible(tester, buttons.first);
        expect(find.text('Connecting to Google...'), findsOneWidget);
        await finish(tester);
        expect(find.text('Google Sign-In Successful'), findsOneWidget);
      });
    }
  }
}
