import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/routes/app_routes.dart';
import 'package:provider/provider.dart';

Future<GoRouter> openLogin(
  WidgetTester tester, {
  Size size = const Size(390, 884),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final router = createAppRouter()..go(AppRoutes.login);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    Provider<GoRouter>.value(value: router, child: const HavenKeyApp()),
  );
  await tester.pumpAndSettle();
  return router;
}

Finder get emailField => find.byType(TextField).first;
Finder get passwordField => find.byType(TextField).last;
bool hasFocus(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).focusNode!.hasFocus;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  testWidgets('empty form shows both errors and focuses the email', (
    tester,
  ) async {
    await openLogin(tester);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(hasFocus(tester, emailField), isTrue);
  });

  testWidgets('email error clears as soon as the address is valid', (
    tester,
  ) async {
    await openLogin(tester);
    await tester.enterText(emailField, 'name@domain');
    await tester.enterText(passwordField, 'secret');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.textContaining('valid email'), findsOneWidget);

    await tester.enterText(emailField, 'name@domain.com');
    await tester.pumpAndSettle();
    expect(find.textContaining('valid email'), findsNothing);
  });

  testWidgets('keyboard moves to the password, submits, loads and succeeds', (
    tester,
  ) async {
    await openLogin(tester);
    await tester.enterText(emailField, 'name@domain.com');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(hasFocus(tester, passwordField), isTrue);

    await tester.enterText(passwordField, 'secret');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Signing in...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Demo sign-in successful'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('leaving while signing in is safe', (tester) async {
    final router = await openLogin(tester);
    await tester.enterText(emailField, 'name@domain.com');
    await tester.enterText(passwordField, 'secret');
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    router.go(AppRoutes.welcome);
    await tester.pumpAndSettle(); // Login closes before sign-in finishes.
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('password can be shown and hidden', (tester) async {
    await openLogin(tester);
    bool isObscured() => tester.widget<TextField>(passwordField).obscureText;

    expect(isObscured(), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(isObscured(), isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(isObscured(), isTrue);
  });

  testWidgets('remember me toggles from its label and its box', (tester) async {
    await openLogin(tester);
    bool isChecked() => tester.widget<Checkbox>(find.byType(Checkbox)).value!;

    expect(isChecked(), isFalse);
    await tester.tap(find.text('Remember me'));
    await tester.pump();
    expect(isChecked(), isTrue);
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(isChecked(), isFalse);
  });

  testWidgets('Google opens its flow, and leaving it keeps the form', (
    tester,
  ) async {
    final router = await openLogin(tester);
    await tester.enterText(emailField, 'typed@domain.com');
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(router.state.uri.path, AppRoutes.loginGoogle);
    expect(find.text('Connecting to Google...'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    // The first cancels, the second leaves.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sign-In Cancelled'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    final field = tester.widget<TextField>(emailField);
    expect(find.widgetWithText(TextField, 'typed@domain.com'), findsOneWidget);
    expect(field.focusNode!.hasFocus, isFalse);
  });

  for (final (label, path, back) in const [
    ('Forgot Password?', AppRoutes.forgotPassword, AppRoutes.login),
    ('Create Account', AppRoutes.registration, AppRoutes.welcome),
  ]) {
    testWidgets('$label opens $path and back returns to $back', (tester) async {
      final router = await openLogin(tester);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, path);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, back);
    });
  }

  for (final (size, textScale) in const [
    (Size(320, 568), 1.0),
    (Size(360, 640), 1.0),
    (Size(390, 884), 1.0),
    (Size(430, 932), 1.0),
    (Size(844, 390), 1.0),
    (Size(320, 568), 2.0),
    (Size(390, 884), 2.0),
  ]) {
    testWidgets('fits $size at text scale $textScale, with errors', (
      tester,
    ) async {
      await openLogin(tester, size: size, textScale: textScale);
      await tester.ensureVisible(find.text('Sign In'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(find.text('Create Account').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('fields and button stay reachable above the keyboard', (
    tester,
  ) async {
    const keyboardTop = 640.0 - 280;
    await openLogin(tester, size: const Size(360, 640));
    await tester.tap(passwordField);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getBottomLeft(passwordField).dy,
      lessThanOrEqualTo(keyboardTop),
    );

    await tester.ensureVisible(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In').hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Sign In')).dy,
      lessThanOrEqualTo(keyboardTop),
    );
  });

  testWidgets('meets touch target and label guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await openLogin(tester);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    for (final target in [
      find.byType(FilledButton),
      find.byType(OutlinedButton),
      find.widgetWithText(TextButton, 'Forgot Password?'),
      find.widgetWithText(TextButton, 'Create Account'),
      find.widgetWithText(InkWell, 'Remember me'),
    ]) {
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
    }
    semantics.dispose();
  });
}
