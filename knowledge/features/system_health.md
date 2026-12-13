---
type: Feature Module
title: System health
description: How the on-demand log report is built — which daily files are read, what the redactor strips, how the digest is bucketed and budgeted, and how the model's three findings are obtained.
resource: ../../lib/features/system_health
tags: [system-health, logging, diagnostics, redaction, slow-queries, settings]
status: draft
generated: { by: codex/gpt-6, at: 2026-12-12T19:54:38Z }
stale_after: 2027-03-08
sources:
  - id: analyzer
    resource: ../../lib/features/system_health/service/system_health_analyzer.dart
    title: SystemHealthAnalyzer
    last_modified: 2026-09-12
  - id: reader
    resource: ../../lib/features/system_health/service/log_file_reader.dart
    title: LogFileReader
    last_modified: 2026-09-12
  - id: redactor
    resource: ../../lib/features/system_health/service/log_redactor.dart
    title: LogRedactor
    last_modified: 2026-09-12
  - id: digest
    resource: ../../lib/features/system_health/service/log_digest_builder.dart
    title: LogDigestBuilder
    last_modified: 2026-09-12
  - id: report
    resource: ../../lib/features/system_health/service/system_health_report_builder.dart
    title: SystemHealthReportBuilder
    last_modified: 2026-09-12
  - id: store
    resource: ../../lib/features/system_health/service/system_health_report_store.dart
    title: SystemHealthReportStore
    last_modified: 2026-12-12
  - id: controller
    resource: ../../lib/features/system_health/state/system_health_controller.dart
    title: SystemHealthController and providers
    last_modified: 2026-12-12
  - id: page
    resource: ../../lib/features/system_health/ui/system_health_page.dart
    title: SystemHealthPage / SystemHealthBody
    last_modified: 2026-09-12
  - id: logging
    resource: ../architecture/logging-and-diagnostics.md
    title: Logging and diagnostics
    last_modified: 2026-09-12
---

# One pipeline, no UI in it

