# Bustani — Build, Clean & Environment Commands Guide

This guide documents all CLI shortcuts, IDE run configurations, environment resolution rules, and obfuscated release build workflows for **Bustani**.

Shortcuts are available in two forms:

- **`make <target>`** (`Makefile`) — works out of the box on macOS and Linux with zero setup.
- **`flutter <target>`** (`tool/flutter_shortcuts.zsh`) — optional `zsh` wrapper for `flutter build apk-stage`, `flutter clean-ios`, `flutter gen`, etc.

---

## 1. Quick Setup

`make` commands work immediately. Run `make` in the project root to print all available shortcuts:

```bash
make
```

To also enable the `flutter ...` shortcut syntax, add `tool/flutter_shortcuts.zsh` once to `~/.zshrc`:

```bash
echo 'source "'"$(pwd)"'/tool/flutter_shortcuts.zsh"' >> ~/.zshrc && source ~/.zshrc
```

All standard Flutter commands (`flutter run`, `flutter pub get`, `flutter test`, `flutter analyze`) continue to work normally.

---

## 2. Environment Selection (`dev`, `stage`, `prod`)

### Automatic Resolution Order (`Environment.current`)

`lib/core/env/environment.dart` resolves the active flavor at compile time in this priority order:

1. **`--dart-define=APP_ENV=<dev|stage|prod>`** — Explicit CLI or IDE override (highest priority).
2. **`FLUTTER_APP_FLAVOR`** — Injected automatically by Flutter when `--flavor <dev|stage|prod>` is used.
3. **Build Mode Fallback (`kReleaseMode`)** — Defaults to **`prod`** in release builds (`--release`) and **`dev`** in debug/profile builds (`flutter run`).

### Switching Environments in IDEs

- **Android Studio (`.run/*.run.xml`):**
  1. Pick **`Bustani (Dev)`**, **`Bustani (Stage)`**, or **`Bustani (Prod)`** from the top toolbar Run dropdown.
  2. Press **Run** (`Ctrl + R`) or **Debug** (`Ctrl + D`).
  3. When switching environments, press **Stop** (`Cmd + F2`) and **Run** again (`--dart-define` is compile-time, so Hot Reload / Hot Restart keeps the previous environment).
- **VS Code / Antigravity (`.vscode/launch.json`):**
  1. Open **Run and Debug** (`Cmd + Shift + D`).
  2. Pick **`Bustani (Dev)`**, **`Bustani (Stage)`**, or **`Bustani (Prod)`** and press **`F5`**.

> **Note (`envied`):** Values in `env/.env.{dev,stage,prod}` are compiled into `lib/core/env/env.g.dart` during code generation. Whenever you edit any `env/.env.*` file, run `make gen` before running or building.

---

## 3. Code Generation & Quality

| Make Command | Flutter Alias | Summary |
| :--- | :--- | :--- |
| `make gen` | `flutter gen` | Regenerate DI, JSON, Hive, and `envied` files |
| `make check` | — | Format code, run static analysis, and run tests |
| `make versions` | `flutter versions` | Print resolved iOS and Android versions (`versions.*` -> `version`) |

### Underlying commands

