---
type: Feature Module
title: AI settings UI
description: "One CustomScrollView with a pinned title strip, scrolling header controls and tab bar, four tabs over one filter model, and a first-run path when no provider exists."
resource: ../../../lib/features/ai/ui/settings
tags: [ai, settings, ui, slivers]
status: stable
generated: { by: codex/gpt-6, at: 2026-12-17T19:30:00Z }
stale_after: 2027-03-04
sources:
  - id: runtime-settings
    resource: ../../../lib/features/ai/state/ai_runtime_settings_controller.dart
    title: Runtime and default profile settings controllers
    last_modified: 2026-12-14
  - id: src
    resource: ../../../lib/features/ai/ui/settings
    title: AI settings UI source
    last_modified: 2026-10-07
  - id: skill-library
    resource: ../../../lib/features/ai/state/document_skill_library.dart
    title: DocumentSkillLibrary — what the Writing skills tab lists and edits
    last_modified: 2026-12-13
  - id: routes
    resource: ../../../lib/features/settings/routing/settings_routes.dart
    title: The AI settings leaves and their desktop panels
    last_modified: 2026-10-19
  - id: model-watch
    resource: ../../../lib/features/ai/model_watch
    title: Watched providers — the stored state, the checks and their schedule
    last_modified: 2026-12-17
  - id: model-watch-banners
    resource: ../../../lib/features/settings/service/ai_model_watch_banners.dart
    title: The banner rows raised for new models
    last_modified: 2026-12-17
---

The AI settings page renders as **one `CustomScrollView`**. Only the shared
`SettingsPageHeader` title strip is **pinned**; the header controls and the tab
bar scroll with the content.

```dart
CustomScrollView(
  slivers: [
    if (!hideHeader)
      SettingsPageHeader(...),          // shared settings title strip (pinned)
    SliverPadding(                      // search + runtime defaults (scrolls)
      sliver: SliverToBoxAdapter(child: AiSettingsHeaderBar(...)),
    ),
    // zero providers: FTUE banner, tab bar, no-providers card
    if (!hideTabBar)
      SliverToBoxAdapter(               // tab bar (scrolls)
        child: AiSettingsTabBar(...),
      ),
    // per-tab content:
    //   providers -> provider card list (two per row from 700 px)
    //   models    -> filter chips + model list
    //   profiles  -> profile card list (two per row from 700 px)
    //   skills    -> writing skill card list (two per row from 700 px)
    SliverToBoxAdapter(                 // clears the bottom nav and the FAB
      child: SizedBox(height: occupiedHeight + step12),
    ),
  ],
)
```

Choosing slivers over a plain list is what keeps a large model catalog smooth and
memory-efficient; pinning only the title strip keeps the reading area large on
short windows, where a pinned header bar plus tab bar would eat most of a phone
screen.

# Desktop panels

On desktop each AI settings leaf mounts `AiSettingsBody` with `hideTabBar: true`
and `hideHeader: true`, and the Providers, Models, Profiles and Writing skills
leaves also set
`initialTab`: the sidebar names the tab and the panel breadcrumb replaces the
title strip, so neither the tab bar nor the pinned header renders. The page
re-applies `initialTab` when the sidebar switches leaves, because the
master/detail surface reuses its state.

# Four tabs, one filter model

Providers, models, profiles and writing skills are tabs over the same header, so
search and the runtime controls stay in one place rather than being repeated per
tab. Only the models tab adds its own filter-chip strip; search narrows the
writing skills by name and when to use them. A per-tab floating add button
creates a provider, model, profile or writing skill; on the providers tab it
opens the provider picker,
which drops its first-run chrome and lists every provider type once the user
has chosen "Don't show again".

# Writing skills

The Writing skills tab lists `documentSkillsProvider` — the defaults from code,
each replaced by the user's customization where one is stored, then the user's
own skills (ADR 0186). A card shows the skill's name and when to use it — a
default as shipped in the reader's language, the user's words as written — the
model it writes with (its own, else "Profile's high-end model") and a Customized
badge. Its menu offers Edit, Duplicate, and Reset for a changed default or
Delete for the user's own, both behind a confirmation. Edit opens
`DocumentSkillEditPage` at `/settings/ai/skill/:skillId`, keyed by the id
documents record; a library reload keeps the form and its typing on screen.

# Runtime controls

