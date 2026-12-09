#!/usr/bin/env python3
"""Where each juz, hizb quarter (rub) and Madani page starts, and the sajdah ayahs, from the
quran.com text cache (cache/text). Writes ../quran_sync/assets/quran/divisions.json:
  {"juz": [[s, a], …30], "rub": [[s, a], …240], "page": [[s, a], …604], "sajdah": [[s, a], …]}
    python3 tool/quran/build_divisions.py
"""
import glob, json, os
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', '..', 'quran_sync', 'assets', 'quran', 'divisions.json')
verses = {}
for f in glob.glob(os.path.join(HERE, 'cache', 'text', '*.json')):
    for v in json.load(open(f))['verses']:
        s, a = map(int, v['verse_key'].split(':'))
        verses[(s, a)] = v
assert len(verses) == 6236, len(verses)


def starts(field, count):
    out = {}
    for key in sorted(verses):
        out.setdefault(verses[key][field], list(key))
    assert sorted(out) == list(range(1, count + 1)), (field, len(out))
    return [out[n] for n in range(1, count + 1)]


data = {'juz': starts('juz_number', 30), 'rub': starts('rub_el_hizb_number', 240),
        'page': starts('page_number', 604),
        'sajdah': [list(k) for k in sorted(verses) if verses[k].get('sajdah_number')]}
json.dump(data, open(OUT, 'w'), separators=(',', ':'))
print(f'divisions: {len(data["sajdah"])} sajdahs, {os.path.getsize(OUT)} bytes')
