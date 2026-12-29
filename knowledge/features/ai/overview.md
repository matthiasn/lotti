---
type: Feature Module
title: AI
description: The shared inference plumbing — configuration objects, the skill/profile split, startup seeding, and the boundary against the agent runtime.
resource: ../../../lib/features/ai
tags: [ai, inference, configuration, profiles, skills]
status: stable
generated: { by: claude-code/sonnet-5.6, at: 2026-12-25T13:46:53Z }
stale_after: 2027-03-13
sources:
  - id: ai-src
    resource: ../../../lib/features/ai
    title: AI feature source
    last_modified: 2026-12-24
  - id: config
    resource: ../../../lib/classes/ai/ai_config.dart
    title: AiConfig variants
    last_modified: 2026-12-17
  - id: skills
    resource: ../../../lib/features/ai/skills/built_in_skills.dart
    title: Built-in skill registry
    last_modified: 2026-12-22
  - id: runtime-settings
    resource: ../../../lib/features/ai/model/ai_runtime_settings.dart
    title: AiRuntimeSettings
    last_modified: 2026-12-05
---

The `ai` feature is the shared AI plumbing behind skill-driven
flows, agent conversations and semantic search. It owns configuration
persistence, prompt assembly, provider routing, conversation state and
embeddings.

**It does not decide when an agent wakes or what an agent's lifecycle looks
like** — that boundary sits in [`features/agents`](../agents/).

# Startup

