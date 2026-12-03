# shekhawat.site

Personal site built with [Hugo](https://gohugo.io) and the [Poison](https://github.com/lukeorth/poison) theme.

The existing Poison theme, its colour palette, and the cat image are intentionally retained. The site stays static: no frontend framework, package manager, external font service, analytics, or third-party runtime dependency is added.

## Structure

- `content/projects/` — project write-ups
- `content/blog/` — technical writing, including the fast.ai series
- `content/updates/` — dated work and study logs
- `content/about/` — about page
- `themes/poison/` — pinned Hugo theme submodule

## Fast.ai series

Each entry is an ordinary blog post. Poison already supports series navigation through Hugo's `series` taxonomy.

Create a draft:

```sh
hugo new --kind fast-ai blog/01-first-notes.md
```

The archetype adds `series = "fast.ai"`. Publish it by changing `draft = true` to `draft = false` (or removing the draft field). Poison automatically links the other entries in the series.

## Local development

Clone with the theme submodule:

```sh
git clone --recurse-submodules https://github.com/shekhawatxyz/shekhawat-site.git
cd shekhawat-site
```

Run the site:

```sh
hugo server --buildDrafts
```

Run the production build and smoke tests:

```sh
./scripts/check-build.sh
```

## Codex CLI

From the repository root, start Codex with workspace write access and approval for commands that need it:

```sh
codex --sandbox workspace-write --ask-for-approval on-request
```

Ask it to inspect the current branch, run `./scripts/check-build.sh`, review the generated routes and report problems. Do not ask it to change the Poison theme, palette, cat image, or deploy the site.

## Cloudflare Pages

This remains a static Hugo site on the free Cloudflare Pages plan.

- Production branch: `main`
- Build command: `bash scripts/cloudflare-build.sh`
- Build output directory: `public`
- Root directory: repository root

Cloudflare's current Pages build image defaults to Hugo `0.147.7`. For reproducible builds, set `HUGO_VERSION=0.147.7` in both Production and Preview environments. The GitHub Actions workflow uses the same version. Non-production branches and pull requests receive Cloudflare preview deployments when Git integration is enabled.