![One pipeline, no UI in it](diagrams/system_health-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Digest"]}
  Page["SystemHealthBody"] --> Ctrl["SystemHealthController.run()"]
  Ctrl -->|"flags → domains, slow queries<br/>default profile → model"| Req["SystemHealthRequest"]
  Req --> Analyzer["SystemHealthAnalyzer.analyze()"]
  Analyzer --> Reader["LogFileReader<br/>daily files → records"]
  Reader --> Digest["LogDigestBuilder<br/>redact → bucket"]
  Digest --> Model{"model chosen?"}
  Model -->|yes| Findings["findingsWriter<br/>digest → top three"]
  Model -->|no| Render
  Findings --> Render["SystemHealthReportBuilder<br/>summary + digest"]
  Render --> Report["SystemHealthReport"]
  Report --> Page
```

</details>

`SystemHealthAnalyzer` takes a request and returns a report; it knows nothing
about widgets, Riverpod or `getIt`. The controller is the only place the
device's state is gathered — logging flags from `JournalDb`, the default
profile from `AiConfigRepository`, the model catalog — and it hands the
analyzer a plain `SystemHealthRequest`. A scheduled check later can build the
same request from the same flags and call the same method.

The model call is a function type, `SystemHealthFindingsWriter`, not a class
the analyzer constructs. Production wires `SystemHealthFindingsInference.write`
(one `CloudInferenceRepository.generate` call, captured for usage attribution
when `AiInteractionCapture` is registered); tests pass a stub.

# Which files are read

The writers decide the naming, and the reader follows it — see
[logging and diagnostics](../architecture/logging-and-diagnostics.md) for why
each file exists:

| Selected | File per day | Line shape | Contributes |
|----------|--------------|------------|-------------|
| a domain other than `sync` | `<wireName>-<yyyy-MM-dd>.log` | `<iso> [LEVEL] <subDomain>?: <message>` | info counts, warnings, and the app-code frames of errors |
| the `sync` domain | `sync-<yyyy-MM-dd>.log` | `<iso> [LEVEL] sync <subDomain>?: <message>` | the same |
| any domain | `error-safe-<yyyy-MM-dd>.log` | `<iso> [ERROR] <domain> <subDomain>?: <message> (errorType=<Type>)` | **the text of every error record** |
| slow queries (the `log_slow_queries` flag) | `slow_queries-<date>.log` and `super_slow_queries-<date>.log` | `<iso> [<db>] <op> <ms>ms args=<n> <sql>` | slow-query records |

**Error text is never taken from a per-domain file.** Those files hold the
full exception string of every error, which the logging contract allows to be
anything — a task title inside a `FormatException`, model output inside a
parse failure — and no finite redactor can promise to strip arbitrary prose.
`error-safe-*.log` exists for exactly this reason: message plus error *type*,
never the raw error. So an error record's text is the safe line, and the
per-domain entry written by the same `DomainLogger._writeError` call only
lends it its `package:lotti/` stack frames, matched by domain, sub-domain and
a timestamp within one second (`LogFileReader.frameMatchWindow`). Errors
logged straight through `LoggingService.captureException`, which never
reaches the safe log, are therefore not in the report — a deterministic
boundary rather than a best-effort scrub.

Days come from `SystemHealthRange.days`, which steps by calendar day rather
than by 24 hours so a daylight-saving switch neither loses an hour nor reads a
file twice; every line is then checked against the exact window, because a
daily file holds the whole day. A line that does not open with a timestamp —
a stack frame, a diagnostics dump, `PLAN:` / `STACK:` / `TIMING:` rows —
belongs to the entry above it. `INFO` lines are counted per domain and
dropped. Missing files are simply absent from the count; a malformed line is
skipped, never fatal.

**Domains are the logging flags.** The page embeds `LoggingSettingsBody`
unchanged, and `run()` reads the same `log_<domain>` config flags, so the set
that is logged and the set that is analysed cannot drift apart. The global
`enable_logging` flag is deliberately *not* consulted: old files are still
worth reading when logging has since been switched off.

# Redaction runs before anything else

`LogRedactor.redact` is applied inside the digest builder to every message,
statement and stack frame *before* grouping, so the digest never contains a raw
line — and therefore neither the page, the model prompt nor the clipboard does.

| Pattern | Becomes |
|---------|---------|
| email address | `[email]` |
| UUID | `[id:abcdef]` — the first six characters, the same form `DomainLogger.sanitizeId` writes |
| Matrix user / room / event id | `[matrix-id]` |
| `api_key=`, `token:`, `password=`, `Authorization: Bearer …` and similar | key kept, value `[redacted]` |
| opaque run of 40+ mixed letters and digits | `[token]` |
| `/Users/<name>`, `/home/<name>`, `C:\Users\<name>` | user segment `[user]` |
| IPv4 and IPv6 address (colon runs that carry a hex letter or `::`, so clock times survive) | `[ip]` |
| international phone number (`+` prefixed only) | `[phone]` |
| URL user-info and query string | `[credentials]@`, `?[query]` |

Phone matching requires the `+` prefix on purpose: a bare digit run is
indistinguishable from the counters, durations and timestamps that make a log
line useful. Log messages are telemetry by contract (the
`DomainLogger` rule), so free text is not scrubbed — the report states exactly
what was, so a reader knows what to expect. The report body itself is
deliberately English: it is an export for developers and coding assistants,
like the log lines it summarises, while everything on the page around it comes
from the ARB catalogs.

# What the digest keeps

- **Issues**: error and warning records grouped by domain, level and a
  *signature* — the redacted message with ids, ISO timestamps and numbers
  replaced, cut at 200 characters. Each bucket keeps its count, first and last
  seen, the first redacted sample and up to six `package:lotti/` stack frames
  from that sample. Errors sort before warnings, then by count.
- **Slow queries**: grouped by database file *and* a normalised statement
  (quoted literals and numbers to `?` first, so any value list of two or more,
  `IN (?, ?, ?)` or `IN (1, 'a')`, becomes `(?...)`; whitespace collapsed),
  with count, p50 / p95 / max / total elapsed, distinct `EXPLAIN QUERY PLAN`
  shapes and distinct caller frames. The database is part of the
  key because a `BEGIN` on the agent database and one on the sync database
  queue behind different writer locks. The caller frame is the first app frame
  below the transaction wrappers (`runInTransaction`, `withVcScope`,
  `_markInTransaction`); the wrapper itself is every `BEGIN`'s first frame and
  names nothing. A query above the super-slow cutoff is written to *both*
  files, so statistics come from the slow file's series and the super-slow
  file only contributes plans, frames and `superSlowCount`; a statement seen
  only in the super-slow file falls back to that series.
- **Concurrency at start**: the interceptor's `TIMING:` row carries
  `inFlightAtStart` (the statement itself included, so one is subtracted) and
  its `TRANSACTION:` row the transactions open when the statement started.
  Each bucket that carries the rows reports p50 and max of both, taken from
  the slow file's entry only — the super-slow copy repeats the same rows.
  Elapsed time is measured from the moment drift accepts a request, so a
  statement that waited reports the wait as its own cost; whether these
  counters *are* that wait depends on the statement. For `transaction.open`
  they are: drift holds the writer lock for a transaction's whole lifetime,
  so the open transactions are what the `BEGIN` queued behind, and the row
  separates "one transaction held for seconds" from "dozens opened at once".
  A select served by the read pool overlaps a transaction without waiting for
  it, so for reads the row describes concurrency, not a queue.
- **Domain counts** by level, and **error bursts**: minutes with at least ten
  errors and at least three times the lower median of error-carrying minutes.
- Bucket caps (25 issues, 15 statements) set `truncated`, which the rendering
  shows as `+` on the totals.

# Size budget

The rendered digest is both the model prompt and the collapsed evidence
section, so `SystemHealthReportBuilder.renderDigest` halves the number of
issue and query buckets it shows until the text fits `maxDigestChars` (24 000)
or only three of each remain, and says how many were left out. Inline
fragments are single-line, back-tick-safe and cut at 400 characters.

# The report and its fallbacks

`renderReport` returns three strings: the summary (header with window,
domains, counts and the redaction note, then the findings section), the digest,
and the full report — summary plus digest inside a `<details>` block. The page
shows the summary and toggles the digest; the clipboard always gets the full
text.

![The report and its fallbacks](diagrams/system_health-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["model"]}
  [*] --> noModel: request.model == null
  [*] --> nothingToAnalyse: no issues and no slow queries
  [*] --> model: writer returned text
  [*] --> inferenceFailed: writer threw or returned blank
  model --> [*]
  noModel --> [*]
  inferenceFailed --> [*]
  nothingToAnalyse --> [*]
```

</details>

Every outcome still renders the digest. A failed model call is described in
the report with the *redacted* error text, and the run itself is not a failure
— only a problem before analysis (reading flags, an unexpected exception)
lands in `SystemHealthState.failure` and surfaces as a toast.

# Saved reports

The store publishes each report beside the logs in
`<documents>/logs/system_health/system-health-<yyyy-MM-dd-HHmmss>[-sequence].md`.
An exclusive temporary file reserves a name. Writers skip occupied names,
flush the body and rename the file into view. Readers ignore staging files.
The original unsuffixed name sorts behind numbered reports from the same
second. `loadLatest` stops after reading the first usable document in descending
order. `SystemHealthReportDocument.fromMarkdown` splits the summary and digest
at the last `<details>` marker because findings can include their own
collapsed sections. A save failure leaves the report available without a path.

The page therefore renders a `SystemHealthReportDocument`, never the report
itself: a fresh run's document comes from `SystemHealthReport.toDocument`, and
the ones restored from disk have no request or digest objects behind them.
`SystemHealthState.report` is set only by a run in this session.

The document also carries the analysed window. A fresh one takes it from the
request; a restored one reads it back from the `- Window: a → b` header line
the builder wrote, minute precision, which is what the "Analyzed a → b ·
Generated t" caption under the report and the subtitle of each row in
*Previous reports* show. `SystemHealthReportStore.list` returns every saved
report newest first (an unreadable file is skipped, not fatal);
`SystemHealthState.savedReports` holds that list, refreshed after every run,
and `showSaved` swaps the shown document without touching the last run's
report. Only a newer successful listing supersedes an earlier one.
An initial listing that finishes after a failed refresh can still populate
history without displacing the current report. Errors listing history are redacted and logged separately
so the last good history and a successful analysis remain visible.

# The controller

`SystemHealthController` is a kept-alive `Notifier` so a report survives
leaving the page; its `build` also kicks off listing the saved reports and
showing the newest, which a run finishing first overrides. It holds the preset (custom seeds the last seven whole days
once), the explicit model choice or the "follow the default" flag, and the last
report or failure. `run()` ignores re-entry, holds a subscription on the
auto-disposed `systemHealthAnalyzerProvider` for the duration (the cloud
inference repository behind it closes on dispose), and resolves the model as
`systemHealthDefaultModelProvider` — the default profile's `thinkingModelId`,
matched by config id or provider model id against the agentic model catalog —
unless the user picked one in the shared `InferenceProviderModelPickerModal`.

# Gotchas

- The widget test binding's fake clock never completes real file IO, so the
  page test feeds an in-memory `LogFileReader` subclass; the reader's own
  tests use a temp directory inside a plain `test()`.
- `thenThrow` on a mocked `Future`-returning method does not reject the
  future in this Mocktail version; stub failures with `thenAnswer((_) async =>
  throw …)`.
- The single-provider model picker titles its page with the provider's name,
  not the title passed to `show`.

Related: [settings](settings.md) ·
[logging and diagnostics](../architecture/logging-and-diagnostics.md) ·
[persistence (slow-query capture)](../architecture/persistence.md#slow-query-capture) ·
[profile resolution](ai/profile-resolution.md)
