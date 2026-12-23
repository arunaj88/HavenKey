import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/constants/app_assets.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/routes/app_routes.dart';
import 'package:havenkey/core/theme/app_colors.dart';
import 'package:provider/provider.dart';

Future<GoRouter> pumpWelcome(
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
  await tester.pumpAndSettle();
  return router;
}

void main() {
  // The default test font is much wider than Inter, which would make the
  // layout checks below meaningless.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  for (final (label, path, title) in const [
    ('Get Started', AppRoutes.registration, 'Create Your Account'),
    ('Sign In', AppRoutes.login, 'Welcome Back'),
  ]) {
    testWidgets('$label opens $path and back returns to Welcome', (
      tester,
    ) async {
      final router = await pumpWelcome(tester);

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, path);
      expect(find.text(title), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.welcome);
      expect(find.text(label), findsOneWidget);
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
    testWidgets('fits $size at text scale $textScale', (tester) async {
      await pumpWelcome(tester, size: size, textScale: textScale);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Sign In').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('both actions are visible without scrolling on a small phone', (
    tester,
  ) async {
    await pumpWelcome(tester, size: const Size(360, 616));
    expect(tester.getBottomLeft(find.text('Sign In')).dy, lessThan(616));
  });

  testWidgets('status bar is transparent on Welcome and app bar screens', (
    tester,
  ) async {
    await pumpWelcome(tester);
    expect(SystemChrome.latestStyle?.statusBarColor, Colors.transparent);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarColor, Colors.transparent);
  });

  testWidgets('meets accessibility guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpWelcome(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  // Compares the colours themselves: Flutter's textContrastGuideline samples
  // pixels, and misreads the soft edges of thin text as its colour.
  testWidgets('text on white has at least 4.5:1 contrast', (tester) async {
    await pumpWelcome(tester);
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      final color = text.text.style!.color!;
      if (color == AppColors.onPrimary) continue; // The navy button's label.
      final ratio =
          (AppColors.surface.computeLuminance() + 0.05) /
          (color.computeLuminance() + 0.05);
      expect(ratio, greaterThanOrEqualTo(4.5), reason: text.text.toPlainText());
    }
  });

  testWidgets(
    'the photo is described to screen readers',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWelcome(tester);
      expect(find.bySemanticsLabel(RegExp('^Kerala villa')), findsOneWidget);
      semantics.dispose();
    },
    // Runs by itself once the photo has been added to the project.
    skip: !File(AppAssets.keralaVilla).existsSync(),
  );
}
