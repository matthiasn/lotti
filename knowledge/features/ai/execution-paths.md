---
type: Feature Module
title: AI execution paths
description: The legacy prompt path, the skill/profile path, the category consent gate that stops silent token spend, per-invocation model overrides, and the decline log that makes a no-op diagnosable.
resource: ../../../lib/features/ai/services/skill_inference_runner.dart
tags: [ai, skills, automation, consent, overrides, diagnostics]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-11-01T21:00:00Z }
stale_after: 2027-01-31
sources:
  - id: runner
    resource: ../../../lib/features/ai/services/skill_inference_runner.dart
    title: SkillInferenceRunner
    last_modified: 2026-10-08
  - id: recording-context
    resource: ../../../lib/features/ai/repository/recording_context_resolver.dart
    title: RecordingContextResolver — what frames a recording's post-processing
    last_modified: 2026-10-08
  - id: auto-trigger
    resource: ../../../lib/features/speech/helpers/automatic_prompt_trigger.dart
    title: AutomaticPromptTrigger
    last_modified: 2026-10-04
  - id: transcription-model
    resource: ../../../specs/tla/TranscriptionRun.tla
    title: TranscriptionRun TLA+ model
    last_modified: 2026-10-08
  - id: skill-modal
    resource: ../../../lib/features/ai/ui/unified_ai_skills_modal.dart
    title: Unified AI skills modal
    last_modified: 2026-10-06
  - id: image-selector
    resource: ../../../lib/features/ai/ui/image_generation/reference_image_selection_widget.dart
    title: Shared reference-image selector
    last_modified: 2026-09-05
  - id: automation
    resource: ../../../lib/features/ai/services/profile_automation_service.dart
    title: ProfileAutomationService
    last_modified: 2026-10-08
  - id: prompt-builder
    resource: ../../../lib/features/ai/helpers/skill_prompt_builder.dart
    title: SkillPromptBuilder
    last_modified: 2026-10-08
  - id: unified
    resource: ../../../lib/features/ai/repository/unified_ai_inference_repository.dart
    title: UnifiedAiInferenceRepository (legacy prompt path)
    last_modified: 2026-10-06
  - id: image-paths
    resource: ../../../lib/utils/image_utils.dart
    title: Journal image path resolution
    last_modified: 2026-08-15
  - id: trigger
    resource: ../../../lib/features/ai/state/skill_trigger_providers.dart
    title: triggerSkillProvider and the skill filter
    last_modified: 2026-10-08
  - id: automation-resolver
    resource: ../../../lib/features/ai/helpers/profile_automation_resolver.dart
    title: ProfileAutomationResolver — resolveForSubject and the fallbacks
    last_modified: 2026-10-08
  - id: synced-dispatcher
    resource: ../../../lib/features/sync/services/synced_audio_inference_dispatcher.dart
    title: SyncedAudioInferenceDispatcher
    last_modified: 2026-10-04
---

# Two systems coexist

The older **prompt path** is driven by `AiConfig.prompt`; the newer
**skill/profile path** is built around `AiConfig.skill`,
`AiConfig.inferenceProfile`, `ProfileResolver` and `SkillInferenceRunner`. Both
are live.

## Legacy prompt path

