import 'package:material_ui/material_ui.dart';

import 'control_visual.dart';
import 'onboarding_scaffold.dart';

class ControlScene extends StatelessWidget {
  const ControlScene({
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
      stepIndex: 3,
      visual: const ControlVisual(),
      headline: 'Everything under control.',
      body: 'Your downloads. Your way. Run parallel transfers, reorder your queue, and track live speeds at a glance.',
      primaryLabel: 'Get Started',
      primaryIcon: Icons.check,
      onPrimaryPressed: onPrimaryPressed,
      onSkip: onSkip,
      busy: busy,
    );
  }
}
