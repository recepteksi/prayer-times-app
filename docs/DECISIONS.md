# Decisions and facts (why things are the way they are)

## Platform
- **Android, not webOS**: webOS (incl. LG-licensed webOS Hub on Sunny/Axen) has no auto-launch at
  power-on and dev-mode apps expire. Android allows sideload + boot/standby auto-open.

## Auto-start
- Most TVs **suspend** instead of powering off → power-on = SCREEN_ON, not a boot. Hence
  `WatchService` (foreground, type `specialUse`) registering SCREEN_ON at runtime, plus `BootReceiver`.
- Android 10+ blocks background activity starts unless the app holds **"display over other apps"**
  (SYSTEM_ALERT_WINDOW). Android 15+ (targetSdk 35+) additionally requires a **visible window** →
  `AutoStart.openBoard` adds a 1-px transparent overlay, launches after 300 ms, removes after 3 s.
- Android delivers no boot broadcast to an app **never opened** (stopped state) → owner must open once.
- Appops permission is persisted lazily (≤30 min / normal shutdown).
- HOME launcher mode is only a backup (`.HomeAlias`, disabled by default): owner doesn't want the TV
  locked to this app.
- If the TV's own app (live TV/HDMI) opens after ours at power-on it may cover us → TV setting
  "power-on input" or home mode.

## Data
- Diyanet page `https://namazvakitleri.diyanet.gov.tr/tr-TR/9541` (redirects to the slug URL) has
  a yearly table (`table-caption-yearly`) for the **current year only**. Next year appears ~January.
- Awqat Salah API needs credentials → not used.
- Pure formula misses Diyanet's seasonal maghrib/isha offsets (±2 min); the **same-day delta**
  method (official time of same date in a stored year + calc difference) stays ≤2 min next year,
  ≤3 min ten years out. Calc params: fajr 18°, isha 17°, Shafi asr, offsets [0,-7,5,4,7,0].
- Time is always the **chosen place's** clock computed from UTC (TV time zone may be wrong): UTC+3 in Türkiye, the
  city's time zone elsewhere ("Places outside Türkiye" below).
- Network politeness: no polling of Diyanet; one request when needed, then 30 min / 24 h backoff.

## Performance
- One timer only; per-second work = two `Text` widgets. Measured ~1% CPU on emulator.
  Timer stops when another app is in front.

## Language
- Flutter gen-l10n with `lib/l10n/app_tr.arb` as template (owner asked for the standard way).
  Locale is fixed to `tr` (a mosque board, not the TV's system language).
- `strings` = `lookupAppLocalizations(appLocale)` so non-widget code (date format, schedule,
  Android texts) can use it; lists (months, weekdays, prayers) are an extension in `strings.dart`
  because ARB has no arrays. Hijri month names and Diyanet's domain are data, not UI text.
- Use `strings.upper()` for Turkish casing.

## Daily verse / hadith (2026-11-21)
- Source: Diyanet's "Din Görevlisi ile 365 Gün" PDF the owner sent (one verse, hadith, prayer,
  fatwa per day). It is a scan → OCR with macOS Vision (tr + ar), parsed by
  `tool/daily_content/build_daily.py` (section headers, references, OCR quote/diacritic slips,
  hand fixes). Fatwas are not shown (long, not board material).
- Arabic OCR was unusable. Verses: Arabic taken verbatim from **Tanzil** Uthmani text by sura/ayah
  when the reference is a single range of ≤3 ayahs (338/365). Tanzil licence: CC BY 3.0, no
  changes, credit + link → footer "Kur'an metni: tanzil.net", notice kept in `daily.json`.
  Hadiths: Turkish only (no reliable Arabic source; wrong Arabic on a mosque screen is worse
  than none).
- Bundled, not downloaded: Wi-Fi comes and goes and there is no free official API; 0.4 MB
  (≈0.13 MB compressed in the APK) is negligible for the TV's 8 GB storage, ~1 MB RAM when parsed.
