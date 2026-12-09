"""Builds the day list for assets/data/daily.json from an OCR of Diyanet's
"Din Görevlisi ile 365 Gün" (a scanned PDF, no text layer).

Steps (work dir WORK, outside the repo):
  1. pdftoppm -r 200 -gray -png book.pdf WORK/pdf/all/p
  2. swiftc -O ocr.swift -o ocr
     ./ocr tr-TR,ar-SA WORK/pdf/all/*.png > WORK/pdf/ocr_tr.tsv   (text)
     ./ocr ar-SA       WORK/pdf/all/*.png > WORK/pdf/ocr_ar.tsv   (only to locate Arabic lines)
  3. Tanzil Uthmani text (txt-2, "sura|aya|text") at WORK/quran/quran-uthmani.txt
  4. python3 build_daily.py WORK WORK/daily_raw.json
Then wrap the list as {"source", "quranText", "tanzilNotice", "days"} (see docs/DECISIONS.md).
Turkish strings below are data corrections, not UI text.
"""
import json, re, sys, unicodedata, collections

S = sys.argv[1]
TR, AR, QURAN, OUT = f'{S}/pdf/ocr_tr.tsv', f'{S}/pdf/ocr_ar.tsv', f'{S}/quran/quran-uthmani.txt', sys.argv[2]

def rows(path):
    for line in open(path, encoding='utf-8'):
        p = line.rstrip('\n').split('\t')
        if len(p) == 5:
            yield p[0], float(p[1]), float(p[2]), float(p[3]), p[4]

def page_no(f): return int(re.search(r'(\d+)', f).group(1))

# Arabic lines (positions) from the Arabic-only pass.
arabic_y = collections.defaultdict(list)
try:
    for f, y, x0, x1, t in rows(AR):
        letters = [c for c in t if c.isalpha()]
        ar = sum(1 for c in letters if '؀' <= c <= 'ۿ')
        if letters and ar / len(letters) > .6 and len(letters) >= 4:
            arabic_y[f].append(y)
except FileNotFoundError:
    pass

def norm(t):
    t = unicodedata.normalize('NFKD', t.lower())
    return re.sub(r'[^a-z]', '', t.replace('ı', 'i'))

def kind(t):
    if len(t.strip()) > 32: return None  # headers are short lines
    n = norm(t)
    if n.startswith('ayetikerime') or n.startswith('ayet1kerime') or n.startswith('ayetkerime'): return 'verse'
    if n.startswith('hadisiserif') or n.startswith('hadisserif'): return 'hadith'
    raw = t.strip().rstrip(':').strip()
    if norm(raw) == 'dua' and len(raw) <= 4: return 'dua'
    if norm(raw) in ('fetva', 'retva', 'fetua'): return 'fetva'
    return None

LATIN_OK = re.compile(r"^[A-Za-zÇĞİÖŞÜçğıöşüÂâÎîÛûÊêÁáÍíÓóÚúÄäËë0-9\s\.,;:!?\"'’‘“”()\[\]/\-–—…*&%+=]+$")

lines = []  # (page, y, x0, text, section-kind or None)
for f, y, x0, x1, t in rows(TR):
    pg = page_no(f)
    if pg < 29: continue
    if y < 0.1 and (t.upper() == t or 'GÖREVLİ' in t.upper()): continue  # running header
    if y > 0.93 and len(t) < 8: continue                                # page number
    if re.fullmatch(r'[\dIVXLC\s\.]+', t): continue  # stray numbers
    if any(abs(y - ay) < 0.009 for ay in arabic_y.get(f, [])): continue
    lines.append((pg, y, x0, x1, t, kind(t)))

# Split into days at each verse header.
days, cur, sec = [], None, None
for pg, y, x0, x1, t, k in lines:
    if k == 'verse':
        title = [l[4] for l in lines if l[0] == pg and l[1] < y and l[4].upper() == l[4]
                 and sum(c.isalpha() for c in l[4]) > 2 and not re.search(r'G[ÜUŨ]N\b', l[4])]
        cur = {'page': pg, 'title': ' '.join(title), 'verse': [], 'hadith': [], 'dua': [], 'fetva': []}
        days.append(cur); sec = 'verse'; continue
    if cur is None: continue
    if k: sec = k; continue
    cur[sec].append((pg, y, x0, x1, t))

