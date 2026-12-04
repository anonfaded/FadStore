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

- `go_router` with `StatefulShellRoute.indexedStack` for the Android tabs.
- Android switches between `NavigationBar` (narrow screens or windows shorter
  than 480 logical pixels) and `NavigationRail` (wide, taller windows). The
  platform picker sits in the header and the category chips in the body.
- Web has two branches: Store and Account. Updates and Library are Android-only;
  their web routes redirect to `/`. Settings live inside Account; `/settings`
  redirects to `/account`.
- Desktop web uses `WebSidebar`. Below 1000px a mobile bar with a custom
  two-line hamburger opens the same sidebar in a drawer. The sidebar header
  carries the brand and platform dropdown, then search and dynamic category
  chips. Store and Account sit together at the bottom, above the QR card.
- Category chips are dynamic: they list only categories available for the
  selected platform. Changing platform clears a category that no longer exists.
  The body shows "No apps in this category" when the combination is empty.
  Android keeps its own platform/category filter row; web moves both to the
  sidebar.
- The Account hub is one screen on phone and web: FadSec ID at the top, then
  Settings (appearance, store, installation, FadCam Pro, community and about).
  There is no separate Settings tab or nested settings route. FadCam Pro
  management and downloads are marked "Coming soon"; the Patreon shop is the
  current outbound link.
- Community links are global: Discord and general Patreon support live in the
  Account hub and `SiteFooter`, not on individual app records.
- Web pages end with a full-width `SiteFooter` that carries project, community
  and legal links, the copyright and an inline GPL link. It has a stable minimum
  height and sits at the bottom of the viewport when the content is short. Its
  Store link clears filters and returns to the top of the store.
- Web text is selectable everywhere (`SelectionArea`), including the sidebar,
  cards and footer. Mouse drag-scrolling is disabled on web so a drag selects
  text; the wheel still scrolls. The selection highlight uses the theme primary
  colour. Selectable content text stays on `onSurface` so dark-theme selection
  reads white over the red highlight.
- Pinch zoom is native: Flutter 3.50 configures `maximum-scale=5.0`. Do not wrap
  the whole app in an `InteractiveViewer`; it steals two-finger scroll.
- Hover uses the neutral `surfaceContainerHigh`; primary/red is reserved for
  primary actions and brand accents, not for selected filters or navigation.
- App cards are one tap target. Do not add nested action buttons inside a card.
- The QR is a clean square, high-contrast code. Use `pretty_qr_code` for the
  smooth custom design; keep scanning contrast first. The same component powers
  the store QR and per-app Android download sheets.
- App details are a top-level route (`/app/:id`) with a contextual top bar
  (back + app name/icon) and the page footer, outside the shell. Do not repeat
  the store brand or its links inside an app page. The header keeps the app
  identity and the primary Get action; version, size, updated date and minimum
  Android level sit in a compact fact strip directly below it. Screenshots are
  horizontally scrollable with tight gutters and open in a keyboard-navigable
  viewer. App icon and cover previews open in a padded, constrained dialog.
- FadCam Pro is a FadCam-specific teaser card. There is no Pro purchase or
  management flow inside FadStore yet; the card says so and links to Patreon.
- Web uses `usePathUrlStrategy()`. Keep `web/_redirects` in sync for SPA
  fallback. Do not duplicate navigation state in screens.

## Platform actions

- Android client: install, update, open and uninstall Android builds through the
  native bridge.
- Web client: download the build for the detected platform. Android APKs on
  desktop web open a QR/download sheet instead of starting a file download.
  List every available variant below the primary action.
- iOS: no install. An `ios` link opens the iOS listing; without a link the UI
  shows "Coming soon".
- Desktop: per-platform installers (Windows, macOS, Linux), never a generic
  "desktop" download.

## Accessibility

- Interactive controls have tooltips or semantic labels.
- Text scales with the system setting; avoid fixed-height text containers.
- Colour is not the only status indicator (icons and labels accompany it).
