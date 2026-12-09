#!/bin/zsh
# One command for the Quran data: downloads what is missing (cached, paced), builds the
# kit's text and the app's bundled recitations, keeps pubspec's audio folders in step,
# and prints only a short summary (cheap to read).
#   QURAN_RECITERS="alafasy:parts"           (default)  one reciter, the passage list
#   QURAN_RECITERS="alafasy:full,husary:parts"           add more later
set -euo pipefail
cd "${0:A:h}/../.."
export QURAN_RECITERS=${QURAN_RECITERS:-}
log=build/quran_build.log; mkdir -p build; : > $log
q=tool/quran
ids=(${(s:,:)QURAN_RECITERS})
qdc() { python3 -c "import sys;sys.path.insert(0,'$q');from build_audio import KNOWN;print(KNOWN['$1']['qdc'])"; }
python3 $q/fetch_data.py text >>$log 2>&1
python3 $q/build_text.py >>$log 2>&1
for entry in $ids; do
  id=${entry%%:*}; mode=${entry##*:}; n=$(qdc $id)
  python3 $q/fetch_data.py timings $n >>$log 2>&1
  # All chapters: "full" bundles them; "parts" streams them (and needs them for the basmala pause).
  if true; then surahs=($(seq 1 114)); else
    surahs=($(python3 -c "import sys;sys.path.insert(0,'$q');from plan import parts,merged;print(' '.join(sorted({str(s) for s,a,b in merged([r for rs in parts() for r in rs])},key=int)))"))
  fi
  python3 $q/fetch_data.py audio $n $surahs >>$log 2>&1
done
python3 $q/build_audio.py >>$log 2>&1
# pubspec lists each reciter folder (Flutter asset folders are not recursive).
python3 - <<'PY'
import os, re
dirs = sorted(d for d in os.listdir('assets/quran_audio') if os.path.isdir(f'assets/quran_audio/{d}'))
p = open('pubspec.yaml').read()
p = re.sub(r'(    - assets/quran_audio/\n)(?:    - assets/quran_audio/[^\n]+/\n)*', lambda m: m.group(1) + ''.join(f'    - assets/quran_audio/{d}/\n' for d in dirs), p)
open('pubspec.yaml', 'w').write(p)
PY
echo "quran: $(tail -1 $log) · reciters: $QURAN_RECITERS · log: $log"