![Legacy prompt path](diagrams/execution-paths-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant UI as UI
  participant Controller as UnifiedAiController
  participant Repo as UnifiedAiInferenceRepository
  participant Builder as PromptBuilderHelper
  participant Route as CloudInferenceRepository
  participant Store as Journal or AiResponseEntry

  UI->>Controller: triggerNewInferenceProvider(entityId, promptId) → runInference(linkedEntityId)
  Controller->>Repo: runInference(promptConfig, entityId)
  Repo->>Builder: build prompt inputs
  Builder-->>Repo: system and user message parts
  Repo->>Route: generate / generateWithAudio / generateWithImages
  Route-->>Repo: streamed chunks
  Repo->>Store: update entity or create AiResponseEntry
```

</details>

`AiResponseType.taskSummary` and `AiResponseType.checklistUpdates` are
**deprecated**, kept only for persistence compatibility. A prompt is a task
document now (ADR 0190), written by `SkillInferenceRunner.generateTaskDocument`;
prompts older builds stored as AI responses keep their cards. A document
version the user wrote by hand is described afterwards by
`SkillInferenceRunner.summarizeTaskDocument`, with the profile's thinking
model, where the task's category has automatic inference on ([Task documents](../documents.md#describing-a-hand-written-version)).
`UnifiedAiInferenceRepository.runInference` skips prompts of those types and of
`AiResponseType.imageGeneration`, whose prompt path the cover-art skill replaced
(`isLegacyType`).

## Skill/profile path

Two entry styles, with deliberately different reach:

| Entry | Covers |
|-------|--------|
| **Automatic** — `ProfileAutomationService` | `tryTranscribe()`, `tryAnalyzeImage()` and `trySummarizeAudio()` only |
| **Direct** — `triggerSkillProvider` | transcription, image analysis, audio summary, image generation |

The popup offers no prompt skill: `availableSkillsForEntityProvider` keeps only
the four types above, and a `promptGeneration` or `imagePromptGeneration` skill
that reaches `triggerSkillProvider` anyway throws, logged, and starts no run.
When the caller passes no parent task id, `triggerSkillProvider` recovers one
from the entry-link graph, preferring entry → task links and falling back to
task → entry child links.

The selector grid is driven only by `ReferenceImageSelectionState.availableImages`:
directly linked `JournalImage` records first, then de-duplicated cover art from
linked tasks. The selection limit changes which of those records can be toggled;
it never pads the grid with empty slots. Each cell clips its stack to the rounded
tile and decodes the source through a device-pixel-ratio-sized
`CoverResizeImage` instead of allocating the full photo or screenshot as an iOS
texture. The decoder preserves the source aspect ratio and sizes the shorter
edge for the square tile, so `BoxFit.cover` crops excess pixels without
magnifying a fit-sized wide or tall thumbnail. The longer decoded edge is capped
at 4096 pixels so scrolling screenshots and other extreme aspect ratios cannot
reintroduce an oversized texture through proportional scaling.

Both inference paths read `JournalImage` bytes only from the canonical location
inside the app documents directory. This containment boundary deliberately does
not use the display resolver's compatibility fallback: screenshots written by
the legacy missing-separator bug can remain visible inline from their old
sibling directory, but are not sent to an AI provider until the user runs
Settings → Advanced → Maintenance → **Repair screenshot storage**. The repair
copies and verifies the bytes, updates the entry, and removes the legacy source
only after persistence succeeds; see [persistence](../../architecture/persistence.md#journal-image-paths-and-screenshot-repair).

![Skill/profile path](diagrams/execution-paths-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Runner"]}
  Trigger["Subject-linked entity or skill trigger"] --> Mode{"How was it started?"}

  Mode -->|automatic| Gate{"Category automatic<br/>inference switched on?"}
  Mode -->|direct skill| Direct["triggerSkillProvider"]

  Gate -->|no| Stop["Not handled — no inference"]
  Gate -->|yes| Auto["ProfileAutomationService"]

  Auto --> Resolve["ProfileAutomationResolver.resolveForSubject()"]
  Resolve --> Match["Find exactly one automate=true skill assignment<br/>with the matching model slot populated"]
  Match --> Runner["SkillInferenceRunner"]
  Match -->|no match| Inherited["resolveAutomationFallbacks():<br/>subject's profileId, then category.defaultProfileId"]
  Inherited --> Match2["Same per-capability match"]
  Match2 --> Runner
  Match -->|ambiguous| Walked{"Transcription?"}
  Match2 -->|no match or ambiguous| Walked
  Walked -->|no| Stop
  Walked -->|yes| TxProfile["Transcription profile for the subject: agent's, own, category's, else Settings default<br/>(also behind the gate)"]
  TxProfile --> Runner
  TxProfile -->|none owns a slot| Stop

  Direct --> LinkTask["Resolve task id from caller or link graph"]
  LinkTask -->|task| ResolveDirect["ProfileAutomationResolver.resolveForSubject(task)"]
  LinkTask -->|"no task, summary of a goal's, person's, project's or event's recording"| SubjectRule["resolveTranscriptionProfile(subject, category)<br/>the profile that transcribed it"]
  SubjectRule --> Runner
  SubjectRule -->|none owns a slot| ResolveCategory
  LinkTask -->|"no task, not transcription"| ResolveCategory["ProfileAutomationResolver.resolveForCategory()<br/>when the entry has a category"]
  LinkTask -->|"no task, transcription"| DirectFallback["resolveTranscriptionFallback(subject, category)<br/>the transcription profile, or nothing (no gate)"]
  ResolveDirect --> Runner
  ResolveCategory --> Runner
  ResolveDirect -->|transcription without a transcription slot| DirectFallback
  ResolveDirect -->|audio summary without a profile| DefaultProfile["resolveDefaultProfile()"]
  ResolveCategory -->|audio summary without a profile| DefaultProfile
  DirectFallback --> Runner
  DefaultProfile --> Runner

  Runner --> Prompt["SkillPromptBuilder"]
  Prompt --> Route["CloudInferenceRepository"]
  Route --> Persist["Journal entity or AiResponseEntry persistence"]
```

</details>

# The category consent gate

Every automatic entry point of `ProfileAutomationService` — `tryTranscribe`,
`tryAnalyzeImage`, `trySummarizeAudio`, and the `hasAutomatedSkillType`
affordance check — first asks whether the category of the subject the entry
belongs to has `CategoryDefinition.automaticInferenceEnabled` switched on
(`automaticInferenceEnabledEffective`; a subject with no category reads as off).
**Nothing else in the chain runs until it says yes.**

This exists because **selecting a profile is not consent.** Every seeded default
profile ships `automate: true` skill assignments, so binding a profile to a
category used to silently start transcribing audio and analysing images. The flag
is nullable and an absent value means **off** — including for categories that
already had a profile before the switch existed — so no install starts spending
tokens on its own after an upgrade.

**On the automatic path the transcription fallbacks sit behind the same
gate.** When no automated skill owns transcription, the service takes the
[transcription profile](profile-resolution.md#the-transcription-profile) for
the subject — its agent's profile, its own, its category's, else the Settings
default, whichever first owns a transcription slot; when none can, nothing
transcribes. Leaving it
ungated would have preserved exactly the behaviour the
switch is meant to make explicit. The gesture paths — `requestTranscription`,
`canTranscribeOnRequest` and `resolveTranscriptionFallback`, which
`triggerSkillProvider` uses for every task-less recording and when a task's
profile owns no transcription slot — reach the same chain without the gate,
because a gesture is its own consent. A goal check-in in no category is
declined by the gate and handed to the trigger by `AutomaticPromptTrigger`,
under the goal agent's automatic-updates switch, so this is the path that
must ask the goal agent's profile first.

[Inference backfill](inference-backfill.md#the-consent-gate) asks the same
question twice: when it offers a suggestion, through `hasAutomatedSkillType`,
and again when an accepted one runs, through `tryAnalyzeImage`,
`tryTranscribe` or `trySummarizeAudio` — the last being the standalone
counterpart of the summary that follows an automated transcription.

Automatic paths outside this service decide consent on their own. The GitHub
feature's pull request summaries check the automatic-inference switch of the
category of the task that holds the pull request before resolving its agent's
profile ([GitHub pull requests](../github.md#pull-request-summaries)). The
synced-audio dispatcher (`SyncedAudioInferenceDispatcher`) never asks the
category switch: it transcribes a synced recording only on the host the task's
profile is pinned to (`pinnedHostId`), when that profile is local and owns
exactly one automated transcription skill, and it hands that assignment to the
runner. A goal check-in, which has no category, is decided by its goal agent's
automatic-updates switch (null reads as on) in `AutomaticPromptTrigger` once
`tryTranscribe` declines; switched off, the decline is recorded as a visible
failed transcription through `recordTranscriptionDecline`.

The settings switch is offered whenever anything it governs could run
(`categoryAutomationAvailableProvider`): the category's profile carries
automated skills, that profile resolves (its transcription slot transcribes,
its thinking model summarises the category's pull requests), or the Settings
default resolves. It is also offered whenever it is on, so automation
consented to earlier can always be switched off.

Past the gate the automatic branch is intentionally strict:

- It handles a skill type only when **exactly one** automated assignment matches.
- Multiple automated skills of the same type make the profile **ambiguous** and
  *end the profile walk* rather than moving on, because guessing between two
  deliberate assignments is worse than doing nothing. For transcription the
  transcription profile still runs after an ambiguous walk, exactly as after a
  walk with no match.
- The resolved profile must expose the required model slot for that skill type.
- The per-recording `enableSpeechRecognition: false` opt-out wins independently
  of the category switch.

# Reading the log when nothing happened

The service declines silently in several independent places, and the caller only
ever reports the generic "profile automation did not handle X". Every decline
therefore names itself under `LogDomain.ai` via `DomainLogger` (ids sanitized
through `DomainLogger.sanitizeId`). Grep the sub-domain to find which gate
rejected a recording or an image:

| subDomain | what declined |
|---|---|
| `perRecordingOptOut` | the user unticked speech recognition for that one clip |
| `categoryGate` | the category's `automaticInferenceEnabled` is off, or no lookup is wired |
| `profileResolution` | no profile resolved, or the whole walk finished without a match (reports how many profiles it tried) |
| `skillMatch` | an assignment's skill config is missing, the profile's model slot for that type is empty or unresolvable, or two skills of the same type made it ambiguous |
| `transcriptionProfile` | the profile walk found nothing **and** no tier of the transcription profile — the subject's agent or own profile, the category's, the Settings default — owns a transcription slot; nothing transcribes |
| `resolved` | it *did* run — names the skill and whether it came from the subject-linked or an inherited profile, or names the transcription profile by sanitized id when no automated skill owned the run |

`resolved` is not decoration: a run against the wrong profile is as opaque as no
run at all.

Two rules keep these lines trustworthy:

- **Only the run paths write.** `hasAutomatedSkillType` and
  `canTranscribeOnRequest` are capability probes evaluated during a
  widget build, so they walk the same resolution with
  `_CallIntent.probe` and log nothing. Otherwise rendering a checkbox would
  manufacture a `resolved` record, and every rebuild would repeat the declines
  until the decision belonging to the actual recording was buried. Nothing is
  lost — `automatic_prompt_trigger` calls the run path whether or not the
  checkbox is visible.
- **No user-authored text.** Model rows are identified by sanitized config id
  plus provider *type*, never `providerModelId` or `name` — both are free-text
  fields that can carry private hostnames, deployment names or filesystem paths
  into an exportable log.

The trigger helpers add the outer bookends (`triggerAutomaticPrompts`,
`triggerAutomaticImageAnalysis`), including the "no linked subject" early return
that happens before this service is reached. An image's subject defaults to its
linked task.

# The per-capability profile walk

`resolveForSubject` answers *which profile drives this subject's agent* — a
task's, a project's or a person's — falling back to the subject's own inherited
`profileId` when no agent path resolves. That is the right question for the
thinking route and the **wrong** one for automated capabilities, so
`ProfileAutomationService` asks it per capability and walks further when the
answer does not own the one it needs:

1. `resolveForSubject(subjectId)` — the agent's profile, else the subject's own
   `profileId`.
2. `resolveAutomationFallbacks(subjectId)` — the subject's own inherited
   `profileId`, then the owning category's `defaultProfileId`, de-duplicated by
   profile id; a profile that cannot be loaded is skipped (only reached when
   step 1 produced no match).

Each candidate must both automate the skill type **and** have the matching model
slot populated, so a profile deliberately chosen for a task still wins every
capability it does own, and only the missing one falls through.

**Why the walk exists:** picking a thinking model by hand resolves the task to a
bare model route. `ProfileResolver.resolveSetup` returns setup details whose
`ResolvedProfile` carries a thinking model and nothing else — no capability slots, no
`skillAssignments` — whenever `AgentInferenceSetup` has a
`thinkingModelOverrideId` and no `baseProfileId`. Treating that as the last word
switched the category's automatic transcription and image analysis off *as a side
effect of a model choice*, and no later model change brought them back, because
`updateAgentThinkingModelOverride` copies the same null `baseProfileId` forward
every time. The same hole opened for a task created before its category had a
default profile, whose `task.data.profileId` is null.

# Persistence by skill type

| Skill type | Result |
|------------|--------|
| Transcription | Appends to `JournalAudio.transcripts` and sets `entryText` (see [saving a transcript](#saving-a-transcript)), then runs the audio summary that follows it (see below). A speech-to-text engine's transcript is stored as heard; the summary call proposes corrections, and while one is undecided no summary is stored ([speech dictionary](../speech/dictionary.md#correcting-a-speech-to-text-transcript)) |
| Audio summary | Creates an `AiResponseEntry` linked from the `JournalAudio`, carrying `oneLiner` / `tldr` on `AiResponseData` plus the full markdown in `response` — **one per run**, newest wins |
| Image analysis | Creates an `AiResponseEntry` linked from the `JournalImage` — **one per run**, so an image accumulates multiple analyses (a brief summary, a full OCR extraction), distinguished by model. Carries `oneLiner` / `tldr` when the vision model can call tools (see below) |
| Prompt generation, image-prompt generation | No longer run from an entry: a prompt is a task document (ADR 0190). A prompt an older build stored is an `AiResponseEntry` linked to its parent task **and** back to the source audio/text entry (or to the source entry alone when no task resolved), and keeps its card |
| Image generation | Imports the generated image, sets it as task cover art, then triggers automatic image analysis on it |

## Saving a transcript

Every route to a skill transcription — the automatic trigger when a recording
stops, the AI popup and the timelines' Retry through `triggerSkillProvider`
(which a goal check-in also takes), the synced-audio dispatcher on a pinned
host, the relationship check-in service, and an accepted backfill suggestion
through `InferenceBackfillQueue` — ends in
`SkillInferenceRunner.runTranscription`. Daily OS capture does not: it
transcribes through `AudioTranscriptionService` ([batch
transcription](batch-transcription.md)). Six rules hold the run together, each
pinned by a switch in the `TranscriptionRun` TLA+ model
([specs/tla/README.md](../../../specs/tla/README.md)):

- **One run per recording on a device.** `EntryRuns`
  (`transcriptionRunsProvider`, outside the runner because the runner's provider
  is rebuilt with its dependencies) keys the run by audio id. A request while one
  is in flight joins it: no second paid inference, no second transcript or
  summary, and the joiner's `onError` fires with the run's failure. The joiner's
  own model override, known terms and linked task id are not used. The model is
  resolved inside the run, so the request that registers first is the one whose
  model is used. When neither the override nor the profile yields a
  transcription provider and model, the run logs a warning and returns without a
  status or an `onError`; `triggerSkillProvider` and the synced-audio dispatcher
  decline such a profile before calling the runner.
- **The write is guarded and checked.** The transcript is appended to the
  history of a fresh re-read, and
  `JournalRepository.updateJournalEntity(onlyIfUnchanged: true)` applies it only
  while the stored row is still that re-read's version: an edit stored in
  between — synced, or typed on this device — refuses the write instead of
  being overwritten. The call returns `false` on a refusal and when it threw and
  logged. The runner re-reads and tries again, up to three attempts, and then
  fails the run: status `error`, `onError`, and no attribution finalized as
  succeeded (the in-memory session is left unfinalized, as a failed image
  analysis leaves its own).
- **A transcript is saved once.** A write can be stored and still return
  `false`, when a step after the commit throws. Every re-read — including one
  after the last attempt — first looks for the transcript's id; once it is
  there the transcript counts as saved, and is neither appended again nor
  reported lost.
- **An edit made during the run wins.** When the re-read text differs from the
  text at the run's first read, it is kept and the transcript only joins the
  history. Re-transcribing text that was there *before* the run replaces it, as
  the user asked; earlier transcripts stay in the history, typed corrections do
  not.
- **The words as heard show at once, and no run replaces them.** A
  speech-to-text transcript sets the text like any other
  ([ADR 0168](../../../docs/adr/0168-a-stopped-recording-shows-its-words-at-once.md)),
  so the reader has the words while the summary runs. The corrections it
  reports are stored beside the transcript as proposals
  ([ADR 0202](../../../docs/adr/0202-the-user-decides-each-transcript-correction.md)),
  only while the text is still what the transcript's write left, guarded with
  `onlyIfUnchanged: true`. A refused write is re-read and tried again, up to
  three attempts; one that never lands is logged, not thrown. An empty text
  gets the words as heard.
- **Follow-ups need a saved transcript.** The audio summary runs only after a
  successful run, and `AutomaticPromptTrigger` nudges the subject's agent only
  when no `onError` fired and no correction waits for the user. The synced-audio dispatcher already nudged only when
  the transcript count grew; the check-in service reads the words back.

![Saving a transcript](diagrams/execution-paths-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Saved"]}
  [*] --> Joined: a run of this audio is in flight
  [*] --> Inferring: first read, status running
  Joined --> [*]: the run's outcome, onError on failure
  Inferring --> Failed: provider error, or an empty response
  Inferring --> Saving: usage recorded
  Saving --> Saving: write refused or threw, re-read (up to 3 attempts)
  Saving --> Failed: disappeared, or attempts used up and no transcript stored
  Saving --> Saved: write applied, or the re-read holds the transcript
  Saved --> [*]: status idle, no post-processing follows, caller nudges its agent
  Saved --> Summary: status idle, post-processing follows
  Summary --> [*]: nothing to correct, summary stored, caller nudges its agent
  Summary --> Holding: corrections proposed, summary dropped
  Holding --> Holding: write refused, re-read (up to 3 attempts)
  Holding --> Review: proposals stored, no nudge
  Holding --> Summary: edited since, summarized again without the dictionary
  Review --> Summary: the user decided the last one
  Failed --> [*]: status error, onError, no summary, no nudge
```

</details>

## Audio summaries

`SkillInferenceRunner.runAudioSummary` summarizes a recording's transcript in
three tiers. It hangs off the **end of `runTranscription`**
(`_audioSummaryFollowUp`, `_runFollowUpSummary`) rather than off each of that
method's callers, so
every route that produces a transcript — automatic recording trigger, synced-audio
dispatcher, manual picker and Retry, relationship and goal check-ins — gets the
same follow-up exactly once, and only after the transcript was saved.

The gates, all deliberate:

- **A profile that switched the summary off gets none**, on any transcriber:
  an audio-summary assignment with `automate: false` is the profile form's
  "Summarize Recording" switch turned off. On a speech-to-text engine that
  also drops the corrections riding on the summary, so none are proposed. A profile with no summary assignment at all follows the gates below.
- **Every other speech-to-text transcription is post-processed**, however the run
  started and whatever the recording belongs to — the AI menu, a category's
  automation, the synced-audio dispatcher, an inference backfill, a person or
  goal check-in, a standalone voice note, plain skill or task-context skill.
  Such an engine cannot read the speech dictionary or the recording's
  context, so the check against them (the composite step) is part of
  transcribing at all, not a second action. An automated run uses the
  profile's automated audio summary assignment when there is one and
  otherwise the built-in summary, attributed to the automation that started
  it.
- **The post-processing model must be able to call tools.** The summary
  publishes through a pinned tool call, on the profile's audio
  post-processing model or, without one, its thinking model (see below). A
  model that cannot call tools schedules no summary, and no correction
  follows the transcript's text.
- **A multimodal transcription** — a model that read the dictionary and the
  context in its own prompt — chains the summary only when it was automated,
  which a non-null `AutomationResult.skillAssignment` records, **and** the
  profile assigns the summary skill with `automate: true` (the
  already-resolved profile is reused rather than walked again). That
  assignment is the profile form's "Summarize Recording" switch
  (`InferenceProfileForm`), on for a new profile; before the switch existed
  the form wrote it off on every save, which is why
  `AudioSummaryAutomationMigration` switches it back on once per device. `ProfileAutomationService`'s gated paths and the synced-audio dispatcher set
  the assignment; the manual picker, the check-in service and a goal check-in
  through `triggerSkillProvider` do not, because a gesture is its own consent
  and covers the transcription asked for, not a second call.
  `requestTranscription` also returns the matched assignment, without the
  category check, and has no caller.

- **Failures never propagate.** The transcript is already persisted and is the
  valuable artifact; letting a summary failure reach `_withStatusTracking`
  would mark the transcription run as `error` and invite a retry that
  re-transcribes audio that transcribed fine.

**What frames it.** `RecordingContextResolver` finds the recording's subject:
the task in `linkedTaskId`, else the entity that links to the recording — a
task, a person (directly, or through a check-in's `relationshipId`), a goal,
a project or an event, in that order. The subject is a value of its own;
`linkedTaskId` stays a task id, because it also feeds task JSON, attribution
and the task's stale notification. The frame is the subject's header (a
task's title and language; a person's name, nickname and language; a goal's
title and statement; a project's or event's title) and the current report of
the newest agent linked to it — a goal's only when written for its active
spec version (`provenance.specVersionId == GoalData.specVersionId`). With no
subject the dictionary alone frames the corrections, and the summary is of the
recording on its own. A check-in's expected names (`knownTerms`) join the
corrections as entries that are proposed but never learned
(`withKnownTerms`); they replace the separate thinking-model name pass
check-ins once had.

**Reaching it by hand.** `SkillType.audioSummary` is offered from the AI popup
on every recording, task-linked or not: it is the backfill path for
recordings that predate the feature, the way to refresh a stale snapshot, and
the recovery for a recording whose post-processing never finished (it fills
the empty text, below). A goal's or person's check-in, like a project's or
event's recording, is summarized on the profile that transcribed it
(`resolveTranscriptionProfile`), so a summary that waited for corrections does
not move to another provider. A recording that no such profile, task or
category reaches is summarized on the device's Settings default, so the offer is never one the trigger then declines. `triggerSkillProvider` lets the recording's
transcription and summary skills through without a task even when their
policy is `fullTask` — a goal check-in transcribes with the task-context
skill — while every other `fullTask` skill still needs one.
Two properties are contract rather than detail:

- **The tiers come back through a tool call, never a parser.** The skill
  sends `recordingSummaryTool` — `entrySummaryTool`'s three tiers plus the
  speech dictionary corrections — with `toolChoice` fixed to it for every model that
  honours a pinned choice — `recordingSummaryToolChoiceFor` (through
  `forcedToolChoiceFor`) omits it for the DeepSeek family, which answers a pinned choice with the call written as
  `<｜DSML｜ invoke …>` prose and an empty `tool_calls`, losing the summary
  outright; the single-tool list is what steers those. DeepSeek can also
  deliver the call in fragments: the name with empty arguments, then nameless
  pieces of the JSON — as `"name": ""` stream deltas, or as extra entries in a
  non-streamed Melious `tool_calls` list. `ToolCallAccumulator` and the Melious
  parser both treat a nameless piece as a continuation of its call, never as a
  call of its own; read the other way, the reason reads
  `model called [<unnamed>, …] but not publish_recording_summary`. `parseRecordingSummaryToolCall`
  decodes typed arguments — the tiers through `parseEntrySummaryToolCall`, the
  same shape the agents' `update_report` uses, and the corrections best effort,
  so a missing or malformed list is no correction. A rejected call (no tool call, wrong tool,
  a tier missing, not a string or empty) buys exactly one forced retry, whose
  tokens are merged with the first attempt's so a model that needed prompting
  twice is not billed as if it needed one. The one-liner's length is not
  checked: the schema asks for one under `entrySummaryOneLinerTargetChars`,
  and a longer one is persisted as it came. A cap once rejected the whole
  call — and with it the summary and the corrections — over a label
  the collapsed card ellipsizes anyway, and some thinking models overshoot it
  routinely.
- **It runs on the profile's audio post-processing slot**
  (`audioPostProcessingModelId`), and without one on its thinking slot — the
  same model as the task agent. The separate slot exists because the model
  that writes the best corrections and summaries is not necessarily the one
  that runs agents best, and changing the agents' model to fix one must not
  degrade the other. Neither choice is about cost: the inference-profile form
  filters both pickers to `supportsFunctionCalling` models and requires the
  thinking slot, so whichever resolves can call a tool. An explicit
  per-run `overrideModelId` still wins over both. A post-processing model
  that is set but does not resolve on this device
  (`audioPostProcessingModelUnavailable`) fails the step through its status
  tracking instead of falling back to thinking — whatever that thinking
  model can do, so the follow-up's tool gate does not judge it either: the
  transcript gets no proposals, and the error is shown on the recording
  and its task. The
  resolve-time `supportsFunctionCalling` check in `runAudioSummary` is an
  assertion for programmatically-seeded profiles and wrong capability flags,
  not a fallback path.

Transcripts are sent **whole**. There is no input ceiling and no truncation: a
transcript too large for the model's context fails the call, and the failure
path above already covers it. Transcripts under `_audioSummaryMinChars` are
skipped instead — a summary of a one-sentence note would spend a call to restate
the collapsed card's existing fallback — except a speech-to-text transcript
that dictionary terms reach, which is still worth checking.

A recording with an undecided correction is not summarized at all
([the life of a correction](../speech/dictionary.md#the-life-of-a-correction)):
the run ends without a model call, and the last decision starts it again.

**Everything else in the prompt is bounded.** Besides the recording's own text
it carries its subject's header and current report (for a task,
`TaskSummaryResolver.resolve(fullReport: true)`), under headings named for the
subject (`**Goal Context:**`, `**Relationship Briefing:**`, …), and the speech
dictionary entries that reach the recording — never the subject's log, which
holds every other recording's transcript, nor a task's linked tasks: both grow
without limit.

The collapsed audio card reads the newest summary's `oneLiner`
(`audioSummaryOneLiner`), falling back to `audioEntryOneLiner`'s transcript
preview when there is none — not yet summarized, too short, no task, or synced
from a client predating the tiers.

The two sources are clamped differently, because they are different things. A
**summary** gets up to five lines: at phone width one line left the reader with
a first clause and an ellipsis, which is the opposite of what condensing an
hour of notes is for, and five lines are still a fraction of the transcript the
collapsed state folds away. The **transcript fallback** stays at one line.

Inside an open recording on a task, `NestedAiResponsesWidget` uses compact
rows for audio summaries and generated prompts. Each summary leads with its
own one-liner, or the localized job name if missing. A prompt leads with its
brief and keeps its copy action. Each row opens directly to the full response
and attribution. Response IDs keep each choice with its own result as newer
ones arrive. The task ownership filter still applies to coding prompts.
Elsewhere, a collapsible `AiResponseSummary` with a `tldr` starts with that
short version regardless of body length.

## Tiered image analysis

**One analysis per image on a device.** `imageAnalysisRunsProvider` keys the
run by image id, in an `EntryRuns` registry of its own — the same mechanism
transcription uses: the
automatic import trigger, the AI popup and an accepted
[backfill suggestion](inference-backfill.md) all end in `runImageAnalysis`,
and none of them can see the others' run until after their own awaits. A
request while an analysis is in flight joins it — no second vision call, no
second `AiResponseEntry` — and its own model override is not used. Before
this, an import followed by a tap in the AI popup analysed the picture twice.

Image analysis publishes the same three tiers through the same
`entrySummaryTool`, with two differences from the audio path that both follow
from analysis being the older, load-bearing artifact:

- **Tiers are conditional on the model.** They are requested only when the
  resolved vision model's `supportsFunctionCalling` is true and the provider's
  image route supports tools. Many capable
  vision models cannot call tools, and this skill shipped on a free-text
  contract long before the tiers existed — so tool support *upgrades* the
  output rather than gating it. Without it, no tool is attached, no tier
  instruction is appended (`SkillPromptBuilder`'s `requestTieredSummary`), and
  the result is byte-for-byte what it is today.
- **Invalid shorter tiers do not discard a valid analysis or trigger a retry.**
  If full tier validation fails, `parseEntrySummaryToolBody` recovers the
  non-empty string `summary` from the first matching tool call's JSON object.
  It saves that body without `oneLiner` or `tldr`. If the tool body is also
  invalid or absent, streamed prose is the fallback. With neither a valid tool
  body nor non-empty prose, the run fails as an empty analysis. Audio summaries
  continue to require all three tiers and retry failed validation.

The tool's valid `summary` argument takes precedence over streamed prose,
whether all tiers validated or only the body was recovered. The consumption
record hashes that same body before it is persisted, preserving provenance.

The collapsed image card leads with a **thumbnail**, not a text line: an
image's payload is the picture, so collapsing it to text alone would be harder
to place than the card it replaced — the reverse of audio, where the verbose
transcript is what the user wanted out of the way. The label prefers
`imageAnalysisOneLiner` and falls back to the image's own `entryText`, which is
both where the legacy analysis path appends and where a user's caption lives.
With neither, the thumbnail stands alone.

Which of those two wrote the line decides nothing about attribution, because
the row does not decide it: the collapsed preview carries the same
`AiAttributionSummary` pill (`asPill: true`) the expanded image entry already
carries, reading `JournalImage.data.aiAttribution` and falling back to
`aiAttributionForArtifactProvider`. It names the model from the **consumption
record** — `providerModelId`, the wire id the request actually went out with —
alongside the cost, energy and carbon of the work, and taps through to every
interaction behind it. A photo with no AI work behind it renders nothing,
because the widget hides itself.

That is deliberately not a second, cheaper attribution line. `AiResponseData.model`
stores the wire id rather than the config row's id, so a lookup by row id
resolves nothing for a generated or user-created model, and a second
`providerModelId` served by another provider cannot be told apart at all — the
consumption record already holds both, which is why the pill is the one that
knows.

Images still default to **expanded**; only audio reads a null `collapsed` as
collapsed. The row renders whenever a user collapses an image themselves.

Image analyses render through `AiResponseSummary` on `AiResponseCard`
(`lib/features/ai/ui/ai_response_card.dart`), a tinted, non-elevated AI
surface — the report-card colour family without its accent-blended fill and
badges. Generated coding and image prompts (`GeneratedPromptCard`) render on
the same card with their title, copy and expand actions as its header in the
`aiCard` accent, so every AI response in an entry reads as the same kind of
output. Expanded, the full prompt's Copy button has the read-aloud control
beside it — a `readAloud` slot the journal hosts fill, since the voice ranks
above `ai` (see [which voice speaks](../tts.md#which-voice-speaks)); the card owns the tint, the Show more/Show less toggle and the
attribution caption. A response shown as its own entry — the faded
`fadeOut` preview, e.g. a coding prompt linked to a task — renders with
`framed: false`: the same accent and body colours, no tint, border or inset,
because the entry card already frames it. In the full card layout, a
summary, analysis or transcription opens with a row naming its job in the
accent (*Summary*, *Image analysis*), the way a generated prompt opens with its
title, and every card fills the entry's width so siblings share both edges.
A prompt's copy and expand controls sit in the framed card's top trailing
corner (`AiResponseCard.headerActions`), over the inset rather than in the
title row, so its title starts level with a summary's above or below it;
unframed, where there is no inset, they ride in the row.
Long analyses (full OCR) without a short version start with a Show more
toggle and the attribution caption. Running text is capped at the
reading measure (`kProseMeasureWidth`) inside the full-width card.

The body goes through `AgentMarkdownView`, so an analysis nested in an image or
audio entry card sits at the editor's own `body.bodySmall` measure with the
editor's heading mapping, instead of inheriting whatever the ambient theme
would hand raw `GptMarkdown` — a nested analysis must not read louder than the
entry text it belongs to. The collapsed TLDR goes through the same view at the
same measure — it is model-written markdown too, as on the agent report card —
with `subordinateHeadings` set, so a stray `#` in two sentences renders at body
size rather than as a heading. The card's
inset is one spacing step tighter than a top-level card's for the same reason:
it is a subordinate surface inside a card, not a page section.

`fetchAiResponsesForImages` resolves them in bulk — it takes the bulk read as a
function, so callers holding `JournalDb` or only `JournalRepository` share it.
For task context `AiInputRepository.generate` nests them per image log entry as
`aiResponses: [{model, generatedAt, text}]`, and the agent capture path emits one
`image_analysis` log source per analysis. The event agent's photo digest reads
the newest analysis's `oneLiner` (else `tldr`) per photo the same way.

Coding prompts use `buildTaskDetailsJson`, so those nested linked analyses are
part of the full-task JSON passed to `SkillPromptBuilder`; the analysis does not
need to be copied back into `JournalImage.entryText` to reach the model.

**After a task-linked analysis is stored**, `runImageAnalysis` marks every parent
task of the image dirty — all tasks linking to it plus the resolved
`linkedTaskId`, skipping non-task parents — with the standard child-changed
notification pairs plus an `imageAnalysisNotification` token, which pulls the
next run of an agent whose wake cadence responds to image analysis
(`AgentWakeCadence.respondsToImageAnalysis`: every cadence except
`recordingsOnly`) to within a minute. The analysis write itself only notifies the
image, never the tasks, so without this each parent agent would never see it. A
stored audio summary marks its recording's parent tasks dirty the same way,
without the image token. See [wake orchestration](../agents/wake-orchestration.md).

When the attribution service is not registered (older tests, partial composition
roots) a legacy compatibility path appends the text to the `JournalImage` entry
instead.

In linked-entries lists, generated prompts render under the `Code` activity
filter pill and are **exempt** from the generic `showAiEntry` gate that keeps
transcripts and image analyses collapsed.

**Which task a stored coding prompt belongs to.** An older build resolved the
task once — the task the entry was opened in, else the entity itself when it
is a `Task`, else the sole linked task — and stored each prompt linked **from
its own task** and back-linked from the source entry. The
back-link is what lets a recording show its prompts nested under it, and it is
also why a recording in two tasks carries both tasks' prompts. The nested view
(`NestedAiResponsesWidget`) is therefore scoped: shown inside a task it reads
`taskScopedAiResponsesProvider`, which drops a coding prompt that another task
links to (`JournalRepository.getParentTaskIds`, deleted tasks included), and
reads ownership again whenever an update notification names one of its prompts,
since linking a task to a prompt changes no response and so never reaches it
through the response list; shown on its own it lists everything. Transcripts, analyses and summaries describe
the entry itself and show in every task.

![Tiered image analysis](diagrams/execution-paths-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Nested"]}
  Prompt["Stored coding prompt<br/>(older build, opened in Task B)"]
  Prompt -->|"primary link"| TaskB[Task B]
  Prompt -->|"back-link"| Rec[Recording<br/>in Task A and B]
  Rec --> Nested["Nested view in Task B<br/>drops prompts Task A links to"]
```

</details>

# Context injection

`SkillPromptBuilder` is the only place that assembles runtime skill messages,
injecting context per `ContextPolicy` and skill type:

| Policy | Injects |
|--------|---------|
| `none` | No extra task context |
| `dictionaryOnly` | Speech dictionary only |
| `taskSummary` | Current task summary only |
| `fullTask` | Task JSON, linked tasks, richer context |

In practice it may also inject speech-dictionary terms, linked task JSON, the
current task summary, audio transcript text, correction examples, and
URL-formatting rules for image analysis.

Under `fullTask`, the linked task's **category knowledge brief** leads the task
material as a `**Category Knowledge:**` block ahead of `**Task Context:**`.
The writing call of a task document (`generateTaskDocument`) reads it beside
the task JSON through
`AiInputRepository.buildCategoryKnowledge` — the same seam the task-agent wake
uses, so a coding prompt and an agent wake are framed by identical knowledge —
and passes it as `categoryKnowledge`. Transcription and `taskSummary`-policy
prompts never carry it, and a blank brief adds nothing. See
[categories](../categories.md#the-knowledge-brief).

When the task belongs to a project, the same writing call follows the brief
with a `**Project:**` JSON block: the project's status and its project agent's
latest `oneLiner`/`tldr`, from
`AiInputRepository.buildProjectContextJsonForTask(requireReport: false)` — the
seam the task-agent wake reads its parent project through, except that a
project whose agent has no report yet still gives its status. Both are local
reads. A task in no project (`{}`) adds no block, and the user can switch the
source off (`DocumentSource.project`).

A **coding prompt** (the built-in `skillPromptGenId` skill) also carries
the linked task's **pull requests**, as a `**Pull Requests:**` block after
`**Related Tasks:**`. The writing call fetches it in the same parallel
read through `PullRequestContextService`, which refreshes each pull request
from GitHub first; a pull request that could not be refreshed shows its last
known state, labelled with its age as possibly out of date. The block opens by
telling the model to ask only for what remains and to list any mismatch
between the pull requests, the checklist and the entry notes at the top of the
prompt. No other writing skill asks: the block's guidance is about code, and
would distort them. A failure is logged and leaves the block out. See [GitHub pull requests](../github.md).

`TaskSummaryResolver` is the shared summary lookup. For single-task prompt
building it checks the current agent report first, then falls back to legacy
`AiResponseType.taskSummary` entries. Bulk linked-task builders call
`resolveMany()` so agent reports load in one batch, using prefetched legacy
entries only where no usable report exists.

# Skill filtering

`availableSkillsForEntityProvider((entityId, linkedFromId))` filters the registry
per entity; the popup uses it via `hasAvailableSkillsProvider`.

- **Modality filter** — `Modality.audio` matches only `JournalAudio`,
  `Modality.image` only `JournalImage`, `Modality.text` only `JournalEntry`,
  `JournalAudio` (via its transcript), `Task` and `JournalImage`.
- **Task-context filter** — a skill needs a task iff
  `contextPolicy == ContextPolicy.fullTask`, except `SkillType.audioSummary`,
  which frames itself by whatever the recording belongs to and is offered on
  every recording. Task context is present when the entity is a `Task`, when the
  caller passes `linkedFromId`, or when the link graph resolves **exactly one**
  parent task across both directions (`soleLinkedTask`). Other full-task skills
  are hidden only when **all three** checks fail. An entry in two tasks — a task
  and its follow-up — opened from the logbook therefore gets no cover art: no
  link says which task the result belongs in, and the popup,
  the trigger and the availability filter all share that one rule rather than
  taking whichever task the database lists first.
- **No prompt skills** — only transcription, image analysis, audio summary
  and image generation are offered. A prompt is a task document now, written
  with a writing skill from the task's Documents (ADR 0190); the design and
  research prompt skills no longer ship, and a user who wants one writes it
  in the skill library. Prompts older builds stored as AI responses keep their
  cards, design and research ones under their own titles.
- **Audio-summary modality** — `SkillType.audioSummary` declares
  `Modality.audio` even though its input is the transcript's *text*. The field
  selects the source **entry** type, and `Modality.text` would also match
  notes, tasks and images.
- **Cover-art source filter** — `SkillType.imageGeneration` is narrower still:
  shown only for `JournalEntry` or `JournalAudio` sources that also have task
  context. The runner imports the generated image back onto the linked task, so a
  task-only popup would have no source note and a standalone note would have
  nowhere to save the cover art.

Seeded task-context skills are therefore hidden for truly standalone entries;
only their plain counterparts show, and `Summarize Recording` shows on every
recording. `triggerSkillProvider` also carries a defensive guard: a `fullTask`
skill other than transcription and audio summary, triggered without a
resolvable task id, is logged and skipped — the popup should never offer one in
that state, so reaching it means the caller or link graph is missing task
context.

# Per-invocation model overrides

Skill types with an override slot — transcription and image analysis — open
the model picker *before* firing `triggerSkillProvider`, so a single voice note
or photo can be routed
to any modality-capable model without editing the profile.

The candidate list is narrowed to the slot's modality **before** device
availability is consulted.
The installed-speech-model probe (`installedSpeechModelIdsProvider`) hashes
every downloaded speech model once per process — gigabyte-scale reads with
Whisper installed — so `needsSpeechModelAvailability` gates it on a candidate that
actually routes through an embedded provider. A text or image skill therefore never
waits on speech-model verification; only a transcription tap with an embedded
candidate pays that first-per-process cost. Merely having such a provider
configured used to trigger the probe on every slot, which stalled the
picker for seconds after each app start.

![Per-invocation model overrides](diagrams/execution-paths-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Inference"]}
  [*] --> SkillTap: tap transcription / image-analysis skill in popup
  SkillTap --> ResolveProfile: resolveForSubject(task) or resolveForCategory(category)
  ResolveProfile --> LoadModels: read AiConfigModel list via repository
  LoadModels --> ComputeDefault: filter by slot modality and device availability, variant.slotAccessor(profile) → AiConfigModel.id
  ComputeDefault --> Empty: slot-capable list empty
  ComputeDefault --> Single: exactly one slot-capable model
  ComputeDefault --> Many: 2+ slot-capable models
  Empty --> [*]: no-op
  Single --> PickedDefault: lone id is the default, no modal
  Single --> PickedOther: lone id is not the default, no modal
  Many --> Picker: InferenceProviderModelPickerModal.show (pick provider → model)
  Picker --> Dismissed: user cancels / dismisses
  Picker --> PickedDefault: tap default-badged row
  Picker --> PickedOther: tap any other row
  Dismissed --> [*]
  PickedDefault --> ThinkingMode: overrideModelId = null
  PickedOther --> ThinkingMode: overrideModelId = picked id
  ThinkingMode --> Dismissed: Gemini 3 model, mode sheet dismissed
  ThinkingMode --> FireTrigger: mode chosen, or not a Gemini 3 model
  FireTrigger --> Dispatch: triggerSkillProvider routes by skill.skillType
  Dispatch --> Runner: runTranscription / runImageAnalysis(overrideModelId)
  Runner --> ResolveTarget: _resolveOverrideTarget(override)
  ResolveTarget --> OverrideOk: override resolves to AiConfigModel + provider
  ResolveTarget --> FallBack: override null / stale model / missing parent provider
  OverrideOk --> Inference: generateWithAudio / generateWithImages / generate (override)
  FallBack --> Inference: generateWithAudio / generateWithImages / generate (profile slot)
  Inference --> [*]
```

</details>

The picker filters **provider first, then model**, with a one-tap "Current
default" shortcut pinned on top. It is adaptive: no modal for a single capable
model, and the provider step is skipped when one provider owns all capable
models.

The flow is **one parameterised path** — the variant table `_modelOverrideConfigs`
(two entries) plugs in the per-slot modality filter, profile-slot accessor and
l10n strings. Adding another override slot is a one-line entry plus a
corresponding `_resolveOverrideTarget` call on the runner.

The choice threads through as the optional `overrideModelId` on
`TriggerSkillParams`. Each per-slot resolver returns an `_InferenceTarget` record
of `(provider, modelId, model)` — the `model` field carries the resolved
`AiConfigModel` row so per-model settings such as the thinking level survive
resolution (a profile slot's model carries that slot's level) — preferring the override when it resolves to a real model plus parent
provider, and falling back to the profile slot with a warning log otherwise.
An image analysis needs no profile when a model was picked: an entry with no
category resolves none, so the picker marks no default and every pick is an
override, which `triggerSkillProvider` lets through without a profile; an
override that then fails to resolve leaves the runner with no target, and it
returns without running.
The picker flow also carries an optional `geminiThinkingMode` on
`TriggerSkillParams`: a Gemini 3 model opens a thinking-mode sheet after the
model pick, and the chosen mode overrides the model's level for that run only
(`_thinkingModeForTarget`: per-run choice, then the model's level — its profile
slot's, else the row's saved one — then `GeminiThinkingMode.low`).

Three short-circuits keep the common case one-tap:

| Condition | Behaviour |
|-----------|-----------|
| `models.isEmpty` | Picker not shown, trigger not fired (defensive; the modality gate should prevent reaching here) |
| `models.length == 1` | Picker not shown; the lone id goes through the same default check, so the trigger fires with `null` when it is the profile default and with the lone id otherwise |
| `picked == defaultModelId` | Override collapsed to `null` at the callsite, so the runner reads the profile slot — and a model deleted between picker and run still falls back gracefully instead of routing to a stale id |

## Cover art

Cover-art generation is a separate path (`_handleImageGenerationSkill` →
`CoverArtSkillModal`) but offers the same provider → model choice. Before the
reference-image step the handler loads every model that *outputs* images and
opens the same picker; the chosen id threads through as `overrideModelId`,
resolved by `_resolveImageGenerationTarget` exactly like the other slots. With
fewer than two image-output models the picker is skipped.

Two built-in skills share that runtime path:

- **`Generate Cover Art`** keeps `ContextPolicy.fullTask` and builds the rich
  prompt with task JSON, related tasks, task summary and entry notes.
- **`Generate Cover Art (Flux)`** uses `ContextPolicy.taskSummary` as a compact
  mode. `SkillPromptBuilder` recognizes `imageGeneration + taskSummary` and sends
  only a short scene plus mood/task clues and explicit 16:9 / central
  square-safe composition guidance — no full task JSON, no related-task JSON, no
  `**Entry Notes:**` wrapper. This suits Flux-style models, which perform better
  with a direct visual story than with application context. Melious image
  generation also passes explicit FLUX dimensions (1792 × 1008) so the transport
  request matches the 16:9 prompt.
