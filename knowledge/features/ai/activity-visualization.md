---
type: Feature Module
title: AI activity visualization
description: The runtime-effect shader behind thinking indicators, and the presence lifecycle that keeps it from flickering.
resource: ../../../lib/features/ai/ui/animation/ai_state_shader_animation.dart
tags: [ai, shaders, animation, ui]
status: stable
generated: { by: claude-code/sonnet-5.5, at: 2026-12-04T17:00:00Z }
stale_after: 2027-03-04
sources:
  - id: barrel
    resource: ../../../lib/features/ai/ui/animation/ai_state_shader_animation.dart
    title: Shader barrel, program cache, uniform helper
    last_modified: 2026-09-05
  - id: shaders
    resource: ../../../shaders
    title: Fragment shader assets
    last_modified: 2026-10-11
  - id: presence
    resource: ../../../lib/features/ai/ui/animation/ai_running_animation.dart
    title: AiRunningDecoderBars, AiThinkingShaderPresence and AiRunningHold
    last_modified: 2026-11-29
  - id: status
    resource: ../../../lib/features/ai/state/inference_status_controller.dart
    title: InferenceStatusController — counted runs per entity and response type
    last_modified: 2026-12-05
---

# One shader, registered in pubspec

| Asset | Renders |
|-------|---------|
| `shaders/ai_thinking_line.frag` | Five horizontal thinking routes — quiet thread, packet scan, circuit trace, probability band, decoder bars — sized for action-bar use |

`ai_state_shader_animation.dart` is the barrel: it holds the asset, the program
cache and the shared `aiSetShaderColor` uniform helper, and re-exports the
thinking widget/painter family from its standalone library. `AiThinkingLineShader`
creates one `FragmentShader` per loaded program and reuses it while the animation
time and the presence envelope change, rather than allocating a native shader
every frame. Until the program has loaded, or when it cannot load, nothing is
drawn: there is no CPU stand-in.

No voice shader exists, and no voice button of its own either: the round
Daily OS microphone button has been removed. The recorder draws no orb: its
level line is the one picture of a voice (see
[Recording UI](../speech/recording-ui.md)).

# Two adapters