Below the search field the header carries two device-local controls held by
`AiRuntimeSettingsController`: the agent-wake concurrency (1–8, default 3,
`AI_AGENT_WAKE_CONCURRENCY`) and the default wake cadence for task agents whose
task and category set none (default hourly, `AI_DEFAULT_AGENT_WAKE_CADENCE`). Each
control loads independently, so a failed read leaves the other preference
intact. An edit takes effect immediately and wins over a late read of its key.

# Default inference profile

The header includes a profile selector and an explicit “No default profile”
choice. It lists all profiles independently of the active tab/search. A saved
selection follows profile renames; a deleted profile displays the missing-profile
label until the user chooses another or clears it. Failed saves show an error
and retain the last persisted selection. Writes are serialized so rapid choices
cannot persist out of order. If the initial preference read fails, the selector
starts without a selection and remains usable for saving a new default.

The device-local routing contract is in
[profile resolution](profile-resolution.md). `DefaultInferenceProfileController`
publishes a new value only after a successful save; agent setup summaries, the
system-health default model and relationship runtime maintenance watch it and
refresh then.

# New-model notices

A provider with a live catalog (`ProviderConfig.supportsDynamicCatalog`) can be
**watched**: `ProviderModelWatchSection` puts a switch on its detail page,
between the installed models and the catalog. The switch is off by default.

The feature has a synced half and a device-local half:

| What | Where | Synced |
|------|-------|--------|
| The choice — is this provider watched? | `AiConfigInferenceProvider.watchNewModels`, part of the provider | yes, with the provider |
| The record — what this device has seen from it, and what is new | one JSON document in `SettingsDb` under `AI_MODEL_WATCH` | no |

So switching a provider on does so for all the user's devices, and each
device then looks for itself, keeps its own record and raises its own
notices. Marking models as seen on one device says nothing about another.

`ModelWatchService` (`lib/features/ai/model_watch/`) owns the record: per
watched provider, when it was last checked and every model it has ever
listed, each with its name, the time it was first seen and whether it is
still new. **The record follows the switch.** At every check, and at once
when the switch is flipped here or a provider arrives by sync with its
switch changed (`ModelWatchController` listens to the providers), a provider
found on with no record gets an empty one, and a record whose provider is
off or gone is dropped. The provider form has no field for the switch, so
`InferenceProviderFormController.updateConfig` carries it over from the
loaded provider.

