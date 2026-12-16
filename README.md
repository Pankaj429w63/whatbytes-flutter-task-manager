# TaskFlow

A clean, Material 3 Flutter task management app backed by Firebase Authentication and Cloud Firestore, using Riverpod for state management.

## Features

- **Onboarding & Auth Flow**
  - Clean onboarding screen with a curved purple footer and quick entry into Login/Sign Up.
  - Email & password sign up, login, password reset ("Forgot password?"), and logout via Firebase Auth.
  - Friendly `SnackBar` messages mapped from `FirebaseAuthException` error codes (`wrong-password`, `user-not-found`, `email-already-in-use`, `weak-password`, `invalid-email`, etc.).
- **Real-Time Firestore Tasks (`users/{uid}/tasks/{taskId}`)**
  - Create, edit, toggle complete/incomplete, and delete tasks (with a confirmation dialog).
  - Each task stores `title`, `description`, `dueDate` (`Timestamp`), `priority` (`'low' | 'medium' | 'high'`), `completed` (`bool`), and `createdAt` (`Timestamp`).
- **Sorting, Grouping, Filtering & Search**
  - Always sorted by `dueDate` ascending.
  - Grouped into **Overdue**, **Today**, **Tomorrow**, **This week**, and **Later** sections.
  - Filter bottom sheet for **Priority** (`All`, `Low`, `Medium`, `High`) and **Status** (`All`, `Incomplete`, `Completed`).
  - Instant local title search in the purple header search bar.
- **Overview Tab**
  - Shows total, pending, completed, and high-priority task counts along with the signed-in email and a logout button.

## Project Architecture

Practical, beginner-friendly Clean Architecture organized by feature:

```text
lib/
├── core/
│   ├── constants.dart          # Brand colors, spacing, and Firestore collection names
│   ├── snackbar_helper.dart    # Shared floating SnackBar helper
│   └── theme.dart              # Material 3 ThemeData (#6C63FF primary, #F5F6FA surface)
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── auth_repository.dart
│   │   ├── domain/
│   │   │   └── app_user.dart
│   │   └── presentation/
│   │       ├── auth_providers.dart
│   │       ├── auth_screen.dart
│   │       ├── onboarding_screen.dart
│   │       └── widgets/brand_logo.dart
│   └── tasks/
│       ├── data/
│       │   └── task_repository.dart
│       ├── domain/
│       │   └── task_model.dart
│       └── presentation/
│           ├── add_edit_task_screen.dart
│           ├── task_list_screen.dart
│           ├── task_providers.dart
│           └── widgets/
│               ├── priority_pill.dart
│               ├── task_card.dart
│               └── task_filter_sheet.dart
└── main.dart                   # Firebase.initializeApp(), ProviderScope, and AuthGate
```

### How Filtering & Sorting Work

1. `rawTasksProvider` listens to Firestore `users/{uid}/tasks` ordered by `dueDate` ascending.
2. `taskFilterProvider` (`NotifierProvider`) holds the selected priority, completion status, and search query.
3. `filteredTasksProvider` watches both `rawTasksProvider` and `taskFilterProvider`, filters the task list in memory (`applyTaskFiltersAndSort`), and keeps items sorted by `dueDate` ascending.
4. `groupedTasksProvider` groups the filtered tasks by calendar date into `"Overdue"`, `"Today"`, `"Tomorrow"`, `"This week"`, and `"Later"` sections (`groupTasksBySection`).

## Setup

1. Ensure `android/app/google-services.json` is present and Email/Password Authentication + Firestore are enabled in Firebase Console.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis & tests:
   ```bash
   flutter analyze
   flutter test
   ```
4. Run on an Android device or emulator:
   ```bash
   flutter run
   ```
