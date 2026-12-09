#!/usr/bin/env python3
"""Word timings for a recitation by forced alignment (Meta's MMS model via torchaudio).

Used for reciters without published word timings (Tayyar Altıkulaç's per-ayah files).
The text is the same Uthmani word list the board shows (../quran_sync/assets/quran),
so word n of the timing is word n on screen.

    align(audio_path, words) -> [(start_ms, end_ms), ...] one per word
Run with tool/quran/.venv/bin/python (torch, torchaudio, uroman).
"""
import functools, json, os, re, subprocess, unicodedata

import torch
import torchaudio

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TEXT = os.path.join(ROOT, '..', 'quran_sync', 'assets', 'quran')
RATE = 16000
CHUNK_S, CONTEXT_S = 20, 1.5  # long ayahs: emissions in windows (attention is quadratic)

# Each worker process gets a share of the cores (several run in parallel).
torch.set_num_threads(int(os.environ.get('ALIGN_THREADS', max(1, (os.cpu_count() or 4) // 3))))


@functools.lru_cache(None)
def _model():
    bundle = torchaudio.pipelines.MMS_FA
    model = bundle.get_model(with_star=False).eval()
    labels = bundle.get_labels(star=None)
    return bundle, model, {c: i for i, c in enumerate(labels)}


@functools.lru_cache(None)
def _uroman():
    import uroman
    return uroman.Uroman()


def ayah_words(surah, ayah):
    with open(os.path.join(TEXT, f's{surah:03d}.json')) as f:
        return json.load(f)['ayahs'][ayah - 1]['w']


# The opening letters of some surahs (Elif-Lâm-Mîm, Hâ-Mîm…) are read as letter names.
LETTER_NAMES = {'ا': 'alif', 'ل': 'laam', 'م': 'miim', 'ر': 'raa', 'ص': 'saad', 'ك': 'kaaf', 'ه': 'haa', 'ي': 'yaa',
                'ع': 'ayn', 'ط': 'taa', 'س': 'siin', 'ح': 'haa', 'ق': 'qaaf', 'ن': 'nuun'}
MUQATTAAT = {'الم', 'المص', 'الر', 'المر', 'كهيعص', 'طه', 'طسم', 'طس', 'يس', 'ص', 'حم', 'عسق', 'ق', 'ن'}


def romanize(word, dictionary):
    """Arabic word → letters the model knows (a-z, '). Never empty."""
    base = ''.join(ch for ch in unicodedata.normalize('NFKD', word) if not unicodedata.category(ch).startswith('M') or ch in 'ٰ')
    base = re.sub(r'[ۖ-ۭؐ-ؚ]', '', base)  # Quranic pause/annotation marks
    letters = base.replace('ٰ', '').strip()
    if letters in MUQATTAAT:
        return ''.join(ch for ch in ''.join(LETTER_NAMES[c] for c in letters) if ch in dictionary)
    rom = _uroman().romanize_string(base, lcode='ara').lower()
    rom = ''.join(ch for ch in rom if ch in dictionary and ch != '-')
    return rom or 'a'


def load(path):
    raw = subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-i', path, '-ac', '1', '-ar', str(RATE),
                          '-f', 's16le', '-'], capture_output=True, check=True).stdout
    return torch.frombuffer(bytearray(raw), dtype=torch.int16).float().div(32768)[None]


# Apple GPU when present: ~12x faster, identical timings (checked on 2:255).
DEVICE = 'mps' if torch.backends.mps.is_available() and os.environ.get('ALIGN_CPU') != '1' else 'cpu'


def emissions(wave):
    _, model, _ = _model()
    if next(model.parameters()).device.type != DEVICE:
        model.to(DEVICE)
    return _emissions(model, wave.to(DEVICE)).cpu()


def _emissions(model, wave):
    n = wave.size(1)
    step, ctx = CHUNK_S * RATE, int(CONTEXT_S * RATE)
    if n <= step + 2 * ctx:
        with torch.inference_mode():
            e, _ = model(wave)
        return e[0]
    parts = []
    with torch.inference_mode():
        for s in range(0, n, step):
            a, b = max(0, s - ctx), min(n, s + step + ctx)
            e, _ = model(wave[:, a:b])
            e = e[0]
            per = (b - a) / e.size(0)  # samples per frame
            lo = round((s - a) / per)
            hi = round((min(n, s + step) - a) / per)
            parts.append(e[lo:hi])
    return torch.cat(parts)


def align(path, words):
    """[(start_ms, end_ms)] per word of [words] in the recording at [path]."""
    bundle, _, dictionary = _model()
    wave = load(path)
    em = emissions(wave)
    tokens = [[dictionary[c] for c in romanize(w, dictionary)] for w in words]
    flat = torch.tensor([t for w in tokens for t in w], dtype=torch.int32)[None]
    ali, scores = torchaudio.functional.forced_align(em[None], flat, blank=0)
    spans = torchaudio.functional.merge_tokens(ali[0], scores[0].exp())
    ms_per_frame = wave.size(1) / em.size(0) / RATE * 1000
    out, i = [], 0
    for w in tokens:
        ws = spans[i:i + len(w)]
        i += len(w)
        out.append((round(ws[0].start * ms_per_frame), round(ws[-1].end * ms_per_frame)))
    # Words touch: each word lasts until the next begins (as quran.com's timings do).
    return [(s, out[k + 1][0] if k + 1 < len(out) else max(e, s + 1)) for k, (s, e) in enumerate(out)]


def duration_ms(path):
    out = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', path],
                         capture_output=True, text=True).stdout
    return round(float(out) * 1000)