def junk(t):
    t = re.sub('[ẠỊạịằẰăặ_]', '"', t)
    toks = t.split()
    letters = [c for c in t if c.isalpha()]
    if len(letters) < 3 and not re.search(r'\d', t): return True
    if len(toks) >= 3 and sum(len(x) for x in toks) / len(toks) < 2.6: return True
    odd = sum(1 for c in t if not (LATIN_OK.match(c) or (c.isalpha() and 'LATIN' in unicodedata.name(c, ''))))
    return odd > 2 or odd / max(len(t), 1) > .1

import collections as _c
VOCAB = _c.Counter()
def trlower(w): return w.replace('I', 'ı').replace('İ', 'i').lower()
for _, _, _, _, t in rows(TR):
    for w in re.findall(r"[^\W\d_]+", t):
        VOCAB[trlower(w)] += 1

def skeleton(w):
    return trlower(w).translate(str.maketrans('şğçöüıâîûęąé', 'sgcouiaiuaae'))
SKEL = {}
for w, n in VOCAB.items():
    k = skeleton(w)
    if n > SKEL.get(k, ('', 0))[1]: SKEL[k] = (w, n)

CAP = {'I': 'İ', 'O': 'Ö', 'U': 'Ü', 'S': 'Ş', 'C': 'Ç', 'G': 'Ğ'}
def fix_word(w):
    w = w.replace('å', 'â').replace('ä', 'â').replace('ů', 'û').replace('Å', 'Â').replace('Ä', 'Â')
    lw = trlower(w)
    best, n = w, VOCAB[lw]
    if w[:1] in CAP:
        v = CAP[w[0]] + w[1:]
        if VOCAB[trlower(v)] > 3 * max(n, 1): best, n = v, VOCAB[trlower(v)]
    if 'ü' in w:
        v = w.replace('ü', 'û')
        if VOCAB[trlower(v)] > 3 * max(n, 1): best, n = v, VOCAB[trlower(v)]
    # Same letters but other diacritics (s/ş, u/ü, i/ı…) and far more common: OCR slip.
    if n <= 1:
        cand, cn = SKEL.get(skeleton(w), ('', 0))
        if cn >= 3 and cand != trlower(w):
            best = (cand[0].upper().replace('I', 'İ') if cand[0] == 'i' else cand[0].upper()) + cand[1:] if w[0].isupper() else cand
    return best

def harmony(word):
    for ch in reversed(word.lower()):
        if ch in 'aıâ': return 'ı'
        if ch in 'eiîê': return 'i'
        if ch in 'ouû': return 'u'
        if ch in 'öü': return 'ü'
    return 'ı'

