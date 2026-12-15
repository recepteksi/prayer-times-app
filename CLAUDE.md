# Prayer Times (TV, phone, tablet, Mac, web) — context for Claude

**Git (2026-12-10): repo `recepteksi/prayer-times-app` (public, open source, charity). Claude runs
local git (branch, add, commit); the owner runs every remote command** (push, pull, fetch, PR,
merge — Claude writes them in its reply).
Flow as in `../quran-app`: `main` = releases, `dev` = working branch, both protected
(`.github/rulesets/protect-main-dev.json`, `.githooks/pre-commit`); work on
`feat|fix|refactor|chore/<name>` from `dev`, pull request into `dev` (squash). CI (`ci.yml`)
checks out `quran-sync` beside the app. Never commit the signing key, `key.properties`, the
Drive service-account key, `tool/quran/cache/` (13 GB) or `tool/quran/.venv/` (.gitignore).

Read this first. Details: `docs/HISTORY.md` (what was done), `docs/DECISIONS.md` (why),
`docs/TESTING.md` (how to verify). User-facing overview: `README.md`.

## Purpose
Offline prayer-times board, **one code base for Android TV, Android phones/tablets, iPhone/iPad, macOS and the web** (owner 2026-12-10: "not just a TV app anymore"; product name **Prayer Times**, store names "Namaz Vakti" / "Namaz Vakti Pano"; package/bundle ids keep `prayer_times_tv` — stores and installed copies depend on them). Started for a **mosque TV** (PEAQ 32A7000, Android, 32" HD, bought at MediaMarkt
2026-11-20, 14-day return). Shows Diyanet times for a chosen district (default **Pendik / İstanbul**, changeable in the menu), a countdown to the next prayer,
six tiles plus a **"Farza duruş"** (sabah) pill between "İmsak" and "Güneş", date/Hijri date, **verse + hadith (+ dua) of the day**, in **7 selectable screen designs** and **6 colour themes**.
Installed as an APK from USB; later versions arrive by **remote update** (docs/UPDATES.md). Display only — **no sound**.

## Owner's requirements (do not break)
- Opens **by itself every time the TV is turned on** (standby wake and cold boot).
- **Not a kiosk**: other apps must stay usable; Home goes to the TV's own launcher.
- Works **without Wi-Fi**; downloads the yearly table when Wi-Fi exists, stores it locally.
- If data is needed: a **small corner notice** asking for Wi-Fi — never break the design.
- Offline **calculation fallback** when no data can be fetched.
- **One timer** in the whole app; no performance problems (cheap TV hardware).
- Design taste: calm, one accent (gold by default; theme picks another calm one), hairlines; no neon.
  New designs must stay static (no blur/shadows/animation) — cheap 1 GB TV.
- **Code, names, comments, docs in English. Turkish UI text ONLY in `lib/presentation/base/ui/values/l10n/arb/app_tr.arb`** (English in `app_en.arb`)
  (Flutter gen-l10n; UI language is Turkish only, except the Android app name, localized in res/values-xx; Android-side texts are sent from Dart at startup).
  Turkish *content* (daily verses/hadiths) is data in `assets/data/daily.json`.
- Daily verse/hadith must work **without Wi-Fi** and stay small (bundled, ~0.4 MB).
- Chosen screen design **persists** across power cycles (`settings.json` in app storage).
- Never create accounts (Play Console etc.) — owner does. Git: see the rule at the top.
- TV views stay as they are when phone/touch views change (one code, different views per device).
- Reply to the owner in English (they write Turkish).

