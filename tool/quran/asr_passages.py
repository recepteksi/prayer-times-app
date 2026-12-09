#!/usr/bin/env python3
"""Turns the owner's aşr recordings into checked passage timings. File names can be
wrong, so the range comes from the audio (asr_identify.py's results), and a recording
is used only when every check passes:

1. Range: the ayahs heard in time order (chain), edges completed from the file name
   when it names the same surah (the speech model misses short edge ayahs).
2. Only the stretch holding the recitation is aligned (many files carry talk, dua or
   another reading after it), at the recording's own pace.
3. Edge ayahs that are not in the audio (squeezed, beyond the audio, or aligned where
   the speech model wrote none of their words) are dropped and the rest aligned again.
4. Accepted only if no ayah is squeezed, every ayah boundary can be put on a pause
   within 3 s (the recording's own noise floor), the aligned times agree with where the speech model
   heard each ayah (catches a repeated ayah counted as the next one), the last ayah is
   read to its end, no ayah runs at over twice the recording's median pace, and each
   ayah's own audio, transcribed again, holds its first and
   last words and not its neighbours' (catches a boundary moved by a few seconds).

    tool/quran/.venv/bin/python tool/quran/asr_passages.py      # writes cache/asr_passages.json
Result per file: {"ranges": [[s, from, to]], "rows": [[[s, a], start_ms, end_ms, words, score]],
"ok": bool, "why": str}; build_bicer.py takes the passing ones.
"""
import difflib, functools, glob, json, os, re, subprocess, sys, unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import asr_identify as I  # noqa: E402
import asr_map  # noqa: E402
from plan import COUNTS  # noqa: E402

CACHE = os.path.join(HERE, 'cache', 'bicer_asr')
OUT = os.path.join(HERE, 'cache', 'asr_passages.json')
LEAD_S, TAIL_S = 40, 45     # audio kept before the first / after the last window an ayah was heard in
EDGE = 3                    # ayahs the file name may add at an edge
AGREE = 0.8                 # share of heard (window, ayah) pairs the alignment must place there
OTHER_READERS = ('akkus',)  # files in the folder read by someone else


FORMULAS = {(1, 1), (27, 30), (37, 180), (37, 181), (37, 182)}  # besmele, closing "sübhâne rabbike"
JUMP = 6      # ayahs: a bigger step (or another surah not next) starts a new group
MIN_PAIRS = 3  # (window, ayah) pairs a group needs


def chain(timeline):
    """Ayahs heard in time order: the heaviest run that only moves forward through the
    Quran as the recording goes on (similar wording elsewhere, e.g. Zümer 71 vs 73,
    falls out). Split into groups at jumps; small groups dropped. [[s, from, to]]."""
    pairs = [(t, tuple(x)) for t, ays in timeline for x in ays if tuple(x) not in FORMULAS]
    if not pairs:
        return []
    best = [1] * len(pairs)
    prev = [-1] * len(pairs)
    for i, (t, u) in enumerate(pairs):
        for j in range(i):
            if pairs[j][0] <= t and pairs[j][1] <= u and best[j] + 1 > best[i]:
                best[i], prev[i] = best[j] + 1, j
    i = max(range(len(pairs)), key=best.__getitem__)
    run = []
    while i >= 0:
        run.append(pairs[i][1]); i = prev[i]
    run.reverse()
    groups = [[run[0]]]
    for u in run[1:]:
        last = groups[-1][-1]
        near = (u[0] == last[0] and u[1] - last[1] <= JUMP) or (u[0] == last[0] + 1 and u[1] <= JUMP)
        if near:
            groups[-1].append(u)
        else:
            groups.append([u])
    out = []
    for g in groups:
        if len(g) < MIN_PAIRS:
            continue
        for u in sorted(set(g)):  # as [s, from, to] per surah
            if out and out[-1][0] == u[0] and u[1] - out[-1][2] <= JUMP:
                out[-1][2] = u[1]
            else:
                out.append([u[0], u[1], u[1]])
    return out


