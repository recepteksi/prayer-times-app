#!/usr/bin/env python3
"""Fixes bundled with quran_sync for quran.com readers: the ayahs whose word timings our
aligner filled (cache/patches, tool/quran/patch_qdc.py). The package applies them on top of
the timings it fetches (lib/src/qurancom.dart). No basmala ends: in quran.com's chapter
files ayah 1 starts at 0 ms and a pause after a basmala could not be found reliably
(checked 2026-12-09 on Afâsî, Husarî, Abdulbâsıt).
  ../quran_sync/assets/qurancom/<recitation id>.json  {"patches": {s: {a: [st, en, words]}}}
    python3 tool/quran/build_qurancom_fixes.py
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_audio import CACHE, KNOWN  # noqa: E402
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'quran_sync', 'assets', 'qurancom')



os.makedirs(OUT, exist_ok=True)
for rid, r in KNOWN.items():
    qdc = r['qdc']
    pf = os.path.join(CACHE, 'patches', f'{rid}.json')
    patches = json.load(open(pf)) if os.path.exists(pf) else {}
    patches = {s: {a: [round(v[0]), round(v[1]), [round(x) for x in v[2]]] for a, v in p.items()} for s, p in patches.items()}
    if not patches:
        continue
    out = {'patches': patches}
    json.dump(out, open(os.path.join(OUT, f'{qdc}.json'), 'w'), separators=(',', ':'))
    print(f'{rid} ({qdc}): {sum(len(p) for p in patches.values())} ayahs patched')
