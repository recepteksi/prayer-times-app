#!/usr/bin/env python3
"""Turkish meal from Diyanet's "Kur'ân-ı Kerîm Meâli" PDF (Kur'an Yolu meal, 2020, 8th
printing; the owner's copy) into quran_sync's text files (field "tr").

The PDF's text (pdftotext -layout): per page the ayahs sit at the page's leftmost
column ("12. text…", continued at the same column); surah intros, the basmala,
footnotes and page furniture are indented further or recognisable. Footnote marks
(a number glued to a word) are dropped; words split at a line end are joined.
A translation over two ayahs ("183-184.") is given to both. Every surah must come
out with its exact ayah count, or nothing is written.

    python3 tool/quran/meal_pdf.py ~/Downloads/Download.pdf          # check only
    python3 tool/quran/meal_pdf.py ~/Downloads/Download.pdf --write  # update s###.json
"""
import collections, json, os, re, subprocess, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
QDIR = os.path.join(ROOT, '../quran_sync/assets/quran')
HEADER = re.compile(r'S\s*Û\s*R\s*E\s*S\s*İ\s*$')  # running page title "2. BAKARA SÛRESİ"
FOOT = re.compile(r'^\s*\d+\s{2,}\S')  # "1   Yirmi dokuz sûrenin…" (no dot after the number)
START = re.compile(r'^(\s*),?(\d+)(?:-(\d+))?\.\s+(\S.*)$')


def pages(pdf):
    txt = subprocess.run(['pdftotext', '-layout', pdf, '-'], capture_output=True, text=True, check=True).stdout
    return txt.split('\f')


def body_lines(page):
    """Lines at the page's ayah column (most common indent of ayah starts)."""
    lines = [l for l in page.split('\n') if 'indd' not in l and l.strip() and not HEADER.search(l)]
    indents = collections.Counter(len(m[1]) for m in map(START.match, lines) if m and int(m[2]) < 300)
    if not indents:
        return []
    col = indents.most_common(1)[0][0]
    out = []
    for l in lines:
        if FOOT.match(l):
            break  # the footnotes fill the rest of the page
        if abs((len(l) - len(l.lstrip())) - col) <= 1:
            out.append(l.strip())
    return out


def parse(pdf, counts):
    """{surah: {ayah: text}} in reading order (a new surah when numbering restarts)."""
    out, surah, cur = {}, 0, None
    for page in pages(pdf)[3:]:  # cover, imprint, title
        for l in body_lines(page):
            m = START.match(l)
            if m:
                a, b = int(m[2]), int(m[3] or m[2])
                last = max(out.get(surah, {0: ''}))
                if a == 1 or (surah and a != last + 1):
                    if a != 1:
                        raise SystemExit(f'{surah}: ayah {a} after {last}: "{l[:60]}"')
                    surah += 1
                    out[surah] = {}
                cur = [a, b, m[4]]
                for x in range(a, b + 1):
                    out[surah][x] = cur
            elif cur is not None:
                t = cur[2]
                cur[2] = t[:-1] + l if t.endswith('-') and t[-2:-1].isalpha() else t + ' ' + l
    return {s: {a: clean(v[2]) for a, v in ayahs.items()} for s, ayahs in out.items()}


def clean(t):
    t = re.sub(r'(?<=[^\s\d(/\-–])\d+(?=[\s,.;:!?…)”’]|$)', '', t)  # footnote marks
    t = re.sub(r'(?<=[;,.:!?…”])\s+\d+\s*$', '', t)  # a mark set apart ("On geceye;   1")
    t = re.sub(r'\s+', ' ', t).strip()
    return t.replace('’', "'").replace('‘', "'")


def main():
    pdf = sys.argv[1]
    counts = {s['n']: s['ayahs'] for s in json.load(open(os.path.join(QDIR, 'surahs.json')))}
    meal = parse(pdf, counts)
    bad = [(s, len(meal.get(s, {})), counts[s]) for s in counts if sorted(meal.get(s, {})) != list(range(1, counts[s] + 1))]
    print(f'surahs {len(meal)}, ayahs {sum(len(v) for v in meal.values())} of {sum(counts.values())}')
    if bad:
        raise SystemExit(f'count mismatch (surah, got, want): {bad[:20]}')
    left = [(s, a, t) for s in meal for a, t in meal[s].items() if re.search(r'\d', t)]
    print(f'ayahs still holding digits (check by eye): {len(left)}')
    for s, a, t in left[:40]:
        print(f'  {s}:{a} {t[:110]}')
    if '--write' in sys.argv:
        for s in counts:
            p = os.path.join(QDIR, f's{s:03d}.json')
            d = json.load(open(p))
            for x in d['ayahs']:
                x['tr'] = meal[s][x['a']]
            json.dump(d, open(p, 'w'), ensure_ascii=False, separators=(',', ':'))
        print('written')


if __name__ == '__main__':
    main()
