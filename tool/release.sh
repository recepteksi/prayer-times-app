#!/bin/zsh
# One-command OTA release: test → build → push to Drive.
# Bump `version:` in pubspec.yaml first (the build number must be higher than
# the one live on Drive, or TVs ignore it — this script refuses to push then).
#
# Usage: tool/release.sh            # FAJR_RULE=winter|summer (default winter)
set -euo pipefail
cd "${0:A:h}/.."
export JAVA_HOME=${JAVA_HOME:-/opt/homebrew/opt/openjdk@17}

local_code=$(sed -n 's/^version: .*+\([0-9]*\)$/\1/p' pubspec.yaml)
live_code=$(curl -fsSL "https://drive.usercontent.google.com/download?id=1LSt3wycu5MQF4kYpSrynFee8W9EoIiua&export=download&confirm=t" |
  python3 -c 'import json,sys;print(json.load(sys.stdin)["versionCode"])')
if (( local_code <= live_code )); then
  echo "pubspec build number $local_code is not above the live $live_code — bump version: in pubspec.yaml" >&2
  exit 1
fi

flutter test
# Obfuscated: names in the compiled Dart code are scrambled; the symbols stay on this machine.
flutter build apk --release --target-platform android-arm,android-arm64 --obfuscate --split-debug-info=build/symbols/apk
tool/push_drive.sh build/app/outputs/flutter-apk/app-release.apk
