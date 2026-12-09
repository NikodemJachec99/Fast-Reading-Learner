import 'package:fast_reading_learner/src/features/exercises/exercise.dart';
import 'package:fast_reading_learner/src/features/today/today_data.dart';
import 'package:flutter_test/flutter_test.dart';

TodaySession _session(Exercise exercise, int day, {int hour = 12}) =>
    TodaySession(
      exercise: exercise,
      finishedAt: DateTime(2026, 12, day, hour),
      wpm: 210,
      correctAnswers: 2,
      questionCount: 3,
    );

void main() {
  test('first launch suggests the first unlocked exercise at level one', () {
    final plan = const TodayData().suggest();
    expect(plan.exercise, Exercise.readAndCheck);
    expect(plan.level, ExerciseLevel.one);
  });

  test('unpractised exercises precede exercises already practised', () {
    final data = TodayData(sessions: [_session(Exercise.readAndCheck, 7)]);
    expect(data.suggest().exercise, Exercise.phraseWave);
  });

  test('uses the latest attempt per exercise to find the least recent one', () {
    const text = TodayText(
      title: 'The Library',
      wordCount: 100,
      questionCount: 3,
    );
    final data = TodayData(
      sessions: [
        _session(Exercise.readAndCheck, 9),
        _session(Exercise.memoryMap, 8),
        _session(Exercise.phraseWave, 5),
        _session(Exercise.readAndCheck, 2),
        _session(Exercise.meaningBridges, 7),
        _session(Exercise.infoHunter, 6),
      ],
      levels: const {Exercise.phraseWave: ExerciseLevel.two},
      texts: const {(Exercise.phraseWave, ExerciseLevel.two): text},
    );

    final plan = data.suggest();
    expect(plan.exercise, Exercise.phraseWave);
    expect(plan.level, ExerciseLevel.two);
    expect(plan.text, text);
    expect(data.latest?.exercise, Exercise.readAndCheck);
  });

  test(
    'counts consecutive local dates once, including a streak through yesterday',
    () {
      final data = TodayData(
        sessions: [
          _session(Exercise.phraseWave, 7),
          _session(Exercise.phraseWave, 8),
          _session(Exercise.readAndCheck, 8, hour: 18),
          _session(Exercise.infoHunter, 5),
        ],
      );
      expect(data.streak(DateTime(2026, 12, 9)), 2);
      expect(data.streak(DateTime(2026, 12, 10)), 0);
      expect(data.daysThisWeek(DateTime(2026, 12, 9)), 2);
    },
  );
}
