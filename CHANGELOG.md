# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [a77194d] - 2026-12-30 22:14:58 IST

- **Progression**: `dcf9751` --> `4ae9b36` --> `a77194d`
- **Old Commit Hash**: `dcf9751`
- **New Commit Hash**: `a77194d`
- **Timestamp (IST)**: `2026-12-30 22:14:58 IST`
- **Commit Message**: `feat(api): add 32-plant database, Pl@ntNet API identification, and safety education`

### Progression Summary
Expanded `assets/data/plants.json` from 18 to 32 common houseplants and garden plants with scientific names, dangerous parts, and per-pet toxicity.
Added `PlantIdentificationService` (`plant_identification_service.dart`) integrating the Pl@ntNet Identify API v2 (`my-api.plantnet.org`) with confidence scores, error handling, and unconfigured/uncertain state handling (never fabricating results).
Added **Pet & plant safety basics** educational card on `HomeScreen`, optional Pl@ntNet API key configuration in `PreferencesService` & Settings, and updated `README.md`.
Expanded `test/widget_test.dart` covering the 32-plant database and `PlantIdentificationService`; `flutter analyze` found no issues and `flutter test` passed (15/15).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-30__21-02-37.log` covers this session.
`setup/keylogger/Windows/klog_main.exe`, `apk/plant_safe_pet-1.0.0.apk`, and the `.log` files remain untracked and excluded from the commit.

---

## [dcf9751] - 2026-12-30 21:23:09 IST

- **Progression**: `abcbedc` --> `5ddefba` --> `dcf9751`
- **Old Commit Hash**: `abcbedc`
- **New Commit Hash**: `dcf9751`
- **Timestamp (IST)**: `2026-12-30 21:23:09 IST`
- **Commit Message**: `docs(readme): add full PlantSafePet project documentation`

### Progression Summary
Updated `README.md` with the complete PlantSafePet project specification: App Name, Description, Five Main Features, Sequence of Coding, Technical Aspects, Outcomes, End-User Distribution, Workflow, and Future Enhancements.
Kept the Running, Testing, and Release Builds sections in `README.md`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-30__21-02-37.log` covers this session, recording the APK/localhost request and pasting the full PlantSafePet documentation with `commit these in README.md`.
`setup/keylogger/Windows/klog_main.exe`, `apk/plant_safe_pet-1.0.0.apk`, and the `.log` files remain untracked and excluded from the commit.

---

## [abcbedc] - 2026-12-30 21:16:14 IST

- **Progression**: `747c41f` --> `787d75f` --> `abcbedc`
- **Old Commit Hash**: `747c41f`
- **New Commit Hash**: `abcbedc`
- **Timestamp (IST)**: `2026-12-30 21:16:14 IST`
- **Commit Message**: `docs(readme): document PlantSafePet features, structure, and build steps`

### Progression Summary
Added unit and widget tests in `Source-Code/test/widget_test.dart` covering `PetType.fromStorageValue`, `PlantDatabase.search` (aliases & symptoms), and `ScanScreen` unknown-plant handling.
Verified release builds for Web (`flutter build web --release`) and Android (`flutter build apk --release`, `48.2 MB`), and copied the APK to `apk/plant_safe_pet-1.0.0.apk` (kept untracked).
Updated `README.md` with PlantSafePet features, project structure, and run/test/build instructions; `flutter analyze` found no issues and `flutter test` passed (14/14).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-30__21-02-37.log` is the latest session log covering the test additions, Web/Android release build verification, README review, and `commit these files` prompts.
`setup/keylogger/Windows/klog_main.exe`, `apk/plant_safe_pet-1.0.0.apk`, and the `.log` files remain untracked and excluded from the commit.

---

## [747c41f] - 2026-12-30 21:04:27 IST

- **Progression**: `5cb150b` --> `94d3b05` --> `747c41f`
- **Old Commit Hash**: `5cb150b`
- **New Commit Hash**: `747c41f`
- **Timestamp (IST)**: `2026-12-30 21:04:27 IST`
- **Commit Message**: `feat(polish): add favorite plants, safety reminders, and improved loading/error UI`

### Progression Summary
Added `FavoritesService` (`favorites_service.dart`), favorite heart toggle on `PlantDetailScreen`, and a **Favorite plants** section on `HomeScreen` synced via `AppShell`.
Added `ReminderSettings` (`preferences_service.dart`), a **Safety reminders** card on `HomeScreen`, and a **Notification & reminder settings** bottom sheet with persistent switches.
Improved loading and error recovery in `SearchScreen` (offline load error card with **Try again** button) and `ScanScreen` (inline `Checking...` feedback).
Expanded `test/widget_test.dart` covering `FavoritesService` and `ReminderSettings`; `flutter analyze` found no issues and `flutter test` passed (11/11).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-30__21-02-37.log` is the newest session log, following `2026-12-30__20-01-21.log`.
It covers the favorite plants, safety reminders & notification settings, UI/error polish, and `commit these files` prompts.
`setup/keylogger/Windows/klog_main.exe` and the `.log` files remain untracked and excluded from the commit.

