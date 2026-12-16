# TaskFlow – Gig Worker Productivity Manager

A clean, Material 3 Flutter task management application built for the Whatbytes assignment, designed to help gig workers organize daily tasks, prioritize deadlines, and sync everything in real time with Firebase.

## Tech Stack

- **Flutter** `3.50.3` (Material 3)
- **State Management:** `flutter_riverpod` (`Provider`, `StreamProvider`, `NotifierProvider`)
- **Architecture:** Practical Clean Architecture (`core`, `features/auth`, `features/tasks` with `data`, `domain`, `presentation`)
- **Authentication:** Firebase Auth (Email & Password + Password Reset)
- **Database:** Cloud Firestore (`users/{uid}/tasks/{taskId}`)
- **Date Formatting:** `intl`

## Features Implemented

- **Email/Password Authentication:** Sign up, log in, password reset, and log out with friendly `SnackBar` error messages mapped from `FirebaseAuthException` codes (`wrong-password`, `user-not-found`, `email-already-in-use`, `weak-password`, `invalid-email`, etc.).
- **Task CRUD:** Create, edit, toggle completed/incomplete, and delete tasks (with confirmation dialog), storing `title`, `description`, `dueDate`, `priority` (`low` / `medium` / `high`), `completed`, and `createdAt`.
- **Cloud Firestore Storage:** Tasks are persisted per authenticated user under `users/{uid}/tasks/{taskId}` and streamed in real time.
- **Filtering & Search:** Filter tasks by priority (`All` / `Low` / `Medium` / `High`) and completion status (`All` / `Incomplete` / `Completed`) via a bottom sheet, combined with live title search in the header.
- **Sorting & Grouping:** Tasks are always sorted by `dueDate` ascending and grouped into **Today**, **Tomorrow**, and **This week** sections (along with **Overdue** and **Later** when applicable).
- **Responsive Material 3 UI:** Styled with `#6C63FF` primary purple, `#F5F6FA` background, 16px white rounded cards, onboarding curve screen, auth screens, overview stats tab, and centered floating `+` action button.

## Architecture (In Simple Terms)

The codebase is split into `core` (shared theme, constants, SnackBar helper) and two feature modules (`auth` and `tasks`), each following three clear layers:

```text
lib/
├── core/
│   ├── constants.dart          # Brand colors, spacing, Firestore collection names
│   ├── snackbar_helper.dart    # Shared floating SnackBar helper
│   └── theme.dart              # Material 3 ThemeData
├── features/
│   ├── auth/
│   │   ├── data/               # AuthRepository wrapping FirebaseAuth + error mapping
│   │   ├── domain/             # AppUser model (uid, email)
│   │   └── presentation/       # Riverpod auth providers, OnboardingScreen, AuthScreen
│   └── tasks/
│       ├── data/               # TaskRepository handling Firestore CRUD & streams
│       ├── domain/             # TaskModel, priority/filter enums, TaskSection
│       └── presentation/       # Riverpod task/filter providers, TaskListScreen, AddEditTaskScreen
└── main.dart                   # Initializes Firebase, ProviderScope, and AuthGate
```

### How the Layers & Riverpod Providers Connect

- **`domain/`**: Pure Dart models (`AppUser`, `TaskModel`, `TaskPriority`, `TaskSection`) with no UI code.
- **`data/`**: Repositories (`AuthRepository`, `TaskRepository`) that talk directly to Firebase Auth and Cloud Firestore and convert snapshots/exceptions into app models or readable messages.
- **`presentation/`**:
  - `authStateProvider` (`StreamProvider`) watches Firebase login state so `AuthGate` automatically switches between `OnboardingScreen` and `TaskListScreen`.
  - `rawTasksProvider` (`StreamProvider`) streams the current user's tasks from Firestore ordered by `dueDate` ascending.
  - `taskFilterProvider` (`NotifierProvider`) holds the selected priority filter, status filter, and search text.
  - `filteredTasksProvider` and `groupedTasksProvider` combine `rawTasksProvider` and `taskFilterProvider` in memory to filter, sort ascending by `dueDate`, and group tasks into sections (`Overdue`, `Today`, `Tomorrow`, `This week`, `Later`).
  - `authControllerProvider` and `taskControllerProvider` (`NotifierProvider`) expose loading state and trigger repository writes from UI screens.

## How to Run Locally

### Prerequisites

- Flutter `3.x` (`3.50.3` used here)
- Android Studio with Android SDK & an Android emulator or physical device

### Setup Steps

1. Create a Firebase project in the Firebase Console, enable **Email/Password** under Authentication → Sign-in method, and create a **Cloud Firestore** database (test mode for local evaluation).
2. Download `google-services.json` from your Firebase Android app settings and place it at `android/app/google-services.json`.
3. Install Dart/Flutter packages:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```
5. Optional verification checks:
   ```bash
   flutter analyze
   flutter test
   ```

## Screenshots

Add app screenshots to a `screenshots/` folder at the repository root and embed them using relative links:

- `screenshots/onboarding.png` – Onboarding screen
- `screenshots/auth.png` – Login / Sign Up screen
- `screenshots/task_list.png` – Grouped Task List with search & filters
- `screenshots/add_task.png` – Add / Edit Task form

Example Markdown once files are added:

```markdown
![Onboarding](screenshots/onboarding.png)
![Task List](screenshots/task_list.png)
```

## Notes

- **Firestore Security Rules (Production):** Before shipping to production, replace test-mode rules so each authenticated user can only access their own `tasks` subcollection:
  ```javascript
  rules_version = '2';
  service cloud.firestore {
    match /databases/{database}/documents {
      match /users/{userId}/tasks/{taskId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
  ```
- **Android Build Notes:** The Android `release` build type sets `isMinifyEnabled = false` and `isShrinkResources = false` in `android/app/build.gradle.kts` to avoid R8 `mapping.txt` write failures on low-disk Windows machines.
