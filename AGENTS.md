# Downly Engineering Standards

This file defines permanent engineering standards for the Downly repository and guides future OpenCode sessions. Rules are based on the current codebase. Where a standard is not yet reflected in the code, the current behavior is documented and the gap is flagged explicitly. Do not silently change code to satisfy a rule; propose the change and get approval first.

## 1. Project Identity

- Downly is a cross-platform Flutter media downloader project for desktop and mobile.
- The repository is currently at a **UI/prototype stage**. Implemented foundations include the adaptive Desktop/Mobile shells, Splash and four-step onboarding, theme mode selection and persistence, onboarding completion persistence, centralized DI, a secure storage wrapper, and separate Development/Production entry points with Firebase Core configuration.
- **Not connected yet:** URL analysis, media extraction, real downloading, transfer progress, queue execution, file operations, persistent download/history/playlist data, production signing, and real Settings engine behavior.
- Most feature screens use static sample data from `*_sample_data.dart` files. Sample data is presentation content only; never describe it as real user data, real download activity, or live telemetry.
- Existing UI controls that are placeholders must remain clearly labeled as sample/not connected in user-facing copy. Do not add behavior that implies an engine exists.

## 2. Architecture

### Current structure

```text
lib/
  main.dart        Production entry point
  main_dev.dart    Development entry point
  app/             DownlyApp shell, navigation state, shell selection, theme
  core/
    bootstrap/     Web-safe conditional desktop window helper
    di/            GetIt registration (injection_container.dart)
    storage/       AppPreferences, PreferenceKeys, SecureStorageService, SecureStorageKeys
    theme/         AppColors, AppSpacing/AppRadius, AppTextStyles, AppShadows
    widgets/       Shared visual primitives (sidebar layout, nav item, cards, buttons)
  features/
    <feature>/     Screens, feature-local widgets/, optional data/ stores, sample data
test/              Widget/unit tests and support/test_app.dart helpers
```

Feature folders currently present: `dashboard`, `media_details`, `downloads`, `queue`, `history`, `playlists`, `settings`, `onboarding`, `splash`, `empty_error_states`.

### Responsibilities

- **`lib/main.dart`**: Production entry point. Ensures bindings, initializes Firebase with `DefaultFirebaseOptions.currentPlatform` on Android, iOS, macOS, Windows, and Web (skips unsupported Linux), runs `initDependencies()`, configures the desktop window on Linux/Windows, and runs `DownlyApp`.
- **`lib/main_dev.dart`**: Development/testing entry point. Uses the same shared app, DI, and desktop window behavior; initializes `DevelopmentFirebaseOptions.android` on Android only and skips Firebase on Web, Linux, Windows, macOS, and iOS for now.
- **`lib/core/bootstrap/`**: minimal conditional desktop-window helper isolated behind conditional imports so Web builds never import `window_manager`; preserves the `Downly` title, `1100x720` minimum size, and `1280x1024` initial size on Linux/Windows.
- **`lib/app/`**: owns app-level state and composition. `DownlyApp` selects the Desktop or Mobile shell, holds current screen/theme state, passes callbacks to screens, and wraps the shell in `StartupGate`. `DownlyTheme` builds light/dark Material 3 themes.
- **`lib/core/`**: cross-cutting infrastructure only. DI container, preference/secure storage wrappers, centralized preference keys, design tokens, and reusable widgets.
- **`lib/features/`**: feature-owned screens and widgets. Where persistence contracts exist, they live in `lib/features/<feature>/data/` as an abstract interface plus implementation (currently `OnboardingStore`/`SharedPreferencesOnboardingStore` and `ThemeModeStore`/`PreferencesThemeModeStore`). Sample data lives beside screens in `*_sample_data.dart`.

### Patterns that actually exist

- **State management:** `StatefulWidget` + local `setState`, with callbacks passed from `DownlyApp` for navigation/theme changes. There is no Provider, Riverpod, Bloc/Cubit, GetX, MobX, ChangeNotifier, or InheritedWidget state layer.
- **Dependency injection:** `get_it` singleton registrations in `lib/core/di/injection_container.dart`.
- **Entry points and Firebase configuration:** Android flavors are `Development` (`com.example.downly.dev`, run with `-t lib/main_dev.dart`) and `Production` (`com.example.downly`, run with `-t lib/main.dart`). The entry point determines the Firebase configuration; no environment defines or native flavor validation are required. Firebase Core `5.3.0` supports Android, iOS, macOS, Windows, and Web; Linux is unsupported. Production uses generated `DefaultFirebaseOptions.currentPlatform` on supported platforms and skips Linux. Development is intentionally Android-only via `DevelopmentFirebaseOptions.android` and skips Firebase elsewhere. No Firebase service is connected to app features yet.
- **Persistence abstractions:** `AppPreferences` wraps `SharedPreferences`; `SecureStorageService` wraps `FlutterSecureStorage`; feature stores depend on `AppPreferences`, not `SharedPreferences` directly.
- **Navigation:** `MaterialApp` with `home` and a single named route `/mobile/empty-error-states` via `onGenerateRoute`. Desktop screens switch via `DownlyApp` state; mobile uses an `IndexedStack` of visited screens with `PopScope` system-back handling for the active screen. There is no routing package or `Navigator 2.0` router.
- **Repository / service / data-source layers:** **not present yet.** Do not claim or assume repository classes, remote data sources, download services, or an engine integration exist. When adding them, follow the existing feature-local `data/` interface + implementation convention and obtain approval for architectural decisions.

