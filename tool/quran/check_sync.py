#!/usr/bin/env python3
"""Checks, without listening, that the highlight timings fit the bundled recordings.

1. Alignment (decides): each bundled clip must be the original chapter recording (the
   one quran.com timed word by word) from exactly the clip's offset. Compared by the
   loudness envelope; the best match must be within 80 ms of where the index says.
2. Pauses (information): how many ayah boundaries fall in a pause of the sound.

    tool/quran/.venv/bin/python tool/quran/check_sync.py
Exit code 1 when a clip is shifted against its timings.
"""
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUDIO = os.path.join(ROOT, 'assets', 'quran_audio')
TOLERANCE = 600  # ms between the timing's boundary and the nearest pause
CHAPTERS = os.path.join(ROOT, 'tool', 'quran', 'cache', 'audio')
MAX_SHIFT = 80  # ms


def pauses(path):
    # The clips are loudness-normalised, so a pause is "quiet for this file", not digital silence.
    vol = subprocess.run(['ffmpeg', '-hide_banner', '-i', path, '-af', 'volumedetect', '-f', 'null', '-'],
                         capture_output=True, text=True).stderr
    mean = float(re.search(r'mean_volume: (-?[\d.]+)', vol).group(1))
    out = subprocess.run(['ffmpeg', '-hide_banner', '-i', path, '-af', f'silencedetect=noise={mean - 9:.1f}dB:d=0.12', '-f', 'null', '-'],
                         capture_output=True, text=True).stderr
    starts = [float(x) * 1000 for x in re.findall(r'silence_start: ([\d.]+)', out)]
    ends = [float(x) * 1000 for x in re.findall(r'silence_end: ([\d.]+)', out)]
    return list(zip(starts, ends))


def envelope(path, start_s=0.0, length_s=30.0):
    """Loudness per 10 ms (log RMS), mono 16 kHz."""
    import torch
    # -ss after -i: decodes from the start, sample-exact (input seeking in MP3s can be off).
    raw = subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-i', path, '-ss', f'{max(start_s, 0):.3f}',
                          '-t', f'{length_s:.3f}', '-ac', '1', '-ar', '16000', '-f', 's16le', '-'], capture_output=True).stdout
    a = torch.frombuffer(bytearray(raw), dtype=torch.int16).float()
    n = len(a) // 160
    e = torch.log(torch.sqrt((a[:n * 160].reshape(n, 160) ** 2).mean(1) + 1e-6))
    return (e - e.mean()) / (e.std() + 1e-6)


def shift_ms(clip, rec_dir):
    """Where the clip's first 20 s best match the chapter around clip offset (ms; 0 = exact)."""
    import torch
    mp3 = os.path.join(CHAPTERS, rec_dir, f"{clip['s']}.mp3")
    if not os.path.exists(mp3):
        return None
    window = 2.0  # search ±2 s
    c = envelope(os.path.join(AUDIO, clip['file']), 0, 20)
    ch = envelope(mp3, clip['offset'] / 1000 - window, 20 + 2 * window)
    pre = min(int(window * 100), int(clip['offset'] / 10))  # frames before the offset actually read
    scores = torch.nn.functional.conv1d(ch[None, None], c[None, None])[0, 0]
    return (int(scores.argmax()) - pre) * 10


def check(clip):
    ps = pauses(os.path.join(AUDIO, clip['file']))
    misses = []
    ayahs = clip['ayahs']
    for a, b in zip(ayahs, ayahs[1:]):
        t = b[1] - clip['offset']  # next ayah's start, in file ms
        near = min((max(s - t, t - e, 0) for s, e in ps), default=1e9)
        if near > TOLERANCE:
            misses.append((b[0], int(near)))
    return clip, len(ayahs) - 1, misses


def main():
    index = json.load(open(os.path.join(AUDIO, 'index.json')))
    shifted = []
    for r in index['reciters']:
        clips = [c for c in r['clips'] if c['file']]
        dirs = [d for d in os.listdir(CHAPTERS)] if os.path.isdir(CHAPTERS) else []
        with ThreadPoolExecutor(max_workers=6) as pool:
            # The cache may hold several reciters' chapters: the clip's own is the one that matches best.
            def best(c):
                found = [x for x in (shift_ms(c, d) for d in dirs) if x is not None]
                return c, min(found, key=abs) if found else None
            shifts = list(pool.map(best, clips))
        for c, sh in shifts:
            if sh is None or abs(sh) > MAX_SHIFT:
                shifted.append(f"{r['id']} {c['s']}:{c['from']}-{c['to']}: shifted {sh} ms")
        print(f"alignment: {len(clips) - len(shifted)}/{len(clips)} bundled clips match the timed recording within {MAX_SHIFT} ms")
        for line in shifted:
            print('  ' + line)
    bad = 0
    total = hit = 0
    for r in index['reciters']:
        clips = [c for c in r['clips'] if c['file']]
        with ThreadPoolExecutor(max_workers=6) as pool:
            for clip, n, misses in pool.map(check, clips):
                total += n
                hit += n - len(misses)
    print(f'pauses: {hit}/{total} ayah boundaries fall in a pause ({100 * hit / max(total, 1):.1f}%; some reciters join short ayahs)')
    sys.exit(1 if shifted else 0)


if __name__ == '__main__':
    main()