---

## [5cb150b] - 2026-12-30 20:51:55 IST

- **Progression**: `3444897` --> `075ade9` --> `5cb150b`
- **Old Commit Hash**: `3444897`
- **New Commit Hash**: `5cb150b`
- **Timestamp (IST)**: `2026-12-30 20:51:55 IST`
- **Commit Message**: `feat(history): save search and scan results locally with date and safety status`

### Progression Summary
Connected `ScanScreen` plant identification with `ToxicityChecker` (`Dogs`, `Cats`, `Birds`) and added pet-safe plant recommendations (`PlantDatabase.safeAlternativesFor`).
Enhanced `EmergencyScreen` with 5 immediate first-aid steps, veterinary contact guidance (ASPCA & Pet Poison Helpline), and quick suspected-plant lookup (`Autocomplete<Plant>`).
Added `HistoryEntry` (`history_entry.dart`) and `HistoryService` (`history_service.dart`) using `shared_preferences` to save search and scan results locally with date and safety status, displayed under **Recent checks** on `HomeScreen`.
Expanded `test/widget_test.dart` covering scan toxicity integration, pet-safe alternatives, emergency lookup, and local history; `flutter analyze` found no issues and `flutter test` passed (9/9).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-30__20-01-21.log` is the newest session log, following `2026-12-30__19-36-14.log` and `2026-12-29__15-01-38.log`.
It covers the scan-toxicity integration, pet-safe alternatives, emergency screen & suspected-plant lookup, local history, and `commit all these files` prompts.
`setup/keylogger/Windows/klog_main.exe` and the `.log` files remain untracked and excluded from the commit.

---

## [3444897] - 2026-12-29 15:00:02 IST

- **Progression**: `94c3dbc` --> `b8a844e` --> `3444897`
- **Old Commit Hash**: `94c3dbc`
- **New Commit Hash**: `3444897`
- **Timestamp (IST)**: `2026-12-29 15:00:02 IST`
- **Commit Message**: `feat(scan): add camera and gallery image selection, dangerous parts, and per-pet symptoms`

### Progression Summary
Added `dangerousParts` (leaves, flowers, seeds, roots, stems, sap, pollen) and `symptomsByPet` (Dogs, Cats, Birds) to `Plant`, `assets/data/plants.json`, and `PlantDetailScreen`.
Added `image_picker: ^1.1.2` (`pubspec.yaml`, `pubspec.lock`) and `PlantImagePickerService` (`image_picker_service.dart`) for cross-platform camera and gallery selection.
Updated `ScanScreen` (`scan_screen.dart`) with **Take photo**, **Choose from gallery**, `Image.memory` preview, **Clear** / **Retake photo** actions, and error `SnackBar` handling.
Expanded `test/widget_test.dart` covering dangerous parts, per-pet symptoms, and camera/gallery selection; `flutter analyze` found no issues and `flutter test` passed (8/8).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-29__14-31-24.log` covers this session, recording the Dangerous Plant Parts, Symptoms Information, Camera Integration, and `commit these files` prompts.
`setup/keylogger/Windows/klog_main.exe` and the `.log` files remain untracked and excluded from the commit.

---

## [94c3dbc] - 2026-12-29 14:47:30 IST

