# Setup

## Requirements

- Flutter 3.50.1 / Dart 3.14 (the versions in `pubspec.yaml`).
- Android SDK with a device or emulator.
- Chrome for web development.
- A GitHub token for the store builder. CI uses `GITHUB_TOKEN`; local builds can
  use an unauthenticated request for a handful of apps.

## Install dependencies

```sh
flutter pub get
flutter gen-l10n
```

## Run the web client

The client reads one manifest URL. Start a local static server for the generated
manifest, then point the app at it:

```sh
dart run tool/build_store.dart --base-url http://localhost:8080
python3 -m http.server 8080 --directory build/store
flutter run -d chrome \
  --dart-define=FADSTORE_MANIFEST_URL=http://localhost:8080/v1/index.json
```

The default URL is `https://apps.fadseclab.com/v1/index.json`; the override is
only for local and staging builds.

## Run on Android

Use the Mac's LAN address so the phone can reach the local server:

```sh
dart run tool/build_store.dart --base-url http://192.168.1.10:8080
python3 -m http.server 8080 --directory build/store
flutter run -d <device-serial> \
  --dart-define=FADSTORE_MANIFEST_URL=http://192.168.1.10:8080/v1/index.json
```

Debug builds allow cleartext for local testing. Release builds are HTTPS-only.

### Install permission

Android requires the user to allow installs from FadStore:

1. Open FadStore → Settings → Unknown app sources.
2. Enable the permission.
3. Return to the app and install.

The native bridge uses `PackageInstaller`. It verifies the APK SHA-256, package
name, version and pinned signing certificate before the system prompt.

## Checks

```sh
dart format lib tool
flutter analyze
flutter test
flutter build web --release
```

## Store assets

The old repositories are read-only. Reuse an asset by copying it into
`store/apps/<id>/`; never point the app at the old GitHub JSON format. All new
store data lives in `store/` and is built by `tool/build_store.dart`.
