# AGENTS.md

Project guide for coding agents. Read this before editing. The closest
`AGENTS.md` to a file wins; [`docs/AGENTS.md`](docs/AGENTS.md) adds rules for
`docs/` only. An explicit user request overrides this file.

## Project

FadStore is the FadSec Lab app store.

- Android client: browse, install, update and remove Android builds.
- Web client: the full store. Android APKs, iOS listing links, and
  Windows/macOS/Linux installers.
- Flutter 3.50 / Dart 3.14. Material 3 via `material_ui`.
- Riverpod 3, go_router 18, Dio, SharedPreferences.
- One remote source: the manifest at `https://apps.fadseclab.com/v1/index.json`.
- GPL-3.0. Privacy: <https://fadseclab.com/privacy>. Terms:
  <https://fadseclab.com/terms>.

## Read first

1. [`docs/home.md`](docs/home.md)
2. [`docs/architecture/overview.md`](docs/architecture/overview.md)
3. [`docs/architecture/store-manifest.md`](docs/architecture/store-manifest.md)
4. [`docs/features/store.md`](docs/features/store.md)
5. [`docs/features/interface.md`](docs/features/interface.md)

## Commands

Run from the repository root.

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
dart format lib tool
```

Local store + web (one dev-server port):

```sh
dart run tool/build_store.dart --base-url ""
rm -rf web/v1
cp -R build/store/v1 web/v1
flutter run -d chrome
```

Device testing and release steps:
[`docs/development/setup.md`](docs/development/setup.md),
[`docs/development/releasing.md`](docs/development/releasing.md).

## Architecture rules

- Feature-first: `domain/` models and contracts, `data/` sources/cache,
  `presentation/` controllers and widgets.
- UI → controller → repository → source/platform. Screens never parse JSON or
  call Dio directly.
- Riverpod owns async state. Keep store, installed apps and install jobs in
  `AsyncNotifier`/`Notifier` providers.
- `go_router` owns navigation. Tabs use `StatefulShellRoute`; app details are
  `/app/:id`.
- The Kotlin bridge in `android/app/src/main/kotlin/com/fadseclab/apps/` is the
  only place that touches `PackageManager` or `PackageInstaller`.
- One store source. Do not add a legacy config path.

## UI rules

- No hardcoded user-facing strings. Add them to `lib/l10n/app_en.arb` and use
  `context.l10n`.
- No raw colours in screens. Use `Theme.of(context).colorScheme` or
  `AppPalette` from `lib/app/design_tokens.dart`. Add tokens there first.
- Use `AppSpacing` and `AppRadius` for shared spacing and corners.
- Platform UI is concrete: Android, iOS, Windows, macOS, Linux. Never collapse
  them into one "desktop" action.
- Web exposes Store and Account. Account is the single hub: FadSec ID at the
  top, settings below. Updates and Library are Android-only and redirect to
  `/`; `/settings` redirects to `/account`.
- Desktop web uses `WebSidebar`; below 1000px it becomes the custom two-line
  hamburger drawer. The sidebar header carries the platform dropdown, search,
  dynamic category chips, Store/Account at the bottom and the QR card. App
  details use a compact back + app name/icon bar, a top Get action, a compact
  fact strip and tight screenshot gutters.
- Android installs directly. Desktop web keeps QR/download sheets for Android
  APKs; native desktop builds still download directly.
- Discord and general Patreon support are global community links in Account and
  the footer. FadCam Pro management is not in FadStore yet; label it Coming soon
  and link to the Patreon shop.
- Android keeps its platform picker in the header and its category chips in the
  body. Web moves both to the sidebar.
- Web text must stay selectable everywhere, including the sidebar, cards and
  footer. Do not add mouse to `dragDevices` on web. Keep selectable content text
  on `onSurface` so dark-theme selection is white on the theme primary.
- Pinch zoom is native: Flutter 3.50 configures `maximum-scale=5.0`. Do not wrap
  the whole app in an `InteractiveViewer`; it steals two-finger scroll.
- The QR is a clean square, high-contrast code. Use `pretty_qr_code`; keep
  scanning contrast first.
- Hover uses neutral surface colours. Use primary/red only for primary actions
  and brand accents.
- App cards are a single tap target. Do not add nested action buttons.
- English is the only shipping locale. Keep the ARB structure ready for more.

## Store data rules

- Source files: `store/store.json`, `store/apps/<id>/app.json`, local assets.
- `tool/build_store.dart` resolves GitHub releases and writes
  `build/store/v1/index.json` plus content-hashed assets.
- Clients never call `api.github.com`; only the build tool does, with
  `GITHUB_TOKEN` in CI.
- Release assets must include a SHA-256 digest. Pin Android signing
  certificates per app.
- No manual asset version counters. Content hashes handle cache busting.
- iOS is an outbound listing link only; never add an install path.

## Boundaries

- Treat these sibling repositories as read-only:
  - [`../FadStore/`](../FadStore) — legacy JSON backend and assets.
    Canonical: <https://github.com/anonfaded/FadStore>.
  - [`../FadStore-app/`](../FadStore-app) — old Kotlin/Compose client. Reference
    for feature intent only. Canonical:
    <https://github.com/anonfaded/FadStore-app>.
  - [`../FadCam/`](../FadCam) — app source, releases and artwork. Canonical:
    <https://github.com/anonfaded/FadCam>.
  - [`../FadCam-iOS/`](../FadCam-iOS) — iOS app source. Canonical:
    <https://github.com/anonfaded/FadCam-iOS>.
- Reuse assets by copying them into `store/apps/<id>/`. Do not copy code or
  architecture from the old clients.
- Never commit secrets, signing keys, tokens, APKs or generated
  `build/` output.
- Do not change application IDs, signing configuration, privacy/terms URLs or
  release asset names without an explicit request.
- Deploys and releases are human actions.

## Subagents

Use subagents for read-heavy or independent work, not for small tasks or
decisions that block the main thread.

- `explore`: read-only codebase discovery. Give it the question and the
  directories to inspect. It returns paths and findings.
- `general`: independent multi-step research or an isolated implementation.
  Give it a bounded file set and require a summary plus verification commands.
- Every subagent prompt states: task, files to read, files it may write (or
  "read-only"), expected output, and how to verify.
- Do not run parallel subagents that write the same files. The main agent
  integrates and runs the final checks.
- Subagents inherit the read-only boundary above. They must not modify
  `../FadStore`, `../FadStore-app`, `../FadCam` or `../FadCam-iOS`.
- Ask for concise results with file references, not raw logs. Keep the main
  context clean.
- If a subagent finds a repeated mistake, record the rule here instead of
  relying on memory.

## Verification

Finish only after exercising the changed path.

- `dart format lib tool`
- `flutter analyze`
- `flutter test`
- Web/UI: `flutter build web --release` and open the page.
- Android/install: run on a device and confirm the install permission, SHA-256
  and signer checks.
- Report failures plainly.

## Maintaining this file

- Update it in the same change that alters a command, convention or boundary.
- Add a rule only after a repeated mistake or an explicit user correction.
- Keep it lean; move detail to `docs/` and link the relevant page.
- Do not restate docs. A short, accurate file beats a long, vague one.
- Agents load this file at session start; restart the session after editing it.
