# Prayer Times

A calm prayer-times board with the verse and hadith of the day and a Quran reader, built from
one Flutter code base for every screen:

| Where | How it looks and works |
|---|---|
| **Android TV** (the original target: a mosque TV) | Full-screen 1280×720 board, remote control (◂ ▸, OK = menu), opens by itself when the TV turns on, remote updates |
| **Android phones and tablets** | Touch layout: buttons always on screen, swipe between designs, menus as a bottom sheet, upright layout for every design; Google Play |
| **iPhone, iPad** | Same touch layout; App Store ("Namaz Vakti Pano") |
| **macOS** | The TV board in a window, mouse control bar; Mac App Store |
| **Any browser** (webOS, Tizen, VIDAA TVs, phones, desktops) | Same code built for the web: https://prayer-times-tv.vercel.app/app |

The TV look never changes because of the phone layouts: the app picks the view from the device
(TV, touch device, mouse device), not from separate code.

Works offline: the times, the daily texts and part of the Quran audio are bundled; data is
downloaded when there is a connection and stored on the device.

**Charity project, open source**: free, no ads, no accounts, no money earned. The app counts its use
anonymously (a random installation number, version, chosen place and look; see the
[privacy page](https://prayer-times-tv.vercel.app/privacy)). Use the code for anything good (MIT). The Quran screen uses the shared package
[quran-sync](https://github.com/recepteksi/quran-sync); its sister app is
[quran-app](https://github.com/recepteksi/quran-app).

## What it does
- **Board**: official Diyanet times, countdown, verse, hadith and prayer of the day, in 7 designs.
- **Quran**: word-by-word highlighting while a reader recites, with the Turkish or English meal.
- **From the phone**: pair a phone with a TV by QR code, then change the TV's settings, write an
  announcement or see whether the TV is online. Messages are end-to-end encrypted.
- **Announcement and slideshow**: a text for the congregation, and the screens turning by themselves, with the weather
  if you like (data: [Open-Meteo](https://open-meteo.com)).
- **Rest**: at night and in the mid-morning a TV can switch its screen off and come back by itself.
- **Backgrounds**: a drawn sky that follows the hour, or photos (users can send theirs).

## Quick start
```bash
# The shared package sits beside the app:
#   GitHub/prayer-times-app   (this repo)
#   GitHub/quran_sync         (git clone https://github.com/recepteksi/quran-sync quran_sync)
flutter pub get
flutter run                     # a connected TV or phone, or -d macos / -d chrome / an iOS simulator
```
Needs Flutter 3.50 (stable); Android also needs Java 17, iOS/macOS need Xcode. Release signing
uses `android/key.properties` + `android/prayer-times-release.jks`, which are never committed;
debug builds need neither.

## Quality gate
The pre-commit hook and CI (`.github/workflows/ci.yml`) run the same checks:
```bash
flutter gen-l10n && dart run build_runner build   # generated code must be committed
flutter analyze
dart run tool/check_structure.dart        # layer and naming rules (docs/ARCHITECTURE.md)
dart run tool/generate_project_map.dart   # PROJECT-MAP.md must be current
flutter test
```
Turn the hook on once per clone: `git config core.hooksPath .githooks`.

## Branches and contributing
- `main` holds releases only; `dev` is the working branch. Both are protected
  (`.github/rulesets/protect-main-dev.json`).
- Work on `feat/…`, `fix/…`, `refactor/…` or `chore/…` from `dev`, with conventional commits
  (`feat(board): …`), and open a pull request into `dev` (squash).
- Every word on screen comes from the ARB files; code, comments and docs are English.
- Code layout and rules: `docs/ARCHITECTURE.md` (Clean/DDD layers), file list: `PROJECT-MAP.md`,
  reasons behind choices: `docs/DECISIONS.md`, testing: `docs/TESTING.md`.

## Language
Flutter gen-l10n: `lib/presentation/base/ui/values/l10n/arb/app_tr.arb` (template, Turkish) and
`app_en.arb` (English, chosen in the menu); `l10n.yaml` generates
`lib/presentation/base/ui/values/l10n/generated/`. `strings.dart` exposes them as `strings`.
After editing an ARB file run `flutter gen-l10n` and commit the generated files. Android-side
texts (notification, chooser) are sent from Dart at startup; the app name is localized in
`android/app/src/main/res/values-xx`.

## Screens
Two modes, switched only in the menus (OK → "Kur'an moduna geç" / "Vakitler moduna dön"; the
bottom tabs on phones); ◂ ▸ change the design within a mode.
- **Prayer times**: 7 designs — Classic, Times and verse (default), Verse and hadith, Big clock,
  Mihrab, Day timeline, Simple with dua — and 6 colour themes, 3 fonts, overscan margin.
  Remote ◂ ▸, a swipe, or the menu switch designs; every choice is saved.
- **Quran**: 2 designs (side panel, band) with word-by-word highlighting, Turkish/English meal and
  several reciters; voices are downloaded from the Quran menu.

On phones and in phone browsers each design has its own upright layout, and the menus open as a
bottom sheet (tap outside or swipe down to close).

## Verse and hadith of the day
`assets/data/daily.json` (~0.4 MB, bundled): 365 days from Diyanet's "Din Görevlisi ile 365 Gün"
(verse meaning, hadith, prayer, with references), indexed by day of the year. Arabic for verses
of up to three ayahs comes verbatim from Tanzil (CC BY 3.0).

## How the times work
1. **Bundled:** Diyanet's official 2026 table for Pendik, İstanbul (`assets/data/times_9545.json`);
   `assets/data/places.json` lists 81 provinces and their Diyanet districts,
   `assets/data/world_places.json` 7,500 cities in 202 other countries with their time zones.
2. **Downloaded:** when online and stored data runs out within 45 days, the app fetches the
   chosen place's yearly table from Diyanet and stores it on the device.
3. **Calculated:** for dates without Diyanet data, it uses the official time of the same calendar
   day of the nearest stored year, shifted by the astronomical difference
   (`lib/domain/times/rules/prayer_calc_rules.dart`). Within 2 min for next year (tested).

Devices with a location service can pick the nearest place once at start.

## Build
```bash
flutter build apk --release                                   # Android TV / sideload APK
flutter build appbundle --release --dart-define=STORE=play    # Google Play (no self-update)
flutter build ipa                                             # iPhone / iPad
flutter build macos                                           # Mac
tool/build_web.sh                                             # web → site/app
```
Android release builds are signed with `android/prayer-times-release.jks` (passwords in
`android/key.properties`). **Keep both files**: an update only installs over a build signed with
the same key. The ids `com.recep.prayer_times_tv` (Android) and `com.recep.prayerTimesTv`
(Apple) stay as they are: the stores and installed copies know the app by them.

## Releases and updates
A merge into `main` is a release: `.github/workflows/release.yml` tags the version and builds,
then ships to the mosque TVs (Drive), Google Play, App Store Connect and the web — see
`docs/RELEASING.md`.
- Store copies (Google Play, App Store) are updated by the store; the app shows a notice and an
  "update" row when a newer version exists.
- Sideloaded TV copies update themselves from `update.json` (download → SHA-256 → install),
  see `docs/UPDATES.md`.

## Android TV: install from USB
1. Copy the APK to a USB stick, open it from the TV's file manager, allow "unknown sources".
2. Open the app once (Android doesn't deliver boot events to an app that was never opened).
3. Menu (OK) → auto-start permission item → allow "display over other apps". If the TV has no such
   screen: `adb shell appops set com.recep.prayer_times_tv SYSTEM_ALERT_WINDOW allow`
4. Test: standby off/on with the remote, and unplugging. Android saves the permission to disk
   lazily (up to ~30 min, or at a normal shutdown): wait ~30 min before the unplug test.

### Auto-start (TVs only; the TV stays a normal TV)
- Cold boot: `BootReceiver`. Wake from standby: `WatchService`, a foreground service that only
  listens for "screen on" (no timers). Both need the overlay permission on Android 10+.
- Home still goes to the TV's own launcher; other apps work normally.
- Backup if the firmware blocks both: menu → home-screen mode (enables a HOME activity alias).
- Phones and tablets behave as a normal mobile app: no auto-start, system bars, Back leaves.

## Behaviour
- One timer in the whole app (one-shot, re-armed each second, stopped while another app is in
  front). Only the seconds and the countdown repaint every second. Measured ~0.3% CPU on the
  TV emulator; designs are static (no blur, shadows or animation) for cheap 1 GB TVs.
- Online only when data is running out and a network exists; a small corner notice instead of
  pop-ups (calculated times, data ending soon, missing permission).
- The screen stays on while the board is shown (a menu setting), except in a rest. The rest needs
  Android's permission to switch the screen off, asked for once; without it, and on TVs that do not
  offer it, the picture is dark instead. Clock is Turkey time (UTC+3).
- Android 7 and later. 1.23.0 was tried on emulators of Android 7 to 17: start, opening after standby
  and after a restart.

## Our packages
Native and reusable parts live in public packages anyone can use, with nothing of the apps in them:

| Package | What it does |
|---|---|
| [`open_on_wake`](https://pub.dev/packages/open_on_wake) | Opens an app when the TV, box or computer is switched on |
| [`screen_rest`](https://pub.dev/packages/screen_rest) | Screen really off for a while, back on at a set time |
| [`self_update`](https://pub.dev/packages/self_update) | Updates an app installed from an APK, from your own server |
| [`app_host`](https://pub.dev/packages/app_host) | Version, TV or phone, online, screen on, links |
| [`rough_location`](https://github.com/recepteksi/rough_location) | The approximate position, once, without Play services |

This app moves onto them in a coming version; until then its own Android code does the same work.

## Data and credits
Prayer times: Diyanet (Presidency of Religious Affairs, Turkey). Quran text and meals: quran.com /
Tanzil (CC BY 3.0). Recitations: recordings offered free by their publishers, converted to Opus.
Built with Flutter.

## License
MIT (`LICENSE`).