- **Progression**: `beaf75a` --> `8cee809` --> `94c3dbc`
- **Old Commit Hash**: `beaf75a`
- **New Commit Hash**: `94c3dbc`
- **Timestamp (IST)**: `2026-12-29 14:47:30 IST`
- **Commit Message**: `feat(toxicity): add ToxicityChecker, PlantDetailScreen, and search autocomplete`

### Progression Summary
Upgraded `SearchScreen` with Material 3 `Autocomplete<Plant>` matching common names, scientific names, aliases, and symptoms, plus live filtering of matching database cards.
Added `PlantDetailScreen` (`plant_detail_screen.dart`) displaying plant name, botanical visual header, italic scientific name, description, identification details, and per-pet toxicity breakdown.
Added `SafetyLevel.unknown` (`app_styles.dart`) and `ToxicityChecker` (`toxicity_checker.dart`) to check plant safety separately for Dogs, Cats, and Birds (`Safe`, `Toxic`, or `Unknown`).
Expanded `test/widget_test.dart` covering autocomplete filtering, `PlantDetailScreen`, and `ToxicityChecker`; `flutter analyze` found no issues and `flutter test` passed (7/7).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-29__14-31-24.log` (5,106 bytes) is the newest session log, following `2026-12-29__13-03-09.log` (201 bytes).
It covers the Plant Search, Plant Details, Toxicity Checker, and `commit these files` prompts in this session.
`setup/keylogger/Windows/klog_main.exe` and the `.log` files remain untracked and excluded from the commit.

---

## [beaf75a] - 2026-12-29 12:59:09 IST

- **Progression**: `bd6e4dc` --> `7b93187` --> `beaf75a`
- **Old Commit Hash**: `bd6e4dc`
- **New Commit Hash**: `beaf75a`
- **Timestamp (IST)**: `2026-12-29 12:59:09 IST`
- **Commit Message**: `feat(db): add offline plant database and live search with navigation, home, and pet selection`

### Progression Summary
Added responsive `AppShell` navigation (`NavigationBar` on mobile, `NavigationRail` on wide screens) for Home, Scan, Search, and Emergency screens.
Built the Home Dashboard (`home_screen.dart`) with welcome banner, `Dogs` / `Cats` / `Birds` pet selection persisted via `PreferencesService` (`shared_preferences`), scan CTA, and safety guide.
Created the structured offline plant database (`assets/data/plants.json`, 18 plants) with `Plant` model and `PlantDatabase` service (`plant_database.dart`).
Wired `SearchScreen` with live search, pet/safety filters, and detail bottom sheets; `flutter analyze` found no issues and `flutter test` passed (6/6).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-29__12-01-16.log` (3,820 bytes) grew from 3,170 bytes since the previous commit, recording the Navigation, Home Dashboard, Pet Selection, and Plant Database prompts copied from Notepad into VS Code.
It ends with typing `commit all these file into ` and pasting the GitHub repository URL (`https://github.com/aparnavijayan-lang/mobileapp-2.git`) at `2026-12-29T12:54:55`.
This aligns directly with the `beaf75a` commit; `setup/keylogger/Windows/klog_main.exe` and the `.log` file remain untracked and excluded.

---

## [bd6e4dc] - 2026-12-29 12:46:29 IST

- **Progression**: `1f734ec` --> `c21d4ad` --> `bd6e4dc`
- **Old Commit Hash**: `1f734ec`
- **New Commit Hash**: `bd6e4dc`
- **Timestamp (IST)**: `2026-12-29 12:46:29 IST`
- **Commit Message**: `feat(theme): add modern green-and-white Material 3 theme and styles`

