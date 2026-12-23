# FluxerStudy

**Study smarter. Go further.**  
An Android learning app by **ORVYN Labs**.

## Version 1.1 — AI Tutor
- Dedicated AI tutor screen and chat interface.
- Connected to the user's Vektor Cloud 5 Cloudflare Worker.
- OpenAI-compatible `POST /chat/completions` request format.
- Uses `openai/gpt-oss-120b`; the Worker keeps provider keys server-side.
- Conversation context is kept in memory for the current app session.
- Clear loading and error states. The Worker currently forces non-streaming responses.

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

## Next milestones
- Curriculum-aligned subject content and ВПР/ОГЭ/ЕГЭ practice.
- Image and document input for the tutor.
- Accounts and cloud progress sync.
- Voice conversations and OCR.

No provider API keys are stored in the Android application.
