# Pomidora (v2.4.1)

A Flutter Pomodoro & focus productivity app built for students and deep-work learners, combining customizable focus sessions, habit tracking, gamified motivation, analytics, and native Android integrations.

## Key Features

- **Customizable Pomodoro Timer**: Focus, short break, and long break modes, custom duration presets, session tracking, and wakelock support.
- **Strict Focus / Lock Mode**: Android Screen Pinning / Kiosk integration with an emergency unlock flow and strict mode break notifications.
- **Auto Do Not Disturb (DND)**: Automatically toggles Android Do Not Disturb during focus sessions when permission is granted.
- **Task Management**: Create tasks with estimated Pomodoros, enforce mandatory task selection before focusing, and track automatic/manual completion.
- **Daily Habits, Mood & Journal**: Track daily habits, log daily mood, and write daily reflections alongside focus statistics.
- **Gamification**: Earn XP and level up, maintain daily streaks, unlock achievements, and grow unlockable plants in a Virtual Garden.
- **Social Leaderboard**: Weekly friends leaderboard powered by Firebase Firestore and shareable 6-character friend codes (`POM-XXXXXX`).
- **Ambient Sounds, Breathing & Mini-Games**: Built-in ambient focus audio, guided breathing exercises, and quick break mini-games.
- **Analytics Dashboard**: GitHub-style activity heatmap, weekly and category distribution charts, and hourly productivity insights.
- **Native Android Home Widget**: Live countdown `Chronometer` and daily stats widget (`PomidoraWidgetProvider`) kept synchronized via Kotlin & AlarmManager.
- **Localization & Themes**: Multi-language support (Uzbek, English, Russian) with Light and Dark themes.
- **Authentication & Cloud Sync**: Google Sign-In, Apple Sign-In, Guest Mode, and Cloud Firestore profile/stats synchronization.

## Tech Stack

- **Framework & Language**: Flutter, Dart (`>=3.5.0 <4.0.0`)
- **State Management**: Riverpod (`flutter_riverpod`)
- **Local Storage**: `hive`, `hive_flutter`, `shared_preferences`
- **Backend & Auth**: `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`, `sign_in_with_apple`
- **Charts, Audio & Notifications**: `fl_chart`, `audioplayers`, `flutter_local_notifications`, `timezone`, `flutter_timezone`, `wakelock_plus`, `permission_handler`
- **Native Android**: Kotlin (`MainActivity.kt`, `PomidoraWidgetProvider.kt`)

## Project Structure

```text
pomodoro_flutter/
├── lib/
│   ├── app.dart
│   ├── main.dart
│   ├── core/          # Constants, localization (l10n), theme, storage & sound services
│   ├── models/        # AppSettings, DailyLog, Habit, Task, UserProfile, VirtualPlant, Game models
│   ├── providers/     # Riverpod state notifiers (timer, tasks, habits, profile, settings, stats)
│   ├── screens/       # Timer, Tasks, Daily, Garden, Stats, Streak, Achievements, Leaderboard, Music, Breathe, Games, Settings, Auth, Onboarding
│   ├── services/      # Auth, Cloud Sync, Leaderboard, Lock Mode, DND, Home Widget & Notifications
│   └── widgets/       # Reusable charts, timer painter, glass cards, confetti & settings UI
├── android/
│   └── app/src/main/kotlin/uz/pomodorotimer/pomodoro_flutter/
│       ├── MainActivity.kt
│       └── PomidoraWidgetProvider.kt
└── test/              # Unit & widget tests
```

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/diyorbekmoydinov/pomidora-app.git
   cd pomidora-app
   ```

2. **Configure Firebase (Android)**
   - Copy the example template to `android/app/google-services.json`:
     ```bash
     cp android/app/google-services.json.example android/app/google-services.json
     ```
   - Replace the placeholder values in `android/app/google-services.json` with your own Firebase Android app configuration from the Firebase Console (the real `google-services.json` is gitignored).

3. **Install dependencies, test, and run**
   ```bash
   flutter pub get
   flutter test
   flutter run
   ```

> **Note on Release Signing:** `android/app/build.gradle.kts` reads release signing details from a gitignored `android/key.properties` file referencing your keystore (e.g. `.jks` / `.keystore`). Never commit keystores or `key.properties`.

## Privacy Policy

See [privacy_policy.md](privacy_policy.md) for privacy details.
