# Megrim — where things stand

_Last updated: 2026-12-29: **v1.0.12 is out on GitHub and the App Store** (French and German; the phone's own texts translated; PDF columns): tagged and published on GitHub 12-28 (versionCode 17, APK verified), App Store build 18 approved 12-29; F-Droid 171–173 to follow. #28 moved to a later release. C2 (widget, iOS Live Activity) is deferred to 1.1.0._

A resume-here snapshot: what is shipped, what is in flight, and what the open threads are.
`docs/SPEC.md` §12 remains the detailed running history; this file is the short version.

## Next steps (as of 2026-11-12)

**`v1.0.12` (tagged and published on GitHub 2026-12-28; version 1.0.12+17; App Store build 18
approved 12-29; F-Droid 171–173 to follow; translations release):**
- App Store page lists all six languages (English, Czech, French, German, Polish, Ukrainian;
  Steve checked 12-29): the first build with the `.lproj` folders.
- **German switched on** (rendered and reviewed 12-19; wording fixes went through Weblate,
  PR #50, with three Polish and Czech PDF headers that broke mid-word).
- **French switched on** (12-26/28). A native speaker (`younrx`, from issue #22) made 20 edits
  on Weblate between 12-19 and 12-22 and has not said whether they are finished; Steve chose
  to go ahead on 12-26. Rendered 12-26: eight texts brought in line with the reviewer's own
  wording (Weblate PR #53), and the PDF's Time column widened from 28 to 31 for "Heure".
  Steve's emulator and iOS-build test passed 12-28 (`.claude/test-ship-fr.md`).
- The PDF entries table's Date, Time, Sev and Symptoms columns widened (German and most
  Ukrainian dates on one line; one Ukrainian date form, "13 черв. 2025 р.", still wraps).
- **The app-icon shortcut and iOS's Face ID question translated** (three messages, `native*`,
  written into `values-<lang>/strings.xml`, `<lang>.lproj/InfoPlist.strings` and the Xcode
  project by `tools/l10n.py sync`). The `.lproj` folders may also change the App Store page's
  "Languages" line (English only so far): look after the release.
- CI actions bumped off Node.js 20; `release.yml` uses them for the first time at this tag.
- Mac, 2026-12-28: adb 37.0.0 predated macOS 27 and its daemon crashed on every start, hiding
  the emulator from `flutter run`; `sdkmanager "platform-tools"` (37.0.3) fixed it. Test
  scripts now start with an adb update and check.
- No store screenshot retake: no screen changed since v1.0.11.
- Not in it: #28 (`share_plus`), #33, Spanish, Chinese.

**`v1.0.11` (tagged and published on GitHub 2026-12-12; translations only):**
- Merged without a manual test (Steve, 2026-12-12): the change is one line through the path
  tested for Czech and Polish, every screen and the PDF were rendered, and the PDF font was
  checked for every Ukrainian character. iOS build 17 is on the App Store and F-Droid serves 161–163 (both seen 12-19).
- **Ukrainian switched on.** The translator (`wulflviv2009-droid` on GitHub) was asked on
  2026-12-06 to go over the 128 machine-review corrections; no pass was reported by 12-12, and
  Steve decided to ship on the D8 bar (machine review plus every screen and the PDF rendered).
- Fixed in Weblate on 2026-12-12 (PRs #46 and #47): 20 plurals that had both `=1` and `one`
  (Flutter uses `one` for 1 and for 21, 31…, so the `=1` text was never shown and gen-l10n
  warned); "Not sure" for Headache? shortened to "Не знаю" and the PDF's Duration column to
  "Трив." (both broke mid-word); "861 днів" in the PDF's Suspected Factors line reworded.
- Known, left as is: Ukrainian dates end in "р." ("7 груд. 2026 р."), which wraps in the PDF
  entries table's Date column and makes the sample report 12 pages against 10 in English.
- Also in the release: the Polish "rimegepant" correction (1.0.10 shipped "rymegepant").
- Not in it: French, German, Chinese (machine-reviewed 12-04, not rendered yet) and Spanish
  (100% since 12-06, almost certainly a machine translation, not reviewed at all).


**`v1.0.10` (release commit 2026-12-05; version 1.0.10+15, F-Droid 151–153, iOS build 16):**
steps in `.claude/test-release-1.0.10.md`. Tagged the same day as the English freeze, by Steve's
decision (both shipped languages were complete), so D9's 3–5 day wait was not used.
- **Czech and Polish switched on**: the first two languages, after the machine review of
  2026-12-04 (386 fixes across six languages, PR #43) and the revised bar (TRANSLATIONS.md D8).
  Weblate's review workflow is off. French, German and Ukrainian are fixed and wait for the next
  wave; Chinese waits on its drug names and the PDF font.
- **#32, the calendar page in the PDF**: built, see BACKLOG #32 "As built".
- Steve tested both on the Android emulator (2026-12-05). Not tested: a real phone and iOS
  (his call). Open: the Polish daily-reminder retest (`.claude/test-ship-pl-cs.md` A6b, optional;
  the first try waited 3 minutes for an inexact alarm).
- The five new calendar messages: translated in Weblate for fr, de, uk and zh on 2026-12-06 (PR #45).
- The promise on issue #22 (say when a build with Czech is available) was kept on 2026-12-05/06.

**1.0.9 is released** (see the section below). F-Droid picks it up by itself, usually about a
week after the tag (2026-11-10): check f-droid.org shows 1.0.9 (versionCodes 141–143).

**Translations (Weblate).** The auto-merge workflow works: the first real Weblate PR (#25,
French) was merged by it on 2026-11-11. French: 70 of 620 strings (11%) and 7 of 12 glossary
terms, one volunteer, nothing reviewed yet. A comment was left on 2026-11-12 asking them to
tell "Dizziness" and "Vertigo" apart (both "Vertiges"). Ukrainian and Chinese not started.
A language ships once complete and reviewed (TRANSLATIONS.md D5). **Still waiting on:**
libre hosting approval (requested 2026-11-10; the project is on a trial until then), then post
on GitHub #22 and #19 with the Weblate link (drafts ready; Claude posts on Steve's OK).

**Next release (after `v1.0.10`):**
1. **#28**: move `share_plus` off the Kotlin Gradle Plugin before the next Flutter upgrade (left
   out of 1.0.10: it needs real-phone and iPhone share tests).
2. The next wave of languages: French and German (machine-reviewed 2026-12-04), Spanish (not
   reviewed), then Chinese (drug names, PDF font). Ukrainian goes out in 1.0.11.
3. iOS `InfoPlist.strings` so the Face ID reason and the shortcut title are translated. This
   adds `cs.lproj`/`pl.lproj` folders, which may also be what the App Store page's "Languages"
   line is built from: on 2026-12-06 the store listed English only for 1.0.10, although the app
   follows the phone's language (Steve checked Czech on his iPhone). The per-app Language row in
   iOS Settings showed only once the phone had a second preferred language (developer reports on
   Apple's forums say the same; not confirmed by Apple).
4. Proposed: **#33**, a "Colour-blind friendly colours"
   setting (severity in purple instead of green → red; donuts unchanged).

**Then:** C2 for 1.1.0 (home-screen widget #23 (2), iOS Live Activity #23 (3)); #30
(postdrome) and #31 (care status) from the 2026-11-02 user email, order to decide; backlog #34
(Analytics switches, GitHub #48) and #35 (more weather factors, GitHub #49), asked for 2026-12-19
and answered on #49; #21 (cycle
log), #15, #22(b) once licensing is settled.

**Small chores:** `actions/checkout@v4` and `actions/setup-java@v4` in CI target Node.js 20,
which GitHub is retiring; bump them sometime. Optionally backfill the blank GitHub release
descriptions before 1.0.8 from the README's release history (Steve's call).

## `v1.0.9` (versionCode 14, tagged 2026-11-10)

Android: **released 2026-11-10** (`release.yml` green; APK/AAB published, not draft or
prerelease; the description came from `docs/release-notes/1.0.9.md` automatically). The
published APK verified: versionCode 14, versionName 1.0.9, signed `CN=Steve Maegley` SHA-256
`c316cce2…`, permissions unchanged from 1.0.8 (the only manifest change is `localeConfig`).
**iOS 1.0.9 (build 15): submitted 2026-11-10, approved 2026-11-11.** New screenshots (incl.
iPhone Duo), and the App Store header from `tools/store_header.py` (#29).

Contents: translations phases 1–2 (all text in `app_en.arb`; dates, times, numbers and the
calendar's first weekday follow the phone's region), the sleep-hours decimal comma, the Donate
tile removed on iOS.

**Region expansion, done 2026-11-12** (planned 2026-10-30 as Option B, `docs/APP_STORE.md`):
with the Donate tile off iOS, Steve declared DSA **non-trader** status, confirmed "not a
regulated medical device" (EEA/UK) and made the app available in **175 countries and regions,
all but China mainland** (needs a Chinese ICP filing number), with future regions added
automatically. Live in the UK, DE, FR, CA, AU, JP and BR stores the same day. Review note 5 in
APP_STORE.md updated for the next submission. Optional, not done: a line in `docs/PRIVACY.md`
for EU/UK readers (the developer receives no personal data; Open-Meteo sees the IP address and
the rounded location).

## `v1.0.8` (versionCode 13, tagged 2026-10-30)

Android: **released 2026-10-30** (`release.yml` green in 7m20s, APK/AAB published, not
draft/prerelease; the published APK verified: versionCode 13, versionName 1.0.8, signed
`CN=Steve Maegley` SHA-256 `c316cce2…`, permissions INTERNET, ACCESS_NETWORK_STATE,
USE_BIOMETRIC, USE_FINGERPRINT, POST_NOTIFICATIONS, VIBRATE, RECEIVE_BOOT_COMPLETED). F-Droid
picks up the tag by itself (versionCodes 131–133, with the new description, screenshots and
changelog from the tagged commit); the new plugin `flutter_local_notifications` ships no prebuilt
binaries. **iOS 1.0.8 (build 14): submitted to App Review 2026-10-30, approved and released 2026-10-31** (first archive from
Xcode 27; new screenshots, notifications line in the review notes).

Groups A, B and C1, each tested by Steve from a script (emulator, a real Android phone where
native code changed, and the iOS Simulator), all passed. Schema v3 → v6, additive. Notes:
`docs/release-notes/1.0.8.txt`; README's release history has the long version.

1. **`feat/attack-details`: tested and merged to `main` (2026-10-29, `3c6cfc0`).** Steve's run on the Android emulator passed
   every test in Parts A–G on 2026-10-28 (including the v3 → v4 upgrade keeping old numbers). It
   turned up one wording problem: the Impact hint "How much did it stop you?" made "Unable" read as
   "unable to stop me". Fixed in `55deb8a` (hint "How well could you do your usual things?", the
   chosen level explained under the buttons); R1 re-test passed.
   **`main` now carries schema v4, so the next release from `main` is 1.0.8 with everything
   merged by then; there's no small fix from `main` before it.** An urgent fix to the shipped app
   would have to be a branch off the `v1.0.7` tag. Backlog #20 (symptoms),
   #22(a) (impact on the day) and #26 (attacks without headache: silent / vestibular migraine) in one
   schema v4 upgrade. Event Detail and Quick Log get "Headache? Yes / No / Not sure" (existing
   entries read Not sure and count as headache, so old numbers don't change); Impact and Symptoms
   on Event Detail; a grey ring and "No headache · with aura/vertigo" in History; Analytics
   monthly days "including N without headache", Symptoms and Impact cards; the PDF has an
   "Attacks without headache" section and a Symptoms column; export/import and the schema carry the
   new fields (docs say "app v1.0.8+"). 337 tests pass. Script: `.claude/test-attack-details.md`
   (Part A starts on `main` to test the upgrade).
   - **Unexplained, watch for it:** switching the emulator from a `main` build to the branch,
     `flutter run` printed "Uninstalling old version..." and wiped Megrim dev's data, though both
     have the same version and Android setup. Workaround and diagnosis: `flutter build apk
     --debug` then `adb install -r -t build/app/outputs/flutter-apk/app-debug.apk`, which fails
     with the real error instead of uninstalling.
2. **`feat/medications` (group B: backlog #18 + #19, schema v5): tested and merged to `main`
   (2026-10-29, `2107a55`).** Steve's run passed every part; Part G (iOS) was run later and passed
   (2026-10-30) (`.claude/test-medications.md`; made-up import data in
   `app/test/fixtures/sample-data.medications.json`). Acute medications get a class (asked once when a new
   name is entered, skippable; Settings › Medications); Analytics counts medication days per class
   and shows a calm notice when each of the last 3 complete months reached an ICHD-3 8.2 level;
   preventive medications with start/stop dates, marked on the monthly chart; "Relief tried" on
   entries; a "What helped" card; all of it in export/import and the PDF. ICHD-3 checked
   2026-10-29, which corrected three details of the backlog plan (see BACKLOG #18 "As built").
   **Notice wording approved by Steve 2026-10-29.** 386 tests pass (UTC and Denver).
   Also on the branch: a dose on a multi-day entry now records its day (before, the dialog could
   only place it on the start day).
3. **Group C, split in two (Steve, 2026-10-29):**
   - **C1: tested and merged to `main` (2026-10-30, `d3620d3`).** Every part passed, including
     the real Android phone (Part G) and the iOS Simulator (Part H); the iOS build compiled on
     Xcode 27.1, which replaces Simulator.app with Device Hub.
     (`.claude/test-checkins.md`). Backlog #16 (the "No migraine today" check-in, schema **v6**:
     Quick Log button, calendar sheet, Days tracked, Migraine days vs clear days, PDF, export),
     #27 (daily reminder) and #23 (3) on Android (the "Migraine in progress" notification). The
     first notification plugin (`flutter_local_notifications`); new permissions
     `POST_NOTIFICATIONS` (runtime), `VIBRATE`, `RECEIVE_BOOT_COMPLETED`. PRIVACY, SPEC, README's
     permissions line, METHODS, IMPORT and the schema are updated; the **F-Droid listing text**
     still needs the new permissions at release. Neither notification shows on a secure lock
     screen. Release APK built and checked on the VM (permissions, icon kept, no banned
     dependency). Needs a real Android 13+ phone for the notification tests, and `pod install` on
     the Mac for iOS (new plugin).
   - **C2, after:** #23 (2), the home-screen widget on Android and iOS, and #23 (3) on iOS (Live
     Activity). It needs a WidgetKit extension and an App Group, which are written on the VM but
     compiled and tested on the Mac.
4. **Store screenshots for 1.0.8: retaken and merged** (2026-10-30, `81d996d`, merge `df027fd`).
   The made-up demo data gained check-ins, medication classes, a preventive, and symptoms,
   impact and relief; shot 04 is now "Migraine days vs clear days" (was By day of week). Android
   sets are in the fastlane folders; the iOS sets (6.9", 6.3", 13" iPad) are on Steve's Mac in
   `screenshots/ios/`, to upload in App Store Connect with 1.0.8. On Xcode 27, the Simulators are
   the 18-series: `MEGRIM_SIM_IPHONE_69="iPhone 18 Pro Max" MEGRIM_SIM_IPHONE_63="iPhone 18 Pro"
   MEGRIM_SIM_IPAD_13="iPad Pro 13-inch (M5)"`.

**Store screenshots: retaken 2026-10-30 for 1.0.8** with the automated capture (first taken
2026-10-09): 10 shots (Log with the backup line, Analytics overview with migraine days per month,
factors, Migraine days vs clear days, History list and calendar, entry detail, Settings ›
Privacy, two dark) for Android phone + Pixel Fold (F-Droid,
committed) and iPhone 6.9" / 6.3" / iPad 13" (to upload in App Store Connect with 1.0.8). The old F-Droid set,
which showed Steve's real last-migraine date, is gone. To retake: `tools/screenshots.sh <target>`
(guide `.claude/test-store-screenshots.md`); `tools/screenshots.py --stale` says whether screens
changed since. iPhone Duo sets wait for a Duo Simulator in Xcode (`MEGRIM_SIM_DUO`).

**Backlog still open** (details in `docs/BACKLOG.md`). Agreed order, 2026-10-27:
- ~~**A: #26 + #20 + #22(a)**~~: merged to `main` 2026-10-29 (above).
- ~~**B: #18 + #19**~~: merged to `main` 2026-10-29 (above).
- **#25** move UI text into a message file (ARB): groundwork for translations. GitHub **issue #19**
  (a Simplified Chinese request) depends on it; no reply posted on the issue yet. Note that issue
  #19 and backlog #19 are different things.
- ~~**C1**~~: merged to `main` 2026-10-30 (above). **C2** (the widget, #23 step 2 on both
  platforms, and the iOS Live Activity, #23 step 3) is **deferred to 1.1.0** (Steve, 2026-10-30).
- **#29** App Store custom header and iPhone Duo screenshots, and **#28** `share_plus`: planned
  for the next release (Next steps above).
- **D: #21** opt-in menstrual cycle log.
- **E: #15** (remember export location / automatic backups). The iOS Live Activity, once in E,
  is now part of C2.
- **#22(b)** validated impact questionnaire: blocked on licensing.

**Dev machine (2026-10-28):** Steve moved from the M4 Mac mini to an **M6 Mac mini (32 GB)**.
The AVDs came across; `megrim_phone` crashed once on first launch (most likely its M4 quick-boot
snapshot) and then ran fine, with the hardware keyboard now on. `Pixel_7` failed to start; not
looked into. Cold-boot each AVD once on the new Mac (`emulator -avd <name> -no-snapshot-load`),
especially `megrim_phone` and `megrim_fold` before the screenshot run.

**Housekeeping (optional)**
- The erased commit `a056b55` (a personal export committed by mistake, removed from history
  2026-10-08) can still be fetched from GitHub by its exact id until GitHub's own cleanup; GitHub
  Support can purge it on request. Steve judged this not worth doing.
- Merged branches still on GitHub (`feat/app-lock`, `fix/android-backup`,
  `feat/monthly-migraine-days`, `fix/factor-onset-days`, `feat/app-shortcut`,
  `docs/readme-refresh`, `chore/release-1.0.7` if pushed) can be deleted whenever convenient.
- `tools/report.html` is a community contribution marked as unmaintained in `docs/REPORT.md`; no
  action planned.

## `v1.0.7` (versionCode 12, tagged 2026-10-08)

Android: **released 2026-10-08** (`release.yml` green, APK/AAB published, not draft/prerelease;
the published APK verified: versionCode 12, versionName 1.0.7, signed `CN=Steve Maegley` SHA-256
`c316cce2…`, permissions INTERNET, ACCESS_NETWORK_STATE, USE_BIOMETRIC, USE_FINGERPRINT). F-Droid
follows by itself. **iOS 1.0.7 (build 13): submitted to App Review
2026-10-08, APPROVED and released by 2026-10-09** (What's New = the release notes minus the
Android-only lines; Face ID explained in the review notes).

**F-Droid pipeline, checked 2026-10-09:** still serving 1.0.5. 1.0.6: bot entries 2026-10-06,
**built** in the 2026-10-07→08 build run (111/112/113, no failures), publishing run in progress
since 2026-10-08 09:22 UTC. 1.0.7: bot entries added 2026-10-09 07:25 UTC, after that build run
started, so it builds in the next cycle; expected to be served around 2026-10-14/15 (1.0.5 took
about six days tag-to-served). Both versions will be published; clients offer the newest. Each item below
had a manual test script on the emulator (and a real phone where native code changed), all
passed.

- **Android backup actually includes the diary.** The database is `app_flutter/megrim.sqlite`
  (path_provider's documents directory), which only the `root` backup domain covers; the API 31+
  rules listed only database/sharedpref/file, so Android 12+ Google backup and device transfer
  carried no events. Now `root` + `app_flutter/megrim.sqlite` (the file only: the whole folder
  includes debug `flutter_assets/` and exceeded the 25 MB quota). Verified with a `bmgr` backup →
  uninstall → restore on the emulator.
- **App lock (backlog #24).** Settings › Privacy: the phone's own fingerprint/face/PIN via
  `local_auth`, "Lock after" (immediately/1/5/15 min, default 1), and "Hide in recent apps"
  (Android `FLAG_SECURE`, iOS blank overlay). **Adds `USE_BIOMETRIC` and `USE_FINGERPRINT`**
  (install-time, no prompt); PRIVACY and the F-Droid description updated. `MainActivity` is now a
  `FlutterFragmentActivity`. iOS checks (Face ID prompt, switcher) still to do in TestFlight.
  Encryption at rest was reviewed and is **not planned**.
- **Migraine days per month (backlog #17)** on Analytics (after Summary) and in the PDF report:
  last 30 days, average over the last 3 complete months, a bar per month since the first entry.
  Export gains `migraine_days_*`.
- **Suspected Factors corrections.** Migraine-days are onset days, and days 2+ of a multi-day
  migraine leave the comparison (`excluded_mid_attack_days` in the export). The pressure factor
  now reads both sides from the cached daily-mean series (it compared hourly onset deltas with a
  daily-mean baseline, which inflated the extreme buckets: OR 41 → 0.6 on the sample data). Users'
  odds ratios will change; say so in the release notes. Rationale in `docs/METHODS.md`.
- **"Log migraine" app-icon shortcut (backlog #23 step 1)**, Android and iOS (iOS checked in the
  Simulator). No plugin, no permission.

## Shipped: iOS App Store (2026-09)

**APPROVED and LIVE** —
[Megrim: Migraine Diary](https://apps.apple.com/us/app/megrim-migraine-diary/id6808385548)
(Apple ID `6808385548`), approved the week of 2026-09-07 after one Guideline 2.1
information-request round (details below). US storefront only, free. **Current store build: 1.0.6 (12),
approved 2026-10-06** (submitted 2026-10-05). Previous: **1.0.5 (11),
approved and released 2026-09-30** (submitted 2026-09-29 — about a day in review). Previous: **1.0.4 (10),
approved and released 2026-09-27** (submitted 2026-09-22 — a bug-fix update to an approved app, no
questions asked). Previous: **1.0.3 (9),
approved and released 2026-09-20** — a bug-fix update to an approved app cleared in about a day with no
questions.
Post-launch note (2026-09-11): App Store *search* takes days to index a new app, and "Megrim"
fuzzy-matches "Megillah" until real installs teach the brand term — seeding installs/ratings via
the direct link is the fix; README now carries the store link so web search picks it up too.

## The submission trail (2026-09-03)

**Megrim is now a two-platform Flutter app.** The iOS port (`app/ios/`, merged same day it was
scaffolded) runs the identical Dart codebase; at the time the only iOS-specific code was the
iPadOS share-sheet anchor (since then: the app-lock blank overlay and Face ID string, and the
app-icon shortcut handler in `AppDelegate.swift`, all on `main`). Build **1.0.2 (8)** was submitted to App Review 2026-09-03 5:52 PM (submission ID
`ed4d3f5e-d1d3-4f5a-bf36-d06655246296`). First response (2026-09-05) was a **Guideline 2.1
"Information Needed"** hold — the standard new-developer questionnaire, not an app rejection.
Replied 2026-09-06 14:05 with the six written answers (kept below in `docs/APP_STORE.md`) plus a
screen recording captured on a physical iPhone via TestFlight internal testing (the app's
first-ever run on real Apple hardware), same text mirrored into the Notes field; **resubmitted,
status Waiting for Review**. TestFlight gotcha for next time: an internal tester added before a
build reaches "Testing" state never receives an invite email, and group re-add didn't resend —
adding the same address as an *individual tester on the build* did. The full release runbook and
listing content live in `docs/APP_STORE.md`; the operational facts:

- **Listing name `Megrim: Migraine Diary`** (bare "Megrim" is taken on the App Store); home-screen
  name stays Megrim. **US-only availability, free** — chosen deliberately so the Ko-fi tile stays
  policy-clean under the post-Epic US guideline 3.1.1. Expanding countries later requires first
  shipping a build that removes/gates the donate tile.
- Apple Developer **individual** membership ($99/yr, enrolled + approved 2026-09-03), team ID
  `96Q4Y32NC5`. Privacy label: **Data Not Collected**. Age rating 12+ (Medical/Treatment:
  Infrequent). Declared not-a-regulated-medical-device. DSA setup skipped (US-only).
- **Signing is MANUAL for Release** (team has no registered devices, so automatic signing cannot
  archive): Apple Distribution cert + "Megrim App Store" provisioning profile, selected in the
  Runner target. Profile expires ~2027-09 — regenerate at developer.apple.com → Profiles.
  Simulator/debug workflows are unaffected.
- Build numbers: iOS build 8 ≠ Android versionCode 7 for the same 1.0.2 (build 7 was rejected at
  ingestion for missing purpose strings — ITMS-90683; fixed by adding NSCamera/NSPhotoLibrary/
  NSLocation usage strings that truthfully say the app doesn't use those APIs, which file_picker's
  bundled media components reference). Passed via `flutter build ipa --build-number=N`.
- Google Play remains **deferred** (12-tester requirement + donation-link removal made it a worse
  deal than Apple for this app; see the memory notes / `docs/APP_STORE.md`).

## Shipped

| | |
|---|---|
| Latest release | **`v1.0.12`** (versionCode 17, tagged 2026-12-28; GitHub 12-28, published APK verified; App Store build 18 approved 12-29; F-Droid 171–173 to follow): French and German, the app-icon shortcut and the iPhone Face ID text translated, wider PDF columns; no schema change. Previous: **`v1.0.11`** (versionCode 16, tagged 2026-12-12; GitHub 12-12; App Store build 17 and F-Droid 161–163 out by 12-19): Ukrainian, and the Polish "rimegepant" correction; no schema change. Previous: **`v1.0.10`** (versionCode 15, tagged 2026-12-05; GitHub 12-05, App Store build 16 approved 12-06, F-Droid to follow): Czech and Polish, the calendar page in the PDF report (#32), sleep hours shown with the region's decimal separator; no schema change. Previous: **`v1.0.9`** (versionCode 14, tagged 2026-11-10; GitHub 11-10, App Store build 15 approved 11-11, iOS in 175 countries from 11-12): translations groundwork (dates and numbers follow the region), the sleep-hours decimal comma, no Donate link on iOS; no schema change. Previous: **`v1.0.8`** (versionCode 13, tagged 2026-10-30; GitHub 10-30, App Store 10-31, F-Droid by 11-10): check-ins with Days tracked and Migraine days vs clear days, the daily reminder and the Android Migraine in progress notification, symptoms, impact and attacks without headache, medication classes, preventives and relief (see the section above); schema v3 → v6. Previous: **`v1.0.7`** (versionCode 12, tagged 2026-10-08): app lock, migraine days per month, the "Log migraine" shortcut, the Android backup fix and the Suspected Factors corrections (see the section above); no schema change. Previous: **`v1.0.6`** (versionCode 11, tagged 2026-10-05), signed APK + AAB on the [GitHub release](https://github.com/smaegley/megrim/releases/tag/v1.0.6); the published APK verified as signed with the real release key (`CN=Steve Maegley`, SHA-256 `c316cce2…`) with the permission list unchanged. Contents: the in-app PDF report (backlog #12) and the opt-in backup reminder (#14). No schema change. Previous: **`v1.0.5`** (versionCode 10, tagged 2026-09-29), signed APK + AAB on the [GitHub release](https://github.com/smaegley/megrim/releases/tag/v1.0.5); the published APK verified as signed with the real release key (`CN=Steve Maegley`, SHA-256 `c316cce2…`). Contents: the recent-locations picker (#18), the away-from-home share and the "Travel" trigger (backlog #13, schema **v3**, additive). Previous: **`v1.0.4`** (versionCode 9, tagged 2026-09-22), signed APK + AAB on the [GitHub release](https://github.com/smaegley/megrim/releases/tag/v1.0.4); the published APK verified as signed with the real release key (`CN=Steve Maegley`, SHA-256 `c316cce2…`). Contents: #14 end-date shift, #16 analytics block, #11 report page, #17 event time zones (schema v2, additive). F-Droid picks the tag up automatically |
| Signing | Release keystore `CN=Steve Maegley`, SHA-256 `c316cce2…`; the four CI secrets live on the repo. Tagging `v*` builds and publishes automatically |
| Distribution | **F-Droid** (accepted 2026-08-23) and GitHub Releases; Obtainium tracks the repo for auto-updates |
| Permissions | `INTERNET`, `ACCESS_NETWORK_STATE` (connectivity_plus), and since v1.0.7 `USE_BIOMETRIC` + `USE_FINGERPRINT` (local_auth / androidx.biometric, for the optional app lock; install-time, no prompt). No location permission at all |
| Verification bar | `flutter analyze` clean, **312 tests** green (on `main`, 2026-10-08) under both UTC and `TZ=America/Denver`, release APK builds. Release builds are minified (R8), so on-device checks should use the release APK, not a debug build |

Everything in the original spec is implemented, plus the accessibility pass, documented import
format, and the opt-in privacy work below. `docs/BACKLOG.md` is closed out apart from **#15,
remembering the export location / automatic backups** — deferred, because `file_picker` discards
the real save destination and the automatic half would need background-work permissions.
#12 (in-app PDF report) and #14 (backup reminder) shipped in v1.0.6. The 2026-10 competitor review
added #16–#24; #17, #23 step 1 and #24 are done (shipped in v1.0.7, above), the rest proposed.

## Community: first outside issues and PRs (2026-09)

Two issues and two pull requests arrived from F-Droid users in mid-September.

- **Issues [#12](https://github.com/smaegley/megrim/issues/12) and
  [#13](https://github.com/smaegley/megrim/issues/13) (istudyatuni) — FIXED and SHIPPED in
  `v1.0.3` (2026-09-19).** #13: the Calendar lost its scroll position after opening an entry (a per-build
  Drift stream plus no `PageStorageKey`). #12: backing out of an empty calendar day or "Add past
  entry" left an empty record (the row was inserted before the editor opened; Event Detail now has
  a draft mode and writes only on Save). Details in `SPEC.md` §12.
- **[PR #14](https://github.com/smaegley/megrim/pull/14) (zatteo) — MERGED 2026-09-20** (`ec4f158`).
  Moving an entry's start now shifts its end by the same delta unless the end was edited, so a
  backdated past entry needs one date pick instead of two and existing entries keep their
  duration. First round had it snapping the end to the start (collapsed real entries to zero
  duration); the author reworked it to the delta rule. Shipped in v1.0.4.
- **[Issue #15](https://github.com/smaegley/megrim/issues/15) (zatteo)** — show the 3 most recent
  distinct past-entry locations in the Recorded-location dialog, hidden once the user types.
  Assessed as ~150 lines + tests, no schema/permission change; the author sent PR #18, merged and
  shipped in v1.0.5 (below).
- **[PR #11](https://github.com/smaegley/megrim/pull/11) (nfd9001)** adds a model-written offline
  HTML report (`tools/report.html`). Review posted 2026-09-19 requesting changes: its factor
  analysis counts every day a migraine spans as a migraine-day where the app counts start days only
  (55 vs 73 on the sample export, so "computed exactly like the app" is false), and six CSS classes
  are used but never defined. Round 2 (2026-09-20): both fixed; a side-by-side against the app's
  own `computeCorrelations` then showed the **daylight** rows still differ (simplified formula vs
  the app's NOAA 90.833° zenith: 121 vs 76 days under 9.5 h on the sample export) — asked for a
  port of `sunTimes()`, code supplied (posted 2026-09-20). Round 3 (2026-09-21): ported exactly; **MERGED**
  (`65c5d8f`) after verifying all 36 factor rows match `sample-data.analytics.json` on both its own compute
  path and its new block-first path (reads the #16 block when present). Adds `tools/report.html`,
  `docs/REPORT.md` and the fixture `sample-data.with-analytics.json`. **Decision: add the app's computed analytics to the JSON
  export as an `analytics` block** so renderers stop reimplementing the math
  ([#16](https://github.com/smaegley/megrim/issues/16) — **built and MERGED 2026-09-20**, `54812ab`, Steve verified
  export → re-import and an older file's import on his Pixel; ships in v1.0.4; renderers see `docs/IMPORT.md`
  "The analytics block" and the reference `app/test/fixtures/sample-data.analytics.json`);
  the in-app PDF report followed in v1.0.6 (backlog #12).
- **Dev safety:** debug builds now install as a separate app (`org.maegley.megrim.debug`, "Megrim
  dev"). Running a branch on a phone that carried the F-Droid build used to make the Flutter tool
  uninstall it, data included.
- **[Issue #17](https://github.com/smaegley/megrim/issues/17) — BUILT and MERGED 2026-09-22** (`3d83bab`), Steve ran the
  19-step emulator script (migration from a v1 DB, Tokyo zone switch, editor, export/import) — all passed. Was: events are
  UTC and local-calendar buckets use `toLocal()` at *compute* time (correlations, by-month) but at
  *enrichment* time (stored weekday/time-of-day), so a traveller's analytics depend on where the phone is
  when Analytics runs. Plan: per-event UTC offset column, one bucketing helper used everywhere, exports
  carry real offsets. Travel as an odds-ratio factor is not feasible (no daily location baseline); an
  "away from home" descriptive share + default "Travel" trigger is the honest alternative (separate issue).
- **[Issue #15](https://github.com/smaegley/megrim/issues/15) / [PR #18](https://github.com/smaegley/megrim/pull/18)
  (zatteo) — MERGED 2026-09-29** (`f4a3fee`) after two review rounds: a location taken from the new
  "Recent" list bypassed the 2-decimal coordinate rounding (stored, never transmitted — the
  Open-Meteo client rounds independently), and the card only hid 400 ms after the last keystroke.
  Both fixed and verified.
- **Backlog #13 — MERGED 2026-09-29** (`ab29137`): the away-from-home share, plus "Travel" in the
  default triggers (schema v3). Steve ran the 18-step emulator script covering the v3 upgrade, the
  picker, the card and the export — all passed. Deliberately descriptive-only, not a suspected
  factor.
- **Release plan:** v1.0.6 = backlog #12 + #14; no schema change. **Android released 2026-10-05**
  (`release.yml` green, APK/AAB published, signature and permissions verified); **iOS build 12
  submitted to App Review 2026-10-05, APPROVED 2026-10-06.** The generated-changelog CI check ran green on its first
  real release. Note the APK grows ~22 → 23.5 MB
  (arm64) for the report's bundled fonts — quote the per-ABI figure, not the universal APK, whose
  jump is three ABIs of the same code. Previously: v1.0.5 = PR #18 + backlog #13. **Android released 2026-09-29** (`release.yml`
  green, APK/AAB published, not draft/prerelease, signature verified). **iOS 1.0.5 (build 11): submitted 2026-09-29, APPROVED and released 2026-09-30.**
  Archived from `~/megrim/app` with `--build-number=11`, uploaded via the Xcode Organizer.
  **F-Droid published 1.0.5 by 2026-10-05**, completing the release on all three channels. v1.0.4 = #14 + #16 + #11 + #17 (Steve chose to bundle #17 rather than pay a second
  App Review cycle; the migration is additive and was exercised on the emulator). #15 was still open
  with no PR, so it moves to v1.0.5. **Android released 2026-09-22** (`release.yml` green, APK/AAB published, not
  draft/prerelease). **iOS 1.0.4 (build 10): submitted 2026-09-22, APPROVED and released 2026-09-27** — archived from
  `app/` with `--build-number=10`, uploaded via the Xcode Organizer; What's New = the changelog with the
  `tools/report.html` mention trimmed for store readers.

**`v1.0.3` released 2026-09-19:** tag pushed, `release.yml` green (6m41s), APK/AAB published, not
draft/prerelease. **iOS 1.0.3 (build 9): submitted 2026-09-19, APPROVED and released 2026-09-20.** Archived with
`flutter build ipa --build-number=9`, opened via `open build/ios/archive/Runner.xcarchive`, uploaded from Xcode's
Organizer, version added in App Store Connect with the changelog as What's New. Steve exercised build 9 on
his iPhone via TestFlight the same day — looks good. The manual path was: `flutter build ipa --build-number=9` (build 8 was
1.0.2), upload via Xcode/Transporter, submit 1.0.3 in App Store Connect with the changelog as
"What's New".

## Done: F-Droid inclusion

**Merge request: [fdroiddata!43692](https://gitlab.com/fdroid/fdroiddata/-/merge_requests/43692)**
("New app: Megrim"). Reviewer: **linsui**.

- Fork: `steve518/fdroiddata`, branch `org.maegley.megrim`. GitLab username is **`steve518`**
  (`smaegley` was taken).
- **MERGED 2026-08-23** after four maintainer review rounds (linsui) and a volunteer tester pass.
  Megrim is in the F-Droid catalogue.
- **Routine releases no longer need a merge request.** The merged recipe carries
  `AutoUpdateMode: Version`, `UpdateCheckMode: Tags ^v[\d.]+$`, `VercodeOperation` (×10+1/2/3) and
  `UpdateCheckData` reading `app/pubspec.yaml`, so F-Droid's bot picks up each new `v*` tag and
  generates the per-ABI build entries itself. **Tagging is the whole job.**
- **Changelogs are generated, not hand-copied** (since 2026-10-05). Write the notes once in
  `docs/release-notes/<version>.txt` (500 characters max) and run `tools/sync_changelogs.py`; it
  reads the version from `app/pubspec.yaml` and writes the three per-ABI files F-Droid expects
  (`111/112/113.txt` for versionCode 11, per the recipe's `VercodeOperation`). CI runs it with
  `--check`, so a drifted hand-edit fails the build. Earlier releases also carry an un-suffixed
  `<code>.txt` — those match **no** F-Droid build and nothing reads them (the GitHub release
  workflow doesn't use changelogs); they're left as history and no new ones are written.
- The canonical recipe now lives in `fdroiddata`; the copy under `fdroid/` is a historical
  reference and will drift as the bot appends entries.
- **Publication lags the tag by days, in two stages.** The bot appends the build entries (pinned to
  the tagged commit) within hours; F-Droid's build server then compiles each ABI on its own
  schedule and publishes. `v1.0.4` was tagged 2026-09-22 and served by 2026-09-30. To check where a
  release is without guessing:

  ```bash
  # what the repo actually SERVES right now
  curl -s https://f-droid.org/api/v1/packages/org.maegley.megrim
  # whether the bot has picked the tag up yet (CurrentVersion + the per-ABI entries)
  curl -s "https://gitlab.com/api/v4/projects/fdroid%2Ffdroiddata/repository/files/metadata%2Forg.maegley.megrim.yml/raw?ref=master"
  # did a build run fail? (megrim in failedBuilds)
  curl -s https://f-droid.org/repo/status/build.json
  ```

- **A client showing an older version has two causes, and the F-Droid app tells you which.** A
  stale index (pull down on Latest/Updates to refresh) — or a signature mismatch, which refreshing
  can never fix. Every F-Droid build of Megrim is *built and signed by F-Droid*, so an install that
  came from the GitHub-release APK (directly or via Obtainium) carries Steve's key instead and
  F-Droid cannot update over it. The tell is **"No versions with compatible signer"** at the bottom
  of the app's page; the version shown beside the name in search results is then the *installed*
  one, not what the repo offers. **This happened to Steve's own phone** (diagnosed 2026-09-30): it
  sat at 1.0.2 while the repo served 1.0.4. The cause was the 2026-09-19 session, *before* debug
  builds got their own application id: `flutter run` uninstalled the F-Droid copy and installed the
  **debug APK** in its place under the same id (`org.maegley.megrim`, versionName 1.0.2,
  versionCode 7, signed with the debug key). He then restored his data into it, so his daily driver
  was a debug build for 11 days. The `.debug` suffix added later that day is what makes this
  impossible to repeat.
- **Recovering means export → uninstall → reinstall from one source → import.** The uninstall wipes
  the database, so the export is not optional (see the 2026-09-19 incident). Pick a lane and stay
  in it: **GitHub + Obtainium** gets each release minutes after the tag (the same APK CI signs and
  we verify), **F-Droid** lags by roughly a week. They cannot be mixed on one device.
- The GitLab PAT expired on ~2026-08-06 and was not renewed — public MR data is still readable
  unauthenticated, but posting comments needs a fresh token.

### Review rounds so far

1. Pin `commit:` to a full hash, not a tag; follow `templates/build-flutter.yml`; decide
   reproducible builds **now** → declined permanently, so F-Droid signs with their own key.
2. Set up the ABI split (per-ABI versionCodes via a gradle snippet) → done; and "why is minify
   disabled?" → which turned out to be the fix for the next item.
3. `check apk` flagged Google Play Core class references and a Play dependency-metadata signing
   block → both fixed upstream by **enabling R8 minification** (it tree-shakes Flutter's unused
   deferred-components classes) plus `dependenciesInfo { includeInApk = false }`. `checkupdates`
   wanted `AutoName`.
4. "Why does it require INTERNET permission?" → answered. Then: **"Please make this feature
   opt-in."** → built and shipped as `v1.0.1`.
5. Volunteer tester pass → one finding: the Event Detail Enrichment card showed unrounded
   daylight and pressure-change values. Fixed and shipped as `v1.0.2`.

### Deferred: pin Flutter by commit, not tag

An outside commenter (`andrewpozdnakov7`, **not** an F-Droid member — see the note below)
suggested selecting the Flutter srclib by immutable commit rather than by tag. It is a fair
point and matches F-Droid's own reasoning for requiring a full commit hash on `commit:`.

Actionable whenever the recipe is next touched: `app/.metadata` is tracked and holds
`revision: "924134a44c189315be2148659913dda1671cbe99"` (the exact 3.44.1 engine commit), so the
prebuild could read that instead of extracting `flutter-version` from `.github/workflows/release.yml`,
matching the merged `com.sidhant.watersort` recipe:

```
- git -C $$flutter$$ checkout -f $(sed -n -E "s/.*revision:\ \"(.*)\"/\1/p" .metadata)
```

**Still not done, and now lower priority:** the MR is merged and the bot maintains the recipe, so
this would need its own small follow-up MR to `fdroiddata` rather than riding along with a
release. Worth doing only if the recipe is being touched for some other reason.

### Two things to remember about the F-Droid build

- It is signed with **F-Droid's** key, so it is a separate install lineage from the GitHub APK.
  Users pick one source and stay with it; switching means uninstall/reinstall (export first).
- During the review, one commenter (`andrewpozdnakov7`) posted a templated "PASS WITH NOTES"
  static review across many new-app MRs. It was not the tester review and carried no procedural
  weight. If similar comments appear on future MRs, judge them on whether an actual build and
  device/network test was performed.

## What `v1.0.1` changed (the opt-in release)

Weather enrichment is now **opt-in, default off** — the F-Droid requirement that prompted the
release:

- A dedicated onboarding step (after home location) states exactly what would be sent (the
  entry's date and rounded ~1 km coordinates, to Open-Meteo only) with the switch **off**, plus a
  Settings toggle to change it later. Enabling it backfills weather for existing entries.
- Opted out, the app makes **no automatic network requests**. Local enrichment — season, day of
  week, daylight hours, moon phase — is pure on-device math and always runs. Moon phase needs
  only the date; daylight and season need latitude.
- Weather-dependent surfaces explain *why* they are blank rather than looking broken: the
  "Pressure change (24h)" chart subtitle, a note in the Top Suspected Factors card, and a note in
  Event Detail's enrichment card.
- **Upgrade behaviour:** existing installs have no stored consent value, so enrichment starts off
  for them until they enable it. Deliberate, and called out in the changelog.

Two related changes came out of reviewing that work:

- **Offline home-location entry.** The location field still offers the Open-Meteo place-name
  search, but typing a decimal GPS pair (`40.01, -105.27`) or a full Plus Code (`849VCWC8+R9`) is
  decoded on-device (`lib/services/location_input.dart`, `open_location_code`). Input that even
  looks manual suppresses the geocoder, so a half-typed coordinate is never sent as a query — a
  widget test enforces this with a geocoder fake that fails if it is ever called.
- **Removed `ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION`** — dead since GPS tagging was
  deferred before 0.1; no code ever requested them.

The one remaining network call is the **place-name search**, and only when the user actively
types one. Wording everywhere says "no *automatic* network requests" for exactly this reason;
please keep that precision if editing the privacy copy.

## Known gaps and deliberate choices

- **No manual TalkBack pass.** The accessibility work was verified by automated guideline tests
  (contrast, 48dp tap targets, labels) in both themes. Driving TalkBack on an emulator with a
  mouse proved unusable, so any manual screen-reader testing should happen on a real phone.
  `AnalyticsScreen` also can't be pumped to settlement in widget tests when enrichment is *on*
  (connectivity_plus has no platform-channel mock) — with enrichment off it now settles fine.
- **No in-app import mapper.** Third-party migration is served by
  [`docs/IMPORT.md`](IMPORT.md) + [`docs/megrim-export.schema.json`](megrim-export.schema.json)
  and an AI assistant or script; generic CSV import stays a v2 candidate.
- **No "skip location" option.** Onboarding still requires a home location. A true skip would
  need one offline question (hemisphere) to keep Season correct, would lose daylight hours, and
  would need enrichment to treat location-less events as complete rather than errored. Not built;
  a privacy-minded user can enter deliberately vague coordinates today.
- **Reproducible builds: declined**, permanently, per the review. F-Droid signs its own builds.
- **Encryption at rest: reviewed 2026-10-07, not planned.** The phones already encrypt app
  storage; app lock covers someone holding an unlocked phone. Reasoning in `docs/BACKLOG.md` #24.
- **`tools/report.html` no longer computes exactly like the app when it has to compute.** Since
  the onset-day and daily-pressure changes, only its block-first path (reading an export's
  `analytics` block) matches; its own fallback still counts the old way. See `docs/REPORT.md`.
- Minification is on, so a plugin-level regression would only show in a release build. Smoke-test
  file picker, share sheet, save-to-file, the external links, and Analytics online/offline before
  each release.

## Working notes

- Build environment, toolchain paths and gotchas: see the dev-environment notes (source
  `~/.megrim_env.sh` before any flutter/gradle command on the VM).
- Store screenshots are generated, not hand-taken (since 2026-10-09): `tools/screenshots.sh <target>`
  drives the app through `app/integration_test/shots.dart` on a Simulator/emulator and
  `tools/screenshots.py` sorts them (Android: `fastlane/.../phoneScreenshots/` and
  `sevenInchScreenshots/`, filename order = carousel order; iOS: `screenshots/ios/<display>/`,
  gitignored, uploaded by hand). Made-up sample data, New York decoy home. On the Mac, pushing the
  PNGs over HTTPS needed `git config http.postBuffer 524288000` + `http.version HTTP/1.1`.
- Changelogs: write `docs/release-notes/<version>.txt` and run `tools/sync_changelogs.py`, which
  generates the per-ABI files F-Droid reads (see *Done: F-Droid inclusion* above). Don't hand-write
  files under `fastlane/.../changelogs/`.
- **Release checklist (every release; written down 2026-10-30):**
  0. Translations (since 2026-12-04, `docs/TRANSLATIONS.md` D9): freeze the English text 3–5 days
     before the tag; then for each shipped language (`tools/l10n.py stats`) machine-translate and
     review what is still missing, enter it in Weblate, and wait for Weblate's PR to merge.
  1. README features and release history, the F-Droid description
     (`fastlane/.../full_description.txt`), `docs/release-notes/<version>.txt` (F-Droid's
     changelog, 500 characters at most) and `docs/release-notes/<version>.md` (the GitHub release
     description), on a docs branch for Steve to review.
  2. Retake the store screenshots if `tools/screenshots.py --stale` says so, and commit the Android
     set before the tag (F-Droid reads the tagged commit).
  3. Release commit: `pubspec.yaml` version and build, `kAppVersion` in `app/lib/legal.dart`,
     `tools/sync_changelogs.py`, and "ships in" → "shipped in" across README, STATUS, SPEC and
     BACKLOG. **Re-read the whole README** against what the app does now (the "Latest release"
     line was left at v1.0.8 through 1.0.9 and 1.0.10; also Features, languages, store status,
     links) and fix what is stale. Build a release APK locally and check its version and
     permissions.
  4. Steve tags `v<version>`; `release.yml` publishes the APK and AAB. Check the published APK
     (version, signer `c316cce2…`, permissions).
  5. **The GitHub release description** is posted by `release.yml` from
     `docs/release-notes/<version>.md` (automated 2026-10-30; v1.0.8's was pasted by hand, and
     every earlier release on GitHub is blank). The job stops before building if the tag, the
     pubspec version and the .md don't agree, and `sync_changelogs.py --check` fails CI without
     the .md. Check the description on the Releases page after the run.
  6. iOS: `flutter build ipa --build-number=<last + 1>`, upload via the Xcode Organizer, What's
     New (the notes minus Android-only lines), screenshots, review notes, submit.
  7. Update this file once each store has it; F-Droid takes about a week after the tag.
  8. **Clean up the branches** once the release is published and checked: delete every branch
     that holds nothing `main` lacks, on GitHub and on the VM, and give Steve the steps to prune
     his Mac. (Steps 3 and 8 are also printed by the release hooks, from `.claude/reminders/`.)
