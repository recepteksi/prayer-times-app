#!/usr/bin/env python3
"""Our own 24 kbps Opus copies of a quran.com reciter's 114 chapters (same timeline),
for hosting next to the Altıkulaç files: build/quran_online/<id>/<sss>.opus

    python3 tool/quran/make_online.py alafasy
"""
import os, sys
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_audio import KNOWN, online_copy  # noqa: E402
from plan import COUNTS  # noqa: E402

rid = sys.argv[1] if len(sys.argv) > 1 else 'alafasy'
with ThreadPoolExecutor(max_workers=3) as pool:
    files = list(pool.map(lambda s: online_copy(rid, KNOWN[rid]['qdc'], s), COUNTS))
print(f'{rid}: {len(files)} files, {sum(os.path.getsize(f) for f in files) / 1e6:.0f} MB')