def with_name(heard, named, timeline):
    """An edge the speech model missed (short ayahs, the first ayah under the besmele)
    taken from the file name, when the name names the same surah and differs by at most
    EDGE ayahs; an edge ayah beyond the name that was only ever heard together with
    another of the passage's ayahs (alike wording) dropped. A surah that runs into the
    next one is completed to its end."""
    out = [list(r) for r in heard]
    chained = set(units_of(out))
    alone = lambda u: any(tuple(u) in [tuple(x) for x in ays] and
                          not ({tuple(x) for x in ays} & chained) - {tuple(u)} for _, ays in timeline)
    for r in out:
        for ns, na, nb in named:
            if ns == r[0] and na <= r[2] and nb >= r[1]:
                while r[1] < na and r[1] < r[2] and not alone((r[0], r[1])):
                    r[1] += 1
                while r[2] > nb and r[2] > r[1] and not alone((r[0], r[2])):
                    r[2] -= 1
                if 0 < r[1] - na <= EDGE:
                    r[1] = na
                if 0 < nb - r[2] <= EDGE:
                    r[2] = nb
        if r[0] == 1 and r[1] == 2:
            r[1] = 1  # Fatiha's first ayah is the besmele
    for r, nx in zip(out, out[1:]):
        if nx[0] == r[0] + 1 and nx[1] <= EDGE and r[2] >= COUNTS[r[0]] - EDGE:
            r[2] = COUNTS[r[0]]
            nx[1] = 1
    return out


def units_of(ranges, basmala=False):
    """Ayahs in order; basmala: the besmele (ayah 0) before a surah's ayah 1, read
    there in a recording (not before Fatiha, where it is ayah 1, nor Tevbe)."""
    return [(s, x) for s, a, b in ranges
            for x in ([0] if basmala and a == 1 and s not in (1, 9) else []) + list(range(a, b + 1))]


def span(timeline, units):
    """(start_s, end_s) of the recitation: windows where these ayahs were heard."""
    us = set(units)
    hit = [t for t, ays in timeline if any(tuple(x) in us for x in ays)]
    return max(0, hit[0] - LEAD_S), hit[-1] + I.WINDOW_S + TAIL_S


def cut(path, st, en):
    os.makedirs(CACHE, exist_ok=True)
    clip = os.path.join(CACHE, 'clip.wav')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(st), '-i', path, '-t', str(en - st), '-vn',
                    '-ac', '1', '-ar', '16000', clip], check=True)
    return clip


def agree(rows, timeline, st):
    """Share of heard (window, ayah) pairs whose aligned ayah overlaps that window."""
    where = {tuple(r[0]): (r[1] / 1000 + st, r[2] / 1000 + st) for r in rows}
    pairs = [(t, tuple(x)) for t, ays in timeline for x in ays if tuple(x) in where]
    if not pairs:
        return 0.0
    ok = sum(1 for t, u in pairs if where[u][0] - I.WINDOW_S / 2 < t + I.WINDOW_S and where[u][1] + I.WINDOW_S / 2 > t)
    return ok / len(pairs)


HEARD = 0.25  # share of an edge ayah's words the speech model must have written near it


@functools.lru_cache(None)
def ayah_text():
    words, keys = I.quran_words()
    out = {}
    for w, k in zip(words, keys):
        out.setdefault(k, []).append(w)
    return out


BASMALA = I.norm_ar('بسم الله الرحمن الرحيم')


def words(u):
    """Normalised words of an ayah; ayah 0 = the besmele."""
    return BASMALA if u[1] == 0 else ayah_text()[tuple(u)]


@functools.lru_cache(None)
def common():
    """Words found all over the Quran (Allah, fî, min…): no evidence for one ayah."""
    import collections
    words, _ = I.quran_words()
    return {w for w, n in collections.Counter(words).items() if n > 150}


def heard_share(row, wins, st):
    """Share of the ayah's words found (closely spelled) in the transcript windows its
    aligned time touches. An ayah aligned onto the opening formula, a dua or silence
    scores low."""
    a, b = row[1] / 1000 + st, row[2] / 1000 + st
    got = set(w for t, text in wins if t < b + 2 and t + I.WINDOW_S > a - 2 for w in I.norm_ar(text))
    want = set(words(row[0])) - common()
    if not want:
        return 1.0
    near = lambda w: w in got or any(len(w) > 3 and difflib.SequenceMatcher(None, w, g).ratio() >= 0.75 for g in got)
    return sum(map(near, want)) / len(want)


def ends_heard(row, wins, st):
    """The last ayah is read to its end (a file can stop mid-ayah): one of its last
    three distinctive words is in the transcript of its last 40 seconds."""
    tail = [w for w in words(row[0]) if w not in common()][-3:]
    b = row[2] / 1000 + st
    got = set(w for t, text in wins if b - 40 < t + I.WINDOW_S and t < b + 2 for w in I.norm_ar(text))
    return not tail or any(w in got or any(len(w) > 3 and difflib.SequenceMatcher(None, w, g).ratio() >= 0.75
                                           for g in got) for w in tail)


