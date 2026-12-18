#!/usr/bin/env python3
"""Fills "Neler yeni?" on the download page from the version notes of every release.

Usage: tool/site_version_notes.py <index.html> [version being released]

Each release's notes are distribution/whatsnew/whatsnew-tr-TR at its git tag, the text the
stores show; the version being released may have no tag yet, then the file as it is here is used.
Versions up to 1.10 had no such notes: tool/site_older_versions.html. The newest NEWEST are
open, the rest fold away. A line already shown for a newer version of the same notes is left out.
Stops with an error when the version has no notes, so the list cannot fall behind unnoticed.
"""

import html
import pathlib
import re
import subprocess
import sys

NOTES = "distribution/whatsnew/whatsnew-tr-TR"
FIRST = (1, 11, 0)
NEWEST = 4
SKIP = ("TV görünümü değişmedi.",)
BLOCK = re.compile(r'<ul class="log">.*?</ul>(?:\s*<details class="older">.*?</details>)?(?=\s*</div>)', re.S)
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


def item(version: str, notes: list[str]) -> str:
    points = "".join(f"<li>{html.escape(x, quote=False)}</li>" for x in notes)
    return f"          <li><b>{version}</b><ul>{points}</ul></li>\n"


def main() -> None:
    page = pathlib.Path(sys.argv[1])
    items = [item(v, n) for v, n in releases(sys.argv[2] if len(sys.argv) > 2 else None)]
    older = (ROOT / "tool/site_older_versions.html").read_text(encoding="utf-8")
    block = (
        '<ul class="log">\n' + "".join(items[:NEWEST]) + "        </ul>\n"
        '        <details class="older"><summary>Önceki sürümler</summary>\n'
        '        <ul class="log">\n' + "".join(items[NEWEST:]) + older + "        </ul></details>"
    )
    text, count = BLOCK.subn(lambda _: block, page.read_text(encoding="utf-8"), count=1)
    if count != 1:
        sys.exit(f"site_version_notes: no version list in {page}")
    page.write_text(text, encoding="utf-8")
    print(f"Neler yeni? up to {re.search(r'<b>([^<]*)', items[0])[1]}")


main()
