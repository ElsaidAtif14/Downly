<div align="center">

# Downly

**Your media, your way — a cross-platform media downloader interface for desktop and mobile.**

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white&style=for-the-badge)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white&style=for-the-badge)](https://dart.dev)
![Status](https://img.shields.io/badge/Status-UI%20Prototype-D94349?style=for-the-badge)
![License](https://img.shields.io/badge/License-Not%20selected-5865A6?style=for-the-badge)

[![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white&style=for-the-badge)](https://www.android.com)
[![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black&style=for-the-badge)](https://www.kernel.org)
[![Windows](https://img.shields.io/badge/Windows-0078D6?logo=windows&logoColor=white&style=for-the-badge)](https://www.microsoft.com/windows)

</div>

---

## 📌 Project Status

> [!IMPORTANT]
> **Downly is currently a UI/prototype project.** The adaptive shells, onboarding, theming, and local preference foundations are implemented, but the download engine is not connected yet. Screens use clearly labeled sample data—no real media is analyzed, downloaded, or stored.

Downly is building toward a clean, offline-friendly media download manager for desktop and mobile. The current repository focuses on the approved interface, responsive behavior, and foundational architecture needed to connect a real engine later.

## ✨ Feature Highlights

- 📱 **Adaptive Desktop & Mobile shells** — Shell selection based on platform and viewport width, with a `600px` breakpoint.
- 🚀 **Splash & four-step onboarding** — Splash on every gated launch and four-step onboarding on first launch for Android phones and Linux windows at every width, with completion persisted locally.
- 🎨 **Coral/Indigo visual identity** — Material 3 light and dark themes using the approved V1 palette, with Light, Dark, and System modes.
- 🧭 **Screen and navigation prototype** — Desktop Dashboard, Media Details, Downloads, Queue, History, Playlists, and Settings; Mobile Home, Media Details, Downloads, Queue, History, and Settings; plus a mobile Empty & Error States gallery route.
- 💾 **Storage and DI foundations** — Centralized `get_it` registrations, typed `AppPreferences`, and a `SecureStorageService` wrapper for future sensitive values.
- ♿ **Responsive and accessibility-aware UI** — Reduced-motion handling, semantic labels, scroll-safe layouts, keyboard-friendly desktop navigation, and responsive tests across phone and desktop breakpoints.
- 🧪 **Widget and unit test coverage** — Startup/onboarding flows, responsive layouts, navigation, persistence, DI, and storage behavior.

## 🖥️ Platform Support

| Platform | Shell | Splash & Onboarding | Status |
| --- | --- | --- | --- |
| **Android phones** | Mobile Shell | Enabled | Primary mobile target |
| **Linux desktop** | Desktop Shell at ≥ `600px`; Mobile Shell below `600px` | Enabled at every window width | Primary desktop target; Linux release build verified |
| **Android tablets** | Desktop Shell (width-based) | Bypassed | Uses the existing desktop shell; no separate tablet design |
| **Windows** | Desktop Shell + window sizing | Not enabled | Shell implemented and tested; not release-validated |
| **iOS, macOS, Web** | Scaffolding only | Not enabled | Not validated primary targets |

## 📸 Screenshots & Preview

> [!NOTE]
> Verified application screenshots are not available yet. The existing files under `assets/images/` are in-app splash, onboarding, and sample-media artwork—not UI screenshots—so they are not presented as product previews here.

Screenshots will be added once the Desktop and Mobile interfaces stabilize:

- **Desktop Shell** — Dashboard, Media Details, Downloads, Queue, History, Playlists, and Settings in Light and Dark themes.
- **Mobile Shell** — Home, Media Details, Downloads, Queue, History, and Settings.
- **Onboarding** — Splash and the four-step first-launch flow.

## ✅ Current Implementation Status

### Implemented

- Adaptive Desktop and Mobile shells with the existing `600px` breakpoint and Android phone shortest-side handling.
- Splash screen and four-step onboarding on Android phones and Linux windows at every width.
- Onboarding completion persistence using `downly.onboarding.completed`; Skip and Get Started both save completion.
- Theme mode selection (Light, Dark, System; default Dark) persisted under `downly.theme.mode`.
- Desktop and mobile screen prototypes with local navigation, filters, tabs, sheets, dialogs, and system-back handling.
- Standalone mobile Empty & Error States route: `/mobile/empty-error-states`.
- Centralized dependency injection with `get_it`, `AppPreferences`, `OnboardingStore`, `ThemeModeStore`, and `SecureStorageService`.
- Desktop window setup on Linux and Windows (title, `1100x720` minimum size, `1280x1024` initial size) via `window_manager`.
- Automated tests covering startup/onboarding, responsive shells, mobile flows, persistence, DI, and storage.

### 🚧 Not Connected Yet

The following are **not implemented** and must not be treated as working download features:

- URL analysis, media extraction, and stream resolution.
- Real downloading, transfer progress, pause/resume/retry actions, or queue execution.
- File system access, destination folder selection, or opening downloaded files.
- Persistent download history or playlist data.
- Applying most Settings options to a real download engine.
- Secure storage of credentials or tokens (the wrapper exists, but no sensitive keys or values are stored yet).
- GitHub link and update-check actions in Settings (currently unavailable placeholders).
- Production release signing; Android release builds currently use the debug signing configuration.

Most screens are presentation prototypes backed by sample data and label sample-only interactions clearly.

## 🛠️ Tech Stack

| Area | Technology | Version / Constraint |
| --- | --- | --- |
| Framework | Flutter | 3.50.1 |
| Language | Dart | 3.14.0 (`sdk: ^3.14.0`) |
| UI | `material_ui` | `^1.1.0` |
| Dependency Injection | `get_it` | `^9.3.0` |
| Preferences | `shared_preferences` | `^2.5.6` |
| Secure Storage Wrapper | `flutter_secure_storage` | `^11.2.0` |
| Desktop Window Management | `window_manager` | `^0.7.2` |
| Firebase Core | `firebase_core` | `^5.3.0` |
| Linting | `flutter_lints` | `^6.0.0` |

## 🏗️ Architecture & Project Structure

```text
lib/
├── main.dart                  # Production entry point
├── main_dev.dart              # Development entry point
├── app/
│   ├── app.dart               # DownlyApp shell, navigation, shell selection, StartupGate
│   └── app_theme.dart         # Material 3 Light/Dark themes from design tokens
├── core/
│   ├── bootstrap/             # Web-safe conditional desktop window helper
│   ├── di/                    # GetIt dependency registration
│   ├── storage/               # AppPreferences, preference/secure keys, SecureStorageService
│   ├── theme/                 # Coral/Indigo colors, spacing, typography, shadows
│   └── widgets/               # Shared layout and visual primitives
└── features/
    ├── dashboard/
    ├── media_details/
    ├── downloads/
    ├── queue/
    ├── history/
    ├── playlists/
    ├── settings/
    ├── onboarding/
    ├── splash/
    └── empty_error_states/
test/                          # Widget/unit tests and shared test helpers
assets/images/                 # Splash, onboarding, and sample media artwork
```

### Architecture Notes

- **Entry points:** `lib/main.dart` is the Production entry point. It initializes Firebase with `DefaultFirebaseOptions.currentPlatform` on Android, iOS, macOS, Windows, and Web, and skips Firebase on Linux where Firebase Core is unsupported. `lib/main_dev.dart` is the Development/testing entry point. It initializes `DevelopmentFirebaseOptions.android` on Android only and skips Firebase on all other platforms for now. Both entry points share `DownlyApp`, dependency injection, features, navigation, and theme.
- **State management:** `StatefulWidget` with local `setState` and callbacks passed from `DownlyApp`. No Provider, Riverpod, Bloc/Cubit, GetX, or MobX layer is used.
- **Dependency injection:** Shared dependencies are registered centrally in `lib/core/di/injection_container.dart`; `DownlyApp` accepts optional store overrides for tests.
- **Persistence:** Feature stores depend on `AppPreferences`, not `SharedPreferences` directly. Preference keys are centralized in `PreferenceKeys`.
- **Startup gate:** `StartupGate` handles Splash, onboarding, storage timeouts/fallbacks, and completion persistence. It is shell-independent; `DownlyApp` decides eligibility.
- **Firebase Core status:** Firebase initialization is configuration-only; no Firebase service is connected to app features yet. Current per-platform status with `firebase_core ^5.3.0`:

  | Platform | Development entry point | Production entry point |
  | --- | --- | --- |
  | Android | Configured (`DevelopmentFirebaseOptions.android`) | Configured (`DefaultFirebaseOptions.currentPlatform`) |
  | iOS | Skipped | Configured in generated options; build/runtime validation pending |
  | macOS | Skipped | Configured in generated options; build/runtime validation pending |
  | Windows | Skipped | Configured in generated options; build/runtime validation pending |
  | Web | Skipped | Configured in generated options; runtime validation pending |
  | Linux | Skipped (unsupported) | Skipped (unsupported) |
- **Download engine:** No repository, data-source, or engine layers exist yet. `DownloadStatus` is currently a presentation enum in sample data.
- **Visual identity:** Core tokens live in `lib/core/theme/` with Coral `#D94349`, Indigo `#5865A6`, dark background `#17191F`, and dark surface `#24262E`.

## 🚀 Getting Started

### Prerequisites

- Flutter stable (developed with **Flutter 3.50.1 / Dart 3.14.0**; `pubspec.yaml` requires Dart `^3.14.0`).
- Run `flutter doctor` and resolve any issues for your target platform.
- **Linux desktop:** Flutter Linux toolchain and dependencies, including `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, and `libsecret-1-dev` for secure storage.
- **Android:** Android SDK and a compatible JDK (Java 17 is configured by the project).

### Clone and Install Dependencies

```bash
git clone https://github.com/ElsaidAtif14/Downly.git
cd Downly
flutter pub get
```

## ▶️ Run & Build

### Entry Points & Android Flavors

The selected entry point determines which Firebase configuration is used:

| Environment | Entry point | Android flavor | Application ID |
| --- | --- | --- | --- |
| Development | `lib/main_dev.dart` | `Development` | `com.example.downly.dev` |
| Production | `lib/main.dart` | `Production` | `com.example.downly` |

Development initializes Firebase only on Android; Linux, Web, Windows, macOS, and iOS skip Firebase for now. Production initializes Firebase on configured supported platforms and skips Linux.

### Run

```bash
flutter devices
flutter run -d linux -t lib/main_dev.dart
flutter run -d linux -t lib/main.dart
flutter run -d YOUR_DEVICE_ID --flavor Development -t lib/main_dev.dart
flutter run -d YOUR_DEVICE_ID --flavor Production -t lib/main.dart
```

Replace `YOUR_DEVICE_ID` with a connected Android device or emulator ID from `flutter devices`.

### Build

```bash
flutter build apk --debug --flavor Development -t lib/main_dev.dart
flutter build apk --debug --flavor Production -t lib/main.dart
flutter build linux --debug -t lib/main_dev.dart
flutter build web -t lib/main_dev.dart
```

> [!NOTE]
> Linux and Web debug builds are validated locally. Android release builds currently use the debug signing configuration; production signing is not configured yet.

## 🧪 Testing & Code Quality

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The test suite covers startup/onboarding routing and persistence, responsive shell behavior, onboarding layouts, mobile flows, DI/storage, and theme persistence.

## 🌿 Git Development Workflow

| Branch | Purpose |
| --- | --- |
| `main` | Stable, verified releases only |
| `develop` | Integration branch for ongoing development |
| `feature/<name>` | New features branched from `develop` |
| `fix/<name>` | Bug fixes branched from `develop` |
| `docs/<name>` | Documentation work branched from `develop` |

- Never work directly on `main` or `develop`; create a task branch from an up-to-date `develop`.
- Use descriptive conventional commit messages: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`.
- Push task branches to `origin` and open a Pull Request into `develop` for review.
- Promote only verified releases to `main`.
- Never force-push or rewrite shared branch history.
- Follow the repository engineering standards in [`AGENTS.md`](AGENTS.md).

## 🔒 Security Notes

- Never commit secrets, API keys, tokens, signing passwords, keystores, or local environment files.
- Generated build output, IDE files, local SDK paths, and signing/secret files are ignored by `.gitignore`.
- Ordinary preferences use `AppPreferences` (`SharedPreferences`); sensitive values are intended for `SecureStorageService` when sensitive storage is introduced.
- Do not store secrets in source code, assets, or ordinary preferences.
- If you discover a security issue, report it privately to the repository owner through GitHub rather than posting sensitive details in a public issue.

## 🗺️ Development Roadmap

- [ ] Connect a real download engine with explicit capability flags (`canPause`, `canResume`) and keep `DownloadStatus` distinct from optional download phases.
- [ ] Implement URL analysis, media extraction, and stream resolution.
- [ ] Add queue scheduling/execution and persistent download, history, and playlist storage.
- [ ] Add filesystem integration, destination selection, and file-opening actions.
- [ ] Wire Settings options to the engine.
- [ ] Add secure credential storage when a feature requires it.
- [ ] Configure production signing and validate Windows, iOS, macOS, and Web as targets are chosen.
- [ ] Add verified Desktop/Mobile screenshots and expand accessibility validation.

## 📄 License

No license has been selected yet. The repository does not contain a `LICENSE` file, which means the project is all rights reserved by default. Choose and add an appropriate license before distributing the project or accepting external contributions.
