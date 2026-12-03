# FadStore documentation

FadStore is the app catalog for FadSec Lab apps. The Android client installs
and updates Android builds; the web client covers every platform, including
desktop downloads and iOS listing links.

## Start here

- [Architecture overview](architecture/overview.md) — scope, reference
  research, dependency decisions, scalability.
- [Store manifest](architecture/store-manifest.md) — the single JSON manifest,
  source files, generator and release resolution.
- [Catalog, updates and installs](features/catalog.md) — client layers, refresh
  policy, update checks and the Android install flow.
- [Interface rules](features/interface.md) — localization, theme tokens,
  navigation and responsive layout.

## Development

- [Setup](development/setup.md) — run the app, serve a local manifest, test on a
  device.
- [Releasing](development/releasing.md) — publish app releases and rebuild the
  store manifest.

## Repository map

- `lib/` — Flutter application.
- `store/` — manifest source: `store.json` and `apps/<id>/app.json` plus assets.
- `tool/build_store.dart` — generates `build/store/v1/index.json` from releases.
- `android/` — Android host and the native package bridge.
- `web/` — PWA shell, SEO files and hosting rules.

## License

GNU General Public License v3.0. See [`../LICENSE`](../LICENSE).
