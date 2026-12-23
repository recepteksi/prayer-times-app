# Remote update

Since v1.5.0 the app can update itself over Wi-Fi. No GitHub, no store.

## How it works
- `lib/data/app_update.dart`: `updateManifestUrl` (build-time `--dart-define=UPDATE_URL=…`, or the
  default baked in). Empty = remote update off.
- The board checks **every 12 h** (first time 3 min after start), only when online and never within
  15 min of a prayer time. Menu → "Uygulama güncellemesini denetle" checks at once.
- The plugin `self_update` (`../flutter-libs`) reads `update.json`:
  `{"versionCode": 10, "versionName": "1.5.1", "apk": "https://…", "sha256": "…"}`.
  If `versionCode` is newer: download → SHA-256 check → package name + version check → Android
  `PackageInstaller`. Android itself refuses an APK not signed with our key.
- One-time on each TV: the app needs "install unknown apps". The corner notice and the menu row
  "Güncelleme iznini ver" open the TV's list → Prayer Times → Allowed. After returning, the waiting
  update starts by itself.
- **First** remote update after a USB install shows Android's "Update?" dialog (← then OK on the remote),
  because the USB installer is still the installer of record. From then on the app is its own installer
  and updates are **silent** (`UPDATE_PACKAGES_WITHOUT_USER_ACTION`, Android 12+). Tested on the
  Android TV 14 emulator 2026-11-27: v10→v11 dialog, v11→v12 silent, board reopened after each.
- After a self-update `open_on_wake` (MY_PACKAGE_REPLACED + the "updating" flag) reopens the board.
  That needs the overlay ("otomatik açılma") permission or home mode, same as auto-start.

## Store copies (Google Play, App Store)
They never update themselves. The same check asks the store instead (Play In-App Updates API /
Apple's lookup) and offers "Güncelle", which opens the store. See DECISIONS.md "Store copies are
updated by their store only". update.json still sets the morning-prayer rule for them.

## Hosting
`update.json` must stay at one fixed address; the APK can have a new address each release (it is
named inside update.json). The app only installs a **higher** `versionCode` (Android also refuses
downgrades), so pointing update.json at an older APK does nothing; to roll back, rebuild the old code
with a new, higher build number.

**Since v1.7.1 — Google Drive, overwritten in place via the Drive REST API.** `UPDATE_URL` defaults to
the Drive `update.json` download address (fixed id `1LSt3wycu5MQF4kYpSrynFee8W9EoIiua`), which names the
APK — itself a fixed-id Drive file (id `1klwoJZPw9fP30YTwkzBaa18wL1vwz3aI`). Both are owned by
the owner's Google account and shared "anyone with the link". A release overwrites the **bytes** of both files
(a new revision each — the Drive web "Manage versions" operation) with `tool/push_drive.sh`, so their
ids/URLs never change and every TV picks the new build up within 12 h:
```
tool/release.sh        # bump pubspec version first; test → build → push (refuses an unbumped build number)
```
Auth is a **service account** — `the Drive publishing service account` (GCP project
`prayer-times-tv` on the owner's account, no billing, free). The Drive folder `prayer_times` is shared with it as
Editor; its JSON key is at `~/.config/prayer-times-tv/drive-sa.json` (chmod 600, outside the repo). The
script signs a JWT with it and gets its own access token, so **no human token ever**; SA keys don't
expire. `tool/push_drive.sh --check` tests auth/access without uploading. (Set up 2026-12-02; the earlier
OAuth-Playground token flow still works via `DRIVE_TOKEN=…` as a fallback.) Claude's project skill
`.claude/skills/release` holds the exact steps. The **Claude Drive connector cannot do this**: it has no
content-replace capability (`update_file` is metadata-only) and a fresh `create_file` upload gets a new
id, breaking the baked-in URL — so the release goes through the REST API with a token, not the connector.
Download address for either file: `https://drive.usercontent.google.com/download?id=<ID>&export=download&confirm=t`.

**Why not the site?** `tool/publish_site.sh` + Vercel still host the web app at `/app` and the human
download page, but the owner chose Drive as the app's OTA source (v1.7.1). The site's own
`update.json`/APK are for that download page only — the app no longer reads them. Because every field
TV already polled this Drive file id, moving back to Drive needed **no migration**.

## Morning-prayer rule (Otomatik)
`"fajrRule": "winter"` (imsak + 30) or `"summer"` (sunrise − 30) in update.json. TVs whose menu says
"Farza duruş: Otomatik" follow it at their next check (≤ 12 h, or the menu check); the last value is
saved on the TV, so it works offline. Diyanet publishes no data feed for this, so the file is changed by
hand when the instruction arrives. A file with only `{"fajrRule": "summer"}` is valid.

## Storage
Downloaded APKs are deleted after install, failure or the next check. `TimesRepository.cleanUp` (start,
after downloads) removes this place's tables older than last year (newest kept), other places' past
years and all but the 2 most recent other places, and `.tmp` leftovers.

## Publishing a release (needs the owner's go — it reaches the mosque TV)
1. Bump `version:` in `pubspec.yaml` (build number +1).
2. `tool/release.sh` — tests, builds, copies to the Desktop, overwrites the APK and update.json on
   Drive in place (same ids, service-account auth), prints the live update.json. TVs pick it up within
   12 h (menu "Uygulama güncellemesini denetle" = at once).

## Emulator test
Debug builds allow plain http (debug manifest only):
```
flutter build apk --debug --dart-define=UPDATE_URL=http://10.0.2.2:8000/update.json            # install this
flutter build apk --debug --build-number=N+1 --dart-define=UPDATE_URL=http://10.0.2.2:8000/update.json  # serve this
python3 -m http.server 8000   # in a folder with update.json + the newer APK
```
