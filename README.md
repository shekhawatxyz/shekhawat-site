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

Add one original JPEG or PNG to `static/images/` and link to it with standard Markdown and descriptive alt text. Hugo Extended automatically generates responsive WebP variants for larger images and preserves the original files; no per-post image work is required. To feature the image on the homepage, set `social_image` to its site path and add `social_image_alt`.

Publish by changing `draft = true` to `draft = false` (or removing the draft field). Previous/next navigation is generated within the series, along with the existing series archive.

## Git workflow

`main` is the only branch in this repository, locally and on GitHub. This applies to manual changes, downloaded scripts, and changes made by coding agents.

1. Start on `main` with a clean working tree. Run `git pull --ff-only` to sync with GitHub.
2. Work directly on `main`. Review `git status --short` and `git diff` after making edits or running a script. Commit the intended files and clear any temporary files you created.
3. Push with `git push origin main`. Check that `git status --short --branch` shows `main` in sync with `origin/main` and no pending changes. Use `git branch --list` and `git ls-remote --heads origin` to verify that `main` is the only branch.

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

External site links are checked on each GitHub build and every Monday. Only confirmed HTTP 404/410 responses fail the check; other errors are printed as warnings.

When posting a lesson to Twitter/X, use a tagged URL to distinguish it in edge analytics, e.g. `https://shekhawat.site/blog/lesson-2/?utm_source=twitter&utm_medium=social&utm_campaign=fastai`. Keep canonical URLs and internal links untagged.

## Codex CLI

From the repository root, start Codex with workspace write access and approval for commands that need it:

```sh
codex --sandbox workspace-write --ask-for-approval on-request
```

Ask it to follow the Git workflow above, run `./scripts/check-build.sh`, review the generated routes and report problems. Do not ask it to change the Poison theme, palette, avatar, or deploy the site.

## Cloudflare Pages

This remains a static Hugo site on the free Cloudflare Pages plan.

- Production branch: `main`
- Build command: `hugo`
- Build output directory: `public`
- Root directory: repository root

Production currently uses Hugo Extended 0.163.1, pinned in CI. The Cloudflare build command is `hugo`; local smoke checks also exercise the explicit production and preview build script.

`llms.txt` is generated from published writing, notebook/resource lists, and projects. `robots.txt` is separate and allows crawling, with a sitemap link.
