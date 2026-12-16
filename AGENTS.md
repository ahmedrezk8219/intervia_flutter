# Repository Guidelines

## Project Structure & Modules

This is a Flutter app targeting mobile, desktop, and web. Application code lives in `lib/`: `main.dart` starts the app, `theme.dart` defines shared styling, `widgets.dart` contains reusable UI, and `screens/` holds the intro, auth, home, interview, shell, and history/profile screens. Keep screen-specific code in its screen file and move shared UI into `widgets.dart` when it is reused. Images and SVGs belong in `assets/images/` (already registered in `pubspec.yaml`). Platform runner projects are in `android/`, `ios/`, `macos/`, `linux/`, `windows/`, and `web/`.

## Build, Test, and Development

Run these from the repository root:

- `flutter pub get` resolves Dart and Flutter dependencies.
- `flutter run` starts the app on a selected connected device or emulator.
- `flutter analyze` runs static analysis using `analysis_options.yaml` and `flutter_lints`.
- `flutter test` runs tests under `test/` with Flutter's test framework.
- `flutter build <target>` creates a release build; replace `<target>` with `apk`, `ios`, `web`, or another supported platform.

## Coding Style & Naming

Use standard Dart formatting (`dart format lib test`). Follow the configured Flutter lints and keep imports, widget trees, and helpers readable. Name files with `lowercase_with_underscores.dart`, types with `UpperCamelCase`, and methods, variables, and fields with `lowerCamelCase`. Prefer `const` constructors for immutable widgets when possible. Keep shared colors and theme decisions in `theme.dart` rather than duplicating values across screens.

## Testing Guidelines

Use `flutter_test` widget tests in `test/`, with filenames ending in `_test.dart` and descriptive test names. Add or update tests when changing interactive behavior or reusable widgets. Run `flutter test` and `flutter analyze` before submitting. The existing widget test is scaffolded boilerplate; treat it as a starting point and keep its assertions aligned with the current app.

## Commits & Pull Requests

The available history contains only an initial commit, so no project-specific commit convention is established. Use short, imperative summaries (for example, `Improve interview screen layout`). Pull requests should explain the user-visible change, note relevant testing, link related issues when applicable, and include screenshots for UI changes.

## Configuration & Assets

Dependencies and bundled assets are declared in `pubspec.yaml`. Do not commit secrets or machine-specific configuration. Fonts loaded through `google_fonts` may require network access on first run; consider bundled fonts if offline use is needed.
