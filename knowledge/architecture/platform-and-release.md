---
type: Architecture
title: Platform targets, CI and release
description: Five platform targets from one codebase, the checks every branch runs, the tag that triggers eight release pipelines, and the play/ tag that promotes an Android build along Google Play's tracks.
resource: ../..
tags: [architecture, ci, release, platforms, build]
status: stable
generated: { by: claude-code/sonnet-5.5, at: 2026-12-16T12:00:00Z }
stale_after: 2027-03-01
sources:
  - id: workflows
    resource: ../../.github/workflows
    title: GitHub Actions workflows
    last_modified: 2026-12-16
  - id: makefile
    resource: ../../Makefile
    title: Developer and build entry points
    last_modified: 2026-10-02
  - id: appimage
    resource: ../../linux/appimage
    title: AppImage packaging scripts
    last_modified: 2026-10-02
  - id: play-promote
    resource: ../../tool/play_promote.py
    title: Google Play track promotion driver
    last_modified: 2026-09-02
  - id: changelog-fragments
    resource: ../../tool/changelog/fragment_guard.dart
    title: Release-note fragment guard
    last_modified: 2026-08-25
  - id: pubspec
    resource: ../../pubspec.yaml
    title: Version, SDK constraints, dependencies
    last_modified: 2026-08-13
  - id: fvmrc
    resource: ../../.fvmrc
    title: Pinned Flutter version
    last_modified: 2026-08-13
  - id: codemagic
    resource: ../../codemagic.yaml
    title: Windows release pipeline
    last_modified: 2026-09-02
---

# One codebase, five targets

| Platform | Distribution |
|----------|--------------|
| macOS | TestFlight and direct release build |
| iOS | TestFlight |
| Android | APK on GitHub Releases; app bundle on Google Play — internal testing on every release tag, closed testing and production by promotion |
| Linux | Flatpak (Flathub), AppImage and tarball on GitHub Releases |
| Windows | MSIX |

The Flutter SDK is **pinned in `.fvmrc`** (currently 3.50.1). *Locally*, every
command is expected to run through FVM — `fvm flutter …`, `fvm dart …`. CI does
not use that prefix: each provider selects the pinned SDK for the build machine
and then invokes bare `flutter` and `dart`. The pin is honoured by SDK
selection there, not by the command prefix.

Dart SDK constraint: `>=3.14.0 <4.0.0`; Flutter `>=3.50.0`.

## Bumping the Flutter version

`.fvmrc` is the source of truth, but it is not the only place the version is
written down. Most consumers follow it automatically; one does not:

| Consumer | Follows `.fvmrc`? |
|----------|-------------------|
| GitHub Actions lanes | Yes — `kuhnroyal/flutter-fvm-config-action` reads it |
| Codemagic Windows release | Yes — `environment.flutter: fvm` reads it |
| [`.fvm/fvm_config.json`](../../.fvm/fvm_config.json) | No — legacy FVM clients read their own versioned pin |
| [`.vscode/settings.json`](../../.vscode/settings.json) | No — its SDK path includes the pinned version |
| [`flatpak/com.matthiasn.lotti.flatpak-flutter.yml`](../../flatpak/com.matthiasn.lotti.flatpak-flutter.yml) | **No — hand-edit the Flutter `tag:`**, but CI fails if you forget |

So a Flutter bump updates `.fvmrc`, the legacy FVM config, the VS Code SDK path,
and the Flatpak manifest's Flutter `tag:`. All four currently read 3.50.1.

The manifest keeps a literal tag on purpose. Flathub builds from the committed
file and reviewers read it, so deriving the tag at build time would make the
committed pin stale and *invisible* rather than stale and wrong.
[`flatpak/check_flutter_pin.py`](../../flatpak/check_flutter_pin.py) closes the
gap instead: `flatpak-foreign-deps.yml` runs it on every push, and on any PR
touching `.fvmrc` or `flatpak/`.

The guard exists because drift can be silent. Historically, while the Flutter
constraint floor was `>=3.44.0`, the manifest's stale 3.44.0 tag still resolved
through later pin bumps, so Flathub users ran an engine nobody else was building
against. With the current `>=3.50.0` floor, that same 3.44.0 tag would instead
surface one layer down as `pub get` failing version solving — "the current Dart
SDK version is X, because lotti requires SDK version >=3.12.0 <4.0.0, version
solving failed" — which reads like a dependency problem rather than a toolchain
one. The Windows lane sat broken this way across a dozen consecutive release
tags.

