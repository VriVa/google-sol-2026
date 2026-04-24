# Team TODO Handoff

This project now has Firebase-backed auth and Firestore-backed report/task flows in place.
Remaining work is mostly platform Firebase setup, production hardening, and external service integrations.

## Completed In This Backend Integration

- Added Firebase-backed backend service with streams + CRUD for reports/tasks/users:
  - `lib/services/firestore_service.dart`
- Added Firebase Auth-backed sign in/up/profile/session service:
  - `lib/services/auth_service.dart`
- Wired app state to backend streams and backend writes:
  - `lib/services/app_state.dart`
- Bootstrapped Firebase + auth init at app startup:
  - `lib/main.dart`
- Replaced UI auth usages of mock auth with real auth service:
  - `lib/screens/login_screen.dart`
  - `lib/screens/signup_screen.dart`
  - `lib/screens/settings_screen.dart`
  - `lib/screens/edit_profile_screen.dart`
  - `lib/widgets/app_drawer.dart`
- Integrated report submission with backend writes + AI heuristic suggestions:
  - `lib/screens/create_report_screen.dart`
- Wired map overlays and nearby task sheet to backend-backed app state:
  - `lib/screens/map_screen.dart`
- Wired volunteer assignment from report detail into backend task assignment:
  - `lib/screens/report_detail_screen.dart`
- Replaced fake volunteer distance scoring with coordinate-based distance computation:
  - `lib/services/volunteer_matcher.dart`
  - `lib/models/user_model.dart`
- Replaced AI stubs with deterministic local heuristics and fallback outputs:
  - `lib/services/ai_service.dart`
- Migrated sync queue/offline flags to persistent local storage:
  - `lib/services/sync_service.dart`

## Remaining External-Service TODOs (For Teammates)

1. Platform Firebase configuration (required to run cloud backend)

- Run `flutterfire configure` in the project and commit generated platform config.
- Ensure app IDs in Firebase match local Android/iOS package IDs.
- Files:
  - `android/app/google-services.json`
  - `ios/Runner/GoogleService-Info.plist`
  - `lib/firebase_options.dart` (if generated)

2. Firestore security rules + indexes

- Add and deploy rules for `users`, `reports`, and `tasks` collections.
- Add required composite indexes for sort/filter queries used by the app.
- File touchpoints:
  - `lib/services/firestore_service.dart`

3. Google Maps + live geolocation

- Replace map placeholder with `google_maps_flutter`.
- Wire current location and marker clustering.
- Files:
  - `lib/screens/map_screen.dart`
  - `lib/screens/create_report_screen.dart`

4. OCR + Speech-to-Text production adapters

- Keep existing `AIService` methods but add real adapters to:
  - Google Cloud Vision (OCR)
  - Speech-to-Text (voice notes)
- Current heuristics should remain as fallback if API is unavailable.
- File:
  - `lib/services/ai_service.dart`

5. FCM push notifications

- Convert local in-app notifications to remote push for:
  - task assigned
  - urgent report alerts
  - task status updates
- Files:
  - `lib/services/app_state.dart`
  - `lib/screens/notifications_screen.dart`

6. Impact certificate generation (PDF)

- Implement actual certificate creation + export/share.
- File:
  - `lib/screens/impact_passport_screen.dart`

7. Localization / multilingual support

- Add localization delegates, ARB files, and translations.
- File touchpoints:
  - `lib/main.dart`
  - text-heavy screens under `lib/screens/`

## Dummy/Fallback Behavior Currently In Use

- Image classification and OCR are heuristic responses when no external AI is configured.
- Urgency suggestions are keyword-based in `AIService`.
- Report-to-task generation is automatic inside `FirestoreService` after report creation.
- Volunteer match distance is coordinate-based when both volunteer and report coordinates exist.
- Voice note capture/upload still needs a real recording and storage flow.

## Suggested Team Order

1. Firebase platform config + rules/indexes
2. Maps + geolocation
3. OCR/STT adapters
4. FCM notifications
5. Localization
6. Certificate PDF
