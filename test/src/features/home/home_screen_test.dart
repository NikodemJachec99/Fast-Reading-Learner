import 'package:fast_reading_learner/src/app.dart';
import 'package:fast_reading_learner/src/core/storage/shared_preferences_provider.dart';
import 'package:fast_reading_learner/src/features/exercises/exercise.dart';
import 'package:fast_reading_learner/src/features/home/home_screen.dart';
import 'package:fast_reading_learner/src/features/today/today_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _preferences([
  Map<String, Object> initial = const {},
]) {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

void main() {
  testWidgets('opens Today with no name or history on first launch', (
    tester,
  ) async {
    final preferences = await _preferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const FastReadingApp(),
      ),
    );

    expect(find.text('Hi!'), findsOneWidget);
    expect(find.text('0 days'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('Read & Check'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    expect(find.text('Rounds are coming soon.'), findsOneWidget);
  });

  testWidgets('saves the name and opens Exercises from All', (tester) async {
    final preferences = await _preferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const FastReadingApp(),
      ),
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '  Ola  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Ola.'), findsOneWidget);
    expect(preferences.getString('settings.name'), 'Ola');
    await tester.ensureVisible(find.widgetWithText(TextButton, 'All'));
    await tester.tap(find.widgetWithText(TextButton, 'All'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Exercises'), findsOneWidget);
  });

  testWidgets(
    'shows plan details and sends exercise selections to the round flow',
    (tester) async {
      final preferences = await _preferences({'settings.name': 'Ola'});
      final selected = <Exercise>[];
      final data = TodayData(
        sessions: [
          TodaySession(
            exercise: Exercise.readAndCheck,
            finishedAt: DateTime.now(),
            wpm: 220,
            correctAnswers: 2,
            questionCount: 3,
          ),
        ],
        levels: const {Exercise.phraseWave: ExerciseLevel.two},
        texts: const {
          (Exercise.phraseWave, ExerciseLevel.two): TodayText(
            title: 'The New Library',
            wordCount: 180,
            questionCount: 3,
          ),
        },
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            todayDataProvider.overrideWithValue(data),
          ],
          child: MaterialApp(home: HomeScreen(onStartSession: selected.add)),
        ),
      );

      expect(find.text('Hi, Ola.'), findsOneWidget);
      expect(find.text('1 day'), findsOneWidget);
      expect(find.text('Phrase Wave'), findsOneWidget);
      expect(find.text('Level 2'), findsOneWidget);
      expect(
        find.text('“The New Library” · 180 words · 3 questions'),
        findsOneWidget,
      );
      expect(find.text('220 wpm'), findsOneWidget);
      expect(find.text('2/3'), findsOneWidget);

      await tester.tap(find.text('Start session'));
      await tester.scrollUntilVisible(
        find.text('Memory Map'),
        150,
        scrollable: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Memory Map'));
      expect(selected, [Exercise.phraseWave, Exercise.memoryMap]);
    },
  );
}
