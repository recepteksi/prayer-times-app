# Releasing

**A merge into `main` is a release** (owner, 2026-12-10). `.github/workflows/release.yml` runs
once per merge and needs no one to watch it:

1. **Gate**: the same checks as every pull request (`ci.yml`).
2. **Version**: the next version comes from the conventional commits since the last `v*` tag:
   - a breaking change (`feat!:`, `BREAKING CHANGE`) bumps major;
   - any `feat:` bumps minor;
   - anything else bumps patch.

   Put `[major]`, `[minor]` or `[patch]` in the merge commit's title to choose the bump yourself.
   The build number is the last one + 1. The workflow pushes an annotated tag
   `vX.Y.Z` ("build N"), so there's no need to edit `pubspec.yaml`. With no tag yet,
   `pubspec.yaml`'s version (1.9.3+29) counts as the last release, so the first CI release is
   1.10.0 (build 30).
3. **Android**: one signed APK (sideload, updates itself from Drive) and one signed AAB (Google
   Play, `STORE=play`), built with the release key.
4. **Shipping**: each target runs only when its repository variable is `1`. If the variable is
   unset, that target is skipped, so nothing ships before its secrets are in place:

   | Variable | Target | Secrets it needs |
   |---|---|---|
   | `RELEASE_DRIVE` | Mosque TVs: overwrites the Drive APK + `update.json` in place (`tool/push_drive.sh`); TVs update within 12 h | `DRIVE_SA_JSON` |
   | `RELEASE_PLAY` | Google Play, track `PLAY_TRACK` (default `internal`; promote to closed/open/production in Play Console), with the version notes, status `PLAY_STATUS` (default `completed`; use `draft` while the app has never been reviewed) | `PLAY_SERVICE_ACCOUNT_JSON` |
   | `RELEASE_APPLE` | iOS + macOS builds uploaded to App Store Connect. You still pick the build and press "Submit for Review" there | `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` |
   | `RELEASE_WEB` | Web app `/app` and the download page on Vercel (`tool/build_web.sh` + `tool/publish_site.sh`) | `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` |

   The Android builds always need `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`,
   `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD`. Without them the release stops, so a
   debug-signed build never ships.
5. **GitHub release**: always, with the version notes and the APK attached.

`FAJR_RULE` (variable, `winter` or `summer`, default `winter`) goes into `update.json`.

## One-time setup (owner, on the Mac, in the repository folder)
Secrets are piped straight from the files, so nothing is printed:
```bash
base64 -i android/prayer-times-release.jks | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_STORE_PASSWORD --body "$(sed -n 's/^storePassword=//p' android/key.properties)"
gh secret set ANDROID_KEY_ALIAS      --body "$(sed -n 's/^keyAlias=//p' android/key.properties)"
gh secret set ANDROID_KEY_PASSWORD   --body "$(sed -n 's/^keyPassword=//p' android/key.properties)"
gh secret set DRIVE_SA_JSON < ~/.config/prayer-times-tv/drive-sa.json
gh variable set RELEASE_DRIVE --body 1
```
Run them one at a time, a few seconds apart.

The other targets need keys that only the owner can create:

- **Google Play**:
  1. In Play Console → Setup → API access, link a Google Cloud project and create a service
     account.
  2. Give it "Release to testing tracks" (and production later).
  3. Download its JSON key, then:
     ```bash
     gh secret set PLAY_SERVICE_ACCOUNT_JSON < key.json
     gh variable set RELEASE_PLAY --body 1
     ```
- **Apple**:
  1. In App Store Connect → Users and Access → Integrations → Team Keys, create a key with the
     **Admin** role. Cloud-managed signing needs Admin; no certificate is stored anywhere.
     Only the export is signed; never development-sign the archive (it creates a certificate per run).
  2. Set the secrets:
     ```bash
     gh secret set ASC_KEY_ID --body <Key ID>
     gh secret set ASC_ISSUER_ID --body <Issuer ID>
     base64 -i AuthKey_<id>.p8 | gh secret set ASC_KEY_P8_BASE64
     gh variable set RELEASE_APPLE --body 1
     ```
- **Vercel**:
  1. Create a token at vercel.com → Account → Tokens.
  2. Set the secrets:
     ```bash
     gh secret set VERCEL_TOKEN
     gh secret set VERCEL_ORG_ID --body "$(python3 -c 'import json;print(json.load(open("site/.vercel/project.json"))["orgId"])')"
     gh secret set VERCEL_PROJECT_ID --body "$(python3 -c 'import json;print(json.load(open("site/.vercel/project.json"))["projectId"])')"
     gh variable set RELEASE_WEB --body 1
     ```

## If a run fails
Re-run the failed jobs from the Actions tab. The tag already on the commit is reused, so the
version doesn't change. On a 403/429 from any store, stop and check the account before
re-running.

## Local release (fallback)
`tool/release.sh` still builds on the Mac and pushes to Drive. It uses `pubspec.yaml`'s build
number, so first raise it above the last tag's build.

## Version notes (every release)

Before merging into `main`, update `distribution/whatsnew/whatsnew-tr-TR` and
`distribution/whatsnew/whatsnew-en-US` (what changed for users, at most 500 characters each —
Google Play's limit). They go to Google Play ("What's new") and the GitHub release. The version
step fails if they did not change since the last tag, so no release ships without notes.


## Choosing where a release goes
`distribution/release-targets` lists the targets a merge into `main` releases to: `drive`, `play`,
`apple`, `web` (spaces, commas or lines; `#` comments). Since 2026-12-15 it names all four
(owner: "all version for all platforms"). Change the file in the release pull request to leave
a target out. Actions → Release → "Run workflow" has a `targets` box that overrides the file for that
run (e.g. `drive web`). A target also needs its repository variable `RELEASE_<NAME>=1`. The tag,
the APK/AAB build and the GitHub release always run; skipped stores just get a later build.
## Background photos (no release)
Photos are added, edited and published on the site itself: `/photos?key=<LOG_KEY>` (see
`site/backgrounds/README.md`). No deploy and no app version: the apps read the list at run time.

## Site only (no release)
`tool/deploy_site_only.sh` deploys `site/` from a staged copy that keeps the live release files
(`update.json`, download page, sitemap, APK, web app), so TVs never go backwards. Never run
`vercel deploy` straight from `site/`: its `update.json` is stale. `SITE_CHANGES=1` lets changed
site files (API, `/photos`, `vercel.json`) go live, `PAGE=1` also the download page; `DRY_RUN=1`
checks without deploying. "Neler yeni?" is filled by `tool/site_version_notes.py` from each release's
`distribution/whatsnew/whatsnew-tr-TR` (at every release and site deploy); never edit it by hand.
