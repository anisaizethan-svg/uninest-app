# UniNest

UniNest is a Flutter mobile MVP for student housing discovery and roommate matching. It is designed as a startup-style product prototype that helps students explore rental listings near universities, find compatible roommates, manage their own posts, and move through a realistic housing app flow.

This repository contains the client application built with Flutter, Firebase Authentication, and Cloud Firestore.

## Overview

Finding student housing is often fragmented, stressful, and time-sensitive. Students usually have to search across multiple channels, compare rent options manually, and coordinate with potential roommates without a dedicated workflow.

UniNest addresses that problem by bringing the core student housing experience into one mobile app:

- browse student-friendly housing listings
- discover potential roommates
- create and manage your own listing or roommate post
- save favorites
- view a complete profile and lightweight chat flow

The current version is an MVP focused on product structure, UX, and a working Firebase-backed data flow for the main entities.

## Features

### Student housing discovery
- Browse apartment and housing listings near universities
- View listing details such as price, location, housing type, roommate count, and description
- See listing photos in a more polished, presentation-ready UI
- Filter listings by search query, price, housing type, roommate count, distance, and verification

### Roommate matching
- Browse roommate profiles/posts
- View budget, preferred area, gender preference, habits, and bio
- Filter roommate posts by search query, budget, gender preference, proximity cues, and verification

### Authentication
- Email and password sign up with Firebase Authentication
- Email and password sign in with Firebase Authentication
- Google Sign-In with Firebase Authentication
- Session persistence through Firebase auth state

### Firebase-backed profile flow
- A Firestore `users` collection stores user profile data
- New users are routed through a complete profile flow
- Profile edits sync to Firestore

### Firestore-backed app content
- Listings are stored in the `listings` collection
- Roommate posts are stored in the `roommates` collection
- Create, update, and delete actions sync to Firestore
- Providers listen to Firestore-backed data and update the UI accordingly

### Local MVP features
- Favorites are still handled locally for the current MVP
- Chat history is currently local-first for prototype/demo purposes
- The app includes splash, welcome, auth, home, listings, roommates, favorites, profile, and chat flows

## Tech Stack

- Flutter
- Dart
- Material 3 / custom themed UI
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Google Sign-In
- Shared Preferences for limited local persistence/caching

## Firebase Usage

UniNest currently uses Firebase for:

- Authentication
  - Email/password
  - Google Sign-In
- Firestore database
  - `users`
  - `listings`
  - `roommates`

Firestore is now the main source of truth for user profiles, listings, and roommate posts.

## Authentication Methods

The app currently supports:

- Email & Password Authentication
- Google Sign-In
- Guest access for browsing/demo flow

## Firestore Collections

At minimum, the app expects these collections:

- `users`
- `listings`
- `roommates`

Typical responsibilities:

- `users`: profile data, onboarding completion, user-level metadata
- `listings`: housing posts created by the platform seed data or users
- `roommates`: roommate preference posts created by the platform seed data or users

## Firebase Setup

Do not commit your own Firebase config files or signing files to a public repository.

### 1. Create a Firebase project
- Go to the Firebase Console
- Create a new project for UniNest

### 2. Enable Authentication
- Open Firebase Authentication
- Enable:
  - Email/Password
  - Google

### 3. Create Firestore Database
- Open Cloud Firestore
- Create the database
- Start with development mode or configure secure rules for your environment

### 4. Add Android app
- Register your Android app in Firebase
- Download `google-services.json`
- Place it at:

```text
android/app/google-services.json
```

### 5. Add iOS app if you plan to run on iOS
- Register the iOS app in Firebase
- Download `GoogleService-Info.plist`
- Place it at:

```text
ios/Runner/GoogleService-Info.plist
```

### 6. Generate Firebase options
If you are configuring your own Firebase project, regenerate FlutterFire config:

```bash
flutterfire configure
```

This updates:

```text
lib/firebase_options.dart
```

## Installation

### Prerequisites

- Flutter SDK installed
- Dart SDK installed through Flutter
- Android Studio or VS Code
- Xcode if building for iOS
- A configured Firebase project

### Clone and install dependencies

```bash
git clone <your-repository-url>
cd uni_nest_app
flutter pub get
```

## Running the App

### Android

```bash
flutter run
```

### iOS

```bash
flutter run
```

### Build release APK

```bash
flutter build apk --release
```

## Project Structure

```text
lib/
  app.dart
  main.dart
  firebase_options.dart
  core/
    constants/
    mock/
    theme/
    utils/
  models/
  providers/
  services/
  screens/
    auth/
    chats/
    favorites/
    home/
    listings/
    profile/
    roommates/
    splash/
    welcome/
  widgets/
tool/
  generate_uninest_icon.py
```

### Architecture notes

- `models/`: app entities such as user, listing, and roommate post
- `providers/`: UI-facing state containers and filters
- `services/`: Firebase Auth and Firestore logic
- `screens/`: feature-based screens grouped by flow
- `widgets/`: reusable UI components
- `core/`: theme, constants, mock seed data, and utilities

## Screens / Main Flow

The app includes the following high-level flow:

1. Splash Screen
2. Welcome Screen
3. Sign In / Sign Up
4. Complete Profile for new users
5. Home Dashboard
6. Listings
7. Listing Details
8. Roommates
9. Roommate Details
10. Favorites
11. Chats
12. Profile
13. Create / Edit Listing
14. Create / Edit Roommate Post

## Notes

- This project is an MVP, not a finished production app
- Favorites and chat persistence are still local-first prototype features
- Firestore rules should be tightened before production use
- If your Firebase project differs from the original local setup, regenerate `firebase_options.dart`
- Do not upload private Firebase config files or signing credentials to GitHub

## Suggested Repository Name

Recommended repository name:

```text
uninest-flutter-app
```

Other strong options:

- `uninest-mobile`
- `uninest-mvp`
- `uninest-student-housing-app`

## GitHub Publishing Checklist

Before publishing:

- Make sure Firebase config files are excluded from Git
- Make sure no private keys or signing files are tracked
- Confirm the app builds without local-only machine paths
- Add screenshots later if you want the repository to be even more portfolio-ready

---

UniNest is positioned as a student housing and roommate-finding MVP with a Firebase-backed architecture that can continue evolving into a more complete production product.
