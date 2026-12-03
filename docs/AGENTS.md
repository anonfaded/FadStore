# AGENTS.md — Documentation

Documentation-scope instructions. The root [`AGENTS.md`](../AGENTS.md) covers
the project; this file covers `docs/` only.

## Layout

- [`home.md`](home.md) — index; every page is linked here.
- `architecture/` — system design, data contracts and decisions.
- `development/` — setup, release and tooling.
- `features/` — user-visible behaviour and platform rules.

New pages go in the matching folder and are added to [`home.md`](home.md). A new
top-level folder requires updating this file and `home.md`.

## Names

- Lowercase, hyphen-separated: `store-manifest.md`.
- No underscores, spaces or capitals; `AGENTS.md` is the only exception.
- Don't repeat the folder name: `architecture/catalog.md`, not
  `catalog-architecture.md`.

## Links

- Relative Markdown links only: `../features/catalog.md`.
- Link related pages instead of duplicating content.
- Keep `home.md` entries in sync with renames and deletions.

## Content

- One subject per page; split long pages.
- Commands in fenced code blocks, from the repository root.
- State the current behaviour, not a changelog or session note.
- No secrets, tokens, signing keys or personal data.
- Prefer concrete file paths over descriptions of where code "should" live.