# Continuous integration

Every push to every branch runs:

| Workflow | What it enforces |
|----------|------------------|
| `flutter-analyze.yml` | `flutter analyze` — the zero-warning policy — plus the convention checks: design-system icons, release-note fragments, property-test tags, and every GitHub Action pinned to a full commit SHA |
| `flutter-test-linux-faster.yml` | The fast unit/widget test lane on Linux |
| `okf-validate.yml` | This knowledge bundle stays conformant and its code pointers still resolve |

`flutter-matrix-test.yml` also triggers on every branch push, but a
`changes` job (`dorny/paths-filter`) gates its jobs by path. The two Matrix
homeserver sync suites run only when sync code (`lib/features/sync`, any
feature's `sync/`), the database layer (`lib/database`, any feature's
`database/`), persistence logic (`lib/logic`), the shared model classes
(`lib/classes`), `pubspec.lock`, the Matrix harness and the `test/` helpers it
executes, or the workflow itself changed — not for release version bumps or
other features. The helpers include `test/mocks/mocks.dart`, whose default
mock behaviour (the `withVcScope` passthrough, the empty `updateStream`) the
harness relies on. The journal persistence test runs when
shared core (dependencies, `lib/classes`, `lib/services`, `lib/utils`, the
GetIt wiring, the Linux runner, the workflow), the database, persistence or
journal code, or the tutorial harness and fixtures it boots the app with
changed. Scheduled and manual runs, and any run whose filter job fails,
execute everything. None of these jobs is a required status check.

**Actions are pinned to commits, not tags.** A tag can be moved to different
code after review, and the release workflows hold signing keys and store
credentials, so every `uses:` names a full commit SHA with the human-readable
tag kept as a trailing comment (`actions/checkout@<sha> # v5`).
`tool/ci/check_action_pins.dart` fails the analyze job on any tag or branch
reference in the workflows GitHub executes — the top level of
`.github/workflows/` and composite actions under `.github/actions/`; the inert
`workflows/archive/` is not checked. Dependabot is disabled for this
repository, so bumping an action means resolving the new tag's commit and
updating the pin and its comment together.

There is no build-only macOS or Android job on pull requests: tag pushes build
both platforms in the release workflows, and those builds are the ones that get
published.

Two more run on **every** branch push despite looking scoped:

- `type-check.yml` — mypy, with **no path filter at all**. Advisory: it runs
  with `continue-on-error`.
- `flatpak-foreign-deps.yml` — path-filtered on *pull requests*, but unfiltered
  on branch pushes.

Genuinely path-filtered, both on pushes *and* pull requests to `main`:
`python-tools-ci.yml` (the Python tools) and `manual.yml` (docs-site) — the latter
also runs on a nightly cron (`23 2 * * *`) and on manual dispatch.

