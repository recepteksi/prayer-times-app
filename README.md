# Prayer Times TV

A calm, full-screen prayer-times board for mosques and homes: Android TV first (built for a
PEAQ 32A7000 in a mosque), also phones, tablets, iPhone, iPad, Mac and any TV browser
(https://prayer-times-tv.vercel.app/app). Works offline. Package `com.recep.prayer_times_tv`.

**Charity project, open source**: free, no ads, no tracking, no money earned. Use the code for
anything good (MIT). The Quran screen uses the shared package
[quran-sync](https://github.com/recepteksi/quran-sync); its sister app is
[quran-app](https://github.com/recepteksi/quran-app).

## Quick start
```bash
# The shared package sits beside the app:
#   GitHub/prayer-times-app   (this repo)
#   GitHub/quran_sync         (git clone https://github.com/recepteksi/quran-sync quran_sync)
flutter pub get
flutter run                     # a TV or phone, or -d chrome / macos
```
Needs Flutter 3.50 (stable) and, for Android, Java 17. Release signing uses
`android/key.properties` + `android/prayer-times-release.jks`, which are never committed; debug
builds need neither.

## Quality gate
The same checks run in the pre-commit hook and in CI (`.github/workflows/ci.yml`):
```bash
flutter analyze
dart run tool/check_structure.dart        # layer and naming rules (docs/ARCHITECTURE.md)
dart run tool/generate_project_map.dart   # PROJECT-MAP.md must be current
flutter test
```
Turn the hook on once per clone: `git config core.hooksPath .githooks`.

## Branches and contributing
- `main` holds releases only; `dev` is the working branch (no separate dev environment).
  Both are protected (`.github/rulesets/protect-main-dev.json`).
- Work on `feat/…`, `fix/…`, `refactor/…` or `chore/…` from `dev`, with conventional commits
  (`feat(board): …`), and open a pull request into `dev` (squash).
- Every word on screen comes from the ARB files; code, comments and docs are English.

## Language
Standard Flutter localization: all UI text is in `lib/l10n/app_tr.arb` (template, Turkish is the
only UI language). `l10n.yaml` + `flutter gen-l10n` generate `app_localizations*.dart`;
`strings.dart` exposes them as `strings` (also outside widgets) plus month/weekday/prayer lists
and Turkish upper case. Android-side texts (notification, chooser) are sent from Dart at startup.
To add a language: add `app_xx.arb` and change `appLocale` in `strings.dart`.

## Screen designs
Remote ◂ ▸ (or Menu → "Ekran tasarımı") switches; the choice is saved and survives power-off.
1. **Klasik** – times first: big countdown, six tiles over the mosque horizon.
2. **Vakitler ve ayet** (default) – times as a list on the left; verse and hadith cards on the right.
3. **Ayet ve hadis** – verse and hadith large in two columns; times as a slim strip.
4. **"Büyük saat"** – very large clock for reading across the hall; times below.

## Verse and hadith of the day
`assets/data/daily.json` (~0.4 MB, bundled, no Wi-Fi needed ever): 365 days from Diyanet's
"Din Görevlisi ile 365 Gün" (verse meaning, hadith, prayer, with references), indexed by day of
the year. Arabic for verses of up to three ayahs comes verbatim from Tanzil (CC BY 3.0, credited
in the footer). Long texts are paged (every 15 s, "1/3") instead of shrunk.

## How the times work
1. **Bundled:** Diyanet's official 2026 Istanbul table (`assets/data/istanbul.json`, place id 9541).
2. **Downloaded:** when online and stored data ends within 45 days, the app fetches the current
   year's table from Diyanet and stores it on the device. The parser reads dates by number only.
3. **Calculated:** for dates without Diyanet data, it uses the official time of the same calendar
   day of the nearest stored year, shifted by the astronomical difference
   (`lib/calc/prayer_calc.dart`). Within 2 min for next year, 3 min ten years out (tested).

`tool/calibrate.dart` compares the pure calculation against the official table.

## Build
```
flutter test
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```
Release builds are signed with `android/prayer-times-release.jks` (passwords in
`android/key.properties`). **Keep both files**: an update only installs over a build signed with
the same key.

## Install on the TV (USB)
1. Copy the APK to a USB stick, open it from the TV's file manager, allow "unknown sources".
2. Open the app once (Android doesn't deliver boot events to an app that was never opened).
3. Menu (OK) → auto-start permission item → allow "display over other apps". If the TV has no such
   screen: `adb shell appops set com.recep.prayer_times_tv SYSTEM_ALERT_WINDOW allow`
4. Test: standby off/on with the remote, and unplugging. Android saves the permission to disk
   lazily (up to ~30 min, or at a normal shutdown): unplugging right after granting can lose it.
   Wait ~30 min (or restart via the TV menu) before the unplug test.

Tested on emulators: Android TV 14 and Android TV 16 (standby wake, cold boot, YouTube in front).
Android 15+ needs a visible window for background starts, so `AutoStart.openBoard` shows an
invisible 1-px overlay for ~3 s around the launch.

## Auto-start (the TV stays a normal TV)
- Cold boot: `BootReceiver`. Wake from standby: `WatchService`, a foreground service that only
  listens for "screen on" (no timers). Both need the overlay permission on Android 10+.
- Home still goes to the TV's own launcher; other apps work normally.
- Backup if the firmware blocks both: menu → home-screen mode (enables a HOME activity alias).
- The menu can switch auto-start off.

## Behaviour
- One timer in the whole app (one-shot, re-armed each second, stopped while another app is in front).
  Only the seconds digits and the countdown repaint every second; the rest rebuilds once a minute.
- Sync is checked each minute but only goes online when data is running out, the TV reports a
  network, and the last try is older than 30 min (failure) / 24 h (no newer year published).
- Bottom-left corner notice instead of pop-ups: calculated times or data ending within 7 days
  (asks for Wi-Fi), missing auto-start permission.
- Page turns of long passages piggyback on the same timer (≤4 rebuilds a minute, designs 2–3 only).
  Measured: ~0.3% CPU, ~80 MB PSS on the emulator.
- Screen never sleeps while the board is shown. Clock is always Turkey time (UTC+3).

## Data and credits
Prayer times: Diyanet (Presidency of Religious Affairs, Turkey). Quran text and meals: quran.com / Tanzil (CC BY 3.0).
Recitations: recordings offered free by their publishers, converted to Opus. Built with
Flutter.

## License
MIT (`LICENSE`).
