#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

smoke_post="content/blog/__series-smoke-test.md"
cleanup() {
  rm -f "$smoke_post"
  rm -rf public-preview public-series-smoke
}
trap cleanup EXIT

test -d themes/poison || {
  echo "Poison theme submodule is missing. Run: git submodule update --init --recursive" >&2
  exit 1
}

# Build exactly as Cloudflare does for the production branch.
CF_PAGES_BRANCH=main HUGO_DESTINATION=public ./scripts/cloudflare-build.sh

for path in index.html about/index.html projects/index.html blog/index.html updates/index.html images/digital_cat_art.jpeg; do
  test -s "public/$path" || {
    echo "Missing generated output: public/$path" >&2
    exit 1
  }
done

expected_updates="$(find content/updates -maxdepth 1 -type f -name '20*.md' | wc -l | tr -d ' ')"
actual_updates="$(find public/updates -mindepth 2 -type f -name index.html | wc -l | tr -d ' ')"
if [[ "$expected_updates" != "$actual_updates" ]]; then
  echo "Update page count mismatch: expected $expected_updates, found $actual_updates" >&2
  exit 1
fi

grep -o '<base[^>]*>' public/index.html | grep -Fq 'shekhawat.site' || {
  echo "Production canonical base URL is incorrect." >&2
  exit 1
}

# Simulate the URL Cloudflare supplies to a branch preview.
CF_PAGES_BRANCH=preview \
CF_PAGES_URL=https://preview.example.pages.dev \
HUGO_DESTINATION=public-preview \
  ./scripts/cloudflare-build.sh

grep -o '<base[^>]*>' public-preview/index.html | grep -Fq 'preview.example.pages.dev' || {
  echo "Preview base URL is incorrect." >&2
  exit 1
}

# Exercise Poison's built-in series taxonomy and per-post series navigation
# without committing a fake article to the real content.
if [[ -e "$smoke_post" ]]; then
  echo "Refusing to overwrite $smoke_post" >&2
  exit 1
fi

cat > "$smoke_post" <<'EOF'
+++
title = "Series smoke test"
slug = "series-smoke-test"
date = "2026-12-01T00:00:00Z"
draft = false
series = "fast.ai"
+++

Temporary content used only to verify series navigation.
EOF

hugo --minify --destination public-series-smoke

test -s public-series-smoke/blog/series-smoke-test/index.html || {
  echo "Series smoke-test article was not generated." >&2
  exit 1
}

series_pages="$(find public-series-smoke/series -mindepth 2 -type f -name index.html 2>/dev/null | wc -l | tr -d ' ')"
if [[ "$series_pages" -lt 1 ]]; then
  echo "Hugo did not generate a series term page." >&2
  exit 1
fi

grep -Fq 'Other posts in this series' public-series-smoke/blog/series-smoke-test/index.html || {
  echo "Poison's per-post series navigation was not rendered." >&2
  exit 1
}

echo "Hugo production, Cloudflare preview, routes, cat asset, update archive, and fast.ai series checks passed."
