import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:havenkey/app.dart';
import 'package:havenkey/core/routes/app_router.dart';
import 'package:havenkey/core/theme/app_colors.dart';
import 'package:provider/provider.dart';

void main() {
  for (final size in const [Size(360, 740), Size(1280, 1024)]) {
    testWidgets('starts with the HavenKey theme at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        Provider<GoRouter>(
          create: (_) => createAppRouter(),
          dispose: (_, router) => router.dispose(),
          child: const HavenKeyApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(Scaffold));
      expect(Theme.of(context).colorScheme.primary, AppColors.primary);
    });
  }
}
