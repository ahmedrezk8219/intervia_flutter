# InterVia Project Handover

## Authentication and Navigation

Authentication is managed by the shared `AuthController` in `main.dart`. The root selects the splash/intro, login, or protected `MainShell` from the current auth status. The login flow calls `POST /api/auth/login`, stores returned tokens in secure storage, and loads the profile from `GET /api/auth/me` before marking the session authenticated. Registration does not sign the user in. Refresh and logout use the corresponding contract endpoints.

The login redirect issue came from intro navigation replacing the root route. Login then returned to an auth landing route instead of the root that observes auth state. Splash and onboarding now push their next pages, keeping the root mounted. The regression test follows splash → onboarding → auth landing → login and verifies it reaches the Home shell after successful login and profile loading.

## Diagnostics

Debug builds print `[auth-flow] STAGE` messages for form validation, API calls and responses, token persistence, profile loading, auth state, and navigation. Values such as passwords, tokens, and email addresses are redacted. Reproduce a failure with a debug run and inspect the first failed stage. Never add credentials or token values to logs or this document.

## Verification Status

Widget/unit tests use controlled HTTP adapters and in-memory secure storage; they do not prove a real user can authenticate against production. The backend health endpoint was reachable during the previous verification, but no registered-account credentials were available for a real login and `/me` check. Do not report live login as verified until that flow succeeds with an authorized test account.

Current verification: `flutter pub get` succeeded; `flutter test` passed all 11 tests, including the first-run login navigation regression; `flutter build web` succeeded; and `git diff --check` passed. `flutter analyze` exited nonzero with 21 info-level Flutter deprecation/style notices and no errors. These include older `material.dart` API deprecations from the installed Flutter SDK plus const/style suggestions. No live registered-account login was available to test.