## Status (2026-12-05)
**Phone touch layout (2026-12-08/10, not released)**: top icons, swipe + dots, ⏮⏯⏭ bar, Vakitler/Kur'an tabs, menus as a bottom sheet (tap outside closes), own upright layout per design, phone browsers too — touch devices only, TV unchanged (docs/DECISIONS.md). **iOS + store updates (2026-12-08, not released)**: `ios/` + `macos/` added (bundle `com.recep.prayerTimesTv`, runs on the iPhone simulator and the Mac; owner signs in to Xcode with their Apple account). **App Store**: record "Namaz Vakti Pano" (iOS + macOS, "Namaz Vakti" was taken; team 8PB3FJ7CPA); iOS 1.9.3 (28) uploaded 2026-12-08 (built with beta Xcode 27.1, not submittable); iOS + macOS 1.9.3 (29) uploaded 2026-12-09 with Xcode 27.2 (27B52, GM); screenshots in `~/Desktop/AppStore-screenshots` (simulator, settings.json switched per shot) (`flutter build ipa` → `xcodebuild -exportArchive` destination upload, Xcode account; owner's go per upload). Store copies (Play / App Store) never self-update: one check asks the store (Play In-App Updates / Apple lookup) → notice + "Güncelle" row opens the store (docs/DECISIONS.md).
**Google Play (2026-12-08)**: "Namaz Vakti" 1.9.3+28 in review on closed test; production needs ≥12 testers for 14 days; privacy page https://prayer-times-tv.vercel.app/privacy (keep in sync). **v1.9.3+28 (Play AAB, not on Drive)**: "use my location" — devices with a location service ask once at start, nearest Diyanet district (GeoNames coordinates in places.json). **v1.9.2+27**: Google Play build (`--dart-define=STORE=play`, no Drive self-update; internal test 1.9.1+26 sent) and phones/tablets behave as a mobile app (no auto-start/notification/TV rows, system bars, Back leaves) — docs/DECISIONS.md.
**v1.9.1+26 (2026-12-08, on Drive)**: "Ekran açık kalsın" menu setting (default on; shows the TV's own sleep timer). **2026-12-08 refactor (no release)**: errors caught only in `lib/core/base/base_guard.dart` (BaseRepository/BaseService); checker refuses `catch` elsewhere (docs/ARCHITECTURE.md "Error handling"). Quran app: `../quran-app`. **v1.9.0+25 (2026-12-08, on Drive + web)**: Bicer whole Quran (114/114) + 32 checked passage recordings (`tool/quran/asr_identify.py` → `asr_passages.py` → `build_bicer.py`; new voice files are uploaded by the owner to Drive, then `drive_voices.sh bicer` → `build_audio.py`; changed files: `drive_replace.sh`). Kur'an Yolu meal, phone layouts.
**Web version** (same code, Flutter web) live at https://prayer-times-tv.vercel.app/app for webOS/Tizen/VIDAA browsers: `tool/build_web.sh` → `site/app`, Diyanet via `site/api/diyanet.js` proxy, storage = localStorage. Untested on a real non-Android TV.
Web voices (2026-12-05, site only): Drive files via `site/api/voice.js` proxy (4 MB parts) → blob → exact Opus seeking; fixes silent Altıkulaç + 2.6 s MP3 desync on the web. v1.8.2+24 (2026-12-05): **Tayyar Altıkulaç default** (own MMS word timings), **voices are downloads** (Kur'an menu → Sesler; files on the owner's Drive `prayer_times/quran_app/readers/<id>/` (moved from `quran_online` 2026-12-08, ids unchanged), `tool/quran/drive_voices.sh` → `build_audio.py`; nothing bundled, APK 51.6 MB), surah → ayah choice, replay removed. Checks: `tool/quran/check_module.py <id>`, `test/voice_manager_test.dart`. · v1.8.1+23 (2026-12-05, on Drive + web): **Quran mode** (see Open items) + English UI, mouse/touch control bar, separate Kur'an menu, playback continues under menus, whole Quran online (Afâsî), web plays each range in a fresh audio player (one reused element kept playing the old file), cleaned ayah/word timings, logo v2 icons, telemetry ping. v1.8.0+22 same day (first Quran release, web bug). Checks: `test/quran_data_test.dart` (timings ↔ shown words; 13 known source faults allow-listed), `packages/quran_sync/test/player_sources_test.dart` (fake audio backend: right file per range, fresh player on web), `tool/quran/.venv/bin/python tool/quran/check_sync.py` (bundled clips sample-aligned to the timed recording: 110/110). · v1.7.1+21 (**OTA source moved back from the site to Google Drive** — owner's choice. `UPDATE_URL` = the Drive update.json download URL (fixed id `1LSt3…IiUa`); a release overwrites that file **and** the APK file (id `1klwoJ…z3aI`) **in place** via the Drive REST API with `tool/push_drive.sh` + a short-lived OAuth token the owner mints — the Drive MCP connector can't content-replace. Every field TV (all ≤1.6.0, already polling this Drive id) auto-updates with **no migration**. Pushed to Drive 2026-12-02.) · v1.7.0+20 (menu now also picks **"Yazı tipi"** (Standart/Serif/Yuvarlak — bundled NotoSerif + Rubik variable fonts, Latin+Turkish, line-metrics patched to Roboto's so the fixed layouts hold) and **"Kenar boşluğu"** (overscan safe-area margin "None/Az/Orta/Çok"); both persisted. **OTA source moved from Drive to the site** — `UPDATE_URL` = `<site>/update.json`, `publish_site.sh` defaults `SITE_URL` to the live site so the `apk` URL is absolute; releases are now scriptable end-to-end. PassageView fit-cache now keyed by font too.) · v1.6.0+19 (app name by system language: values-xx/strings.xml, 14 languages, default "Prayer Times"; Turkish banner with name in drawable-tr-*, others symbol only; on the site) · v1.5.9+18 (new logo: icon, adaptive icon, TV banner) · v1.5.8+17 (menu update check installs even if Android wrongly reports the install permission missing; shows a diagnosis code) · v1.5.7+16 (version in menu) · v1.5.6+15 (passages fill their box, no scrolling) · v1.5.5+14 (scrolling passages) · v1.5.4+13 (max text size) · v1.5.3+12: "Farza duruş" pill (sabah; Otomatik via update.json / "Kış" imsak+30 / Yaz sunrise−30), no footer, true-scale timeline, minimal margins,
larger text, remote update live (owner's Drive update.json, docs/UPDATES.md), storage clean-up, two-column menu.
v1.4.0+8: 3 new designs (Mihrap, "Gün çizelgesi", Sade ve dua) + 6 colour themes (menu, persisted). v1.3.0: location menu (il → "ilçe", Diyanet list live + bundled), default Pendik. v1.2.3: real-TV fixes (menu focus, Skia, launch retries). On the PEAQ auto-open works only via **home mode** (owner confirmed). v1.2.2: ARB localization, daily verse/hadith (365 days), 4 designs (◂ ▸ on the remote or menu);
default design = "Vakitler ve ayet" (owner's final pick).
Tested on emulator Android TV 16. APK `~/Desktop/PrayerTimes.apk`, screenshots
`~/Desktop/PrayerTimes-screens/`. Real PEAQ = AOSP Android 14, 1 GB, no Play, no developer options (USB install only).

## Map
| Path | What |
|---|---|
| `docs/ARCHITECTURE.md` | **Layers and rules (read before changing code)**; `PROJECT-MAP.md` = generated file list |
| `lib/main.dart` | Composition root: DI (`application/di/injection.dart`, injectable), settings, palette, times, Android texts, run app |
| `lib/core/` | Constants (`ValueConstants`, `CharConstants`), `Failure`, `Either` helpers |
| `lib/domain/<feature>/` | Pure Dart: enums, read models, `*_rules.dart` (schedule, prayer calc, times, fajr, text case…), repository/service interfaces |
| `lib/application/<feature>/use_cases/` | One use case per action (load times, change place, read/write settings, check update…) |
| `lib/application/board/cubit/home/` | `HomeCubit` = the **one timer**, all board actions; `HomeState` (`revision` forces rebuilds for equal states) |
| `lib/infrastructure/<feature>/` | Repositories/services: times (bundled + downloaded + estimate), places, daily, settings (`settings.json`), quran session + voice downloads, update, telemetry, device channel |
| `lib/infrastructure/network/diyanet_client.dart` | Diyanet lists + yearly-table download/parser |
| `lib/infrastructure/platform/` | Android vs web: file store, HTTP, browser bridge (web update, full screen, fonts) |
| `lib/presentation/board/pages/home/` | `home_page.dart` (BlocProvider) → `body/home_body.dart` (1280×720 canvas, keys, focus) |
| `…/home/widgets/canvas/` | One file per board part and layout (7 times designs + 2 Quran designs, painters) |
| `…/home/widgets/menu/` | `home_menu_items.dart` (rows of each menu), `menu_panel.dart`, `place_picker.dart`, `choice_picker.dart` |
| `…/home/widgets/overlay/` | Mouse control bar, corner button, footer notice, design pill |
| `lib/presentation/base/ui/values/` | Palette/themes, sizes, spacing; `l10n/` = ARB files, `strings`, `*_copy.dart` (enum → text) |
| `web/`, `tool/build_web.sh` | Web shell (index.html, wake lock, Roboto weights) and build → `site/app` |
| `site/api/diyanet.js`, `site/api/voice.js` | Vercel functions: Diyanet proxy, Drive voice proxy (web only) |
| `site/api/{_log,t,apk,logs}.js` | Usage log in Upstash Redis: page views/clicks (`/api/t` beacon), every `/apk` download (logs then 302), app pings; private page `/logs?key=<LOG_KEY>` (+`&csv=1`). No cookies, no raw IPs (HMAC visitor id). LOG_KEY in `~/.config/prayer-times-tv/log-key` |
| `site/photos.html`, `site/api/{photos,backgrounds,_photos}.js` | Background photo panel `/photos?key=<LOG_KEY>` (add, edit, publish without a deploy; stored in the same Redis) and the list + photos the apps read |
| `tool/deploy_site_only.sh` | Site-only deploy that keeps the live release files; never `vercel deploy` straight from `site/` |
| `tool/check_structure.dart` | Architecture checker (layers, names, no bare numbers/strings, docs, tests mirror lib) — must be clean |
| `android/.../AutoStart.kt` | Auto-start prefs, open board (with 1-px overlay anchor), home-mode alias toggle |
| `android/.../WatchService.kt` | Foreground service; listens SCREEN_ON → open board |
| `android/.../BootReceiver.kt` | BOOT_COMPLETED / package replaced → watcher + open board |
| `android/.../Updater.kt` | Remote update: update.json → download → SHA-256 → PackageInstaller |
| `android/.../PlayUpdate.kt` | Play copies: In-App Updates API check + open Play's update |
| `ios/Runner/AppDelegate.swift` | iOS side of the `prayer_tv/platform` channel |
| `macos/Runner/MainFlutterWindow.swift` | macOS side of the same channel |
| `android/.../MainActivity.kt` | MethodChannel `prayer_tv/platform` (status, isOnline, settings intents…) |
| `assets/data/times_9545.json` | Diyanet 2026 Pendik table (bundled default; `tool/bundle_times.dart`) |
| `assets/data/places.json` | 81 provinces, 869 Diyanet districts with ids (fetched 2026-11-23) |
| `assets/data/daily.json` | 365 days: verse (Turkish + Tanzil Arabic), hadith, prayer + refs |
| `test/` | Mirrors `lib/`: infrastructure tests + the real home page on 1280×720 (`home_page_test.dart`), shots (`home_shots_test.dart`, `SHOTS_DIR`) |
| `tool/calibrate.dart` | Fits calc offsets vs official table |
| `tool/daily_content/` | OCR (macOS Vision) + parser that produced `daily.json` |
| `site/` | Static download site (Turkish), for Vercel: `index.html`, `img/`, `download/` (newest APK only), `update.json`, `vercel.json` (`/apk` → newest APK) |
| `tool/brand/` | Logo masters (owner's final, 2026-11-29; crescent on top, cloud in the 5th arch) + `make_icons.py` → launcher icons, adaptive foreground, TV banner, site + web icons (`--web-only` skips Android). `v1.6.0/` = masters in APK 1.6.0 (star on top, crescent in arch 5) |
| `tool/publish_site.sh` | Copies the release APK into `site/`, writes `site/update.json` (app update format + size/date); site now serves `/app` + download page only |
| `.github/workflows/release.yml` | **Merge into `main` = release** (tag, APK/AAB, Drive, Play, App Store Connect, web, GitHub release; targets = `distribution/release-targets` (now `drive` only, owner 2026-12-14) AND a repo variable) — `docs/RELEASING.md` |
| `tool/release.sh` | Local fallback: **one-command OTA release**: version guard → `flutter test` → build → `push_drive.sh` (no Desktop copy) |
| `tool/push_drive.sh` | Overwrites the Drive APK + update.json in place via the Drive REST API, service-account auth (`--check` = test only) |
| `.claude/skills/release/` | Claude skill: exact release steps (bump → `tool/release.sh` → record) |

## Commands
```
export JAVA_HOME=/opt/homebrew/opt/openjdk@17
flutter gen-l10n   # after editing the ARB files (also runs on build)
flutter analyze && dart run tool/check_structure.dart && dart run tool/generate_project_map.dart && flutter test   # gate
flutter test && flutter build apk --release && cp build/app/outputs/flutter-apk/app-release.apk ~/Desktop/PrayerTimes.apk
tool/build_web.sh && (cd site && vercel deploy --prod)   # web version → /app
flutter build appbundle --release --dart-define=STORE=play   # Google Play AAB: no Drive self-update (docs/DECISIONS.md "Google Play build")
```
Emulators: `TV_1080p` (Android TV 14), `TV_1080p_API36` (Android TV 16), `Nexus_10` (tablet).
See `docs/TESTING.md` for the adb test script.

## Must keep
`android/prayer-times-release.jks` + `android/key.properties` (signing key; updates only install over
the same key). Bump `version:` in `pubspec.yaml` for every APK given to the owner.

## Open items / ideas
- **Two modes (1.8.x)**: Vakitler mode (7 designs) and Kur'an mode (quranSide/quranBand). ◂ ▸ (also mouse bar, phone swipe/dots, settings row) cycle within the mode; the **mode changes only in the menus** (owner 2026-12-14: no ▲/▼ or channel ±; phones keep their bottom tabs); OK on a Quran screen opens the separate Kur'an menu (first row = back to Vakitler, last = Ayarlar…). `SettingsStore.lastDesign(quran:)` remembers each mode's design. Pointer (mouse/touch, also on Android) shows a bottom control bar (◂ ▸, ayah ⏮⏯⏭, volume, replay, Kur'an menu, settings); web/desktop also keep a corner button. Every surah also has an online clip (`url`, streamed when online); bundled passages play offline; no audio → words highlighted at reading pace. Web first paint = HTML clock/date (no splash). User guide on the site: `site/index.html#kullanim` — keep it in sync with key/menu changes.
- **Quran screen (released in 1.8.x)**: `../quran_sync` (own project since 2026-12-08, shared with `../quran-app`; text + Diyanet/Saheeh meal, player, word-highlight reader; no timer of its own — host calls `tick()`), app side `lib/infrastructure/quran/services/quran_session_service.dart` + canvas `quran_*` layouts (designs `quranSide`/`quranBand`; sound only while one is on screen), menu rows Dil / Kur'an okuyan / Okunacak (`choice_picker.dart`), English UI (`app_en.arb`). Audio: `tool/quran/build.sh` (default `alafasy:parts`, 79 MB, loudnorm −14 LUFS) → `assets/quran_audio/`; web streams the same clips online. Altıkulaç is the default (done in 1.8.2). **Architecture restructured 2026-12-05** (DDD/Clean, LGS rules; docs/ARCHITECTURE.md), every feature re-checked on the TV emulator and web. **Next release waits** until İsmail Biçer is complete (needs the owner's "hatim" parts ("cüz") 16–29) — owner: "a new version when all checks finish and 2 readers completed".
- **Usage logs (2026-12-05) LIVE**: Upstash Redis `prayer-times-logs` (free, fra1, owner accepted terms) connected → `KV_REST_API_*` env; `/logs?key=…` works. Vercel Web Analytics enabled (Hobby, free). TV ping (`telemetry.dart`) ships with the next APK release.
- Logo v2 (2026-11-29): crescent on top, cloud+sparkle in the 5th arch. Live on the site and web app only; Android res still the 1.6.0 logo. Next APK: run `python3 tool/brand/make_icons.py` (no flag) before building.
- **OTA served from Google Drive (since v1.7.1, reverted from the site).** `UPDATE_URL` = the Drive
  update.json download URL (fixed id `1LSt3wycu5MQF4kYpSrynFee8W9EoIiua`); it names the APK, a fixed-id
  Drive file (`1klwoJZPw9fP30YTwkzBaa18wL1vwz3aI`). A release = `flutter build apk --release` then
  **`tool/release.sh`** (after bumping pubspec) — it pushes via `tool/push_drive.sh`, which **overwrites
  both files' bytes in place** via the Drive REST API (keeps ids/URLs). Auth = service account
  `the Drive publishing service account` (key `~/.config/prayer-times-tv/drive-sa.json`,
  never commit/print), folder `prayer_times` shared to it as Editor — **no human token needed**. Use the
  project skill **`release`** (`.claude/skills/release/SKILL.md`). Owner asking for a release = the go.
  The Drive **MCP connector can't do the push** (metadata-only `update_file`; `create_file` makes a
  new id). `~/Desktop/PrayerTimes.apk` = 1.7.1, already pushed to Drive 2026-12-02. No migration needed —
  every field TV already polled this id. (Site `publish_site.sh`/Vercel still serve `/app` + download page only.)
