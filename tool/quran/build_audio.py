#!/usr/bin/env python3
"""Cache (chapter MP3s + QDC word timings) → the app's bundled recitations:
   assets/quran_audio/index.json  +  assets/quran_audio/<reciter>/<surah>_<from>_<to>.opus

Each reciter is bundled either for the passages in tool/quran/parts.txt ("parts": the
ranges merged into one clip per stretch of a surah) or for the whole Quran ("full":
one clip per surah). Clips are mono Ogg Opus; their timings stay on the original
chapter timeline (`offset` = where the clip starts), so the web version can play the
same clip from the chapter's online URL instead.

The recordings put the opening basmala inside word 1 of ayah 1; the pause after it is
found with ffmpeg's silencedetect, giving `basmalaEnd` (the screen shows the basmala
first, then highlights the real first word).

Usage: tool/quran/build_audio.py            (uses RECITERS below)
Needs: tool/quran/fetch_data.py timings <qdc ids> and audio <qdc id> <surahs> first.
"""
import json, os, re, shutil, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from plan import CACHE, COUNTS, merged, parts, timings

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
OUT = os.path.join(ROOT, 'assets', 'quran_audio')
# Speech-grade mono Opus, bitrate capped (plain VBR overshoots ~25 % on recitation):
# the whole Quran at 24 kbps (~320 MB per reciter), passages at 32 kbps.
KBPS = {'full': int(os.environ.get('QURAN_KBPS_FULL', '24')), 'parts': int(os.environ.get('QURAN_KBPS_PARTS', '32'))}

# Known reciters. qdc = quran.com recitation id.
KNOWN = {
    'alafasy': {'qdc': 7, 'tr': 'Mişârî Râşid el-Afâsî', 'en': 'Mishary Rashid Alafasy'},
    'husary': {'qdc': 6, 'tr': 'Mahmûd Halîl el-Husarî', 'en': 'Mahmoud Khalil Al-Husary'},
    'abdulbaset': {'qdc': 2, 'tr': 'Abdulbâsıt Abdussamed', 'en': 'AbdulBaset AbdulSamad'},
    'minshawi': {'qdc': 9, 'tr': 'Muhammed Sıddîk el-Minşâvî', 'en': 'Mohamed Siddiq al-Minshawi'},
    'sudais': {'qdc': 3, 'tr': 'Abdurrahman es-Sudeys', 'en': 'Abdur-Rahman as-Sudais'},
}
TURKISH = {'altikulac', 'bicer', 'collak', 'topcuoglu', 'sehitoglu'}  # listed first, whatever else is added
# What goes into the app: "id:mode,..." with mode "parts" (parts.txt only) or "full" (all 114 surahs).
# Owner (2026-12-05): start with one reciter, passages only.
# Owner (2026-12-05): Altıkulaç is the default (module, passages bundled); Afâsî downloads.
# Owner 2026-12-10: every reader on the Drive goes in; the Arabic ones are downloads
# (our Opus copies), after the Turkish readers.
BUNDLE = os.environ.get('QURAN_RECITERS', 'alafasy:online,husary:online,minshawi:online')
RECITERS = [{'id': i, 'mode': m, **KNOWN[i]} for i, m in (x.split(':') for x in BUNDLE.split(',') if x)]


def basmala_end(mp3, word1_end_ms):
    """End of the pause after the basmala (ms), inside word 1's span; None if not found."""
    r = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-t', str(word1_end_ms / 1000), '-i', mp3,
                        '-af', 'silencedetect=noise=-35dB:d=0.25', '-f', 'null', '-'],
                       capture_output=True, text=True)
    ends = [float(x) * 1000 for x in re.findall(r'silence_end: ([\d.]+)', r.stderr)]
    # The basmala lasts a few seconds; take the last pause that ends 2 s in or later
    # and well before the end of word 1.
    ends = [e for e in ends if 2000 <= e <= word1_end_ms - 400]
    return int(ends[-1]) if ends else None


