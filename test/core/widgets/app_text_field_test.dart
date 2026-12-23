import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/core/theme/app_theme.dart';
import 'package:havenkey/core/theme/focus_ring_input_border.dart';
import 'package:havenkey/core/widgets/app_text_field.dart';

Future<void> pumpField(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('password visibility can be toggled', (tester) async {
    await pumpField(
      tester,
      const AppTextField(label: 'Password', isPassword: true),
    );
    bool isObscured() =>
        tester.widget<TextField>(find.byType(TextField)).obscureText;

    expect(isObscured(), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(isObscured(), isFalse);
  });

  testWidgets('validates and resets with its form', (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpField(
      tester,
      Form(
        key: formKey,
        child: AppTextField(
          label: 'Full name',
          validator: (value) => value!.isEmpty ? 'Enter your name.' : null,
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Arjun');
    expect(formKey.currentState!.validate(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Enter your name.'), findsNothing);

    formKey.currentState!.reset();
    await tester.pump();
    expect(find.text('Arjun'), findsNothing);
  });

  testWidgets('errorText takes priority over successText', (tester) async {
    await pumpField(
      tester,
      const AppTextField(label: 'Email', errorText: 'Bad', successText: 'Good'),
    );
    expect(find.text('Bad'), findsOneWidget);
    expect(find.text('Good'), findsNothing);
  });

  for (final isEnabled in [true, false]) {
    testWidgets('outline is 44 px high when enabled is $isEnabled', (
      tester,
    ) async {
      await pumpField(tester, AppTextField(label: 'Email', enabled: isEnabled));
      final outline = find.descendant(
        of: find.byType(InputDecorator),
        matching: find.byType(CustomPaint),
      );
      expect(tester.getSize(outline.first).height, 44);
    });
  }

  testWidgets('input is 44 px high and exposes its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpField(tester, const AppTextField(label: 'Email'));
    expect(tester.getSize(find.byType(TextField)).height, 44);
    expect(find.bySemanticsLabel('Email'), findsOneWidget);
    semantics.dispose();
  });

  test('focus ring survives the border animation', () {
    final border = ShapeBorder.lerp(
      AppTheme.inputBorder(Colors.grey),
      AppTheme.focusedInputBorder(Colors.blue),
      1,
    );
    expect(border, isA<FocusRingInputBorder>());
  });
}
