# Deployment

## Current web teaser

The web preview is the real Flutter web app built with
`--dart-define=FADSTORE_TEASER=true`. It keeps the full catalog layout and
shows a compact "Web preview / coming soon" notice in the body. The manual
workflow `.github/workflows/pages-teaser.yml` deploys it together with the
catalog manifest at `/v1/index.json` and `/v1/assets/`. The Android app keeps
working while the web client is unfinished.

1. In the repository, open **Settings → Pages** and set the source to
   **GitHub Actions**.
2. Set the custom domain to `apps.fadseclab.com`.
3. Run **Actions → Deploy web teaser → Run workflow**.
4. In Cloudflare DNS, add:
   - Type `CNAME`
   - Name `apps`
   - Target `anonfaded.github.io`
   - Proxy status **DNS only** (grey cloud)

Do not add a `CNAME` file by hand. GitHub ignores `CNAME` files when a site is
deployed by a GitHub Actions workflow; the custom domain is stored in the Pages
settings. The DNS `CNAME` record above is still required for the subdomain.

GitHub Pages issues the TLS certificate after DNS resolves. Do not proxy the
record through Cloudflare while GitHub is issuing it.

## Local teaser

```sh
dart run tool/build_store.dart --base-url http://<LAN-IP>:8082 --offline
flutter build web --release \
  --dart-define=FADSTORE_MANIFEST_URL=http://<LAN-IP>:8082/v1/index.json \
  --dart-define=FADSTORE_TEASER=true
cp -R build/web build/teaser-web
mkdir -p build/teaser-web/v1
cp -R build/store/v1/. build/teaser-web/v1/
python3 tool/preview_server.py --port 8082 --root build/teaser-web
```

Open `http://localhost:8082` or `http://<LAN-IP>:8082` on a phone.

## When the web client is ready

Build and deploy `build/web` instead of `web_teaser`, but keep `/v1` and
`/v1/assets` on the same host:

```sh
flutter build web --release \
  --dart-define=FADSTORE_MANIFEST_URL=https://apps.fadseclab.com/v1/index.json
```

Copy `build/web` to the Pages root, then copy `build/store/v1` to `/v1`. Keep
`.nojekyll`.

## Branches and environments

No long-lived release branch is required. Use `main`, tag releases
(`v0.1.0`), and GitHub Environments for approvals. A `release` branch only
helps if someone else needs to hotfix production while `main` moves; it adds
merge cost, so skip it for now.

## Staging

GitHub Pages supports one custom domain per site. For a branded staging
subdomain, use Cloudflare Pages connected to the same repository, or use the
default `anonfaded.github.io/<repo>` URL for previews. Do not point two
Cloudflare CNAMEs at the same GitHub Pages site.

## Supabase later

GitHub Pages stays the static frontend. Supabase adds auth, Postgres and
realtime from the browser; it does not require moving the frontend host.
`supabase-js`/`postgrest` use the public anon key with Row Level Security, so
no server secret is shipped.

You will still need database work: schema, RLS policies, auth providers and
migrations. Those are Supabase migrations, not a hosting migration.