def clean_ayahs(ts):
    """Makes a chapter's ayah times and word segments agree (the source has slips:
    an ayah listed as 0.1 s long, words timed inside the neighbouring ayah). Word
    segments outside the gap between the neighbours are dropped; each ayah then spans
    its own words. Returns {ayah: [start, end, flat word triples]}."""
    ns = sorted(ts)
    out = {}
    for i, n in enumerate(ns):
        t = ts[n]
        # Bounds from the neighbours' own words (their listed times can be off).
        def segs_of(m):
            return sorted((x for x in (ts[m].get('segments') or []) if len(x) == 3 and x[2] >= x[1]), key=lambda x: x[1])
        prev = segs_of(ns[i - 1]) if i else []
        nxt = segs_of(ns[i + 1]) if i + 1 < len(ns) else []
        lo = (max(x[2] for x in prev) if prev else ts[ns[i - 1]]['timestamp_to']) - 300 if i else 0
        hi = (nxt[0][1] if nxt else ts[ns[i + 1]]['timestamp_from']) + 300 if i + 1 < len(ns) else float('inf')
        segs = sorted((x for x in (t.get('segments') or []) if len(x) == 3 and x[2] >= x[1]), key=lambda x: x[1])
        segs = [x for x in segs if x[1] >= lo and x[2] <= hi]
        start, end = t['timestamp_from'], t['timestamp_to']
        if segs:
            start = max(lo, min(start, segs[0][1]))
            end = max(end, max(x[2] for x in segs))
        out[n] = [start, max(end, start + 1), [v for x in segs for v in x]]
    # An ayah ends where the next one starts (the screen switches there anyway).
    for i, n in enumerate(ns[:-1]):
        nxt = out[ns[i + 1]][0]
        if nxt > out[n][0]:
            out[n][1] = min(out[n][1], nxt)
    return out


def encode(mp3, dest, kbps, piece=()):
    """[mp3] (or a [piece] of it: -ss, -to) as mono Opus, louder and even (TV speakers are
    weak): -14 LUFS, peaks capped at -1 dBTP. Decoded by its own process first: where a file
    changes between mono and stereo, ffmpeg restarts its filters and loudnorm loses the
    three seconds it holds (surahs 6 and 26 of husary, found 2026-12-22)."""
    raw = subprocess.Popen(['ffmpeg', '-v', 'error', *piece, '-i', mp3, '-ac', '1', '-ar', '48000', '-f', 's16le', '-'],
                           stdout=subprocess.PIPE)
    subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-f', 's16le', '-ar', '48000', '-ac', '1', '-i', '-',
                    '-af', 'loudnorm=I=-14:TP=-1:LRA=11', '-ar', '48000', '-c:a', 'libopus', '-b:a', f'{kbps}k',
                    '-application', 'audio', '-vbr', 'constrained', dest], stdin=raw.stdout, check=True)
    raw.stdout.close()
    if raw.wait():
        raise RuntimeError(f'{mp3} could not be decoded')


