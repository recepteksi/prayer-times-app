#!/usr/bin/env python3
"""Shared: parts list → ranges, merged clip intervals per surah, durations from timings."""
import json, os, re
HERE = os.path.dirname(os.path.abspath(__file__))
CACHE = os.path.join(HERE, 'cache')
COUNTS = {s['n']: s['ayahs'] for s in json.load(open(os.path.join(HERE, '..', '..', '..', 'quran_sync', 'assets', 'quran', 'surahs.json')))}

def parts():
    out = []
    for line in open(os.path.join(HERE, 'parts.txt')):
        spec = line.split('!')[0].strip()
        if not spec or spec.startswith('#'): continue
        rs = []
        for p in spec.split(','):
            s, r = p.split(':'); s = int(s)
            a, b = (1, COUNTS[s]) if r == '-' else (int(r.split('-')[0]), int(r.split('-')[-1]))
            assert 1 <= a <= b <= COUNTS[s], spec
            rs.append((s, a, b))
        out.append(rs)
    return out

def merged(ranges):
    """Overlapping or adjacent ranges of a surah become one clip."""
    by = {}
    for s, a, b in ranges: by.setdefault(s, []).append((a, b))
    out = []
    for s, iv in sorted(by.items()):
        iv.sort(); cur = list(iv[0])
        for a, b in iv[1:]:
            if a <= cur[1] + 1: cur[1] = max(cur[1], b)
            else: out.append((s, *cur)); cur = [a, b]
        out.append((s, *cur))
    return out

def timings(rid, s):
    return json.load(open(f'{CACHE}/timings/{rid}/{s}.json'))['audio_file']

def seconds(rid, s, a, b):
    ts = {int(t['verse_key'].split(':')[1]): t for t in timings(rid, s)['timestamps']}
    start = 0 if a == 1 else ts[a]['timestamp_from']
    return (ts[b]['timestamp_to'] - start) / 1000

if __name__ == '__main__':
    import sys
    rid = int(sys.argv[1]) if len(sys.argv) > 1 else 7
    p = parts(); clips = merged([r for rs in p for r in rs])
    part_s = sum(seconds(rid, *c) for c in clips)
    full_s = sum(seconds(rid, s, 1, n) for s, n in COUNTS.items())
    print(f'{len(p)} parts → {len(clips)} clips, {part_s/3600:.1f} h; full Quran {full_s/3600:.1f} h')
    for kbps in (24, 32, 48):
        print(f'  opus {kbps}k mono: parts {part_s*kbps/8/1000:.0f} MB, full {full_s*kbps/8/1000:.0f} MB')