JUNK = 'ẠỊạịằẰăặ'
NOISE = 'ẠỊạịằẰăặỒồỗỖƠớỚỌ¿®«»•_'
_V = {'û': 'ùúũủůữừứựư', 'â': 'ậầấẫảàáãẩ', 'î': 'ìíĩỉ', 'e': 'èéẽẻę', 'ş': 'ș', 'a': 'ą', 'l': 'ł', 'd': 'ď', 'o': 'ơ'}
VOWELS = str.maketrans({c: k for k, cs in _V.items() for c in unicodedata.normalize('NFC', cs)})
def clean(t):
    t = unicodedata.normalize('NFC', t)
    t = re.sub(r'[“”„]', '"', t); t = re.sub(r'[’‘`´]', "'", t)
    t = t.replace("Ơ'", "O'")
    def noise(m):
        before, run, after, rest = m.group(1), m.group(2), m.group(3), m.group(4)
        if after[:1] == 'i' and after[1:2].isupper(): after = after[1:]
        tail = (after + rest)[:70]
        is_ref = bool(after) and bool(re.search(r'\d', tail)) and rest.endswith(')') and ',' in tail
        if is_ref and after[0].islower():
            after = ('İ' if after[0] == 'i' else after[0].upper()) + after[1:]
            if after == 'Brâhîm': after = 'İbrâhîm'
        if before and is_ref: return before + '" (' + after   # end of quote + start of reference
        if before and not after: return before + '"'
        if not before and after: return '"' + after
        if before and after: return before + ' "' + after
        return ' '
    t = re.sub(r'(\w*?)([' + NOISE + r']+)\s*\(?\s*(\w*)(?=([^()]{0,80}\)?))', noise, t)
    # word + stray "i" before the closing quote: keep whichever form is a real word
    def ending(m):
        w = m.group(1)
        opts = [w + 'i', w, w + 'ir', w + 'r']
        return max(opts, key=lambda o: VOCAB[trlower(o)]) + '"'
    t = re.sub(r'(\w+)i"', ending, t)
    t = re.sub(r'\s+i(?=[A-ZÇĞİÖŞÜÂ][^\s,]*,\s*\d)', '" (', t)   # quote misread as "i"
    t = t.translate(VOWELS)
    t = re.sub(r"(\w+)'([mn])\b", lambda m: m.group(1) + "'" + harmony(m.group(1)) + m.group(2), t)
    t = re.sub(r"[^\W\d_]+", lambda m: fix_word(m.group(0)), t)
    t = re.sub(r'\s+([,.;:!?])', r'\1', t)
    t = re.sub(r'\(\s+', '(', t); t = re.sub(r'\s+\)', ')', t)
    t = re.sub(r'"\s*"', '"', t)
    return re.sub(r'\s+', ' ', t).strip()

_IN = r'(?:[^()]|\([^()]*\))*'
REF_END = re.compile(r'\((' + _IN + r'\d' + _IN + r')\)\.?"?\s*[•.]?\s*$')

def read_block(ls):
    """Lines up to and including the first source reference like (Müslim, Dua, 73)."""
    out = ''
    for (_, _, _, _, t) in ls:
        t = t.strip()
        letters = [c for c in t if c.isalpha()]
        if letters and all(c.isupper() for c in letters) and len(letters) > 3 and '(' not in t:
            continue  # a title from the next day
        if junk(t): continue
        if out.endswith('-') and t[:1].islower():
            out = out[:-1] + t
        else:
            out = (out + ' ' + t) if out else t
        if REF_END.search(clean(out)):
            break
    return clean(out)

def split_ref(text):
    m = REF_END.search(text)
    if not m: return text.strip(), ''
    return text[:m.start()].strip(), m.group(1).strip()

def unquote(t):
    t = t.strip()
    if t.startswith('"') and t.endswith('"') and t.count('"') == 2: t = t[1:-1]
    elif t.startswith('"') and t.count('"') == 1: t = t[1:]
    elif t.endswith('"') and t.count('"') == 1: t = t[:-1]
    return t.strip()

quran = {}
for line in open(QURAN, encoding='utf-8'):
    p = line.rstrip('\n').split('|')
    if len(p) == 3: quran[(int(p[0]), int(p[1]))] = p[2]

def verse_arabic(ref):
    # "Bakara, 2/270" ; "Nisâ, 4/58-59" ; only one sura reference with ≤3 verses
    refs = re.findall(r'(\d{1,3})\s*/\s*(\d{1,3})(?:\s*[-–]\s*(\d{1,3}))?', ref)
    if len(refs) != 1: return None
    s, a, b = int(refs[0][0]), int(refs[0][1]), int(refs[0][2] or refs[0][1])
    if not (1 <= s <= 114) or b < a or b - a > 2: return None
    parts = [quran.get((s, i)) for i in range(a, b + 1)]
    if None in parts: return None
    ar = ' ۝ '.join(parts) if len(parts) > 1 else parts[0]
    return ar if len(ar) <= 420 else None

def first_par(ls):
    """Lines of the first paragraph-ish block: until text that ends with a reference."""
    return [l for l in ls if not junk(l[4])]

toc, last = {}, None
for f, y, x0, x1, t in rows(TR):
    if not (3 <= page_no(f) <= 23) or x0 > .6: continue
    m = re.match(r'^\W*(\d{1,3})\.\s*G\S{1,3}\s+(.*)$', t)
    if m:
        last = int(m.group(1)); toc[last] = m.group(2)
    elif last and t.upper() == t and sum(c.isalpha() for c in t) > 2 and 'GÖREVLİ' not in t and 'İÇİNDEKİLER' not in t:
        toc[last] += ' ' + t
        last = None
    else:
        last = None if not m else last