![Startup](diagrams/overview-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Registry"]}
  Entry["First entry view<br/>(EntryController)"] --> AIInit["aiConfigInitialization"]
  AIInit --> Tombstones["SeedTombstoneMigration"]
  Tombstones --> Renames["ModelPrepopulationService.migrateRenamedModelIds()"]
  Renames --> BackfillModels["ModelPrepopulationService.backfillNewModels()"]
  BackfillModels --> SeedProfiles["ProfileSeedingService.seedDefaults()<br/>(gated on usable providers)"]
  SeedProfiles --> UpgradeProfilesAI["ProfileSeedingService.upgradeExisting()"]
  UpgradeProfilesAI --> SummaryMigration["AudioSummaryAutomationMigration"]
  SummaryMigration --> RemoveOrphans["ProfileSeedingService.removeOrphanedDefaultSeeds()"]

  Start["App start"] --> AgentInit["agentInitialization"]
  AgentInit --> TombstonesAgain["SeedTombstoneMigration"]
  TombstonesAgain --> SeedTemplates["AgentTemplateService.seedDefaults()"]
  TombstonesAgain --> SeedProfilesAgain["ProfileSeedingService.seedDefaults()"]
  SeedTemplates --> UpgradeProfiles["ProfileSeedingService.upgradeExisting()"]
  SeedProfilesAgain --> UpgradeProfiles

  Skills["skills/built_in_skills.dart<br/>(code, not DB)"] -.read.-> Registry["skillRegistryProvider"]
```

</details>

Neither path is flag-gated. The agent path starts with the app; the config path
starts with the first entry view. Both convert the legacy seed tombstones before
seeding, and the config path skips backfill and seeding if that fails.

**Skills do not participate in seeding.** Built-in skills live as code and are
read from `skillRegistryProvider` at runtime. Writing skills for task Documents
have shipped defaults in `skills/document_skills.dart`; `DocumentSkillLibrary`
stores the user's own skills and versions of defaults as synced `AiConfig.skill`
rows. The DB-backed `SkillSeedingService` was
removed; a future skill-management feature will add a per-user override layer
rather than re-introducing seeding.

# The configuration model

`AiConfigRepository` persists provider-facing configuration in `AiConfigDb` and
syncs changes through the outbox. Device-local runtime controls use
`AiRuntimeSettingsController` and `SettingsDb` instead.

Provider API keys are included in the existing end-to-end encrypted sync
payload, but are never written to the unencrypted SQLite JSON. `AiConfigDb`
stores a stable `apiKeyStorageKey` reference and resolves the value through
platform secure storage (Keychain, Keystore, or the platform equivalent) when
loading a provider. Legacy rows containing `apiKey` are migrated lazily: the
value is written to secure storage first, then removed from the row. Migration
is retry-safe when secure storage is unavailable. Keys are scoped by world and
removed when a provider is deleted, whose tombstone carries no key. A live
provider that arrives by sync without a key keeps the key this device holds,
since an empty key on the wire usually means the sender could not read its own.
Two cases drop it: the user removed the key on purpose (`apiKeyCleared`), or the
revision moves the base URL or changes the provider kind. In the second case the key stays behind, so a peer cannot point a stored key at a host of its
choosing, and the user enters it again. A base URL must be exactly `http` or
`https` with a host and no embedded credentials (`isWellFormedInferenceBaseUrl`).
The [Lotti account's](../account.md#the-ai-it-brings) credential is the one that
never syncs: each device has a sign-in of its own.
How config revisions converge is in
[seeding and lifecycle](seeding-and-lifecycle.md#replication-across-devices).

| Object | Stored as | Used for |
|--------|-----------|----------|
| Provider | `AiConfig.inferenceProvider` | Base URL, API key, provider type |
| Model | `AiConfig.model` | Provider model id, modalities, function-calling support, whether it can think, saved thinking level |
| Prompt | `AiConfig.prompt` | Legacy/manual prompt execution |
| Profile | `AiConfig.inferenceProfile` | Capability slots for thinking,
high-end thinking, chat, transcription, audio post-processing, vision, speech,
image generation; a thinking level per slot |
| Skill | `AiConfig.skill` — built-ins **defined in code**; the user's writing skills persisted | Capability contract plus `ContextPolicy` |
| Resolved profile | `ResolvedProfile` | Runtime profile with providers hydrated from configured model ids |
| Runtime settings | `SettingsDb`, device-local | Bounded agent-wake concurrency (1–8, default 3); default task-agent wake cadence (hourly) |

## The split that matters

- **A skill** defines the instructions and how much context to inject.
- **A profile** defines which configured model/provider slot executes that
  skill. A writing skill may instead name a preferred model; without one it
  writes on the task profile's high-end model.

That split is what lets the same skill move between providers without rewriting
the prompt contract.

Agent-wake concurrency is deliberately **device-local**, because device and
provider capacity differ. `WakeOrchestrator` reads the controller through a
callback at dispatch time, so a Settings change affects new wake cycles without
rebuilding the provider graph. A missing or malformed value uses the default of
3; out-of-range values are clamped.

![The split that matters](diagrams/overview-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Orchestrator"]}
  UI["AI Settings concurrency dropdown"] --> Controller["AiRuntimeSettingsController"]
  Controller --> SettingsDb["SettingsDb<br/>device-local value"]
  Controller --> Orchestrator["WakeOrchestrator capacity callback"]
  Orchestrator --> Pool["1-8 concurrent agent wakes<br/>default 3"]
  Pool --> Runner["WakeRunner<br/>single-flight per agent"]
```

</details>

# Built-in skills

`skills/built_in_skills.dart` exposes **nine** built-in skills:

`Transcribe Audio`, `Transcribe (Task Context)`, `Analyze Image`,
`Analyze Image (Task Context)`, `Summarize Recording`, `Generate Cover Art`,
`Generate Cover Art (Flux)`, `Generate Coding Prompt`, `Generate Image Prompt`.

The two prompt skills are never run from an entry: they are writing skills of
the task's Documents (ADR 0190). The design and research prompt skills no
longer ship — a user who wants one writes it in the skill library (ADR 0191) —
and prompts they stored keep their cards under their own titles
(`retiredDesignPromptSkillId`, `retiredResearchPromptSkillId`).

Image-generation skills accept any text-bearing entry — both `JournalAudio` (via
its edited text, else its latest transcript) and `JournalEntry` — through the
same
`_resolveEntryContent` resolver.

# Configuration selection UI

Editors share two design-system selection primitives rather than owning
feature-specific modal rows:

- **`DesignSystemSelectionRow`** backs every profile, provider, model and Gemini
  thinking-mode option, giving terminal choices and drill-in rows one full-width
  anatomy with token-backed selection, hover, keyboard focus, typography,
  semantics and trailing affordances. Homogeneous options carry no inset dividers
  that could remain visible through an active row.
- **`InferenceProviderSelectionRow` / `InferenceModelSelectionRow`** back the
  provider and model drill-downs, so branded provider tiles, model accent dots,
  and default/selected markers are identical in standalone pickers and embedded
  setup flows.

![Configuration selection UI](diagrams/overview-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["ProfilePicker"]}
  Profiles["Category / template / agent creation / front chat / Daily OS"] --> ProfilePicker["InferenceProfilePickerModal or list"]
  Slots["Profile slots / document model / one-run override"] --> ModelPicker["InferenceProviderModelPickerModal"]
    Agent["Task agent setup"] --> Sheet["AgentModelSheet<br/>(shared selection rows)"]
  ModelPicker --> Providers{"provider count"}
  Providers -->|one| Models["model rows"]
  Providers -->|many| ProviderRows["provider rows"]
  ProviderRows --> Models
```

</details>

`InferenceProfilePickerModal` (and its embeddable list) renders named profiles
for category defaults, template settings, agent creation, front-agent chats and
Daily OS defaults, using the profile description as secondary text and marking
the persisted selection **without exposing internal model ids**. Task-agent
setup (`AgentModelSheet`) has its own profile page, built from the same
selection rows, with the profile's model route as secondary text.

`InferenceProviderModelPickerModal` renders model choices for profile slots,
writing-skill and document models, Daily OS overrides, system-health analysis
and per-invocation skill overrides. `AgentModelSheet` pages through the same
provider and model rows itself for task-agent overrides. With
multiple providers it drills provider → model; with one it opens the model list
directly. Its pages are `SheetPages`: opened from a field inside such a sheet
(the New document sheet), they slide in as that sheet's next pages. `selectedModelId` identifies the active choice while `defaultModelId`
independently marks the profile default. Callers needing an explicit
confirmation even with a single compatible model pass
`autoSelectSingleCandidate: false` — Daily OS does, so a single configured
provider/model is still an informed choice.

All standalone pickers use the adaptive Wolt modal helper: compact layouts get a
bottom sheet, wide layouts a dialog, with no change to content or selection
behaviour. Embeddable list bodies let larger flows reuse the same rows without a
modal on top of a modal.

Closed fields use `SettingsPickerField`. Async consumers retain their last
rendered values during background reloads, so a provider refresh never replaces
an established picker with a full loading shell.

# Concepts

* [Execution paths](execution-paths.md) - the legacy prompt path, the skill/profile path, the category consent gate, and per-invocation overrides.
* [Profile resolution](profile-resolution.md) - which profile drives a run, pinning, and the fail-closed locality check.
* [Provider routing](provider-routing.md) - the routing table, per-provider specifics, audio transcoding, and local HTTP transcription.
* [Conversations and tool calling](conversations-and-tools.md) - the reusable multi-turn loop.
* [Seeding and config lifecycle](seeding-and-lifecycle.md) - gated seeds, soft deletes, and migration-safe upgrades.
* [Embeddings and semantic search](embeddings-and-search.md) - local vector search over ObjectBox shards.
* [Work attribution](attribution.md) - how every inference call becomes an auditable, costed record.
* [Activity visualization](activity-visualization.md) - the shader-driven AI activity surfaces.
* [Model evaluation](model-evaluation.md) - the eval harnesses and what they established about production routing.

# Sharp edges

- **The prompt system's code coexists with the skill/profile system.** Stored
  prompts and their runner remain, but no menu starts a new prompt run.
- **Automatic profile-driven handling covers transcription, recording summaries
  and image analysis.** The direct path covers considerably more.
- **Image generation is implemented only for Gemini, Alibaba and Melious.**
- **Data residency is not enforced by code**, apart from the synced-audio
  trigger, which refuses a profile with a non-local provider type. Request
  destinations are whatever
  `baseUrl` the selected provider carries.

# Reading guide

`lib/classes/ai/ai_config.dart` → `repository/ai_config_repository.dart` →
`state/ai_config_initialization.dart` → `util/profile_seeding_service.dart` →
`skills/built_in_skills.dart` → `util/profile_resolver.dart` →
`services/profile_automation_service.dart` →
`services/skill_inference_runner.dart` → `helpers/skill_prompt_builder.dart` →
`conversation/` → `repository/cloud_inference_repository.dart` →
`service/embedding_service.dart` → `repository/vector_search_repository.dart`.

`ui/settings/` holds the provider and model editors and `DocumentSkillEditPage`
for writing skills; `ui/` holds the inference-profile editors. **There is no
prompt editor page, and the automation built-ins have no editor.**
