# Testing

## Gate (run all before any release)
```bash
flutter analyze && dart run tool/check_structure.dart && dart run tool/generate_project_map.dart \
  && flutter test && (cd ../quran_sync && flutter test)
```
Site API tests: `node --test tool/site_tests/remote_test.js tool/site_tests/voice_test.js` (pass the
files, not the folder).
Native code (rest and wake, opening by itself, updates…) is tested in `../flutter-libs/<name>`, no emulator needed; after a `flutter build apk` in its `example`:
`cd example/android && JAVA_HOME=/opt/homebrew/opt/openjdk@17 ./gradlew :<name>:testDebugUnitTest`.
Page tests get their device from `test/infrastructure/device/services/fake_device.dart`.
Tests find words through `strings.<key>`, never typed text; `check_structure` refuses a
`find.text('…')` whose text is an app text (`tool/structure/test_rules.dart`). Data such as a place
or surah name may be typed.

Tests mirror `lib/` (see docs/ARCHITECTURE.md):
- `test/infrastructure/times/…` parser = bundled JSON, official day, 2027/2036 estimates, offline,
  place switching, clean-up; `…/place/` lists; `…/daily/` 366 days complete; `…/settings/`
  persistence, old format, corrupt file, fajr rule; `…/quran/` voice downloads, audio data ↔ text.
- `test/presentation/board/pages/home/home_page_test.dart` the real page on 1280×720 with real DI
  and fonts: every design × theme × language × font, menus fit, first row focused, Quran menu,
  mouse bar, ▲ mode / play, surah → ayah pick, reading kept across a mode switch.
- `test/presentation/base/ui/string_lists_test.dart` Turkish upper case.

## Emulator test (Android TV)
```bash
export PATH=$HOME/Library/Android/sdk/platform-tools:$HOME/Library/Android/sdk/emulator:$PATH
PKG=com.recep.prayer_times_tv
top(){ adb shell dumpsys activity activities | grep -m1 topResumedActivity | grep -oE "u0 [^ ]+"; }
emulator -avd TV_1080p_API36 -no-snapshot-load -no-audio &          # or TV_1080p (Android 14)
adb wait-for-device; until [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 3; done
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -n $PKG/.MainActivity                             # open once (stopped state)
adb shell appops set $PKG SYSTEM_ALERT_WINDOW allow; adb shell appops write-settings
adb shell input keyevent KEYCODE_HOME; adb shell input keyevent KEYCODE_SLEEP; sleep 4
adb shell input keyevent KEYCODE_WAKEUP; sleep 5; top                # expect our MainActivity
adb reboot; adb wait-for-device; sleep 60; top                        # expect our MainActivity
adb logcat -d | grep -c "Background activity launch blocked"         # expect 0
adb emu kill
```
- Remote keys: `KEYCODE_DPAD_CENTER` opens the menu (first press may only switch touch mode on
  tablet emulators), `KEYCODE_BACK` closes it.
- Screenshot: `adb exec-out screencap -p > shot.png`.
- Designs: `KEYCODE_DPAD_RIGHT` / `LEFT` switch; `am force-stop` + `am start` must reopen the same design.
- Another day's content (the emulator image can't set the date): build with
  `--dart-define=DEMO_DAY_OFFSET=2` (shifts the board's clock by days). Never ship that build.
- Offline / estimated mode: `adb root; adb shell svc wifi disable; adb shell settings put global
  auto_time 0; adb shell date 010509002027.00` → corner notice "Hesaplanmış vakitler…".
- CPU: `adb shell top -b -n 3 -d 3 -p $(adb shell pidof $PKG)` (~1%).
- Feature walk (done 2026-12-05 after the restructure, shots `~/Desktop/PrayerTimes-screens/v2-arch/emu/`):
  Quran ▲ play, Quran menu, readers (✓, instant switch), surah → ayah, voices; mode only from the menus (▲ ▼ / channel ± change nothing on a times screen)
  switch; ◂ ▸ designs; settings: colours, language, font, margin, location (live district
  download, offline switch to a bundled one), fajr rule, update now, app update check, auto-start;
  wake + reboot auto-open; everything persists across restart.

## Web
`tool/build_web.sh`, then `cd site && python3 -m http.server 8765 --bind 127.0.0.1` and open
`http://127.0.0.1:8765/app/`. Locally there is no `/api/*` (no Diyanet proxy, no voice proxy):
bundled lists only and the Quran says it has no sound — expected. Check keys, menus, mouse bar.

## Screenshots of every design
`SHOTS_DIR=/some/dir flutter test test/presentation/board/pages/home/home_shots_test.dart` (does nothing without SHOTS_DIR).

## Remote update
See docs/UPDATES.md ("Emulator test").

## Real TV checklist (PEAQ)
1. Play Store present? (certification check)
2. Install from USB, open once, menu → permission → enable "Prayer Times".
3. Wait ~30 min (permission persists), then: remote off/on ×3–4, unplug once, YouTube → off/on.
4. If it doesn't open: TV setting for power-on input; else menu → home mode; else return (14 days).
