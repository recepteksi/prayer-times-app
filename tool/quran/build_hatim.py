#!/usr/bin/env python3
"""Reader modules from complete hatim sets offered free on archive.org (owner 2026-12-09:
the app is charity work, collect every complete recitation; no YouTube rips, nothing cut
from other apps). A set is 114 surah files or 30 cüz files; every ayah is found by
tool/quran/segment.py, then each surah becomes one Opus file plus word timings, as for Biçer.
  tool/quran/cache/<id>/src/…            the downloaded originals (paced, one at a time)
  build/quran_online/<id>/<sss>.opus     to host on the owner's Drive (folder "<id>")
  tool/quran/cache/modules/<id>.json     the module (complete, checked surahs only)
    tool/quran/.venv/bin/python tool/quran/build_hatim.py collak [topcuoglu …]
"""
import json, os, re, subprocess, sys, time, urllib.error, urllib.parse, urllib.request
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_altikulac as A  # noqa: E402  (pcm, encode)
import build_bicer as B  # noqa: E402  (with_basmala, juz_units, squeezed, matched, on_pauses)
import segment  # noqa: E402
from plan import COUNTS  # noqa: E402
ROOT = os.path.dirname(os.path.dirname(HERE))
RATE = A.RATE

# id → archive.org item; layout "surah" (file name starts with the surah number) or
# "juz" (file name holds "cuz<nn>").
SETS = {
    'collak': {'tr': 'Fatih Çollak', 'en': 'Fatih Collak', 'item': 'fatihcollakk', 'layout': 'surah'},
    'topcuoglu': {'tr': 'Bünyamin Topçuoğlu', 'en': 'Bunyamin Topcuoglu', 'item': 'bunyamin_topcuoglu',
                  'layout': 'surah'},
    'sehitoglu': {'tr': 'Abdulkadir Şehitoğlu', 'en': 'Abdulkadir Sehitoglu',
                  'item': 'AbdulkadirSehitogluHatimSeti', 'layout': 'juz'},
}
PAUSE_S = 2  # between downloads (archive.org is a free service)
AGENT = 'quran-reader-build/1.0'


def get(url, dest=None):
    req = urllib.request.Request(url, headers={'User-Agent': AGENT})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            if dest is None:
                return r.read()
            with open(dest + '.part', 'wb') as f:
                while chunk := r.read(1 << 20):
                    f.write(chunk)
            os.replace(dest + '.part', dest)
    except urllib.error.HTTPError as e:
        if e.code in (403, 429):
            sys.exit(f'STOP: HTTP {e.code} from {url} (Retry-After: {e.headers.get("Retry-After")})')
        raise


def number(name, layout):
    m = re.match(r'(\d{1,3})\D', os.path.basename(name)) if layout == 'surah' else re.search(r'cuz(\d+)', name, re.I)
    return int(m[1]) if m else None


def download(rid):
    """[(path, number)] of the set's originals, downloading what is missing."""
    cfg = SETS[rid]
    src = os.path.join(HERE, 'cache', rid, 'src')
    os.makedirs(src, exist_ok=True)
    meta = os.path.join(src, '_meta.json')
    if not os.path.exists(meta):
        get(f'https://archive.org/metadata/{cfg["item"]}', meta)
    files = [f for f in json.load(open(meta))['files']
             if f.get('source') == 'original' and f['name'].lower().endswith('.mp3')]
    out = {}
    for f in files:
        n = number(f['name'], cfg['layout'])
        if n is None or n in out:
            print(f'{rid}: skipped {f["name"]}', flush=True)
            continue
        dest = os.path.join(src, f'{n:03d}.mp3')
        if not os.path.exists(dest) or os.path.getsize(dest) != int(f.get('size', 0) or 0):
            url = f'https://archive.org/download/{cfg["item"]}/{urllib.parse.quote(f["name"])}'
            get(url, dest)
            time.sleep(PAUSE_S)
        out[n] = dest
    want = 114 if cfg['layout'] == 'surah' else 30
    print(f'{rid}: {len(out)} of {want} files', flush=True)
    return sorted((p, n) for n, p in out.items())


def one_voice(path):
    """The recording itself, or its left channel (a FLAC beside src/) when left and right
    are opposites: mixed to one channel they cancel and only noise is left (cüz 8 of
    Şehitoğlu, 6:111-165, heard 2026-12-22). Judged by three samples of a minute."""
    import numpy as np
    left = os.path.join(os.path.dirname(os.path.dirname(path)), os.path.basename(path)[:-4] + '.left.flac')
    if os.path.exists(left):
        return left
    probe = ['ffprobe', '-v', 'error', '-select_streams', 'a', '-show_entries', 'stream=channels', '-of', 'csv=p=0', path]
    if not subprocess.run(probe, capture_output=True, text=True, check=True).stdout.startswith('2'):
        return path
    for at in (60, 600, 1200):
        raw = subprocess.run(['ffmpeg', '-v', 'error', '-ss', str(at), '-t', '60', '-i', path, '-ar', '8000', '-f', 's16le', '-'],
                             capture_output=True, check=True).stdout
        x = np.frombuffer(raw, dtype=np.int16).astype(np.float32).reshape(-1, 2)
        if len(x) and np.sqrt((x.mean(1) ** 2).mean()) < 0.5 * np.sqrt((x[:, 0] ** 2).mean()):
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', path, '-af', 'pan=mono|c0=c0', left], check=True)
            print(f'{path}: channels cancel out, left one used', flush=True)
            return left
    return path


