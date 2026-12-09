#!/bin/sh
# Writes update.json for the remote update (see docs/UPDATES.md).
# Usage: [FAJR=winter|summer] tool/make_update_json.sh <apk> <public APK download URL>  > update.json
# FAJR = Diyanet's current morning-prayer rule, used by TVs set to "Otomatik" (default winter).
set -e
apk="$1"; url="$2"
[ -f "$apk" ] && [ -n "$url" ] || { echo "usage: $0 <apk> <apk-url>" >&2; exit 1; }
ver=$(sed -n 's/^version: *//p' "$(dirname "$0")/../pubspec.yaml")
name=${ver%+*}; code=${ver#*+}
sha=$(shasum -a 256 "$apk" | cut -d' ' -f1)
fajr=${FAJR:-winter}
case "$fajr" in winter|summer) ;; *) echo "FAJR must be winter or summer" >&2; exit 1;; esac
printf '{"versionCode": %s, "versionName": "%s", "apk": "%s", "sha256": "%s", "fajrRule": "%s"}\n' "$code" "$name" "$url" "$sha" "$fajr"
