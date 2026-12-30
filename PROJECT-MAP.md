# Project map

**GENERATED — do not edit.** `dart run tool/generate_project_map.dart` rewrites it; `dart run tool/check_structure.dart` fails while it is stale. Rules: [CLAUDE.md](CLAUDE.md). 401 source files.

`core` → nothing · `domain` → core · `application` → domain · `infrastructure` → domain · `presentation` → application, domain. `main.dart` and `application/di/` are the composition root.

## Features — `lib/<layer>/<feature>/<kind>/`

| feature | domain | application | infrastructure | presentation pages |
|---|---|---|---|---|
| `announcement` | rules 1 | use_cases 1 |  |  |
| `weather` | enums 1 · interfaces 1 · read_models 3 · rules 1 | use_cases 1 | repositories 1 |  |
| `board` | enums 5 · interfaces 1 · read_models 3 · rules 5 | cubit 17 · use_cases 3 | services 1 | announcement, home, slideshow |
| `device` | enums 2 · interfaces 1 · read_models 2 | use_cases 5 | services 1 |  |
| `daily` | interfaces 1 · read_models 2 · rules 1 | use_cases 1 | repositories 1 |  |
| `place` | entities 3 · interfaces 2 · rules 1 | use_cases 5 | repositories 1 · services 1 |  |
| `quran` | enums 5 · interfaces 2 · read_models 2 · rules 3 | use_cases 6 | services 2 |  |
| `remote` | enums 4 · interfaces 4 · read_models 9 · rules 2 | cubit 6 · use_cases 16 | repositories 1 · services 3 | manage_tv, phones, scan, tvs |
| `settings` | enums 7 · interfaces 1 · read_models 3 · rules 3 | use_cases 2 | repositories 1 |  |
| `telemetry` | interfaces 1 · rules 1 | use_cases 1 | services 1 |  |
| `background` | enums 1 · interfaces 1 · read_models 3 · rules 1 | use_cases 7 | repositories 1 |  |
| `times` | enums 2 · interfaces 1 · read_models 1 · rules 3 | use_cases 2 | repositories 1 |  |
| `update` | enums 2 · interfaces 1 · read_models 1 · rules 1 | use_cases 2 | services 2 |  |

Kind folders hold one suffix each: entities · value_objects · read_models · enums · interfaces · rules · validators · use_cases · cubit/<page> · repositories · services. A page folder: `<page>_page.dart`, `body/<page>_body.dart`, widgets/ (`widgets/canvas/` = the drawings on the fixed 1280×720 canvas).

## Shared folders

- `core/base/` _(5)_
- `core/constants/` _(4)_
- `core/failure/` _(1)_
- `core/validators/` _(0)_
- `application/di/` _(1)_
- `infrastructure/config/` _(3)_
- `infrastructure/network/` _(5)_
- `infrastructure/platform/` _(19)_
- `presentation/base/` _(35)_ — ui
- `presentation/debug/` _(0)_
- `presentation/router/` _(0)_
- `presentation/base/ui/widgets/` — buttons, layout, notice, text

## Tests — mirror lib

`test/<layer>/<feature>/`. Page tests pump the 1280×720 TV canvas with the real fonts; the TV channel and the audio plugin are faked.

## Gate

`flutter analyze` · `dart run tool/check_structure.dart` · `flutter test`
