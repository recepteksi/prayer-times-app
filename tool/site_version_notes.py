#!/usr/bin/env python3
"""Fills "Neler yeni?" on the download page from the version notes of every release.

Usage: tool/site_version_notes.py <index.html> [version being released]

Each release's notes are distribution/whatsnew/whatsnew-tr-TR at its git tag, the text the
stores show; the version being released may have no tag yet, then the file as it is here is used.
Versions up to 1.10 had no such notes: tool/site_older_versions.html. The newest NEWEST are
open, the rest fold away. A line already shown for a newer version of the same notes is left out.
Each version shows its release day (its tag's date; today for the version being released), and a
line above the list says how fresh the newest one is and how many came in the last 30 days, so a
visitor can tell whether the copy on their TV is current (owner 2026-12-19).
Stops with an error when the version has no notes, so the list cannot fall behind unnoticed.
"""

import datetime
import html
import pathlib
import re
import subprocess
import sys

NOTES = "distribution/whatsnew/whatsnew-tr-TR"
FIRST = (1, 11, 0)
NEWEST = 4
SKIP = ("TV görünümü değişmedi.",)
MONTHS = ("Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim",
          "Kasım", "Aralık")
RECENT_DAYS = 30
BLOCK = re.compile(r'(?:<p class="cadence">.*?</p>\s*)?<ul class="log">.*?</ul>(?:\s*<details class="older">.*?</details>)?(?=\s*</div>)', re.S)
ROOT = pathlib.Path(__file__).resolve().parent.parent


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True, text=True, check=True).stdout


def number(version: str) -> tuple[int, ...]:
    return tuple(int(x) for x in version.split("."))


def lines(text: str) -> list[str]:
    found = [re.sub(r"^[•\-*]\s*", "", x.strip()) for x in text.splitlines()]
    return [x for x in found if x and x not in SKIP]


def releases(current: str | None) -> list[tuple[str, list[str]]]:
    tags = re.findall(r"^v(\d+\.\d+\.\d+)$", git("tag", "-l", "v*"), re.M)
    notes = {v: lines(git("show", f"v{v}:{NOTES}")) for v in tags if number(v) >= FIRST}
    if current and current not in notes:
        notes[current] = lines((ROOT / NOTES).read_text(encoding="utf-8"))
    if not notes or (current and len(notes) == 1 and number(current) > FIRST):
        sys.exit("site_version_notes: no release tags here (CI: checkout with fetch-depth: 0)")
    out, seen = [], set()
    for v in sorted(notes, key=number):
        fresh = [x for x in notes[v] if x not in seen]
        seen.update(fresh)
        if fresh:
            out.append((v, fresh))
    if current and (not out or out[-1][0] != current):
        sys.exit(f"site_version_notes: {current} has no new lines in {NOTES}")
    return out[::-1]


def released(version: str) -> datetime.date:
    day = git("for-each-ref", f"refs/tags/v{version}", "--format=%(creatordate:short)").strip()
    return datetime.date.fromisoformat(day) if day else datetime.date.today()


def spoken(day: datetime.date) -> str:
    return f"{day.day} {MONTHS[day.month - 1]} {day.year}"


def item(version: str, notes: list[str]) -> str:
    points = "".join(f"<li>{html.escape(x, quote=False)}</li>" for x in notes)
    day = released(version)
    stamp = f'<time datetime="{day.isoformat()}">{spoken(day)}</time>'
    return f"          <li><b>{version}{stamp}</b><ul>{points}</ul></li>\n"


def cadence(newest: str, older: str) -> str:
    """Every release counts here, also patch tags without notes and those in the older list."""
    tags = re.findall(r"^v(\d+\.\d+\.\d+)$", git("tag", "-l", "v*"), re.M)
    days = [released(v) for v in set(tags) | {newest}]
    days += [datetime.date.fromisoformat(d) for d in re.findall(r'datetime="(\d{4}-\d\d-\d\d)"', older)]
    since = datetime.date.today() - datetime.timedelta(days=RECENT_DAYS)
    recent = sum(1 for d in days if d >= since)
    return (
        f'<p class="cadence">Son sürüm <b>{newest}</b> · {spoken(released(newest))}. '
        f"Son {RECENT_DAYS} günde {recent} yeni sürüm çıktı; TV'deki uygulama güncellemeyi "
        "kendiliğinden alır. TV'nizdeki sürüm Menü › Ayarlar'ın üstünde yazar.</p>\n        "
    )


def main() -> None:
    page = pathlib.Path(sys.argv[1])
    found = releases(sys.argv[2] if len(sys.argv) > 2 else None)
    items = [item(v, n) for v, n in found]
    older = (ROOT / "tool/site_older_versions.html").read_text(encoding="utf-8")
    block = (
        cadence(found[0][0], older) + '<ul class="log">\n' + "".join(items[:NEWEST]) + "        </ul>\n"
        '        <details class="older"><summary>Önceki sürümler</summary>\n'
        '        <ul class="log">\n' + "".join(items[NEWEST:]) + older + "        </ul></details>"
    )
    text, count = BLOCK.subn(lambda _: block, page.read_text(encoding="utf-8"), count=1)
    if count != 1:
        sys.exit(f"site_version_notes: no version list in {page}")
    page.write_text(text, encoding="utf-8")
    print(f"Neler yeni? up to {re.search(r'<b>([^<]*)', items[0])[1]}")


main()
