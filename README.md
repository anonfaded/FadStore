# FadStore

**Privacy today, tomorrow, forever.**

FadStore is the app catalog for FadSec Lab apps. It runs on Android and the web
from one Flutter codebase.

- **Android:** browse the catalog, install and update Android builds, open and
  remove installed apps.
- **Web:** the full catalog. Android APKs, iOS listing links, and Windows,
  macOS and Linux installers.
- **iOS:** no client. iOS apps are listed with a link to their iOS listing;
  FadStore does not install or update them.

Reviews and accounts are not available yet. They will be added with the backend
and will remain marked as coming soon until then.

## Features

- One manifest request per refresh with ETag revalidation.
- Content-hashed artwork so assets can be cached indefinitely.
- Android installs through `PackageInstaller`; APK SHA-256, package name,
  version and signing certificate are verified before the system prompt.
- Update checks compare installed Android versions against the manifest.
- Direct downloads for Windows, macOS and Linux builds.
- English-first UI with ARB localization and Material 3 theming.
- No telemetry, analytics or tracking SDKs.

## Stack

- Flutter 3.50 / Dart 3.14, Material 3 via `material_ui`.
- Riverpod 3 for state.
- go_router 18 with `StatefulShellRoute`.
- Dio, SharedPreferences, cached_network_image.
- A small Kotlin bridge for package operations.

## Repository layout

```
lib/            Flutter application
  app/          app widget, router, theme
  core/         config, network, platform bridge, storage, utils
  features/     catalog, detail, install, updates, library, settings, shell
  l10n/         ARB source and generated localizations
store/          store.json, apps/<id>/app.json and local artwork
tool/           build_store.dart
android/        Android host and PackageBridge
web/            PWA shell, SEO and hosting rules
docs/           architecture, features and development guides
```

## Development

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

Run against a local manifest:

```sh
dart run tool/build_store.dart --base-url http://localhost:8080
python3 -m http.server 8080 --directory build/store
flutter run -d chrome \
  --dart-define=FADSTORE_MANIFEST_URL=http://localhost:8080/v1/index.json
```

Device testing and releases:

- [Setup](docs/development/setup.md)
- [Releasing](docs/development/releasing.md)
- [Deployment](docs/development/deployment.md)
- [Architecture](docs/architecture/overview.md)
- [Store manifest](docs/architecture/store-manifest.md)

## Store data

`store/apps/<id>/app.json` is the source of truth for an app entry. The builder
resolves the latest GitHub release, reads the asset digests, hashes the local
artwork and writes `build/store/v1/index.json`. Clients never call the GitHub
API.

## Links

- Website: <https://apps.fadseclab.com>
- Source: <https://github.com/anonfaded/FadStore>
- Privacy: <https://fadseclab.com/privacy>
- Terms: <https://fadseclab.com/terms>

## License

GNU General Public License v3.0. See [LICENSE](LICENSE).
