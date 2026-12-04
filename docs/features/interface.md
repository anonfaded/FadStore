# Interface rules

## Localization

- Every user-facing string lives in `lib/l10n/app_en.arb`.
- Access strings through `context.l10n` (`lib/core/extensions/l10n.dart`).
- No hardcoded UI text in widgets. Data from the manifest (app names,
  descriptions, changelog) is content and is rendered as-is.
- Generated files are `lib/l10n/app_localizations*.dart`; run
  `flutter gen-l10n` after editing the ARB. They are excluded from analysis.
- English is the only shipping locale for now. Adding a locale means adding
  `app_<locale>.arb` and a `supportedLocales` entry; no widget changes.
- Use ARB placeholders and plural forms for counts and versions.

## Theme

- Material 3. The scheme and component themes live in `lib/app/theme.dart`.
- Brand, overlay and viewer colours live in `AppPalette`
  (`lib/app/design_tokens.dart`), exposed as a `ThemeExtension`.
- Spacing and radius tokens live in `AppSpacing` and `AppRadius`.
- Widgets read `Theme.of(context).colorScheme` or `AppPalette`; no raw colours
  in screens. New colours must be added to `AppPalette` first.
- Default theme is dark. Light and system modes are selectable and persisted in
  SharedPreferences.
- Do not use a single generic `desktop` UI. Platform rows and filters use the
  concrete platform: Android, iOS, Windows, macOS, Linux.

## Navigation

- `go_router` with `StatefulShellRoute.indexedStack` for the four tabs.
- App details are a top-level route (`/app/:id`), outside the shell, so deep
  links and the back stack work on web.
- Web uses `usePathUrlStrategy()`. Keep `web/_redirects` in sync for SPA
  fallback.
- The shell switches between `NavigationBar` (narrow screens or windows shorter
  than 480 logical pixels) and `NavigationRail` (wide, taller windows). Do not
  duplicate navigation state in screens.

## Platform actions

- Android client: install, update, open and uninstall Android builds through the
  native bridge.
- Web client: download the build for the detected platform. List every
  available variant below the primary action.
- iOS: no install. An `ios` link opens the iOS listing; without a link the UI
  shows "Coming soon".
- Desktop: per-platform installers (Windows, macOS, Linux), never a generic
  "desktop" download.

## Accessibility

- Interactive controls have tooltips or semantic labels.
- Text scales with the system setting; avoid fixed-height text containers.
- Colour is not the only status indicator (icons and labels accompany it).