### Shell selection and startup gate

- Shell breakpoint is `_mobileBreakpoint = 600.0` in `lib/app/app.dart`.
- Android devices whose shortest side is `< 600` (phones) always use the Mobile Shell, including in landscape.
- Otherwise, viewport width `< 600` uses the Mobile Shell; width `>= 600` uses the Desktop Shell. This means Android tablets use the Desktop Shell.
- `StartupGate` is enabled when:
  - Android and the Mobile Shell is active (Android phones), or
  - Linux is the active platform, regardless of window width or active shell.
- Android tablets (Desktop Shell), Windows, and other platforms bypass the gate by design. On Android phones and Linux windows at every width, the gate shows Splash and, on first launch, four-step onboarding. Splash/onboarding behavior, timeout handling (`splashDuration` default 900ms, `storageTimeout` default 2s), and storage-failure fallback in `StartupGate` must be preserved unless explicitly changed.
- No dedicated mobile Playlists design is approved; mobile Playlists maps to Home.

## 3. Flutter and Dart Standards

- Follow the installed Flutter/Dart SDK and `pubspec.yaml` constraint (`sdk: ^3.14.0`; developed with Flutter 3.50.1 / Dart 3.14.0). Do not raise SDK or dependency constraints without approval.
- Use sound null safety. Prefer explicit, strongly typed code; avoid `dynamic` and unnecessary casts.
- Import Flutter UI APIs through `package:material_ui/material_ui.dart` (project convention; do not introduce `package:flutter/material.dart`).
- Use `const` constructors and `const` widgets where appropriate.
- Handle errors explicitly. Follow existing patterns: storage reads/writes return success booleans where applicable; `StartupGate` catches storage errors and timeouts and falls back safely; invalid stored theme values fall back to `ThemeMode.dark`.
- Keep widgets focused and reusable. Extract reusable pieces under `core/widgets/` or `features/<feature>/widgets/`.
- **One primary widget per file** is the convention for feature/core widgets. Flagged exceptions already in the repo: `lib/core/widgets/downly_brand_mark.dart` contains `DownlyBrandMark` and `DownlyBrandBadge`, and `*_sample_data.dart` files group related data classes/enums. Do not add unrelated widgets to one file.
- Avoid giant files and duplicated logic. If a file is growing large, extract cohesive widgets/helpers rather than duplicating code.
- Lint baseline: `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` (`flutter_lints: ^6.0.0`). Keep `flutter analyze` clean; do not add blanket ignores.
- Format with `dart format` (default line width). Do not hand-format around it.

## 4. State Management

- Follow the existing approach used by each feature: local `StatefulWidget` state and constructor callbacks from `DownlyApp`. Do not introduce another state-management package without explicit approval.
- Preserve existing state and lifecycle behavior, including:
  - `DownlyApp` owning theme mode, current screen, mobile visited-screen cache, and mobile return stack.
  - `IndexedStack` preservation of visited mobile screens and `handleSystemBack` only for the active screen.
  - `StartupGate` phase state, timer cleanup in `dispose`, and mounted checks.
  - Theme changes applied immediately via `setState` and persisted asynchronously through `ThemeModeStore`.
- Keep business logic out of UI widgets. Currently most feature screens are presentation-only; when engine or persistence logic is added, place it in feature data/service contracts and inject it, rather than embedding it in widgets.
- When adding stateful behavior, cancel timers/subscriptions and guard async continuations with `mounted`.

## 5. Dependency Injection

- Register shared dependencies centrally in `lib/core/di/injection_container.dart` using `getIt`.
- Existing registrations are lazy-safe singleton guards (`if (!getIt.isRegistered<T>())`) so `initDependencies()` is idempotent. Preserve this property and keep registration organized and testable.
- Resolve shared dependencies from `getIt` at composition boundaries (for example `DownlyApp` resolving stores) and pass them down via constructor injection. Do not instantiate services/stores manually inside feature widgets.
- `DownlyApp` supports optional `onboardingStore`/`themeModeStore` constructor overrides for tests; production falls back to DI. Keep this override pattern for testability when adding app-level dependencies.
- Tests reset GetIt in `setUp`/`tearDown` where needed and mock `SharedPreferences` via `SharedPreferences.setMockInitialValues`. Do not perform real platform I/O in tests.

