# My Task Manager

My Task Manager is a Flutter mobile application for a university lab assignment. It uses Firebase Authentication for email/password accounts and Cloud Firestore for a personal task list. Each user only reads and manages tasks where `userId` matches their Firebase Authentication UID.

## Features

- Register with email, password, and confirm password
- Login with email and password
- Logout from the task list AppBar
- Add, view, edit, and delete tasks
- Per-user Firestore filtering with:

```dart
.where('userId', isEqualTo: currentUser.uid)
.orderBy('createdAt', descending: true)
```

- `StreamBuilder` real-time task list
- Friendly SnackBar success and error messages
- Material 3 UI with blue primary color, rounded cards, rounded fields, icons, and responsive spacing

## Dependencies

The main dependencies are listed in `pubspec.yaml`:

```yaml
firebase_core: ^4.11.0
firebase_auth: ^6.5.4
cloud_firestore: ^6.6.0
intl: ^0.20.3
```

## Folder Structure

```text
lib/
  main.dart
  firebase_options.dart
  models/
    task_model.dart
  services/
    auth_service.dart
    firestore_service.dart
  screens/
    login_page.dart
    register_page.dart
    task_list_page.dart
    add_task_page.dart
    edit_task_page.dart
  widgets/
    custom_button.dart
    custom_textfield.dart
    task_card.dart
```

## Firebase Setup

1. Create a Firebase project in the Firebase Console.
2. Enable Authentication > Sign-in method > Email/Password.
3. Create a Cloud Firestore database.
4. Add an Android app to Firebase using this package name:

```text
com.example.mytaskmanager
```

5. Download `google-services.json`.
6. Place it here:

```text
android/app/google-services.json
```

7. Install the FlutterFire CLI if needed:

```bash
dart pub global activate flutterfire_cli
```

8. Generate real Firebase options for this project:

```bash
flutterfire configure
```

This updates `lib/firebase_options.dart` with real project values. The included file contains placeholders so the submitted source tree is complete, but Firebase will only run correctly after configuration.

## Android Gradle Configuration

This project uses Kotlin Gradle files.

`android/settings.gradle.kts` includes:

```kotlin
id("com.google.gms.google-services") version "4.4.4" apply false
```

`android/app/build.gradle.kts` applies:

```kotlin
id("com.google.gms.google-services")
```

The Android application id is:

```kotlin
applicationId = "com.example.mytaskmanager"
```


## Web Testing Notes

If you run the app with Chrome and see a browser console error like `identitytoolkit.googleapis.com` with status `400`, check Firebase Console:

1. Authentication > Sign-in method > enable Email/Password.
2. Authentication > Settings > Authorized domains > make sure `localhost` is listed.
3. Project settings > Your apps > Web app > confirm the web config in `lib/firebase_options.dart` matches this Firebase project.
4. Google Cloud Console > APIs & Services > make sure the Identity Toolkit API is enabled for the same project.

For the university mobile assignment, Android testing uses `android/app/google-services.json` and the Android config in `lib/firebase_options.dart`.
## Firestore Data Model

Collection name:

```text
tasks
```

Each document contains:

```text
title: String
description: String
createdAt: Timestamp
userId: String
```

Example:

```text
tasks
  documentId
    title: "Finish Assignment"
    description: "Complete Flutter lab"
    createdAt: Timestamp
    userId: "abc123"
```

## Firestore Security Rules

Use the included `firestore.rules` file so users can only manage their own tasks:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /tasks/{taskId} {
      allow create: if request.auth != null
        && request.resource.data.userId == request.auth.uid;
      allow read: if request.auth != null
        && resource.data.userId == request.auth.uid;
      allow update: if request.auth != null
        && resource.data.userId == request.auth.uid
        && request.resource.data.userId == resource.data.userId
        && request.resource.data.createdAt == resource.data.createdAt;
      allow delete: if request.auth != null
        && resource.data.userId == request.auth.uid;
    }
  }
}
```


## Firestore Index

The task list uses the required query:

```dart
.where('userId', isEqualTo: currentUser.uid)
.orderBy('createdAt', descending: true)
```

Create the composite index included in `firestore.indexes.json`, or click the Firebase Console index link shown in the debug console if Firestore reports `failed-precondition`.
## How To Run

```bash
flutter pub get
flutter run
```

For Android, make sure `android/app/google-services.json` exists before running on an emulator or device.

## Screenshots

Add screenshots here after running the app:

- Login Screen: `screenshots/login.png`
- Register Screen: `screenshots/register.png`
- Task List Screen: `screenshots/task-list.png`
- Add Task Screen: `screenshots/add-task.png`
- Edit Task Screen: `screenshots/edit-task.png`