### Progression Summary
Added modular Material 3 green-and-white theme files under `Source-Code/lib/theme/`: `app_colors.dart`, `app_typography.dart`, `app_styles.dart`, and `app_theme.dart`.
Defined light and dark botanical color schemes (`#2E7D32` primary, white/sage light surfaces, charcoal dark surfaces), semantic pet-safety colors (`safe`, `caution`, `toxic`), and offline system-font typography.
Added reusable spacing, radius, `SafetyStyle`, and card/highlight/badge decoration helpers plus component themes across `AppTheme.light` and `AppTheme.dark`.
Updated `lib/main.dart` to apply the theme with a clean badge preview shell and expanded `test/widget_test.dart`; `flutter analyze` found no issues and `flutter test` passed (2/2).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-29__12-01-16.log` (3,170 bytes) grew from 2,802 bytes since the previous commit, confirming active logging across Notepad and VS Code (`mobile app2`).
Entries starting at `2026-12-29T12:41:28` record copying the App Theme prompt from Notepad and pasting it into VS Code at `12:42:36`.
Later entries at `2026-12-29T12:43:48` and `12:46:06` show selecting the next prompt draft in Notepad (with an undo) and typing `commit` to trigger this checkpoint.
This matches the `PlantSafePet` theme commit; `setup/keylogger/Windows/klog_main.exe` and the `.log` file remain untracked and excluded.

---

## [1f734ec] - 2026-12-29 12:41:33 IST

- **Progression**: `51b263f` --> `cf3f543` --> `1f734ec`
- **Old Commit Hash**: `51b263f`
- **New Commit Hash**: `1f734ec`
- **Timestamp (IST)**: `2026-12-29 12:41:33 IST`
- **Commit Message**: `chore(config): configure dependencies, assets, and platform settings`

### Progression Summary
Added `shared_preferences: ^2.5.3` (resolved `2.5.6`) for offline-first persistence on Android and Web and removed unused `cupertino_icons` in `Source-Code/pubspec.yaml` and `pubspec.lock`.
Created `Source-Code/assets/images/.gitkeep` and `Source-Code/assets/data/.gitkeep` and registered both directories under `flutter: assets:`.
Enabled `android:enableOnBackInvokedCallback="true"` in `AndroidManifest.xml` while keeping no `INTERNET` permission in the main manifest.
Updated Web `theme_color` / `background_color` (`web/manifest.json`) and `<meta name="theme-color">` (`web/index.html`) to `#2E7D32`; `flutter analyze` found no issues and `flutter test` passed (1/1).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-29__12-01-16.log` (2,802 bytes) grew from 2,314 bytes since the previous commit, confirming the keylogger is still logging in VS Code (`mobile app2`) and Notepad.
The new entries starting at `2026-12-29T12:39:28` show copying the App Configuration instruction from Notepad and pasting it into VS Code.
They also record a cancelled `git clone` typing attempt and finally typing `commit` to trigger this checkpoint.
This matches the `PlantSafePet` configuration commit; `setup/keylogger/Windows/klog_main.exe` and the `.log` file remain untracked and excluded.

---

## [51b263f] - 2026-12-29 12:34:12 IST

- **Progression**: `050b375` --> `51b263f`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `51b263f`
- **Timestamp (IST)**: `2026-12-29 12:34:12 IST`
- **Commit Message**: `chore(setup): initialize PlantSafePet Flutter project in Source-Code`

### Progression Summary
Scaffolded the `plant_safe_pet` Flutter application (`android` and `web` platforms, `com.example.plant_safe_pet`) inside `Source-Code/`.
Configured the `PlantSafePet` display name and description across `AndroidManifest.xml`, `web/index.html`, `web/manifest.json`, and `pubspec.yaml`.
Added a minimal Material 3 light/dark starter app (`lib/main.dart`) and updated `test/widget_test.dart`; `flutter analyze` found no issues and `flutter test` passed (1/1).
Preserved all existing template configurations and restored `Source-Code/README.md` untouched (33 new files added).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-29__12-01-16.log` (2,314 bytes) covers this session starting at `2026-12-29T12:01:16` in VS Code (`mobile app2`) and Notepad (`1. Project Setup`).
It records changing into `Common-Template`, checking `git status`, and setting and verifying the `origin` remote URL with `git remote -v`.
It also captures copying/pasting the Step 1 audit prompt from `PROMPT.md`, drafting and pasting the `PlantSafePet` project setup request from Notepad, and typing `commit`.
This aligns directly with the `PlantSafePet` setup commit; `setup/keylogger/Windows/klog_main.exe` and the `.log` file were intentionally left untracked.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