- Day of year → entry, so a date always shows the same text; day 366 wraps to day 1.
- Long texts are split at sentence ends into pages (15 s) instead of shrinking below readable size.
- Arabic font: Android's system Noto Naskh Arabic renders the Uthmani marks correctly (checked on
  Android TV 16); no bundled font.

## Screen designs (2026-11-21)
- 4 designs, ◂ ▸ on the remote switches directly (a small label shows the name for 4 s), menu item
  too. Persisted in `filesDir/settings.json` (write-then-rename; corrupt file → default).
- Default (no saved choice) = "Vakitler ve ayet" (`balanced`) — owner's final pick from the
  screenshots (2026-11-21; briefly "Ayet ve hadis" before).
- Sky painter takes `mosqueScale` (0 hides the silhouette) so designs reuse the same background.

## Distribution / Play Store (researched 2026-11-20)
- Only **Google-certified** Android/Google TVs have Play. PEAQ 32A7000 not found on an official
  list; likely certified (Netflix/Prime/Disney+ listed) — verify on the device.
- **Android developer verification**: live 2026-09-30 in BR/ID/SG/TH, global from 2027, applies to
  certified devices incl. Android TV/Google TV. Unverified sideloads → extra warning flow; adb
  install still works. Long-term: verified developer or Play.
- Play publishing (new personal account): $25 + ID check (days) → **12 testers × 14 days** closed
  test → production access + review (≤7 days typical) → TV quality review. **~3–5 weeks.**
  Faster: internal testing track (no 12/14 rule) installed via Play on the TV.
- Play risk: self-opening over other apps may be seen as disruptive; `specialUse` FGS needs a
  declaration. A Play build might need home-mode only.
- Owner must create any accounts; Claude never does.

## Morning prayer and remote update (2026-11-27)
- "Sabah namazı" = imsak + 30 or sunrise − 30 (owner's two options, Diyanet's winter/summer instruction);
  shown as a small pill over the "İmsak/Güneş" boundary (owner's choice after trying a 30-s swap and a 7th
  tile). The countdown still counts to the official times. "Otomatik" reads the rule from update.json.
- Remote update via a self-hosted `update.json` (no Play, no GitHub). Security: HTTPS only (release),
  SHA-256 in the manifest, and Android's same-signing-key rule. Silent installs need the app to be its own
  installer of record (true after the first remote update) and `UPDATE_PACKAGES_WITHOUT_USER_ACTION`.
- Auto checks avoid ±15 min around prayer times because installing restarts the board.
- Hosting on the owner's Google Drive (owner chose 2026-11-27); update.json keeps its ID via "Manage versions".

## Web version (2026-11-29)
- **Flutter web of the same code** rather than a separate HTML/JS board: all 7 designs, themes,
  verse/hadith and the menu stay one codebase. Cost: ~13 MB first load (CanvasKit), then cached.
- CanvasKit (JS) build, served from the site (`--no-web-resources-cdn`), not Wasm: TV browsers are
  older Chromium; skwasm needs newer features. Other renderers/symbols are deleted from `site/app`.
- Roboto Thin/Light/Regular/Medium/Bold ship in `web/fonts` (loaded only on the web) so the thin
  clock digits look like on Android; the APK is unchanged.
