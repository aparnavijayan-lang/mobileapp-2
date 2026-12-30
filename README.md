# PlantSafePet

Offline-first Flutter mobile and web application that helps pet owners check whether houseplants and garden plants are safe for **Dogs**, **Cats**, and **Birds**.

## Key Features

- **Home Dashboard & Pet Selection:** Choose **Dogs**, **Cats**, or **Birds** (persisted locally via `shared_preferences`) to tailor safety notes, search filters, and reminders.
- **Offline Plant Database (`assets/data/plants.json`):** Bundled dataset with common names, scientific names, aliases, descriptions, identification tips, dangerous plant parts (`Leaves`, `Flowers`, `Seeds`, `Roots`, `Stems`, `Sap`, `Pollen`), and per-pet toxicity & symptoms.
- **Plant Search & Autocomplete:** Instant offline search by common name, scientific name, alias, or symptom, with pet and safety-level (`Pet Safe`, `Mild Caution`, `Toxic`) filter chips.
- **Camera & Gallery Scan:** Capture or select a plant photo (`image_picker`), run `ToxicityChecker` (`Safe`, `Mild Caution`, `Toxic`, or `Unknown` per pet), and view **Pet-safe alternatives** for non-safe plants.
- **Emergency Guidance:** Quick suspected-plant lookup, 5 immediate first-aid steps, and veterinary toxicology contact guidance (ASPCA Animal Poison Control & Pet Poison Helpline).
- **Favorites, History & Reminders:** Save favorite plants, review recent searches/scans with date and safety status, and configure local plant safety reminders.

## Project Structure

- `Source-Code/` — Flutter application (`android` & `web`)
  - `lib/models/` — `PetType`, `Plant`, `HistoryEntry`
  - `lib/services/` — `PlantDatabase`, `ToxicityChecker`, `PlantImagePickerService`, `HistoryService`, `FavoritesService`, `PreferencesService`
  - `lib/screens/` — `HomeScreen`, `ScanScreen`, `SearchScreen`, `PlantDetailScreen`, `EmergencyScreen`
  - `lib/theme/` — Material 3 green-and-white light & dark theme (`AppColors`, `AppTypography`, `AppStyles`, `AppTheme`)
  - `lib/widgets/` — responsive `AppShell` (`NavigationBar` on mobile, `NavigationRail` on wide screens)
- `assets/screenshots/` — development screenshots
- `apk/` — release build outputs
- `setup/` — project template, commit-progression skill, and keylogger utilities

## Running & Testing

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run
```

## Release Builds

```powershell
cd Source-Code
flutter build web --release
flutter build apk --release
```
