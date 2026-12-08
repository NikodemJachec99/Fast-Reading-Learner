import 'package:fast_reading_learner/src/app.dart';
import 'package:fast_reading_learner/src/core/storage/shared_preferences_provider.dart';
import 'package:fast_reading_learner/src/features/intro/intro_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    await IntroRepository(preferences).complete(firstName: '');
  });

  Widget app() {
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const FastReadingApp(),
    );
  }

  testWidgets('app starts on the home screen', (tester) async {
    await tester.pumpWidget(app());

    expect(find.text(FastReadingApp.title), findsOneWidget);
    expect(find.text('Train your reading speed'), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
  });

  testWidgets('Exercises opens from home', (tester) async {
    await tester.pumpWidget(app());

    await tester.tap(find.widgetWithText(FilledButton, 'Exercises'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Exercises'), findsOneWidget);
    await tester.tap(find.text('Read & Check'));
    await tester.pumpAndSettle();
    expect(find.text('Rounds are coming soon.'), findsOneWidget);
  });
}