- PEAQ quirk (2026-11-27): "Bilinmeyen uygulamaları yükle" showed Prayer Times allowed, but the app kept
  saying "needs permission" until the TV was power-cycled. 1.5.8 tries anyway on a manual check.
- Daily texts are OCR'd: ~40 slips fixed by hand, more may remain — owner/imam spot-check welcome.
  Hadiths show Turkish only (no reliable Arabic source); verses ≤3 ayahs show Tanzil Arabic.
- Real-TV test on PEAQ (standby ×3–4, unplug, YouTube in front). If auto-open fails → menu "home mode".
- Check if the PEAQ has Google Play (certified?) — affects 2027 developer-verification for sideloads.
- Download site LIVE: https://prayer-times-tv.vercel.app (Vercel project `prayer-times-tv`, deploy `cd site && vercel deploy --prod`; owner allowed Claude to deploy). SEO in place (title/description, canonical, OG, JSON-LD SoftwareApplication, robots.txt, sitemap.xml, favicons). Google Search Console verified (HTML tag in `<head>`, keep it) + sitemap submitted 2026-11-29; 'request indexing' hit the daily quota. Bing/Yandex webmaster need the owner's accounts. Git: see the rule at the top. Later the app's UPDATE_URL could point at `<site>/update.json` instead of Drive.
- Other TVs: web version at /app (browser, no auto-open). Native: Samsung = flutter-tizen (separate build, no auto-open), LG = Flutter webOS only webOS 26+, VIDAA = no sideload → for auto-open recommend an Android TV stick.
- Play Store publishing only if owner wants (needs owner's developer account; see DECISIONS.md).
- Diyanet lists only some districts per province (İstanbul: 19). A place switches only after its table is
  downloaded (no coordinates for an offline calc); bundled/previously chosen places switch offline.
