/// Local persistence contract for first-launch onboarding completion.
abstract interface class OnboardingStore {
  /// Reads whether onboarding has already been completed on this device.
  Future<bool> isCompleted();

  /// Persists completion and returns whether the write succeeded.
  Future<bool> markCompleted();
}
