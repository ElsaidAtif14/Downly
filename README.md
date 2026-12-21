# Downly

Downly is a Flutter media download manager interface for desktop and mobile. The current repository implements the application shell, responsive screens, onboarding, theming, and storage foundations. It is a UI/prototype stage project: media extraction, downloading, and queue execution are not connected yet.

## Project Goals

- Provide a clean interface for saving videos, audio, and playlists for offline use.
- Support both desktop and phone form factors with layouts adapted to each platform.
- Keep application preferences and onboarding state persistent across launches.
- Provide a solid Flutter architecture for connecting a real download engine later.

## Current Implementation Status

### Implemented UI/prototype functionality

- **Responsive shells**
  - Desktop Shell and Mobile Shell selected from the current platform and viewport width.
  - Android phones use the Mobile Shell.
  - Linux Desktop uses the Desktop Shell at normal desktop widths.
  - Android tablets and narrow Linux windows follow the existing width-based shell behavior.
- **Startup experience**
  - Splash screen and four-step onboarding on Android phones and Linux at any window width.
  - Skip and Get Started both persist completion using the existing `downly.onboarding.completed` preference.
  - Subsequent launches show Splash and then open the appropriate Home/Dashboard without repeating onboarding.
  - Android tablets currently bypass the startup gate.
- **Screens and navigation**
  - Desktop: Dashboard, Media Details, Downloads, Queue, History, Playlists, and Settings.
  - Mobile: Home, Media Details, Downloads, Queue, History, and Settings.
  - Mobile Empty & Error States gallery route: `/mobile/empty-error-states`.
  - Local navigation and UI controls for filters, tabs, sheets, and dialogs.
- **Theme**
  - Light, Dark, and System theme modes with a default of Dark.
  - Theme selection persisted under `downly.theme.mode`.
- **Storage and dependency injection**
  - Centralized dependency registration with `get_it`.
  - Typed SharedPreferences access through `AppPreferences`.
  - Onboarding and theme stores backed by SharedPreferences.
  - `SecureStorageService` wrapper around `flutter_secure_storage`; no sensitive values are stored yet.
- **Presentation assets**
  - Splash and onboarding artwork under `assets/images/`.

### Not connected yet

The following are currently presentation/prototype behavior and must not be treated as working download features:

- URL analysis, media extraction, and stream resolution.
- Real downloading, transfer progress, pause/resume/retry actions, or queue execution.
- File system access, destination folder selection, or opening downloaded files.
- Persistent download history or playlist data.
- Applying most Settings options to a real engine.
- Secure storage of credentials or tokens (the service exists, but no keys/values are stored yet).
- GitHub link and update-check actions in Settings (currently unavailable placeholders).
- Production release signing; Android release builds currently use the debug signing configuration.

Most screens use sample data and clearly label interactions as sample-only.

## Supported Platforms

| Platform | Status |
| --- | --- |
| Android phones | Primary mobile target. Mobile Shell with Splash and onboarding. |
| Linux Desktop | Primary desktop target. Desktop Shell at normal widths and Mobile Shell below 600px, with Splash and onboarding regardless of width. Linux release build is verified. |
| Android tablets | Uses the existing width-based Desktop Shell; startup gate is bypassed. |
| Windows | Desktop Shell and window sizing are implemented and shell-tested; Splash/onboarding gate is not enabled. Not release-validated here. |
| iOS, macOS, web | Flutter platform scaffolding exists, but these are not validated primary targets. |

## Tech Stack and Architecture

- **Framework:** Flutter 3.50.1 / Dart 3.14.0
- **UI:** `material_ui`
- **Dependency injection:** `get_it`
- **Preferences:** `shared_preferences`
- **Secure storage wrapper:** `flutter_secure_storage`
- **Desktop window management:** `window_manager`

Project layout:

```text
lib/
  app/          App shell, theme, navigation and shell selection
  core/         DI, preferences/secure storage, theme tokens, shared widgets
  features/     Dashboard, media details, downloads, queue, history,
                playlists, settings, onboarding, splash, empty/error states
test/           Widget and unit tests
assets/images/  Splash, onboarding, and sample media artwork
```

Startup routing is handled by `lib/app/app.dart` and `lib/features/onboarding/startup_gate.dart`. The gate receives an `enabled` flag: Android phones and Linux windows at every width use the splash/onboarding flow, while Android tablets and other platforms keep their existing behavior.

## Setup and Run

### Prerequisites

- Flutter stable with Dart `^3.14.0` (developed with Flutter 3.50.1 / Dart 3.14.0).
- Run `flutter doctor` and resolve issues for your target platform.
- Linux desktop builds require the Flutter Linux toolchain and dependencies, including `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, and `libsecret-1-dev` for secure storage.
- Android builds require the Android SDK and a compatible JDK (Java 17 is configured by the project).

### Clone and install dependencies

```bash
git clone https://github.com/ElsaidAtif14/Downly.git
cd Downly
flutter pub get
```

### Run

```bash
# Linux Desktop
flutter run -d linux

# Android device/emulator (replace with your device id from `flutter devices`)
flutter run -d <device-id>
```

### Build

```bash
# Linux release bundle
flutter build linux

# Android build (debug-signed in the current project configuration)
flutter build apk
```

## Testing

Run the same checks used for changes to the project:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The test suite covers startup/onboarding routing and persistence, responsive shell behavior, onboarding layouts, mobile flows, DI/storage, and theme persistence.

## Repository Notes

- Generated build output, IDE files, local SDK configuration, and signing/secret files are ignored.
- Do not commit keystores, signing passwords, API keys, tokens, or local environment files.
- Onboarding and theme persistence use SharedPreferences; secrets should use `SecureStorageService` when sensitive storage is introduced.
- No license has been added to this repository yet.
