#!/usr/bin/env python3
"""Check external links in all published pages. Hard failures: confirmed 404/410."""
from concurrent.futures import ThreadPoolExecutor
from html.parser import HTMLParser
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit, urldefrag
from urllib.request import Request, urlopen
import time
import re

class Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = set()

    def handle_starttag(self, tag, attrs):
        if tag == "a":
            href = dict(attrs).get("href", "")
            url = urlsplit(href)
            if url.scheme in ("http", "https") and url.hostname != "shekhawat.site":
                self.links.add(urldefrag(href)[0])

def check(url):
    for attempt in range(2):
        try:
            req = Request(url, headers={"User-Agent": "shekhawat.site link checker/1.0"})
            with urlopen(req, timeout=15):
                return "ok", url, ""
        except HTTPError as exc:
            status = exc.code
            if status in (404, 410) and attempt == 0:
                time.sleep(1)
                continue
            return ("broken" if status in (404, 410) else "warning"), url, str(status)
        except (URLError, TimeoutError, ValueError) as exc:
            return "warning", url, str(exc)

urls = set()
for page in Path("public").rglob("*.html"):
    parser = Links()
    parser.feed(page.read_text(encoding="utf-8"))
    urls.update(parser.links)
# The generated machine-readable index also contains Markdown source links.
index = Path("public/llms.txt")
if index.is_file():
    for link in re.findall(r"\]\((https?://[^)\s]+)\)", index.read_text(encoding="utf-8")):
        if urlsplit(link).hostname != "shekhawat.site":
            urls.add(urldefrag(link)[0])
if not urls:
    raise SystemExit("No external site links found; check parser or build.")
with ThreadPoolExecutor(max_workers=8) as pool:
    results = list(pool.map(check, sorted(urls)))
broken = []
for state, url, reason in results:
    if state != "ok":
        print(f"{state.upper()} {url}: {reason}")
    if state == "broken":
        broken.append(url)
print(f"Checked {len(urls)} external links; {len(broken)} confirmed broken.")
raise SystemExit(bool(broken))
