# TAU-CSC 307 Holiday Practical Assignment

- **Full Name:** Joshua Olasubomi Adeosun
- **Matric Number:** 24/10MSS068
- **Department:** Software Engineering
- **Flutter Version:** 3.50.1 (Dart 3.14.0, stable channel)

## Selected Projects

As a Software Engineering student, two applications were implemented for this submission:

1. **`app1_profile_card/`** — Student Digital ID & Profile Card
2. **`app4_notes_app/`** — Offline Notes & Task Manager

## Repository Structure

```text
.
├── README.md
├── app1_profile_card/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/student_profile.dart
│   │   ├── screens/profile_screen.dart
│   │   ├── theme/app_theme.dart
│   │   └── widgets/
│   │       ├── contact_tile.dart
│   │       ├── profile_header.dart
│   │       └── section_card.dart
│   └── screenshots/
└── app4_notes_app/
    ├── lib/
    │   ├── main.dart
    │   ├── models/note.dart
    │   ├── screens/
    │   │   ├── note_editor_screen.dart
    │   │   └── notes_home_screen.dart
    │   ├── services/notes_storage.dart
    │   ├── theme/app_theme.dart
    │   └── widgets/note_card.dart
    └── screenshots/
```

## App 1: Student Digital ID & Profile Card

Displays a responsive student ID card with avatar initials, full name, matric number, department, faculty, level, bio, interests, contact cards (email, phone, GitHub handle) with tap-to-copy feedback, and a Light/Dark Mode toggle.

To update your personal details, edit `defaultStudentProfile` in `app1_profile_card/lib/models/student_profile.dart`.

### Screenshots

- Light mode: `app1_profile_card/screenshots/light_mode.png`
- Dark mode: `app1_profile_card/screenshots/dark_mode.png`

### Run

```bash
cd app1_profile_card
flutter pub get
flutter run
```

## App 4: Offline Notes & Task Manager

Full CRUD notes and task manager persisted locally with `shared_preferences` as a JSON-encoded list. Supports pinning notes to the top, marking items complete, real-time search by title or content, filter chips (`All`, `Pinned`, `Active`, `Done`), and undo after deletion.

### Screenshots

- Home screen: `app4_notes_app/screenshots/home.png`
- Editor screen: `app4_notes_app/screenshots/editor.png`

### Run

```bash
cd app4_notes_app
flutter pub get
flutter run
```

## Running Tests

```bash
cd app1_profile_card && flutter test
cd app4_notes_app && flutter test
```
