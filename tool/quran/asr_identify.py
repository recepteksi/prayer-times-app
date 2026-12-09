#!/usr/bin/env python3
"""Finds what the owner's aşr recordings really contain (file names can be wrong):
transcribes each one with a Quran speech model (tarteel-ai/whisper-base-ar-quran) and
matches the words to the Quran text. Prints, per file, the name's ranges and the
heard ranges; writes tool/quran/cache/asr_identified.json {file: [[s, from, to, hits]]}
and tool/quran/cache/asr_timeline.json {file: [[start_s, [[s, a], ...]], ...]}: the
ayahs heard in each WINDOW_S window (where in the recording each ayah is).

    tool/quran/.venv/bin/python tool/quran/asr_identify.py [file ...]
"""
import glob, json, os, re, resource, subprocess, sys, unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import asr_map  # noqa: E402

MODEL = 'tarteel-ai/whisper-base-ar-quran'
TEXTS = os.path.join(HERE, 'cache', 'asr_win')
OUT = os.path.join(HERE, 'cache', 'asr_identified.json')
TIMELINE = os.path.join(HERE, 'cache', 'asr_timeline.json')
RATE = 16000
GRAM = 3          # words per matched n-gram
GAP = 60          # Quran words between hits that still belong to one passage
MIN_HITS = 6      # n-gram hits for a passage to count
# A window of music or a held note made the model write on and on: memory grew past
# 5 GB (2026-12-07). Capped output, greedy search, and a hard stop.
GENERATE = {'max_new_tokens': 160, 'num_beams': 1}
MAX_RSS = 3_500_000_000  # bytes (macOS ru_maxrss)
WINDOW_S = 20  # transcribed piece by piece (Whisper hears 30 s; shorter = finer timeline)


def norm_ar(t):
    """Arabic letters only: no vowel marks, one form of alef / ya / ta marbuta."""
    t = unicodedata.normalize('NFKD', t)
    t = ''.join(c for c in t if not unicodedata.combining(c))
    t = re.sub('[ؐ-ًؚ-ٰٟۖ-ۭـ]', '', t)
    t = re.sub('[إأآٱا]', 'ا', t).replace('ى', 'ي').replace('ة', 'ه').replace('ؤ', 'و').replace('ئ', 'ي')
    t = re.sub('[^ء-ي ]', ' ', t)
    return t.split()


def quran_words():
    words, keys = [], []
    for f in sorted(glob.glob(os.path.join(HERE, 'cache', 'text', '*.json'))):
        for v in json.load(open(f))['verses']:
            s, a = map(int, v['verse_key'].split(':'))
            for w in norm_ar(v['text_uthmani']):
                words.append(w)
                keys.append((s, a))
    order = sorted(range(len(words)), key=lambda i: keys[i])  # cache files are not in Quran order
    return [words[i] for i in order], [keys[i] for i in order]


def transcribe(path, asr):
    """[[start_s, text]] per WINDOW_S window, cached. One window at a time: the
    pipeline's own chunking of a whole file grew to GBs (Mac froze, 2026-12-06)."""
    os.makedirs(TEXTS, exist_ok=True)
    cache = os.path.join(TEXTS, re.sub(r'\W+', '_', os.path.basename(path)) + '.json')
    if os.path.exists(cache):
        return json.load(open(cache))
    import numpy as np
    raw = subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-i', path, '-vn', '-ac', '1', '-ar', str(RATE),
                          '-f', 's16le', '-'], capture_output=True, check=True).stdout
    audio = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768
    del raw
    step, out = WINDOW_S * RATE, []
    for i in range(0, len(audio), step):
        part = audio[i:i + step]
        if len(part) > RATE:
            text = asr({'raw': part.copy(), 'sampling_rate': RATE}, generate_kwargs=GENERATE)['text']
            out.append([i / RATE, text])
            if resource.getrusage(resource.RUSAGE_SELF).ru_maxrss > MAX_RSS:
                raise SystemExit(f'{path}: memory over {MAX_RSS >> 30} GB, stopped')
    json.dump(out, open(cache, 'w'), ensure_ascii=False)
    return out


def heard_in(text, index, keys):
    """[(s, a)] of the transcript's n-grams that are rare in the Quran."""
    t = norm_ar(text)
    out = []
    for i in range(len(t) - GRAM + 1):
        pos = index.get(tuple(t[i:i + GRAM]))
        if pos and len(pos) <= 3:
            out += [keys[p] for p in pos]
    return sorted(set(out))


def identify(text, index, keys):
    """[(s, from, to, hits)]: Quran stretches the transcript's n-grams fall in."""
    t = norm_ar(text)
    hits = []
    for i in range(len(t) - GRAM + 1):
        pos = index.get(tuple(t[i:i + GRAM]))
        if pos and len(pos) <= 3:  # skip phrases found all over the Quran
            hits += pos
    hits.sort()
    groups, cur = [], []
    for p in hits:
        if cur and p - cur[-1] > GAP:
            groups.append(cur)
            cur = []
        cur.append(p)
    if cur:
        groups.append(cur)
    out = []
    for g in groups:
        if len(g) < MIN_HITS:
            continue
        a, b = keys[g[0]], keys[g[-1] + GRAM - 1]
        if a[0] == b[0]:
            out.append([a[0], a[1], b[1], len(g)])
        else:  # crosses into the next surah
            out.append([a[0], a[1], None, len(g)])
            out.append([b[0], 1, b[1], len(g)])
    return out


def main(files):
    from transformers import pipeline
    import torch
    torch.set_num_threads(4)  # leave cores for the owner's work
    dev = 'cpu'  # MPS grew to 20 GB of swap on long files (2026-12-06)
    asr = pipeline('automatic-speech-recognition', model=MODEL, device=dev)
    words, keys = quran_words()
    index = {}
    for i in range(len(words) - GRAM + 1):
        index.setdefault(tuple(words[i:i + GRAM]), []).append(i)
    done = json.load(open(OUT)) if os.path.exists(OUT) else {}
    line = json.load(open(TIMELINE)) if os.path.exists(TIMELINE) else {}
    for f in files:
        name = os.path.basename(f)
        wins = transcribe(f, asr)
        heard = identify(' '.join(t for _, t in wins), index, keys)
        done[name] = heard
        line[name] = [[st, heard_in(t, index, keys)] for st, t in wins]
        json.dump(done, open(OUT, 'w'), ensure_ascii=False, indent=0)
        json.dump(line, open(TIMELINE, 'w'), ensure_ascii=False)
        named = asr_map.parse(name)
        print(f'{name}\n   name: {named}\n  heard: {heard}', flush=True)


if __name__ == '__main__':
    folder = glob.glob(os.path.join(asr_map.USB, 'ismail bi*er a*rlar'))[0]
    main(sys.argv[1:] or sorted(f for f in glob.glob(os.path.join(folder, '*'))
                                if f.lower().endswith(('.mp3', '.mp4', '.m4v'))))
