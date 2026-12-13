# Block Quest (Flutter Android Block Puzzle Game)

**Block Quest** is a 15-stage, level-based block puzzle game for Android built with Flutter using layered MVVM architecture (`domain`, `data`, `ui`), Material 3 dark arcade visuals, tactile drag-and-drop with thumb-offset lift, tap-to-place accessibility, and local star progression.

## Features
- **15 Handcrafted Stages (3 Chapters):**
  - *Chapter 1: Foundations* — Learn row/column clearing and multi-line combos.
  - *Chapter 2: Gem Hunt* — Collect embedded gem crystals by clearing their rows or columns.
  - *Chapter 3: Crystal Mastery* — Shatter 2-hit armored ice blocks and master high-score combos.
- **Tactile Controls:** Smooth drag-and-drop (floating piece lifted above your finger) with real-time placement ghost & line-clear highlights, plus accessible tap-to-select & tap-to-place support.
- **Responsive Android Layout:** Automatically adapts to phones, tablets, foldables, portrait, and landscape windows via `LayoutBuilder`.
- **Offline Persistence:** Unlocks, star ratings (1–3 stars), and best scores saved locally using `shared_preferences`.

## Project Structure
```text
lib/
├── main.dart
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/
├── domain/
│   ├── models/
│   └── use_cases/
└── ui/
    ├── core/
    └── features/
        ├── game/
        └── levels/
```

## Building the Android APK

### Option 1: Build Locally on PC / Android Studio
1. Ensure Flutter SDK (3.24+ / Dart 3.5+) and Android Studio / Android SDK are installed.
2. Restore Gradle wrapper binaries if missing:
   ```bash
   flutter create . --platforms=android --org com.puzzleforge --project-name block_quest
   ```
3. Install packages, verify static analysis & tests, and build the APK:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter build apk --release
   ```
   The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

### Option 2: Build Automatically in the Cloud (GitHub Actions)
This project includes `.github/workflows/android-apk.yml`. Push this folder to a GitHub repository (`main` or `master` branch) and GitHub Actions will automatically run `flutter analyze`, `flutter test`, and build `block-quest-release-apk` for download from the Actions tab.