## 6. Storage

- Use `AppPreferences` (`lib/core/storage/preferences/app_preferences.dart`) for ordinary, non-sensitive preferences.
- Use `SecureStorageService` (`lib/core/storage/secure/secure_storage_service.dart`) for sensitive values (tokens, credentials, secrets). **Current status:** the service is registered in DI, but `SecureStorageKeys` is empty and no sensitive values are persisted yet.
- Keep preference keys centralized in `PreferenceKeys` (`lib/core/storage/preferences/preference_keys.dart`):
  - `downly.onboarding.completed` (`bool`)
  - `downly.theme.mode` (`String`, `ThemeMode.name`; default `dark`)
- Keep secure-storage keys centralized in `SecureStorageKeys` when introduced.
- Do not access `SharedPreferences` directly from UI or feature logic. Current direct usage is limited to DI construction and the `AppPreferences` wrapper.
- Do not store secrets, tokens, signing passwords, or API keys in source code, assets, or ordinary preferences. Never commit `.env`, keystore, or signing files.
- Feature persistence contracts belong in `lib/features/<feature>/data/` as an interface plus implementation injected via DI (see onboarding and theme stores). Preserve existing keys and persistence behavior.

## 7. UI and Design System

- Preserve the approved Downly visual identity. Do not redesign approved screens without explicit approval.
- **V1 Coral/Indigo palette** is the visual authority for product screens and Flutter themes. It is implemented in `lib/core/theme/app_colors.dart` (described there as the registered Stitch design system palette) and consumed by `lib/app/app_theme.dart`.
- **Ember Design System V2.1** is the specification authority for components, accessibility, responsiveness, motion, and download lifecycle. **Flag:** no Ember V2.1 code, tokens, or docs exist in this repository yet. Treat it as an external specification; do not claim it is implemented, and do not silently replace the V1 palette or approved layouts in its name. If V2.1 requirements conflict with current V1 implementation, document the conflict and get approval before changing product screens.
- Use existing tokens instead of arbitrary values:
  - Colors: `AppColors` (`lib/core/theme/app_colors.dart`)
  - Spacing and radii: `AppSpacing`, `AppRadius` (`lib/core/theme/app_spacing.dart`)
  - Typography: `AppTextStyles` (`lib/core/theme/app_text_styles.dart`)
  - Shadows: `AppShadows` (`lib/core/theme/app_shadows.dart`)
- `DownlyTheme` uses Material 3 (`useMaterial3: true`) with `ColorScheme.fromSeed(seedColor: AppColors.coralRed, ...)` plus explicit V1 overrides.
- **Flag:** `AppTextStyles` specifies `Inter` and `JetBrains Mono`, but `pubspec.yaml` currently declares no bundled font assets; rendering depends on platform fallback until fonts are added. Do not claim custom fonts are bundled.
- Keep desktop and mobile layouts intentionally responsive. Respect the existing `600px` shell breakpoint and shell selection behavior; do not change breakpoints without approval.
- Support light and dark themes. Theme changes must use the existing infrastructure: `ThemeModeStore` + `AppPreferences` + `DownlyApp._setThemeMode`; default is dark; `System` follows platform brightness. Do not add a parallel theme store or direct preference writes.

## 8. Accessibility and Responsive Design

- Respect minimum `44x44` logical-pixel interaction targets for tappable controls. **Flagged existing conflict:** `lib/features/dashboard/widgets/dashboard_download_card.dart` currently sets `minimumSize: Size(0, 36)` on small controls. Do not copy that pattern; correcting existing conflicts requires a scoped change with approval.
- Provide visible keyboard focus and logical focus order on desktop. Existing navigation unfocuses the primary focus and hides snackbars when switching screens; preserve desktop keyboard interaction conventions and verify new controls are keyboard reachable.
- Support reduced motion. Existing Splash and onboarding check `MediaQuery.of(context).disableAnimations`; new animations/transitions must respect this and avoid essential information conveyed only by motion.
- Avoid overflow on narrow screens and short desktop windows. Existing sidebars scroll at reduced heights; preserve this and test relevant layouts at breakpoints.
- Preserve mobile system-back behavior via `PopScope`/`handleSystemBack` for the active screen and existing mobile navigation semantics.
- Use `Semantics`/tooltips for icon-only controls and status indicators where appropriate, matching existing patterns.
- Test important layouts at relevant breakpoints (Android phone portrait/landscape, Android tablet, Linux/Windows desktop normal and reduced height, and the `599/600px` shell boundary).

