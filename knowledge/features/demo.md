---
type: Feature Module
title: Demo mode
description: The seeded penguin-logistics play world — what the seed manifest owns, how enter/resume/reseed decide, what copies out on exit, and when the real-AI nudge fires.
resource: ../../lib/features/demo
tags: [demo, seed, penguin-logistics, copy-over, onboarding, ai]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-29T16:16:26Z }
stale_after: 2027-02-22
sources:
  - id: gateway
    resource: ../../lib/features/demo/state/demo_mode_gateway.dart
    title: DemoModeGateway
    last_modified: 2026-08-05
  - id: seeder
    resource: ../../lib/features/demo/seed/demo_seeder.dart
    title: DemoSeeder
    last_modified: 2026-08-05
  - id: world
    resource: ../../lib/features/demo/seed/demo_world.dart
    title: ManualDemoWorld penguin-logistics fixture
    last_modified: 2026-08-05
  - id: earth-tour
    resource: ../../lib/features/demo/seed/earth_tour/demo_earth_tour.dart
    title: DemoEarthTour, the journey for the time tunnel
    last_modified: 2026-12-26
  - id: dates
    resource: ../../lib/features/demo/seed/demo_dates.dart
    title: DemoDates semantic clock
    last_modified: 2026-08-05
  - id: ids
    resource: ../../lib/features/demo/seed/demo_ids.dart
    title: demoUuid slug-to-UUID derivation
    last_modified: 2026-08-05
  - id: manifest
    resource: ../../lib/features/demo/seed/demo_seed_manifest.dart
    title: DemoSeedManifest
    last_modified: 2026-08-05
  - id: media-catalog
    resource: ../../lib/features/demo/media/demo_media_asset.dart
    title: Immutable R2 demo-media catalog
    last_modified: 2026-08-05
  - id: media-hydrator
    resource: ../../lib/features/demo/media/demo_media_hydrator.dart
    title: Best-effort tenant-local media hydration
    last_modified: 2026-10-19
  - id: media-consent
    resource: ../../lib/features/demo/media/demo_media_consent.dart
    title: The user's choice to download the demo photos
    last_modified: 2026-10-19
  - id: media-prompt
    resource: ../../lib/features/demo/ui/demo_media_download_prompt.dart
    title: Photo download prompt with the download size
    last_modified: 2026-10-19
  - id: thumbhash
    resource: ../../lib/utils/thumbhash.dart
    title: Vendored ThumbHash encoder and decoder
    last_modified: 2026-09-01
  - id: thumbhash-backfill
    resource: ../../tool/demo_media/thumb_hash_backfill.dart
    title: ThumbHash backfill for the media catalog
    last_modified: 2026-09-01
  - id: copier
    resource: ../../lib/features/demo/copy/demo_data_copier.dart
    title: DemoDataCopier
    last_modified: 2026-08-05
  - id: ai-gate
    resource: ../../lib/features/demo/ai/demo_ai_gate.dart
    title: Real-AI availability gate
    last_modified: 2026-08-05
---

# What this feature owns, and what it does not

The demo feature owns everything that makes the demo world a *product*: the
seed content and its manifest, the seeder, the UI-facing gateway, the
persistent banner, the entry points, the exit sheet with copy-over, and the
guided real-AI enablement. It does **not** own the machinery that makes a
second world possible — the profile registry, the isolation contract, the
in-app switch and its generation-keyed `ProviderScope` rebuild all belong to
`lib/features/profiles/` and are documented in
[profiles and demo mode](../architecture/profiles-and-demo-mode.md). Read
that first: this concept assumes a guest world exists, is isolated, and can
be hot-switched into.

| Owned here | Delegated to profiles |
|------------|-----------------------|
| Seed fixture (`seed/demo_world.dart`, `seed/demo_world_ai.dart`, `seed/l10n/`) and R2 media catalog | Registry + `profiles.json` |
| `DemoSeeder` + `DemoSeedManifest` | `WorldHandle` (non-active world writes) |
| `DemoModeGateway` (enter/exit/reset/delete/copy decisions) | `ProfileSwitcher` (the actual switch) |
| Banner, entry points, exit sheet, AI setup sheet | `DemoWorldCreator` (create dir → seed → activate ordering) |
| Copy-over candidates + copier | Capability gating (`syncEnabled`, `healthImportEnabled`) |

