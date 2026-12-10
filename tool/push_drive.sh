#!/usr/bin/env bash
# Publishes the current release APK to Google Drive as the OTA source, by
# OVERWRITING the two fixed-id files in place (a new revision each — the Drive
# web "Manage versions" operation), so their ids/URLs never change and every TV
# polling update.json picks up the new build within 12 h.
#
#   APK file      id 1klwoJZPw9fP30YTwkzBaa18wL1vwz3aI  (PrayerTimes.apk)
#   update.json   id 1LSt3wycu5MQF4kYpSrynFee8W9EoIiua  (lib/data/app_update.dart)
# Both owned by the owner's Google account, shared "anyone with link".
#
# Runs on macOS and on Linux (the release workflow, .github/workflows/release.yml).
#
# Auth: a Google **service account** (the Drive publishing service account,
# project prayer-times-tv on the owner's account) that the owner shared the Drive folder
# "prayer_times" with as Editor. Its JSON key lives OUTSIDE the repo at
#   ~/.config/prayer-times-tv/drive-sa.json   (chmod 600; override: DRIVE_SA_KEY=…)
# The script signs a JWT with it (openssl) and gets a 1-h access token itself,
# so no human token is ever needed. Service-account keys don't expire.
# DRIVE_TOKEN=ya29… still overrides (manual OAuth token), if ever needed.
#
# Usage:
#   tool/push_drive.sh [path/to/app-release.apk]      # FAJR_RULE=winter|summer (default winter)
#   tool/push_drive.sh --check                         # auth + access test only, uploads nothing
set -euo pipefail
cd "$(dirname "$0")/.."

APK_ID=1klwoJZPw9fP30YTwkzBaa18wL1vwz3aI
JSON_ID=1LSt3wycu5MQF4kYpSrynFee8W9EoIiua
APK_URL="https://drive.usercontent.google.com/download?id=$APK_ID&export=download&confirm=t"
SA_KEY=${DRIVE_SA_KEY:-$HOME/.config/prayer-times-tv/drive-sa.json}

b64url() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }

sa_token() {
  [[ -f $SA_KEY ]] || { echo "Service-account key not found: $SA_KEY" >&2; return 1; }
  local email pem now header claims unsigned sig
  email=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["client_email"])' "$SA_KEY")
  pem=$(mktemp); chmod 600 "$pem"
  python3 -c 'import json,sys;sys.stdout.write(json.load(open(sys.argv[1]))["private_key"])' "$SA_KEY" > "$pem"
  now=$(date +%s)
  header=$(printf '{"alg":"RS256","typ":"JWT"}' | b64url)
  claims=$(printf '{"iss":"%s","scope":"https://www.googleapis.com/auth/drive","aud":"https://oauth2.googleapis.com/token","iat":%d,"exp":%d}' \
    "$email" "$now" $((now + 3600)) | b64url)
  unsigned="$header.$claims"
  sig=$(printf '%s' "$unsigned" | openssl dgst -sha256 -sign "$pem" | b64url)
  rm -f "$pem"
  curl -fsS https://oauth2.googleapis.com/token \
    --data-urlencode 'grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer' \
    --data-urlencode "assertion=$unsigned.$sig" |
    python3 -c 'import json,sys;print(json.load(sys.stdin)["access_token"])'
}

token=${DRIVE_TOKEN:-}
[[ -n $token ]] || token=$(sa_token)

if [[ ${1:-} == --check ]]; then
  for id in $APK_ID $JSON_ID; do
    curl -fsS "https://www.googleapis.com/drive/v3/files/$id?fields=name,size,capabilities(canEdit)" \
      -H "Authorization: Bearer $token"; echo
  done
  exit 0
fi

apk=${1:-build/app/outputs/flutter-apk/app-release.apk}
[[ -f $apk ]] || { echo "APK not found: $apk" >&2; exit 1; }

aapt2=$(ls -d "${ANDROID_HOME:-$HOME/Library/Android/sdk}"/build-tools/*/aapt2 | sort -V | tail -1)
badging=$($aapt2 dump badging "$apk")
code=$(sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" <<< "$badging" | head -1)
name=$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" <<< "$badging" | head -1)
sha=$(shasum -a 256 "$apk" | cut -d' ' -f1)
size=$(wc -c < "$apk" | tr -d ' ')

manifest=$(mktemp)
cat > "$manifest" <<EOF
{
  "versionCode": $code,
  "versionName": "$name",
  "apk": "$APK_URL",
  "sha256": "$sha",
  "size": $size,
  "date": "$(date +%Y-%m-%d)",
  "fajrRule": "${FAJR_RULE:-winter}"
}
EOF

echo "Publishing $name (code $code, $((size / 1048576)) MB) to Drive…"

# 1) APK bytes first, so the manifest never names a build that isn't up yet.
echo "  → APK  ($APK_ID)"
curl -fsS -X PATCH \
  "https://www.googleapis.com/upload/drive/v3/files/$APK_ID?uploadType=media&fields=id,size,md5Checksum" \
  -H "Authorization: Bearer $token" \
  -H "Content-Type: application/vnd.android.package-archive" \
  --data-binary @"$apk" ; echo

# 2) update.json bytes.
echo "  → update.json ($JSON_ID)"
curl -fsS -X PATCH \
  "https://www.googleapis.com/upload/drive/v3/files/$JSON_ID?uploadType=media&fields=id,size" \
  -H "Authorization: Bearer $token" \
  -H "Content-Type: application/json" \
  --data-binary @"$manifest" ; echo
rm -f "$manifest"

echo "Verifying the public update.json…"
curl -fsSL "https://drive.usercontent.google.com/download?id=$JSON_ID&export=download&confirm=t"
echo "Done. TVs on an older build update within 12 h (menu check = at once)."
