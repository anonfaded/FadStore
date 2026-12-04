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

The web client reads `/v1/index.json` from its own origin. The Flutter dev
server serves both the app and the generated catalog, so local development
needs one port and no separate static server.

```sh
dart run tool/build_store.dart --base-url ""
rm -rf web/v1
cp -R build/store/v1 web/v1
flutter run -d chrome
```

`--base-url ""` makes asset URLs relative (`/v1/assets/...`). `web/v1/` is
gitignored and exists only in local checkouts. Rebuild and copy again after
changing `store/`.

The web client resolves the manifest from its own origin. The Android client
uses the default `https://apps.fadseclab.com/v1/index.json`. A
`FADSTORE_MANIFEST_URL` override is only for local or staging builds.

## Run on Android

Debug builds use the deployed manifest by default:

```sh
flutter run -d <device-serial>
```

To test local store data on a phone, build the manifest with the Mac's LAN
address and serve it from the Flutter web dev server. The same port serves the
web app and the phone manifest:

```sh
dart run tool/build_store.dart --base-url http://192.168.1.10:8090
rm -rf web/v1
cp -R build/store/v1 web/v1
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8090
# in a second terminal
flutter run -d <device-serial> \
  --dart-define=FADSTORE_MANIFEST_URL=http://192.168.1.10:8090/v1/index.json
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
