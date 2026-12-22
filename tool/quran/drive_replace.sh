#!/bin/zsh
# Overwrites, in place, the voice files on the owner's Drive whose local build changed
# (md5 differs from tool/quran/cache/modules/<reciter>_drive.json; run drive_voices.sh
# first). Ids and links stay. New files can't be made here: the service account has no
# storage of its own, so the owner uploads those. Stops at the first error.
# Only for files whose timings stay the same: installed apps hold the old timings. When an ayah
# moved (Mâide 82, 2026-12-22) the owner uploads the file anew, beside the old one.
#   tool/quran/drive_replace.sh bicer
set -euo pipefail
cd "${0:A:h}/../.."
rec=$1
SA_KEY=${DRIVE_SA_KEY:-$HOME/.config/prayer-times-tv/drive-sa.json}
source <(sed -n '/^b64url()/p;/^sa_token() {/,/^}/p' tool/push_drive.sh)
token=$(sa_token)
python3 - "$rec" <<'EOF' | while read -r id file; do
import hashlib, json, os, sys
rec = sys.argv[1]
drive = json.load(open(f'tool/quran/cache/modules/{rec}_drive.json'))
d = f'build/quran_online/{rec}'
for f in sorted(os.listdir(d)):
    key = str(int(f[:3])) if f[:3].isdigit() else f[:-5]
    if key in drive and hashlib.md5(open(os.path.join(d, f), 'rb').read()).hexdigest() != drive[key]['md5']:
        print(drive[key]['id'], os.path.join(d, f))
EOF
  echo "  → $file"
  curl -fsS -X PATCH "https://www.googleapis.com/upload/drive/v3/files/$id?uploadType=media&fields=id,size" \
    -H "Authorization: Bearer $token" -H "Content-Type: audio/ogg" --data-binary @"$file" >/dev/null
done
