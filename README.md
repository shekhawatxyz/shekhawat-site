# shekhawat.site

Personal site built with [Hugo](https://gohugo.io) and the [Nuno](https://github.com/that-daniel/nuno) theme.

The theme is pinned to **v0.3.0**. Use Hugo **0.158.0 or newer**.

## Structure

- `content/projects/` — project writeups
- `content/blog/` — technical writing and the fast.ai series
- `content/updates/` — short, dated work logs
- `content/about.md` — about page
- `themes/nuno/` — pinned theme submodule

## Writing a fast.ai entry

Create a new article with the fast.ai archetype:

```sh
hugo new --kind fast-ai blog/01-first-notes.md
```

The archetype adds the `series = ["fast.ai"]` front matter. Keep each entry as an ordinary Markdown post in `content/blog/`. Nuno adds chapter navigation once the series has more than one entry. Posts are ordered chronologically by default; if you use `seriesOrder`, set it on every entry.

## Running locally

```sh
hugo server
```

To preview draft posts:

```sh
hugo server --buildDrafts
```

## Cloudflare Pages

The site is deployed on Cloudflare Pages. Configure the project with:

- **Build command:** `./scripts/cloudflare-build.sh`
- **Build output directory:** `public`
- **Environment variable:** `HUGO_VERSION=0.158.0` for both Production and Preview

The build script keeps `https://shekhawat.site/` as the production base URL and uses Cloudflare's `CF_PAGES_URL` for preview deployments.

## Building locally

```sh
hugo --minify
```

GitHub Actions builds both the production and preview configurations with Hugo Extended 0.158.0 on pushes and pull requests.
