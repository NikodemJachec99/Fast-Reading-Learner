import 'package:fast_reading_learner/src/app.dart';
import 'package:fast_reading_learner/src/core/storage/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const FastReadingApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> restartApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await preferences.reload();
    await startApp(tester);
  }

  Future<void> continueIntro(WidgetTester tester) async {
    final button = find.widgetWithText(FilledButton, 'Continue');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('finishes all three steps without a name', (tester) async {
    await startApp(tester);
    expect(find.text('Hi, I’m Piko.\nLet’s read better.'), findsOneWidget);

    await continueIntro(tester);
    expect(find.text('Exercise → Text → Test'), findsOneWidget);

    await continueIntro(tester);
    expect(find.text('Nice to meet you!'), findsOneWidget);

    await continueIntro(tester);
    expect(find.text('Train your reading speed'), findsOneWidget);

    await restartApp(tester);
    expect(find.text('Train your reading speed'), findsOneWidget);
  });

  testWidgets('keeps the name when going back and saves it on finish', (
    tester,
  ) async {
    await startApp(tester);
    await continueIntro(tester);
    await continueIntro(tester);

    await tester.enterText(find.byType(TextField), '  Ala  ');
    final back = find.byIcon(Icons.chevron_left);
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Three simple steps.'), findsOneWidget);

    await continueIntro(tester);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '  Ala  ');

    await continueIntro(tester);
    await preferences.reload();
    expect(preferences.getString('intro.completedFirstName'), 'Ala');
  });

  testWidgets('skipping the intro takes effect after a restart', (
    tester,
  ) async {
    await startApp(tester);
    await continueIntro(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Train your reading speed'), findsOneWidget);

    await restartApp(tester);
    expect(find.text('Train your reading speed'), findsOneWidget);
  });
}