def toc_title(n):
    t = re.sub(r'[\s.…·]*\d*\s*$', '', toc.get(n, '')).strip()
    t = re.sub(r'\.{2,}.*$', '', t).strip(' .')
    return clean(t)

ODD = re.compile(r'[¿®«»•*#&%\[\]]')
def tidy(t):
    t = ODD.sub('', t)
    t = re.sub(r'\s*"?\s*\(\s*"?\s*$', '', t)      # dangling '" ("' at the end
    t = re.sub(r'^[\s"\'(]+', '', t)
    t = re.sub(r'[\s"\'(]+$', '', t)
    t = re.sub(r'\s+', ' ', t).strip()
    if t and t[-1] not in '.!?': t += '.'
    t = re.sub(r'\b[Iiı]bn\b', 'İbn', t).replace('lâyık-1 ', 'lâyık-ı ')
    t = re.sub(r'([a-zçğıöşüâîû])i (buyurdu|buyurmuştur|dedi|diye)', r'\1" \2', t)  # misread closing quote
    if t.count('"') % 2: t = t.replace('"', '')
    # typographic quotes for the pairs that remain
    parts = t.split('"')
    t = ''.join(p + ('“' if i % 2 == 0 else '”') if i < len(parts) - 1 else p for i, p in enumerate(parts))
    return t

def hadith_quote(t):
    m = re.search(r'(?:buyur\w*|söyle\w*|dedi\w*|derdi|demiştir|sordu|anlatıyor|anlatmaktadır)[^"]{0,40}?:\s*"(.+)$', t) \
        or re.search(r'\b(?:buyurmuştur|buyurdu|buyururdu)\s*:?\s*"?((?=[A-ZÇĞİÖŞÜÂ]).+)$', t)
    if m and len(m.group(1)) > 25: return m.group(1)
    return t

def open_ref(text):
    m = re.search(r'"?\s*\(([A-ZÇĞİÖŞÜÂ][^()"]{3,60})$', text)
    if m and re.search(r'[,\d]', m.group(1)):
        return text[:m.start()].strip(), m.group(1).strip(' ,;') 
    return text, ''

# Checked by hand against the scans (OCR slips the rules above can't decide).
FIXES = [
    (5, 'verse', 'söyledikerinden', 'söylediklerinden'), (8, 'verse', 'kaanlıklardan', 'karanlıklardan'),
    (11, 'dua', 'şetkatle', 'şefkatle'), (14, 'verse', 'krabaya', 'Akrabaya'),
    (15, 'verse', 'gözetleyicidi.', 'gözetleyicidir.'), (18, 'verse', 'Doğürmamış', 'Doğurmamış'),
    (55, 'dua', 'körülüğünden', 'kötülüğünden'), (56, 'dua', 'eylel', 'eyle'), (74, 'verse', 'mağtiret', 'mağfiret'),
    (98, 'hadith', 'taydasız', 'faydasız'), (99, 'verse', 'batlarını', 'biatlarını'),
    (122, 'hadith', 'kazandırıi', 'kazandırır'), (134, 'hadith', 'kıll.', 'kıl.'), (168, 'verse', 'netis', 'nefis'),
    (176, 'hadith', '.. hsan', '... İhsan'), (180, 'hadith', 'etmei', 'etme'), (192, 'verse', 'nlar,', 'Onlar,'),
    (193, 'dua', 'deği.', 'değil.'), (201, 'verse', 'ger şeytandan', 'Eğer şeytandan'),
    (206, 'hadith', 'müsümanlara', 'müslümanlara'), (208, 'verse', 'vardıri', 'vardır'),
    (247, 'hadith', 'Hz. işeden', "Hz. Âişe'den"), (257, 'verse', 'buanlardan', 'bunlardan'),
    (259, 'verse', 'kılındıi', 'kılındı'), (297, 'dua', 'merhametlis.', 'merhametlisisin.'), (310, 'dua', 'açhk', 'açık'),
    (328, 'hadith', 'girecektir!Ey', 'girecektir! Ey'), (334, 'verse', 'sorumluduri', 'sorumludur'),
    (344, 'dua', 'hayırhısını', 'hayırlısını'), (346, 'verse', 'cehennemdi.', 'cehennemdir.'),
    (362, 'verse', 'güahlardan', 'günahlardan'), (300, 'verse', 'sırt', 'sırf'), (282, 'verse', 'O, İstediğiniz', 'O, istediğiniz'), (225, 'verse', 'beraber yazı.', 'beraber yaz.'), (211, 'verse', '497 Şüphesiz', 'Şüphesiz'),
    (37, 'dua', ' i AREFE GÜNÜNÜN FAZİLET ve ÖNEMİ.', '.'), (127, 'hadith', ' HAYIR ve ŞER ', ' '),
    (42, 'verse', "öldüreceğim“ demişti. Öteki, ”Allah", "öldüreceğim' demişti. Öteki, 'Allah"),
    (42, 'verse', 'kabul eder“ demişti.”Mâide,5/27).', "kabul eder' demişti."),
    (247, 'hadith', '(s.a.s.)“Kurbandan ne kaldı\'', '(s.a.s.) “Kurbandan ne kaldı?”'),
    (247, 'hadith', '(r.a.) ”yalnızca', '(r.a.) “Yalnızca'), (363, 'verse', 'V1 cAllah', 'Allah'),
]

