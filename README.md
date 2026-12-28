<p align="center">
  <img src="app/assets/logo.png" alt="Megrim logo" width="128">
</p>

<h1 align="center">Megrim: Migraine Log</h1>

<p align="center">
  <strong>Offline Migraine Log</strong><br>
  Smart migraine tracking that stays on your device.
</p>

**Megrim** is a privacy-first, offline-first migraine diary for **Android and iOS**. It
automatically enriches each logged migraine with calendar, astronomical and (if you opt in)
weather and barometric-pressure context, computed and stored **entirely on your device**, and
turns your log into personal analytics: how often migraines happen, and which conditions tend to
come before them.

- **No accounts, no server, no telemetry.** By default the app makes no automatic network
  requests (the only exception is the place-name search you type when setting your home
  location). Weather enrichment is **opt-in**; when enabled, the only network traffic is to
  [Open-Meteo](https://open-meteo.com) to fetch weather for the approximate (~1 km rounded)
  location and date of entries you create.
- **Your data stays yours.** On-device SQLite only; full export and import (JSON and CSV). The
  import format is [documented](docs/IMPORT.md) (with a [JSON Schema](docs/megrim-export.schema.json))
  so you can bring history in from any other tracker.
- **Free and open source** (GPL-3.0-or-later), built for F-Droid.

> *"Megrim"* is an archaic English word literally meaning *migraine*.

## Why I built Megrim

I get migraines. For a long time I tracked them by hand in a spreadsheet: the date, how bad it
was, what I took, what I thought had set it off.

When I went looking for a phone app to replace the spreadsheet, none of them fit. Most wanted a
subscription, showed ads, or kept useful features behind extra fees. None of the ones I tried
were open source, and with some I could not tell what happened to my data once I typed it in. A
migraine diary is a health record, and I wanted to know exactly where mine was. Several also
looked dated and were not pleasant to use, which matters for something you open when you already
feel awful.

So I wrote the app I wanted. The first version was private, just for me. Megrim is a ground-up
rebuild of it, made to be shared: no account, no server, no ads, no subscription. Your diary is
stored only on your phone, and the code is open so anyone can check that for themselves.

It is free, and it will stay free. If you live with migraines too, I hope it helps.

— Steve

## Features

**Logging**

- **One tap to start a migraine**, one to end it; an elapsed timer, severity slider and notes
  while it's going, and **Discard** for an accidental tap. Or long-press the app icon and choose
  **Log migraine**.
- **No migraine today**: one tap on the Log tab records a clear day, with optional sleep, stress,
  triggers and foods. Clear days are what let Analytics compare migraine days with ordinary ones.
- Full entry details: start and end (in the time zone you logged in), severity, whether there
  was a headache at all (for aura-only or vestibular attacks), symptoms, how much it affected
  your day, head location, aura, medications with dose and whether each helped, non-drug relief
  you tried (dark room, cold pack…), suspected triggers (including "Travel"), sleep, stress,
  notable foods, notes, and the recorded location (your home, a recent place, a search, GPS
  coordinates or a Plus Code; never read from the device's GPS).
- **Add past entries** from History, including migraines that ran over several days.
- **Medications**: give each acute medication a class (triptan, simple pain reliever…, asked once
  and skippable), and record preventive medications with the dates you started and stopped them.
- Editable lists of triggers, symptoms, relief methods, head locations and medications.

**Reminders** (optional, off until you turn them on)

- A **daily reminder** at a time you choose, asking how today was, with **No migraine today** and
  **Log** buttons. It skips a day you've already logged.
- On Android, a **Migraine in progress** notification with a running clock and an **End** button,
  so a migraine timer isn't left running by mistake.
- Neither shows on a secure lock screen.

**History**

- A list view and a weekday-aligned **calendar**, coloured by severity; multi-day migraines show
  on every day they cover, and clear days carry a tick. Tap a day to open its entry, or tap an
  empty past day to mark it clear or log a migraine on it.

**Analytics** (all computed on the device; see [`docs/METHODS.md`](docs/METHODS.md))

- **Days since your last migraine**, coloured against your usual gap, and a summary (entries,
  years tracked, average severity, duration, interval, migraines per year).
- **Migraine days per month**: the last 30 days, the average over the last 3 complete months, and
  a bar for every month since your first entry, the measure neurologists use to judge frequency
  and treatment.
- **Top Suspected Factors**: odds ratios for day of week, month, season, moon phase, daylight
  hours and (with weather on) pressure change, with the caveats spelled out.
- **Days tracked** and **Migraine days vs clear days**: once you check in on clear days, how much
  of your time is recorded, and odds ratios for your sleep, stress, triggers and foods on the
  days migraines started against clear days.
- **Medications**: days with acute medication each month, by class, with a calm notice when the
  last three complete months each reached the level the headache classification (ICHD-3)
  associates with medication-overuse headache; preventives marked on the monthly chart; and **What helped**, from your own "helped" answers.
- Symptoms, how migraines affected your day, and attacks without headache.
- Descriptive charts by year, weekday, season, time of day, daylight, pressure change and moon
  phase; the most-tagged triggers; and an **Away from home** share.

**Reports, export and backup**

- **Export report (PDF)**: a printable summary for a clinician, built on the device, with
  medication days, preventives, symptoms, impact, the clear-day comparison and a **calendar page**
  of the last 12 months shaded by severity (readable in black and white).
- Export to JSON (a full backup, including the computed analytics) or CSV; import JSON (merge or replace). Your phone's own backup (Google on Android, iCloud or a computer on iPhone) includes the diary too.
- An optional **backup reminder** that shows when you last exported and can warn you after an
  interval you choose.

**Privacy and accessibility**

- Optional **app lock** (Settings › Privacy) with your phone's own fingerprint, face or PIN, so
  there's no separate Megrim PIN to forget; it locks again after a time you choose. **Hide in
  recent apps** blanks Megrim in the app switcher (on Android it also blocks screenshots).
- Reminders and notifications are opt-in, and kept off the lock screen.
- Light and dark themes following the phone; tap targets, contrast and screen-reader labels
  checked by automated tests in both themes.

## Status

**Latest release: [`v1.0.12`](https://github.com/smaegley/megrim/releases/tag/v1.0.12)**
(2026-12-28). App id `org.maegley.megrim`.

- **F-Droid:** in the catalogue since 2026-08-23
  ([!43692](https://gitlab.com/fdroid/fdroiddata/-/merge_requests/43692)); new `v*` tags are
  picked up automatically.
- **Apple App Store:** live since 2026-09 as
  [Megrim: Migraine Diary](https://apps.apple.com/us/app/megrim-migraine-diary/id6808385548)
  (US only until 1.0.9; 175 countries and regions since 2026-11-12, all but China mainland).
- **GitHub releases:** signed APKs on the [Releases page](https://github.com/smaegley/megrim/releases).

For a resume-here snapshot of the project (what is shipped, in flight, and known gaps), see
[`docs/STATUS.md`](docs/STATUS.md). The product definition is [`docs/SPEC.md`](docs/SPEC.md), and
planned and proposed work is in [`docs/BACKLOG.md`](docs/BACKLOG.md).

## Release history

Newest first. Full notes for each release are on the
[Releases page](https://github.com/smaegley/megrim/releases).

- **`v1.0.12`** (2026-12-28):
  - **French and German:** the app, its notifications and the PDF report follow your phone's
    language, thanks to volunteer translators and a native French reviewer on
    [Hosted Weblate](https://hosted.weblate.org/projects/megrim/).
  - The app-icon shortcut and, on iPhone, the Face ID question are translated in every language.
  - PDF report: wider table columns, so headers and long words no longer break mid-word.
- **`v1.0.11`** (2026-12-12):
  - **Ukrainian:** the app, its notifications and the PDF report follow your phone's language,
    thanks to a volunteer translator on
    [Hosted Weblate](https://hosted.weblate.org/projects/megrim/).
  - Polish: the gepant example reads "rimegepant".
- **`v1.0.10`** (2026-12-05):
  - **Czech and Polish:** the app, its notifications and the PDF report follow your phone's
    language, thanks to volunteer translators on
    [Hosted Weblate](https://hosted.weblate.org/projects/megrim/).
  - **A calendar page in the PDF report:** the last 12 months, each day shaded by its most severe
    migraine, readable in black and white (issue #23).
  - Sleep hours are shown with your region's decimal separator when editing.
- **`v1.0.9`** (2026-11-10):
  - **Dates and times follow your phone's region** and its 12/24-hour setting, in the app and the
    PDF report; the History calendar starts on Monday where that's the custom.
  - **Ready for translation:** all text comes from one message file, translated by volunteers on
    [Hosted Weblate](https://hosted.weblate.org/projects/megrim/). Still English until a language
    is complete.
  - Sleep hours accept a decimal comma ("7,5"). The Donate link is gone from the iOS app (App
    Store rules outside the US).
- **`v1.0.8`** (2026-10-30):
  - **"No migraine today" check-ins**, from the Log tab, the calendar or the daily reminder.
    They make **Days tracked** and **Migraine days vs clear days** possible, the latter comparing
    your sleep, stress, triggers and foods on migraine days against clear days.
  - An optional **daily reminder**, and on Android an optional **Migraine in progress**
    notification with an End button. On Android this adds `POST_NOTIFICATIONS` (asked for only
    when you turn one on), `VIBRATE` and `RECEIVE_BOOT_COMPLETED` (to keep the reminder after a restart).
  - **Symptoms**, **impact** (how much the migraine affected your day) and **attacks without
    headache** (aura-only or vestibular).
  - **Medication classes** with a monthly medication-days count and an overuse notice,
    **preventive medications** with start and stop dates, **relief tried**, and **What helped**.
  - All of it in the PDF report, the JSON export and import. The database upgrades in place;
    nothing you've logged changes.
- **`v1.0.7`** (2026-10-08): **app lock** with the phone's own fingerprint, face or PIN, and
  **Hide in recent apps** (on Android this adds the `USE_BIOMETRIC` and `USE_FINGERPRINT`
  permissions, granted at install with no prompt and unused unless app lock is on); **migraine
  days per month** on Analytics and in the PDF report; a **"Log migraine"** shortcut on the app
  icon; **Android backup now includes the diary** (before, Android 12 and later backed up
  Megrim's settings but not its database); and **more accurate Suspected Factors**: each
  migraine counts once, on the day it started, the days in the middle of a multi-day migraine
  are left out of the comparison, and pressure is measured the same way on migraine days and
  other days, so odds ratios will change (pressure ones most). See
  [`docs/METHODS.md`](docs/METHODS.md).
- **`v1.0.6`** (2026-10-05): an in-app **printable report** (Settings › Export report (PDF)),
  built entirely on the device, and an optional **backup reminder** that shows when you last
  exported and warns you after an interval you choose.
- **`v1.0.5`** (2026-09-29): travel made visible. The Recorded-location picker offers your last
  three locations ([#15](https://github.com/smaegley/megrim/issues/15) /
  [#18](https://github.com/smaegley/megrim/pull/18), zatteo); Analytics gains an **Away from
  home** share (entries recorded more than 100 km from home, and where); "Travel" joins the
  default triggers.
- **`v1.0.4`** (2026-09-22), the first release with community contributions: entries remember the
  time zone they were logged in, so travelling no longer shifts them to another day
  ([#17](https://github.com/smaegley/megrim/issues/17)); editing a start time moves the end with
  it ([#14](https://github.com/smaegley/megrim/pull/14), zatteo); JSON exports carry the app's
  computed analytics ([#16](https://github.com/smaegley/megrim/issues/16)); and an offline report
  page, [`tools/report.html`](tools/report.html), turns an export into a printable summary
  ([#11](https://github.com/smaegley/megrim/pull/11), nfd9001; see [`docs/REPORT.md`](docs/REPORT.md)).
- **`v1.0.3`** (2026-09-19): fixes. The History calendar keeps your place after opening an entry
  or switching views ([#13](https://github.com/smaegley/megrim/issues/13)); backing out of a new
  past entry no longer leaves an empty entry behind
  ([#12](https://github.com/smaegley/megrim/issues/12)); returning from a Manage list no longer
  discards unsaved edits. Debug builds became a separate "Megrim dev" app.
- **`v1.0.2`** (2026-08-27): the Enrichment values on an entry are rounded ("14.8 h",
  "-6.2 hPa") instead of showing raw floating-point numbers, as reported by an F-Droid reviewer.
- **`v1.0.1`** (2026-08-04): **weather enrichment became opt-in** (off by default, from the
  F-Droid inclusion review); weather-dependent charts say why they're blank when it's off;
  **offline home-location entry** (GPS coordinates or a Plus Code, nothing sent online); and the
  unused location permissions were removed. *Upgrading users: turn on Settings › Weather
  enrichment to resume weather lookups and backfill past entries.*
- **`v1.0.0`** (2026-07-23) capped the 0.x series (one-tap logging, offline enrichment, on-device
  analytics with suspected-factor correlations, light/dark theme, medications, tap-to-edit History
  calendar, JSON/CSV export) with an **accessibility pass** and a **fully documented import
  format**.

## Installing

### iPhone (iOS 16+)

**[Megrim: Migraine Diary on the App Store](https://apps.apple.com/us/app/megrim-migraine-diary/id6808385548)**,
available in 175 countries and regions (all but China mainland). Same app, same on-device-only data model as the
Android builds.

### Android

Megrim for Android is distributed outside Google Play, in keeping with its privacy-first, FOSS
goals. Pick whichever suits you:

- **F-Droid.** Megrim is in the [F-Droid](https://f-droid.org) catalogue and updates through the
  F-Droid client.
- **Obtainium (auto-updates from GitHub).** [Obtainium](https://github.com/ImranR98/Obtainium)
  installs and **auto-updates** apps straight from their GitHub releases. Add
  `https://github.com/smaegley/megrim` as an app in Obtainium.
- **Direct APK.** Download the signed `app-release.apk` from the
  [Releases page](https://github.com/smaegley/megrim/releases) and install it. You may need to
  allow installing from your browser or file manager.

The F-Droid build is signed with F-Droid's key, and the GitHub/Obtainium APK with the
maintainer's, so Android treats them as different signers: **install from one source and stick
with it** (switching means exporting, uninstalling, reinstalling and importing). There is no
Google Play listing.

## Repository layout

```
app/       Flutter application (single codebase: Android and iOS)
docs/      STATUS.md (start here), SPEC.md, BACKLOG.md, METHODS.md, PRIVACY.md, IMPORT.md,
           REPORT.md, APP_STORE.md, release-notes/
tools/     offline export→report page (report.html), sample-data, test-dataset, icon and
           changelog scripts, and a converter from another tracker's export
fastlane/  store listing metadata (F-Droid reads it; per-version changelogs are generated)
fdroid/    F-Droid build recipe and submission notes
.github/   CI workflow, funding
```

## Building

Requires the Flutter SDK (3.44+). For Android, the Android SDK (API 36) and JDK 17; for iOS, a
Mac with Xcode.

```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # only after schema changes; the Drift code is committed
flutter analyze
flutter test
flutter build apk --release        # Android
flutter build ios --release        # iOS (on a Mac)
```

Debug builds (`flutter run`, `flutter build apk --debug`) use the application id
`org.maegley.megrim.debug` and the launcher name **Megrim dev**, so on Android they install
beside the store or F-Droid app with their own data instead of replacing it.

Store screenshots are generated: `tools/screenshots.sh <target>` (e.g. `iphone-69`, `ipad-13`,
`android-phone`) runs the app on a Simulator or emulator with made-up sample data, captures the
shot list in `app/integration_test/shots.dart`, checks each image's size and files it for the
store. `tools/screenshots.py --list` shows the targets.

Release notes are written once per version in `docs/release-notes/`: `<version>.txt` (500
characters at most) is F-Droid's changelog, and `tools/sync_changelogs.py` generates F-Droid's
per-ABI changelog files from it; `<version>.md` is the GitHub release description, which
`release.yml` posts when the version is tagged. CI checks both exist and are in step.

## Privacy

See [`docs/PRIVACY.md`](docs/PRIVACY.md). Short version: all data stays on your device; we
operate no servers and collect nothing. The Android app's permissions are `INTERNET` (weather and
place search, only when you use them), the network-state check used to detect being offline,
`USE_BIOMETRIC` / `USE_FINGERPRINT` for the optional app lock, and, since v1.0.8,
`POST_NOTIFICATIONS` / `VIBRATE` / `RECEIVE_BOOT_COMPLETED` for the optional reminder and
Migraine in progress notification (the notification permission is asked for only when you turn
one on). There is no location permission.

## How the analytics work

See [`docs/METHODS.md`](docs/METHODS.md) for a plain-language explanation of every number on the
Analytics tab: what an odds ratio means here, exactly how Top Suspected Factors is computed (a
2×2 table per factor with a Haldane–Anscombe correction, counting the day each migraine started),
how migraine days per month are counted, how clear days are compared with migraine days, how
medication days and the overuse notice are counted, which thresholds decide what is shown, and
the limits of what the analysis can tell you.

## Medical disclaimer

Megrim is a personal diary and is **not a medical device**. It does not diagnose, treat, cure, or
prevent any condition. "Suspected factors" are statistical associations in *your own log*;
association is not causation. Always consult a qualified healthcare professional about your
migraines and before making any treatment decisions.

## Contributing

This is a hobby project with no SLA; see [`CONTRIBUTING.md`](CONTRIBUTING.md).

### Help translate

Megrim is translated by volunteers on [Hosted Weblate](https://hosted.weblate.org/projects/megrim/),
in the browser, with no Git or Flutter needed. Start with the
[translator guide](docs/TRANSLATING.md). The app is in **English, Czech,
French, German, Polish and Ukrainian**; another language is added once it is complete and has been checked
against the English text and on every screen.

## License

[GPL-3.0-or-later](LICENSE). Weather data by [Open-Meteo.com](https://open-meteo.com) (CC-BY 4.0).
