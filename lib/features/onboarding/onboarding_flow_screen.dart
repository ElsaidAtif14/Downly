import 'package:material_ui/material_ui.dart';

import 'widgets/control_scene.dart';
import 'widgets/discovery_scene.dart';
import 'widgets/freedom_scene.dart';
import 'widgets/welcome_scene.dart';

/// Four-step onboarding flow with shared progress and a single route.
class OnboardingFlowScreen extends StatefulWidget {
  const OnboardingFlowScreen({super.key, required this.onComplete});

  /// Persists completion. The flow only leaves on a successful result.
  final Future<bool> Function() onComplete;

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  static const _transitionDuration = Duration(milliseconds: 280);

  late final PageController _pageController;
  int _index = 0;
  bool _busy = false;
  bool _transitioning = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goTo(int index) async {
    if (_busy || _transitioning || index == _index) return;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    setState(() => _transitioning = true);
    if (reduceMotion) {
      _pageController.jumpToPage(index);
    } else {
      await _pageController.animateToPage(
        index,
        duration: _transitionDuration,
        curve: Curves.easeOutCubic,
      );
    }
    if (!mounted) return;
    setState(() {
      _index = index;
      _transitioning = false;
    });
  }

  Future<void> _finish() async {
    if (_busy || _transitioning) return;
    setState(() => _busy = true);
    var saved = false;
    try {
      saved = await widget.onComplete();
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    if (saved) {
      setState(() => _busy = false);
      return;
    }
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Couldn't save onboarding progress. Please try again."),
      ),
    );
  }

  void _handleBack() {
    if (_busy || _transitioning || _index == 0) return;
    _goTo(_index - 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: _index == 0 && !_busy,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            WelcomeScene(
              onPrimaryPressed: () => _goTo(1),
              onSkip: _finish,
              busy: _busy,
            ),
            DiscoveryScene(
              onPrimaryPressed: () => _goTo(2),
              onSkip: _finish,
              busy: _busy,
            ),
            FreedomScene(
              onPrimaryPressed: () => _goTo(3),
              onSkip: _finish,
              busy: _busy,
            ),
            ControlScene(
              onPrimaryPressed: _finish,
              onSkip: _finish,
              busy: _busy,
            ),
          ],
        ),
      ),
    );
  }
}
