KDT Passenger V1.0.7
Back up your project. Copy lib and assets into passenger_app. Preserve existing pubspec.yaml and platform folders.
In existing pubspec.yaml under flutter: add assets: with - assets/branding/ (merge with any existing assets list).
Run flutter pub add --dev flutter_launcher_icons
Copy flutter_launcher_icons.yaml from this archive into passenger_app, then run dart run flutter_launcher_icons.
Run flutter pub get, dart format lib, flutter analyze, and flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8081.
Brand artwork is extracted from approved mockup; launcher icon is a flat burgundy composition for platform masking. Language selector switches brand name, not full UI translation. Native icon generation and Flutter compilation must be performed locally. Existing ride logic unchanged.
