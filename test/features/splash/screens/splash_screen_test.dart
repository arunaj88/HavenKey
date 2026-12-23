import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/routes/app_routes.dart';
import 'package:havenkey/core/theme/app_dimensions.dart';
import 'package:havenkey/features/auth/screens/welcome_screen.dart';
import 'package:havenkey/features/splash/screens/splash_screen.dart';
import 'package:provider/provider.dart';

Future<GoRouter> launchApp(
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

  final router = createAppRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    Provider<GoRouter>.value(value: router, child: const HavenKeyApp()),
  );
  await tester.pump();
  return router;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  testWidgets('opens first, then gives way to Welcome', (tester) async {
    final router = await launchApp(tester);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);

    // Tests never report a displayed frame, so this also covers the timeout.
    await tester.pump(AppMotion.splashFrameTimeout);
    expect(find.byType(WelcomeScreen), findsNothing);
    await tester.pump(AppMotion.splashMinimum);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.welcome);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('cannot be reached by going back', (tester) async {
    final router = await launchApp(tester);
    await tester.pumpAndSettle();

    expect(router.canPop(), isFalse);
    // False means the app leaves the back button to the system, which exits.
    expect(await tester.binding.handlePopRoute(), isFalse);
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  for (final (size, textScale) in const [
    (Size(320, 568), 1.0),
    (Size(360, 640), 1.0),
    (Size(390, 884), 1.0),
    (Size(430, 932), 1.0),
    (Size(844, 390), 1.0),
    (Size(320, 568), 2.0),
    (Size(844, 390), 2.0),
  ]) {
    testWidgets('fits $size at text scale $textScale', (tester) async {
      await launchApp(tester, size: size, textScale: textScale);
      expect(tester.takeException(), isNull);
      expect(
        tester.getCenter(find.text('HavenKey')).dx,
        moreOrLessEquals(size.width / 2, epsilon: 1),
      );
      await tester.pumpAndSettle();
    });
  }

  testWidgets('announces loading and uses light status bar icons', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await launchApp(tester);
    expect(find.bySemanticsLabel('Loading HavenKey'), findsOneWidget);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);

    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
    semantics.dispose();
  });
}
