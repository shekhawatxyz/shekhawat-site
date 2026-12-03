#!/usr/bin/env bash
set -euo pipefail

args=(--minify)

# Production uses hugo.toml's canonical domain. Cloudflare preview deployments
# must use their unique URL because Poison emits absolute canonical/base links.
if [[ "${CF_PAGES_BRANCH:-main}" != "main" && -n "${CF_PAGES_URL:-}" ]]; then
  args+=(--baseURL "${CF_PAGES_URL%/}/")
fi

if [[ -n "${HUGO_DESTINATION:-}" ]]; then
  args+=(--destination "$HUGO_DESTINATION")
fi

hugo "${args[@]}"
