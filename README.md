# TaskFlow

TaskFlow is a task manager for gig workers. Users can organize work, set due dates and priorities, and track completion from a dashboard.

## Features

- Register and sign in with email and password; reset a forgotten password
- Create, edit, delete, and complete tasks
- Assign low, medium, or high priority and a due date
- Filter by priority and completion status; sort by due date
- View live task lists and dashboard totals from Cloud Firestore
- View profile details and choose a light or dark theme
- Save the theme preference on the device

## Technology

- Flutter and Dart
- Riverpod for state management and dependency injection
- Firebase Authentication and Cloud Firestore
- SharedPreferences for the local theme preference
- Google Fonts, intl, and uuid
- Flutter Navigator and MaterialPageRoute for navigation

## Project layout

```text
lib/
  core/                 Theme, colors, date helpers, validation, failures
  features/auth/        Authentication data, domain, providers, and screens
  features/tasks/       Task data, domain, providers, and screens
  features/profile/     Profile and settings screens
  shared/widgets/       Reusable form, button, loading, and dialog widgets
  app.dart              Firebase bootstrap and MaterialApp
  main.dart             Application entry point
test/                   Unit tests
```

The domain layer defines entities, repository contracts, and use cases. The data layer implements those contracts with Firebase. Presentation code consumes the repositories through Riverpod providers. Navigation stays within Flutter's built-in Navigator API.

## Firebase setup (Android)

Firebase is currently configured for Android. The other platform folders are Flutter scaffolding and are not configured for Firebase.

1. Create a Firebase project in the Firebase Console.
2. Register an Android app with package name `com.example.gig_workers_app`.
3. Download `google-services.json` and put it in `android/app/`.
4. In Firebase Authentication, enable the Email/Password provider.
5. Create a Cloud Firestore database.
6. In Firestore's Rules tab, publish rules that allow an authenticated user to access only `users/{theirUid}` and that user's nested `tasks` collection.

The Android app initializes Firebase from the Google Services configuration. Keep `google-services.json` private and do not commit it.

## Firestore data

User profiles are stored at `users/{uid}`. Tasks are stored in the user's subcollection at `users/{uid}/tasks/{taskId}`.

Each task document contains:

| Field         | Type      | Description                |
| ------------- | --------- | -------------------------- |
| `id`          | string    | Task document ID           |
| `userId`      | string    | Owning Firebase UID        |
| `title`       | string    | Required task title        |
| `description` | string    | Optional details           |
| `dueDate`     | timestamp | Task deadline              |
| `priority`    | string    | `low`, `medium`, or `high` |
| `isCompleted` | boolean   | Completion state           |
| `createdAt`   | timestamp | Creation time              |
| `updatedAt`   | timestamp | Last update time           |

## Run

Install Flutter for your development platform, connect an Android device or start an emulator, then run:

```bash
flutter pub get
flutter devices
flutter run
```

To build a release APK:

```bash
flutter build apk --release
```

## Tests and checks

```bash
dart format .
flutter analyze
flutter test
```

The unit tests cover validators, task model serialization, task filtering and sorting, and dashboard calculations. They do not require Firebase credentials.
