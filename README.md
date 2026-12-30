# PlantSafePet

**Project Name:** PlantSafePet  
**Domain:** Pet and Animal Care  
**Purpose:** Making homes and gardens safer for pets through plant identification and toxicity awareness.

---

## 1. APP NAME

**PlantSafePet – Pet-Safe Plant Checker**

## 2. DESCRIPTION

PlantSafePet is a pet-care application designed to help pet owners identify plants and check whether they are safe or toxic for Dogs, Cats and Birds.

Users can photograph a houseplant, garden plant or bouquet using their mobile camera or gallery. The application provides plant identification, toxicity information, dangerous plant parts and possible symptoms.

It also recommends pet-safe plant alternatives and provides emergency guidance if a pet accidentally chews or comes into contact with a toxic plant.

## 3. FIVE MAIN FEATURES

1. **Plant Identification:** Identify plants using camera images or gallery uploads.
2. **Toxicity Checker:** Check whether plants are Safe, Toxic or Unknown for Dogs, Cats and Birds.
3. **Symptoms Information:** Display dangerous plant parts and possible symptoms associated with toxic plants.
4. **Pet-Safe Alternatives:** Recommend safer plant alternatives according to the selected pet.
5. **Emergency Guidance:** Provide quick instructions and veterinary guidance when a pet accidentally chews a plant.

## 4. SEQUENCE OF CODING

1. Project setup and configuration.
2. Application theme and UI design.
3. Navigation and home dashboard.
4. Pet selection module.
5. Plant database creation.
6. Plant search functionality.
7. Plant details screen.
8. Plant toxicity checking system.
9. Dangerous plant parts and symptoms.
10. Camera and gallery integration.
11. Plant identification functionality.
12. Scan results integration.
13. Pet-safe alternatives.
14. Emergency guidance module.
15. Emergency plant lookup.
16. Scan history.
17. Favourite plants.
18. Notification functionality.
19. UI improvements and responsiveness.
20. Unit and widget testing.
21. Bug fixing and performance improvements.
22. Final application testing and documentation.

## 5. TECHNICAL ASPECTS

**Frontend:**
- Flutter
- Dart
- Material Design 3
- Responsive UI

**Backend and Data Management:**
- Dart-based application logic
- Structured plant database
- Local data storage
- Optional plant identification API integration

**Device Features:**
- Camera integration
- Gallery image selection
- Local scan history
- Notifications where supported

**Development Tools:**
- Visual Studio Code
- Antigravity
- Git and GitHub
- Flutter SDK
- Android SDK

**Supported Platforms:**
- Android
- Web

## 6. OUTCOMES

- Helps pet owners identify potentially dangerous plants.
- Reduces the risk of accidental exposure to toxic plants.
- Provides toxicity information for Dogs, Cats and Birds.
- Helps users understand possible symptoms and dangerous plant parts.
- Suggests safer alternatives for household and garden plants.
- Provides quick emergency guidance and encourages timely veterinary assistance.

## 7. HOW IT REACHES THE END USER

1. The application is developed and tested using Flutter.
2. The completed application is built for Android and Web platforms.
3. The Android version is distributed through an APK file.
4. The Web version can be deployed using a web hosting platform.
5. Pet owners can access the application through their supported devices.
6. Users can photograph or search for plants and receive relevant safety information.

## 8. WORKFLOW

- **Step 1:** Open the PlantSafePet application.
- **Step 2:** Select the pet type – Dog, Cat or Bird.
- **Step 3:** Photograph a plant or upload an image from the gallery.
- **Step 4:** The application identifies the plant using the available identification system.
- **Step 5:** The plant information is checked against the toxicity database.
- **Step 6:** The application displays the safety status as Safe, Toxic or Unknown.
- **Step 7:** Users can view dangerous plant parts, symptoms and pet-safe alternatives.
- **Step 8:** If a pet has chewed a suspected toxic plant, users can open the Emergency Guide and follow veterinary guidance.

## 9. FEATURE ENHANCEMENT

Future improvements planned for PlantSafePet include:

- AI-powered plant identification with improved accuracy.
- Expanded plant toxicity database.
- Multilingual support for better accessibility.
- Location-based veterinary hospital information.
- Emergency veterinary contact integration.
- Cloud-based user accounts and data synchronisation.
- Improved notifications and personalised safety reminders.
- Community-based plant safety information sharing.
- More detailed plant information with images and references.

---

## Running & Testing

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run
```

### Plant Identification API (Optional)

Photo identification uses the **Pl@ntNet Identify API v2**. Configure your API key either:
- In-app via **Home → Safety reminders → Settings (tune icon) → Pl@ntNet API Key**, or
- At build/run time:
  ```powershell
  flutter run --dart-define=PLANTNET_API_KEY=YOUR_KEY
  ```

## Release Builds

```powershell
cd Source-Code
flutter build web --release
flutter build apk --release
```
