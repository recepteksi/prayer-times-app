"""Builds assets/data/world_places.json: Diyanet's places outside Türkiye with
their coordinates and time zones from GeoNames (geonames.org, CC BY 4.0).

Usage (downloads stay outside the repo, <work> is any empty folder):
  mkdir -p <work>/raw <work>/geo
  python3 -I tool/places/fetch_world.py <work>      # Diyanet's lists, ~8 minutes, one request a second
  cd <work>/geo && for f in cities500.zip countryInfo.txt admin1CodesASCII.txt; do \
    curl -fsSO https://download.geonames.org/export/dump/$f; done && unzip -o cities500.zip
  node -e "<see NAMES below>" > <work>/names.json    # country names, Unicode CLDR
  python3 -I tool/places/build_world.py <work>

NAMES: const n=l=>new Intl.DisplayNames([l],{type:'region'}),t=n('tr'),e=n('en'),o={};
for(const a of 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')for(const b of 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'){
const c=a+b;if(e.of(c)!==c)o[c]=[t.of(c),e.of(c)]}console.log(JSON.stringify(o))

A place is matched by name inside its state (its country when Diyanet has no
state, or none of that name), the most populous one first. A place without a
match stays, without coordinates, when its state or country has one clock; else it is left out: the board's clock would be wrong. The counts are
printed. Diyanet's "Atlantic Ocean" (10,000 points for ships) is left out.

The file: {"zones": [...], "countries": [{"id", "code", "tr", "en",
(in Turkish order)
"regions": [{"id", "name", "places": [[id, name, zone index, lat, lon]]}]}]}.
"""
import collections
import datetime
import functools
import html
import json
import re
import struct
import sys
import unicodedata
from pathlib import Path
from zoneinfo import TZPATH, ZoneInfo, available_timezones

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/data/world_places.json"
TURKEY = "2"
OCEAN = "1216"
# Diyanet's country id -> ISO code where its name is not GeoNames' own.
CODES = {
    "33": "US", "90": "AG", "213": "AC", "83": "BO", "9": "BA", "155": "BT", "156": "TD",
    "16": "CZ", "160": "DJ", "66": "CW", "180": "CD", "176": "TL", "123": "DM", "72": "DO",
    "139": "EC", "63": "GQ", "175": "ER", "6": "EE", "120": "CI", "204": "PS", "109": "GM",
    "48": "GL", "171": "GP", "169": "GU", "4": "NL", "122": "IS", "119": "JM", "161": "KH",
    "34": "ME", "94": "QA", "168": "KG", "57": "CO", "88": "KM", "18": "XK", "162": "CR",
    "174": "LS", "73": "LR", "98": "MG", "100": "MO", "28": "MK", "55": "MW", "103": "MV",
    "212": "IM", "87": "MQ", "164": "MU", "85": "FM", "46": "MD", "147": "MS", "106": "MR",
    "151": "MZ", "196": "NA", "84": "NE", "141": "NI", "80": "CF", "185": "PG", "183": "PN",
    "81": "RW", "138": "SC", "27": "RS", "136": "LC", "172": "SR", "163": "SJ", "110": "TZ",
    "96": "TT", "118": "TN", "173": "OM", "10": "VA", "115": "NC", "144": "CV", "158": "ZM",
    "216": "ZW", "1": "CY", "206": "IL", "29": "UA",
}
# Places Diyanet lists apart from the state GeoNames has them in.
NAMES = {
    "1": ("Kuzey Kıbrıs", "Northern Cyprus"),
    "206": ("Kudüs", "Jerusalem"),
    "29": ("Kırım", "Crimea"),
    "204": ("Filistin", "Palestine"),
}


def fold(name: str) -> str:
    s = html.unescape(name).replace("ı", "i").replace("ß", "ss").replace("ø", "o").replace("Ø", "o")
    s = s.replace("ł", "l").replace("Ł", "l").replace("æ", "ae").replace("đ", "d").replace("ð", "d")
    s = unicodedata.normalize("NFKD", s.replace("İ", "i")).encode("ascii", "ignore").decode().lower()
    s = re.sub(r"\([^)]*\)", "", s)
    s = re.sub(r"\bst\b\.?", "saint", s)
    return re.sub(r"[^a-z0-9]", "", s)


def title(name: str) -> str:
    s = html.unescape(name).strip().replace("İ", "I").replace("ı", "i").lower()
    return re.sub(r"[^\s\-/(.']+", lambda m: m.group(0)[0].upper() + m.group(0)[1:], s)


def keys(name: str) -> list[str]:
    """The name, then its spellings with a part or an umlaut written out."""
    parts = [name, re.sub(r"\([^)]*\)", "", name), *re.findall(r"\(([^)]*)\)", name), *name.split("/")]
    out = [fold(p) for p in parts]
    out += [k.replace("ue", "u").replace("oe", "o").replace("ae", "a") for k in out]
    return [k for k in dict.fromkeys(out) if len(k) > 1]


def known_zones() -> list[str]:
    """The zones in the `timezone` package's ten-year file, which the app
    bundles: it leaves out those that are only another name."""
    config = json.loads((ROOT / ".dart_tool/package_config.json").read_text(encoding="utf-8"))
    root = next(p["rootUri"] for p in config["packages"] if p["name"] == "timezone")
    data = (Path(root.removeprefix("file://")) / "lib/data/latest_10y.tzf").read_bytes()
    names, at = [], 0
    while at < len(data):  # each zone: its length, 4 empty bytes, then where its name is
        length, _, start, size = struct.unpack_from(">4I", data, at)
        names.append(data[at + 8 + start : at + 8 + start + size].decode())
        at += 8 + length
    return sorted(n for n in names if n in available_timezones())


