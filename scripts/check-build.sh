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

for path in index.html about/index.html projects/index.html blog/index.html blog/lesson-1/index.html blog/lesson-2/index.html favicon.png favicon.ico robots.txt sitemap.xml llms.txt series/ai-journey/index.html updates/index.html search/index.html search/index.json images/mishti-avatar.jpg; do
  test -s "public/$path" || {
    echo "Missing generated output: public/$path" >&2
    exit 1
  }
done

# Both published lessons should link to each other in chronological order.
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path

class Nav(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = set()
    def handle_starttag(self, tag, attrs):
        if tag == "a":
            a = dict(attrs)
            self.links.add((a.get("rel"), a.get("href")))

for lesson, rel, target in [(1, "next", 2), (2, "prev", 1)]:
    parser = Nav()
    parser.feed(Path(f"public/blog/lesson-{lesson}/index.html").read_text())
    assert (rel, f"/blog/lesson-{target}/") in parser.links, f"Missing {rel} lesson navigation"
PY

# Confirm the sidebar references the generated avatar, not the old cat.
grep -Fq '/images/mishti-avatar.jpg' public/index.html || {
  echo "Mishti avatar is missing from the generated homepage."
  exit 1
}

# Ensure the About section actually renders its Markdown content, not just
# an empty section archive.
grep -Fq 'programmer interested in machine learning and software systems' public/about/index.html || {
  echo "About page content is missing from the generated page." >&2
  exit 1
}

# Keep the dated log's filename and content date aligned.
python3 - <<'PY'
from pathlib import Path
import re
import sys

errors = []
files = sorted(Path("content/updates").glob("20*.md"))
for path in files:
    text = path.read_text(encoding="utf-8")
    match = re.search(r"""(?m)^date\s*=\s*['"]([^'"]+)['"]""", text)
    if not match:
        errors.append(f"{path}: missing date")
    elif match.group(1)[:10] != path.stem:
        errors.append(f"{path}: filename day {path.stem} != front matter date {match.group(1)}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"Checked {len(files)} dated updates: filenames and front matter dates match.")
PY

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

# Check local links and images in rendered page content (not external sites).
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urljoin, urlsplit

root = Path("public")
errors = []
class Links(HTMLParser):
    in_main = False
    def handle_starttag(self, tag, attrs):
        if tag == "main":
            self.in_main = True
        if self.in_main and tag in ("a", "img"):
            attr = dict(attrs)
            link = attr.get("href" if tag == "a" else "src")
            if link:
                self.links.append(link)
    def handle_endtag(self, tag):
        if tag == "main":
            self.in_main = False

for page in root.rglob("*.html"):
    parser = Links()
    parser.links = []
    parser.feed(page.read_text(encoding="utf-8"))
    relative = page.relative_to(root).as_posix()
    base = "https://shekhawat.site/" + relative.removesuffix("index.html")
    for link in parser.links:
        if link.startswith("#"):
            continue
        url = urlsplit(urljoin(base, link))
        if url.scheme not in ("http", "https") or url.netloc != "shekhawat.site":
            continue
        target = root / unquote(url.path).lstrip("/")
        if not (target.is_file() or (target / "index.html").is_file()):
            errors.append(f"{relative}: {link}")
if errors:
    raise SystemExit("Broken internal content links:\n" + "\n".join(sorted(set(errors))))
print("Internal content links and images checked.")
PY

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
series = "AI Journey"
+++

Temporary content used to verify series navigation and automatic image processing.

![A test of the existing large source image](/images/lesson-1/openfake-batch.png)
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

grep -Fq '/series/ai-journey/' public/index.html || {
  echo "AI Journey navigation link is missing." >&2
  exit 1
}

grep -Fq 'Other posts in this series' public-series-smoke/blog/series-smoke-test/index.html || {
  echo "Poison's per-post series navigation was not rendered." >&2
  exit 1
}

if hugo version | grep -q '+extended'; then
  grep -Eq '/images/lesson-1/openfake-batch_hu_[^" ]+\.webp' public-series-smoke/blog/series-smoke-test/index.html || {
    echo "Hugo Extended did not automatically generate a WebP for a new article." >&2
    exit 1
  }
fi

grep -Fq '/blog/series-smoke-test/'  public-series-smoke/llms.txt || {
  echo "The generated llms.txt does not include a newly published article." >&2
  exit 1
}

echo "Hugo production, preview URL, About content, update dates, archive count, Mishti avatar, and AI Journey series checks passed."
