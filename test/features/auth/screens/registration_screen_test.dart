import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/routes/app_routes.dart';
import 'package:havenkey/core/utils/validators.dart';
import 'package:havenkey/core/widgets/app_select_field.dart';
import 'package:provider/provider.dart';

Future<GoRouter> openRegistration(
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

  final router = createAppRouter()..go(AppRoutes.registration);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    Provider<GoRouter>.value(value: router, child: const HavenKeyApp()),
  );
  await tester.pumpAndSettle();
  return router;
}

Finder get nameField => find.byType(TextField).at(0);
Finder get emailField => find.byType(TextField).at(1);
Finder get passwordField => find.byType(TextField).at(2);
Finder get confirmField => find.byType(TextField).at(3);
Finder get countryField => find.descendant(
  of: find.byType(AppSelectField),
  matching: find.byType(InkWell),
);
Finder get searchField => find.widgetWithText(TextField, 'Country name');

bool hasFocus(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).focusNode!.hasFocus;
bool isAgreed(WidgetTester tester) =>
    tester.widget<Checkbox>(find.byType(Checkbox)).value!;

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
}

Future<void> submit(WidgetTester tester) async {
  await tapVisible(tester, find.text('Create Account'));
  await tester.pumpAndSettle();
}

Future<void> chooseCountry(WidgetTester tester, String name) async {
  await tapVisible(tester, countryField);
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> fillIn(WidgetTester tester) async {
  await tester.enterText(nameField, 'Test Owner');
  await tester.enterText(emailField, 'name@domain.com');
  await tester.enterText(passwordField, 'kerala2026');
  await tester.enterText(confirmField, 'kerala2026');
  await chooseCountry(tester, 'Qatar');
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  testWidgets('empty form shows every error and focuses the name', (
    tester,
  ) async {
    await openRegistration(tester);
    await submit(tester);

    for (final message in [
      'Enter your full name.',
      'Enter your email address.',
      'Create a password.',
      'Re-enter your password.',
      'Select your country of residence.',
      'Agree to the Terms of Service and Privacy Policy to continue.',
    ]) {
      expect(find.text(message), findsOneWidget, reason: message);
    }
    expect(hasFocus(tester, nameField), isTrue);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('errors clear as each field becomes valid', (tester) async {
    await openRegistration(tester);
    await tester.enterText(emailField, 'name@domain');
    await tester.enterText(passwordField, 'short');
    await tester.enterText(confirmField, 'different');
    await submit(tester);
    expect(find.textContaining('valid email'), findsOneWidget);
    expect(find.text(Validators.newPasswordRule), findsOneWidget);
    expect(find.text('The passwords do not match.'), findsOneWidget);

    await fillIn(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('valid email'), findsNothing);
    expect(find.text('The passwords do not match.'), findsNothing);
    expect(find.textContaining('Select your country'), findsNothing);
    expect(find.textContaining('to continue.'), findsNothing);
  });

  testWidgets('valid form loads, then opens Email Verification', (
    tester,
  ) async {
    final router = await openRegistration(tester);
    await fillIn(tester);
    await tester.enterText(emailField, ' name@domain.com ');
    await tapVisible(tester, find.text('Create Account'));
    await tester.pump();
    expect(find.text('Creating account...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.emailVerification);
    expect(find.text('na***@domain.com'), findsOneWidget);

    await tester.tap(find.text('Change Email Address'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.registration);
    expect(find.text('Test Owner'), findsOneWidget);
    expect(find.text('Qatar'), findsOneWidget);

    // A corrected address is the one verified next.
    await tester.enterText(emailField, 'other@example.com');
    await tapVisible(tester, find.text('Create Account'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('oth***@example.com'), findsOneWidget);
  });

  testWidgets('leaving while creating the account is safe', (tester) async {
    final router = await openRegistration(tester);
    await fillIn(tester);
    await tapVisible(tester, find.text('Create Account'));
    await tester.pump();
    router.go(AppRoutes.welcome);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(router.state.uri.path, AppRoutes.welcome);
  });

  testWidgets('keyboard moves through the text fields in order', (
    tester,
  ) async {
    await openRegistration(tester);
    await tester.tap(nameField);
    for (final next in [emailField, passwordField, confirmField]) {
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(hasFocus(tester, next), isTrue);
    }
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(hasFocus(tester, confirmField), isFalse);
  });

  testWidgets('each password is shown and hidden separately', (tester) async {
    await openRegistration(tester);
    bool isObscured(Finder field) =>
        tester.widget<TextField>(field).obscureText;

    await tester.tap(find.byTooltip('Show password').first);
    await tester.pump();
    expect(isObscured(passwordField), isFalse);
    expect(isObscured(confirmField), isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.tap(find.byTooltip('Hide password').first);
    await tester.pump();
    expect(isObscured(passwordField), isTrue);
    expect(isObscured(confirmField), isFalse);
  });

  group('country list', () {
    testWidgets('selects a country and marks it when reopened', (tester) async {
      await openRegistration(tester);
      expect(find.text('Select your country'), findsOneWidget);
      await chooseCountry(tester, 'Oman');
      expect(find.text('Select your country'), findsNothing);
      expect(find.text('Oman'), findsOneWidget);

      await tester.tap(countryField);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Oman'), findsOneWidget);
    });

    for (final (query, name) in const [
      ('bahr', 'Bahrain'),
      ('kuw', 'Kuwait'),
      ('uae', 'United Arab Emirates'),
      ('no such place', 'Other'),
    ]) {
      testWidgets('searching "$query" offers $name', (tester) async {
        await openRegistration(tester);
        await tester.tap(countryField);
        await tester.pumpAndSettle();
        await tester.enterText(searchField, query);
        await tester.pumpAndSettle();
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        expect(searchField, findsNothing);
        expect(find.text(name), findsOneWidget);
      });
    }

    testWidgets('scrolls to Other at the end', (tester) async {
      await openRegistration(tester);
      await tester.tap(countryField);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Other'),
        1000,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      expect(find.text('Other'), findsOneWidget);
    });

    testWidgets('works on a small phone with large text and the keyboard', (
      tester,
    ) async {
      await openRegistration(tester, size: const Size(320, 568), textScale: 2);
      await tapVisible(tester, countryField);
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.enterText(searchField, 'qatar');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text('Qatar'));
      await tester.pumpAndSettle();
      expect(searchField, findsNothing);
    });
  });

  testWidgets('a missing country is scrolled into view', (tester) async {
    await openRegistration(tester, size: const Size(360, 640));
    await tester.enterText(nameField, 'Test Owner');
    await tester.enterText(emailField, 'name@domain.com');
    await tester.enterText(passwordField, 'kerala2026');
    await tester.enterText(confirmField, 'kerala2026');
    await submit(tester);
    expect(countryField.hitTestable(), findsOneWidget);
    expect(tester.widget<InkWell>(countryField).focusNode!.hasFocus, isTrue);
  });

  testWidgets('consent toggles from its box and text, but not its links', (
    tester,
  ) async {
    await openRegistration(tester);
    final text = find.textContaining('I agree to the', findRichText: true);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(isAgreed(tester), isTrue);
    await tester.tapAt(tester.getTopLeft(text) + const Offset(10, 9));
    await tester.pump();
    expect(isAgreed(tester), isFalse);

    for (final (link, message) in const [
      ('Terms of Service', 'The Terms of Service are not available yet.'),
      ('Privacy Policy', 'The Privacy Policy is not available yet.'),
    ]) {
      await tester.tapOnText(find.textRange.ofSubstring(link));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(isAgreed(tester), isFalse);
    }
  });

  testWidgets('Google opens its flow, and leaving it keeps the form', (
    tester,
  ) async {
    final router = await openRegistration(tester);
    await tester.enterText(emailField, 'typed@domain.com');
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(router.state.uri.path, AppRoutes.registrationGoogle);
    expect(find.text('Connecting to Google...'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    // The first cancels, the second leaves.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sign-In Cancelled'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.registration);
    final field = tester.widget<TextField>(emailField);
    expect(find.widgetWithText(TextField, 'typed@domain.com'), findsOneWidget);
    expect(field.focusNode!.hasFocus, isFalse);
  });

  testWidgets('Sign In opens Login, and back returns to Welcome', (
    tester,
  ) async {
    final router = await openRegistration(tester);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.welcome);
  });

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
      await openRegistration(tester, size: size, textScale: textScale);
      await submit(tester);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Sign In').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('fields and button stay reachable above the keyboard', (
    tester,
  ) async {
    const keyboardTop = 640.0 - 280;
    await openRegistration(tester, size: const Size(360, 640));
    await tapVisible(tester, confirmField);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getBottomLeft(confirmField).dy,
      lessThanOrEqualTo(keyboardTop),
    );

    await tester.ensureVisible(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account').hitTestable(), findsOneWidget);
  });

  testWidgets('meets touch target and label guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await openRegistration(tester);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.getSemantics(countryField),
      containsSemantics(
        label: 'Country of Residence',
        value: 'Select your country',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}
