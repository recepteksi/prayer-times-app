#!/bin/zsh
# Builds the web version (for TV browsers without Android: LG webOS, Samsung
# Tizen, Hisense VIDAA…) into site/app/, served at <site>/app.
# The version comes from pubspec.yaml; the page reloads itself when
# site/update.json names a newer versionCode.
# Then deploy: cd site && vercel deploy --prod
set -euo pipefail
cd "${0:A:h}/.."

version=$(sed -n 's/^version: *//p' pubspec.yaml)   # 1.6.0+19
name=${version%%+*}; code=${version##*+}

flutter build web --release --base-href /app/ --no-web-resources-cdn --pwa-strategy=none \
  --dart-define=APP_VERSION="$name" --dart-define=APP_BUILD="$code"

rm -rf site/app
cp -R build/web site/app
rm -f site/app/flutter_service_worker.js site/app/.last_build_id site/app/*.map
# Only CanvasKit is used (not the Wasm build): drop the other renderers and debug symbols.
rm -rf site/app/canvaskit/{skwasm,skwasm_heavy,wimp}.* site/app/canvaskit/webparagraph
find site/app -name '*.symbols' -delete
# Quran recitations: the web version streams the same clips online (quran_sync uses each
# clip's chapter URL on the web), so the bundled audio stays out of the site.
find site/app/assets/assets/quran_audio -name '*.opus' -delete 2>/dev/null || true
echo "site/app = web version $name ($code), $(du -sh site/app | cut -f1)"
