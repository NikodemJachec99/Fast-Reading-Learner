import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../home/home_screen.dart';
import '../settings/settings_controller.dart';
import 'intro_content.dart';
import 'intro_repository.dart';

const _backgroundColor = Color(0xFFF7F5EE);

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  static const _lastStep = 2;

  final _nameController = TextEditingController();
  int _step = 0;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = ref.watch(
      settingsProvider.select((settings) => settings.reduceMotion),
    );
    final content = switch (_step) {
      0 => IntroWelcomeContent(reduceMotion: reduceMotion),
      1 => IntroRoundContent(reduceMotion: reduceMotion),
      _ => IntroNameContent(
        controller: _nameController,
        reduceMotion: reduceMotion,
      ),
    };

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // keep the intro narrow on large screens
            constraints: const BoxConstraints(maxWidth: 430),
            child: LayoutBuilder(
              builder: (context, viewport) {
                // let the user scroll if the content is too tall
                return SingleChildScrollView(
                  // start at the top when switching screens
                  key: ValueKey(_step),
                  child: ConstrainedBox(
                    // fill the available height so the button can sit at the bottom
                    constraints: BoxConstraints(minHeight: viewport.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _IntroHeader(
                            step: _step,
                            onSkip: _isSaving
                                ? null
                                : () => _finish(firstName: ''),
                          ),
                          content,
                          _IntroActions(
                            showBack: _step > 0,
                            onBack: _isSaving ? null : _goBack,
                            onContinue: _isSaving ? null : _continue,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _goBack() {
    FocusScope.of(context).unfocus();
    setState(() => _step--);
  }

  void _continue() {
    if (_step == _lastStep) {
      _finish(firstName: _nameController.text);
      return;
    }

    setState(() => _step++);
  }

  Future<void> _finish({required String firstName}) async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      final saved = await ref
          .read(introRepositoryProvider)
          .complete(firstName: firstName);
      if (!saved) throw StateError('could not save intro completion');
    } catch (_) {
      if (!mounted) return;

      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your progress. Try again.'),
        ),
      );
      return;
    }

    if (!mounted) return;

    // replace the intro so the back button does not reopen it
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }
}

class _IntroHeader extends StatelessWidget {
  const _IntroHeader({required this.step, required this.onSkip});

  final int step;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _IntroProgress(step: step),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: introHeadingColor,
            backgroundColor: Colors.white,
            minimumSize: const Size(64, 44),
          ),
          onPressed: onSkip,
          child: const Text('Skip'),
        ),
      ],
    );
  }
}

class _IntroProgress extends StatelessWidget {
  const _IntroProgress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    // let screen readers announce the current step
    return Semantics(
      label: 'Step ${step + 1} of 3',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          spacing: 6,
          children: [
            for (var index = 0; index < 3; index++)
              _dot(
                index == step ? 22 : 6,
                index <= step
                    ? const Color(0xFF16846C)
                    : const Color(0xFFC9D3CB),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dot(double width, Color color) {
    return Container(
      width: width,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _IntroActions extends StatelessWidget {
  const _IntroActions({
    required this.showBack,
    required this.onBack,
    required this.onContinue,
  });

  final bool showBack;
  final VoidCallback? onBack;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final continueButton = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: introAccentColor,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      onPressed: onContinue,
      child: const Text('Continue'),
    );

    if (!showBack) return continueButton;

    return Row(
      children: [
        SizedBox.square(
          dimension: 56,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              foregroundColor: introHeadingColor,
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFDCE3DD)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: onBack,
            child: const Icon(Icons.chevron_left, semanticLabel: 'Back'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: continueButton),
      ],
    );
  }
}
