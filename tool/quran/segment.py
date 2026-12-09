#!/usr/bin/env python3
"""Finds every ayah inside a long recording (a whole cüz, a whole surah) by forced
alignment in moving windows (Meta's MMS model with a "star" token that soaks up what is
not Quran text: eûzü, tekbir, dua, applause, silence at the ends).

    segment(path, units) -> [(unit, start_ms, end_ms, [(word_start, word_end), ...]), ...]
units: [(surah, ayah)] in reading order; ayah 0 = the basmala before ayah 1.
Run with tool/quran/.venv/bin/python.
"""
import functools, os, sys

import torch
import torchaudio

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import align  # noqa: E402

WINDOW_S = 150      # audio per alignment step
KEEP_MARGIN_S = 12  # ayahs ending this close to the window's end are redone in the next step


@functools.lru_cache(None)
def _model():
    bundle = torchaudio.pipelines.MMS_FA
    model = bundle.get_model(with_star=True).eval().to(align.DEVICE)
    labels = bundle.get_labels(star='*')
    return model, {c: i for i, c in enumerate(labels)}


def words_of(unit):
    s, a = unit
    return align.ayah_words(1, 1) if a == 0 else align.ayah_words(s, a)


def letters(unit):
    return sum(len(w) for w in words_of(unit))


def _emissions(wave):
    model, _ = _model()
    return align._emissions(model, wave.to(align.DEVICE)).cpu()


def _align_window(em, units, dic, loose=False):
    """Aligns [*, unit words..., *] to one window's emissions; spans per unit, per word (frames).
    loose: a star between all words too, for readings that repeat a phrase (aşr)."""
    star = dic['*']
    toks = [[[dic[c] for c in align.romanize(w, dic) if c in dic] or [dic['a']] for w in words_of(u)] for u in units]
    flat, where = [star], []  # where: index of each word's first token in flat
    for ws in toks:
        for w in ws:
            where.append(len(flat))
            flat += w
            if loose:
                flat.append(star)
        if not loose:
            pass
    if flat[-1] != star:
        flat.append(star)
    if len(flat) > em.size(0):
        raise ValueError('window too short for its text')
    ali, sc = torchaudio.functional.forced_align(em[None], torch.tensor([flat], dtype=torch.int32), blank=0)
    spans = torchaudio.functional.merge_tokens(ali[0], sc[0].exp())
    out, k = [], 0
    for ws in toks:
        cur = []
        for w in ws:
            sp = spans[where[k]:where[k] + len(w)]; k += 1
            cur.append((sp[0].start, sp[-1].end, sum(x.score for x in sp) / len(sp)))
        out.append(cur)
    return out


def segment(path, units, log=print, loose=False, rate=7.0):
    """rate: letters per second to start with (7 = a hatim pace; aşr readings are far slower)."""
    wave = align.load(path)  # [1, n] at 16 kHz
    n = wave.size(1)
    _, dic = _model()
    pos, i, out = 0, 0, []
    window = WINDOW_S
    while i < len(units):
        end = min(n, pos + window * align.RATE)
        last_window = end == n
        em = _emissions(wave[:, pos:end])
        mspf = (end - pos) / em.size(0) / align.RATE * 1000
        t0 = pos / align.RATE * 1000
        win_end = (end - pos) / align.RATE * 1000
        # Less text than the window can hold: the closing star takes the rest, so words
        # are never squeezed. Too dense (median word < 150 ms) = still too much: halve.
        budget = rate * (end - pos) / align.RATE * 0.75
        while True:
            j, total = i, 0
            while j < len(units) and (total < budget or j == i):
                total += letters(units[j]); j += 1
            res = _align_window(em, units[i:j], dic, loose)
            durs = sorted(b - a for u in res for a, b, _ in u)
            if durs[len(durs) // 2] * mspf >= 150 or j - i <= 1:
                break
            budget *= 0.5
        text_done = j == len(units)
        keep = 0
        for k in range(len(res)):
            ends = res[k][-1][1] * mspf
            last_given = k == len(res) - 1
            if ends < win_end - KEEP_MARGIN_S * 1000 and (not last_given or text_done):
                keep = k + 1
            elif last_window and (not last_given or text_done):
                keep = k + 1
        if last_window and text_done:
            keep = len(res)
        if keep == 0 and end < n and window < 8 * WINDOW_S:
            window *= 2  # one very long ayah (Bakara 282): a wider window
            continue
        window = WINDOW_S
        if keep == 0:
            raise RuntimeError(f'{path}: no ayah fits at {t0 / 1000:.0f} s ({units[i]})')
        for k in range(keep):
            out.append([units[i + k], [(t0 + a * mspf, t0 + b * mspf, sc) for a, b, sc in res[k]]])
        spent = (out[-1][1][-1][1] - out[-keep][1][0][0]) / 1000
        if spent > 20:
            rate = 0.5 * rate + 0.5 * sum(letters(units[i + k]) for k in range(keep)) / spent
        nxt = out[-1][1][-1][1]  # end of the last kept word
        pos = max(pos + align.RATE, int((nxt - 200) / 1000 * align.RATE))
        i += keep
        log(f'  {os.path.basename(path)[:30]} {t0 / 1000:7.0f} s: {keep} units to {units[i - 1]} (rate {rate:.1f})')
        if pos >= n and i < len(units):
            raise RuntimeError(f'{path}: audio ended at {units[i]}')
    # Ayah bounds: from its first word to the next unit's first word (a breath before it).
    rows = []
    for k, (u, ws) in enumerate(out):
        st = ws[0][0] if k == 0 else rows[-1][2]
        if k + 1 < len(out):
            en = max(ws[-1][1], out[k + 1][1][0][0] - 300)
        else:
            en = min(ws[-1][1] + 600, n / align.RATE * 1000)
        rows.append([u, round(st), round(en), [(round(a), round(b)) for a, b, _ in ws],
                     sum(s for *_, s in ws) / len(ws)])
    # The first unit starts at its first word (whatever came before is not Quran).
    rows[0][1] = out[0][1][0][0]
    return rows