@functools.lru_cache(None)
def asr():
    from transformers import pipeline
    return pipeline('automatic-speech-recognition', model=I.MODEL, device='cpu')


def near(w, got):
    return w in got or (len(w) > 3 and any(difflib.SequenceMatcher(None, w, g).ratio() >= 0.75 for g in got))


def by_ear(clip, rows):
    """Each ayah's own audio, transcribed again: it holds its first and last distinctive
    words and no word that only its neighbours have (a boundary in the wrong place
    moves words across). None when all pass, else the first failing ayah and why."""
    import numpy as np
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', clip, '-ac', '1', '-ar', str(I.RATE), '-f', 's16le', '-'],
                         capture_output=True, check=True).stdout
    audio = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768
    for k, (u, a, b, *_) in enumerate(rows):
        part = audio[int(a / 1000 * I.RATE):int(b / 1000 * I.RATE)]
        got = set()
        for i in range(0, len(part), I.WINDOW_S * I.RATE):
            piece = part[i:i + I.WINDOW_S * I.RATE]
            if len(piece) > I.RATE // 2:
                got |= set(I.norm_ar(asr()({'raw': piece.copy(), 'sampling_rate': I.RATE},
                                           generate_kwargs=I.GENERATE)['text']))
        own = [w for w in words(u) if w not in common()]
        if sum(len(w) > 3 for w in own) >= 2:
            if not near(own[0], got) and not near(own[1], got):
                return f'{tuple(u)} start not heard in it'
            if not near(own[-1], got) and not near(own[-2], got):
                return f'{tuple(u)} end not heard in it'
        others = set()
        for v in (rows[k - 1][0] if k else None, rows[k + 1][0] if k + 1 < len(rows) else None):
            if v is not None:
                others |= set(words(v))
        leaked = {w for w in others - set(words(u)) - common() if len(w) > 3 and w in got}
        if len(leaked) > 1:
            return f'{tuple(u)} holds {len(leaked)} words of its neighbours'
    return None


FUZZY_SHARE = 0.4  # share of the named range's distinctive words a garbled transcript must hold


def fuzzy_timeline(wins, named):
    """For a transcript too garbled for exact phrases: the file name's range, if its
    distinctive words are mostly there (spelled closely), with each window given the
    ayahs of that range (±2) whose words it holds best. [] if the name doesn't fit."""
    cand = [(s, x) for s, a, b in named for x in range(max(1, a - 2), min(COUNTS[s], b + 2) + 1)]
    named_units = {(s, x) for s, a, b in named for x in range(a, b + 1)}
    if not cand:
        return []
    alltext = set(w for _, t in wins for w in I.norm_ar(t))
    dist = {u: [w for w in set(words(u)) - common() if len(w) > 3] for u in cand}
    want = [w for u in named_units for w in dist[u]]
    if not want or sum(near(w, alltext) for w in want) / len(want) < FUZZY_SHARE:
        return []
    out = []
    for t, text in wins:
        got = set(I.norm_ar(text))
        score = {u: sum(near(w, got) for w in ws) for u, ws in dist.items() if ws}
        top = max(score.values(), default=0)
        out.append([t, [list(u) for u, v in score.items() if v >= 2 and v == top]])
    return out


SNAP_MS = 3000  # a boundary is moved to the nearest breath this close, else rejected