## 9. Download Domain Rules

- Keep `DownloadStatus` distinct from optional download phases.
  - **Current status:** only `enum DownloadStatus { downloading, paused, waiting, completed, failed }` exists, declared in `lib/features/downloads/downloads_sample_data.dart`.
  - There is no `DownloadPhase`, `canPause`, `canResume`, download engine, or domain model in the repository yet. Do not assume these exist.
- Do not assume pause/resume is available unless the engine explicitly confirms `canPause` / `canResume`. Do not invent engine capabilities in UI, models, or copy.
- Clearly distinguish UI placeholders from actual engine integration. Existing sample controls and labels must not be presented as real engine behavior.
- Never report a download as completed unless the underlying engine confirms completion. Until an engine exists, all status/progress/telemetry shown is sample data.
- Queue sample models are separate presentation types (`QueueItemSampleStatus`, `QueueStateView`, `QueuePriority` in `lib/features/queue/queue_sample_data.dart`); do not conflate them with real engine queue state.
- When engine integration is approved, preserve the status/phase distinction and model capabilities explicitly rather than deriving them from UI state.

## 10. Testing

- Add or update tests for every meaningful behavior change.
- Cover success, failure, loading, empty, and edge cases when relevant.
- Add widget tests for UI changes and regression tests for bug fixes.
- Follow existing test patterns:
  - Use `test/support/test_app.dart` helpers (`buildTestApp`, `MemoryOnboardingStore`, `MemoryThemeModeStore`) for deterministic startup/theme tests.
  - Use `SharedPreferences.setMockInitialValues` for preference tests and reset GetIt in `setUp`/`tearDown` when testing DI.
  - Override platform/viewport with `debugDefaultTargetPlatformOverride` and `tester.view.physicalSize`/`devicePixelRatio`, and reset them in teardown.
  - Import UI/test APIs via `package:material_ui/material_ui.dart` and `package:flutter_test/flutter_test.dart`.
- Do not remove or weaken existing tests just to make a change pass. Update tests only when behavior intentionally changes with approval.
- Required validation before considering a task complete:
  ```bash
  dart format --output=none --set-exit-if-changed lib test
  flutter analyze
  flutter test
  ```
- Run platform builds when relevant and possible (for example `flutter build linux --debug -t lib/main_dev.dart` for desktop changes, and Android builds with the matching `--flavor` and `-t` entry point for Android changes). Report exact commands and results, including failures or skipped checks.
- Baseline: 18 test files (plus `test/support/test_app.dart`). Keep the suite green.

## 11. Code Modification Rules

- Understand existing code and conventions before editing.
- Make the smallest change that correctly solves the task.
- Do not modify unrelated files. Keep documentation-only tasks limited to documentation (for example, do not change `README.md` during an `AGENTS.md` task).
- Do not replace working implementations with placeholders, and do not introduce fake functionality.
- Do not silently change public behavior, navigation, persistence keys, breakpoints, or startup-gate behavior.
- Preserve existing approved layouts and visual tokens.
- Do not modify application source, tests, assets, or platform implementation when the task scope excludes them.
- Explain important architectural decisions and flag conflicts with existing behavior rather than hiding them.
- Never commit secrets, credentials, local SDK paths, personal tooling config, or build artifacts.

## 12. Git Workflow

- `main`: stable, verified code only.
- `develop`: integration branch for ongoing development.
- `feature/<name>`: new features, branched from `develop`.
- `fix/<name>`: bug fixes, branched from `develop`.
- `docs/<name>`: documentation-only work, branched from `develop`.
- Never work directly on `main` or `develop`. Create a task branch from an up-to-date `develop` and verify the working tree is clean before starting.
- Use descriptive conventional commit messages: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`.
- Push task branches to `origin`. Changes should be reviewed before merging into `develop`; only verified releases should reach `main`. Do not merge automatically unless instructed.
- Never force-push or rewrite shared branch history. Do not use destructive commands (`git reset`, `git clean`, force push) on this project.
- If unexpected Git state, uncommitted changes, or remote conflicts appear, stop and report before committing or pushing.
- Never store credentials in remote URLs or project files. Use an external credential helper or SSH key.
- Repository note: the local checkout uses `core.filemode false` on a fuseblk mount; keep tracked files non-executable (`100644`). Do not commit generated/local files such as `build/`, `.dart_tool/`, `android/local.properties`, `opencode.json`, keystores, or signing config.

## 13. Task Completion Reports

Every completed task report must include:

- Summary of changes.
- Files added, modified, or removed.
- Architectural decisions (or explicitly state none).
- Tests executed and exact results (format, analyze, test).
- Build results when applicable (command and result).
- Known limitations or follow-ups.
- Current Git branch and commit status (including whether pushed, and that no merge was performed unless requested).