def rules(zone: str) -> bytes:
    """The zone's rules; another name of a zone has the very same ones."""
    return next(f for d in TZPATH if (f := Path(d) / zone).is_file()).read_bytes()


@functools.cache
def clock(zone: str) -> tuple:
    """What the zone's clock shows on every day of the next years."""
    start = datetime.datetime(2026, 12, 1, 12)
    return tuple((start + datetime.timedelta(days=d)).replace(tzinfo=ZoneInfo(zone)).utcoffset() for d in range(1600))


def one_clock(zones: set[str]) -> str | None:
    """The zone of an area whose zones all show the same time (every day of the
    next years), else None."""
    clocks = {clock(z) for z in zones}
    return min(zones) if len(clocks) == 1 else None


def countries(work: Path) -> list[tuple[str, str]]:
    page = (work / "raw/home-en-US.html").read_text(encoding="utf-8")
    box = re.search(r"<select[^>]*country-select[^>]*>(.*?)</select>", page, re.S).group(1)
    return [(i, html.unescape(n).strip()) for i, n in re.findall(r'<option[^>]*value="(\d+)"[^>]*>([^<]+)', box)]


def main(work: Path) -> None:
    iso = {}
    for line in (work / "geo/countryInfo.txt").read_text(encoding="utf-8").splitlines():
        if not line.startswith("#"):
            f = line.split("\t")
            iso[fold(f[4])] = f[0]
    states = collections.defaultdict(dict)
    for line in (work / "geo/admin1CodesASCII.txt").read_text(encoding="utf-8").splitlines():
        code, name, ascii_name, _ = line.split("\t")
        country, admin = code.split(".")
        states[country][fold(name)] = states[country][fold(ascii_name)] = admin
    area = collections.defaultdict(set)
    towns = collections.defaultdict(lambda: collections.defaultdict(list))
    for line in (work / "geo/cities500.txt").read_text(encoding="utf-8").splitlines():
        f = line.split("\t")
        row = (int(f[14] or 0), f[10], round(float(f[4]), 3), round(float(f[5]), 3), f[17])
        area[f[8], f[10]].add(f[17])
        area[f[8], None].add(f[17])
        own = {fold(f[1]), fold(f[2])}
        for k in own:
            towns[f[8]][k].append((1, *row))
        for k in {fold(a) for a in f[3].split(",") if a} - own:
            towns[f[8]][k].append((0, *row))
    names = json.loads((work / "names.json").read_text(encoding="utf-8"))

    zones: dict[str, int] = {}
    out, missing, kept, bare = [], collections.defaultdict(list), 0, 0

    known = known_zones()
    same = {z: z for z in known}

    def index(zone: str) -> int:
        """The zone, or one in the app's file whose clock is the same: the
        one it is another name of, else one on the same continent."""
        if zone not in same:
            twins = [k for k in known if clock(k) == clock(zone)]
            same[zone] = min(twins, key=lambda k: (
                rules(k) != rules(zone), k.split("/")[0] != zone.split("/")[0], k))
        return zones.setdefault(same[zone], len(zones))

    for cid, english in countries(work):
        if cid in (TURKEY, OCEAN):
            continue
        code = CODES.get(cid) or iso.get(fold(english))
        if code is None:
            print("no country code:", cid, english)
            continue
        listing = json.loads((work / f"raw/c{cid}.json").read_text(encoding="utf-8"))
        regions = listing.get("StateList") or []
        rows = []
        for r in regions:
            sid = r["SehirID"]
            data = listing if len(regions) == 1 else json.loads(
                (work / f"raw/s{cid}-{sid}.json").read_text(encoding="utf-8"))
            single = len(regions) == 1
            admin = None if single else next((states[code][k] for k in keys(r["SehirAdiEn"]) if k in states[code]), None)
            places = []
            for p in data.get("StateRegionList") or []:
                name = p["IlceAdiEn"] or p["IlceAdi"]
                hits = [h for k in keys(name) for h in towns[code].get(k, [])]
                if admin is not None:
                    hits = [h for h in hits if h[2] == admin]
                if hits:
                    _, _, _, lat, lon, zone = max(hits)
                    places.append([int(p["IlceID"]), title(name), index(zone), lat, lon])
                elif only := one_clock(area[code, admin] if admin else area[code, None]):
                    places.append([int(p["IlceID"]), title(name), index(only)])
                    bare += 1
                else:
                    missing[f"{code} {english}"].append(f'{r["SehirAdiEn"]}/{name}')
            if places:
                kept += len(places)
                places.sort(key=lambda p: fold(p[1]))
                rows.append({"id": int(sid), "name": "" if single else title(r["SehirAdiEn"]), "places": places})
        if rows:
            tr, en = NAMES.get(cid) or names.get(code) or (title(english), title(english))
            out.append({"id": int(cid), "code": code, "tr": tr, "en": en, "regions": rows})
    alphabet = "abcçdefgğhıijklmnoöprsştuüvwxyz"
    out.sort(key=lambda c: [alphabet.find(x) for x in c["tr"].replace("İ", "i").replace("I", "ı").lower()])
    lost = sum(map(len, missing.values()))
    print(f"{len(out)} countries, {kept} places, {len(zones)} zones; {bare} without coordinates, left out {lost}")
    for k, v in sorted(missing.items(), key=lambda e: -len(e[1]))[:25]:
        print(f"  {k}: {len(v)}  {v[:6]}")
    data = {"source": "namazvakitleri.diyanet.gov.tr; GeoNames (CC BY 4.0)", "zones": list(zones), "countries": out}
    OUT.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(OUT.stat().st_size, "bytes")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
