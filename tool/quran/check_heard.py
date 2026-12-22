#!/usr/bin/env python3
"""Listens to every ayah of a hosted reader: is the ayah heard at its timing the one shown?

check_module.py only looks at lengths and order; it passed Mâide 82 and Tevbe 93 although
the eûzü and basmala of the next cüz were heard there (2026-12-22). This transcribes the
first seconds of each ayah (asr_identify.py's model) and compares them with its text and
its neighbours'; a doubtful one counts as right when its last seconds match (a eûzü read
before the ayah, a phrase read twice). The rest is printed: listen to those (a long held word
or a two-word ayah can confuse the model). About 15 ayahs a second on Apple's GPU,
7 minutes a reader; what was heard is kept, so a stopped run goes on.

    tool/quran/.venv/bin/python tool/quran/check_heard.py bicer [surah ...]
Exit code 1 when an ayah sounds like a neighbour or like an opening / closing formula.
"""
import difflib, json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from asr_identify import MODEL, norm_ar  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
TEXT = os.path.join(ROOT, '..', 'quran_sync', 'assets', 'quran')
RATE, HEAR_S, BATCH = 16000, 9, 32
DOUBT, CLEARLY = 0.6, 0.2   # likeness below which an ayah is doubtful / a neighbour's lead
FORMULAS = ['من الشيطان الرجيم', 'بسم الله الرحمن', 'صدق الله']


def skeleton(text):
    """Consonants only: the model and the Uthmani text spell long vowels differently."""
    return ''.join(c for c in ''.join(norm_ar(text)) if c not in 'اءيو')


def likeness(heard, text):
    if not heard:
        return 0.0
    return difflib.SequenceMatcher(None, heard, text[:len(heard) + 6], autojunk=False).ratio()


def ends_right(heard, text):
    """The last seconds of the recording are the last words of the ayah."""
    h = skeleton(heard)
    return len(h) >= 4 and likeness(h[::-1], text[::-1]) >= DOUBT


def judge(s, a, heard, texts):
    """(doubtful, wrong, note) for one ayah."""
    h = skeleton(heard)
    own = likeness(h, texts[a - 1])
    if own >= DOUBT:
        return False, False, ''
    near = max((likeness(h, texts[b - 1]), b) for b in range(max(1, a - 4), min(len(texts), a + 4) + 1))
    if any(skeleton(f) in h for f in FORMULAS):
        return True, True, 'an opening or closing formula'
    if near[1] != a and near[0] >= DOUBT and near[0] > own + CLEARLY:
        return True, True, f'sounds like {s}:{near[1]}'
    return True, False, 'unclear'


def main():
    import numpy as np
    import torch
    from transformers import WhisperForConditionalGeneration, WhisperProcessor
    rid, only = sys.argv[1], {int(x) for x in sys.argv[2:]}
    folder = os.path.join(ROOT, 'build', 'quran_online', rid)
    module = os.path.join(HERE, 'cache', 'modules', f'{rid}.json')
    if os.path.exists(module):
        clips = json.load(open(module))['clips']
    else:  # quran.com readers have no module: their timings are in the index
        index = json.load(open(os.path.join(ROOT, 'assets', 'quran_audio', 'index.json')))
        clips = next(r['clips'] for r in index['reciters'] if r['id'] == rid)
    clips = [c for c in clips if not c.get('file') and (not only or c['s'] in only)]
    store = os.path.join(HERE, 'cache', f'heard_{rid}.jsonl')
    heard = {}
    if os.path.exists(store):
        heard = {tuple(k): h for k, h in map(json.loads, open(store))}
    processor = WhisperProcessor.from_pretrained(MODEL)
    device = 'mps' if torch.backends.mps.is_available() else 'cpu'
    kind = torch.float16 if device == 'mps' else torch.float32
    model = WhisperForConditionalGeneration.from_pretrained(MODEL, dtype=kind).to(device).eval()

    def load(c, wanted=None):
        """Sounds not heard yet: each ayah's first seconds, or the last ones of [wanted]."""
        name = (c.get('passage') or f"{c['s']:03d}") + '.opus'
        path = os.path.join(folder, name)
        stamp = int(os.path.getmtime(path))
        part = 'start' if wanted is None else 'end'
        rows = [x for x in c['ayahs'] if wanted is None or (name, c['s'], x[0]) in wanted]
        keys = [(name, stamp, c['s'], x[0], x[1], part) for x in rows]
        if all(k in heard for k in keys):
            return [(k, None) for k in keys]
        # A hole in the file becomes silence, so that sample numbers are the player's seconds.
        raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-af', 'aresample=async=1:first_pts=0', '-ac', '1',
                              '-ar', str(RATE), '-f', 's16le', '-'], capture_output=True, check=True).stdout
        x = np.frombuffer(raw, dtype=np.int16)
        ms = RATE // 1000
        out = []
        for k, (_, st, en, _) in zip(keys, rows):
            lo, hi = (st, min(en, st + HEAR_S * 1000)) if wanted is None else (max(st, en - HEAR_S * 1000), en)
            out.append((k, x[(lo - c['offset']) * ms:(hi - c['offset']) * ms].astype(np.float32) / 32768))
        return out

    def transcribe(batch, out):
        f = processor([x for _, x in batch], sampling_rate=RATE, return_tensors='pt').input_features.to(device, kind)
        with torch.no_grad():
            ids = model.generate(f, max_new_tokens=48, num_beams=1)
        for (k, _), t in zip(batch, processor.batch_decode(ids, skip_special_tokens=True)):
            heard[k] = t.split('>')[-1]
            out.write(json.dumps([k, heard[k]], ensure_ascii=False) + '\n')
        out.flush()

    def listen(todo, wanted=None):
        asked, waiting = [], []
        with open(store, 'a') as out, ThreadPoolExecutor(3) as pool:
            for i in range(0, len(todo), 3):
                for items in pool.map(lambda c: load(c, wanted), todo[i:i + 3]):
                    asked += [k for k, _ in items]
                    waiting += [(k, x) for k, x in items if x is not None and k not in heard]
                while len(waiting) >= BATCH or waiting and i + 3 >= len(todo):
                    transcribe(waiting[:BATCH], out)
                    waiting = waiting[BATCH:]
        return asked

    asked = listen(clips)
    texts = {}
    found = {}
    for k in asked:
        s, a = k[2], k[3]
        if s not in texts:
            ayahs = json.load(open(os.path.join(TEXT, f's{s:03d}.json')))['ayahs']
            texts[s] = [skeleton(' '.join(x['w'])) for x in ayahs]
        doubt, is_wrong, note = judge(s, a, heard[k], texts[s])
        if doubt:
            found[(k[0], s, a)] = (k, is_wrong, note)
    names = {f[0] for f in found}
    ends = listen([c for c in clips if (c.get('passage') or f"{c['s']:03d}") + '.opus' in names], set(found))
    for k in ends:
        if ends_right(heard[k], texts[k[2]][k[3] - 1]):
            del found[(k[0], k[2], k[3])]
    doubtful, wrong = len(found), sum(w for _, w, _ in found.values())
    for k, is_wrong, note in sorted(found.values(), key=lambda f: (f[0][2], f[0][3])):
        print(f'{"WRONG? " if is_wrong else "listen "} {k[2]}:{k[3]} {k[0]} at {k[4] / 1000:.1f} s: {note}: {heard[k][:70]}')
    print(f'{rid}: {len(asked)} ayahs heard, {doubtful} to listen to, {wrong} of them probably wrong')
    sys.exit(1 if wrong else 0)


if __name__ == '__main__':
    main()