![Two adapters](diagrams/activity-visualization-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Status"]}
  Status["InferenceStatus per entity + response type"] --> Running["inferenceRunningControllerProvider"]
  Error["inferenceErrorControllerProvider"] --> Decoder["AiRunningDecoderBars"]
  Running --> Decoder
  Decoder --> Presence["AiThinkingShaderPresence"]
  Local["Surface-owned busy state"] --> Presence
  Presence --> Shader["AiThinkingLineShader<br/>decoderBars route"]
  Decoder -->|"interactive tap + active prompt"| Progress["UnifiedAiProgressContent modal"]
```

</details>

**The status counts runs.** A skill run reports through the status of its
entry *and* of its linked task, so two recordings of one task transcribing at
once share the task's key. `SkillInferenceRunner` therefore calls
`InferenceStatusController.begin` before a run and `end(outcome)` in a
`finally` after it: the status stays running until every run begun on it has
ended, and the last to end sets idle or error. A short recording finishing
beside a long one no longer takes the task's bars down. While a run is in
flight the status also holds itself alive past its two-minute cache, so a long
recording nobody is watching does not read idle halfway through — the backfill
queue would otherwise take it for missing. A failure's detail still reaches the
toast through its own error provider, whatever the shared status shows.

**`AiRunningDecoderBars`** is the provider-driven adapter. It watches
`inferenceRunningControllerProvider` for one entity and a set of response types,
listens to the matching `inferenceErrorControllerProvider` instances, and
delegates its visual lifecycle to `AiThinkingShaderPresence`. Interactive hosts
also use it as the tap target that resolves the active prompt and opens
`UnifiedAiProgressContent` (`openAiRunningProgress`). **What is in flight is
said under the host's controls, never over the bars**: `AiRunningLabel` is one
quiet line — the job's glyph in agent violet, its name (*Transcribing audio*,
*Generating image*, …) and a chevron — that a task's and an entry's action bar
place in their `bottomSlot`, beneath the action row, and that opens the same
progress view. It reads the same per-type `inferenceStatusControllerProvider`
that makes the band run, so the words and the bars cannot disagree, and takes
no height while nothing runs. It was a capsule laid across the bars; that hid
the animation it named.

A surface that waits on a run of its own shows the same bars through
`AiThinkingShaderPresence`: *Speak about …*, while a person's capture is
listened back and sorted, shows them over the one line saying which.

It appears in `TaskDetailsPage` (the interactive `topSlot` of `TaskActionBar`,
for image analysis, audio transcription, audio summary, prompt generation and
image generation), `EntryDetailsPage` (the interactive `topSlot` of
`EntryActionBar`, for image analysis, audio transcription, audio summary and
prompt generation), `UnifiedAiProgressContent` (while running but before
progress text), and the sticky action bar of the
`UnifiedAiProgressUtils.progressPage` modal.

**`AiThinkingShaderPresence`** is the local-state adapter for surfaces that
already own a busy flag and therefore must not depend on an entry inference
provider: the cover-art generation modal, the Daily OS capture, reconcile,
drafting and refine surfaces (through `DayPlanningThinkingShader` on the
day-planning glass action bar, or directly on the drafting page), and the
onboarding hero (`OnboardingThinkingBarsHero`). The cover-art modal keeps the presence widget mounted in
a fixed status region while its local `isRunning` changes, so the shader can
complete its exit envelope as the error or completion icon appears.

# The presence envelope is a lifecycle, not a toggle

![The presence envelope is a lifecycle, not a toggle](diagrams/activity-visualization-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Visible"]}
  [*] --> Hidden: isRunning false at mount
  [*] --> Visible: isRunning already true at mount
  Hidden --> Entering: isRunning true, no hold
  Entering --> Visible: forward animation completes
  Entering --> Exiting: isRunning becomes false
  Visible --> Exiting: isRunning becomes false
  Exiting --> Entering: isRunning true, no hold
  Exiting --> Hidden: reverse animation completes
  Hidden --> [*]
```

</details>

`AiThinkingShaderPresence` animates the reserved vertical height and the shader
amplitude, pulse and opacity over 340 ms (`easeInOutCubic`) when activity starts
or stops, then removes the shader subtree once the exit animation is fully
collapsed — so a finished inference leaves no reserved space behind. A presence
mounted while its activity is already running starts fully shown, with no entry
animation. Which way it goes is read from the controller's direction, not its
value: a run that starts and ends within one frame is still at 0 going forward,
and turns back rather than growing in.

**`AiRunningHold`** lets a host keep the bars from entering while its own
motion would run into their growth. Under a hold, bars that are hidden or
exiting stay so even while `isRunning` is true; when the hold lifts they enter
if the run is still going. Bars entering or visible are not touched. The one
host is `ActionBarRecording`, which holds whatever sits `above` its actions —
`TaskActionBar`'s `topSlot` — while Stop flies back into the mic, so the
transcription a stopped take sets off grows its bars only once Stop has landed.
The presence reads the hold in `didUpdateWidget` as well as in
`didChangeDependencies`: Flutter calls the first one first, and a hold that comes
in the same frame as the run — as it does on a stop — would otherwise be seen
only after the bars had set off.

# Failures are separate from the lifecycle

Skill inference failures are retained separately from the coarse
`InferenceStatus` by `inferenceErrorControllerProvider`. Every
`AiRunningDecoderBars` listens for that detail on each of its response types:
when a non-empty failure arrives, it shows a 12-second design-system error toast
whose description is the detail — for a `TranscriptionException`,
`HTTP <status> · <provider> · <message>`, otherwise the error's text — then
**consumes it** by clearing the provider, so rebuilds do not replay the same
failure.

# Widgetbook

`lib/features/ai/widgetbook/ai_shader_animations_widgetbook.dart` is the tuning
surface for the thinking shader, with knobs for speed, amplitude, randomness,
line count, pulse and colours. The thinking matrix renders every route at once
for side-by-side comparison.
