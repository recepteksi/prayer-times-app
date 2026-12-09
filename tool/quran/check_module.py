#!/usr/bin/env python3
"""Checks a voice module before it ships: every surah file decodes without errors and
lasts as long as its timings say; every one of the 6236 ayahs is timed, in order,
with its words.   python3 tool/quran/check_module.py altikulac"""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
rid = sys.argv[1] if len(sys.argv) > 1 else 'altikulac'
mod = json.load(open(os.path.join(ROOT, 'tool/quran/cache/modules', f'{rid}.json')))
counts = {s['n']: s['ayahs'] for s in json.load(open(os.path.join(ROOT, '../quran_sync/assets/quran/surahs.json')))}
problems = []
# Five short words read quickly, the last one held: the same in two separate recordings
# (İsmail Biçer's hatim and his Duhân), so not a wrong split.
QUICK = {'bicer': {(37, 100), (44, 9)}}.get(rid, set())
whole = {c['s']: c for c in mod['clips'] if c.get('download')}
if sorted(whole) != list(range(1, 115)):
    problems.append(f'surah files: {len(whole)} of 114')
ayahs = 0
for s, c in whole.items():
    a = [x[0] for x in c['ayahs']]
    if a != list(range(1, counts[s] + 1)):
        problems.append(f'{s}: ayahs {a[:3]}… ({len(a)} of {counts[s]})')
    ayahs += len(a)
    for n, st, en, w in c['ayahs']:
        if en <= st or not w:
            problems.append(f'{s}:{n} empty timing')
        # Words of a normal length: a source file split in the wrong place squeezes the
        # words of one ayah (Sâffât 102: 0.16 s each) and stretches the next ones.
        d = sorted(w[i + 2] - w[i + 1] for i in range(0, len(w), 3))
        med = d[len(d) // 2] if d else 0
        opening_letters = n <= 2 and len(d) <= 2  # Elif Lâm Mîm…: long on purpose
        if (s, n) in QUICK:
            continue
        if len(d) >= 3 and med < 250 or (med > 6000 and not opening_letters):
            problems.append(f'{s}:{n} words {med} ms on average: check the split (tool/quran/realign.py)')
    starts = [x[1] for x in c['ayahs']]
    if starts != sorted(starts):
        problems.append(f'{s}: ayahs out of order')


def probe(s):
    f = os.path.join(ROOT, 'build/quran_online', rid, f'{s:03d}.opus')
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-f', 'null', '-'], capture_output=True, text=True)
    d = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f],
                             capture_output=True, text=True).stdout or 0) * 1000
    last = whole[s]['ayahs'][-1][2]
    return s, r.stderr.strip()[:120], d, last


with ThreadPoolExecutor(8) as pool:
    for s, err, d, last in pool.map(probe, sorted(whole)):
        if err:
            problems.append(f'{s}: decode error {err}')
        if not (last - 500 <= d <= last + 15000):
            problems.append(f'{s}: file {d / 1000:.1f} s, timings end at {last / 1000:.1f} s')
print(f'{rid}: {len(whole)} surahs, {ayahs} ayahs')
print('\n'.join(problems) if problems else 'OK')
sys.exit(1 if problems else 0)
