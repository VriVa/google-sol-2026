# NGO Coordinator App

Flutter app for coordinating NGO operations across admins, volunteers, branches, reports, and tasks.

This project currently uses a local in-memory backend and local auth layer for demo and prototype workflows. It is designed to feel interactive without requiring Firebase or a remote database.

## Features

- Admin and volunteer login flows
- Task creation, assignment, acceptance, and completion
- Report creation and report list/detail views
- Branch and volunteer management screens
- Notifications, dashboard summaries, and activity views
- Flutter web support for live sharing and deployment

## Demo Data

The app ships with seeded demo users and mock content so core flows work immediately.

Example credentials:

- Admin: `admin@demo.com`
- Volunteer: `volunteer@demo.com`
- Password: `password123`

If you add or change demo accounts, update `lib/services/local_auth_service.dart`.

## Requirements

- Flutter SDK
- Android Studio for Android builds
- Chrome, Edge, or another supported browser for web
- Xcode on macOS if you want to build for iOS

## Run Locally

From the project root:

```bash
flutter pub get
flutter run
```

To run on a specific target:

```bash
flutter devices
flutter run -d chrome
flutter run -d edge
flutter run -d android
```

## Build for Web

```bash
flutter build web --release
```

The web build is generated in `build/web`.

## Deploy a Live Web Link

The simplest option is to deploy `build/web` to a static hosting provider.

### Firebase Hosting

```bash
npm install -g firebase-tools
firebase login
firebase init hosting
firebase deploy
```

When prompted, set the public directory to `build/web` and configure it as a single-page app.

### Netlify

- Build the app with `flutter build web --release`
- Upload the `build/web` folder to Netlify
- Share the generated URL

### Vercel

- Connect the repository to Vercel
- Use `flutter build web --release` as the build command
- Use `build/web` as the output directory

## Android

1. Open Android Studio and install the Android SDK, emulator, and a system image.
2. Start an emulator or connect a physical device.
3. Run:

```bash
flutter run -d android
```

## iOS

iOS builds require macOS and Xcode.

```bash
flutter run -d ios
```

## Project Structure

- `lib/main.dart` - app entry point
- `lib/screens/` - UI screens
- `lib/services/` - local backend, auth, and app state logic
- `lib/models/` - app data models
- `lib/widgets/` - reusable UI components
- `lib/theme/` - theme and styling

## Notes

- The backend is currently in-memory, so data resets when the app restarts or refreshes.
- This is useful for demos and local development, but production deployment will need a persistent backend and database.
- Some screens are intentionally mocked to support the demo flow while keeping the app fully runnable.

## Flutter Resources

- [Flutter docs](https://docs.flutter.dev/)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)