# Whole entries whose layout confused the reader (checked against the scans).
OVERRIDES = {
    (41, 'dua'): ("Allah'ım! Senden hayırlı olan işleri yapmayı, aklın ve dinin çirkin gördüğü şeyleri terk etmeyi ve fakirlerin sevgisini istiyorum.", "İmam Mâlik, Duâ, No: 508"),
    (183, 'dua'): ("Allah'ım, doğru yoldan sapmaktan ve saptırılmaktan, kaymaktan ve kaydırılmış olmaktan, haksızlık etmekten ve haksızlığa uğramaktan, saygısızlık etmekten ve saygısızlığa uğramaktan sana sığınırım.", "Tirmizî, Deavât, 35; Ebû Dâvûd"),
    (328, 'dua'): ("Rabbim! Beni Sana çok şükreden, Seni çok zikreden, Senden çok korkan, Sana itaat eden, Sana saygı gösteren, Sana yönelen ve tövbe eden kimse yap.", "Tirmizî, De'avât, 114; İbn Hibbân, Ed'iye, No: 947"),
}

def names(t):
    """Common names whose û/â the scan turned into ü/ä."""
    t = re.sub(r'\bRes[üu]l(ullah|allah|ü|u|e)', lambda m: 'Resûl' + ('ü' if m.group(1) in ('ü', 'u') else m.group(1)), t)
    t = re.sub(r'\bEb[üuù]\b', 'Ebû', t)
    t = re.sub(r'\bD[âa]v[üu]d', 'Dâvûd', t)
    t = re.sub(r"\b(Hüreyre|Berze|Ömer|Âişe|Abbâs|Mâlik|Enes)den\b", r"\1'den", t)
    t = re.sub(r"\b(Hüreyre|Berze)nin\b", r"\1'nin", t)
    return t

