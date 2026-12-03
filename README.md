# shekhawat.site

Personal site built with [Hugo](https://gohugo.io) and the [Nuno](https://github.com/that-daniel/nuno) theme.

The theme is pinned to **v0.3.0**. Use Hugo Extended **0.158.0 or newer**.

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

## Building

```sh
hugo --minify
```

A GitHub Actions workflow builds the site with Hugo Extended 0.158.0 on pushes and pull requests.