def clip_entry(rid, rec_id, s, a, b, kbps, stream=False):
    af = timings(rid, s)
    ts = {int(t['verse_key'].split(':')[1]): t for t in af['timestamps']}
    mp3 = f'{CACHE}/audio/{rid}/{s}.mp3'
    start = 0 if a == 1 else ts[a]['timestamp_from']
    end = ts[b]['timestamp_to']
    clean = clean_ayahs(ts)
    # Gaps in quran.com's word timings, filled by our aligner (tool/quran/patch_qdc.py).
    pf = os.path.join(CACHE, 'patches', f'{rec_id}.json')
    for n, v in (json.load(open(pf)).get(str(s), {}) if os.path.exists(pf) else {}).items():
        clean[int(n)] = v
    # Whole milliseconds (the source has a few fractional times; the app reads ints).
    ayahs = [[n, round(clean[n][0]), round(clean[n][1]), [round(x) for x in clean[n][2]]] for n in range(a, b + 1)]
    bend = None
    if a == 1 and s not in (1, 9) and ayahs[0][3]:
        bend = basmala_end(mp3, ayahs[0][3][2])
        if bend:
            ayahs[0][1] = bend
            ayahs[0][3][1] = max(ayahs[0][3][1], bend)
    if stream:  # online only: the whole chapter from its URL, nothing bundled
        return {'s': s, 'from': a, 'to': b, 'file': None, 'url': af['audio_url'], 'offset': 0,
                'basmalaEnd': bend, 'ayahs': ayahs}
    name = f'{rec_id}/{s:03d}_{a:03d}_{b:03d}.opus'
    dest = os.path.join(OUT, name)
    if not os.path.exists(dest):
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        encode(mp3, dest + '.tmp.opus', kbps, ['-ss', f'{start / 1000:.3f}', '-to', f'{(end + 400) / 1000:.3f}'])
        os.replace(dest + '.tmp.opus', dest)
    return {'s': s, 'from': a, 'to': b, 'file': name, 'url': af['audio_url'], 'offset': start,
            'basmalaEnd': bend, 'ayahs': ayahs}


MODULES = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cache', 'modules')
ONLINE = os.path.join(ROOT, 'build', 'quran_online')


DRIVE_URL = 'https://drive.usercontent.google.com/download?id={}&export=download&confirm=t'


def hosted(rid):
    """surah → (URL, bytes) of our own copy on the owner's Drive (public), from
    cache/modules/<id>_drive.json written by tool/quran/drive_voices.sh. Only files
    identical to build/quran_online/<id>/ count (a stale upload is never used)."""
    import hashlib
    f = os.path.join(MODULES, f'{rid}_drive.json')
    out = {}
    for s, v in (json.load(open(f)) if os.path.exists(f) else {}).items():
        local = os.path.join(ONLINE, rid, (s if s.startswith('asr_') else f'{int(s):03d}') + '.opus')
        if os.path.exists(local) and hashlib.md5(open(local, 'rb').read()).hexdigest() == v['md5']:
            out[s] = (DRIVE_URL.format(v['id']), v['bytes'])
        else:
            print(f'{rid} {s}: Drive copy differs from the local build, not used')
    return out


def online_copy(rec_id, qdc, s):
    """Our 24 kbps Opus copy of a chapter (same timeline), to host for download."""
    dest = os.path.join(ONLINE, rec_id, f'{s:03d}.opus')
    if not os.path.exists(dest):
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        encode(f'{CACHE}/audio/{qdc}/{s}.mp3', dest + '.tmp.opus', 24)
        os.replace(dest + '.tmp.opus', dest)
    return dest