[`DemoModeGateway`](../../lib/features/demo/state/demo_mode_gateway.dart) is
deliberately **not** in getIt (getIt is reset by the switch it drives); the
UI builds it on demand from the ambient
[`ProfileSwitcherScope`](../../lib/features/profiles/service/profile_switcher_scope.dart) via
`demoModeGatewayOf`/`maybeDemoModeGatewayOf`.

For the same reason it never holds a generation's services. It reads them
through the
[`LiveWorldServices`](../../lib/features/demo/state/live_world_services.dart)
it is given, whose every getter answers for the world that is live at the
moment of the read: the demo world's journal while it plans a copy-over, the
real world's once `activate` has switched. The composition root implements it
over getIt (`GetItLiveWorldServices` in `lib/get_it_helpers.dart`); tests stub
it and swap the answers where the app would switch profiles.

# The seed manifest is the boundary

One seed run writes the Intergalactic Penguin Logistics fixture, the tutorial
"first mission" and the [Earth tour](#the-earth-tour), then records what it wrote in
`demo_seed_manifest.json` at the demo world's root: `seedVersion`, seed
timestamp, locale tag, and the full id sets of seeded journal entities, entry
links, entity definitions, and AI configs
([`demo_seed_manifest.dart`](../../lib/features/demo/seed/demo_seed_manifest.dart)).
Every later decision reads that file:

- **Resume vs reseed**: `enterDemo` resumes an existing demo profile when
  its manifest's `seedVersion` equals the compiled-in `demoSeedVersion`. A
  missing, malformed, or stale manifest means wipe and recreate — but only
  when the stale world holds no demo-created work: `enterDemo` scans the
  non-active world's RAW rows against the manifest first (via a
  `WorldHandle`) — any non-deleted journal row not listed in the manifest,
  any non-manifest active entry link, or any non-manifest inference provider
  (the user's API key), counts. v4 manifests predate the link inventory, so
  their deterministic seeded link IDs remain a compatibility allow-list.
  Deliberately not the exit sheet's candidate scan, which drops non-seeded
  entries with inbound links (a recording attached to a seeded task) and
  would green-light wiping them. A stale world with user work resumes
  as-is, so an app upgrade can never silently destroy something the user
  made (`resetDemo` remains the explicit, confirmed wipe). Bump
  `demoSeedVersion` whenever the seeded world changes in a way that should
  retire existing demo profiles.
- **Copy-over**: only entities whose ids are *not* in the manifest are
  demo-created and therefore candidates.
- **Real-AI detection**: an inference provider whose id is *not* in
  `seededAiConfigIds` is one the user connected for real.

Manifest read failures always degrade in the safe direction: a corrupt
manifest reseeds rather than resumes, over-offers on copy rather than losing
user work, and suppresses the AI nudge rather than blocking a working setup.

![The seed manifest is the boundary](diagrams/demo-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["DemoActive"]}
    [*] --> Absent: no demo profile in the registry
    Absent --> Seeding: enterDemo (create dir, WorldHandle seed run)
    Seeding --> DemoActive: manifest written, hot switch
    Seeding --> Absent: seed failed, guest dir removed
    DemoActive --> Resumable: exitDemo (profile KEPT)
    Resumable --> DemoActive: enterDemo, manifest seedVersion current
    Resumable --> DemoActive: enterDemo, stale manifest but demo-created work (resume, never destroy)
    Resumable --> Seeding: enterDemo, manifest missing or stale AND no user work (wipe first)
    Resumable --> Seeding: resetDemo (explicit wipe + reseed)
    DemoActive --> Seeding: resetDemo (exits to real first, then wipes)
    Resumable --> Absent: deleteDemo (only legal from the real world)
    DemoActive --> DemoActive: app restart (boot marker reopens the demo)
```

</details>

The seeder writes exclusively through the `WorldHandle` — never through
getIt or `PersistenceLogic` — in dependency order: categories + labels +
habits, AI configs (providers → models → profiles → skills), journal entities
in reference order (including R2-backed image metadata and habit completions,
which is why the habit definitions precede them), then every
`linked_entries` row (links last, because both endpoints must already exist),
the day summaries of the Earth tour (agent database), config flags (Daily OS,
tooltips, the habits page, the time tunnel, events, projects and people on; sync, notifications,
geolocation and dashboards off), and FTUE suppression in the demo's own
`settings.sqlite`.

Each of the twenty-eight penguin-world tasks owns one four-step, themed
checklist with a mixed completion state. The cold-chain audit runbook is the
fully completed example; the remaining runbooks deliberately mix checked and
unchecked steps. The guided first-mission task is separate and has five items.
This makes task detail usable as an interactive demo surface rather than a
read-only fixture.

The habits page is on because the world carries seven habits — six active
logistics/operations routines and one retired — with four weeks of completion
history ending *yesterday*, so the demo opens with real streaks and something
still to tick off. The history is deliberately imperfect: it contains skips
and failures, because a page of unbroken green teaches nothing about the states.
Everything arrives with `vectorClock: null` — a guest world has no sync
stack to stamp one.

# The Earth tour

[`DemoEarthTour`](../../lib/features/demo/seed/earth_tour/demo_earth_tour.dart)
is what the time tunnel shows: twelve weeks in which a penguin delegation
travels from Antarctica by way of Nuuk and New York to the launch pad in Kourou.
`earth_tour_plan.dart` holds the places, times and people, `earth_tour_details.dart`
the ratings and tasks, and `l10n/` every word of it, one file per language with
the same keys. The first journey day is 84 days before the seed and the last is
yesterday, so it stays recent. It is not part of `ManualDemoWorld`, which the
manual's screenshots are taken of.

It is built to what the tunnel reads, and three of its rules are easy to break:

- **An event is where its photos were taken.** `eventPlaces` only counts a linked
  photo whose time *and* geolocation time lie within the event, so the photos are
  spread over its hours. The links go from the event to the photo.
- **Every category is seeded with its `tunnelPlace`.** The tunnel gives one to a
  category that has none and saves it. That write would change the definition's
  fingerprint in the manifest, the world would count as edited by the user, and
  it would never be seeded again on its own.
- **The day summaries live in the agent database** under the id the planner itself
  would use (`dayAgentSummaryEntityId`). They are the points of light between the
  events, and are on the Day page's Activity.

`earth_tour_plan.dart` imports nothing of Flutter, because the media catalog
builds on it and `make demo_media_thumb_hashes` runs in plain Dart.

The photos are drawn by `tool/demo_media/earth_tour/images.py` from the prompts in
`shots.json`: `draw` makes portraits of the five travellers first and hands them
to every shot as reference, `publish` uploads and writes the digests. Then run
`make demo_media_thumb_hashes`.

# R2 media is opt-in and best-effort, never part of seeding

The catalog in
[`demo_media_asset.dart`](../../lib/features/demo/media/demo_media_asset.dart)
contains immutable versioned object keys, SHA-256 digests, owning task/category
ids, relative capture times, cover roles, and localized captions.
[`demo_media_catalog.dart`](../../lib/features/demo/media/demo_media_catalog.dart)
adds the photos of the Earth tour, which have an R2 prefix and a folder of their
own; `demoMediaCatalog` is the list that is downloaded and priced. The source
files live only in Cloudflare R2; the app bundle contains no demo artwork.

## Nothing downloads until the user chooses to

The photos are an additional download of roughly 36 MB, and App Store
guideline 4.2.3(ii) requires the app to disclose its size and let the user
choose before fetching it. So every user-initiated entry — all entry
points go through `launchDemoEnter` — first asks
`DemoModeGateway.demoMediaBytesAwaitingChoice`. When that is above zero,
[`showDemoMediaDownloadPrompt`](../../lib/features/demo/ui/demo_media_download_prompt.dart)
shows the size (rounded *up* to a tenth of a megabyte) and offers **Download**
or **Continue without photos**; dismissing it enters nothing. The answer
reaches `enterDemo(downloadMedia:)`, which records a yes as
[`DemoMediaConsent`](../../lib/features/demo/media/demo_media_consent.dart) —
`demo_media_consent.json` in the world's own root — before the switch, so the
new generation's startup hydration sees it.

- **Sizes ship with the app.** Each object's byte count lives in the generated
  `media/generated/demo_media_byte_sizes.g.dart`, filled by the same
  `make demo_media_thumb_hashes` run as the ThumbHashes; `demo_media_asset_test`
  fails if any catalog object lacks one.
- **The size is never understated.** No demo world, or one that is not up to
  date (entering may wipe and reseed it), is priced at the whole catalog. A
  current world is priced at only the files not on disk yet.
- **Nothing to ask is no prompt.** Zero comes back while the demo is already
  active, once the world carries a record for today's size, or when every file
  is present.
- **A no records nothing**, so the next entry from the real world asks again.
  A yes is never revoked by a later entry.
- **A yes covers the size that was shown.** The record keeps the bytes of the
  catalog at that time. It carries over into a reseeded world (`resetDemo`, the
  automatic stale reseed, the stale wipe in `enterDemo`) only while the catalog
  is not larger (`DemoMediaConsent.coversCatalog`). When it is, Reset and the
  automatic reseed ask first, with the new size
  (`demoMediaBytesForReseed`); dismissing the prompt leaves the old world as
  it is. They ask as well when the old world has no record at all: nothing inside
  the new world would ask, and its events would stay without photos. In a world that stays, an older yes still lets its own photos finish.
- **Worlds from before the record** have none, so they download nothing more
  until the user is asked; files already on disk stay.

![Nothing downloads until the user chooses to](diagrams/demo-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["P"]}
    T[Entry tap] --> B{bytes awaiting choice > 0?}
    B -->|No| E[enterDemo]
    B -->|Yes| P[Prompt with size]
    P -->|Download| G[enterDemo downloadMedia: true<br/>record consent in world root]
    P -->|Continue without| E
    P -->|Dismissed| X[Nothing entered]
    G --> S[Switch into the world]
    E --> S
```

</details>

## Hydration

After each profile bootstrap, `registerDemoMediaHydration` first proves the
active guest is this product demo by reading its seed manifest. It filters the
current catalog to image ids that manifest actually owns, then intersects that
set with non-deleted database rows — essential when an older demo is resumed
to protect user work, and so a permanently purged seeded image stays purged.
Without a consent record it stops there: the local ThumbHash backfill below
still runs, but no hydrator is registered and nothing is fetched. Otherwise it
launches a bounded-concurrency
`DemoMediaHydrator` without awaiting or registering it as switch-blocking
startup work. Its getIt disposal callback cancels in-flight requests when the
user leaves the demo. Existing files are accepted only when their digest
matches. Catalog directories are created synchronously before the background
work begins, so mounted cover widgets can install their file watchers. Missing
or corrupt objects download to `.part`, pass the catalog checksum, and rename
atomically inside that guest root. Individual failures are
logged and contained; the ThumbHash stand-ins stay on screen and the next
startup retries the incomplete catalog.

Each file that lands is announced with its image id through
`UpdateNotifications.notifyUiOnly`. A cover widget watches its file and needs no
word; the time tunnel looks for a file only when it reads the year, so it puts
the photo on its event when the id comes.

`DemoMediaHydrator.progress` publishes the successfully verified or installed
catalog count against the manifest-owned total, plus any failed or cancelled
items. `DemoModeBanner` observes that snapshot with the shared determinate
progress component: it hides only after every asset succeeds; otherwise it
keeps the incomplete count visible and explains that failed items retry on the
next startup. The workspace stays usable without one live announcement per
image.

## The stand-in while it downloads

A cover slot is never empty while its file is on the way. Every catalog
object carries a **ThumbHash** — Evan Wallace's placeholder format: a DCT of
the picture quantised into 25 bytes or so, decoding to a 32-pixel raster that
upscales into a blur with the picture's colours and rough composition. The
encoder and decoder are vendored in
[`lib/utils/thumbhash.dart`](../../lib/utils/thumbhash.dart) (MIT, kept
byte-compatible with the reference; the pub wrappers are single-maintainer
render-path dependencies the app does not need) and covered against goldens
from the reference implementation.

The hash travels with the entity, not the catalog: `DemoMediaAsset.thumbHash`
reads the generated map in
[`media/generated/demo_media_thumb_hashes.g.dart`](../../lib/features/demo/media/generated/demo_media_thumb_hashes.g.dart),
keyed by the object's `sha256` so a replaced object loses its stale hash by
itself, and the seeders copy it into `ImageData.thumbHash` — a nullable
rendering hint that older entities and user photos simply lack. The widgets
therefore never see the catalog:
[`JournalImageResolver`](../../lib/features/journal/ui/widgets/journal_image_resolver.dart)
parses `ThumbHash.tryParse(entry.data.thumbHash)` (a corrupt hash is no hash)
once, and `CoverArtThumbnail`, `CoverArtBackground` and `CardImageWidget` hand
that and the file's `ImageProvider` — null while the file is missing — to
[`ThumbHashBackedImage`](../../lib/widgets/media/thumb_hash_backed_image.dart),
which draws the stand-in alone, then the first decoded frame over it with a
`MotionDurations.medium1` fade (none under reduced motion), and never fades
again for later provider swaps such as a resize-bucket crossing. The raster
reaches the engine through
[`ThumbHashImage`](../../lib/widgets/media/thumb_hash_image.dart), an
`ImageProvider` keyed on the hash so the cache decodes each distinct hash once
however many tiles show it; its stream completer lets a frame that arrives
after the tile has gone drop quietly instead of throwing.

![The stand-in while it downloads](diagrams/demo-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["S"]}
    E[ImageData.thumbHash] --> P{parses?}
    P -->|no| N[empty slot, as before]
    P -->|yes| S[stand-in raster via ThumbHashImage]
    S --> W{file on disk?}
    W -->|no| S
    W -->|yes| F[picture fades in over the stand-in]
```

</details>

The map is filled by `make demo_media_thumb_hashes`
([`tool/demo_media/thumb_hashes.dart`](../../tool/demo_media/thumb_hashes.dart)
over [`thumb_hash_backfill.dart`](../../tool/demo_media/thumb_hash_backfill.dart)):
plain HTTPS GETs against the public origin, retried with backoff on 429 and
5xx, the digest verified against the catalog, the image shrunk to the encoder's
100-pixel limit. It is idempotent — an object already in the map is skipped
unless `FORCE=1` — and one failing object is reported without aborting the
rest; `demo_media_asset_test` fails if any catalog object is missing its hash.
The field's arrival did not bump `demoSeedVersion`: retiring every existing
demo profile would cost a wipe and a full re-download for a rendering hint.
Instead `registerDemoMediaHydration` runs `backfillDemoThumbHashes` ahead of
each hydration: one bulk read of the manifest-owned images, and a rewrite —
through `JournalDb.updateJournalEntity`, announced on `UpdateNotifications`
so a slot already on screen refreshes — only for an image whose
`thumbHash` is still null. A world seeded before the field therefore gains
its stand-ins on its next start, in place; after that first start the pass
reads and writes nothing. Failures are logged per image and never delay the
downloads.

The file watcher behind the resolver all three draw through
([`FileWatcherMixin`](../../lib/widgets/media/file_watcher_mixin.dart))
polls instead of watching where the OS offers no directory watch — iOS throws
from `Directory.watch` — or where the parent directory does not exist yet, and
falls back to polling when a watch is refused or errors out, because a watcher
that throws inside `build` became a 100 000 px `ErrorWidget` in every cover
slot. A watch event of any kind re-checks the file itself rather than matching
the event's path: `atomicWriteBytes` lands a file as a rename from a temporary
sibling, which the watch reports under the sibling's name.

![The stand-in while it downloads](diagrams/demo-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Q"]}
    B[Profile bootstrap] --> M{Guest with demo manifest?}
    M -->|No| S[Skip]
    M -->|Yes| C[Filter catalog to seeded image ids]
    C --> U{User chose to download?}
    U -->|No| TB[ThumbHash backfill only]
    U -->|Yes| H[Launch background hydrator]
    H --> V{Local SHA-256 matches?}
    V -->|Yes| K[Keep file]
    V -->|No| D[Download R2 object to .part]
    D --> Q{Digest matches catalog?}
    Q -->|Yes| A[Atomic rename into guest root]
    Q -->|No / network error| R[Log and retry next startup]
```

</details>

# Copy-over: closure semantics and the v1 line

Exit offers to carry demo-*created* work into the real world
([`demo_copy_candidates.dart`](../../lib/features/demo/copy/demo_copy_candidates.dart),
[`demo_data_copier.dart`](../../lib/features/demo/copy/demo_data_copier.dart)).
Roots are non-seeded, non-deleted tasks plus entries with no inbound link
(a linked entry travels with its parent instead of being offered twice).
From the selected roots the copier BFS-closes over outbound entry links and
the checklist wiring, **cut off at any manifest-listed id**.

The crossing runs in two phases around the switch: `prepare` reads the full
closure into memory while the demo generation is still active (fresh uuid
per journal entity, internal references — checklist wiring and a task's
`coverArtId` — remapped, media staged to a temp directory, targeting
`/demo_import/` under the real root); `apply` runs after the switch and
writes through `PersistenceLogic`, so every copy gets a real-world vector
clock and syncs like any other entity. Entry links keep their relationship
semantics (`EntryLinkType`) and their `collapsed` and `hidden` flags across
the crossing, and each applied entity is indexed into the real world's FTS5
table — `createDbEntity` deliberately never touches FTS, so without this the
copies would be invisible to search until edited. Category and label
definitions travel with their **original** ids and are upserted
idempotently; so are user-created AI configs (per-device configuration, not
content that could collide).

`apply` re-resolves the carried AI configs against the TARGET world before
anything references them: an id that already exists there is skipped —
including as a tombstone, which additionally takes carried dependents down
transitively (models without their provider, profiles without their
thinking model; optional slots and skill assignments are pruned, and a
carried skill only lands while a surviving profile still references it). A
`TaskData.profileId` or `CategoryDefinition.defaultProfileId` stamped by
the demo's real-AI wiring survives only when the referenced profile is
usable in the target (carried and saved, or already live there); anything
else is cleared rather than left dangling.

Deliberate v1 exclusions, documented rather than accidental:

- **Edits and additions to seeded entities do not copy.** An entry the user
  attached to a seeded task has an inbound link and is never offered; a
  checklist item added to a seeded checklist is cut off by the manifest
  boundary.
- **Seeded AI fixtures never copy.** The fictional providers, models,
  profiles, and skills exist only to make the demo look real; only
  user-connected providers (and their user-created dependents) appear in the
  exit sheet's "AI setup" group.

# The real-AI nudge

The seeded AI configs point at fictional endpoints that can never answer, so
AI in the demo starts as scenery. The gate
([`demo_ai_gate.dart`](../../lib/features/demo/ai/demo_ai_gate.dart)) exposes
`demoRealAiAvailableProvider` — true once any non-manifest inference
provider exists — and `shouldNudgeForRealAi`, which short-circuits to false
outside the demo. The AI trigger surface (`unified_ai_popup_menu.dart`)
asks the AI feature's `aiActionInterceptorProvider` before opening the skills
modal; the composition root wires it to `interceptForRealAiSetup`, so in the
demo with no real provider the tap is intercepted by
[`DemoAiSetupSheet`](../../lib/features/onboarding/ui/demo_ai_setup_sheet.dart) —
the *same* connect + API-key panels onboarding uses, writing through the
active (demo) generation's `AiConfigRepository` into the demo's own
`ai_config.sqlite` — and on success the intercepted action retries. A
settings row offers the same flow proactively. The key stays inside the demo
world unless the user copies the AI setup over on exit; the explicit
copy-over remains the single demo→real crossing point.

Connecting alone is not enough for the seeded tasks: they were written
straight into the world, so they carry neither an agent nor a
`TaskData.profileId`, and `ProfileAutomationResolver.resolveForSubject` would
find nothing to run. The moment the key panel reports a connected provider,
[`demo_real_ai_wiring.dart`](../../lib/features/demo/ai/demo_real_ai_wiring.dart)
points the demo world at the provider's bundled profile
(`onboardingSeededProfileId`): the seeded category gets it as
`defaultProfileId` (only if the user hasn't set one), and every non-deleted
task without a `profileId` — seeded fixtures plus tasks created before
connecting — is stamped with it. Both writes are idempotent and run inside
the demo generation, concurrently with the success beat; the
intercepted-action retry (`DemoAiSetupSheet.show`'s `onConfigured`) awaits
them (bounded) so the retried skill run never races the stamping. A wiring
failure only degrades back to the pre-connect behavior (logged, never
surfaced).

# Entry points and chrome

Four ways in, one strip while inside:

- Onboarding welcome modal: "Explore with sample data" (recorded neither as
  completed nor skipped — the real FTUE cadence is not burned).
- Tasks empty state: `DemoTryButton`, self-gating on "journal truly empty"
  (zero rows, not filtered-empty) and not already in the demo. The gate counts
  again on every change until there is an entry.
- Empty time tunnel: the same button under the text, in the upper half so that
  it stays clear of the month's name.
- Settings → Demo world (`DemoSettingsBody`): Try/Resume, Reset and Delete, and
  while active: real-AI row, Exit (opens the exit sheet), Reset. It is the only
  way in once there is an entry in the journal, so its row in the tree has no
  condition. The page lives in the onboarding feature, which owns the real-AI
  setup it opens.

All of them go through `launchDemoEnter`, which asks about the photos before
entering (see
[Nothing downloads until the user chooses to](#nothing-downloads-until-the-user-chooses-to)).

`DemoModeScaffold` wraps the app shell in `beamer_app.dart` and mounts the
persistent banner while a demo world is active — structural height (a
Column, never an overlay), absorbing the top safe-area itself. Entry and
reset push a blocking full-screen progress route. It and the switch's splash
show the same
[`LottiLoader`](design_system/component-contracts.md#the-full-screen-wait-lottiloader)
in the same place, so on entry the two waits look like one. A reset from
inside the demo is two switches: the first, back to the real world, takes the
progress route with it, so the real world shows while the new demo is seeded
and the second switch brings the splash back. The generation switch replaces the entire tree, which is also why no post-exit toast can report
the copied-item count (the gateway returns it for logs and tests only).
Copy-apply *failures* do surface, though: they happen after the switch, so
the gateway reports them into the static `DemoCopyFailureNotices` mailbox
(which survives both the getIt reset and the tree replacement) and the new
generation's `DemoModeScaffold` — mounted in every generation — drains it
into an error toast.

# Content ownership — one world, grown additively

`ManualDemoWorld.penguinLogistics()` is the manual's deterministic screenshot
fixture *and* the production demo seed. There is exactly one world; there is
no production-only content layer beside it.

**The rule is additive only: never rename, remove or reorder an existing id,
name or list position.** Eight manual pages quote the original nine task
names as literal text and the screenshot suites resolve them by id, so those
nine stay first, in order, with their strings unchanged — `demo_world_test`
pins that as `originalTaskIds`. Growth is appended after them. Demo-only
content (the guided "first mission") still goes in
[`DemoTutorialContent`](../../lib/features/demo/seed/demo_tutorial_content.dart),
seeded *on top of* the world and invisible to the screenshot suites. World
content strings live in the `DemoSeedText` locale tables under `seed/l10n/`
(one source for manual screenshots and the production seed), not in ARB
files — and `demo_seed_text_test` fails if any string the builders pass
through `t()` is missing from any of the nine catalogs.

The shared world is 28 tasks in four clusters (launch readiness, habitat
engineering, logistics & supply, colony life) across three categories, wired
by more than 160 `linked_entries` rows to each other and to 21 notes, 11
logged-time records, 28 unique covers, and 60 supporting photos/artifacts. The
tutorial adds the twenty-ninth cover and two more artifacts, for 91 R2 images
overall. Every task has at least one non-image activity record, two attachments,
and its cover; the four operational hubs have a third attachment. That web is what the
[knowledge graph](../../lib/features/knowledge_graph/README.md) walks:
it BFSes two hops from the focus task, so a fixture of isolated tasks would
render a single node. Four hub tasks carry six or more neighbours; every
task carries at least two, and the whole task web sits within three hops of
the hero task.

## Every seeded id is a UUID

The world file names its entities by readable slug — `task-air-scrubbers`,
`note-scrubber-order`, `manual-rehearsal-item-2` — but what reaches the
database is
[`demoUuid(slug)`](../../lib/features/demo/seed/demo_ids.dart): a v5 UUID
derived under a namespace that is fixed forever, so the same slug always
yields the same id on every machine, run and app version.

This is not cosmetic. Seeded entities live in a real world and must be
indistinguishable from anything the user made there, and two mechanisms
read a journal-entity id as a UUID:

- the route locations gate their detail page on `isUuid`
  ([`TasksLocation`](../../lib/beamer/locations/tasks_location.dart),
  [`JournalLocation`](../../lib/beamer/locations/journal_location.dart),
  and the events/dashboards locations). A non-UUID id opens *nothing*: on
  desktop `resetDesktopTaskDetail(null)` clears the pane, on mobile no
  `BeamPage` is pushed. The URL changes, the screen does not, and there is
  no error — the tap simply appears not to have happened. Settings is
  unaffected because `SettingsLocation` has no such gate, which is why a
  slug-id world could still walk the whole settings tree;
- [`getIdFromSavedRoute`](../../lib/services/nav_service.dart) extracts the
  linked id from the persisted route with a UUID regex, which is how the
  global create-entry commands know what to link the new entry to.

Slug ids for entity *definitions* (categories, labels) and AI configs are
fine — nothing routes them through `isUuid` — but journal entities,
checklist items and `linked_entries` rows all go through `demoUuid`.
Changing the derivation namespace orphans every already-seeded world, so
`demoSeedVersion` must be bumped alongside it.

## Dates are semantic, not calendar literals

[`DemoDates`](../../lib/features/demo/seed/demo_dates.dart) resolves every
due date, creation stamp and logged session against the injected `now`:
`today(17)`, `tomorrow(9)`, `overdue(2)`, `nextMonday(9)`,
`pastWeekday(3, 14)`. Two properties matter:

- **Whole-day snapping.** A value authored as `anchor + 3h` becomes tomorrow
  when the demo is entered at 23:00; `today(17)` is today's date whatever
  the clock says. Overdue content is at least two days back, so no chip
  depends on the seeding hour.
- **Byte-identity under the fixed clock.** Every original due date already
  *meant* "today at 12:00" relative to `manualDemoNow`, so expressing it
  semantically leaves the screenshot fixture unchanged. Creation and
  tracking stamps on the original nine still track `now` by a rigid delta;
  expansion content deliberately does not, because it snaps to day
  boundaries.

Related: [profiles and demo mode](../architecture/profiles-and-demo-mode.md)
for isolation and switching,
[ADR 0049](../../docs/adr/0049-profile-scoped-storage-and-demo-mode.md) for
the storage-scoping decision, and
[onboarding](onboarding.md) for the welcome flow the demo hooks into.
