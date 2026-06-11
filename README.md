# CertCoach

AI-free, gamified certification-prep app (PRD: *CertCoach Private App*). First
module: **AZ-900 Microsoft Azure Fundamentals**. Built as a multi-certification
learning engine — new modules (AZ-104, AZ-204, TOGAF, …) are added as JSON data
only, no engine changes.

Stack: **Flutter** + **Riverpod** + **go_router**. Content from bundled JSON.
Persistence behind repository interfaces (local now, Firebase later).

## Status — all PRD phases implemented

| Phase | Scope | State |
|-------|-------|-------|
| 1 | Setup, auth, profile, theme, router | ✅ Firebase Auth (Google) + Firestore |
| 2 | Content JSON model, AZ-900 loading | ✅ |
| 3 | Lesson viewer, Quiz engine, Progress | ✅ |
| 4 | Learning Feed, Daily Missions, Flashcards (SRS) | ✅ |
| 5 | Mock Exam, Weakness Hunter, Readiness Meter | ✅ |
| 6 | Skill Tree, Boss Fight, XP/Badge/Streak/Level | ✅ |
| 7 | Scenario Labs, Architecture Builder | ✅ |
| 8 | Analytics, Career Mode, interactive diagrams | ✅ |

Features:
- **Login** — Firebase Google Sign-In (web popup / mobile google_sign_in v7).
- **Home** — readiness meter, streak, XP, level bar, today's mission (engine),
  continue-learning, Practice grid.
- **Learning Feed** — vertical full-screen mixed cards (lesson, mini quiz,
  flashcard, scenario, tip, treasure), weighted per §37, weak-topic biased;
  bookmark + inline answering + XP treasure.
- **Courses / Lessons** — sections, content blocks, Explain-Like-I'm-5 analogies,
  clickable diagrams.
- **Quiz engine** — explanation per answer, scored result.
- **Flashcards** — spaced repetition (§36: Again/Hard/Good/Easy → 10m/1d/3d/7d),
  due-date queue.
- **Mock Exam** — timer, flag, question grid, review, per-topic breakdown saved.
- **Battle Mode** — 60s rapid quiz, personal best.
- **Skill Tree + Boss Fight** — unlocking nodes, 3-life mastery challenge.
- **Scenario Labs** — real-world decision questions.
- **Architecture Builder** — pick services to satisfy a requirement, rule-checked.
- **Career Mode** — XP-driven career ladder / journey map.
- **Gamification** — XP, levels (§20 names), badges, streaks, treasure.
- **Progress / Analytics** — readiness %, weekly summary, per-topic Weakness
  Hunter bars, badge gallery.
- **Persistence** — all progress synced to Firestore (`users/{uid}`); survives
  reinstall.

### Content

AZ-900 module covers all 7 exam domains: **7 sections · 23 lessons · 56 quiz
questions · 38 flashcards · 10 scenarios**. Content is original (own wording of
public AZ-900 facts), structured along the standard exam objectives. Add another
certification by dropping a new `assets/data/certifications/<id>/` folder — no
code changes.

> Simplified vs PRD: Architecture Builder uses a fixed challenge set (no free
> drag-canvas); Career/Journey is a single ladder view; diagrams cover the two
> bundled diagramIds.

## Run

```bash
flutter pub get
flutter run            # device/emulator
flutter run -d chrome  # web
flutter test           # unit tests (readiness + progress math)
```

## Architecture

```
lib/
  app/        router.dart · theme.dart · providers.dart (Riverpod wiring)
  core/
    models/        certification · lesson · question · flashcard · scenario · progress · app_user · enums
    repositories/  content · auth · progress  (interfaces + local impls)
    utils/         readiness.dart  (PRD §35 formula)
    widgets/       readiness_meter.dart
  features/   auth · home · courses · lessons · quiz · progress · profile · shell
assets/data/certifications/az_900/   certification · lessons · questions · flashcards · scenarios (JSON)
```

Content is keyed by `certificationId`. To add AZ-104: drop a new
`assets/data/certifications/az_104/` folder, register it in `pubspec.yaml`, set
the id on `ContentRepository` — no code changes.

## Firebase (active)

Backend is **Firebase Auth (Google) + Firestore**, wired via
`FirebaseAuthRepository` and `FirestoreProgressRepository`. Toggle
`useFirebase` in `app/providers.dart` to `false` to run fully offline on the
local repositories instead.

Web sign-in uses the Firebase popup flow; mobile uses `google_sign_in` v7.

### Required Firestore security rules

Console → Firestore → Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
      match /{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
    }
  }
}
```

### Android (when targeting devices)
Add the debug/release **SHA-1** fingerprint to the Firebase Android app, then
re-download `google-services.json`. Not needed for web.

Firestore stores progress under `users/{uid}`; splitting into PRD §32
sub-collections (`lessonProgress`, `quizResults`) is a future refinement.
