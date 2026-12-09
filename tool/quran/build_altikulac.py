#!/usr/bin/env python3
"""Tayyar Altıkulaç module from the owner's per-ayah recordings (USB):
    <SRC>/<surah>_<ayah>.mp3   (<surah>_0 = the basmala before ayah 1)

Builds, sample-exact (each ayah decoded to PCM and streamed into one encoder, so the
offsets are counted in samples, never guessed):
  build/quran_online/altikulac/<sss>.opus   114 surah files, to host for download
  assets/quran_audio/altikulac/<s>_<a>_<b>.opus   the parts.txt passages (bundled)
  tool/quran/cache/modules/altikulac.json   the module: clips + word timings
Word timings come from tool/quran/align.py (MMS forced alignment), cached per surah.

    tool/quran/.venv/bin/python tool/quran/build_altikulac.py [surah ...] [--workers 3]
"""
import json, os, subprocess, sys
import multiprocessing as mp

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from plan import COUNTS, merged, parts  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.environ.get('QURAN_ALTIKULAC_DIR', '/Volumes/ESD-USB/tayyar altı kulaç hatim')
ID = 'altikulac'
NAMES = {'tr': 'Tayyar Altıkulaç', 'en': 'Tayyar Altikulac'}
CACHE = os.path.join(HERE, 'cache', ID)
ONLINE = os.path.join(ROOT, 'build', 'quran_online', ID)
BUNDLE = os.path.join(ROOT, 'assets', 'quran_audio', ID)
MODULE = os.path.join(HERE, 'cache', 'modules', f'{ID}.json')
URLS = os.path.join(HERE, 'cache', 'modules', f'{ID}_urls.json')  # surah → hosted URL (after upload)
RATE = 48000
KBPS_ONLINE, KBPS_BUNDLE = 24, 24
LOUD = 'loudnorm=I=-14:TP=-1:LRA=11'


def src(s, a):
    return os.path.join(SRC, f'{s}_{a}.mp3')


def pieces(s):
    """[(ayah or 0 for basmala, path)] in reading order."""
    out = []
    if s not in (1, 9) and os.path.exists(src(s, 0)):  # Fâtiha's basmala is ayah 1; Tevbe has none
        out.append((0, src(s, 0)))
    out += [(a, src(s, a)) for a in range(1, COUNTS[s] + 1)]
    missing = [p for _, p in out if not os.path.exists(p)]
    if missing:
        raise SystemExit(f'missing recordings: {missing[:5]}')
    return out


def pcm(path):
    return subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-i', path, '-ac', '1', '-ar', str(RATE),
                           '-f', 's16le', '-'], capture_output=True, check=True).stdout


def encode(chunks, dest, kbps):
    """Concatenates PCM chunks into one Opus file (one loudness for the whole file)."""
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    p = subprocess.Popen(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-f', 's16le', '-ar', str(RATE), '-ac', '1',
                          '-i', '-', '-af', LOUD, '-ar', str(RATE), '-c:a', 'libopus', '-b:a', f'{kbps}k',
                          '-application', 'audio', '-vbr', 'constrained', dest + '.tmp.opus'], stdin=subprocess.PIPE)
    for c in chunks:
        p.stdin.write(c)
    p.stdin.close()
    if p.wait():
        raise SystemExit(f'encode failed: {dest}')
    os.replace(dest + '.tmp.opus', dest)


def build_surah(s):
    """Surah file + per-ayah sample offsets + word timings (cached)."""
    cache = os.path.join(CACHE, f'{s:03d}.json')
    if os.path.exists(cache):
        return json.load(open(cache))
    import align
    seq = pieces(s)
    data, t = {'s': s, 'basmalaEnd': None, 'ayahs': []}, 0
    chunks = []
    for a, path in seq:
        c = pcm(path)
        chunks.append(c)
        ms = len(c) // 2 * 1000 / RATE
        if a == 0:
            data['basmalaEnd'] = round(t + ms)
        else:
            words = align.ayah_words(s, a)
            w = align.align(path, words)
            data['ayahs'].append([a, round(t), round(t + ms), [v for i, (ws, we) in enumerate(w) for v in (i + 1, round(t + ws), round(t + we))]])
        t += ms
    data['ms'] = round(t)
    encode(chunks, os.path.join(ONLINE, f'{s:03d}.opus'), KBPS_ONLINE)
    os.makedirs(CACHE, exist_ok=True)
    json.dump(data, open(cache, 'w'))
    print(f'{ID}: surah {s} done ({t / 60000:.1f} min)', flush=True)
    return data


def bundle_clip(s, a, b, surah):
    """A passage cut from the same PCM, its timings on the surah's timeline (offset)."""
    name = f'{ID}/{s:03d}_{a:03d}_{b:03d}.opus'
    first = 0 if a == 1 else surah['ayahs'][a - 1][1]
    dest = os.path.join(ROOT, 'assets', 'quran_audio', name)
    if not os.path.exists(dest):
        seq = [(x, p) for x, p in pieces(s) if (x == 0 and a == 1) or a <= x <= b]
        encode((pcm(p) for _, p in seq), dest, KBPS_BUNDLE)
    return {'s': s, 'from': a, 'to': b, 'file': name, 'url': None, 'offset': first,
            'basmalaEnd': surah['basmalaEnd'] if a == 1 else None, 'ayahs': surah['ayahs'][a - 1:b]}


def main(argv):
    workers = 3
    if '--workers' in argv:
        i = argv.index('--workers'); workers = int(argv[i + 1]); del argv[i:i + 2]
    surahs = [int(x) for x in argv] or list(COUNTS)
    # Longest first, so the pool ends together.
    todo = sorted(surahs, key=lambda s: -os.path.getsize(src(s, 1)) * COUNTS[s])
    # "spawn": forked workers deadlock with PyTorch on macOS.
    with mp.get_context('spawn').Pool(workers) as pool:
        done = dict(zip(todo, pool.map(build_surah, todo, chunksize=1)))
    if len(done) < len(COUNTS):
        print(f'{ID}: {len(done)} surahs built (partial run, module not written)')
        return
    urls = json.load(open(URLS)) if os.path.exists(URLS) else {}
    # Owner (2026-12-05): keep the app small; the voice downloads once to the device.
    # QURAN_BUNDLE_PASSAGES=1 puts the parts.txt passages inside the app again.
    clips = ([bundle_clip(s, a, b, done[s]) for s, a, b in merged([r for rs in parts() for r in rs])]
             if os.environ.get('QURAN_BUNDLE_PASSAGES') == '1' else [])
    for s in sorted(done):
        d = done[s]
        clips.append({'s': s, 'from': 1, 'to': COUNTS[s], 'file': None, 'url': urls.get(str(s)), 'download': True,
                      'offset': 0, 'basmalaEnd': d['basmalaEnd'], 'ayahs': d['ayahs']})
    os.makedirs(os.path.dirname(MODULE), exist_ok=True)
    json.dump({'id': ID, **NAMES, 'clips': clips}, open(MODULE, 'w'), ensure_ascii=False, separators=(',', ':'))
    size = sum(os.path.getsize(os.path.join(ONLINE, f)) for f in os.listdir(ONLINE))
    print(f'{ID}: module written, {len(clips)} clips; online files {size / 1e6:.0f} MB')


if __name__ == '__main__':
    main(sys.argv[1:])
