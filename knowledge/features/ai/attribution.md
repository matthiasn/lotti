---
type: Feature Module
title: AI work attribution
description: How every inference call becomes an auditable, costed record attached to the output it produced.
resource: ../../../lib/features/ai_consumption
tags: [ai, attribution, consumption, cost, provenance]
status: stable
generated: { by: codex/gpt-6, at: 2026-12-13T00:48:00Z }
stale_after: 2027-03-04
sources:
  - id: consumption
    resource: ../../../lib/features/ai_consumption
    title: AI consumption feature — audit model and ledger
    last_modified: 2026-10-14
  - id: runner
    resource: ../../../lib/features/ai/services/skill_inference_runner.dart
    title: SkillInferenceRunner attribution sessions
    last_modified: 2026-12-13
  - id: runner-runs
    resource: ../../../lib/features/ai/services/skill_inference_runner_transcription.dart
    title: SkillInferenceRunner transcription attribution and failed-segment accounting
    last_modified: 2026-10-08
  - id: resolved-profile
    resource: ../../../lib/features/ai/model/resolved_profile.dart
    title: ResolvedProfile, which carries the profile and agent a route came from
    last_modified: 2026-10-28
  - id: summary
    resource: ../../../lib/features/ai_consumption/ui/widgets/ai_attribution_summary.dart
    title: Attribution caption and details sheet, with the Source links
    last_modified: 2026-10-28
---

# The boundary

The `ai` feature creates outputs. `features/ai_consumption` owns the audit
model and interaction ledger attached to those outputs.

`buildProviderOverrides` binds `skillAttributionProvider` to a profile's
attribution service and identity resolver as a pair. This includes guest
profiles. With either dependency absent, a skill can still run and save
its output without starting a session. The runner keeps the same pair
from actor resolution through finalization, even across asynchronous work.
It also receives the profile's notification service independently, so a
saved analysis can refresh parent tasks and events with attribution off.

The following sequence shows a run with attribution enabled.

![The boundary](diagrams/attribution-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Runner as SkillInferenceRunner
  participant Attr as AiAttributionService
  participant Provider as Cloud/native provider
  participant Sync as ConsumptionSyncService
  participant Journal as Journal/PersistenceLogic
  Runner->>Attr: begin(work type, actor, trigger, intended output)
  Runner->>Provider: inference request
  alt complete response
    Provider-->>Runner: response + usage/reported impact
    Runner->>Attr: recordInteraction(digests + metadata)
    Attr->>Sync: persist, then enqueue best effort
    Runner->>Attr: prepareCompletion(output reference)
    Runner->>Journal: persist carrier with attribution
    Runner->>Attr: finalize local projection
  else transcription fails after completed segments
    Provider-->>Runner: error + incurred usage and impact
    Runner->>Attr: recordInteraction(completed segments only)
    Attr->>Sync: persist, then enqueue best effort
    Runner->>Attr: prepareCompletion(failed)
    Runner->>Attr: finalize failed local projection
  end
```

</details>

`SkillInferenceRunner` begins an in-memory attribution session **before**
transcription, audio summary, image analysis, prompt generation or image
generation. The per-run code lives in the runner's part files
(`skill_inference_runner_transcription.dart`, `_media_runs.dart`,
`_text_runs.dart`, `_recording.dart`). Each
logical call records usage, digests, and provider-reported cost/impact. The
completed output embeds the authoritative attribution, and only then is the local
query projection updated. A task document a skill writes for the task agent
(`generateTaskDocument`, ADR 0185, ADR 0186) is the exception: the attribution names the
version's id, derived before the call, as its intended output and is finalized
before the version is written, so the version itself carries none.

Segmented transcription aggregates its physical calls. If a later segment fails,
`TranscriptionException` carries the completed segments' usage and impact; the
runner records those incurred quantities once and finalizes a failed local
attribution. No partial transcript carrier is written. Its output reference is
an intended artifact, not evidence that an artifact exists. A canceled subscriber
cannot receive this exception; cancellation accounting needs a separate caller
lifecycle hook and is not captured by this failure path.

# Carrier mapping is uniform

| Output | Carrier field |
|--------|---------------|
| Generated text, audio summaries, authoritative image-analysis results | `AiResponseData.aiAttribution` |
| Generated images | `ImageData.aiAttribution` |
| Transcripts | `AudioTranscript.id` / `aiAttribution` |

`UnifiedAiInferenceRepository` begins before provider invocation, **reuses one
owner and output id across automatic language reruns**, and finalizes the local
projection after the carrier write.

Attributed image analysis is stored as the authoritative `AiResponseEntry`
instead of also duplicating the response into journal entry text.

# Who ran it

A skill run — image analysis, transcription, audio summary — is not run by the
agent itself but by the profile automation resolved for the entry. The trigger
snapshot records that chain, so an output can say who produced it:

![Who ran it](diagrams/attribution-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Trigger"]}
  Agent["Task agent<br/>(agentConfig.profileId)"] -->|chooses| Profile
  Inherited["Subject or category<br/>profileId"] -->|or falls back to| Profile
  Profile["ResolvedProfile<br/>profileId · profileName<br/>agentId · agentName"] --> Runner["SkillInferenceRunner<br/>_beginAttribution"]
  Skill["AiConfigSkill"] --> Runner
  Runner --> Trigger["AiTriggerSnapshot<br/>skill / profile / agent<br/>ids + names"]
  Trigger --> Sheet["Details sheet · Source<br/>agent → agent page<br/>profile → profile page<br/>task → task"]
```

</details>

- `ProfileResolver` stamps every profile-built `ResolvedProfile` with the
  profile's id and name; a bare legacy model route and the direct-transcription
  stand-in carry neither, because no profile produced them.
- `ProfileAutomationResolver` adds the agent's id and display name only on the
  agent path. A profile inherited from the subject or its category names no
  agent, and the record does not pretend one ran it.
- `_beginAttribution` copies ids **and** names into `AiTriggerSnapshot`. Names
  are snapshots, like `InferenceRouteSnapshot`'s: the record still reads as it
  did after a rename or deletion. The ids are what the links navigate by.
- The details sheet's **Source** section lists the agent, profile, skill and
  task the attribution names, each opening its page where one exists, and is
  left out when the attribution names none of them. `ai_consumption` ranks below
  `ai`, `agents` and `tasks`, so it reads names from the snapshot and routes by
  path rather than importing those features; only the task title is read live,
  through `JournalDb`.

# Rules that keep the ledger honest

- **No invented cost.** Embedding indexing runs on the device: it records the
  work and its vector output, and no interaction, because no provider is called
  and nothing is consumed.
- **The carrier is authoritative.** For agent reports the local attribution
  projection is updated *after* the report write, never before.
- **Carrier-less operations terminalize as partial.** Log-compaction inference is
  captured before each backend call and marked partial, because its checkpoint
  format has no attribution record.
- **Historical outputs are never backfilled with guesses.** Reports predating
  attribution get no invented creator or cost data.

For the agent-side view of the same mechanism — the deterministic wake run key
that groups initial calls, tool continuations and forced-report retries into one
attribution — see
[agent persistence and sync](../agents/persistence-and-sync.md).
