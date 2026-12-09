import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/today_theme.dart';
import '../exercises/exercise.dart';
import '../exercises/exercises_screen.dart';
import '../settings/settings_controller.dart';
import '../today/today_data.dart';

/// The Today screen shown after the app starts.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.onStartSession});

  /// Opens a round from the plan or a shortcut when the round flow is ready.
  final ValueChanged<Exercise>? onStartSession;

  static const _shortcuts = [
    Exercise.memoryMap,
    Exercise.meaningBridges,
    Exercise.infoHunter,
  ];

  void _start(BuildContext context, Exercise exercise) {
    final startSession = onStartSession;
    if (startSession != null) {
      startSession(exercise);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Rounds are coming soon.')));
  }

  Future<void> _openSettings(BuildContext context, WidgetRef ref) async {
    var name = ref.read(settingsProvider).name;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: TextFormField(
          initialValue: name,
          decoration: const InputDecoration(labelText: 'Name'),
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => name = value,
          onFieldSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(name),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && context.mounted) {
      await ref.read(settingsProvider.notifier).setName(result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref
        .watch(settingsProvider.select((settings) => settings.name))
        .trim();
    final data = ref.watch(todayDataProvider);
    final plan = data.suggest();
    final now = DateTime.now();
    final streak = data.streak(now);
    final latest = data.latest;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? TodayTheme.darkText : TodayTheme.ink;
    final muted = dark ? TodayTheme.darkMuted : TodayTheme.muted;

    return Scaffold(
      backgroundColor: dark ? TodayTheme.darkPaper : TodayTheme.paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(TodayTheme.gutter),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Fast Reading.',
                        style: TodayTheme.brand.copyWith(color: ink),
                      ),
                    ),
                    Chip(
                      avatar: const Icon(
                        Icons.local_fire_department_outlined,
                        color: TodayTheme.streak,
                      ),
                      label: Text(streak == 1 ? '1 day' : '$streak days'),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Settings',
                      onPressed: () => _openSettings(context, ref),
                      icon: Icon(Icons.tune, color: ink),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  name.isEmpty ? 'Hi!' : 'Hi, $name.',
                  style: TodayTheme.title.copyWith(color: ink),
                ),
                const SizedBox(height: 6),
                Text(
                  'One exercise, one text, one test.',
                  style: TodayTheme.body.copyWith(color: muted),
                ),
                const SizedBox(height: 20),
                _PlanCard(
                  plan: plan,
                  onStart: () => _start(context, plan.exercise),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = TodayTheme.gap;
                    final columns =
                        constraints.maxWidth < 310 ||
                            MediaQuery.textScalerOf(context).scale(12) > 18
                        ? 2
                        : 3;
                    final width =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        _StatTile(
                          label: 'Last speed',
                          value: latest == null ? '—' : '${latest.wpm} wpm',
                          note: latest?.passed == false ? 'Not counted' : null,
                          width: width,
                        ),
                        _StatTile(
                          label: 'Understood',
                          value: latest == null
                              ? '—'
                              : '${latest.correctAnswers}/${latest.questionCount}',
                          width: width,
                        ),
                        _StatTile(
                          label: 'This week',
                          value: '${data.daysThisWeek(now)}/7',
                          width: width,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Exercises',
                      style: TodayTheme.brand.copyWith(color: ink),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => ExercisesScreen(
                            levels: data.levels,
                            onStartRound: onStartSession,
                          ),
                        ),
                      ),
                      child: const Text('All'),
                    ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final exercise in _shortcuts)
                        Padding(
                          padding: const EdgeInsets.only(right: TodayTheme.gap),
                          child: _Shortcut(
                            exercise: exercise,
                            onTap: () => _start(context, exercise),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.onStart});

  final TodayPlan plan;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = plan.text;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: TodayTheme.hero,
        borderRadius: BorderRadius.circular(TodayTheme.heroRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "TODAY'S PLAN",
                        style: TodayTheme.label.copyWith(
                          color: TodayTheme.heroText,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: TodayTheme.heroTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            'Level ${plan.level.number}',
                            style: TodayTheme.caption.copyWith(
                              color: TodayTheme.surface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ClipOval(
                  child: Image.asset(
                    'assets/branding/logo.png',
                    width: 52,
                    height: 52,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              plan.exercise.title,
              style: TodayTheme.planTitle.copyWith(color: TodayTheme.surface),
            ),
            const SizedBox(height: 4),
            Text(
              text == null
                  ? 'Session text is coming soon.'
                  : '“${text.title}” · ${text.wordCount} words · ${text.questionCount} questions',
              style: TodayTheme.body.copyWith(color: TodayTheme.heroText),
            ),
            const SizedBox(height: 10),
            Text(
              'Exercise  →  Reading  →  Test',
              style: TodayTheme.caption.copyWith(color: TodayTheme.heroText),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: TodayTheme.action,
                foregroundColor: TodayTheme.surface,
                minimumSize: const Size(0, TodayTheme.actionHeight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Start session'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.width,
    this.note,
  });

  final String label;
  final String value;
  final double width;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final muted = dark ? TodayTheme.darkMuted : TodayTheme.muted;
    return Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 104),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dark ? TodayTheme.ink : TodayTheme.surface,
        border: Border.all(
          color: dark ? TodayTheme.darkBorder : TodayTheme.border,
        ),
        borderRadius: BorderRadius.circular(TodayTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TodayTheme.caption.copyWith(color: muted)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TodayTheme.stat.copyWith(
              color: dark ? TodayTheme.darkText : TodayTheme.ink,
            ),
          ),
          if (note case final text?)
            Text(text, style: TodayTheme.caption.copyWith(color: muted)),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.exercise, required this.onTap});

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (tint, ink) = switch (exercise.category) {
      ExerciseCategory.reading => TodayTheme.reading,
      ExerciseCategory.comprehension => TodayTheme.comprehension,
      ExerciseCategory.memory => TodayTheme.memory,
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TodayTheme.cardRadius),
    );
    return Material(
      color: tint,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 128,
          constraints: const BoxConstraints(minHeight: 106),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.category.label,
                style: TodayTheme.caption.copyWith(color: ink),
              ),
              const SizedBox(height: 8),
              Text(
                exercise.title,
                style: TodayTheme.brand.copyWith(color: TodayTheme.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
