#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$ROOT_DIR"
npm run build >/dev/null

python3 - "$ROOT_DIR" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys

root = Path(sys.argv[1])
dist = root / "dist"
index = dist / "index.html"

required = [
    index,
    dist / "robots.txt",
    dist / "sitemap.xml",
    dist / "site.webmanifest",
    dist / "assets" / "lithepg-icon.png",
    dist / "assets" / "lithepg-app-snapshot.png",
    dist / "404.html",
    dist / "404.css",
    dist / "favicon.png",
    dist / "apple-touch-icon.png",
    dist / "theme-init.js",
    dist / "_headers",
]
for path in required:
    if not path.is_file() or path.stat().st_size == 0:
        raise SystemExit(f"missing or empty built web asset: {path}")


class SiteParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.local_assets = []
        self.has_description = False
        self.has_title = False
        self.in_title = False

    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        self.in_title = tag == "title"
        for attr in ("href", "src"):
            value = values.get(attr, "")
            if value.startswith("/"):
                self.local_assets.append(value.split("?", 1)[0])
        if tag == "meta" and values.get("name") == "description":
            self.has_description = bool(values.get("content"))

    def handle_endtag(self, tag):
        if tag == "title":
            self.in_title = False

    def handle_data(self, data):
        if self.in_title and data.strip():
            self.has_title = True


parser = SiteParser()
parser.feed(index.read_text())

for asset in sorted(set(parser.local_assets)):
    candidate = dist / asset.removeprefix("/")
    if not candidate.is_file():
        raise SystemExit(f"built HTML references missing local asset: {asset}")

source = "\n".join(
    path.read_text()
    for path in [root / "index.html", root / "src" / "App.jsx", root / "src" / "styles.css"]
)
required_copy = [
    "brew install --cask omarpr/tap/lithepg",
    "https://github.com/omarpr/lithepg",
    "blob/main/CHANGELOG.md",
    "Install the latest release",
    "Build the latest tagged source",
    "brew upgrade --cask lithepg",
    "FAQPage",
    "SoftwareApplication",
]
for value in required_copy:
    if value not in source:
        raise SystemExit(f"required page copy is missing: {value}")

# Claims the app no longer makes: the deterministic drafting fallback was removed in
# v1.0.3, and packaged source builds need Swift 6.4.
for stale_claim in ("safe local fallback", "Swift 6.2"):
    if stale_claim in source:
        raise SystemExit(f"outdated claim remains in the webapp: {stale_claim}")

for stale_version in ("v1.0.0", "Build v1", "git checkout v1"):
    if stale_version in source:
        raise SystemExit(f"version-specific copy remains in the webapp: {stale_version}")

if not parser.has_description:
    raise SystemExit("page is missing a meta description")
if not parser.has_title:
    raise SystemExit("page is missing a title")

# The build prerenders the page, so crawlers get the text without running JavaScript.
built = index.read_text()
for value in ("Connections that stay organized", "Is LithePG free?", "brew install --cask omarpr/tap/lithepg"):
    if value not in built:
        raise SystemExit(f"prerendered HTML is missing page text: {value}")
# The CSP blocks inline styles, so the prerender must not emit any.
if "<style" in built:
    raise SystemExit("prerendered HTML contains inline <style> tags the CSP would block")
# Inline scripts are blocked too; only JSON-LD data blocks may be inline.
import re
for match in re.finditer(r"<script(?![^>]*\bsrc=)([^>]*)>", built):
    if "application/ld+json" not in match.group(1):
        raise SystemExit("built HTML has an inline script the CSP would block")

scripts = list((dist / "static").glob("*.js"))
styles = list((dist / "static").glob("*.css"))
if not scripts or not styles:
    raise SystemExit("Vite did not emit JavaScript and CSS assets")

# Cloudflare Pages serves the security headers from _headers.
headers = (dist / "_headers").read_text()
for value in ("Content-Security-Policy:", "frame-ancestors 'none'", "X-Content-Type-Options: nosniff", "/static/*"):
    if value not in headers:
        raise SystemExit(f"_headers is missing: {value}")

print("webapp checks passed")
PY
