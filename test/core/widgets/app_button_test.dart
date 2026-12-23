import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/core/theme/app_theme.dart';
import 'package:havenkey/core/widgets/app_button.dart';

Future<void> pumpButton(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  for (final variant in AppButtonVariant.values) {
    testWidgets('${variant.name} calls onPressed when tapped', (tester) async {
      var taps = 0;
      await pumpButton(
        tester,
        AppButton(label: 'Save', variant: variant, onPressed: () => taps++),
      );
      await tester.tap(find.text('Save'));
      expect(taps, 1);
    });
  }

  testWidgets('ignores taps and shows the loading label while loading', (
    tester,
  ) async {
    var taps = 0;
    await pumpButton(
      tester,
      AppButton(
        label: 'Save',
        loadingLabel: 'Saving...',
        isLoading: true,
        onPressed: () => taps++,
      ),
    );
    await tester.tap(find.text('Saving...'), warnIfMissed: false);
    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('fills the width when expanded', (tester) async {
    await pumpButton(
      tester,
      SizedBox(
        width: 300,
        child: AppButton(label: 'Save', isExpanded: true, onPressed: () {}),
      ),
    );
    expect(tester.getSize(find.byType(FilledButton)).width, 300);
  });
}
