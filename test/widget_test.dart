import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:unit_converter_app/main.dart';

/// Advances past finite entrance/transition animations without hanging on
/// the continuous ambient hero backdrop animation.
Future<void> pumpAnimations(
  WidgetTester tester, {
  int totalMs = 1200,
  int stepMs = 100,
}) async {
  var elapsed = 0;
  while (elapsed < totalMs) {
    await tester.pump(Duration(milliseconds: stepMs));
    elapsed += stepMs;
  }
}

void main() {
  testWidgets('Home dashboard displays categories and navigates to converter',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UnitConverterApp());
    await pumpAnimations(tester);

    expect(find.text('UNIT CONVERTER'), findsOneWidget);
    expect(find.text('Length Converter'), findsOneWidget);
    expect(find.text('Weight Converter'), findsOneWidget);
    expect(find.text('Temperature Converter'), findsOneWidget);

    // Navigate to Temperature Converter shared screen.
    await tester.ensureVisible(find.text('Temperature Converter'));
    await tester.pump();
    await tester.tap(find.text('Temperature Converter'));
    await pumpAnimations(tester, totalMs: 700);

    expect(find.text('Temperature Converter'), findsOneWidget);
    expect(find.text('Ready to Convert'), findsOneWidget);

    // Enter -40 Celsius and convert -> -40 Fahrenheit.
    await tester.enterText(find.byType(TextField), '-40');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpAnimations(tester, totalMs: 700);

    expect(find.text('CONVERSION RESULT'), findsOneWidget);
    expect(find.text('-40'), findsWidgets);

    // Swap units and confirm conversion still succeeds.
    await Scrollable.ensureVisible(
      tester.element(find.byIcon(Icons.swap_vert_rounded)),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.swap_vert_rounded));
    await pumpAnimations(tester, totalMs: 600);
    expect(find.text('CONVERSION RESULT'), findsOneWidget);

    // Back navigation returns to Home Screen.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await pumpAnimations(tester, totalMs: 700);

    expect(find.text('UNIT CONVERTER'), findsOneWidget);
  });

  testWidgets('Converter validates empty input and resets cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UnitConverterApp());
    await pumpAnimations(tester);

    await tester.ensureVisible(find.text('Length Converter'));
    await tester.pump();
    await tester.tap(find.text('Length Converter'));
    await pumpAnimations(tester, totalMs: 700);

    // Tap Convert without entering a value -> shows meaningful error.
    await tester.ensureVisible(find.text('Convert'));
    await tester.pump();
    await tester.tap(find.text('Convert'));
    await pumpAnimations(tester, totalMs: 600);

    expect(find.text('Invalid Input'), findsOneWidget);
    expect(find.text('Please enter a value to convert.'), findsOneWidget);

    // Reset clears error and returns to Ready state.
    await tester.ensureVisible(find.text('Reset'));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await pumpAnimations(tester, totalMs: 500);

    expect(find.text('Ready to Convert'), findsOneWidget);
  });

  testWidgets('Weight converter preset converts immediately with no overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UnitConverterApp());
    await pumpAnimations(tester);

    await tester.ensureVisible(find.text('Weight Converter'));
    await tester.pump();
    await tester.tap(find.text('Weight Converter'));
    await pumpAnimations(tester, totalMs: 700);

    await tester.ensureVisible(find.text('1 kg'));
    await tester.pump();
    await tester.tap(find.text('1 kg'));
    await pumpAnimations(tester, totalMs: 500);

    expect(find.text('CONVERSION RESULT'), findsOneWidget);
    expect(find.textContaining('2.204623'), findsWidgets);
  });

  testWidgets('Home and Converter render cleanly on desktop viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UnitConverterApp());
    await pumpAnimations(tester);

    expect(find.text('UNIT CONVERTER'), findsOneWidget);
    expect(find.text('Suite Overview'), findsOneWidget);

    await tester.tap(find.text('Length Converter'));
    await pumpAnimations(tester, totalMs: 700);

    expect(find.text('Length Converter'), findsOneWidget);
    expect(find.text('Available Length Units'), findsOneWidget);
  });
}
