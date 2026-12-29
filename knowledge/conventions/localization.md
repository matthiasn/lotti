---
type: Convention
title: Localization
description: "Every user-visible string comes from an ARB catalog, in an informal register, with Romanian as the deliberate exception."
resource: ../../lib/l10n
tags: [convention, l10n, arb, translation]
status: stable
generated: { by: claude-code/opus-5, at: 2026-12-29T20:48:00Z }
stale_after: 2027-01-18
sources:
  - id: l10n
    resource: ../../lib/l10n
    title: ARB catalogs and generated localizations
    last_modified: 2026-07-26
  - id: config
    resource: ../../l10n.yaml
    title: Localization generation config
    last_modified: 2025-08-16
  - id: parity-check
    resource: ../../tool/ci/check_arb_parity.dart
    title: CI check that every catalog holds every key
    last_modified: 2026-10-03
  - id: change-summary
    resource: ../../lib/features/agents/ui/localized_change_summary.dart
    title: Render-time proposal summaries
    last_modified: 2026-11-18
  - id: device-datetime
    resource: ../../lib/utils/device_datetime.dart
    title: Dates and times in the host's own format
    last_modified: 2026-12-29
---

# The rule

**All user-visible label text MUST be localized** through the ARB files in
`lib/l10n/`. Never hardcode a string a user will see.

There are **twelve** catalogs: `app_en.arb` (primary) plus `cs`, `da`, `de`,
`en_GB`, `es`, `fr`, `it`, `nl`, `pt`, `ro`, `sv` — matching
`AppLocalizations.supportedLocales`.

**A new label goes into every one of them.** All twelve are shipped locales, so a
label added to a subset is a visible English island for the users of the rest.
Translate as you add; do not leave the gap for someone else to find later.

`app_en_GB.arb` is the one exception, and only in one direction: it gets an entry
when the spelling differs from US English, and nothing when it does not.

**CI enforces it.** `flutter gen-l10n` does not fail on an untranslated key: it
falls back to English and lists the key in the gitignored
`missing_translations.txt`, which nobody reads — five catalogs once fell 121 keys
behind that way. `tool/ci/check_arb_parity.dart` runs in the analyze workflow and
fails when a full catalog lacks a key of `app_en.arb`, or when any catalog holds a
key `app_en.arb` no longer has (a renamed or removed message that is never shown).
A regional catalog such as `app_en_GB.arb` may be partial, because it inherits
from its base language. Run it locally with `dart run tool/ci/check_arb_parity.dart`.

Access is through `context.messages.labelName`.

After adding labels, run `make l10n` to regenerate and `make sort_arb_files` to
keep the catalogs consistently sorted. **Never edit the generated
`app_localizations_*.dart` files** — edit the ARB source and regenerate.

# It applies to the corners too

The rule includes debug and QA-only actions. It matters most in
*Settings → Advanced → Maintenance*, whose onboarding preview and animation
gallery rows are **real app UI** and would otherwise be an English island inside
another locale. See [settings](../features/settings.md).

# Text generated with no locale: rebuild it, do not translate it

Some strings are produced where there is **no `BuildContext` and no locale** —
an agent wake runs headless — and are then **persisted into a synced entity**.
`ChangeItem.humanSummary` is the case to reason from: written in English during
a wake, replicated to every device, and read back months later.

Such a string **cannot be localized in place**. Translating it at write time
picks the *author's* language for every future reader, and rewriting it later
would mean rewriting history on every peer. It is also load-bearing beyond
display — `ChangeItem.displayDuplicateKey` and the retraction matcher hash it —
so its value has to stay stable regardless of who is looking.

The rule is therefore: **persist the structured facts, and compose the sentence
at render time.**

