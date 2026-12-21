import 'package:material_ui/material_ui.dart';

import 'onboarding_scaffold.dart';
import 'welcome_visual.dart';

class WelcomeScene extends StatelessWidget {
  const WelcomeScene({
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
      stepIndex: 0,
      visual: const WelcomeVisual(),
      headline: 'Everything you love. One place.',
      body: 'Save videos, high-fidelity audio, and full playlists cleanly for offline playback.',
      primaryLabel: "Let's Begin",
      primaryIcon: Icons.arrow_forward,
      onPrimaryPressed: onPrimaryPressed,
      onSkip: onSkip,
      busy: busy,
    );
  }
}
