# Performance and security review before 1.19 (2026-12-19)

The owner asked for this before the next release ("Before you send release I want performance and
security analyzitaion"). It covers branch `feat/phone-remote`: announcement screen, phone remote,
slideshow, photo requests, the HomeCubit split. Numbers are measured, not estimated, unless a line
says otherwise.

## Performance

Measured on the `TV_1080p` emulator limited to 1 GB RAM (like the PEAQ), profile build, CPU time
read from `/proc/<pid>/stat` over 60 s.

| Screen | CPU per minute | Memory |
|---|---|---|
| Times screen (any design) | 0.55 CPU-s (~0.9 % of one core) | RSS ~88 MB |
| Slideshow running (10 s slides) | 0.34 CPU-s | same as the times screen |
| Quran screen, paused | 0.51 CPU-s | RSS ~116 MB |
| Quran playing | 1.95 CPU-s (audio decode, word highlight) | — |
| App in the background | 0.06 CPU-s | — |

An ARM TV chip is several times slower than the Mac running the emulator, so on the PEAQ the
times screen is likely a few percent of one core. Sound was not measured on the real TV.

What keeps it low:
- One timer in the whole app (`ClockPart`); the slideshow uses its one-second tick, not a timer
  of its own.
- The seconds, the countdown, the sky and the mihrab arch are separate repaint layers, so one
  second redraws a few numbers, not the 1280×720 board.
- Background photos are decoded at screen size (`ResizeImage`), never at file size.
- New this release: on a TV with less than 2 GB RAM the image cache is capped at 24 MB / 40
  images; the reciter index (11 MB of word timings) is parsed off the UI thread.
- The design rules forbid blur, shadows and animation on the board.

**Heat.** The app's own load is small. What it does control is the "keep the screen on" setting (default on),
which keeps the TV awake 24 hours a day, including the empty hours of the night. That is the
largest heat factor in the app's hands. See "Decisions for the owner".

Known costs left as they are:
- The Quran text and the reciter index load at start even on a TV that never opens the Quran
  screen (about 30 MB). Loading them only on demand needs a change in `quran_sync`, which comes
  from pub.dev and is not published now.
- The APK carries the Flutter engine three times. The x86_64 copy (18.5 MB of 58.5 MB) runs only
  on emulators and some Chromebooks.

Size: release APK 58.5 MB (1.18.0: 56.6 MB). The +1.9 MB is the new features' code plus
`qr_flutter` and `pinenacl`, across three processor types; one device gets about 0.6 MB of it.

## Security

### Phone remote (new)
- **Only the TV's own phones.** Pairing opens only from the TV menu, lasts 10 minutes and needs
  the QR on the TV's screen. The TV shows each request's code and someone at the TV must press
  accept. Messages from unknown or removed phones are ignored.
- **End to end.** Every message is sealed on the devices (NaCl box, `pinenacl`). The server
  (`site/api/remote.js`) and Redis see only ciphertext and can neither read nor forge a change.
  Keys are made on each device and never leave it, so there are no app-wide keys to pull out
  of the APK.
- **No replays.** Each phone numbers its changes; the TV ignores an old or repeated number.
- **Server.** A TV's token is stored only as its SHA-256; ids, tokens and bodies are checked
  against strict patterns and sizes; sends are limited to 30 a minute per address (no raw IP
  kept); a TV's inbox holds at most 200 messages.
- **Same-network shortcut (added after the owner's test, 2026-12-19).** While a TV has paired
  phones it listens on a local port (47800–47804, private IPv4 addresses only) and reports that
  address inside its sealed state, so only its own phones learn it. A phone on the same network
  posts the *same sealed envelope* there and falls back to the site when that fails. The port
  accepts only `POST /remote` with a small JSON body (≤ 8 KB, at most 50 waiting messages) and
  answers nothing but 202/400; the message is opened and checked exactly as one from the site,
  so a stranger on the network can neither read nor forge a change (test "a stranger's forged
  message is ignored"). Costs: Android allows clear-text HTTP for this (`usesCleartextTraffic`;
  the content is sealed anyway), iOS asks once for local-network access
  (`NSLocalNetworkUsageDescription`). After a message the TV checks the site every 5 s for
  3 minutes, then once a minute again: Redis use stays within the free plan.
- **Fixed in this review:** the TV now applies the announcement limits itself (8 lines,
  400 characters) and accepts a background photo id only as a plain id. Before, only the
  phone's editor cut the text, and an id with `../` would have been used in a file name
  (`docs/regressions.md`, commit `9d70bc7`).

### Site
- `/send-photo` (anyone): JPEG only (checked by its bytes, ≤ 2.4 MB), 5 a day per address,
  at most 40 waiting, deleted after 60 days. Names are shown in the panel as plain text, never
  as HTML.
- `/photos` and `/logs` (owner): `LOG_KEY`, compared in constant time; wrong key = 404; no
  referrer leaves the panel; log values are HTML-escaped.
- **Fixed in this review:** the log CSV keeps a value that starts like a formula (`=`, `+`,
  `-`, `@`) as text, so a crafted page path cannot run in Excel. Photos are now served with
  `X-Content-Type-Options: nosniff`.

### App
- Release builds (APK, AAB, iOS, macOS) are obfuscated (`--obfuscate --split-debug-info`).
- No secret is in the app: no API keys, the update URL is public, the Drive and signing keys
  live only on the owner's Mac and in CI secrets.
- Updates: HTTPS, SHA-256 of the APK checked against `update.json`, same signing key required
  by Android.

### Remaining risks (accepted, worth knowing)
- **Free Redis quota.** The remote mailbox, the photo panel and the usage log share one free
  Upstash store (500k commands a month). Someone flooding the public endpoints from many
  addresses could use it up for the month; the TVs keep working offline, only the remote, the
  logs and new photos would stop. A Vercel Firewall rate limit (owner's dashboard) would cover it.
- **The panel key sits in the address** (`/photos?key=…`, `/logs?key=…`), so it is in the
  browser history and in Vercel's request logs. Keep those pages to your own devices.
- **Queue filling.** Eight addresses could fill the 40-photo request queue for 60 days; deleting
  requests in the panel frees it.

## Decisions for the owner
1. **Night rest for TV heat.** Let the TV sleep at night, e.g. from one hour after the night
   prayer (isha) until 30 minutes before the dawn prayer (fajr). An app cannot switch a TV back
   on from standby, so someone would turn it on in the morning (the board then opens by itself).
   Off by default unless you say otherwise.
2. **Drop x86_64 from the TV APK.** About 40 MB instead of 58.5 MB for every TV update. Play and
   the App Store are not affected.
3. **Background photos out of git** (39 MB in `site/backgrounds`): move them into the panel's
   store, then remove them from the repository and this Mac.
