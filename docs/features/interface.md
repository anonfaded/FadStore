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

- `go_router` with `StatefulShellRoute.indexedStack` for the four Android tabs.
- Android switches between `NavigationBar` (narrow screens or windows shorter
  than 480 logical pixels) and `NavigationRail` (wide, taller windows). Web
  never uses these.
- Web is store-only. Updates, Library, Account and Settings are Android-only;
  their web routes redirect to `/`.
- Web always uses `WebSidebar` on the home, at every width. The sidebar header
  carries the brand and the platform dropdown ("FadStore for Android"), then
  search, the category chips and the Android QR card pinned at the bottom. The
  body has no platform or category filter row.
- Category chips are dynamic: they list only categories available for the
  selected platform. Changing platform clears a category that no longer exists.
  The body shows "No apps in this category" when the combination is empty.
  Android keeps its own platform/category filter row; web moves both to the
  sidebar.
- Web pages end with a full-width `SiteFooter` that carries project and legal
  links, the copyright and an inline GPL link. It has a stable minimum height
  and sits at the bottom of the viewport when the content is short. Its Store
  link clears filters and returns to the top of the store.
- Web text is selectable (`SelectionArea`). Mouse drag-scrolling is disabled on
  web so a drag selects text; the wheel still scrolls. The selection highlight
  uses the theme primary colour. Selectable content text stays on `onSurface`
  (white in dark mode) so it reads white over the red highlight; Flutter does
  not recolour glyphs on selection. Interactive chrome (sidebar, app cards,
  footer) is excluded from selection so its taps and links always win.
- Pinch zoom is allowed: the viewport is user-scalable and the engine surfaces
  use `touch-action: pinch-zoom`.
- Hover uses the neutral `surfaceContainerHigh`; primary/red hover overlays are
  reserved for selected state only.
- App cards are one tap target. Do not add nested action buttons inside a card.
- App details are a top-level route (`/app/:id`) with the web header and footer,
  outside the shell, so deep links and the back stack work on web.
- Web uses `usePathUrlStrategy()`. Keep `web/_redirects` in sync for SPA
  fallback. Do not duplicate navigation state in screens.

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