`flutter-linux-appimage.yml` does **not** run on pull requests or branch
pushes. It builds on a tag (see [Release](#release)) and on manual dispatch,
which builds and smoke-tests the AppImage for any ref without publishing it —
the way to check a packaging change before it ships.

No pull request lane runs the screenshot harnesses. They render real
production widgets, so app code is what usually breaks them, but `manual.yml`
does not watch `lib/` and captures only nightly and on dispatch. A harness
broken by a merge therefore surfaces in the next nightly capture — as an
issue: `manual.yml`'s `report` job opens `CI red: Manual (nightly)` (or
`… (release tag)`), labelled `ci-failure`, when an unattended run fails,
comments on it while it stays red, and closes it on the next green run of
that kind that did real work (a skipped, already-published tag proves
nothing) and is not older than the last failure it reported (each report
carries its `run-id`; a successful re-run of the failed run itself closes it); a per-PR
one-locale capture used to close that gap, and was dropped because it ran on
nearly every pull request for about twenty minutes and rarely failed.

`manual.yml` is also the manual's **publishing** lane, built around a
Cloudflare R2 bucket rather than git or Pages alone. Screenshots publish to
`manual/screenshots/<version>/` and each version's built site to
`manual-site/<version>/`; `development` prefixes are mutable (synced with
deletion), release prefixes are immutable — publishing refuses to overwrite an
existing manifest or `.snapshot.json` marker, and markers upload last so a
half-uploaded snapshot is never publishable.

**Every release tag publishes the manual of its version.** A `x.y.z+build`
tag push triggers `manual.yml`, whose `metadata` job decides how:

![Continuous integration](diagrams/platform-and-release-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  tag["tag x.y.z+build pushed"] --> exists{"manual-site/x.y.z/<br/>already published?"}
  exists -->|yes: a second build tag| skip["skip — snapshots are immutable"]
  exists -->|no| prev{"previous release<br/>in R2?"}
  prev -->|no| full["full: build + capture 11 locales<br/>from the tag, publish snapshot"]
  prev -->|yes| diff{"manual sources changed since the<br/>snapshot serving that release?"}
  diff -->|yes| full
  diff -->|no| alias["alias: marker only,<br/>aliasOf = that snapshot"]
  full --> deploy["dispatch a Pages deploy on main,<br/>wait until /manual/x.y.z/ is served"]
  alias --> deploy
```

</details>

The tag's run does not deploy Pages itself. The push of the release commit to
`main` has already deployed that commit, and a second deployment of the same
commit from the tag's run reports success and leaves the old site in place
([actions/deploy-pages#383](https://github.com/actions/deploy-pages/issues/383))
— the 1.1.120 run went green that way with its manual still answering 404. So
`deploy_release_tag` dispatches a `development` deploy on `main`, which mirrors
every kept snapshot, and fails unless the release URL answers 200 within the
hour. If that dispatched deploy dies, the tag job only notices an hour later,
as a 404 — so a red "Publish GitHub Pages (release tag)" usually means the
dispatched run failed first; look at it, not at the tag run.

Both deploy jobs wait, between the Pages upload and `actions/deploy-pages`, for
the run's artifact listing to name the artifact
(`docs-site/scripts/wait-for-run-artifact.sh`). The listing lags the upload:
on 2026-12-15 three deploys died with `No artifacts named "github-pages-1" were
found` under a second after a 195 MB upload had finalized, which is what had
been opening the recurring "CI red: Manual" issues. The job therefore needs
`actions: read`. The wait polls the REST listing, while deploy-pages reads the
artifact through the Actions results service, and the two can settle at
different times — so the deploy step is also tried a second time, 30 seconds
later, if the first attempt fails. The lookup failure seen so far happens before
any deployment exists; a first attempt that failed later, while polling a
deployment it had created, is retried the same way, and a second failure fails
the job.

"Manual sources" are `docs-site/`, the `*screenshots_test.dart` harnesses, the
manual demo-world helpers and `lib/features/demo/seed`; app UI outside them
does not trigger a rebuild, so a reused version shows its snapshot's
screenshots. A release manual can still be published by `workflow_dispatch`
with the marketing version and `deploy` enabled, which resolves the newest app
tag of that version and always builds in full; its `metadata` job also logs
the decision a tag push of that version would make, without acting on it —
the safe rehearsal, since any pushed tag fires every release workflow. Either
way the run captures and
builds **from the tag** and refuses to advertise a release whose screenshot
catalog is not in the bucket.

Every Pages deploy (`assemble-pages-site.mjs`) mirrors the snapshot markers,
keeps `development` and the newest `RETAINED_RELEASES` (10) full snapshots —
one is ~55 MB of HTML, scripts and search indexes, and a Pages site may not
exceed 1 GB — and downloads only those (`mirror-pages-snapshots.sh`). An alias
whose snapshot is kept becomes a redirect; `manual/releases.json` lists the
kept snapshots plus an `aliases` map; a site-root `404.html` sends any other
`/manual/<version>/<page>` — alias, pruned, never published — to the same page
of the snapshot that serves it, else of the newest release. The root redirects
to the newest release (or `development` before the first). Older snapshots stay
in R2. The app links its own version through `manualUriFor`
(`lib/providers/manual_language_controller.dart`): `/manual/x.y.z/` for a
release build, `/manual/development/` for anything else. Pull requests only
validate; nothing publishes without the `R2_*` repository secrets.

The capture itself is **sharded one job per manual locale**, with the matrix
read from the screenshot registry so a newly registered locale cannot go
uncaptured. A locale takes roughly twelve minutes, so the eleven-locale
catalog needs over two hours in sequence — as a single job it was killed at
its timeout every night and published nothing. Capture runs **nightly, on
dispatch and on a release tag whose manual sources changed — never on a branch
push**, at `max-parallel: 4`: eleven runners is too large a share of the pool
to spend per merge when almost nothing that lands changes a screenshot. The site itself still builds and deploys per push, so the two
cadences differ — prose is immediate, media is at most a day behind. Each shard converts only its
own locale to WebP (`make manual_screenshots_shard`); a following
`screenshot_catalog` job merges the slices, writes the manifest across all of
them and validates the complete matrix (`make manual_screenshots_manifest`)
before anything reaches the bucket. All jobs check out one commit resolved
once by the `metadata` job, so a run's site, screenshots and snapshot marker
can never describe different commits.

The ten-way shard belongs to `flutter-test-linux-faster.yml` above: it runs
`very_good test` across a ten-job matrix. **Buildkite is not sharded** — the
pipelines under `.buildkite/` run a bare `flutter test` for the Linux and Windows
lanes plus the JUnit upload. What the sharded lane means for how tests must be
written is in [testing conventions](../conventions/testing.md).

# Release

Release is triggered by **pushing a git tag whose name is the `pubspec.yaml`
version**. Eight GitHub workflows listen on `push: tags: ['**']`, minus the
`play/` namespace that belongs to [Google Play tracks](#google-play-tracks)
below; Windows lives on a different provider and, since September 2026, is
started by hand:

![Release](diagrams/platform-and-release-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Tag"]}
  Assemble["Release PR: changelog.d fragments into CHANGELOG.md + flatpak metainfo, version bumped"] --> Merge["Merge to main"]
  Merge --> Tag["git tag version && git push origin version"]
  Tag --> A["flutter-macos-testflight.yml"]
  Tag --> B["flutter-macos-release.yml"]
  Tag --> C["flutter-ios-testflight.yml"]
  Tag --> D["flutter-android-release.yml"]
  Tag --> E["flutter-linux-release.yml"]
  Tag --> I["flutter-linux-appimage.yml"]
  Tag --> F["flathub-release-pr.yml"]
  Tag --> G["python-services-release.yml"]
  Tag -. "manual start, Codemagic UI/API" .-> H["codemagic.yaml — Windows MSIX"]
```

</details>

**Windows is the one target not built on GitHub Actions.** It runs on
[Codemagic](../../codemagic.yaml), on a `windows_x2` instance, and reports back
as a `Windows Release` check on the commit it builds. It **no longer triggers
on the tag**: the `windows_x2` minutes made it the most expensive lane per
release, so the `triggering` block was removed and a Windows build is started
manually from the Codemagic UI (Start new build → *Windows Release*, choosing
the release tag) or the builds API, only for releases that ship a Windows
package. Reinstating the `*.*.*+*` tag trigger is one block in
`codemagic.yaml`. Because it lives outside `.github/workflows/`, it is easy to
overlook when auditing CI — its failures show up only on the built commit and
in the build-notification email, never on a pull request.

`flathub-release-pr.yml` also accepts `workflow_dispatch` with an explicit
commit SHA and version override, for re-cutting a Flathub PR without moving the
tag.

**The AppImage is the one Linux artifact that is tested before it is
published.** `flutter-linux-appimage.yml` builds inside an `ubuntu:22.04`
container — the build machine's glibc is the oldest the file will run on —
then runs `check_appimage.sh` on clean Ubuntu 22.04 and 24.04, Debian 12 and
Fedora containers that have only a desktop's libraries, and only then uploads
the file and its checksum to the tag's release. `flutter-linux-release.yml`
creates that release at the start of its run and the AppImage lane at the end,
each with `|| true`, so whichever arrives first creates it and the other adds
its asset. Which libraries come from the host, the pinned `appimagetool` and
runtime, and the GStreamer plugin list are in
[`linux/appimage/README.md`](../../linux/appimage/README.md).

## Google Play tracks

The release tag puts the app bundle on Play's **internal testing** track and
stops there. Moving a build further is a second, separate tag namespace,
because Play refuses a version code it has already seen and the build number
moves once per release: by the time a build graduates it is already on
internal, so a store-track release **promotes that build rather than
rebuilding it** — the bytes internal testers had, sent to Google for review.

![Google Play tracks](diagrams/platform-and-release-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Production"]}
  Release["release tag 1.0.25+4366"] --> Internal["internal testing (no review)"]
  Internal -- "make android_closed_testing → play/alpha/1.0.25+4366" --> Alpha["closed testing (reviewed)"]
  Internal -- "make android_release → play/production/1.0.25+4366" --> Production["production (reviewed)"]
  Alpha -. "same version code" .-> Production
```

</details>

`play-promote.yml` listens on `push: tags: ['play/**']` and runs
[`tool/play_promote.py`](../../tool/play_promote.py), which reads the track
from the tag, the version code from `pubspec.yaml` at the tagged commit, finds
that version code on the internal track — or, when a newer release has since
replaced it there, among the app bundles Play still holds, since the internal
track keeps only its latest release and a weekly production promotion lags the
daily testing one — and writes it to the target track as one completed
release, then commits the edit for review. Three refusals guard it. The tag
has to name the version the checkout carries — a tag that disagrees is
refused, since the version code that moves comes from the checkout, not the
tag. A build Play never received is refused with a pointer at the upload
lane, which is what a tag pushed minutes after the release tag runs into. And
a target track holding a draft, halted or in-progress release — a staged
rollout someone started in the Console — is not written over: Play's
reference says only that an update carries "desired changes", so the run
stops and names the release instead. The same job runs from
`workflow_dispatch` with a chosen track and an optional dry run that
validates the edit server-side and discards it, for reruns against the release
tag's ref. Every other release lane carries `'!play/**'` in its tag filter, so a
promotion tag builds nothing.

The job holds the Play service account, so it resolves nothing at run time:
actions are pinned by SHA and the client is installed with `--require-hashes`
from [`tool/play_promote_requirements.txt`](../../tool/play_promote_requirements.txt),
compiled from the two pins in
[`tool/play_promote_requirements.in`](../../tool/play_promote_requirements.in).
Production promotions run in the `play-production` GitHub environment and
testing ones in `play-testing`; required reviewers configured on the former
make a production tag wait for an approval, with no change to the workflow.

| Tag | Play track | Make target | Reviewed by Google |
|-----|-----------|-------------|--------------------|
| `<version>` | `internal` | `make tag_push` | no |
| `play/alpha/<version>` | closed testing | `make android_closed_testing` | yes |
| `play/beta/<version>` | open testing | tag by hand | yes |
| `play/production/<version>` | production | `make android_release` | yes |

The store listing — screenshots included — is one object per language, shared
by every track, so it is deliberately outside this lane; `make
store_screenshots_android` still produces listing images as an artifact (see
[screenshots](../conventions/screenshots.md)), and uploading them stays a
separate, production-time concern.

**No ordinary change writes the release files.** `CHANGELOG.md`,
`flatpak/com.matthiasn.lotti.metainfo.xml` and the `version:` line in
`pubspec.yaml` are all written at their top, so every pull request that edited
them conflicted with every other one still open. Instead each change drops a
note in [`changelog.d/`](../../changelog.d/README.md) — one new file, which
cannot conflict — and a release pull request assembles them into the three
files, once, and deletes what it consumed. `make changelog_check` gates both
halves: the fragments' shape, and that the three files agree on the released
version. Assembling a release is
[`.agents/skills/release/SKILL.md`](../../.agents/skills/release/SKILL.md).

Because the tag carries the build number and every lane above triggers on tag
push rather than on merges to `main`, the build number moves once per release
too — not once per pull request.

# Local commands

| Task | Command |
|------|---------|
| Install dependencies | `make deps` |
| Static analysis | `make analyze` |
| Unit tests | `make test` (coverage report: `make coverage`) |
| Code generation | `make build_runner` (watch: `make watch`) |
| Localization | `make l10n`, `make sort_arb_files` |
| Integration tests | `make integration_test` |
| Promote the Play build | `make android_closed_testing`, `make android_release` |
| Knowledge bundle check | `make knowledge_check` (validator + mermaid) |
| Release-note fragments | `make changelog_check` |
| Run the app | `fvm flutter run -d <device>` |

Generated files — `*.g.dart`, `*.freezed.dart` — are checked in and must never
be hand-edited; regenerate with `make build_runner`. One build-runner flag
combination is actively destructive; see
[code style and analysis](../conventions/code-style.md) for it, which is where the
generated-code rules live.

# Where to look

| Concern | File |
|---------|------|
| CI and release pipelines | [`.github/workflows/`](../../.github/workflows) |
| Google Play track promotion | [`tool/play_promote.py`](../../tool/play_promote.py) |
| Windows release (Codemagic) | [`codemagic.yaml`](../../codemagic.yaml) |
| Buildkite lanes | [`.buildkite/`](../../.buildkite) |
| Build, test, packaging targets | [`Makefile`](../../Makefile) |
| Flatpak manifest and metainfo | [`flatpak/`](../../flatpak) |
| AppImage packaging | [`linux/appimage/`](../../linux/appimage) |
| Pinned SDK | [`.fvmrc`](../../.fvmrc) |