def main():
    wanted = set()
    specs = [l.split('!')[0].strip() for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'parts.txt'))]
    index = {'passages': [x for x in specs if x and not x.startswith('#')], 'reciters': []}
    # Voice modules built elsewhere (tool/quran/build_altikulac.py), default first.
    for f in sorted(os.listdir(MODULES)) if os.path.isdir(MODULES) else []:
        if f.endswith('.json') and '_' not in f:  # <id>.json; not <id>_drive.json
            m = json.load(open(os.path.join(MODULES, f)))
            urls = hosted(m['id'])
            for c in m['clips']:
                if c.get('download'):
                    c['url'], c['bytes'] = urls.get(c.get('passage') or str(c['s']), (None, None))
            # A voice not yet on Drive stays out (nothing to play or download).
            m['clips'] = [c for c in m['clips'] if c.get('url') or c.get('file')]
            if not m['clips']:
                print(m['id'], 'not hosted yet: left out')
                continue
            wanted.update(c['file'] for c in m['clips'] if c.get('file'))
            index['reciters'].append(m)
            print(m['id'], len(m['clips']), 'clips (module)')
    for r in RECITERS:
        if r['mode'] == 'online':
            # Nothing bundled: every surah downloads to the device (or streams). Our own
            # Opus copy once it is hosted, else the original chapter file.
            urls = hosted(r['id'])
            def entry(n, r=r, urls=urls):
                c = clip_entry(r['qdc'], r['id'], n, 1, COUNTS[n], 0, stream=True)
                c['download'] = True
                if str(n) not in urls:
                    # Not hosted by us (owner 2026-12-05: Arabic readers on trial): the
                    # source's own MP3 (constant bitrate, so seeking is exact); size from our copy.
                    c['bytes'] = os.path.getsize(f"{CACHE}/audio/{r['qdc']}/{n}.mp3")
                if str(n) in urls:
                    # Devices download our Opus copy; browsers keep the original MP3
                    # (every browser plays MP3; Opus not in older Safari).
                    c['webUrl'] = c['url']
                    c['url'], c['bytes'] = urls[str(n)]
                return c
            from concurrent.futures import ThreadPoolExecutor
            with ThreadPoolExecutor(max_workers=6) as pool:
                clips = list(pool.map(entry, COUNTS))
            print(r['id'], len(clips), 'clips (online)')
            index['reciters'].append({'id': r['id'], 'tr': r['tr'], 'en': r['en'], 'mode': 'online', 'clips': clips})
            continue
        ranges = ([(s, 1, n) for s, n in COUNTS.items()] if r['mode'] == 'full'
                  else merged([x for rs in parts() for x in rs]))
        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(max_workers=6) as pool:
            clips = list(pool.map(lambda x: clip_entry(r['qdc'], r['id'], *x, KBPS[r['mode']]), ranges))
        wanted.update(c['file'] for c in clips)
        if r['mode'] == 'parts':
            # Every surah also as an online clip: the whole Quran plays when the TV (or the
            # web version) is online; the bundled passages still play offline.
            with ThreadPoolExecutor(max_workers=6) as pool:
                clips += list(pool.map(lambda n: clip_entry(r['qdc'], r['id'], n, 1, COUNTS[n], 0, stream=True), COUNTS))
        print(r['id'], len(clips), 'clips')
        index['reciters'].append({'id': r['id'], 'tr': r['tr'], 'en': r['en'], 'mode': r['mode'], 'clips': clips})
    # Owner (2026-12-05): Turkish reciters always come first in the list.
    # The first one is the default and stands in for parts another reciter lacks.
    index['reciters'].sort(key=lambda r: (r['id'] not in TURKISH, r['id'] != 'altikulac'))
    # Drop clips (and reciter folders) no longer wanted.
    for d, _, files in os.walk(OUT):
        for f in files:
            rel = os.path.relpath(os.path.join(d, f), OUT)
            if f.endswith('.opus') and rel not in wanted:
                os.remove(os.path.join(d, f))
    for d in os.listdir(OUT):
        if os.path.isdir(os.path.join(OUT, d)) and not os.listdir(os.path.join(OUT, d)):
            os.rmdir(os.path.join(OUT, d))
    json.dump(index, open(os.path.join(OUT, 'index.json'), 'w'), ensure_ascii=False, separators=(',', ':'))
    # Allow-list for the web proxy site/api/voice.js (Drive ids of the voice files).
    ids = sorted({re.search(r'id=([\w-]+)', c['url'])[1] for r in index['reciters'] for c in r['clips']
                  if c.get('url') and 'drive.usercontent' in c['url']})
    json.dump(ids, open(os.path.join(ROOT, 'site', 'api', '_voice_ids.json'), 'w'))
    print(len(ids), 'voice files allowed in site/api/voice.js')
    total = sum(os.path.getsize(os.path.join(d, f)) for d, _, fs in os.walk(OUT) for f in fs)
    print(f'assets/quran_audio: {total / 1e6:.0f} MB')


if __name__ == '__main__':
    main()
