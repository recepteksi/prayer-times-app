"""Adds "lat"/"lon" to every district in assets/data/places.json from GeoNames
(https://www.geonames.org, CC BY 4.0), so a phone's location can pick the
nearest Diyanet district.

Usage (downloads stay outside the repo):
  mkdir -p /tmp/geonames && cd /tmp/geonames && \
    curl -fsSO https://download.geonames.org/export/dump/TR.zip && unzip -o TR.zip && \
    curl -fsSO https://download.geonames.org/export/dump/admin1CodesASCII.txt
  python3 -I tool/places/add_coordinates.py /tmp/geonames

A district's point is its town (GeoNames seat PPLC/PPLA/PPLA2, else any town
of that name in the province), else the district area (ADM2). A district
named after its province is the province capital. Refuses to write when any
district stays unmatched.
"""
import json
import math
import re
import sys
from pathlib import Path

PLACES = Path(__file__).resolve().parents[2] / "assets/data/places.json"
NEAR_KM = 30  # an ordinary town of the name; a district seat may be twice as far
SEATS = {"PPLC": 0, "PPLA": 0, "PPLA2": 1}
TOWNS = {"PPL", "PPLA3", "PPLA4", "PPLL", "PPLX"}
TR_FOLD = str.maketrans("İIıŞşĞğÜüÖöÇçÂâÎîÛû", "iiissgguuooccaaiiuu")
# Diyanet spellings that differ from GeoNames (folded forms).
ALIASES = {
    "afyon": "afyonkarahisar",
    "icel": "mersin",
    "k.maras": "kahramanmaras",
    "kahramanmaras": "kahramanmaras",
    "buyuk orhan": "buyukorhan",
    "mustafa kemalpasa": "mustafakemalpasa",
    "sarki karaagac": "sarkikaraagac",
    "yenisar bademli": "yenisarbademli",
    "m.ereglisi": "marmara ereglisi",
    "karadeniz eregli": "eregli",
}


def fold(name: str) -> str:
    s = re.sub(r"\s*\([^)]*\)", "", name.translate(TR_FOLD).lower()).strip()
    for suffix in (" ilcesi", " merkez", " province"):
        if s.endswith(suffix):
            s = s[: -len(suffix)]
    s = s.replace("-", " ").replace("  ", " ")
    return ALIASES.get(s, s)


def km(a: tuple[float, float], b: tuple[float, float]) -> float:
    la1, lo1, la2, lo2 = map(math.radians, (*a, *b))
    h = math.sin((la2 - la1) / 2) ** 2 + math.cos(la1) * math.cos(la2) * math.sin((lo2 - lo1) / 2) ** 2
    return 12742 * math.asin(math.sqrt(h))


def pick(hits: list[tuple[int, set[str], float, float]]) -> tuple[float, float] | None:
    """The town of the district: the one nearest the district area (ADM2) when
    GeoNames has the area, else the best-ranked one. Villages share names with
    far-away districts, so a town more than NEAR_KM from the area (a seat:
    twice that, city districts reach far out) is ignored and the area's own
    point is used."""
    towns = sorted((r[0], (r[2], r[3])) for r in hits if r[0] < 3)
    area = next(((r[2], r[3]) for r in hits if r[0] == 3), None)
    if area is None:
        return towns[0][1] if towns else None
    near = [t for t in towns if km(t[1], area) <= NEAR_KM * (2 if t[0] <= 1 else 1)]
    return min(near, key=lambda t: (t[0] > 1, km(t[1], area)))[1] if near else area


def main(dump: Path) -> None:
    admin1 = {}
    for line in (dump / "admin1CodesASCII.txt").read_text(encoding="utf-8").splitlines():
        code, name, ascii_name, _ = line.split("\t")
        if code.startswith("TR."):
            admin1[fold(ascii_name)] = code[3:]
            admin1[fold(name)] = code[3:]

    by_admin: dict[str, list[tuple[int, set[str], float, float]]] = {}
    for line in (dump / "TR.txt").read_text(encoding="utf-8").splitlines():
        f = line.split("\t")
        kind, a1 = f[7], f[10]
        if kind in SEATS:
            rank = SEATS[kind]
        elif kind == "ADM2":
            rank = 3
        elif kind in TOWNS:
            rank = 2
        else:
            continue
        names = {fold(f[1]), fold(f[2])} | {fold(n) for n in f[3].split(",") if n}
        by_admin.setdefault(a1, []).append((rank, names, float(f[4]), float(f[5])))

    data = json.loads(PLACES.read_text(encoding="utf-8"))
    missing = []
    for p in data["provinces"]:
        code = admin1.get(fold(p["name"]))
        rows = by_admin.get(code or "", [])
        for d in p["districts"]:
            want = fold(d["name"])
            hits = [r for r in rows if want in r[1]]
            if not hits and want == fold(p["name"]):
                hits = [r for r in rows if r[0] == 0]
            point = pick(hits)
            if point is None:
                missing.append(f'{p["name"]} / {d["name"]}')
                continue
            d["lat"], d["lon"] = round(point[0], 4), round(point[1], 4)
    if missing:
        sys.exit("unmatched districts:\n  " + "\n  ".join(missing))
    data["coordinates"] = "GeoNames (geonames.org, CC BY 4.0)"
    PLACES.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"coordinates added to {sum(len(p['districts']) for p in data['provinces'])} districts")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
