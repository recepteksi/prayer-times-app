#!/usr/bin/env python3
"""Fills the gaps in quran.com's word timings with our own alignment (tool/quran/align.py).

quran.com's segments miss words in some ayahs (Abdulbâsit: 236 ayahs, 29 with none at all),
so the highlight skipped them. For each such ayah, the ayah's stretch of the chapter
recording is aligned against its words; the result goes to cache/patches/<id>.json
({surah: {ayah: [start, end, flat word triples]}}), which build_audio.py applies.

    tool/quran/.venv/bin/python tool/quran/patch_qdc.py alafasy husary ...
"""
import json, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import align  # noqa: E402
from build_audio import KNOWN, clean_ayahs  # noqa: E402
from plan import CACHE, COUNTS, timings  # noqa: E402

PATCHES = os.path.join(CACHE, 'patches')


def gaps(rid, s):
    ts = {int(t['verse_key'].split(':')[1]): t for t in timings(rid, s)['timestamps']}
    cl = clean_ayahs(ts)
    out = []
    for a, (st, en, w) in sorted(cl.items()):
        n = len(align.ayah_words(s, a))
        if {w[i] for i in range(0, len(w), 3)} == set(range(1, n + 1)):  # none missing, none extra
            continue
        out.append((a, st, en))
    return out


def patch(qdc, s, a, st, en):
    mp3 = f'{CACHE}/audio/{qdc}/{s}.mp3'
    lo = max(0, st - 200)
    with tempfile.NamedTemporaryFile(suffix='.wav') as f:
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{lo / 1000:.3f}', '-to', f'{(en + 200) / 1000:.3f}',
                        '-i', mp3, '-ac', '1', '-ar', '16000', f.name], check=True)
        w = align.align(f.name, align.ayah_words(s, a))
    flat = []
    for i, (ws, we) in enumerate(w):
        a_ = min(max(st, lo + ws), en - 1)  # inside the ayah, which ends where the next begins
        flat += [i + 1, a_, max(a_ + 1, min(en, lo + we))]
    return [st, en, flat]


def main(ids):
    os.makedirs(PATCHES, exist_ok=True)
    for rid in ids:
        qdc = KNOWN[rid]['qdc']
        out = {}
        for s in COUNTS:
            for a, st, en in gaps(qdc, s):
                out.setdefault(str(s), {})[str(a)] = patch(qdc, s, a, st, en)
        json.dump(out, open(os.path.join(PATCHES, f'{rid}.json'), 'w'))
        print(f'{rid}: {sum(len(v) for v in out.values())} ayahs filled', flush=True)


if __name__ == "__main__" and not os.environ.get("FIX_REGIONS"):
    main(sys.argv[1:])


# --- Second pass: ayahs whose quran.com boundaries are wrong (words come out squeezed) ---

def odd(v):
    st, en, w = v
    d = sorted(w[i + 2] - w[i + 1] for i in range(0, len(w), 3))
    med = d[len(d) // 2] if d else 0
    return (len(d) >= 3 and med < 250) or med > 6000


def region(qdc, s, lo, hi, bounds):
    """Aligns ayahs lo..hi together (the chapter recording between their outer bounds)."""
    import torch, torchaudio
    _, _, dic = align._model()
    t0, t1 = bounds[lo][0], bounds[hi][1]
    with tempfile.NamedTemporaryFile(suffix='.wav') as f:
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{t0 / 1000:.3f}', '-to', f'{t1 / 1000:.3f}',
                        '-i', f'{CACHE}/audio/{qdc}/{s}.mp3', '-ac', '1', '-ar', '16000', f.name], check=True)
        wave = align.load(f.name)
    em = align.emissions(wave)
    toks = [[[dic[c] for c in align.romanize(w, dic)] for w in align.ayah_words(s, a)] for a in range(lo, hi + 1)]
    flat = torch.tensor([t for ws in toks for w in ws for t in w], dtype=torch.int32)[None]
    ali, sc = torchaudio.functional.forced_align(em[None], flat, blank=0)
    spans = torchaudio.functional.merge_tokens(ali[0], sc[0].exp())
    mspf = wave.size(1) / em.size(0) / align.RATE * 1000
    per, i = [], 0
    for ws in toks:
        cur = []
        for w in ws:
            sp = spans[i:i + len(w)]; i += len(w)
            cur.append([t0 + sp[0].start * mspf, t0 + sp[-1].end * mspf])
        per.append(cur)
    out = {}
    for k, a in enumerate(range(lo, hi + 1)):
        st = t0 if k == 0 else out[a - 1][1]
        en = max(per[k][-1][1], per[k + 1][0][0] - 300) if k + 1 < len(per) else t1
        fl = []
        for j, (x, y) in enumerate(per[k]):
            e = per[k][j + 1][0] if j + 1 < len(per[k]) else max(y, x + 1)
            fl += [j + 1, round(x), round(min(e, en))]
        out[a] = [round(st), round(en), fl]
    return out


