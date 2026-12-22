#!/usr/bin/env python3
"""İsmail Biçer module from the owner's USB: hatim cüz files (one hour each) and
müfredat surah files. Every ayah is found by tool/quran/segment.py; each covered surah
becomes one Opus file (pieces cut from the source, sample-exact) plus word timings.
Ayahs missing from the hatim (Câsiye 33-37) come from an aşr recording (FILL).

  build/quran_online/bicer/<sss>.opus   to host on the owner's Drive (folder "bicer")
  tool/quran/cache/modules/bicer.json   the module (only complete surahs)

    tool/quran/.venv/bin/python tool/quran/build_bicer.py
"""
import glob, json, os, re, subprocess, sys, unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_altikulac as A  # noqa: E402  (pcm, encode)
import segment  # noqa: E402
from plan import COUNTS  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
USB = os.environ.get('QURAN_BICER_DIR', '/Volumes/ESD-USB')
ID = 'bicer'
NAMES = {'tr': 'İsmail Biçer', 'en': 'Ismail Bicer'}
CACHE = os.path.join(HERE, 'cache', ID)
ONLINE = os.path.join(ROOT, 'build', 'quran_online', ID)
MODULE = os.path.join(HERE, 'cache', 'modules', f'{ID}.json')
RATE = A.RATE
# Müfredat recordings of surahs the hatim files lack (owner's USB, 2026-12-05).
# Necm (53) left out: its ayah boundaries failed the pause check (55 of 61).
MUFREDAT = {35: 'FATIR', 36: 'Yasin Suresi', 44: 'DUHAN', 48: 'FETİH SURESİ', 56: 'VAKİA',
            58: 'Mücadele', 63: 'Münafikun', 66: 'Tahrim', 67: 'Mülk', 74: 'Müddessir', 75: 'KIYAMET'}


# Hatim files that stop early: cüz → last ayah in the recording (25 ends at Câsiye 32
# with "sadakallâhulazîm"; 45:33-37 are not on it).
ENDS_AT = {25: (45, 32)}
# Ayahs no hatim file has, taken from an aşr recording: (folder, file pattern) →
# {(surah, ayah): (start_s, end_s)}. The Câsiye file holds 45:27-37 up to 622 s (other
# material follows; 32 and 36 are read twice). Bounds from 20 s transcription windows
# (asr_identify's model) and the pauses between ayahs, checked 2026-12-06.
FILL = {('ismail bi*er a*rlar', '*casiye*27-37*'): {
    (45, 33): (383.0, 416.0), (45, 34): (416.0, 461.7), (45, 35): (461.7, 520.0),
    (45, 36): (520.0, 598.0), (45, 37): (598.0, 622.5)}}


# Where the Turkish hatims start a cüz one ayah away from quran.com's juz (heard at the start
# of Şehitoğlu's 30 files, 2026-12-22). Cut at quran.com's places, 3:92, 5:82 and 9:93 were
# looked for in the wrong file: the eûzü and basmala of the next cüz played under their text.
TURKISH_STARTS = {4: (3, 92), 7: (5, 83), 11: (9, 94)}


def juz_units():
    """cüz → [(surah, ayah)] in order: quran.com's text cache, with TURKISH_STARTS."""
    out = {}
    for f in glob.glob(os.path.join(HERE, 'cache', 'text', '*.json')):
        for v in json.load(open(f))['verses']:
            s, a = map(int, v['verse_key'].split(':'))
            out.setdefault(v['juz_number'], []).append((s, a))
    for j, start in TURKISH_STARTS.items():
        both = out[j - 1] + out[j]
        out[j - 1], out[j] = [u for u in both if u < start], [u for u in both if u >= start]
    return {j: sorted(set(u)) for j, u in out.items()}


EDGE = 3  # known ayahs aligned again together with the new ones at a file's edge


