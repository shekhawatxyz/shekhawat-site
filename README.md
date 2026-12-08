# shekhawat.site

Personal site built with [Hugo](https://gohugo.io) and the [Poison](https://github.com/lukeorth/poison) theme.

The existing Poison theme, its colour palette, and the binary-art avatar are intentionally retained. The site stays static: no frontend framework, package manager, external font service, analytics, or third-party runtime dependency is added.

## Structure

- `content/projects/` — project write-ups
- `content/blog/` — technical writing, including the AI Journey series
- `content/updates/` — dated work and study logs
- `content/about/` — about page
- `themes/poison/` — pinned Hugo theme submodule

## AI Journey

AI Journey is a recurring series within the blog, accessible from the sidebar and at `/series/ai-journey/`. New posts remain in `content/blog/`, preserving existing URLs.

Create a fast.ai lesson draft:

```sh
hugo new --kind fast-ai blog/lesson-2.md
```

Create any other AI Journey draft (experiments, paper reproductions, or study notes):

```sh
hugo new --kind ai-journey blog/my-experiment.md
```

Both archetypes add `series = "AI Journey"`; the fast.ai archetype also adds a fast.ai tag. For unrelated essays, use `hugo new blog/my-post.md`.

Publish by changing `draft = true` to `draft = false` (or removing the draft field). Poison automatically links other entries in the series.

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

Ask it to inspect the current branch, run `./scripts/check-build.sh`, review the generated routes and report problems. Do not ask it to change the Poison theme, palette, avatar, or deploy the site.

## Cloudflare Pages

This remains a static Hugo site on the free Cloudflare Pages plan.

- Production branch: `main`
- Build command: `bash scripts/cloudflare-build.sh`
- Build output directory: `public`
- Root directory: repository root

Cloudflare's current Pages build image defaults to Hugo `0.147.7`. For reproducible builds, set `HUGO_VERSION=0.147.7` in both Production and Preview environments. The GitHub Actions workflow uses the same version. Non-production branches and pull requests receive Cloudflare preview deployments when Git integration is enabled.