- No auto-open on power-on in a browser (webOS/Tizen don't allow it for web pages) — Android TV
  stick stays the recommendation for mosques that need it. Wake Lock keeps the screen on where supported.

## Selectable font + margin (v1.7.0)
- Owner wanted the font and an edge margin pickable in the menu, in the colour-theme style, **without
  changing the layouts**. So: cycle-on-press menu rows, persisted, exactly like the theme.
- Fonts bundled as **variable** TTFs (one file per family, all weights) subset to Latin + Turkish to
  stay small (~300 KB total). Declared in pubspec → Flutter loads them on Android **and** web, offline.
- Fonts' line-metrics are **normalised to Roboto's** (a standard metrics-patch): different faces have
  taller line boxes (Rubik ≈1.53×em vs Roboto ≈1.20×) that overflowed the tight fixed layouts. Patching
  win/hhea/typo asc·desc·gap to Roboto's ratios makes any face drop-in; glyphs are untouched. The design
  test now renders every design under each font (margin = max) to prove no overflow.
- Margin is a proportional `Padding` **outside** the 1280×720 `FittedBox`, so the whole board (menu and
  notices included) scales down into the inset uniformly. Default None = unchanged look.

## OTA hosting moved to the site (v1.7.0)
- Drive needed a manual "Manage versions" upload each release (same file ID), which the Claude Drive
  connector can't do (it won't write files it didn't create, and a new upload would change the ID and
  break the link). The download site already hosts `update.json` + the APK and Claude may deploy it, so
  `UPDATE_URL` now points there and `publish_site.sh` writes an absolute `apk` URL — the whole release is
  scriptable. Prod deploy still needs the owner's go (it reaches the TV). ≤1.6.0 TVs migrate via Drive
  once (or USB); from 1.7.0 on, updates come from the site.

