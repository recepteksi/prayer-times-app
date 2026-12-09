#!/usr/bin/env python3
"""Downloads the Quran data quran_sync is built from, into tool/quran/cache/ (one-time, cached).
  text:    api.quran.com v4 verses by chapter: Uthmani words + Diyanet (77) + Saheeh Intl (20)
  timings: api.quran.com v4 chapter_recitations/<reciter>/<ch>?segments=true (word timings, ms)
  audio:   the chapter MP3 those timings belong to (download.quranicaudio.com/qdc/...)
Polite: one request at a time with a pause; stops at the first 403/429.
Usage: fetch_data.py text | timings <reciterId...> | audio <reciterId> <chapter...>
"""
import json, os, sys, time, urllib.request, urllib.error

API = 'https://api.quran.com/api/v4'
CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cache')
UA = {'User-Agent': 'quran-sync-builder/1.0'}

def get(url, dest, binary=False):
    if os.path.exists(dest):
        return open(dest, 'rb' if binary else 'r').read()
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120) as r:
            data = r.read()
    except urllib.error.HTTPError as e:
        if e.code in (403, 429):
            sys.exit(f'STOP: HTTP {e.code} from {url} (Retry-After: {e.headers.get("Retry-After")})')
        raise
    with open(dest + '.part', 'wb') as f:
        f.write(data)
    os.replace(dest + '.part', dest)
    time.sleep(0.4)
    return data if binary else data.decode()

def text():
    for ch in range(1, 115):
        page = 1
        while page:
            url = (f'{API}/verses/by_chapter/{ch}?words=true&word_fields=text_uthmani&fields=text_uthmani'
                   f'&translations=77,20&per_page=50&page={page}')
            d = json.loads(get(url, f'{CACHE}/text/{ch}_{page}.json'))
            page = d['pagination']['next_page']
        print('text', ch, end='\r')
    print()

def timings(reciters):
    for rid in reciters:
        for ch in range(1, 115):
            get(f'{API}/chapter_recitations/{rid}/{ch}?segments=true', f'{CACHE}/timings/{rid}/{ch}.json')
            print('timings', rid, ch, end='\r')
    print()

def audio(rid, chapters):
    for ch in chapters:
        t = json.load(open(f'{CACHE}/timings/{rid}/{ch}.json'))['audio_file']
        get(t['audio_url'], f'{CACHE}/audio/{rid}/{ch}.mp3', binary=True)
        print('audio', rid, ch, end='\r', flush=True)
    print()

if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'text': text()
    elif cmd == 'timings': timings([int(x) for x in sys.argv[2:]])
    elif cmd == 'audio': audio(int(sys.argv[2]), [int(x) for x in sys.argv[3:]])
