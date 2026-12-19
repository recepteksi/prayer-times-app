# Regressions — the class of each mistake, and what now catches it

Git records every fix; this records the lesson. One row per CLASS of mistake (CLAUDE.md
"Rules", fixes): a test that fails without the fix, a mechanical guard where one is possible
(`check_structure` or a lint beats a written rule), and a row here. Delete a row when it stops
teaching anything.

| Class | What happened | Guard |
|---|---|---|
| A resting board kept working | During the night rest the minute still rebuilt the board, synced times, checked the clock over the network and pinged; Quran audio on a Quran screen would have kept playing in the dark (owner's question before 1.19.0, 2026-12-19). | While resting the minute does only the rest check, the update check and the phone mailbox; the rest stops Quran audio. `home_page_test` "a TV rests at night…" checks the state is not rebuilt. |
| Two kinds of DateTime mixed | The night rest built "today" as a local DateTime while the board's clock is Turkey's wall time in UTC form; the wake alarm came 3 hours early (caught on the emulator before release, 2026-12-19). | Rules take midnight from `now` itself (`NightRestRules`); `night_rest_rules_test.dart` runs a UTC-form clock. |
| A limit kept only by the sender | The phone's editor cut the announcement to 8 lines / 400 characters, but the TV took any text from a paired phone, and a photo id went into a file name unchecked (a `../` id could read outside the photo folder). Found in the security review, 2026-12-19. | `SettingsMapRules.fromMap` (every settings read and every phone change) applies `AnnouncementRules.clean` and `BackgroundRules.clean`; `settings_map_rules_test.dart`, `background_rules_test.dart`. |
| A text measured differently from how it is drawn | The daily hadith of 2026-12-18 was measured without the Turkish locale and the inherited line-height rule, came out 6 px short and lost its last line on phones and the TV; other days' passages were short too. | `PassageView._height` measures with the same locale, width basis and height behaviour as `Text`; `passage_view_test.dart` fits every verse, hadith and prayer of `daily.json` in three boxes. |
| A notice that hides what it stands on | "… vakti girdi" replaced the countdown for 10 minutes; users want it for one or two (2026-12-16). | `ScheduleRules.enteredMinutes` = 2; `schedule_rules_test.dart`. |
| A layout made for one screen shape | Upright phones got a fixed 9:16 board: empty bands, small times, the morning pill cut off at the edge and lying over times (2026-12-16). | `FittedCanvas` takes the phone's shape, `FajrBadgeDelegate` keeps the pill inside; `home_page_test.dart` pumps 360×640 and 412×915; `check_structure` requires the 360×640 phone. |
| A clock that only ticks | HH:MM froze on a mosque TV after standby (2026-12-12). | The device time is read again on every lifecycle change; `home_page_test.dart`. |
| A stale snapshot written back | Switching the mode saved an old settings snapshot over the chosen reader. | Settings are read live from the repository (docs/ARCHITECTURE.md); `home_page_test.dart`. |
| A reused web audio element | The web went on playing the previous file after a range change. | A fresh player per range on the web; `player_sources_test.dart` in `quran_sync`. |
| Text squeezed until it cannot be read | A long meal was shrunk to 10 px, then faded and cut; a user could not read it on a car screen (2026-12-16). | `quran_sync` pages a long ayah instead of shrinking it: `quran_sync_test.dart` (whole meal shown, readable size). |
| One setting that moves two things | "Text size" scaled the Arabic and the meal together, so the meal could not be made larger alone (2026-12-16). | Two settings, `quranArabicScale` and `quranMealScale`; a test changes one and checks the other, and that older saved sizes look the same (`settings_repository_test.dart`). |
| CI that uses up an account limit | Every Apple build made a new development certificate until the account was full (2026-12-15). | Archives are not signed with a development certificate; only the export signs (`release.yml`, docs/HISTORY.md). |
| Driving a remote service too hard | GitHub suspended the account twice (2026-11-18/19) after bursts of pull requests and CI polling. | `github-safety` skill, `~/.claude/hooks/github-guard.sh`; no polling loops. |
| A list kept by hand beside an automatic release | The site's "Neler yeni?" stopped at 1.10 while 1.17.0 was live (2026-12-16). | `tool/site_version_notes.py` builds it from the release notes at every release and stops the release when the version has none. |