![New-model notices](diagrams/settings-ui-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Unwatched
  Unwatched --> AwaitingBaseline: switch found on, here or by sync
  AwaitingBaseline --> Watched: first non-empty catalog (nothing is new)
  Watched --> HasNewModels: a check lists an unknown model
  HasNewModels --> HasNewModels: a check lists another
  HasNewModels --> Watched: Mark as seen
  AwaitingBaseline --> Unwatched: switch found off (record forgotten)
  Watched --> Unwatched: switch found off (record forgotten)
  HasNewModels --> Unwatched: switch found off (record forgotten)
```

</details>

The rules that make the delta trustworthy:

- **The first successful read is a baseline.** Everything a provider lists when
  it is first watched is recorded as seen; only models that appear later are
  new.
- **An empty catalog is never a baseline**, and a failed read changes nothing —
  it is logged and tried again at the next check. Otherwise a provider that
  answered with nothing once would announce its whole catalog the next time.
- **A model that disappears stays on record**, so one that comes back is not
  announced twice.
- **Switching off forgets the record**, on every device as each finds the
  switch off. Watching again starts from a new baseline.
- **A provider that is deleted is forgotten** at the next check that can read
  the provider list.
- **A choice that cannot be stored on the provider changes nothing here.**
  It is logged, and the switch stays where it was.
- **A provider moved to another endpoint starts over.** The record names the
  catalog it was read from — the provider's kind and effective base URL — and
  a catalog read from another one is a baseline again, not a list of new
  models.
- **"Could not read" is not "nothing watched".** While the stored record
  cannot be read the state is an error: the switch takes no taps, no banner
  is raised or taken down, and no change is written. The next check reads
  again, and the first read that succeeds is announced.
- **A change to the record counts once it is stored.** The state is kept and
  announced after the write, so a save that fails leaves the record as it
  was, and the next check brings it in line with the switch.

**Checks are rare and cheap.** `modelWatchSchedulerProvider` runs `checkDue`
30 seconds after the app shell mounts and then every three hours for as long
as the app runs. The shell (`AppScreen`) holds the schedule itself, so it
runs whichever tab is open. A provider read successfully within the last hour
is skipped. Turning the switch on checks at once, to take the baseline. A
check is one catalog read per watched provider — a single request for most,
several for Gemini when its list comes in pages — through
`fetchProviderModelCatalog` — the same repositories the catalog on the page
reads, held only for the length of the call.

A check takes the providers one at a time, each as it is configured and
watched at that moment, and stores each answer before asking the next. The
request runs outside the service's write queue, so a slow provider never
blocks the switch. Three rules keep an answer from landing where it does not
belong:

- **One check per provider.** A provider that a check is reading or storing
  is left to that check, so overlapping checks never ask it twice or store
  two answers out of order.
- **An answer for an earlier watch is dropped.** If the watch was switched
  off, or off and on again, while the request was out, the answer — or its failure —
  is discarded and the provider asked again, so an old listing is never the
  new watch's baseline.
- **An answer from another endpoint is dropped.** The provider's
  configuration is read again right before the answer is stored. If the
  provider was moved while the request was out it is asked again where it is
  now; if it was deleted or switched off nothing is recorded.

New models surface in three places, all from `providerModelWatchProvider`:

| Where | What |
|-------|------|
| Provider detail page | a notice under the switch naming the new models, with **Mark as seen**; a "New" badge on each new catalog tile |
| Providers tab | a count badge in the provider card's header |
| Banner dock | one banner per provider — "Mistral has 2 new models" — whose tap opens `/settings/ai/provider/<id>` |

The banner is produced outside this feature, because `ai` ranks below
`agents` and `nudges` in the layer order: `activeAiModelWatchNudgesProvider`
(`lib/features/settings/state/`) is the [banner dock](../nudges.md)'s fourth
source. On every change of the
watch state or the provider list it has `AiModelWatchBanners.reconcile` bring
this device's rows in line: a `goalNudge` row per provider with new models,
with the id `ai_model_watch_nudge:<host>:<providerId>` under the agent id
`ai_model_watch`. Calls to `reconcile` run one after another. A row is
rewritten only when its digest — the provider and its sorted new model ids —
changes, or when it had been retired; that re-activates a banner the user had
snoozed or dismissed, and writes its provenance whole so no old quiet
deadline hides it. The same set of models never raises a live banner twice.
It goes stale seven days after it is raised — later if the user snoozes it,
as for every banner in the dock — and is retired when the models are marked
as seen or the provider is no longer watched. The rows travel with agent sync like any
other, but the host in the id means a device only ever raises, rewrites or
retires its own.

# The empty state is a first-run path, not a message

When **no providers are configured**, the body swaps to an FTUE banner, the tab
bar — on the page only; the desktop panels hide it, as everywhere — and a
no-providers card with six quick-add provider chips (Gemini, OpenAI, Anthropic,
Alibaba, oMLX, Ollama) rather than an empty list — because at that point the
useful action is connecting a provider, not filtering nothing.

Initial-load and error states render through shared loading and error components
in a `SliverFillRemaining`, so they occupy the viewport rather than collapsing the
scroll extent.

# Form components

The AI configuration forms share a small component set so the provider and model
forms have one visual language, one error-display convention and one
keyboard/screen-reader behaviour. They bridge into
[the design system](../design_system/) rather than restyling controls locally.

Every edit form — provider edit, model create/edit, inference-profile
create/edit — saves from the same sticky glass `FormBottomBar`
(`lib/features/ai/ui/settings/form_bottom_bar.dart`), never from the AppBar,
which keeps only the back arrow and title. The bar sits below the scroll view in
a `Column` wrapped in a bottom-only `SafeArea`, so the form scrolls above it
rather than behind it and Save stays reachable on long forms. Its status line
reads "no unsaved changes" or "fix errors"; Save enables only when the form is
both dirty and valid. The bar is the design system's `DesignSystemGlassStrip`
around two nested measured `DesignSystemModalActionBar`s (compact layout):
status and actions share a row while their rendered widths fit, otherwise the
actions drop below the status, and Cancel and Save stack the same way — so the
bar grows rather than pushing Save off a narrow screen in a long translation. The profile form passes `isFormValid: true` because it
validates the name and thinking model on tap instead. Provider *create* swaps in
its three-button connect footer at the same position.

Provider and model pickers reuse the shared selection rows described in
[the AI overview](overview.md#configuration-selection-ui), which is what keeps the
standalone pickers and the embedded task-agent setup flow visually identical.
