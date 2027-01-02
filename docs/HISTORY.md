# History

## 2027-01-02 — Google Play button on the site
- Owner: put the Play Store link on the website. A button beside the APK button, at the top and the bottom of the page,
  labelled for phones and tablets; TVs keep the APK as the main download.

## 2027-01-01 — Introduction video on the site
- Owner: a Turkish video for imams, then "you can upload this to website". `site/video/` holds a wide and a tall copy
  (720p, 5 MB each) with their covers; the page shows the tall one on phones and fetches nothing before play.
- Formal synthetic voice, no music and no effects; the Quran scene plays surah 112 (the app's Bicer voice) with nobody speaking over it.
- The page no longer says "soon on Google Play": the Play page is public.

## 2026-12-30 — Places outside Türkiye (1.25.0)
- Owner: "add other countries to our app for prayer times, it can be used in anywhere". 202 countries, 7,537
  cities with Diyanet's own yearly tables. Menu → Konum: a board in Türkiye still opens on the provinces, with
  "Diğer ülkeler…" first in the list; a TV asks for the first letter of a long list. Also "use my
  location" and a paired phone.
- The board shows the city's own clock, daylight saving included. The countdown and the wake after a
  rest are right on the night the clocks change; an isha after midnight (Anchorage) stays the next prayer.
- A phone offers other countries only for a TV that reports it knows them (`SettingsMapRules.abroadKey`): an
  older TV would show Berlin's times on Türkiye's clock.
- Found on the way: the board asked "is the phone mailbox due?" with its wall clock, so in Türkiye the step ran every
  second instead of once a minute (the site itself was not asked more often), and in America it never would have.
- Also found: on an Android 14 TV one press of Back went two lists back in the location picker (`HomeKeys.popped`).
- Tried on emulators: TV (Berlin by remote keys, weather, restart offline), phone (Aalsmeer by touch). Not on a real TV,
  not from a really paired phone, and no night of a clock change was lived through (tests only).
- 140 of Diyanet's places are left out (their time zone could not be told), 561 have no coordinates: no weather
  there, and no check of the table's clock.

## 2026-12-30 — 1.24.0: the two entries below, and quran_sync 0.4.2
- User's video from the Quran app: at 200 % the highlight went out between two words and a two-page ayah
  jumped to its first page. Fixed in `quran_sync` 0.4.2, so the Quran screen here has it too.
- The weather slide was tried on the Android 14 TV emulator, not on a real TV or from a paired phone.

## 2026-12-30 — Weather as a slide (1.24.0)
- Owner: "a new screen for weather user can add to slides to show today's and close days". `weather` is a
  screen the slideshow offers (TV and phone editor): today large, the next five days, the source's name.
- Only a slide (`ScreenDesignEnum.slideOnly`): ◂ ▸ and the chosen screen never reach it, because it needs
  the internet. Without a forecast from the last 24 hours the show skips it.
- Asked for once an hour, only on a TV whose running show has the slide, never during a rest. Source and
  why: docs/DECISIONS.md "Weather".
- A phone with this version can add the slide to a TV with an older one; that TV drops it. Update the TV first.

## 2026-12-24 — Why a TV's screen went dark (1.24.0)
- Owner: the PEAQ turns black after a few hours. PEAQ says its TVs switch themselves off after 2, 4 or 6 hours
  without the remote, on by default (https://www.peaq-online.com/service); no app can stop that. The
  log could not tell: it knew neither the TV nor its screen.
- `ScreenLog.kt` notes the last 8 times the screen went off: when, minutes since the TV was last used, and
  whether the app's rest, the board or another app was on it. It goes out with the daily ping, with
  the TV's model and Android's own timer; `/logs` shows it per TV. The same number every time (240)
  = the TV's own timer.
- Owner: only "if it doesn't require any Play Store form". So only copies that update themselves
  (`Updater.selfUpdate`) note or send it; a Google Play copy, a phone, iOS, macOS and the web send what they
  did before. The site's privacy page says so. **Deploy the site before the app.**

## 2026-12-23 — Released 1.23.0; packages on pub.dev
- 1.23.0 (build 51) to Drive, the site, Google Play's internal track and App Store Connect. Not tried on a
  real TV before the release.
- `app_host`, `self_update`, `screen_rest` and `open_on_wake` 0.1.0 are on pub.dev. This release does not use them
  yet (pull request #66, after a real TV has run 1.23.0). `rough_location` waits: pub.dev limits new packages.

## 2026-12-23 — Read against the documentation of Android 7 to 17 (1.23.0)
- Owner: "make it work in all Android versions, read the docs". The "Behavior changes" pages of
  Android 12 to 17 were gone through; two faults found, both also in 1.22.3 (docs/regressions.md):
  Back on Android 16 and 17 TVs, and the TV's screensaver over a resting board.
- Tried on emulators of Android 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 and 17 (phone images made to look
  like a TV where there is no TV image): start, opening after standby twice and after a restart. No
  crash of the app.
- A TV without device administrators (Google's Android 16 TV image) lets no ordinary app switch the
  screen off. There the rest is a dark picture, or the TV's own timeout where no screensaver would
  come. An accessibility service could do it, but Google Play Protect blocks apps from USB or a
  browser that ask for one, so it is not used. "Modify system settings" has no page on TVs.
- For later: made for Android 17, the app must ask for the local network (the phone remote on Wi-Fi).

## 2026-12-23 — Is the TV online? On the phone remote (1.23.0)
- Owner: "I can see if TV is online from remote control on my phone". The TV list and a TV's screen
  say online, or offline with when it was last seen; asked on opening, on Refresh and when the app
  comes back to the front.
- No new work for the TV: it already asks the site for messages once a minute, and
  `site/api/remote.js` now notes when (`rm:<tv>:seen`). So it works with TVs that are not updated,
  but **the site must be deployed before the app**; until then the phone says it could not check.
- Online = seen in the last 2.5 minutes. A TV that is off, asleep, or shows another app is offline
  (the board does not run then). Only a phone the TV left a report for is told.

## 2026-12-23 — Official times for a place chosen in late December (1.23.0)
- Diyanet's yearly table already shows 2027 before New Year. A place chosen in those days showed
  estimates and a request for Wi-Fi until 1 January; its last December days now come from the
  30-day table on the same page.

## 2026-12-23 — Sleep and wake gone through with Android's documentation (1.22.3)
- Owner: "sleeping and waking up doesn't work rightly". Read against developer.android.com and the
  Android 14 source; faults found and fixed (docs/regressions.md has each one):
  a TV switched on by hand at night went off again within a minute; the alarm was late before
  Android 13 and lost at a restart; the wake did nothing with auto start off; it covered an app
  in use; the screen went off after Home was pressed; keys on other pages did not count.
- The wake now has three ways (alarm clock, an alarm Doze lets through, a timer with the CPU held)
  and asks for the screen twice more while it stays dark. A lock screen without a PIN is dismissed.
- TVs that had a rest on before 1.22.1 were never asked for the "switch the screen off" permission:
  the menu shows a row for it while it is missing.
- New: the native rest/wake code has tests that run on the computer (Robolectric).
- Corrected voice files are linked (`sehitoglu` 3, 5, 6, 9; `husary` 6, 26); devices with the old
  files fetch them again. Smaller fixes: a full storage no longer stops a place change, the web
  voice proxy never caches Drive's error page, deleting a voice while it downloads shows no error,
  the web page's wake lock cannot arrive after a rest began.
- Two changes made at once on the phone remote both reach the TV.
- Not tried on a real TV. An app cannot wake a TV whose firmware cuts the power or drops alarms.

## 2026-12-22 — Every ayah of every reader listened to (not released)
- New check `tool/quran/check_heard.py`: transcribes the start of each ayah and compares it with the
  text. The old check (`check_module.py`) only looked at lengths and order and had passed all this.
- Two Turkish hatims lacked 5:82 and 9:93, one also 3:92 (an opening or closing formula played under
  their text); one juz file (6:111-165) was noise in mono because its channels are opposites. Fixed
  in the reader `sehitoglu`, who also gained a complete surah 3; `bicer` needs the originals.
- Alafasy: the timings from quran.com drifted in nine surahs (7, 14, 24, 35, 37, 57, 69, 78, 82), so
  the highlight was up to an ayah off, and 82 was listed 18 s too short. Aligned again
  (`patch_qdc.py`, `SPANS`) in `index.json`; the sound did not change. The same in four surahs of
  Minshawi (4, 6, 13, 37).
- Husary's surahs 6 and 26 had lost 3 seconds of sound in five places: the source changes between
  mono and stereo there, and ffmpeg restarted the loudness filter. Built again (`build_audio.py`
  `encode`); `check_holes.py` finds such holes in all files in two seconds. `ogg_opus_mp4` now fills
  holes with silence, so the web app keeps its place in the old files too.
- Corrected voice files go to Drive as new files: installed apps keep the old ones and old timings.

## 2026-12-22 — The right ayah in Safari (web, not released)
- A user's iPad video: Hicr 36 on the screen, ayah 33 heard. Safari (every browser on an iPhone or
  iPad) jumps to the wrong second in Ogg Opus files; all eight readers were affected when a reading
  started, resumed or stepped inside a surah. The apps, Chrome and the TV were not.
- The web app repackages the voice as MP4 in memory on Apple's engine, without re-encoding, with our
  new library `ogg_opus_mp4` (`../quran_sync/ogg_opus_mp4`). No voice file changed. Checked with the
  real web app in WebKit by locating the recorded sound in the file: Hicr 36 at 413.95 s (timing
  414.02; before 389.0), Bakara 255 at 6408.8 s, Yâsîn 40 at 489.3 s. Not tried on a real iPad.

## 2026-12-22 — The TV wakes by itself after the rest (1.22.2)
- Owner: after the first night with the screen really off (1.22.1) the TV did not come back by
  itself. The morning alarm's receiver started the board a few hundred milliseconds later and
  returned; with the screen off the CPU slept again before the launch. It now holds the CPU for
  15 seconds (`NightWakeReceiver`).
- The morning wake is an alarm clock (`setAlarmClock`: on time, also while the TV is idle) where
  exact alarms are allowed (`USE_EXACT_ALARM`, granted at install on Android 13+; removed in the
  Play build), else the old inexact alarm (≤ 10 minutes late).
- A key at night no longer cancels the morning alarm, so the TV switched on and off by hand
  still wakes; only choosing "no rest" cancels it. The window's "switch the screen on" request
  ends a minute after a morning wake.
- Not built for Android here (no Android SDK in the cloud); needs a night on the real TV.

## 2026-12-21 — The night rest switches the screen off (1.22.1)
- Owner: the night rest did not work and the TV got hot. The rest only showed a black screen,
  let go of "keep the screen on" and dimmed the window, then waited for the TV's own sleep timer.
  Most TVs (Android's own default is "none") have no such timer or keep it at "never", and on many TVs
  a window's brightness does not reach the backlight, so the screen stayed lit all night.
- Now choosing a rest in the "keep the screen on" row opens Android's "Activate device admin
  app?" screen once, with one power only: lock the screen (`ScreenOffAdmin.kt`,
  `res/xml/screen_off_admin.xml`). With it, 8 seconds into a rest the board switches the screen
  off (`DevicePolicyManager.lockNow`); the morning alarm, a key or switching the TV on brings it
  back as before. Choosing "off" (no rest) gives the power back, so the app uninstalls normally.
  Declined or unavailable: the rest is the black screen it was.
- The morning wake declares `TURN_SCREEN_ON`: from Android 14 a wake lock may switch the screen on
  only with it.
- Not in the Google Play build (its manifest removes the receiver): Play reviews device
  administrators on their own; a Play copy rests as before.
- Scan for heat and growing memory found nothing else that runs at night or grows without a
  limit: one timer, every cache capped, controllers, streams and listeners disposed (details in
  the pull request). Not built for Android here (no Android SDK in the cloud); needs a check on
  the real TV.

## 2026-12-20 — TVs back on Google Play; one scanner for every platform (1.21.1)
- Play Console refused 1.21.0 for 3,142 devices (every TV): Google's code scanner locks its
  helper screen to portrait, so Play took a portrait screen as required. The manifest now says
  no orientation and no camera feature is required, the structure gate checks it, and
  `aapt dump badging` shows no required feature. Mosque TVs updating from Drive were never affected.
- Owner: use official/verified, current packages; write our own library only when none exists,
  on the newest Flutter. The native scanners (`QrScanner.kt`, `QrScannerController.swift`) are
  replaced by `mobile_scanner` 7.5.1 (verified publisher steenbakker.dev): one Flutter camera
  screen (`pages/scan/`) on Android, iPhone/iPad, Mac and web; Android uses the unbundled model
  from Play services. APK 62.78 → 64.28 MB (+1.5 MB, CameraX). Needs the camera permission.
- CI pinned to Flutter 3.50.3 (newest stable); the owner's Mac still has 3.50.0.
- Checked on Pixel_9: our screen opens, asks for the camera, shows the picture in the frame,
  and says "Kamera açılamadı…" when refused; TV_1080p runs the same build. iOS, macOS and web build.

## 2026-12-20 — The phone reads the TV's code inside the app (1.21.0)
- The pairing link on the site did not open the app on a phone (owner's photo of `/pair`): an
  older app copy has no `prayertimes://pair` handler, and Chrome then does nothing. Owner: a camera
  inside the app, so the user never leaves it; the QR readable only by the app.
- The phone's "Manage a TV…" screen has **Scan the TV's code**: Android uses Google's code scanner
  (`QrScanner.kt`, `play-services-code-scanner`, shown over the app by Play services, no camera
  permission); iPhone/iPad a native camera screen (`QrScannerController.swift`, AVFoundation,
  `NSCameraUsageDescription`). Cost: Android APK +0.4 MB (62.78 → 63.19 MB), iOS ~0.
- The TV's QR now holds only the app's code (`v1.<tv id>.<tv key>.<pair key>`, `RemoteRules.code`),
  no web address; a phone's own camera shows it as text. Old site links and pasted links still
  parse. The paste box stays as the fallback (phones without Play services, a refused camera).
- Checked on Pixel_9 + TV_1080p: the scanner opens, ✕ and Back return quietly, the TV's QR
  decodes to the bare code, and that code pairs (same code on both screens). iOS builds; the
  camera itself needs a real iPhone.

## 2026-12-20 — Rest on the web (1.20.0); original photos back (site)
- The web board rests too (best effort): the keep-screen-on row cycles on → night → night +
  mid-morning → mid-morning → on (a browser always holds the screen, so no off). Resting = the
  black rest screen and `web/index.html` lets go of its screen wake lock (`window.prayerRest`), so
  the display may sleep; no alarm exists in a browser, so it wakes by itself only if the display
  did not sleep. A key takes the lock back.
- Site: the first list's photos had been 404 since 1.19.0 (they left the repository, so the release
  deploy no longer carried them; only panel photos, kept in Redis, loaded). New panel action
  `restore` (first-list ids only, JPEG, never over a file) put the 25 published ones back from git
  history (75 files); all 39 × 3 checked 200. Deployed site-only from v1.19.0 + this change.
- Release check on the TV_1080p + Pixel_9 emulators: pairing, naming, General rows (a phone change
  reached the TV's menu), reading choice (TV went to the Quran screen on Yâsîn), stop. The surah
  rows on the phone now show only "36. Yâsîn" (the long "Sureler · …" prefix crowded the list).

## 2026-12-20 — What the TV reads, chosen on the phone (1.20.0)
- The phone's Quran section has the reading row: the TV reciter's passages, then the 114 surahs
  (from ayah 1). A choice also puts the TV on its Quran screen. The TV checks it against its own
  passages and the Quran's ayahs before anything is saved (`fetchedKeys`, `QuranPlayPart.remoteReading`);
  a bad one is left alone.

## 2026-12-20 — Quran start/stop from the phone (1.20.0)
- The phone's Quran section starts with a Start / Stop the Quran row: it sends the TV's
  last Quran screen or its last times screen (`design`, no new message kind); the sound follows the
  screen as on the TV, and a Quran screen ends a slideshow. Volume was already there.

## 2026-12-20 — TV names on the phone (1.20.0)
- The phone's TV list has **Ad ver** on each TV: a name kept on that phone only (≤ 40 characters,
  empty = the place again), shown as the title on the list and the manage screen, the place under it
  (owner: to tell TVs apart). New field `name` in the phone's `tvs.json`; older files read as no name.
  Site guide row added.

## 2026-12-20 — Mid-morning rest (1.20.0)
- A rest of its own from sunrise + 1 h to dhuhr − 1 h (owner): new key `morningRest`, off by default;
  `nightRest` keeps its 1.19 meaning (night only; older files read `morningRest` as off). Same wake
  alarm and idle rule; a window under an hour is skipped. The TV's "keep the screen on" row cycles
  on → night → night + mid-morning → mid-morning → off (the settings menu has no room for a row);
  the phone has a row each. Site guide lists the rest times.

## 2026-12-19 — Announcement, slideshow, phone remote (1.19.0)
- **Announcement** (TV only): Ayarlar › "Duyuru yaz…" writes a notice (8 lines, 400 characters) shown
  on its own screen in large type with the clock and the next prayer.
- **Slideshow** (TV only): Ayarlar › "Slayt gösterisi" turns the app's own screens (times designs, the
  announcement, the new verse-only and hadith-only screens) for 5 s – 1 min each, in an order set on
  the TV or a phone. It rides the one-second tick (no new timer), waits while a menu is open, never
  writes the shown screen to `settings.json`; ◂ ▸ step through the slides; Quran screens stay out.
  New key `slideshow` (`{on, slides:[{d,s}]}`); older files read as off. 0.34 CPU-s a minute on the
  1 GB emulator.
- **Phone remote**: Ayarlar › "Telefonlar…" shows a QR (10 minutes); the phone app opens through
  `/pair` (`prayertimes://pair/…`), the TV accepts it after comparing codes. Changes are sealed on the
  devices (NaCl box); `site/api/remote.js` only stores ciphertext; the TV reads its mailbox once a
  minute. The phone edits the announcement, slideshow and the TV's look, prayer and Quran settings.
- **Photo requests** on the site: `/send-photo` (TR/EN, drag and drop), approved in the `/photos` panel.
- **Night rest** (TV, off by default): "Keep screen on" cycles On → On, rests at night →
  Off. From isha + 1 h to imsak − 30 min the board goes dark, stops holding the screen on (the
  TV's own sleep timer can switch it off) and sets an inexact Android alarm (≤ 10 min late, no
  exact-alarm permission) that wakes the screen and opens the board (`NightRest.kt`,
  `NightWakeReceiver`, `NightPart`, `NightRestRules`). A key, a touch or the TV switched on ends it, and
  the rest starts again only after 10 minutes without a key. Emulator: dark screen, flag cleared and alarm registered seen; the screen waking
  from sleep still needs the real TV.
- TV APK for ARM only: 58.5 → 40 MB (x86_64 ran only on emulators). Background photos are no
  longer in the repository (owner).
- Performance: image cache capped on TVs under 2 GB RAM; the reciter index parsed off the UI thread.
  Review with measurements: `docs/PERFORMANCE_SECURITY.md` (two fixes: the TV holds the announcement
  limits and accepts only a plain photo id; the log CSV keeps formula-like cells as text).
- Code: HomeCubit split into parts (`cubit/home/parts/`), home_body into `widgets/frame/`; no bare
  numbers in any layer; tests find words through `strings` (checked); CI skips drafts and
  docs/site-only pull requests and cancels superseded runs; docs/site-only merges make no release.
- Site: the guide covers the new features, the version list shows release dates and how many
  versions came in the last 30 days, a "Fotoğraf gönder" link.
- **After the owner's test (same day)**: the verse, hadith and announcement screens fill the whole
  screen (no header band, no tiles; date, countdown and clock in one slim bottom line), so a
  slideshow changes all of the screen. Adding slides no longer starts the show (off by default). A
  phone's announcement shows at once: it joins a running slideshow, closes menus and pages on the
  TV and ends a night rest. Changes reach a TV on the same Wi-Fi directly (seconds), else through
  the site with 5-second checks for 3 minutes after a message; the phone follows until the TV
  confirms, and its refresh button says what it heard. The phone picks the TV's background from
  photos (grouped previews). Main buttons are filled. Tried on the TV and phone emulators
  (pairing, announcement over a menu, slideshow, refresh, photos); the same-Wi-Fi path needs two
  real devices.

## 2026-12-18 — Quran listening as in the Quran app; daily text no longer cut (1.18.0)
- Kur'an menu rows like the Quran app's "Dinleme" sheet: volume (100 → 25 %), reading speed
  (0.5–2×), repeat (all = before, off, each ayah, a range of ayahs from the one being read), how many
  times, and a silence before an ayah or range repeat. Each row moves one step on OK (a remote has
  only OK); everything is kept in `settings.json` (new keys, older files read as before: all, endless,
  1×, full volume). The control bar's volume is kept too. On a landscape TV the Kur'an menu now has
  two columns like the settings.
- Fix: the daily verse/hadith box measured its text without the Turkish locale, so some passages (the
  hadith of 2026-12-18 among them) were cut at the bottom. Every passage of `daily.json` is now tested.
- Quran app: the speed chips in "Dinleme" were cut to "0…" / "1…" on phones; they now wrap.

## 2026-12-16 — Site: "Neler yeni?" fills itself (site only)
- The list had stopped at 1.10. `tool/site_version_notes.py` now builds it from every release's notes; the
  release and `tool/deploy_site_only.sh` run it. Older versions fold away.

## 2026-12-16 — User feedback: countdown back after 2 minutes, full phone screen, own meal size (1.17.0)
- "… vakti girdi" stays 2 minutes (was 10), then the countdown is back.
- Upright phones: the board takes the phone's own shape instead of a fixed 9:16, the times are about
  twice as large in "Saat" and "Sade", the mosque stands on the tiles, and the "Farza duruş" pill no
  longer runs off the edge or covers a time (also fixed in the TV's Quran side list). TV designs are
  otherwise unchanged.
- Quran (`quran_sync` 0.4.0): a long meal is shown page by page with its part of the Arabic instead of
  being shrunk and cut; the surah line is at the bottom; the Arabic and the meal have their own sizes
  (80–200 %). Sizes saved by older versions look the same.
- Rules brought over from Recipely and LGS: `docs/regressions.md`, the `bug-fix` skill, the
  `code-reviewer` agent, numbered rules in CLAUDE.md, size limits in the checker. `widgets/canvas/`
  split by purpose.
- Checked in rendered screens (TV, 430×932, 412×915, 360×640), not on a real TV or phone.

## 2026-12-15 — All photos offline; Apple signing in CI (not released)
- Background photos: opening the page downloads every photo at full size (33 photos, ~40 MB, once),
  with a count under the title; afterwards any photo works without the internet (checked on the TV
  emulator with no DNS). "Update photos" reads the site's list again, drops photos taken off it and
  fetches new ones; "delete downloaded" keeps the photo in use. The web keeps them in the browser's
  cache storage, so a chosen photo survives a reload.
- Apple release job: the archive is no longer signed with a development certificate (every runner made
  a new one until the account's limit: "Choose a certificate to revoke"). iOS is archived unsigned,
  macOS ad hoc (keeps the sandbox entitlements); only the export signs, with Apple's cloud-managed
  distribution certificate. Both apps' iOS and macOS archives exported locally this way.
- The App Store texts are filled from `distribution/whatsnew` after the upload (`tool/app_store_notes.rb`):
  "What's New" of the next version (its page is made if none is open) and TestFlight's "What to Test",
  iOS and macOS, Turkish and English. Apple takes no "What's New" for an app's first version.
  Tested against a fake App Store Connect server only.

## 2026-12-15 — The recitation goes on from the ayah reached (1.15.0, all platforms)
- Every ayah reached is saved (whole Quran and passages), not only the surah: after closing the app,
  a power cut or a mode switch the Quran screen opens there, paused. "Previous ayah" and "restart"
  still reach the ayahs before it. Checked on the TV emulator with sound (killed and reopened).

## 2026-12-15 — Photo panel on the site
- `/photos?key=<LOG_KEY>` replaces the Mac-only panel (`tool/backgrounds/`, removed): the browser
  makes the JPEGs, photos and lists are kept in the Upstash store of `/logs`, Publish needs no deploy.
  `publish_site.sh` of that folder became `tool/deploy_site_only.sh`.

## 2026-12-14 — Design keys back, mode only from the menus (not released)
- Owner reversed the morning's change: ◂ ▸ (remote, keyboard), the mouse bar's ◂ ▸, the phone
  swipe and dots change the design within the mode again. The mode changes only in the menus
  (settings' first row / Kur'an menu's first row): ▲ ▼ on a times screen, channel ± and the mouse
  bar's mode button no longer switch it; phones keep the bottom tabs. Hints "▲ Kur'an" → "OK →
  Kur'an". Site guide, README, DECISIONS, TESTING updated; home page test covers it.

## 2026-12-14 — Photo backgrounds (not released yet)
- Ayarlar → **Arka plan**: the default sky, or a real photo from `site/backgrounds/backgrounds.json`
  (31 Pexels photos the owner chose: Mecca and Medina, mosques, nature). Previews download when the
  picker opens and stay; the full-size wide + upright crops only when a photo is chosen. "Delete
  downloaded backgrounds" keeps the photo in use. Nothing bundled (APK size unchanged). Photos are
  added any time without an app update (`tool/backgrounds/make_background.py`, then deploy the site).
- Over a photo the screen is darkened and tiles, lists, passages and the Quran panel get see-through
  black boxes (checked on a bright photo). Same feature in the Quran app (shared catalog).

## 2026-12-14 — Design changes only in settings (not released)
- ◂ ▸ (remote, keyboard), the mouse bar's ◂ ▸ buttons, the phone swipe and the design dots no
  longer change the screen design; only Ayarlar → "Ekran tasarımı" does (docs/DECISIONS.md).
  Site guide, README and review notes updated.

## 2026-12-08 — v1.9.1+26 released: "Keep the screen on" setting (OTA via Drive, site guide deployed)
- Owner: the TV turned its screen off; it should stay on until they close it. New menu row
  **"Ekran açık kalsın"** (default on, stored on the Android side so it applies before Flutter starts):
  on = `FLAG_KEEP_SCREEN_ON` (as before), off = cleared.
- Android 11+ has a separate "turn off after no remote use" timer (`attentive_timeout`) that wins over
  any app. The status now reports it (user setting, else the firmware default); when set, the menu
  shows "TV kendini N dk sonra kapatıyor" and OK opens the TV settings. Firmware power timers
  (EU 4-hour auto-off) cannot be changed by an app — only in the TV's own menu.
- Checked on the TV_1080p emulator: wake lock held by default, released when switched off, kept after
  restart; timer row shown with `attentive_timeout` = 10 min. Site guide row added (deploys with the release).

## 2026-12-08 — Errors caught in one base class (no release)
- `BaseGuard` (core/base) holds the only `catch`; `BaseRepository` / `BaseService` use it.
  29 `try/catch` blocks in 13 infrastructure files became `guard` / `guardOr` calls; the
  Quran session's text and reciters now load in `QuranModule`; web fonts load through
  `DeviceInterface.loadFonts`; a failed voice download is discarded by the service
  (`VoiceFilesInterface.discard`) and reports a failure key, not the exception text.
- `check_structure` refuses `catch` / `.catchError` outside `lib/core/base/`.
- Gate green: analyze, structure, 25 app tests, 14 quran_sync tests. Behaviour unchanged.

## 2026-11-20 — research and purchase
- Owner first wanted the app on a **Sunny SN32QHMLN-W02 (webOS Hub)**. Research: webOS has no API
  to auto-launch an app at power-on and Developer Mode apps expire → rejected.
- Chose **Android**: an APK can be sideloaded, start at boot and come back after standby.
- Hi-Level HL32HMLN-A14S (Android 14) wasn't available; bought **PEAQ 32A7000** (MediaMarkt brand,
  7,275 TL, 14-day return). Fallback plan: Xiaomi TV Stick 4K if the TV fails.

## v0.1 — first APK
- Flutter app, fixed 1280×720 canvas in a `FittedBox`, remote D-pad focus handling.
- Diyanet 2026 İstanbul yearly table scraped (`namazvakitleri.diyanet.gov.tr`, place 9541) and bundled.
- Estimate fallback: official same-day of a known year + astronomical delta (≤2 min, tested).
- Auto-start was via being the HOME launcher.

## v1.1 — owner's second round of requirements
- Owner: no sound; auto-open on power-on but **not the only app**; Wi-Fi notice in a corner;
  one timer; no performance problems; calculation if data can't be fetched.
- Replaced HOME takeover with `BootReceiver` + `WatchService` (SCREEN_ON); HOME is now an
  off-by-default activity alias ("home mode", backup).
- Single one-shot timer re-armed on each second boundary; cancelled when paused.
  Seconds/countdown use `ValueListenableBuilder`; rest rebuilds once a minute; `RepaintBoundary`s.
- Sync: checked each minute; only when data ends within 45 days, device online
  (`isOnline` via ConnectivityManager), and backoff (30 min after failure, 24 h if same year again).
- Corner pill (bottom-left): syncing / calculated times / data ends ≤7 days / missing permission.
- Estimate works for any year distance; repository caches days.
- Dedicated signing key created.

## Rename + language file
- Owner: name in English, code in English, Turkish only in one language file.
- Package `com.recep.prayer_times_tv`, app label "Prayer Times", folder `prayer-times-tv`
  (was `namaz-vakti-tv`, `com.recep.namaz_vakti_tv`). Keystore renamed `prayer-times-release.jks`.
- `lib/l10n/strings.dart` (interface) + `tr.dart` (all Turkish). Android texts passed via `setTexts`.
- Parser no longer uses Turkish month names (dates by number, consecutive days from 1 Jan).
- Fixed Turkish upper case (`İkindi` → `İKİNDİ`, Dart's toUpperCase gave `İKINDI`).

## Android TV emulator testing
- Installed Android TV 14 and 16 images. All pass: app list + banner, permission screen,
  Home → launcher, standby wake, YouTube-in-front wake, cold boot.
- Found/fixed: Android 15+ needs a visible window for background starts → 1-px overlay anchor;
  banner/icon crescent invisible (bad arc radii) → fixed; Flutter default icon → own adaptive icon.
- Found: overlay permission is written to disk lazily (≤30 min) — unplugging right after granting
  loses it. Documented in README install steps.
- Researched Play Store availability and publishing time (see DECISIONS.md).

## v1.2 — ARB localization, daily verse/hadith, screen designs (2026-11-21)
- Owner: language file via Flutter localizations/ARB; verse and hadith changing daily; Wi-Fi only
  sometimes, don't bloat storage; several designs (times-first, verse-first…) selectable on the TV
  and kept after power-off; screenshots when done.
- `tr.dart`/`Strings` → `app_tr.arb` + gen-l10n; `strings` keeps the old call sites working.
- 365-day content from the Diyanet PDF (OCR) + Tanzil Arabic; `DailyRepository`.
- `home_screen.dart` split into `designs.dart`, `board_parts.dart`, `schedule.dart`, `theme.dart`.
- 4 designs, ◂ ▸ switching, `SettingsStore`; paging of long texts; `DEMO_DAY_OFFSET` for screenshots.
- Tests: daily content for every day of a leap year, pagination, settings persistence (7 pass).

## v1.2.3+6 (2026-11-23) — first real-TV feedback (PEAQ 32A7000)
- The TV is plain AOSP Android 14, 1 GB RAM, own launcher, no Google Play; developer options can't be unlocked.
- Menu on the TV: focus vanished below the 3rd row and lower rows weren't redrawn. Fix: up/down handled
  by hand with wrap-around (`_moveInMenu`), rows never disabled, compact rows so 9 always fit in 720,
  and Impeller switched off (`EnableImpeller=false` → Skia/OpenGL) for the cheap GPU.
- Board didn't open at power-on. `AutoStart.openBoard` now launches at 0.3 s, 3 s and 7 s, in case the
  TV's own launcher comes up after us. Emulator (TV 14): menu wraps, standby wake → board in front.
- Note: Flutter 3.50 logs that the Impeller opt-out "will go away in an upcoming release". Before upgrading Flutter, re-check the menu on the real TV.

## v1.3.0+7 (2026-11-23) — location menu
- Owner: on the PEAQ, auto-open works with **home mode**; menu navigation fine after v1.2.3.
- Default place is now **Pendik / İstanbul** (Diyanet 9545); its 2026 table is bundled (`times_9545.json`).
- Menu "Konum": province grid → district grid. Lists come live from Diyanet (`GetRegList`), with the
  bundled `places.json` (81 provinces, 869 districts) when offline. Choice saved in `settings.json`.
- Switching downloads the new place's table first; offline only places already on the device are accepted
  (never shows another place's times). Tests cover offline/online switching.
- No location detection: AOSP TV has no GPS or Google location; IP lookup would be wrong at district level.

## v1.4.0+8 (2026-11-23) — more designs and colour themes
- 3 designs: **Mihrap** (hairline pointed arch around clock/countdown, times either side), **"Gün çizelgesi"**
  (day as a line, lived part in the accent), **Sade ve dua** (centred, shows the dua of the day, times as text).
  All static (text + one painter, no blur/shadow/animation). ◂ ▸ cycles 7 designs.
- 6 colour themes (menu "Renk teması", saved): navy/gold (default), emerald, "İznik" turquoise, silver, dusty
  rose, earth. `accent` became a variable set by `applyColors`; backgrounds use `tinted()`. Only the board
  subtree is keyed by the theme (menu keeps focus).
- Menu rows compact (shrink-wrapped tap targets) so 11 rows fit; localisation delegates now material_ui's
  (`GlobalMaterialLocalizations.delegates`), fontFamily 'Roboto' named so tests measure like the TV.
- `test/designs_test.dart`: all designs × themes without overflow; full menu fits in 720 px.

## v1.5.0+9 (2026-11-27) — morning prayer, larger text, remote update
- **"Sabah namazı"** (time the morning prayer is held):
  menu "Sabah namazı: imsaktan 30 dk sonra (kış) / güneşten 30 dk önce (yaz)" (Diyanet's seasonal instruction), saved in `settings.json` (`FajrRule`).
  The sunrise slot alternates every 30 s between "Güneş" and "Sabah Namazı" in every design
  (`Board.nameAt/timeAt`); the one timer rebuilds on the half-minute.
- Sunrise was already Diyanet's own (the yearly table has six columns); nothing calculated.
- **Larger text** for the 32" TV: margins 56–64 → 40 px, times/clock/countdown/passages ~15–35 % larger
  in all 7 designs; long tile names shrink to fit instead of wrapping.
- **Remote update** (docs/UPDATES.md): `Updater.kt` + menu rows; tested end to end on the emulator.
- Menu is two columns (◂ ▸ jump across) so up to 14 rows fit. Install-permission row/notice appear only
  when an update is waiting.
- Tests: `designs_test` now really renders every design (state was reused before: keyed by settings);
  fajr rule + alternation test; `test/tool/shots_test.dart` writes PNGs when `SHOTS_DIR` is set.

## v1.5.1+10 (2026-11-27) — owner feedback on 1.5.0
- "Sabah namazı" is no longer swapped with "Güneş": it is a small pill ("SABAH NAMAZI 06:57") laid over the
  boundary between "İmsak" and "Güneş" in every design (`FajrBadge`), so the six times keep their room.
  (A seventh tile was tried and dropped at the owner's request: too crowded.)
- Menu modes: Otomatik (follows `fajrRule` in update.json, last value kept offline; winter until told) /
  "Kış" / Yaz. Diyanet has no data feed for the seasonal rule.
- Outer margins down to 8–20 px, times larger again; tile names/times shrink to fit instead of clipping.
- "Gün çizelgesi": true time scale again (owner: even spacing put times in the wrong place); labels get the
  room up to their neighbours and shrink only there; ◆ on the line marks the morning prayer exactly.
- Remote update live with the owner's Drive update.json (verified from the emulator).
- Storage clean-up (old tables, other places, APK downloads, .tmp).

## v1.5.3+12 (2026-11-27)
- Nothing at the bottom any more: "Menü: OK · Tasarım" hint removed, source credit moved into the menu
  (Tanzil CC BY still credited), "auto-start permission missing" notice removed (permanent on the PEAQ,
  which uses home mode). Only temporary notices (Wi-Fi, update) appear bottom-left. Times moved down.

- Label "Sabah namazı" → "Farza duruş" (owner's brother; "sabah namazı" is ambiguous with its vakit = imsak). Menu: "Farza duruş: Otomatik · Kış (imsak + 30 dk)".

## v1.5.4+13 (2026-11-27)
- Text as large as each layout allows (clock, countdown, times, passages ~10–20 % larger); overlaps checked with shots_test (the widget test only catches overflow inside a box).

## v1.5.5+14 (2026-11-27)
- Readers have weak eyesight: verse/hadith/dua text larger (36/44/33) and never shrunk. Text that does not fit scrolls up one whole line every 4 s (0.9 s slide), 10 s pause at start and end, then back; text that fits stays still. Driven by the 1-s clock notifier (no new timer), only the passage box repaints. Window is a whole number of lines (no half-cut lines). Page turns (`paginate`, `Board.slot`) removed.

## v1.5.6+15 (2026-11-27)
- Owner: scrolling confused readers. Verse/hadith/dua no longer scroll; each passage takes the largest size that fills its box (up to 1.7× the design's nominal size, shrinking only for long texts, min 10 px), fitted by binary search with `TextPainter` and cached (board rebuilds once a minute). Arabic shown only if it leaves the translation at least the nominal size. Card padding, label gap and gaps between passages cut to a minimum. Trade-off: the longest passages (~600–765 chars, a few days a year) end up small. `passageScrollOffset`/`_ScrollingText` removed.

## v1.5.7+16 (2026-11-27)
- Menu shows the installed version ("Sürüm 1.5.7") after the source line, read from Android (`status` → `version`), so the owner can see whether a remote update arrived. Checked on the Android TV 14 emulator.

## v1.5.8+17 (2026-11-27) — install-permission quirk on the PEAQ
On the real TV the settings list showed Prayer Times as allowed to install unknown apps, yet
`canRequestPackageInstalls()` stayed false ("Önce Güncelleme iznini ver" again and again) until the TV
was switched off and on. Now a check started from the menu downloads and installs anyway (Android's
installer asks or refuses itself); automatic checks still wait for the permission. The notice shows a
code: `restricted` (firmware forbids self-update → install by USB), `op=<mode>` (app-op mode; 3 = default)
or `notDeclared`, and suggests power-cycling the TV when the permission already looks granted.

## 2026-11-29 — web version for non-Android TVs
- Same Flutter app built for the web (`tool/build_web.sh` → `site/app/`), live at
  https://prayer-times-tv.vercel.app/app for LG webOS, Samsung Tizen, VIDAA… TV browsers.
- `lib/platform/`: `FileStore` (app folder on Android, localStorage on the web), HTTP via
  `HttpClient` or `fetch`, browser bridge (online, update check, full screen, Roboto weights).
- Diyanet has no CORS headers → `site/api/diyanet.js` (Vercel function, only GetRegList and
  `/tr-TR/<id>`, CDN-cached a day). Menu on the web: Android rows hidden, "Tam ekran" added.
- Web "update": reads `/update.json`; a higher versionCode reloads the page.
- Tested: Chrome desktop (board, menu, location switch via proxy, persists after reload).
  Not yet on a real webOS/Tizen TV.

## v1.7.0 (+20) — 2026-12-01 — selectable font + margin, OTA from the site
- Project is public; owner wanted more pickable options in the menu (like the colour theme), the
  layouts unchanged.
- **"Yazı tipi"** (font): Standart (Roboto), Serif (NotoSerif), Yuvarlak (Rubik). The two extras are
  bundled **variable** fonts subset to Latin + Turkish (NotoSerif 197 KB, Rubik 104 KB) — one weight
  axis covers every weight the designs use, so they work offline on Android and the web (declared in
  pubspec → Flutter loads them everywhere; no `web/fonts` change). Their vertical line-metrics were
  patched to Roboto's exactly (win/hhea/typo asc·desc·gap), so the fixed-size layouts never overflow
  whatever face is chosen. Any Arabic still falls back to the platform font, as with Roboto.
- **"Kenar boşluğu"** (margin): "None/Az/Orta/Çok" — a proportional safe-area inset around the whole board
  (overscan compensation for TVs that crop the edges); default None keeps the full-bleed look.
- Both persist in `settings.json`. Fixed a latent bug: `PassageView`'s fit-size cache was keyed by
  text/size but not font, so switching font could mis-size a passage until the cache evicted.
- **OTA moved from Drive to the site.** `UPDATE_URL` → `<site>/update.json`; `publish_site.sh` defaults
  `SITE_URL` to the live site so the `apk` URL is absolute (the Android updater needs it). A release is
  now `build apk` → `publish_site.sh` → `build_web.sh` → `vercel deploy --prod`, no Drive. TVs on ≤1.6.0
  still check Drive until migrated once (Drive "Manage versions" → 1.7.0 APK, or USB).

## v1.7.1 (+21) — 2026-12-02 — OTA back to Google Drive (owner's choice)
- Owner did not want the APK hosted on the public site; chose Drive. So `UPDATE_URL` reverted to the
  Drive update.json download URL (fixed id `1LSt3…IiUa`), which names the APK (fixed id `1klwoJ…z3aI`).
- New tool `tool/push_drive.sh`: given a Google OAuth access token for the owner's Google account (Drive
  scope), it **overwrites the bytes of both Drive files in place** via the Drive REST API
  (`PATCH .../upload/drive/v3/files/<id>?uploadType=media`) — a new revision each, keeping ids/URLs.
  A release = `flutter build apk --release` → `DRIVE_TOKEN=<token> tool/push_drive.sh`.
- Why a token not the MCP connector: the connector can't content-replace (metadata-only `update_file`;
  `create_file` makes a new id) and isn't signed into the owner account (`canEdit:false`). The owner
  mints the short-lived (~1 h) token each release (the push reaches the TV — needs the owner's go).
- **No migration**: every field TV (all ≤1.6.0) already polled this Drive id, so moving back to Drive
  and pushing 1.7.1 updates them all within 12 h. Pushed to Drive 2026-12-02 (md5 verified against the
  local build). Site (`publish_site.sh`/Vercel) still serves `/app` + the download page only.

## 2026-12-05 — 1.8.0 / 1.8.1: Quran mode
- Two modes: Vakitler (7 designs) and Kur'an (2 designs). ▲/▼ on a times screen or channel ± switch;
  OK on a Quran screen opens the Kur'an menu (back to times, pause, replay, restart, reciter, what to read,
  settings). Mouse/touch bar on every platform; corner button on web/desktop.
- Recitation: Mishary Alafasy; 145 owner passages bundled (offline), every surah online (whole Quran).
  Word highlight from quran.com timings, cleaned in `tool/quran/build_audio.py` (`clean_ayahs`).
- Web bug (owner's recording): text moved to Bakara/"Âl-i İmrân" while Fâtiha's sound repeated — one reused
  `<audio>` element in just_audio_web kept the old file. Fix: online chapters unclipped + range end in
  `tick()`, and on the web a fresh player per range (`QuranPlayer.freshPlayerPerRange`). Verified in Chrome
  (one element playing, the right file, position matching the ayah) and by `player_sources_test.dart`.
- Menus no longer pause the recitation. Web first paint = HTML clock (no splash). Site: usage guide (#kullanim).

## 2026-12-05 — 1.8.2: Tayyar Altıkulaç, voices as downloads
- **Altıkulaç** (owner's USB per-ayah hatim, 6350 MP3, 29 h) is the default reciter. Word timings made
  locally with MMS forced alignment (`tool/quran/align.py`; median error 116 ms against quran.com's Afâsî
  timings; Apple GPU, identical to CPU). Built by `tool/quran/build_altikulac.py` → one 24 kbps Opus file
  per surah (`build/quran_online/altikulac/`, 347 MB) + module `tool/quran/cache/modules/altikulac.json`.
  `tool/quran/check_module.py altikulac`: 114 surahs, 6236 ayahs, every file decodes and fits its timings.
- **Voices are downloads, nothing bundled** (owner: small app, download once). APK 130 → 51.6 MB.
  Files live on the owner's Drive (`prayer_times/quran_online/<reciter>/<sss>.opus`, public);
  `tool/quran/drive_voices.sh` lists them with the service account (read only) and `build_audio.py`
  uses only copies whose MD5 matches the local build. Afâsî: our Opus copies on Drive for devices,
  the original quran.com MP3 for browsers (`webUrl`).
- App: `VoiceManager` + `platform/voice_files*.dart` (`files/quran_voices/<id>/<sss>.opus`, temp file
  then rename, size checked, resumes, delete). Kur'an menu → **Sesler (indir / sil)**; corner notice while
  downloading; the Quran page offers the download. Play order: downloaded → online (only when
  `isOnline`) → text at reading pace with "connect to Wi-Fi or download".
- Bug found on the emulator before release: local names came from the link (`002.com/download`). Fixed,
  test added. Emulator: all 114 surahs downloaded from Drive.
- Menu: choose a surah, then **the ayah to start from** (e.g. Bakara 5). Replay button/row removed.
- Owner's recording ("▶ does nothing"): the first word was lit while paused and Bakara's first word lasts
  7.6 s. Now nothing is lit until the sound really plays; "Ses yükleniyor…" while buffering.
- Meal text: `&quot;` etc. unescaped (`build_text.py`); kit test forbids HTML leftovers.

## 2026-12-05 — web voices fixed (site only, no APK)
- Owner's recordings: Altıkulaç silent on the web; Afâsî highlight 2.6 s ahead of the voice ("Haşr" 18-24).
  Causes: Drive sends browsers no CORS header and refuses `<audio src>`; Chrome seeks inaccurately in the
  QDC MP3s (Xing TOC).
- Fix: `site/api/voice.js` proxies the Drive voice files in 4 MB parts (allow-list `site/api/_voice_ids.json`,
  written by `build_audio.py`; CDN-cached for a year). The web app fetches the parts (4 at a time), joins
  them into a `blob:` URL and plays our Opus file from memory (`QuranPlayer.resolveOnline`,
  `browserAudioBlobUrl`); browsers without Opus keep the MP3. Measured: playback matches the file decoded
  from its start (correlation 0.98); Altıkulaç silent at ayah boundaries; first sound ~3 s.
- Text of the chosen ayah shows at once; top line says the reciter (not "no sound") while loading.
- Sesler: ✓ marks the chosen voice, the cursor starts on it; web label "internetten çalar".

## 2026-12-05 — Altıkulaç timing fix (Sâffât 102, owner's recording)
- Cause: some per-ayah files on the owner's USB are split in the wrong place (37_101 = 33 s for a
  3-word ayah, 37_102 = 8.7 s for a long one); the highlight followed the files. Only surahs 14, 15, 37.
- `tool/quran/realign.py` finds such ayahs (length vs text at the surah's own pace) and aligns the joined
  files of the whole region against all its words, so boundaries come from the voice. Audio unchanged
  (no Drive re-upload). `check_module.py` now fails on squeezed/stretched words.
- Web redeployed; the APK gets the new index.json with the next release.

## 2026-12-05 — İsmail Biçer, reciter list, fallback
- `tool/quran/segment.py` finds ayahs inside hour-long recordings (MMS with star tokens, moving
  windows); `build_bicer.py` builds the İsmail Biçer module from the owner's USB (hatim "cüz" 1–15, 30 +
  "müfredat"): 65 complete surahs, 178 MB → `build/quran_online/bicer/` (owner uploads to Drive folder
  `bicer`; `drive_voices.sh` lists it; until then the index leaves him out). Check: 3071/3183 ayah
  boundaries on a pause; Necm (53, "müfredat") failed and is left out.
- "Aşr" recordings matched to passages (`asr_map.py`, 85/145) but their alignment is unreliable (97/355
  boundaries on a pause): off (`BICER_ASR=1`).
- Player: `fallbackReciterId` (first reciter = Altıkulaç) reads surahs the chosen one lacks; the board
  names who is heard. Menu: "Kur'an okuyan" opens a list (✓ chosen) instead of cycling.
- Turkish reciters always listed first (`TURKISH` in build_audio.py). Arabic trial reciters removed.

## 2026-12-05 — Architecture restructure (no release yet)
- Code moved to DDD / Clean layers (core, domain, application, infrastructure, presentation)
  with the LGS project's rules; get_it + injectable, Cubit, `Either`; checker
  `tool/check_structure.dart` + generated `PROJECT-MAP.md`. Reasons: docs/ARCHITECTURE.md.
- Old tests replaced by tests that mirror `lib/` (22 app + 14 quran_sync, all pass).
- Fixed during the check: reciter choice waited for the audio restart; equal-state emits skipped
  rebuilds (`revision`); menu focus used the previous rows; a stale settings snapshot reset the
  reader/reading on a mode switch (regression test added).
- Full feature walk on the Android TV 16 emulator (shots `~/Desktop/PrayerTimes-screens/v2-arch/emu/`)
  and the web build in Chrome: all features work; wake and reboot auto-open OK; CPU ~0.6 %.

## 2026-12-08 — v1.9.0+25 released (OTA via Drive)
- Contents: the 2026-12-07 entry below. Public APK sha256 matches the build; checked on the Android TV 16
  emulator: board, Quran mode, Bicer passage list, passage playback (shots `~/Desktop/PrayerTimes-screens/v1.9.0/`).
- Web version redeployed with all 146 Bicer files (owner uploaded the new ones).

## 2026-12-07 — Ismail Bicer whole Quran + passages, new Turkish meal, phone layout
- Bicer: hatim parts 1-29 (owner's USB) + curriculum surahs -> **114 surahs, 6236 ayahs**, `check_module.py bicer` OK.
  Part 25 ends at 45:32 (`ENDS_AT`); 45:33-37 come from one of the owner's passage recordings
  (`FILL`, bounds from 20 s transcription windows + pauses), its loudness matched to the hatim (`matched`).
  Squeezed ayahs re-aligned on their own stretch (`resplit`); 37:100 and 44:9 are genuinely quick (`QUICK`).
  Pause floor ignores digital silence (`DIGITAL_SILENCE`); opening letters (2:1, 50:1, ...) spelled as letter names in `align.py`.
- Passage recordings (165 files): `asr_identify.py` (20 s windows, capped generation, 3.5 GB stop) finds what each
  really holds (names are often wrong); `asr_passages.py` checks range, pauses, pace and each ayah by ear.
  **34 pass** (32 distinct ranges, used as passages); 60 fail "ayahs joined without a breath", the rest
  unrecognised / other passage / squeezed. `build_bicer.py` encodes them as `asr_<sss>_<aaa>_<bbb>.opus`.
- Drive: `tool/quran/drive_replace.sh` overwrites changed voice files in place (11 replaced); new files
  (49 surahs + 32 passages) must be uploaded by the owner (service account has no storage).
- Turkish meal now from Diyanet's Kur'an Yolu meal (2020 PDF, `tool/quran/meal_pdf.py`, 6236/6236 ayahs).
- Passage menu listed per reader from their recordings; "no passages" note otherwise.
- Portrait layouts (phone, 720x1280 canvas); Android orientation `fullUser`.

## 2026-12-11 — quran_sync from pub.dev, meals by path
- quran_sync 0.3.0 is published on pub.dev; the board uses `quran_sync: ^0.3.0`. The package
  bundles no translation any more: the Turkish and English meals come from the unpublished
  `quran_meals` package (`../quran_sync/meals`), so the board's meals are unchanged.
- Workflow actions moved to their Node 24 majors (checkout, setup-java, upload/download-artifact v5).

## 2026-12-14 — owner's feedback: update check, bigger times, Quran text size
- Manual update check: a failure now asks for the connection at that moment. "Check the
  internet" only when there is none; otherwise "the server or store did not answer (reason)".
  A Play copy whose In-App Updates call fails (not signed in, a copy Play does not own…) falls
  back to update.json's versionCode instead of reporting an error (`PlayUpdate.fromManifest`).
- "quranBand": the times strip is full width and as tall as on "Vakitler ve ayet" (176), so
  the times keep their size when the screen changes; clock + countdown on one line above it,
  right. Upright phone "quranBand" strip 128 → 170.
- On a phone, tablet or computer the Quran screen no longer shows the passage/reciter line
  and the "▲ or ▶ to start" hint (`QuranBoard.header`); the TV keeps them.
- Kur'an menu: "Yazı boyutu (Arapça ve meal)" and "Arapça yazı boyutu", 80–150 % as in the
  Quran app (`TextScaleEnum`, settings.json `quranTextScale` / `quranArabicScale`).

## Status notes kept in CLAUDE.md until 2026-12-16 (moved as they were)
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
