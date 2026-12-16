#!/usr/bin/env bash
# Deploys the site WITHOUT a release, from a staged copy that keeps everything the last
# release put there (docs/RELEASING.md "Site only"). Photos need no deploy: they are added
# on the site itself (/photos?key=…).
#
#   live update.json, download page (/), sitemap.xml  → fetched from the live site
#   live APK                                          → fetched, SHA-256 must match update.json
#   site/app (web app)                                → built as the live version; its
#                                                       main.dart.js must equal the live one
#
# Stops before deploying if anything would differ from the live release, so mosque TVs
# and the web app never change here. Usage: tool/deploy_site_only.sh
# SITE_CHANGES=1 lets changed site files (API, /photos, vercel.json) go live; the download page
# stays the live one unless PAGE=1 (its version list is refreshed either way). DRY_RUN=1 runs every check and stops before deploying.
set -euo pipefail
cd "$(dirname "$0")/.."

live=${SITE_URL:-https://prayer-times-tv.vercel.app}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
stage="$tmp/site"
fail() { echo "STOPPED: $*" >&2; exit 1; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }

echo "1/5 Reading the live release…"
curl -sf "$live/update.json" -o "$tmp/update.json" || fail "cannot read $live/update.json"
read -r name code apk apk_sha < <(python3 -c '
import json, sys
d = json.load(open(sys.argv[1]))
print(d["versionName"], d["versionCode"], d["apk"], d["sha256"])' "$tmp/update.json")
echo "    live version $name ($code)"

# Unreleased edits in site/ go live only on purpose.
if [[ ${SITE_CHANGES:-} == 1 ]]; then
  echo "    site files going live with this deploy:"
  git diff --stat "v$name" -- site ':(exclude)site/index.html' || true
elif git rev-parse -q --verify "refs/tags/v$name" >/dev/null; then
  git diff --quiet "v$name" -- site ':(exclude)site/backgrounds' \
    || fail "site/ has changes besides backgrounds since v$name; release them first, or SITE_CHANGES=1"
else
  echo "    (tag v$name not here; run 'git fetch --tags' for the extra site/ check)"
fi

echo "2/5 Web app as $name ($code)…"
curl -sf "$live/app/main.dart.js" -o "$tmp/main.dart.js" || fail "cannot read the live web app"
if [[ ! -f site/app/main.dart.js || $(sha site/app/main.dart.js) != $(sha "$tmp/main.dart.js") ]]; then
  APP_VERSION=$name APP_BUILD=$code tool/build_web.sh >/dev/null
fi
[[ $(sha site/app/main.dart.js) == $(sha "$tmp/main.dart.js") ]] \
  || fail "the web app built here differs from the live one (code changed since $name); release instead"

echo "3/5 Staging the site with the live release files…"
cp -R site "$stage"
cp "$tmp/update.json" "$stage/update.json"
curl -sf "$live/" -o "$stage/index.html" || fail "cannot read the live page"
# PAGE=1: this checkout's download page with the live version's number and size on it.
if [[ ${PAGE:-} == 1 ]]; then
  python3 - "$stage/index.html" site/index.html <<'PY'
import re, sys
live, page = (open(p, encoding="utf-8").read() for p in sys.argv[1:])
for field in (r'"softwareVersion": "[^"]*"', r'"fileSize": "[^"]*"', r"Sürüm [0-9.]* · APK · [0-9]* MB"):
    page = re.sub(field, lambda _: re.search(field, live)[0], page)
open(sys.argv[1], "w", encoding="utf-8").write(page)
PY
fi
python3 tool/site_version_notes.py "$stage/index.html" "$name"
curl -sf "$live/sitemap.xml" -o "$stage/sitemap.xml" || fail "cannot read the live sitemap"
(( $(wc -c < "$stage/index.html") > 10000 )) || fail "the live page looks wrong (too small)"
rm -rf "$stage/download" && mkdir "$stage/download"
curl -sf "$apk" -o "$stage/download/${apk##*/}" || fail "cannot download $apk"
[[ $(sha "$stage/download/${apk##*/}") == "$apk_sha" ]] || fail "the live APK does not match update.json"

[[ ${DRY_RUN:-} == 1 ]] && { echo "DRY RUN: all checks passed, nothing deployed."; exit 0; }
echo "4/5 Deploying…"
(cd "$stage" && vercel deploy --prod --yes >/dev/null 2>"$tmp/deploy.log") \
  || { cat "$tmp/deploy.log" >&2; fail "vercel deploy failed"; }

echo "5/5 Checking the live site…"
curl -sf "$live/backgrounds/backgrounds.json" -o "$tmp/bg.json"
python3 -c 'import json,sys; assert json.load(open(sys.argv[1]))["images"]' "$tmp/bg.json" \
  || fail "the live photo list is broken after the deploy"
curl -sf "$live/update.json" | cmp -s - "$tmp/update.json" || fail "live update.json changed!"
echo "Done: $(python3 -c 'import json,sys;print(len(json.load(open(sys.argv[1]))["images"]))' "$tmp/bg.json") photos live, app still $name ($code)."
