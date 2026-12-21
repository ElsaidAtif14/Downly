import 'package:material_ui/material_ui.dart';

import 'freedom_visual.dart';
import 'onboarding_scaffold.dart';

class FreedomScene extends StatelessWidget {
  const FreedomScene({
    super.key,
    required this.onPrimaryPressed,
    required this.onSkip,
    this.busy = false,
  });

  final VoidCallback onPrimaryPressed;
  final VoidCallback onSkip;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      stepIndex: 2,
      visual: const FreedomVisual(),
      headline: 'Make it yours.',
      body: 'Every detail, your choice. Pick resolution, container, audio track, and embedded subtitles before you download.',
      primaryLabel: 'Continue',
      primaryIcon: Icons.arrow_forward,
      onPrimaryPressed: onPrimaryPressed,
      onSkip: onSkip,
      busy: busy,
    );
  }
}