out, problems = [], []
for i, d in enumerate(days, 1):
    e = {'n': i, 'title': toc_title(i)}
    for key in ('verse', 'hadith', 'dua'):
        txt = read_block(d[key])
        txt = re.sub(r'(?<=[a-zçğıöşüâîû])\s+[iİI]bn (?=[^,()";]{2,30}, [^()";]{1,30}\)$)', '" (İbn ', txt)        # '" (' read as "i" before İbn…
        txt = re.sub(r'\s+i\s?(?=[A-ZÇĞİÖŞÜÂ][^()"]{1,25},\s*\d+/\d+[^()]*\)$)', '" (', txt)
        txt = re.sub(r'\s+i\s?(?=[A-ZÇĞİÖŞÜÂ][^()"]{1,40},\s*[^()"]*\d[^()]*\)\.?$)', '" (', txt)
        txt = re.sub(r'(\w) i (buyurdu|derdi|dedi|diye|buyurmuştur)', r'\1" \2', txt)
        txt = re.sub(r'\s+[iİ]brahim, (?=\d)', '" (İbrâhîm, ', txt)
        txt = re.sub(r'üri brâhîm, ', 'ür" (İbrâhîm, ', txt).replace('dedi iehf, 18/77)', 'dedi." (Kehf, 18/77)')
        txt = re.sub(r"\bAllah(ın|a|tan|ı|la|ım|ıma)\b", r"Allah'\1", txt)
        body, ref = split_ref(txt)
        if not ref: body, ref = open_ref(body)
        if key == 'hadith': body = hadith_quote(body)
        body = tidy(body)
        ref = re.sub(r'\b[Iiı]bn\b', 'İbn', ODD.sub('', ref).strip(' .;,'))
        if not body or (not ref and key != 'dua'): problems.append((i, key, txt))
        for n, k, old, new in FIXES:
            if n == i and k == key:
                if old not in body: print('FIX MISSED', n, k, old, file=sys.stderr)
                body = body.replace(old, new)
        if i == 42 and key == 'verse': ref = 'Mâide, 5/27'
        if not ref and key == 'verse':
            body, ref = open_ref(body.rstrip('.')); body = tidy(body)
        if (i, key) == (144, 'hadith'):
            body, ref = '(' + body.split(' İbn Mâce, Zühd')[0] + '.', 'İbn Mâce, Zühd, 15; İbn Hanbel, II, 353'
        if (i, key) in OVERRIDES: body, ref = OVERRIDES[(i, key)]
        if not ref:   # reference left at the end of the text
            m = re.search(r'\s*"?\s*\(([^()]*\d[^()]*)\)\.?$', body) or re.search(r'\s*"\s*([A-ZÇĞİÖŞÜÂ][^()"]{1,30}\d)\)\.?$', body)
            if m: body, ref = body[:m.start()].rstrip(' "') + '.', m.group(1)
        if (i, key) in ((68, 'dua'), (235, 'dua')):
            body, ref = re.split(r'sığınıyorum\S*\s+Hâkim', body)[0] + 'sığınıyorum.', "Hâkim, De'avât, No: 1914; İbn Hibbân, Ed'iye, No: 869"
        if (i, key) == (134, 'verse'): body = body.replace(' Ankebût; 17).', '.')
        if (i, key) == (272, 'verse'): body = re.sub(r'\s*"?\s*Kehf 18/30\)\.?$', '.', body)
        if (i, key) == (134, 'verse'): ref = 'Ankebût, 29/17'
        if (i, key) == (272, 'verse'): ref = 'Kehf, 18/30'
        body = body.replace('(s.a.s.\'in', "(s.a.s.)'in")
        # a ")" the scan lost before the final full stop
        if body.count('(') == body.count(')') + 1 and body[-1:] in '.!?': body = body[:-1] + ')' + body[-1]
        body = body.replace('(s.a.s.\'in', "(s.a.s.)'in").replace('.(etbau', '. (etbau')
        # quote started inside a parenthesis: "(Nazar'dan) …" lost its "("
        if re.match(r'^[^()]*\)', body): body = '(' + body
        body, ref = names(body), names(ref)
        ref = re.sub(r'\s*/\s*', '/', ref); ref = re.sub(r',(?=\S)', ', ', ref); ref = re.sub(r'\s+', ' ', ref).strip()
        body = body.replace("Allah'im", "Allah'ım")
        p = {'tr': body, 'ref': ref}
        if key == 'verse':
            ar = verse_arabic(ref)
            if ar: p['ar'] = ar
        e[key] = p
    out.append(e)

print('days', len(days), 'problems', len(problems), file=sys.stderr)
for p in problems[:int(sys.argv[3]) if len(sys.argv)>3 else 40]: print(p[0], p[1], "…"+p[2][-90:], file=sys.stderr)
gaps = [(days[i]['page'] - days[i-1]['page'], i+1) for i in range(1, len(days)) if days[i]['page'] - days[i-1]['page'] not in (2, 4)]
print('page gaps', gaps[:30], file=sys.stderr)
json.dump(out, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
