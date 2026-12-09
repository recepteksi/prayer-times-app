#!/bin/zsh
# Puts the current release APK into the download site (site/) and writes
# site/update.json, which the page reads for version/size/date. The same file
# has the app's remote-update format (android/.../Updater.kt), so the app can
# later use https://<site>/update.json as its UPDATE_URL.
#
# Usage: tool/publish_site.sh [path/to/app-release.apk]
#   SITE_URL=https://example.vercel.app  absolute base for the "apk" field
#   FAJR_RULE=winter|summer              copied into update.json (default: winter)
# Then deploy: cd site && vercel deploy --prod
set -euo pipefail
cd "${0:A:h}/.."

apk=${1:-build/app/outputs/flutter-apk/app-release.apk}
[[ -f $apk ]] || { echo "APK not found: $apk" >&2; exit 1; }

aapt2=$(ls -d ~/Library/Android/sdk/build-tools/*/aapt2 | tail -1)
badging=$($aapt2 dump badging "$apk")
code=$(sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" <<< "$badging" | head -1)
name=$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" <<< "$badging" | head -1)

file="PrayerTimes-$name.apk"
find site/download -name '*.apk' -delete   # only the newest APK is published
cp "$apk" "site/download/$file"

sha=$(shasum -a 256 "site/download/$file" | cut -d' ' -f1)
size=$(stat -f %z "site/download/$file")
# The app's UPDATE_URL points at this site (lib/data/app_update.dart), and the
# Android updater needs an absolute "apk" URL — so default to the live site.
base=${SITE_URL:-https://prayer-times-tv.vercel.app}

cat > site/update.json <<EOF
{
  "versionCode": $code,
  "versionName": "$name",
  "apk": "$base/download/$file",
  "sha256": "$sha",
  "size": $size,
  "date": "$(date -r "$apk" +%Y-%m-%d)",
  "fajrRule": "${FAJR_RULE:-winter}"
}
EOF

# /apk always points at the newest file (short address to type on a TV).
# It goes through site/api/apk.js, which logs the download and redirects.
sed -i '' "s#/api/apk?f=[^\"]*\"#/api/apk?f=$file\"#" site/vercel.json

# Text search engines read without running the page's script: version, size, sitemap date.
mb=$((size / 1048576))
sed -i '' -e "s/\"softwareVersion\": \"[^\"]*\"/\"softwareVersion\": \"$name\"/" \
  -e "s/\"fileSize\": \"[^\"]*\"/\"fileSize\": \"$mb MB\"/" \
  -e "s/Sürüm [0-9.]* · APK · [0-9]* MB/Sürüm $name · APK · $mb MB/g" site/index.html
sed -i '' "s#<lastmod>[^<]*</lastmod>#<lastmod>$(date +%Y-%m-%d)</lastmod>#" site/sitemap.xml

echo "site/ now offers $file ($((size / 1048576)) MB, sha256 $sha)"