def snapped(raw, rows):
    """Ayah boundaries moved onto the nearest pause (the same test as on_pauses: a
    frame near the recording's own floor) within SNAP_MS; None if one has none. A
    reciter may join two ayahs without a breath: such a recording is not used."""
    import numpy as np
    import build_bicer as B
    a = np.frombuffer(raw, dtype=np.int16).astype(np.float32)
    n = int(B.RATE * B.FRAME_MS / 1000)
    rms = np.sqrt((a[:len(a) // n * n].reshape(-1, n) ** 2).mean(1) + 1)
    live = rms[rms > B.DIGITAL_SILENCE]
    quiet = np.flatnonzero(rms < B.FLOOR_TIMES * np.percentile(live if len(live) else rms, 10))
    if not len(quiet):
        return None
    rows = [list(r) for r in rows]
    for x, y in zip(rows, rows[1:]):
        b = (x[2] + y[1]) / 2
        f = quiet[np.abs(quiet * B.FRAME_MS - b).argmin()] * B.FRAME_MS + B.FRAME_MS / 2
        if abs(f - b) > SNAP_MS:
            return None
        x[2] = y[1] = f
        x[3] = [(min(p, f - 1), min(q, f)) for p, q in x[3]]
        y[3] = [(max(p, f), max(q, f + 1)) for p, q in y[3]]
    return rows


FAST = 2.0  # an ayah read this many times faster than the recording's median pace is misplaced


def pace_outlier(rows):
    """An ayah far faster than the rest (letters per second): its start or end is in
    the wrong place (a short ayah squeezed after a long one), even on a breath."""
    import segment
    pace = [(r[0], segment.letters(tuple(r[0])) / max(0.5, (r[2] - r[1]) / 1000)) for r in rows]
    med = sorted(p for _, p in pace)[len(pace) // 2]
    fast = [u for u, p in pace if p > FAST * med]
    return f'{tuple(fast[0])} read too fast for its place' if fast else None


def check(path, ranges, timeline, wins):
    import build_bicer as B
    import segment
    units = units_of(ranges, basmala=True)
    st, en = span(timeline, units)
    clip = cut(path, st, en)
    raw = B.A.pcm(clip)
    why = 'no alignment'
    for method in ('anchored', 'strict', 'loose'):
        loose = method == 'loose'
        us = list(units)
        for _ in range(10):  # drop unrecited edge ayahs, align again
            letters = sum(segment.letters(u) for u in us)
            rate = max(1.0, min(7.0, letters / (en - st) * 1.2))
            try:
                rows = (anchored(clip, us, timeline, st, rate) if method == 'anchored' else
                        segment.segment(clip, us, log=lambda *a: None, loose=loose, rate=rate))
            except RuntimeError as e:  # an ayah near the end that isn't in the audio
                m = re.search(r'\((\(\d+, \d+\))\)$', str(e))
                k = us.index(eval(m[1])) if m else 0
                if len(us) - k <= 2 and k >= 2:
                    us = us[:k]; continue
                why = f'align: {str(e).split(": ", 1)[-1]}'[:120]
                break
            if heard_share(rows[0], wins, st) < HEARD and len(us) > 2:
                us = us[1:]; continue
            if (heard_share(rows[-1], wins, st) < HEARD or not ends_heard(rows[-1], wins, st)) and len(us) > 2:
                us = us[:-1]; continue
            bad = [i for i, r in enumerate(rows) if B.squeezed(r[3])]
            if bad and 0 < bad[0] < len(rows) - 1:
                rows = realign(clip, rows, bad, rate, loose)
                bad = [i for i, r in enumerate(rows) if B.squeezed(r[3])]
            if bad and bad[0] == 0 and len(us) > 2:
                us = us[1:]; continue
            if bad and bad[-1] == len(rows) - 1 and len(us) > 2:
                us = us[:-1]; continue
            if bad:
                why = f'squeezed {[rows[i][0] for i in bad]}'
                break
            rows = snapped(raw, rows)
            if rows is None:
                why = 'ayahs joined without a breath'
                break
            ag = agree(rows, timeline, st)
            if ag < AGREE:
                why = f'heard elsewhere ({ag:.0%} agree)'
                break
            heard = pace_outlier(rows) or by_ear(clip, rows)
            if heard:
                why = heard
                break
            o = st * 1000
            rows = [[list(u), a + o, b + o, [[x + o, y + o] for x, y in ws], sc] for u, a, b, ws, sc in rows]
            return rows, method
    return None, why


ANCHOR_TAIL_S = 12  # audio kept after an anchor's last solo window


def anchored(clip, units, timeline, st, rate):
    """Alignment in pieces between anchors: ayahs the speech model heard on their own
    in some window (no other ayah of the passage there), in time order. Each piece runs
    from the start found for its first ayah to just after the next anchor was last
    heard; it fixes the ayahs before that anchor and the anchor's start. Rows as
    segment.segment's, on the clip's timeline."""
    import segment
    us = set(units)
    solo = {}
    for t, ays in timeline:
        here = {tuple(x) for x in ays} & us
        if len(here) == 1:
            solo.setdefault(here.pop(), []).append(t - st)
    idx = sorted(units.index(u) for u in solo)
    anchors, last = [], -1e9  # keep anchors whose first solo window moves forward in time
    for i in idx:
        if i > 0 and solo[units[i]][0] > last:
            anchors.append(i); last = solo[units[i]][0]
    region = os.path.join(CACHE, 'piece.wav')
    rows, pos, i = [], 0.0, 0
    for j in anchors + [len(units)]:
        last_piece = j == len(units)
        end = None if last_piece else max(solo[units[j]]) + I.WINDOW_S + ANCHOR_TAIL_S
        cmd = ['ffmpeg', '-v', 'error', '-y', '-ss', str(pos), '-i', clip] + ([] if end is None else ['-t', str(end - pos)])
        subprocess.run(cmd + ['-ac', '1', '-ar', '16000', region], check=True)
        got = segment.segment(region, units[i:j + (0 if last_piece else 1)], log=lambda *a: None, rate=rate)
        o = pos * 1000
        got = [[u, a + o, b + o, [(x + o, y + o) for x, y in ws], sc] for u, a, b, ws, sc in got]
        if last_piece:
            rows += got
            break
        nxt = got[-1][3][0][0]  # anchor's first word
        if rows:
            got[0][1] = rows[-1][2]
        got[-2][2] = max(got[-2][2], nxt - 300) if len(got) > 1 else got[-2][2]
        rows += got[:-1]
        pos, i = max(pos, nxt / 1000 - 1.0), j
    for a, b in zip(rows, rows[1:]):  # one ayah ends where the next begins
        b[1] = a[2] = max(a[2], b[3][0][0] - 300) if a[2] > b[1] else b[1]
    return rows


def realign(clip, rows, bad, rate, loose):
    """A squeezed ayah inside the passage aligned again with a few neighbours on just
    that stretch (the text then fits the audio closely)."""
    import build_bicer as B
    import segment
    rows = [list(r) for r in rows]
    for i in bad:
        if not B.squeezed(rows[i][3]) or i == 0 or i == len(rows) - 1:
            continue
        lo, hi = max(0, i - 3), min(len(rows) - 1, i + 2)
        st, en = rows[lo][1], rows[hi][2]
        region = os.path.join(CACHE, 'region.wav')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(st / 1000), '-i', clip, '-t', str((en - st) / 1000),
                        '-ac', '1', '-ar', '16000', region], check=True)
        try:
            new = segment.segment(region, [tuple(r[0]) for r in rows[lo:hi + 1]], log=lambda *a: None,
                                  loose=loose, rate=rate)
        except RuntimeError:
            continue
        if len(new) == hi - lo + 1 and not any(B.squeezed(r[3]) for r in new):
            for k, (u, a, b, ws, sc) in enumerate(new):
                rows[lo + k] = [u, a + st, b + st, [(x + st, y + st) for x, y in ws], sc]
    return rows


def ranges_of(rows):
    out = []
    for (s, a), *_ in rows:
        if a == 0:
            continue
        if out and out[-1][0] == s and out[-1][2] == a - 1:
            out[-1][2] = a
        else:
            out.append([s, a, a])
    return out


def main(only=()):
    only = {unicodedata.normalize('NFC', x) for x in only}  # macOS file names are NFD
    line = json.load(open(I.TIMELINE))
    folder = glob.glob(os.path.join(asr_map.USB, 'ismail bi*er a*rlar'))[0]
    done = json.load(open(OUT)) if os.path.exists(OUT) else {}
    for name in sorted(line):
        if (only and unicodedata.normalize('NFC', name) not in only) or (not only and name in done):
            continue
        if any(r in asr_map.norm(name) for r in OTHER_READERS):
            done[name] = {'ranges': [], 'rows': None, 'ok': False, 'why': 'another reader'}
        else:
            path = os.path.join(folder, name)
            timeline = line[name]
            hr = chain(timeline)
            if not hr:
                timeline = fuzzy_timeline(I.transcribe(path, None), asr_map.parse(name))
                hr = chain(timeline)
            if not hr:
                done[name] = {'ranges': [], 'rows': None, 'ok': False, 'why': 'not recognised'}
            else:
                ranges = with_name(hr, asr_map.parse(name), timeline)
                rows, why = check(path, ranges, timeline, I.transcribe(path, None))
                done[name] = {'ranges': ranges_of(rows) if rows else ranges, 'rows': rows, 'ok': rows is not None,
                              'why': why}
        json.dump(done, open(OUT, 'w'), ensure_ascii=False)
        d = done[name]
        print(f"{'OK ' if d['ok'] else '-- '} {name[:60]:60} {d['ranges']} {d['why']}", flush=True)


if __name__ == '__main__':
    main(tuple(sys.argv[1:]))
