# FadStore Architecture

Status: MVP implementation. Android + web only.


## Scope

- Android app: browse the catalog, install and update FadSec Lab Android apps.
- Web app: the full FadSec Lab catalog, including desktop apps. Android apps
  expose APK downloads; desktop apps expose their platform builds. Shareable
  app pages and deep links.
- iOS apps are listed with a link to their iOS listing; installation stays on
  Android and desktop.
- Old repositories are read-only. Code is rebuilt here from scratch; only
  assets (icon, branding) are reused.


## Design principles

- One catalog request per refresh, with ETag revalidation.
- CI resolves releases and writes the static manifest; clients never call
  `api.github.com`.
- Installation uses a native `PackageInstaller` session and verifies the APK
  SHA-256 plus the pinned signing certificate before the system prompt.
- iOS is link-only. Desktop downloads are per platform (Windows, macOS, Linux),
  never a generic "desktop" action.

## Key decisions

| Area | Decision | Why |
|---|---|---|
| UI | Flutter 3.50, Material 3 (`material_ui`) | Android + web from one codebase; current Flutter moved Material out of the SDK |
| State | Riverpod 3.5, manual providers | Testable, compile-safe, no codegen debt in the MVP |
| Navigation | go_router 18, `StatefulShellRoute.indexedStack` | URL-based navigation on web, preserved tab state, deep links |
| HTTP | Dio | Download progress, cancellation, timeouts |
| Cache | SharedPreferences for manifest + ETag | One small JSON payload; no local DB needed yet |
| Images | cached_network_image | Disk/memory cache, placeholders, error handling |
| Android bridge | Native Kotlin `MethodChannel` | Full control over PackageInstaller, version checks, signer pinning; removes old install plugins |
| Backend | Static manifest + content-addressed assets + ETag | One request per refresh, no manual asset version counters, cheap to scale |
| APK hosting | GitHub Releases for MVP; Cloudflare R2 later | Free CDN now; avoids GitHub API in clients |

### Dependencies

Runtime:

- `flutter_riverpod` - state management.
- `go_router` - navigation and web URLs.
- `dio` - manifest fetch, APK download, progress/cancel.
- `shared_preferences` - manifest/ETag/settings cache.
- `path_provider` - APK download directory (Android only).
- `cached_network_image` - catalog images.
- `url_launcher` - external links and web downloads.
- `package_info_plus` - About screen.
- `intl` - dates and numbers.
- `flutter_web_plugins` - path URL strategy on web.

The client keeps networking, platform packages, cache and UI state in separate
layers so each can be replaced without touching the store screens.


## Scalability

- Client refresh = at most one request. ETag makes most refreshes a `304`.
- CI, not users, touches GitHub's API.
- Images are content-addressed and cached for a year on a CDN.
- APKs use GitHub Releases for MVP; move to Cloudflare R2 or Backblaze B2 when
  download volume grows.
- Manifest generation is idempotent and cacheable; a scheduled job keeps it
  current.
- Add server-side analytics only if needed; the MVP ships with none.


## Roadmap

- MVP: catalog, detail, install/update/open/uninstall, web catalog.
- Phase 2: signed manifest, CI generator, WorkManager background checks,
  notifications, update all, split APKs.
- Phase 3: Supabase-backed accounts, reviews and ratings; admin moderation.
  Reviews stay disabled until that backend exists.

## See also

- [Store manifest](store-manifest.md)
- [Catalog, updates and installs](../features/catalog.md)
- [Development setup](../development/setup.md)
- [Releasing](../development/releasing.md)
