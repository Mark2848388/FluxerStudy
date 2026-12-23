# FluxerStudy

**Study smarter. Go further.**  
An Android learning app by **ORVYN Labs**.

## Current version
The first Flutter foundation includes a home dashboard, subject catalogue, local practice quiz, profile screen, and light/dark theme switching.

## Build
GitHub Actions generates the Android platform scaffolding, runs analysis and widget tests, builds a release APK, and uploads it as an artifact.

To build locally:
```bash
flutter create . --platforms=android --org com.orvynlabs
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Roadmap
- Real curriculum-aligned subject content and ВПР/ОГЭ/ЕГЭ practice.
- Accounts and cloud progress sync.
- AI tutor integration after the learning flows and backend are ready.
- OCR and voice features in later stages.

No feature is presented as AI-powered until its backend is connected and tested.
