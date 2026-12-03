# Releasing

## 1. Publish the app release

Publish a GitHub release for the app with the APK or desktop installers as
release assets. The builder reads the release tag and asset digest from the
GitHub Releases API.

- Android assets must have a `sha256` digest. GitHub generates one for new
  release assets; older releases without a digest are rejected.
- The release tag becomes the version name (`v3.0.1` → `3.0.1`).
- `versionCode` is optional. When absent, the client compares the version name
  (semver) for update checks. A future CI step will extract the APK's
  `versionCode` automatically.
- Signing certificate pinning is per app. Add `signingCertSha256` to
  `store/apps/<id>/app.json` and keep the signing key stable.

## 2. Update the store source

`store/apps/<id>/app.json` describes the app, category, platforms, release asset
patterns and local artwork. It is the only file a maintainer edits. Do not add
asset version counters; the builder names output files by content hash.

```sh
dart run tool/build_store.dart --base-url https://apps.fadseclab.com
```

The output is `build/store/v1/index.json` plus `build/store/v1/assets/`.

## 3. Publish the manifest and assets

Deploy `build/store/` to `https://apps.fadseclab.com/` using a static host
(Cloudflare Pages is the recommended target). The `web/_redirects` and
`web/_headers` files apply to the web client; the store output needs:

- `index.json` with `Cache-Control: no-cache` (or a short max-age) so ETag
  revalidation works.
- `v1/assets/*` with `Cache-Control: public, max-age=31536000, immutable`.

## Release resolution

Only CI calls `api.github.com`. The client fetches the static manifest, so app
launches never consume the GitHub rate limit. Use an authenticated token in CI
(5,000 requests/hour). One manifest build currently makes one request per app.

When the app repositories are consolidated, replace polling with a
`repository_dispatch` from each app's release workflow. The manifest shape and
client stay unchanged.

## Rollback

The manifest is a static artifact. Redeploy the previous `index.json` and assets
to roll back a bad store update. App binaries are immutable once published; use
a new version code/name for a fixed release.