def units_of(rid, n, juz):
    if SETS[rid]['layout'] == 'surah':
        return B.with_basmala([(n, a) for a in range(1, COUNTS[n] + 1)])
    return B.with_basmala(juz[n])


def segmented(rid, path, units):
    """Ayah rows of one file (cached); squeezed ayahs aligned again with their neighbours."""
    cache = os.path.join(HERE, 'cache', rid, os.path.basename(path) + '.json')
    if os.path.exists(cache):
        rows = json.load(open(cache))
        return B.recut(path, rows, units, os.path.join(HERE, 'cache', rid, 'region.wav'))
    try:
        rows = segment.segment(path, units, log=lambda *a: None)
    except (RuntimeError, ValueError) as e:  # build tool: a file that does not align is reported, not fatal
        print(f'{rid}: {os.path.basename(path)}: not aligned ({e})', flush=True)
        rows = []
    rows = [list(r) for r in rows]
    for i, r in enumerate(rows):
        if not B.squeezed(r[3]):
            continue
        lo, hi = max(0, i - B.REGION[0]), min(len(rows) - 1, i + B.REGION[1])
        st, en = rows[lo][1], rows[hi][2]
        clip = os.path.join(HERE, 'cache', rid, 'region.wav')
        os.system(f'ffmpeg -v error -y -ss {st / 1000} -i "{path}" -t {(en - st) / 1000} -ac 1 -ar 16000 "{clip}"')
        try:
            new = segment.segment(clip, [tuple(x[0]) for x in rows[lo:hi + 1]], log=lambda *a: None)
        except (RuntimeError, ValueError):
            continue
        if not any(B.squeezed(ws) for _, _, _, ws, _ in new):
            for k, (u, a, b, ws, sc) in enumerate(new):
                rows[lo + k] = [list(u), a + st, b + st, [[x + st, y + st] for x, y in ws], sc]
    json.dump(rows, open(cache, 'w'))
    print(f'{rid}: {os.path.basename(path)}: {len(rows)} units', flush=True)
    return rows


def build(rid):
    cfg = SETS[rid]
    online = os.path.join(ROOT, 'build', 'quran_online', rid)
    os.makedirs(online, exist_ok=True)
    juz = B.juz_units() if cfg['layout'] == 'juz' else None
    found = {}  # (s, a) → (path, start, end, words)
    for path, n in ((one_voice(p), n) for p, n in download(rid)):
        for (s, a), st, en, ws, _ in segmented(rid, path, units_of(rid, n, juz)):
            found.setdefault((s, a), (path, st, en, ws))
    clips, dropped, pcms = [], {}, {}
    for s in sorted(COUNTS):
        ayahs_ = range(1, COUNTS[s] + 1)
        missing = [a for a in ayahs_ if (s, a) not in found]
        bad = [a for a in ayahs_ if (s, a) in found and B.squeezed(found[(s, a)][3])]
        if missing or bad:
            dropped[s] = f'missing {len(missing)}, squeezed {len(bad)}'
            continue
        seq = ([(s, 0)] if (s, 0) in found else []) + [(s, a) for a in ayahs_]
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
                    # A word cut off by the ayah's start keeps 1 ms (never ends before it starts).
                    flat += [k + 1, round(t + max(0, x - st)), round(t + min(ms, max(y - st, max(0, x - st) + 1)))]
                ayahs.append([u[1], round(t), round(t + ms), flat])
            t += ms
        # A surah stitched from two recordings must change source on a pause (a cut inside a
        # held note is heard). One recording plays untouched: readers may join ayahs (vasl)
        # without a pause, which is not an error (Çollak in Juz Amma, checked 2026-12-09).
        if len(set(paths)) > 1:
            surah_rows, t2 = [], 0
            for c in chunks:
                ms = len(c) / 2 * 1000 / RATE
                surah_rows.append((None, t2, t2 + ms, None, None))
                t2 += ms
            if not B.on_pauses(b''.join(chunks), surah_rows):
                dropped[s] = 'source change off a pause'
                continue
        dest = os.path.join(online, f'{s:03d}.opus')
        if not os.path.exists(dest):
            A.encode(B.matched(chunks, paths), dest, A.KBPS_ONLINE)
        clips.append({'s': s, 'from': 1, 'to': COUNTS[s], 'file': None, 'url': None, 'download': True,
                      'offset': 0, 'basmalaEnd': bend, 'ayahs': ayahs})
    module = os.path.join(HERE, 'cache', 'modules', f'{rid}.json')
    json.dump({'id': rid, 'tr': cfg['tr'], 'en': cfg['en'], 'clips': clips}, open(module, 'w'),
              ensure_ascii=False, separators=(',', ':'))
    size = sum(os.path.getsize(os.path.join(online, f)) for f in os.listdir(online))
    print(f'{rid}: {len(clips)} surahs, online files {size / 1e6:.0f} MB; dropped {dropped}', flush=True)


if __name__ == '__main__':
    for rid in sys.argv[1:] or list(SETS):
        build(rid)
