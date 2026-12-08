import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/home/home_screen.dart';
import 'features/intro/intro_repository.dart';
import 'features/intro/intro_screen.dart';

/// Root widget of the application.
class FastReadingApp extends ConsumerWidget {
  const FastReadingApp({super.key});

  static const String title = 'Fast Reading Learner';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final introComplete = ref.watch(introRepositoryProvider).isComplete;

    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      home: introComplete ? const HomeScreen() : const IntroScreen(),
    );
  }
}