def recut(path, rows, units, clip):
    """Cached rows of a file whose first or last ayahs changed since (TURKISH_STARTS):
    ayahs it no longer holds are dropped, new ones aligned with their neighbours."""
    want = [tuple(u) for u in units]
    rows = [r for r in rows if tuple(r[0]) in want]
    have = [tuple(r[0]) for r in rows]
    if not have or have == want:
        return rows
    head, tail = want.index(have[0]), len(want) - 1 - want.index(have[-1])
    for new, front in ((want[:head], True), (want[len(want) - tail:], False)):
        if not new:
            continue
        near = rows[:EDGE] if front else rows[-EDGE:]
        st, en = (0, near[-1][2]) if front else (near[0][1], None)
        cut = ['-ss', str(st / 1000)] + ([] if en is None else ['-t', str((en - st) / 1000)])
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', path, *cut, '-ac', '1', '-ar', '16000', clip], check=True)
        near_units = [tuple(r[0]) for r in near]
        found = segment.segment(clip, new + near_units if front else near_units + new, log=lambda *a: None)
        found = [[list(u), a + st, b + st, [[x + st, y + st] for x, y in ws], sc] for u, a, b, ws, sc in found]
        rows = found + rows[EDGE:] if front else rows[:-EDGE] + found
        print(f'{os.path.basename(path)}: {new} found at its {"start" if front else "end"}', flush=True)
    return rows


def with_basmala(units):
    res = []
    for s, a in units:
        if a == 1 and s not in (1, 9):
            res.append((s, 0))
        res.append((s, a))
    return res


def sources():
    """[(path, units)]: the hatim cüz files, then the müfredat surahs."""
    juz = juz_units()
    out = []
    for f in sorted(glob.glob(os.path.join(USB, 'ismail bi*er hatim', '*.mp3'))):
        j = int(re.search(r'(\d+)\D*\.mp3$', f)[1])  # 'Cüz 7.mp3', '16. cüz (komple video hatim).mp3'
        units = [u for u in juz[j] if j not in ENDS_AT or u <= ENDS_AT[j]]
        out.append((f, with_basmala(units)))
    for s, key in MUFREDAT.items():
        nf = lambda x: unicodedata.normalize('NFC', x).casefold()  # macOS file names are NFD
        f = [p for p in glob.glob(os.path.join(USB, 'ismail bi*er m*fredat', '*.mp3')) if nf(key) in nf(os.path.basename(p))]
        assert len(f) == 1, (s, key, f)
        out.append((f[0], with_basmala([(s, a) for a in range(1, COUNTS[s] + 1)])))
    return out


def segmented(path, units, loose=False):
    os.makedirs(CACHE, exist_ok=True)
    cache = os.path.join(CACHE, re.sub(r'\W+', '_', os.path.basename(path)) + ('.loose' if loose else '') + '.json')
    if os.path.exists(cache):
        rows = json.load(open(cache))
        return rows if loose else recut(path, rows, units, os.path.join(CACHE, 'region.wav'))
    rows = segment.segment(path, units, log=lambda *a: None, loose=loose)
    json.dump(rows, open(cache, 'w'))
    print(f'{ID}: {os.path.basename(path)}: {len(rows)} units', flush=True)
    return rows


REGION = (6, 2)  # ayahs before / after a squeezed one aligned again on their own


def resplit(path, rows):
    """A squeezed ayah (a boundary in the wrong place, Ahkâf 9-10 in cüz 26) is
    aligned again with its neighbours on a clip of just that stretch: with the
    text fitting the audio closely, the boundaries come right. Cached."""
    bad = [i for i, r in enumerate(rows) if squeezed(r[3])]
    if not bad:
        return rows
    cache = os.path.join(CACHE, re.sub(r'\W+', '_', os.path.basename(path)) + '.resplit.json')
    if os.path.exists(cache):
        return json.load(open(cache))
    rows = [list(r) for r in rows]
    for i in bad:
        if not squeezed(rows[i][3]):
            continue  # fixed with an earlier region
        lo, hi = max(0, i - REGION[0]), min(len(rows) - 1, i + REGION[1])
        st, en = rows[lo][1], rows[hi][2]
        clip = os.path.join(CACHE, 'region.wav')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(st / 1000), '-i', path, '-t', str((en - st) / 1000),
                        '-ac', '1', '-ar', '16000', clip], check=True)
        new = segment.segment(clip, [tuple(r[0]) for r in rows[lo:hi + 1]], log=lambda *a: None)
        if any(squeezed(ws) for _, _, _, ws, _ in new):
            print(f'{ID}: {os.path.basename(path)}: {rows[i][0]} still squeezed', flush=True)
            continue
        for k, (u, a, b, ws, sc) in enumerate(new):
            rows[lo + k] = [list(u), a + st, b + st, [[x + st, y + st] for x, y in ws], sc]
        print(f'{ID}: {os.path.basename(path)}: {rows[i][0]} realigned', flush=True)
    json.dump(rows, open(cache, 'w'))
    return rows


