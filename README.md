# Learnix

**Learn Smarter with AI** — A production-ready Flutter study assistant with AI chat, notes, document scanning, quizzes, flashcards, and a study planner.

## Features

- **Authentication** — Splash, onboarding, login, register, forgot password, OTP, reset password
- **Home Dashboard** — Greeting, goals, progress, quick actions, recent activity
- **AI Chat** — Markdown messages, streaming simulation, copy/share, chat history
- **Notes** — Create/edit, tags, colors, pin/favorite, grid/list views
- **Scanner & OCR** — Document scan flow with text extraction actions
- **PDF Reader** — Viewer toolbar with AI actions (backend-ready)
- **Quiz & Flashcards** — Categories, timed sessions, swipe study mode
- **Study Planner** — Calendar, tasks, Pomodoro timer, statistics
- **Profile & Settings** — Theme (light/dark/system), subscription, notifications

## Architecture

Clean Architecture with **Riverpod** state management and **GoRouter** navigation:

```
lib/
├── core/           # Theme, constants, network, storage, widgets, routes
├── features/       # Feature modules (models, repositories, providers, screens)
├── l10n/           # Localization (English)
└── main.dart
```

## Getting Started

```bash
flutter pub get
flutter gen-l10n   # Auto-run via flutter pub get when generate: true
flutter run
```

## Configuration

- **Package name:** `com.learnix.app`
- **API base URL:** `lib/core/constants/app_constants.dart`
- **Mock API:** Enabled by default in `AppConfig` for frontend development

## Tech Stack

Flutter · Riverpod · GoRouter · Dio · Material 3 · Google Fonts · Syncfusion PDF · flutter_markdown

## License

Private project — not published to pub.dev.
