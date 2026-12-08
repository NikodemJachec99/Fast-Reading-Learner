import 'package:flutter/material.dart';

const introHeadingColor = Color(0xFF163B34);
const introAccentColor = Color(0xFF106350);
const _bodyTextColor = Color(0xFF4F655B);
const _noteBackgroundColor = Color(0xFFDCF0E5);

class IntroWelcomeContent extends StatelessWidget {
  const IntroWelcomeContent({required this.reduceMotion});

  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: _PikoPortrait(reduceMotion: reduceMotion)),
          const SizedBox(height: 32),
          const _StepHeading(
            label: 'MEET YOUR READING GUIDE',
            title: 'Hi, I’m Piko.\nLet’s read better.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Read faster. Understand more. Remember longer.',
            style: TextStyle(color: _bodyTextColor, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 24),
          const _DailyPracticeNote(),
        ],
      ),
    );
  }
}

class IntroRoundContent extends StatelessWidget {
  const IntroRoundContent({super.key, required this.reduceMotion});

  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: _PikoPortrait(
              asset: 'assets/branding/piko_thinking.png',
              label: 'Piko, thinking',
              reduceMotion: reduceMotion,
              compact: true,
            ),
          ),
          const SizedBox(height: 22),
          const _StepHeading(
            label: 'YOUR DAILY ROUND',
            title: 'Three simple steps.',
          ),
          const SizedBox(height: 8),
          const Text(
            'Exercise → Text → Test',
            style: TextStyle(color: _bodyTextColor, fontSize: 16),
          ),
          const SizedBox(height: 18),
          const _RoundStepCard(
            title: 'Exercise',
            description: 'Train one reading skill.',
            icon: Icons.fitness_center_rounded,
            iconColor: introAccentColor,
            iconBackground: _noteBackgroundColor,
          ),
          const SizedBox(height: 10),
          const _RoundStepCard(
            title: 'Text',
            description: 'Read a short new text.',
            icon: Icons.menu_book_outlined,
            iconColor: Color(0xFF5B4691),
            iconBackground: Color(0xFFEDE8FA),
          ),
          const SizedBox(height: 10),
          const _RoundStepCard(
            title: 'Test',
            description: 'Check what you understood.',
            icon: Icons.fact_check_outlined,
            iconColor: Color(0xFF974E3D),
            iconBackground: Color(0xFFFCECE6),
          ),
          const SizedBox(height: 14),
          const Text(
            'See your reading speed and comprehension at the end.',
            style: TextStyle(color: _bodyTextColor, fontSize: 13, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class IntroNameContent extends StatelessWidget {
  const IntroNameContent({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final TextEditingController controller;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: _PikoPortrait(
              asset: 'assets/branding/piko_default.png',
              label: 'Piko',
              reduceMotion: reduceMotion,
            ),
          ),
          const SizedBox(height: 32),
          const _StepHeading(
            label: 'MAKE IT YOURS',
            title: 'Nice to meet you!',
          ),
          const SizedBox(height: 24),
          TextField(
            controller: controller,
            autofillHints: const [AutofillHints.givenName],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            style: const TextStyle(color: introHeadingColor),
            decoration: InputDecoration(
              labelText: 'What should Piko call you?',
              hintText: 'Your first name',
              labelStyle: const TextStyle(color: _bodyTextColor),
              hintStyle: const TextStyle(color: _bodyTextColor),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'You can continue without entering a name.',
            style: TextStyle(color: _bodyTextColor, fontSize: 13, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _StepHeading extends StatelessWidget {
  const _StepHeading({required this.label, required this.title});

  final String label;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: introAccentColor,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            color: introHeadingColor,
            fontSize: 32,
            height: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _RoundStepCard extends StatelessWidget {
  const _RoundStepCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3DD)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: introHeadingColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(color: _bodyTextColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PikoPortrait extends StatelessWidget {
  const _PikoPortrait({
    required this.reduceMotion,
    this.asset = 'assets/branding/piko_happy.png',
    this.label = 'Piko, smiling',
    this.compact = false,
  });

  final bool reduceMotion;
  final String asset;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final portrait = Container(
      width: compact ? 144 : 200,
      height: compact ? 144 : 200,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFEDF5EF),
        shape: BoxShape.circle,
      ),
      child: Image.asset(
        asset,
        width: compact ? 108 : 150,
        height: compact ? 112 : 164,
        fit: BoxFit.contain,
        semanticLabel: label,
      ),
    );

    // show piko without animation if the user has limited motion
    if (reduceMotion || MediaQuery.disableAnimationsOf(context))
      return portrait;

    // start a little smaller and grow to full size
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.88, end: 1.0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      child: portrait,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
    );
  }
}

class _DailyPracticeNote extends StatelessWidget {
  const _DailyPracticeNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _noteBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Eight minutes a day.\n',
              style: TextStyle(
                color: introAccentColor,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextSpan(
              text:
                  'You train one skill, read a short new text '
                  'and check what you understood.',
              style: TextStyle(color: _bodyTextColor, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
