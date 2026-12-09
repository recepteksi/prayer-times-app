#!/usr/bin/env python3
"""Matches the owner's aşr recordings (USB "ismail biçer aşırlar") to the passage list
(Okunacak): "İsmail Biçer - Ali İmran 15-19.mp3" → 3:15-19. Prints the matches and
what is left over; build_bicer.py uses passages().
"""
import glob, json, os, re, unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
USB = os.environ.get('QURAN_BICER_DIR', '/Volumes/ESD-USB')


def norm(x):
    x = unicodedata.normalize('NFC', x).replace('İ', 'i').replace('I', 'ı').lower()
    x = x.translate(str.maketrans('ıçğöşüâîû', 'icgosuaiu'))
    x = unicodedata.normalize('NFKD', x)
    return ''.join(c for c in x if not unicodedata.combining(c))


SURAHS = {norm(s['tr']).replace("'", '').replace('-', ''): s['n']
          for s in json.load(open(os.path.join(ROOT, '../quran_sync/assets/quran/surahs.json')))}
ALIAS = {'aliimran': 3, 'azhap': 33, 'azhab': 33, 'ahzab': 33, 'hucurat': 49, 'enam': 6, 'mumin': 40, 'gafir': 40,
         'hacc': 22, 'hac': 22, 'ihsan': 76, 'insan': 76, 'yasin': 36, 'yasini': 36, 'saf': 61, 'tur': 52, 'nur': 24,
         'sura': 42, 'casiye': 45, 'ahkaf': 46, 'secde': 32, 'mumtehine': 60, 'zumer': 39, 'zuhruf': 43,
         'enbiya': 21, 'kasas': 28, 'mucadele': 58, 'hasr': 59, 'duha': 93, 'leyl': 92, 'fecr': 89, 'tin': 95}


def surah_of(word):
    w = word.replace("'", '').replace('-', '')
    return ALIAS.get(w) or SURAHS.get(w)


def parse(name):
    """[(surah, from, to)] named in a file name, in order; [] if unclear."""
    base = re.sub(r'\[[^\]]*\]|\([^)]*\)', ' ', os.path.splitext(name)[0])
    toks = re.findall(r"[^\W\d_]+|\d+", norm(base))
    out, s, i = [], None, 0
    # "ali imran" is two words
    toks = [('aliimran' if t == 'ali' and k + 1 < len(toks) and toks[k + 1] == 'imran' else t)
            for k, t in enumerate(toks) if not (t == 'imran' and k and toks[k - 1] == 'ali')]
    while i < len(toks):
        t = toks[i]
        if not t.isdigit() and surah_of(t):
            s = surah_of(t)
        elif t.isdigit() and s:
            a = int(t)
            b = int(toks[i + 1]) if i + 1 < len(toks) and toks[i + 1].isdigit() else a
            if i + 1 < len(toks) and toks[i + 1].isdigit():
                i += 1
            if 0 < a <= b < 300:
                out.append((s, a, b))
            s = None
        i += 1
    return out


def passages():
    """passage spec → best file (cleaned recordings first, then without a video id)."""
    specs = json.load(open(os.path.join(ROOT, 'assets/quran_audio/index.json')))['passages']
    want = {}
    for sp in specs:
        rs = []
        for p in sp.split(','):
            s, r = p.split(':')
            if r == '-':
                return_none = True
            a, b = (r.split('-') + [r])[:2] if r != '-' else (None, None)
            rs.append((int(s), int(a) if a else None, int(b) if b else None))
        want[sp] = rs
    files = [f for f in glob.glob(os.path.join(USB, 'ismail bi*er a*ırlar', '*.mp3')) +
             glob.glob(os.path.join(USB, 'ismail bi*er a*irlar', '*.mp3'))
             if 'bicer' in norm(os.path.basename(f))]
    found = {}
    for f in sorted(set(files)):
        got = parse(os.path.basename(f))
        for sp, rs in want.items():
            if rs == got:
                rank = (0 if 'temizlenmis' in norm(f) else 1, 1 if '[' in f else 0, len(f))
                if sp not in found or rank < found[sp][0]:
                    found[sp] = (rank, f)
    return {sp: f for sp, (_, f) in found.items()}, want


if __name__ == '__main__':
    found, want = passages()
    for sp in want:
        print(f"{sp:<22} {os.path.basename(found[sp]) if sp in found else '-'}")
    print(len(found), 'of', len(want), 'passages have an aşr recording')
