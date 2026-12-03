#!/usr/bin/env bash
set -euo pipefail

# Production uses the canonical custom domain from hugo.toml. Cloudflare
# preview deployments use their unique pages.dev URL so canonical links and
# absolute URLs point at the preview rather than the production site.
if [[ -n "${CF_PAGES_URL:-}" && "${CF_PAGES_BRANCH:-}" != "main" ]]; then
  base_url="${CF_PAGES_URL%/}/"
  hugo --minify --baseURL "$base_url"
else
  hugo --minify
fi
