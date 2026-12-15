# Background photos

Both apps (Prayer Times and the Quran app) read `/backgrounds/backgrounds.json` on the site and
download a photo only when someone picks it; the apps carry none. The list is answered by
`site/api/backgrounds.js`: the one published in the panel (Upstash Redis), or, before the first
publish, `site/api/_backgrounds.json`. This folder holds the first photos only; photos added in the
panel live in Redis and are served at the same kind of address.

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
- **Panel**: `https://prayer-times-tv.vercel.app/photos?key=<LOG_KEY>` (the key of `/logs`), on any
  computer or phone. Drop photos on a category, set names, credit and the upright crop, edit,
  reorder or remove, then **Publish to site**: live within a minute, no deploy, no app version. The
  browser makes the three files. Removing a photo that is already live keeps its files; one that
  never went live is deleted. Room for 100 added photos (the store's free plan is 256 MB).
- First set (2026-12-14): 31 Pexels photos chosen by the owner, 6 more the same evening; "kaaba-above" and "masjid-al-haram" taken off the list by the owner (files kept for devices that already use them), 35 listed (Pexels licence: free use, credit
  given anyway). Sources stay on the owner's Mac (`~/Downloads/backgrounds-source`), not in git.
