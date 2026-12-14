# Background photos

Both apps (Prayer Times and the Quran app) read `backgrounds.json` here and
download a photo only when someone picks it; the apps carry none.

`backgrounds.json`:

```json
{"images": [{
  "id": "suleymaniye",
  "category": "mosque",
  "name": {"tr": "Süleymaniye Camii", "en": "Süleymaniye Mosque"},
  "credit": "Photographer · Pexels",
  "preview": "suleymaniye-s.jpg",
  "landscape": "suleymaniye-l.jpg",
  "portrait": "suleymaniye-p.jpg"
}]}
```

- `category`: `mosque`, `interior`, `nature`, `haram` (an unknown one shows under "Other").
- Files: `<id>-l.jpg` 2560×1440 (wide screens), `<id>-p.jpg` 1440×2560 (upright
  screens), `<id>-s.jpg` 480×270 (picker preview); JPEG quality ~80.
- Only freely licensed photos (CC0, public domain, CC BY, CC BY-SA), credited in
  `credit`. A file never changes once published (cached for a year): a new
  version gets a new id.
- **Panel** (easiest): double-click `tool/backgrounds/Background panel.command` (or
  `python3 tool/backgrounds/panel.py`). Drop photos on a category, set names, credit and the upright
  crop, edit, reorder or remove, then **Publish to site** (`tool/backgrounds/publish_site.sh`: site-only
  deploy that keeps the live release files; no app version, no store build). Removing a photo that is
  already live keeps its files; one that never went live is deleted.
- `python3 tool/backgrounds/make_background.py <source> <id> [focus]` makes the three files
  (Pillow; focus 0..1 = where the upright crop is centred across the width).
- First set (2026-12-14): 31 Pexels photos chosen by the owner, 6 more the same evening; "kaaba-above" and "masjid-al-haram" taken off the list by the owner (files kept for devices that already use them), 35 listed (Pexels licence: free use, credit
  given anyway). Sources stay on the owner's Mac (`~/Downloads/backgrounds-source`), not in git.
