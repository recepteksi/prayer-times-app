#!/usr/bin/env python3
"""tool/quran/cache/text → ../quran_sync/assets/quran/{surahs.json, sNNN.json}.
Words: quran.com Uthmani words (char_type 'word'; pause marks stay attached, so word
numbers match the recitation timings). Meal: Diyanet İşleri (77) and Saheeh Intl (20),
footnote markers removed."""
import html, glob, json, os, re, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
CACHE = os.path.join(HERE, 'cache')
OUT = os.path.join(HERE, '..', '..', '..', 'quran_sync', 'assets', 'quran')

TR = """Fâtiha Bakara Âl-i_İmrân Nisâ Mâide En'âm A'râf Enfâl Tevbe Yûnus Hûd Yûsuf Ra'd İbrâhîm Hicr Nahl İsrâ Kehf
Meryem Tâhâ Enbiyâ Hac Mü'minûn Nûr Furkân Şuarâ Neml Kasas Ankebût Rûm Lokmân Secde Ahzâb Sebe' Fâtır Yâsîn Sâffât Sâd
Zümer Mü'min Fussilet Şûrâ Zuhruf Duhân Câsiye Ahkâf Muhammed Fetih Hucurât Kâf Zâriyât Tûr Necm Kamer Rahmân Vâkıa Hadîd
Mücâdele Haşr Mümtehine Saf Cuma Münâfikûn Teğâbün Talâk Tahrîm Mülk Kalem Hâkka Meâric Nûh Cin Müzzemmil Müddessir Kıyâme
İnsân Mürselât Nebe' Nâziât Abese Tekvîr İnfitâr Mutaffifîn İnşikâk Bürûc Târık A'lâ Gâşiye Fecr Beled Şems Leyl Duhâ İnşirâh
Tîn Alak Kadir Beyyine Zilzâl Âdiyât Kâria Tekâsür Asr Hümeze Fîl Kureyş Mâûn Kevser Kâfirûn Nasr Tebbet İhlâs Felak Nâs""".split()
TR = [t.replace('_', ' ') for t in TR]
assert len(TR) == 114, len(TR)

def clean(t):
    t = re.sub(r'<sup[^>]*>.*?</sup>', '', t or '')
    t = re.sub(r'<[^>]+>', '', t)
    t = html.unescape(t)  # &quot; &#39; … (seen on screen 2026-12-05)
    return re.sub(r'\s+', ' ', t).strip()

def main():
    os.makedirs(OUT, exist_ok=True)
    chapters_file = os.path.join(CACHE, 'chapters.json')
    if not os.path.exists(chapters_file):
        req = urllib.request.Request('https://api.quran.com/api/v4/chapters?language=en', headers={'User-Agent': 'quran-sync-builder/1.0'})
        open(chapters_file, 'wb').write(urllib.request.urlopen(req, timeout=60).read())
    chapters = json.load(open(chapters_file))['chapters']
    meta = []
    for c in chapters:
        n = c['id']
        verses = []
        for f in sorted(glob.glob(f'{CACHE}/text/{n}_*.json'), key=lambda p: int(p.rsplit('_', 1)[1][:-5])):
            verses += json.load(open(f))['verses']
        verses.sort(key=lambda v: v['verse_number'])
        assert len(verses) == c['verses_count'], (n, len(verses))
        ayahs = []
        for v in verses:
            words = [w['text_uthmani'] for w in sorted(v['words'], key=lambda w: w['position']) if w['char_type_name'] == 'word']
            tr = {t['resource_id']: clean(t['text']) for t in v['translations']}
            ayahs.append({'a': v['verse_number'], 'w': words, 'tr': tr.get(77, ''), 'en': tr.get(20, '')})
        json.dump({'n': n, 'ayahs': ayahs}, open(f'{OUT}/s{n:03d}.json', 'w'), ensure_ascii=False, separators=(',', ':'))
        meta.append({'n': n, 'ayahs': c['verses_count'], 'ar': c['name_arabic'], 'tr': TR[n - 1], 'en': c['name_simple']})
    json.dump(meta, open(f'{OUT}/surahs.json', 'w'), ensure_ascii=False, separators=(',', ':'))
    print('wrote', len(meta), 'surahs')

main()
