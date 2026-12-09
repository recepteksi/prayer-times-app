#!/usr/bin/env python3
"""Fixes ayah boundaries where the per-ayah source files are split in the wrong place.

Owner's recording (2026-12-05, Sâffât 102): the USB file 37_101 holds 33 s for a
three-word ayah and 37_102 only 8.7 s for a long one, so the highlight raced through
ayah 102. Here the files of a region are joined and aligned against the words of all
its ayahs at once: the ayah boundaries then come from the voice, not from the files.
The audio is untouched (same surah files on Drive); only the timings in the cache change.

    tool/quran/.venv/bin/python tool/quran/realign.py            # find + fix suspects
    tool/quran/.venv/bin/python tool/quran/realign.py --check    # list suspects only
"""
import json, os, re, statistics, sys

import torch
import torchaudio

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import align  # noqa: E402
import build_altikulac as B  # noqa: E402

PAD = 2  # neighbouring ayahs joined on each side of a suspect


def letters(words):
    return len(re.findall(r'[ء-يٱ]', ' '.join(words)))


def suspects(s, data):
    """Ayahs whose length does not fit their text (the surah's own reading pace)."""
    rows = [(a, (e - b) / 1000, letters(align.ayah_words(s, a))) for a, b, e, _ in data['ayahs']]
    rate = statistics.median(d / max(n, 1) for _, d, n in rows)
    out = []
    for a, d, n in rows:
        r = d / (n * rate) if n else 1
        # Opening letters (Elif Lâm Mîm…) are spelled out: long on purpose.
        muqattaat = a <= 2 and n <= 5
        if not muqattaat and ((r > 2.2 and d > 6) or (r < 0.45 and n > 25)):
            out.append(a)
    return out


def regions(sus, count):
    out = []
    for a in sus:
        lo, hi = max(1, a - PAD), min(count, a + PAD)
        if out and lo <= out[-1][1] + 1:
            out[-1][1] = max(out[-1][1], hi)
        else:
            out.append([lo, hi])
    return out


def realign(s, data, lo, hi):
    """New [ayah, start, end, words] for ayahs lo..hi (times on the surah timeline)."""
    _, _, dictionary = align._model()
    t0 = data['ayahs'][lo - 1][1]
    wave = torch.cat([align.load(B.src(s, a)) for a in range(lo, hi + 1)], dim=1)
    em = align.emissions(wave)
    words = [align.ayah_words(s, a) for a in range(lo, hi + 1)]
    tokens = [[[dictionary[c] for c in align.romanize(w, dictionary)] for w in ws] for ws in words]
    flat = torch.tensor([t for ws in tokens for w in ws for t in w], dtype=torch.int32)[None]
    ali, scores = torchaudio.functional.forced_align(em[None], flat, blank=0)
    spans = torchaudio.functional.merge_tokens(ali[0], scores[0].exp())
    mspf = wave.size(1) / em.size(0) / align.RATE * 1000
    per, i = [], 0
    for ws in tokens:
        cur = []
        for w in ws:
            sp = spans[i:i + len(w)]; i += len(w)
            cur.append([t0 + sp[0].start * mspf, t0 + sp[-1].end * mspf])
        per.append(cur)
    # Ayah k ends where ayah k+1's first word begins (minus a short breath, at most 300 ms).
    end_all = data['ayahs'][hi - 1][2]
    out = []
    for k, a in enumerate(range(lo, hi + 1)):
        start = t0 if k == 0 else out[-1][2]
        if k + 1 < len(per):
            nxt = per[k + 1][0][0]
            end = max(per[k][-1][1], nxt - 300)
        else:
            end = end_all
        ws = per[k]
        flat_w = []
        for j, (a_, b_) in enumerate(ws):
            e_ = ws[j + 1][0] if j + 1 < len(ws) else max(b_, a_ + 1)
            flat_w += [j + 1, round(a_), round(min(e_, end))]
        out.append([a, round(start), round(end), flat_w])
    return out


def settled(s, data, lo, hi):
    """Widens the region until its outer ayahs keep their file boundaries (the shift
    lies inside); the edges of a too-narrow region come out squeezed."""
    n = B.COUNTS[s]
    while True:
        new = realign(s, data, lo, hi)
        old = {a: (b, e) for a, b, e, _ in data['ayahs']}
        ok_lo = lo == 1 or abs(new[0][2] - old[lo][1]) < 400
        ok_hi = hi == n or abs(new[-1][1] - old[hi][0]) < 400
        if (ok_lo and ok_hi) or (lo == 1 and hi == n) or hi - lo > 300:
            return new, lo, hi
        if not ok_lo:
            lo = max(1, lo - 3)
        if not ok_hi:
            hi = min(n, hi + 3)


def original(s):
    """The file-based timings, as first built (the module written by build_altikulac)."""
    m = json.load(open(B.MODULE))
    return [c for c in m['clips'] if c['s'] == s and c.get('download')][0]['ayahs']


def main(argv):
    check = '--check' in argv
    total = 0
    for s in range(1, 115):
        path = os.path.join(B.CACHE, f'{s:03d}.json')
        data = json.load(open(path))
        data['ayahs'] = original(s)  # always start from the file boundaries
        sus = suspects(s, data)
        if not sus:
            continue
        total += len(sus)
        print(f'surah {s}: suspects {sus}')
        if check:
            continue
        # Settle every region on the untouched timings, merge overlaps, then align once.
        spans = sorted(settled(s, data, lo, hi)[1:] for lo, hi in regions(sus, B.COUNTS[s]))
        merged = []
        for lo, hi in spans:
            if merged and lo <= merged[-1][1] + 1:
                merged[-1][1] = max(merged[-1][1], hi)
            else:
                merged.append([lo, hi])
        rows = [row for lo, hi in merged for row in realign(s, data, lo, hi)]
        for row in rows:
            old = data['ayahs'][row[0] - 1]
            print(f'  {s}:{row[0]:<4} {old[1] / 1000:8.2f}-{old[2] / 1000:8.2f}  ->  {row[1] / 1000:8.2f}-{row[2] / 1000:8.2f}')
        for row in rows:
            data['ayahs'][row[0] - 1] = row
        print(f'  regions {merged}; after: {suspects(s, data) or "none left"}')
        json.dump(data, open(path, 'w'))
    print(f'{total} suspect ayahs')


if __name__ == '__main__':
    main(sys.argv[1:])