def fill_rows():
    """[(path, rows)] for FILL: each ayah cut at its fixed bounds, words aligned
    inside it (loose: the reciter repeats phrases). Cached."""
    out = []
    for (folder, pat), ayahs in FILL.items():
        path = glob.glob(os.path.join(USB, folder, pat))
        assert len(path) == 1, (folder, pat, path)
        path = path[0]
        cache = os.path.join(CACHE, re.sub(r'\W+', '_', os.path.basename(path)) + '.fill.json')
        if os.path.exists(cache):
            out.append((path, json.load(open(cache))))
            continue
        rows, clip = [], os.path.join(CACHE, 'region.wav')
        for u, (st, en) in sorted(ayahs.items()):
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(st), '-i', path, '-t', str(en - st),
                            '-ac', '1', '-ar', '16000', clip], check=True)
            (_, _, _, ws, sc), = segment.segment(clip, [u], log=lambda *a: None, loose=True)
            o = st * 1000
            rows.append([list(u), o, en * 1000, [[x + o, y + o] for x, y in ws], sc])
        json.dump(rows, open(cache, 'w'))
        out.append((path, rows))
    return out


def level(raw):
    """Loudness of the voiced part of 16-bit PCM (RMS of the louder half of 50 ms frames)."""
    import numpy as np
    a = np.frombuffer(raw, dtype=np.int16).astype(np.float32)
    n = RATE // 20
    f = np.sqrt((a[:len(a) // n * n].reshape(-1, n) ** 2).mean(1))
    return float(np.sort(f)[len(f) // 2:].mean())


def matched(chunks, paths):
    """A surah joined from two recordings: the later recording's pieces scaled to the
    first one's loudness, so the change of source isn't heard as a jump in volume."""
    import numpy as np
    if len(set(paths)) < 2:
        return chunks
    lv = {p: level(b''.join(c for c, q in zip(chunks, paths) if q == p)) for p in set(paths)}
    ref = lv[paths[0]]
    out = []
    for c, p in zip(chunks, paths):
        if p != paths[0]:
            a = np.frombuffer(c, dtype=np.int16).astype(np.float32) * (ref / lv[p])
            c = np.clip(a, -32768, 32767).astype(np.int16).tobytes()
        out.append(c)
    return out


def squeezed(ws):
    """Words of one ayah far too short (as check_module.py flags them)."""
    d = sorted(y - x for x, y in ws)
    return len(d) >= 3 and d[len(d) // 2] < 250


def odd(ws):
    d = sorted(y - x for x, y in ws)
    return len(d) >= 3 and d[len(d) // 2] < 150


FRAME_MS, REACH_MS, FLOOR_TIMES = 50, 600, 1.6
DIGITAL_SILENCE = 8  # RMS (16-bit) of padded zeros at a file's ends: not the room's floor


def on_pauses(raw, rows):
    """Every boundary between two ayahs lies on a pause: within REACH_MS some
    FRAME_MS frame is near the recording's noise floor (10th percentile of the
    frame loudness, digital silence left out; mosque echo keeps it well above zero). A boundary inside a
    held note means the timings are off."""
    import numpy as np
    a = np.frombuffer(raw, dtype=np.int16).astype(np.float32)
    n = int(RATE * FRAME_MS / 1000)
    if len(a) < n:
        return False
    rms = np.sqrt((a[:len(a) // n * n].reshape(-1, n) ** 2).mean(1) + 1)
    live = rms[rms > DIGITAL_SILENCE]
    floor = np.percentile(live if len(live) else rms, 10)
    for (_, _, en, _, _), (_, st, _, _, _) in zip(rows, rows[1:]):
        b = (en + st) / 2
        lo, hi = max(0, int((b - REACH_MS) / FRAME_MS)), int((b + REACH_MS) / FRAME_MS) + 1
        if rms[lo:hi].min() > FLOOR_TIMES * floor:
            return False
    return True


def pcm_of(path, _cache={}):
    if path not in _cache:
        _cache.clear()
        _cache[path] = A.pcm(path)
    return _cache[path]


def asr_clips():
    """The aşr recordings that passed asr_passages.py's checks, as passage clips: one
    Opus file per recording (just the recitation), timings on its own timeline. Several
    files of one range: a cleaned ("temizlenmiş") one first, then the best aligned."""
    import asr_map
    res = json.load(open(os.path.join(HERE, 'cache', 'asr_passages.json')))
    folder = glob.glob(os.path.join(USB, 'ismail bi*er a*rlar'))[0]
    best = {}
    for name, r in res.items():
        if not r['ok']:
            continue
        key = tuple(map(tuple, r['ranges']))
        rank = (0 if 'temizlenmis' in asr_map.norm(name) else 1, -sum(x[4] for x in r['rows']) / len(r['rows']))
        if key not in best or rank < best[key][0]:
            best[key] = (rank, name, r['rows'])
    out = []
    for key, (_, name, rows) in sorted(best.items()):
        tag = 'asr_' + '_'.join(f'{s:03d}_{a:03d}_{b:03d}' for s, a, b in key)
        dest = os.path.join(ONLINE, tag + '.opus')
        st0, en0 = rows[0][1], rows[-1][2]
        if not os.path.exists(dest):
            raw = A.pcm(os.path.join(folder, name))
            A.encode([raw[int(st0 * RATE / 1000) * 2:int(en0 * RATE / 1000) * 2]], dest, A.KBPS_ONLINE)
        for s, a, b in key:
            ayahs = []
            for (rs, ra), st, en, ws, _ in rows:
                if rs != s or ra == 0:  # the besmele before a surah plays, unmarked
                    continue
                flat = []
                for k, (x, y) in enumerate(ws):
                    flat += [k + 1, round(max(x, st) - st0), round(min(en, max(y, x + 1)) - st0)]
                ayahs.append([ra, round(st - st0), round(en - st0), flat])
            out.append({'s': s, 'from': a, 'to': b, 'file': None, 'url': None, 'download': True, 'passage': tag,
                        'offset': 0, 'basmalaEnd': None, 'ayahs': ayahs})
    print(f'{ID}: {len(best)} aşr recordings used ({sum(r["ok"] for r in res.values())} passed)', flush=True)
    return out


def main():
    found = {}  # (s, a) → (path, start, end, words)
    for path, units in sources():
        rows = resplit(path, segmented(path, units))
        for (s, a), st, en, ws, _ in rows:
            found.setdefault((s, a), (path, st, en, ws))
    for path, rows in fill_rows():
        for (s, a), st, en, ws, _ in rows:
            found.setdefault((s, a), (path, st, en, ws))
    pcms = {}
    clips = []
    for s in sorted(COUNTS):
        if not all((s, a) in found for a in range(1, COUNTS[s] + 1)):
            continue
        seq = ([(s, 0)] if (s, 0) in found else []) + [(s, a) for a in range(1, COUNTS[s] + 1)]
        chunks, paths, t, ayahs, bend = [], [], 0, [], None
        for u in seq:
            path, st, en, ws = found[u]
            if path not in pcms:
                pcms = {path: A.pcm(path)}  # one source in memory at a time
            raw = pcms[path]
            a_, b_ = int(st * RATE / 1000) * 2, int(en * RATE / 1000) * 2
            chunks.append(raw[a_:b_])
            paths.append(path)
            ms = (b_ - a_) / 2 * 1000 / RATE
            if u[1] == 0:
                bend = round(t + ms)
            else:
                flat = []
                for k, (x, y) in enumerate(ws):
                    flat += [k + 1, round(t + max(0, x - st)), round(t + min(ms, max(y - st, x - st + 1)))]
                ayahs.append([u[1], round(t), round(t + ms), flat])
            t += ms
        dest = os.path.join(ONLINE, f'{s:03d}.opus')
        if not os.path.exists(dest):
            A.encode(matched(chunks, paths), dest, A.KBPS_ONLINE)
        clips.append({'s': s, 'from': 1, 'to': COUNTS[s], 'file': None, 'url': None, 'download': True,
                      'offset': 0, 'basmalaEnd': bend, 'ayahs': ayahs})
    # Aşr recordings (owner, 2026-12-06): the passages are the recordings that passed
    # asr_passages.py; listed first so a passage plays its own recording.
    if os.path.exists(os.path.join(HERE, 'cache', 'asr_passages.json')):
        clips = asr_clips() + clips
    json.dump({'id': ID, **NAMES, 'clips': clips}, open(MODULE, 'w'), ensure_ascii=False, separators=(',', ':'))
    size = sum(os.path.getsize(os.path.join(ONLINE, f)) for f in os.listdir(ONLINE))
    print(f'{ID}: {len(clips)} surahs, online files {size / 1e6:.0f} MB')


if __name__ == '__main__':
    main()
