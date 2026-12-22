#!/bin/zsh
# Lists the voice files the owner uploaded to the Drive folder prayer_times
# (quran_app/readers/<reciter>/<sss>.opus; found by folder name) with the publishing service account (read only)
# and writes tool/quran/cache/modules/<reciter>_drive.json: surah → {id, bytes, md5}.
#   tool/quran/drive_voices.sh
set -euo pipefail
cd "${0:A:h}/../.."
SA_KEY=${DRIVE_SA_KEY:-$HOME/.config/prayer-times-tv/drive-sa.json}
source <(sed -n '/^b64url()/p;/^sa_token() {/,/^}/p' tool/push_drive.sh)
token=$(sa_token)
api=https://www.googleapis.com/drive/v3/files
q() { curl -fsS -G "$api" -H "Authorization: Bearer $token" --data-urlencode "q=$1" \
  --data-urlencode 'fields=files(id,name,size,md5Checksum,mimeType),nextPageToken' \
  --data-urlencode 'pageSize=1000' --data-urlencode "${2:-x=}"; }
mkdir -p tool/quran/cache/modules
for rec in alafasy altikulac bicer collak topcuoglu sehitoglu husary minshawi; do
  folders=$(q "name = '$rec' and mimeType = 'application/vnd.google-apps.folder' and trashed = false" |
    python3 -c 'import json,sys;print(" ".join(f["id"] for f in json.load(sys.stdin)["files"]))')
  [[ -n $folders ]] || { echo "$rec: no folder"; continue; }
  for f in ${=folders}; do q "'$f' in parents and trashed = false" | python3 -c 'import json,sys;print(json.dumps(json.load(sys.stdin)))'; done |
    python3 -c '
import hashlib,json,os,sys,re
out={}
def local(name):
    f=f"build/quran_online/{sys.argv[1]}/{name}"
    return hashlib.md5(open(f,"rb").read()).hexdigest() if os.path.exists(f) else None
for line in sys.stdin:
    if not line.strip(): continue
    for f in json.loads(line)["files"]:
        m=re.fullmatch(r"(\d{3})\.opus",f["name"])
        a=re.fullmatch(r"(asr_[\d_]+)\.opus",f["name"])  # aşr recordings: keyed by name
        if not (m or a): continue
        key=str(int(m[1])) if m else a[1]
        # A corrected recording is a second file of the same name (installed apps keep the
        # old one, whose timings they hold): the copy equal to the local build counts.
        if key in out and f.get("md5Checksum")!=local(f["name"]): continue
        out[key]={"id":f["id"],"bytes":int(f["size"]),"md5":f.get("md5Checksum")}
json.dump(out,open(f"tool/quran/cache/modules/{sys.argv[1]}_drive.json","w"),indent=0)
print(sys.argv[1], len(out), "files,", round(sum(v["bytes"] for v in out.values())/1e6), "MB")
' $rec
done