- **`make gen` / `flutter gen`** — Run after editing `@injectable` classes, models, or `env/.env.*`:
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```
- **`make check`** — Run before opening a PR or cutting a release:
  ```bash
  dart format . && flutter analyze && flutter test
  ```

---

## 4. Clean & iOS CocoaPods Shortcuts

Every iOS target runs `flutter pub get` **before** `pod install` so `ios/Flutter/Flutter.podspec` and `Generated.xcconfig` are always regenerated in the right order.

| Make Command | Flutter Alias | Summary |
| :--- | :--- | :--- |
| `make clean` | `flutter clean-all` | Quick Flutter build cache reset (~5s) |
| `make clean-ios` | `flutter clean-ios` | Reset Flutter + iOS Pods and reinstall (~30s) |
| `make clean-ios-deep` | `flutter clean-ios-deep` | Deep reset (+ Xcode DerivedData + Pod cache) |
| `make pods` | `flutter pods` | Sync pub packages and run `pod install` |
| `make pods-update` | `flutter pods-update` | Sync pub packages and `pod install --repo-update` |
| `make pods-clean` | `flutter pods-clean` | Wipe CocoaPods cache and reinstall pods |

### What each clean level runs

- **`make clean`** *(fast daily Dart/Flutter reset)*:
  ```bash
  flutter clean && flutter pub get
  ```
- **`make clean-ios`** *(standard iOS reset when native plugins change)*:
  ```bash
  flutter clean
  rm -rf ios/Pods ios/Podfile.lock ios/.symlinks ios/Flutter/Flutter.framework ios/Flutter/engine ios/Flutter/Flutter.podspec
  flutter pub get
  cd ios && pod install
  ```
- **`make clean-ios-deep`** *(use only when Xcode `DerivedData` or CocoaPods cache is corrupted)*:
  ```bash
  flutter clean
  rm -rf ios/Pods ios/Podfile.lock ios/.symlinks ios/Flutter/Flutter.framework ios/Flutter/engine ios/Flutter/Flutter.podspec ~/Library/Developer/Xcode/DerivedData/*
  flutter pub get
  cd ios && pod cache clean --all && pod install --repo-update
  ```

---

## 5. Release Build Shortcuts (`APK`, `AAB`, `IPA`, `iOS`)

All release build shortcuts automatically include Dart obfuscation and split debug symbols:

```bash
--release --obfuscate --split-debug-info=build/debug-info
```

### Staging (`stage` — QA & Internal Testing)

| Make Command | Flutter Alias | Artifact |
| :--- | :--- | :--- |
| `make apk-stage` | `flutter build apk-stage` | Android APK (`stage`) |
| `make aab-stage` | `flutter build aab-stage` | Android App Bundle `.aab` (`stage`) |
| `make ipa-stage` | `flutter build ipa-stage` | iOS `.ipa` archive (`stage`) |
| `make ios-stage` | `flutter build ios-stage` | Pre-build iOS before Xcode Archive (`stage`) |

### Production (`prod` — Google Play & App Store)

| Make Command | Flutter Alias | Artifact |
| :--- | :--- | :--- |
| `make apk-prod` | `flutter build apk-prod` | Android APK (`prod`) |
| `make aab-prod` | `flutter build aab-prod` | Android App Bundle `.aab` (`prod`) |
| `make ipa` / `make ipa-prod` | `flutter build ipa-prod` | iOS `.ipa` archive (`prod`) |
| `make ios-prod` | `flutter build ios-prod` | Pre-build iOS before Xcode Archive (`prod`) |

### Development (`dev` — Release Binary on Dev Backend)

| Make Command | Flutter Alias | Artifact |
| :--- | :--- | :--- |
| `make apk-dev` | `flutter build apk-dev` | Android APK (`dev`) |
| `make aab-dev` | `flutter build aab-dev` | Android App Bundle `.aab` (`dev`) |
| `make ipa-dev` | `flutter build ipa-dev` | iOS `.ipa` archive (`dev`) |
| `make ios-dev` | `flutter build ios-dev` | Pre-build iOS before Xcode Archive (`dev`) |

### Output Locations

- **Android APK:** `build/app/outputs/flutter-apk/app-release.apk`
- **Android App Bundle (`.aab`):** `build/app/outputs/bundle/release/app-release.aab`
- **iOS Archive (`.ipa`):** `build/ios/ipa/*.ipa`
- **Debug Symbol Maps (`.symbols`):** `build/debug-info/`

---

## 6. Understanding `--obfuscate` and `--split-debug-info=build/debug-info`

### `--obfuscate`
Renames Dart class, method, and field identifiers in the compiled AOT binary into short meaningless symbols so reverse-engineering tools cannot read internal class names or business logic from a decompiled APK or IPA. Flutter requires `--split-debug-info` whenever `--obfuscate` is enabled.

### `--split-debug-info=build/debug-info`
1. **Shrinks download size:** Strips Dart debugging and symbol tables out of the shipped APK, AAB, or IPA.
2. **Saves `.symbols` mapping files:** Writes symbol maps (such as `app.android-arm64.symbols` and `app.ios-arm64.symbols`) into `build/debug-info/` (already ignored by Git under `/build/` in `.gitignore`).
3. **Enables crash de-obfuscation (symbolication):** Translates unreadable obfuscated production crash stack traces back to real Dart file names and line numbers:
   ```bash
   flutter symbolize -i crash_stacktrace.txt -d build/debug-info/app.android-arm64.symbols
   ```
   Or upload `build/debug-info/` to **Firebase Crashlytics** for automatic crash de-obfuscation.

> **Important:** Each release build generates a unique symbol map. Archive `build/debug-info/` alongside every store release you publish.

---

## 7. Platform-Specific Versioning (`pubspec.yaml`)

`pubspec.yaml` supports independent iOS and Android version/build numbers with a shared top-level fallback:

```yaml
version: 1.0.0+1

versions:
  ios: 1.0.0+1
  android: 1.0.0+1
```

### Resolution Rules

- **iOS (`CFBundleShortVersionString` + `CFBundleVersion`):** Reads `versions.ios` (`<version>+<build>`), falling back to top-level `version` when `versions.ios` is omitted or empty.
  - Applied automatically in Xcode (`ios/Flutter/Versions.xcconfig`, `Runner` scheme pre-action, `Thin Binary` `Info.plist` sync, and `pod install`) as well as `make ipa*` / `make ios-*` and `flutter build ipa*` / `ios*`.
- **Android (`versionName` + `versionCode`):** Reads `versions.android` (`<version>+<build>`), falling back to top-level `version` when `versions.android` is omitted or empty.
  - Applied automatically in Gradle (`android/app/build.gradle.kts`) as well as `make apk-*` / `make aab-*` and `flutter build apk*` / `appbundle*`.
- **Inspect active versions:**
  ```bash
  make versions
  ```
