import 'package:material_ui/material_ui.dart';

import 'discovery_visual.dart';
import 'onboarding_scaffold.dart';

class DiscoveryScene extends StatelessWidget {
  const DiscoveryScene({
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
      stepIndex: 1,
      visual: const DiscoveryVisual(),
      headline: 'One link away.',
      body: 'Bring your media closer. Paste any supported link and Downly resolves every available stream automatically.',
      primaryLabel: 'Continue',
      primaryIcon: Icons.arrow_forward,
      onPrimaryPressed: onPrimaryPressed,
      onSkip: onSkip,
      busy: busy,
    );
  }
}
