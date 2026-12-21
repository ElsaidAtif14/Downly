import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../splash/splash_screen.dart';
import 'data/onboarding_store.dart';
import 'onboarding_flow_screen.dart';

/// Startup flow: Splash, onboarding on first launch, then [child].
///
/// The app decides when the gate applies via [enabled]. When disabled, [child]
/// is returned directly without reading the onboarding store.
class StartupGate extends StatefulWidget {
  const StartupGate({
    super.key,
    required this.enabled,
    required this.store,
    required this.splashDuration,
    required this.storageTimeout,
    required this.child,
  });

  final bool enabled;
  final OnboardingStore store;
  final Duration splashDuration;
  final Duration storageTimeout;
  final Widget child;

  @override
  State<StartupGate> createState() => _StartupGateState();
}

enum _StartupPhase { splash, onboarding, ready }

class _StartupGateState extends State<StartupGate> {
  _StartupPhase _phase = _StartupPhase.splash;
  bool _started = false;
  bool _splashElapsed = false;
  bool _storageResolved = false;
  bool _storedCompletion = false;
  bool _completionInProgress = false;
  Timer? _splashTimer;
  Timer? _storageTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startIfEnabled();
  }

  @override
  void didUpdateWidget(covariant StartupGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    _startIfEnabled();
  }

  void _startIfEnabled() {
    if (!_started && widget.enabled) {
      _started = true;
      _begin();
    }
  }

  void _begin() {
    if (widget.splashDuration <= Duration.zero) {
      _splashElapsed = true;
    } else {
      _splashTimer = Timer(widget.splashDuration, _onSplashElapsed);
    }
    _storageTimer = Timer(widget.storageTimeout, () {
      _onStorageResult(false);
    });
    _readStore();
  }

  void _onSplashElapsed() {
    _splashTimer = null;
    _splashElapsed = true;
    _maybeAdvanceFromSplash();
  }

  Future<void> _readStore() async {
    bool completed;
    try {
      completed = await widget.store.isCompleted();
    } catch (_) {
      completed = false;
    }
    if (!mounted) return;
    _onStorageResult(completed);
  }

  void _onStorageResult(bool completed) {
    if (_storageResolved) return;
    _storageResolved = true;
    _storageTimer?.cancel();
    _storageTimer = null;
    _storedCompletion = completed;
    _maybeAdvanceFromSplash();
  }

  void _maybeAdvanceFromSplash() {
    if (!mounted ||
        _phase != _StartupPhase.splash ||
        !_splashElapsed ||
        !_storageResolved) {
      return;
    }
    setState(() {
      _phase = _storedCompletion
          ? _StartupPhase.ready
          : _StartupPhase.onboarding;
    });
  }

  Future<bool> _completeOnboarding() async {
    if (_completionInProgress) return false;
    _completionInProgress = true;
    var saved = false;
    try {
      saved = await widget.store.markCompleted().timeout(
        widget.storageTimeout,
        onTimeout: () => false,
      );
    } catch (_) {
      saved = false;
    } finally {
      _completionInProgress = false;
    }
    if (!saved) return false;
    if (mounted && _phase == _StartupPhase.onboarding) {
      setState(() => _phase = _StartupPhase.ready);
    }
    return true;
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _storageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return switch (_phase) {
      _StartupPhase.splash => const SplashScreen(),
      _StartupPhase.onboarding => OnboardingFlowScreen(
        onComplete: _completeOnboarding,
      ),
      _StartupPhase.ready => widget.child,
    };
  }
}
