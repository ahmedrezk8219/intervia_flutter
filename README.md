# interVia (Flutter)

1. Put this folder anywhere, then inside it run:
   flutter create . --project-name intervia --org com.intervia
   flutter pub get
   flutter run
2. Fonts (Outfit / Ubuntu / Poppins) load via the google_fonts package (needs internet on first run).
   To bundle them offline, download the .ttf files and register them in pubspec.yaml.
3. Add microphone permission before wiring real voice:
   - Android: <uses-permission android:name="android.permission.RECORD_AUDIO"/>
   - iOS: NSMicrophoneUsageDescription in Info.plist
