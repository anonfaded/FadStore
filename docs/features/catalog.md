# Catalog, updates and installs

How the client loads the catalog, checks installed versions and installs
Android builds.


Feature-first, with a domain boundary:

```
lib/
  app/                   # app widget, router, theme
  core/                  # config, network, platform bridge, storage, utils
  features/
    catalog/
      domain/            # CatalogApp, CatalogSnapshot, repository contract
      data/              # manifest source, cache, repository impl
      presentation/      # Riverpod controllers, screens, widgets
    app_detail/
    install/
    updates/
    library/
    settings/
    shell/
```

Rules:

- Screens never parse JSON or call Dio directly.
- Data sources return domain models; JSON parsing stays in the data layer.
- Riverpod owns async state (`AsyncNotifier`), filtering and install state.
- The native bridge is the only place that knows about Android packages.
- Web hides install/update controls and exposes direct APK downloads.

### Refresh policy

- Show cached catalog immediately.
- On startup: use cache younger than 15 minutes; refresh in the background
  otherwise.
- On resume: refresh if older than 6 hours.
- Manual refresh: always allowed.
- Send `If-None-Match`; on `304`, keep the cached body and only update the
  timestamp.
- No polling loops. No per-app metadata requests.

### Update checks

1. Load catalog.
2. One native call returns installed versions for all catalog package names.
3. An app is updatable when `installed.versionCode < manifest.version.code`.
4. Store results in memory; refresh after install/uninstall and on resume
   (throttled).
5. Phase 2: a WorkManager job every 6-12 hours, network-constrained, with a
   notification when updates exist.

### Install flow

```
user taps Install
  -> resolve ABI variant (fallback universal)
  -> check canRequestPackageInstalls(); open settings if denied
  -> download APK to app cache with progress + cancel
  -> native: verify size, SHA-256, package name, version code, signing cert
  -> native: open PackageInstaller session, copy APK, commit
  -> Android shows the install/update prompt
  -> app resumes: refresh installed versions and updates
```

- `REQUEST_INSTALL_PACKAGES` and `QUERY_ALL_PACKAGES` are declared.
- `PackageInstaller` is used instead of a file-view intent.
- Signing certificate pinning is enforced when the manifest provides
  `signingCertSha256`.
- Phase 2: signed manifest (Ed25519), so a compromised host cannot serve a
  modified catalog.

### Web

- `usePathUrlStrategy()` for clean URLs (`/app/example`).
- SPA fallback via `_redirects` on Cloudflare Pages.
- PWA manifest with the FadStore icon, dark theme.
- APK downloads open the release URL; the browser handles the download.
- No install/update buttons on web.


## MVP screens


- Store: search, categories, app cards, pull-to-refresh, offline badge.
- App detail: banner, icon, version/size/updated, install/update/open,
  screenshots, description, features, changelog, permissions, developer.
  Reviews section: "Coming soon."
- Updates: installed apps with newer versions; update all later.
- Library: installed store apps; open/uninstall.
- Settings: theme, refresh interval info, clear cache, links, version.

