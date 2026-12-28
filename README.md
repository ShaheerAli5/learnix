# Learnix

**Learn Smarter with AI** — A Flutter study assistant with AI chat, notes, document scanning, quizzes, flashcards, and a study planner.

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

### Local development checks

```bash
flutter analyze
flutter test
```

The mobile client includes UI and simulated flows as described above. Real AI, OCR, sign-in and subscription behavior depends on the configured and authorized services; live deployment was not verified during this documentation update.

## Configuration

- **Package name:** `com.learnix.app`
- **API base URL:** `lib/core/constants/app_constants.dart`
- **Backend:** Node.js + Express + Prisma + PostgreSQL


## Tech Stack

Flutter · Riverpod · GoRouter · Dio · Material 3 · Google Fonts · Syncfusion PDF · flutter_markdown

## License

This project is not published to pub.dev. No root LICENSE file was found in the inspected repository; do not assume redistribution permission.
