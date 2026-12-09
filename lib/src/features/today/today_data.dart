import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../exercises/exercise.dart';

/// Summary of a completed practice session.
class TodaySession {
  const TodaySession({
    required this.exercise,
    required this.finishedAt,
    required this.wpm,
    required this.correctAnswers,
    required this.questionCount,
  });

  final Exercise exercise;
  final DateTime finishedAt;
  final int wpm;
  final int correctAnswers;
  final int questionCount;

  /// Whether this result counts toward reading speed statistics.
  bool get passed =>
      questionCount > 0 && correctAnswers * 3 >= questionCount * 2;
}

/// The text selected for the pending session.
class TodayText {
  const TodayText({
    required this.title,
    required this.wordCount,
    required this.questionCount,
  });

  final String title;
  final int wordCount;
  final int questionCount;
}

/// The exercise, level and text offered by Today's plan.
class TodayPlan {
  const TodayPlan(this.exercise, this.level, this.text);

  final Exercise exercise;
  final ExerciseLevel level;
  final TodayText? text;
}

/// Builds the Today summary from completed sessions and available content.
class TodayData {
  const TodayData({
    this.sessions = const [],
    this.levels = const {},
    this.texts = const {},
  });

  final List<TodaySession> sessions;
  final Map<Exercise, ExerciseLevel> levels;
  final Map<(Exercise, ExerciseLevel), TodayText> texts;

  /// The latest finished session, regardless of the order returned by storage.
  TodaySession? get latest => sessions.fold<TodaySession?>(
    null,
    (latest, session) =>
        latest == null || session.finishedAt.isAfter(latest.finishedAt)
        ? session
        : latest,
  );

  /// Returns the least recently practised unlocked exercise.
  ///
  /// Exercises the user has never practised come first, in catalog order.
  TodayPlan suggest() {
    final recent = <Exercise, DateTime>{};
    for (final session in sessions) {
      final previous = recent[session.exercise];
      if (previous == null || session.finishedAt.isAfter(previous)) {
        recent[session.exercise] = session.finishedAt;
      }
    }

    final available = Exercise.values.where((exercise) => !exercise.isLocked);
    var choice = available.first;
    for (final exercise in available) {
      final date = recent[exercise];
      if (date == null) {
        choice = exercise;
        break;
      }
      if (date.isBefore(recent[choice]!)) choice = exercise;
    }
    final level = levels[choice] ?? ExerciseLevel.one;
    return TodayPlan(choice, level, texts[(choice, level)]);
  }

  /// Consecutive practice days ending today or yesterday.
  int streak(DateTime now) {
    final days = sessions.map((session) => _day(session.finishedAt)).toSet();
    const day = Duration(days: 1);
    var date = _day(now);
    if (!days.contains(date)) date = date.subtract(day);
    var count = 0;
    while (days.contains(date)) {
      count++;
      date = date.subtract(day);
    }
    return count;
  }

  /// Number of different practice days in the current calendar week.
  int daysThisWeek(DateTime now) {
    final today = _day(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return sessions
        .map((session) => _day(session.finishedAt))
        .where((date) => !date.isBefore(monday) && !date.isAfter(today))
        .toSet()
        .length;
  }

  static DateTime _day(DateTime date) {
    final local = date.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }
}

/// Data for Today. The session and content repositories can supply this
/// snapshot when they are connected to the app.
final todayDataProvider = Provider<TodayData>((ref) => const TodayData());