![Text generated with no locale: rebuild it, do not translate it](diagrams/localization-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Rebuild"]}
  Wake["headless wake<br/>(no locale)"] --> Persist["ChangeItem<br/>toolName + args + humanSummary"]
  Persist --> Sync[["synced to every device"]]
  Sync --> Row["proposal row"]
  Row --> Rebuild{"localizedChangeSummary<br/>(messages, toolName, args)"}
  Rebuild -->|"shape known"| Localized["sentence from the ARB catalog"]
  Rebuild -->|"null"| Fallback["persisted humanSummary<br/>(English, kind prefix stripped)"]
```

</details>

`localized_change_summary.dart` is the reference implementation. Three
properties of it are contract rather than detail:

- **It returns `null`, not a guess.** A tool it has no shape for — an older
  client's, or one added after this build — falls back to the persisted string.
  Showing stale English beats showing a rebuilt half-sentence or nothing. The
  same applies to a non-numeric estimate: the estimate sentence is an ICU
  plural, and no language can conjugate "minutes" around a non-number.
- **Prefix-stripping differs per path.** The proposal row strips a leading bare
  kind label from the *fallback*, because the headless generator duplicated it
  ("Estimate: 1h 30m" under an *Estimate* chip). A *rebuilt* sentence is
  stripped only when the label is followed by a colon (`Add: "Buy milk"` under
  an *Add* prefix — the checklist sentences are authored as `Verb: object` for
  surfaces without a chip). A sentence that merely opens with the label word —
  German's "Status auf … setzen" — keeps it, because stripping the bare word
  would leave a fragment.
- **A value the user supplied is data, not copy — but wire vocabulary is
  vocabulary.** Titles and free text pass through untranslated; only the frame
  around them comes from the catalog. Values with an enumerable wire vocabulary
  (task status, task priority `P0`–`P3`, project status and its aliases) render
  through the same localized labels the rest of the UI uses, normalized exactly
  as their apply-path handlers normalize them — so a proposal can never display
  a different value than accepting it would set. Outside the vocabulary the raw
  value passes through verbatim.
- **A time entry names its day, in the reader's date format.** `startTime` and
  `endTime` are local wall-clock timestamps and the day is part of the
  proposal — sessions backfilled for different days at the same hours would
  otherwise read identically. `time_entry_labels.dart` writes each end with
  `DateFormat` in the catalog's locale (`Wed, Jul 8, 09:00`, `Mi., 8. Juli,
  09:00`), joined by the locale's own CLDR date-time pattern; the year appears
  only when it is not the current one. A same-day end is the time alone
  (`09:00–12:30`); an end on another day names it and takes the spaced-dash
  template (`agentSummaryTimeRangeAcrossDays`). The day's own spaces are
  no-break, so a narrow row never wraps inside it.
- **A relation to a task that does not exist yet is its own sentence.** The
  create-follow-up clause cannot reuse the `linkSummary*` `{target}` templates
  with a pronoun: that slot is a direct object in some templates and a
  prepositional object in others, and case languages decline the two
  differently (Romanian needs the clitic `o`, German dative `ihr` after
  `von`). The `linkSummaryNewTask*` keys are whole sentences per catalog with
  "the new task" declined in place.

**What is not in `args` cannot be rebuilt.** A checklist title or label name
resolved from the database during the wake lives only in the persisted summary,
so those rows still fall back. Widening `args` would change
`ChangeItem.fingerprint` and therefore cross-wake dedup — not a display change.

# Register: informal

The app addresses users **informally**:

| Language | Uses | Not |
|----------|------|-----|
| German | du / deine | Sie / Ihre |
| French | tu / tes | vous / vos |
| Spanish | tú / tus | usted / sus |
| Italian | tu / tuo | Lei / Suo |
| Portuguese (European) | tu / teu | você / o senhor |
| Dutch | je / jij | u / uw |
| Danish | du / dig | De / Dem |
| Swedish | du / din | ni / er |
| Czech | ty / tvůj | vy / váš |

**Romanian is the deliberate exception** — it uses the formal `dvs.` register
consistently.

# Where dates and numbers are localized instead

Persisted values stay **locale-neutral**: a due date is a `DateTime`, a status is
an enum. Localization happens at the presentation boundary — for example
`DateFormat.yMMMd` in the active locale for a due-date chip, and localized status
labels resolved when an event renders.

**A timestamp follows the host's region, not the app's language.** Flutter's
locale is the preferred *language* on macOS and iOS and ignores `LC_TIME` on
Linux, so it cannot answer for a Mac in English with the Region set to Germany.
`DeviceFormatsScope` (`lib/utils/device_datetime.dart`, mounted once in the root
app's builder) therefore reads the host's own patterns and hands them to
`deviceDateLabel`, `deviceClockLabel`, `deviceTimestampLabel` and
`deviceLongTimestampLabel`. Use those for any numeric date or clock:

| Host | Where the patterns come from |
|------|------------------------------|
| macOS, iOS | `DateFormatter` over the `com.matthiasn.lotti/device_region` channel: Region, date format and 24-hour setting applied |
| Android | `getBestDateTimePattern` over the same channel, with `is24HourFormat` |
| Linux | `intl`, for the locale in `LC_ALL`, `LC_TIME` or `LANG`; the clock from the desktop's setting |
| anything else, or no answer yet | `intl`, for Flutter's locale |

The scope asks again when the app resumes and when Flutter reports a changed
locale or 24-hour setting. Two things differ from the host on purpose: a year
is always written whole, and a timezone is written as its offset (`GMT+1`),
because `intl` knows no timezone names.

That split is what lets a language change update every surface immediately
without migrating a single record. See [events](../features/events.md).
