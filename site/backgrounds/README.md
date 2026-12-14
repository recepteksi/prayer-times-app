# Background photos

Both apps (Prayer Times and the Quran app) read `backgrounds.json` here and
download a photo only when someone picks it; the apps carry none.

`backgrounds.json`:

```json
{"images": [{
  "id": "suleymaniye",
  "category": "mosque",
  "name": {"tr": "Süleymaniye Camii", "en": "Süleymaniye Mosque"},
  "credit": "Photographer · CC BY-SA 4.0 · Wikimedia Commons",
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
- `tool/backgrounds/make_background.sh <source> <id> [x-focus]` makes the three files.