## OTA back to Google Drive via the REST API (v1.7.1) — supersedes the above
- The owner did not want the APK on the public site ("can't store the APK there, builds take time, not
  safe") and chose Google Drive. So `UPDATE_URL` reverted to the Drive update.json (fixed id).
- The real blocker before was never Drive itself — it was *how* to overwrite the file. Resolved by the
  **Drive REST API with an owner-minted OAuth access token** (scope `…/auth/drive`): `tool/push_drive.sh`
  does `PATCH …/upload/drive/v3/files/<id>?uploadType=media` on both the update.json and the APK, which
  replaces their bytes in place (a new revision — the "Manage versions" op) and keeps their ids/URLs.
- The Claude Drive **MCP connector still can't do this**: `update_file` is metadata-only and `create_file`
  makes a new id; it's also signed into a non-owner account (`canEdit:false`). Reconnecting as the owner
  wouldn't help (no content-replace capability). Hence the token path, not the connector.
- The owner mints the token each release (short-lived ~1 h; the push reaches the TV → owner's go). Never
  stored. **No migration cost**: every field TV already polled this Drive id. The site keeps `/app` +
  the download page but the app no longer reads the site's update.json.

## Google Play build (2026-12-08)
Owner created the app in Play Console. A Play copy must be updated **only by Play** (Play policy
forbids self-updates; `REQUEST_INSTALL_PACKAGES` would also need a declaration Play would refuse).
- Build: `flutter build appbundle --release --dart-define=STORE=play` → `build/app/outputs/bundle/release/app-release.aab`.
  No Gradle flavors, so every APK path and `tool/release.sh` stay as they were.
- `build.gradle.kts` decodes Flutter's `dart-defines`; with `STORE=play` it overlays
  `android/app/src/play/AndroidManifest.xml` (removes the two install permissions) and sets
  `BuildConfig.SELF_UPDATE=false`.
- `Updater.selfUpdate()` = `SELF_UPDATE` **and** the installer is not `com.android.vending`. When false,
  update.json is still read (for `fajrRule` / "Otomatik") but nothing is downloaded or installed, and the
  status reports `selfUpdate:false` → the menu hides "Uygulama güncellemesini denetle".
- The USB/Drive build (plain `flutter build apk`) is unchanged. Same package name and versionCode
  sequence on both channels; Play needs each upload's versionCode above its last one.

## Phones and tablets behave like a mobile app (2026-12-08, v1.9.2+27)
Owner: "on phones the app should work like a mobile app, not like a TV app". `AutoStart.isTv()` =
UI mode TELEVISION, or the leanback feature without a touchscreen (2026-12-11: a phone whose
firmware declares leanback showed the TV layout with no usable buttons); since 1.10.3 a finger touch also
switches the board to the phone layout (`HomeBody._fingerSeen`; 1.10.2's phone still reported a TV,
and phone browsers in "desktop site" mode pass for a computer). A TV remote or mouse never sends a
finger touch; an upright screen alone does not count (a mosque TV may hang upright). **Real cause (1.10.4):**
the Play build drops REQUEST_INSTALL_PACKAGES, and `canRequestPackageInstalls()` then throws, so the
whole `status` call failed and the default (`tv` = true) held on every Play phone: TV layout, TV menu
rows, hidden status bar. `MainActivity.canInstall()` now answers false instead. Test Play-only paths
with `flutter build apk --release --dart-define=STORE=play` on a phone emulator. status reports `tv`. Not a TV →
- never opens by itself: `AutoStart.enabled()` is false, so no boot/wake launch and no WatchService
  (no permanent notification);
- "Ekran açık kalsın" defaults to off (still in the menu);
- menu hides auto-start, home mode, other apps, date/TV settings, TV sleep timer, "Kenar boşluğu";
- status and navigation bars stay visible (`edgeToEdge`, light icons), the board sits inside them;
- Back with no menu open leaves the app (on a TV it still does nothing).
TVs are unchanged (checked on TV_1080p_API36: watcher runs, reopens on wake, screen kept on).
Check: `test/presentation/board/pages/home/home_page_test.dart` (status `tv:false`).

## "Use my location" (2026-12-08, v1.9.3+28)
Owner: the app may use the device's location to pick the right district; ask at start when the
device has a location service.
- `assets/data/places.json` districts now carry `lat`/`lon` (the district's town) from GeoNames
  (CC BY 4.0, credited in the menu's source line), added by `tool/places/add_coordinates.py`
  (seat nearest the district area; ordinary towns only within 30 km of it, seats 60 km; else the
  area point — village homonyms put four districts (Antalya, İzmir, Adana, Osmaniye) far off before that rule).
- Android: `ACCESS_COARSE_LOCATION` only (approximate is enough; location features
  `required="false"` so Play still lists TVs). `Locator.kt` uses LocationManager (works without
  Play services): a fix from the last 30 min, else every enabled provider at once, first wins,
  20 s limit. The position never leaves the device.
- Status `canLocate` = location feature + a non-passive provider. When true (phone, tablet, or a
  TV box with location — the Android TV emulator has one) the board asks **once** at start
  (`settings.json` `locationAsked`) and the menu shows "Konumumu kullan". Nearest district
  (`PlaceRules.nearest`, ≤80 km, else "no Diyanet district near") → the normal place change
  (table download needs internet). Same district → "already chosen" message.
- Checked on the Nexus_10 emulator (GPS in central Ankara → Ankara, times switched) and TV_1080p_API36
  (dialog at first start). Tests: `places_data_test.dart`, `home_page_test.dart`, settings test.

## Privacy policy page (2026-12-08)
Play needs a privacy-policy URL: `site/privacy.html` → https://prayer-times-tv.vercel.app/privacy
(English URL, owner's wish; `/gizlilik` redirects there; footer link + sitemap; deployed). It states what really leaves the device: the daily ping
(random install id, version, chosen district, design, colours, font, platform; Vercel's
IP-derived country/region/city, user agent, HMAC visitor hash, no raw IP; newest 100,000 events).
Coordinates never leave the device, but the district chosen from them is in the ping, so the
Play data-safety form should list approximate location (analytics). Contact = the developer email
on the Play listing (owner's address not put on the page). The app's menu source line names the URL.
Keep the page in sync when the ping or permissions change.

## Store copies are updated by their store only (2026-12-08)
Owner: "Self update shouldn't work on stores; make one system to check on Apple and Play stores."
One check (`UpdateService.check`, same timer, menu row and corner notice), three sources:
- **USB / Drive APK** (mosque TVs): unchanged — update.json → download → SHA-256 → install.
- **Google Play copy** (STORE=play build, or any copy Play installed): nothing is downloaded.
  update.json is read only for the morning-prayer rule; Play's **In-App Updates API**
  (`PlayUpdate.kt`, `com.google.android.play:app-update`) says if a newer version is published →
  `inStore`. "Güncelle" opens Play's own full-screen update, else the app's Play page.
- **iPhone / iPad (App Store)**: never self-updated (App Review 2.5.2). Apple's public lookup
  `itunes.apple.com/lookup?bundleId=…&country=<device region, default tr>`
  (`AppStoreLookupService`) gives the newest version; `UpdateRules.isNewer` compares names;
  "Güncelle" opens the App Store page. Apple caches the lookup up to ~a day.
A newer store version shows a small corner notice ("Yeni sürüm … · Ayarlar → Güncelle") and a
menu row "Güncelle: sürüm … (Google Play / App Store)". Play/App Store also auto-update on their own.

## iOS target (2026-12-08)
`flutter create --platforms=ios --org com.recep` → bundle id `com.recep.prayerTimesTv`, display
name "Namaz Vakti", `ITSAppUsesNonExemptEncryption = false`. `ios/Runner/AppDelegate.swift` answers
the `prayer_tv/platform` channel: filesDir (Application Support), isOnline (NWPathMonitor), status
(tv false, store "apple", appId), setKeepScreenOn (idle timer), openStore; all else is "not
implemented" → Dart fallbacks. No location yet (canLocate false). No Apple TV: Flutter has no tvOS.
Signing/App Store Connect are the owner's (their Apple Developer account).

## macOS target (2026-12-08)
Owner asked whether it can run on a Mac too. `flutter create --platforms=macos` (same bundle id
`com.recep.prayerTimesTv`, so one App Store Connect record can hold the iPhone and the Mac app
— "universal purchase"). App name "Namaz Vakti", sandbox + `network.client`, window opens at
1280×720. `macos/Runner/MainFlutterWindow.swift` answers the channel like iOS (keep screen on =
display-sleep assertion). Updates: Mac App Store via the same lookup (`entity=macSoftware`).
Mouse UI already existed (control bar + corner button: `usesPointer` is true on macOS).

## Design keys back, mode only from the menus (2026-12-14)
Owner, the same day the design was moved into the settings only: "We should add back design change
with right left but mod change should be made with just menu". ◂ ▸ (remote/keyboard), the mouse
bar's ◂ ▸, the phone swipe and dots change the design within the mode again (and the settings'
"Ekran tasarımı" row). The mode (Vakitler ⇄ Kur'an) no longer changes by ▲ ▼ on a times screen,
channel ± or the mouse bar's mode button: only the settings' first row "Kur'an moduna geç" and the
Kur'an menu's first row "Vakitler moduna dön". A stray ▲ on the mosque TV must not turn the board
into the Quran screen. Phones keep their "Vakitler" / "Kur'an" bottom tabs (a deliberate tap, the
mobile pattern). On a Quran screen ▲ / ▼ still play-pause / replay the ayah.

## Phone/tablet touch layout (2026-12-08)
Owner: the app "is still not like a mobile app"; TV and similar products must stay the same.
Only for touch devices (`!web && !tv && !usesPointer`: Android/iOS phones and tablets; Mac,
web and TVs keep the remote + mouse layout). The remote's keys map to mobile patterns:
OK → settings icon top right (+ Quran-menu icon on the Kur'an tab); ◂ ▸ → swipe the board,
dots below; ▲ ▼ / channel ± → "Vakitler" / "Kur'an" bottom tabs; ▲ / media keys → ⏮ ⏯ ⏭ bar
above the tabs; volume → the phone's own keys. The hidden tap-to-show control bar is off there.
Texts naming remote keys have `…Touch` ARB variants chosen by `TouchWording.on`.

**2026-12-10, owner: "suit mobile screen, dialog buttons mobile too, TV must not change; one code,
different views".** On touch only:
- **Menus and pickers are a bottom sheet** (`widgets/phone/phone_menu_sheet.dart`) at the screen's
  own size, outside the scaled canvas, so rows are 48 dp (`AppButtonSizeEnum.touch`). Header ← (one
  level up: `_parentOf` in `home_body.dart`) and ✕; the "Kapat"/"Geri" rows are left out. Owner:
  **a tap outside closes it**; a swipe down too; the phone's Back goes one level up. Same rows
  (`HomeMenuItems`), info lines (`MenuInfo`) and pickers (`MenuPicker`, `touch: true`) as the TV
  panel, which is unchanged.
- **Every design has its own upright layout** (owner: "screen designs are same in mobile, user
  can't feel changes"): `classic` 2×3 tiles over the mosque (`PrayerGrid`), `balanced` list +
  cards, `verse` texts first + slim strip, `clock` huge clock + mosque, `mihrab` arch
  (`ArchPainter` takes its size; defaults = the TV arch) with times below, `timeline` a vertical
  day line (`DayColumn`), `simple` calm + the prayer of the day; `quranSide` (reader + list
  block) / `quranBand` (reader + slim band).
  `backdropOf(portrait:)` places the mosque upright.
- **A browser on a phone/tablet is touch too** (owner saw buttons appear only after a tap: that is
  the web's mouse layout). `usesPointer` is false on the web when Flutter web reports Android/iOS;
  desktop and TV browsers (webOS/Tizen report Linux) keep the mouse layout. Caveat: a browser on an
  Android TV would get the touch layout.
`home_page_test.dart` "a touch phone…" checks the upright designs, 48 dp rows, ← and the outside
tap; `SHOTS_PHONE=1` shots add the place picker and the board after an outside tap.
`SHOTS_PHONE=1` in home_shots_test renders the touch layout (mocked as a phone, 430×932 @2x).

## Release on merge into main (2026-12-10)
Owner: "I want a new release when I merge to main" — modelled on Recipely's CI. `release.yml`
reuses `ci.yml` as its gate, derives the version from conventional commits since the last `v*`
tag (build number = last + 1, stored in the annotated tag, so pubspec.yaml is not rewritten by a
bot commit on a protected branch), and ships per target behind repository variables
(`RELEASE_DRIVE/PLAY/APPLE/WEB`), so a target without its secrets is skipped instead of failing.
Apple uses cloud-managed signing with an App Store Connect API key (no certificates in GitHub);
submitting for review stays manual. The release scripts are bash (Linux runners and the Mac).
Details: `docs/RELEASING.md`.

## The time on screen is always the real time (2026-12-12)
A mosque TV showed 17:52 at 18:03 (seconds and countdown right; opening the menu fixed it).
"HH:MM" is read from `HomeCubit.clock` when the board is built, and the board rebuilt only when
`HomeState` changed; the board model holds no time, so between two prayers a new minute gave an
equal state and bloc skipped it. Owner: "I don't want anything like this again." Now every board
emit bumps `revision`; the one timer re-arms in `finally`; every app lifecycle change re-reads the
clock (`syncClock`). A cheap TV's own clock may also be wrong: each minute and lifecycle change
the board reads a web server's `Date` header (Google's connectivity check; the site itself on the
web, at most every 10 min) and adds the difference (`NetworkTimeRules`; untouched within 1.5 s).
Anything time-derived on screen must listen to `clock` or be rebuilt each minute.

## Quran sound and other apps (2026-12-12)
Owner: calls must stop the recitation and it must go on after, "like Spotify and YT Music".
`quran_sync` 0.3.1 handles interruptions itself (just_audio's own off, it restarted sound at the
next range during a call): a call or short sound pauses and resumes; another app taking the sound
for good or unplugged headphones pause until ▶; ducking is left to the system. Detection exists
where the OS reports it (Android, iOS, macOS); Windows, Linux and browsers give no such signal.
A "play alongside other apps" setting was dropped: the board pauses Quran in the background, so
nothing else plays while it is in front.

## TV announcement, also from a phone (2026-12-19)
Owner: an announcement screen "user can write anything to show people", just for the TV, also
managed from a phone. It is a design of its own (`ScreenDesignEnum.announcement`, times mode), in
large type with the clock and the countdown, no times row; ◂ ▸ reach it only while there is a text.
Written on the TV in its own page (`AnnouncementPage`: a page of its own so the board's key handler
never swallows the keyboard's keys). Phones: the TV makes a random 10-character code (the only key,
renewable, "anyone with the code" was the owner's choice) and shows a QR code of `/duyuru?c=<code>`;
the site keeps `{text, rev}` per code in the same Upstash Redis (`site/api/announce.js`). A linked TV
asks every 5 minutes (one GET; the free store allows ~500k commands a month, so ~50 linked TVs), only
from the one timer's minute (`SyncAnnouncementUseCase` keeps its own schedule); an edit on the TV is
sent at once and waits (`announcePending`) when offline. A newer site revision wins and goes on
screen. Limits (400 characters, 8 lines) keep the text readable on the 1280×720 board; the size is
the largest that fits, never below 28 px.

## Pairing QR read inside the app (2026-12-20)
The owner wants a camera inside the app, and a QR that only the app can use. The QR holds the
bare pairing code, not a site link, so it never goes through a browser. It is not encrypted
further: the app is open source, so a key built into it would be public. The keys in the code are
already the NaCl keys, and the owner still compares the code and accepts the phone on the TV.
Scanner: `mobile_scanner` (verified publisher, current, Android/iOS/macOS/web), because the owner's
rule is official or verified, current packages first, and our own library (published like
`quran_sync`, on the newest Flutter) only when none exists. Android uses the unbundled ML Kit
model from Play services (`gradle.properties`), so the app grows +1.5 MB, not 3–10 MB. The first
try, Google's native code scanner (+0.4 MB), only worked on Android and iPhone, and its
portrait-locked screen dropped every TV on Play (1.21.0).

## Own library for Safari's Opus positions (2026-12-22)
`ogg_opus_mp4` turns our Ogg Opus voices into MP4 in the browser's memory. The one package that
repackages Opus (`ogg_caf_converter`) does not support the web, and hosting a second copy of every
voice (2.5 GB) would double the uploads. Only Apple's engine gets the MP4: other browsers seek in
Ogg exactly and are spared the second copy in memory. The library lives in the `quran-sync`
repository, as `meals` does, so CI needs no further checkout; once it is on pub.dev the apps can
use the published version.

## Weather: Open-Meteo, not Google (owner, 2026-12-30)
- Google's Weather API needs a billing account and a key kept on our site. Its free tier (10,000 requests
  a month at best) lasts about 14 TVs that ask hourly, then every TV costs money; its terms also limit
  storing and passing on the data.
- Open-Meteo needs no key or account, is free for apps without ads or subscriptions (under 10,000 calls a
  day per address) and worldwide. Its licence (CC BY 4.0) asks for its name beside the data: it is on
  the slide. **Ads or subscriptions in the app would need its paid plan.**
- Each TV asks for itself; only the chosen town's position is sent, never the device's.
- The source is one file (`infrastructure/network/open_meteo_client.dart`) and the parser beside it.

## Places outside Türkiye: Diyanet's list, bundled (2026-12-30)
- The times are Diyanet's own tables, as in Türkiye (owner). Its list has neither time zones nor positions, so
  the app bundles it with both from GeoNames (`tool/places/`, 297 KB, about 120 KB in the APK). Asking a
  geocoding service at run time would add a service, fail offline and could pick the wrong town.
- Daylight saving comes from the `timezone` package's ten-year file (67 KB), read only for a place abroad. That
  file leaves out zones that are another name of one it has; the tool maps them, `world_places_test.dart` checks.
  **It ends in about five years and laws change: update the package now and then.**
- **Diyanet writes a few tables on the wrong clock** (of 60 cities checked: Gyumri 2 hours, Alamos 1). `TimesRules.onClock`
  moves a day by whole hours only when its length fits the city's position; otherwise the table is
  shown as published.
- Kept as published: the hours of far northern summers and winters, which are Diyanet's own ruling.