def fix_regions(rid):
    qdc = KNOWN[rid]['qdc']
    path = os.path.join(PATCHES, f'{rid}.json')
    p = json.load(open(path))
    for s in list(p):
        bad = sorted(int(a) for a, v in p[s].items() if odd(v))
        if not bad:
            continue
        si = int(s)
        ts = {int(t['verse_key'].split(':')[1]): t for t in timings(qdc, si)['timestamps']}
        bounds = {a: v[:2] for a, v in clean_ayahs(ts).items()}
        n = COUNTS[si]
        for a in bad:
            lo, hi = max(1, a - 2), min(n, a + 2)
            while True:
                new = region(qdc, si, lo, hi, bounds)
                ok_lo = lo == 1 or abs(new[lo][1] - bounds[lo][1]) < 400
                ok_hi = hi == n or abs(new[hi][0] - bounds[hi][0]) < 400
                if (ok_lo and ok_hi) or hi - lo > 40:
                    break
                lo, hi = (lo if ok_lo else max(1, lo - 3)), (hi if ok_hi else min(n, hi + 3))
            # Keep the region's outer ayahs on their own bounds; replace the inside.
            for b, v in new.items():
                p[s][str(b)] = v
            left = [b for b in range(lo, hi + 1) if odd(new[b])]
            print(f'{rid} {s}:{a} region {lo}-{hi}' + (f'  still odd: {left}' if left else '  ok'), flush=True)
    json.dump(p, open(path, 'w'))


# --- Third pass: stretches where quran.com's boundaries drift away from the voice although the
# words look normal (heard with check_heard.py, 2026-12-22: Sâffât's highlight was an ayah early).
# reader → [(surah, first ayah, last ayah)], the outer bounds heard to be right.
SPANS = {
    'alafasy': [(7, 157, 161), (14, 16, 20), (24, 44, 48), (35, 1, 4), (37, 57, 182), (57, 8, 11),
                (69, 15, 19), (78, 3, 40), (82, 4, 19)],
    'minshawi': [(4, 68, 72), (4, 165, 173), (6, 67, 72), (13, 2, 35), (37, 150, 154)],
}


def fix_spans(rid):
    """Aligns SPANS and writes them to the patches and to the app's index.json (the sound
    stays the same, so no build or upload is needed)."""
    path = os.path.join(PATCHES, f'{rid}.json')
    index_path = os.path.join(os.path.dirname(os.path.dirname(HERE)), 'assets', 'quran_audio', 'index.json')
    p, index = json.load(open(path)), json.load(open(index_path))
    clips = {c['s']: c for r in index['reciters'] if r['id'] == rid for c in r['clips']}
    for s, lo, hi in SPANS.get(rid, []):
        rows = clips[s]['ayahs']
        bounds = {x[0]: list(x[1:3]) for x in rows}
        if hi == COUNTS[s]:  # to the real end of the sound: 82 was listed 18 s too short
            mp3 = f"{CACHE}/audio/{KNOWN[rid]['qdc']}/{s}.mp3"
            bounds[hi][1] = 1000 * float(subprocess.run(
                ['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', mp3],
                capture_output=True, text=True, check=True).stdout)
        new = region(KNOWN[rid]['qdc'], s, lo, hi, bounds)
        moved = max(abs(new[a][0] - rows[a - 1][1]) for a in new)
        for a, v in new.items():
            p.setdefault(str(s), {})[str(a)] = v
            rows[a - 1] = [a, *v]
        print(f'{rid} {s}:{lo}-{hi}: starts moved by up to {moved / 1000:.1f} s, '
              f'odd: {[a for a, v in new.items() if odd(v)]}', flush=True)
    json.dump(p, open(path, 'w'))
    json.dump(index, open(index_path, 'w'), ensure_ascii=False, separators=(',', ':'))


if __name__ == '__main__' and os.environ.get('FIX_REGIONS'):
    for r in sys.argv[1:]:
        fix_regions(r)
        fix_spans(r)
