---
type: Feature Module
title: Companion
description: The animated character rig — a per-frame animator of springs and timed layers, mouth tracks timed by a playhead, and painters that keep only her edges in the supersampled pass.
resource: ../../lib/features/companion
tags: [companion, avatar, animation, lip-sync, custompainter, widgetbook]
status: draft
generated: { by: claude-code/opus-5.5, at: 2026-11-01T12:00:00Z }
stale_after: 2027-03-31
sources:
  - id: read-along
    resource: ../../lib/features/companion/ui/read_along_view.dart
    title: ReadAlongView, the summary read along with her voice
    last_modified: 2026-12-19
  - id: floating-card
    resource: ../../lib/features/companion/ui/companion_floating_card.dart
    title: CompanionFloatingCard — her glass card over a conversation
    last_modified: 2026-11-09
  - id: card-placement
    resource: ../../lib/features/companion/state/companion_card_controller.dart
    title: companionCardControllerProvider — the card's saved place and size
    last_modified: 2026-11-09
  - id: goal-companion
    resource: ../../lib/features/goals/ui/unified/goal_companion.dart
    title: The goal card's companion and the pose a track status gives her
    last_modified: 2026-10-19
  - id: animator
    resource: ../../lib/features/companion/animation/companion_animator.dart
    title: CompanionAnimator
    last_modified: 2026-11-01
  - id: view
    resource: ../../lib/features/companion/ui/companion_view.dart
    title: CompanionView and CompanionController
    last_modified: 2026-10-22
  - id: gesture
    resource: ../../lib/features/companion/model/companion_gesture.dart
    title: CompanionGesture and GestureName
    last_modified: 2026-10-19
  - id: reaction
    resource: ../../lib/features/companion/model/companion_reaction.dart
    title: companionReaction, CompanionCue and CompanionSass
    last_modified: 2026-10-22
  - id: flourish
    resource: ../../lib/features/companion/model/companion_flourish.dart
    title: CompanionFlourish, the faces she pulls for a moment
    last_modified: 2026-10-22
  - id: arm-solver
    resource: ../../lib/features/companion/rig/arm_solver.dart
    title: solveArm and its preferred elbow
    last_modified: 2026-10-19
  - id: mouth-track
    resource: ../../lib/features/companion/animation/mouth_track.dart
    title: MouthTrack
    last_modified: 2026-10-19
  - id: voiced-text
    resource: ../../lib/features/companion/animation/voiced_text_track.dart
    title: VoicedTextTrack
    last_modified: 2026-10-31
  - id: text-lip-sync
    resource: ../../lib/features/companion/animation/text_lip_sync.dart
    title: TextLipSync, the letters read into mouth shapes
    last_modified: 2026-10-31
  - id: pause-alignment
    resource: ../../lib/features/companion/animation/pause_alignment.dart
    title: PauseAlignment, the words pinned to the voice's pauses
    last_modified: 2026-10-31
  - id: sound-alignment
    resource: ../../lib/features/companion/animation/sound_alignment.dart
    title: SoundAlignment and ClockWarp, each sound pinned to the voice
    last_modified: 2026-10-31
  - id: sound-features
    resource: ../../lib/features/companion/animation/sound_features.dart
    title: SoundFeatures, a voice's brightness per window
    last_modified: 2026-10-31
  - id: rig-frame
    resource: ../../lib/features/companion/rig/rig_frame.dart
    title: RigFrame, the pose resolved into joints, the knees among them
    last_modified: 2026-11-01
  - id: wav-pcm
    resource: ../../lib/features/companion/animation/wav_pcm.dart
    title: readPcm16, the voices' WAV read once
    last_modified: 2026-10-31
  - id: painter
    resource: ../../lib/features/companion/rig/companion_painter.dart
    title: CompanionPainter and the stage painters
    last_modified: 2026-10-14
  - id: supersampled
    resource: ../../lib/features/companion/rig/supersampled_painter.dart
    title: SupersampledPainter
    last_modified: 2026-10-14
  - id: speaker
    resource: ../../lib/features/companion/ui/companion_speaker.dart
    title: CompanionSpeaker
    last_modified: 2026-10-22
  - id: spoken-track
    resource: ../../lib/features/companion/state/spoken_track.dart
    title: loadSpokenTrack and spokenTrackLoaderProvider
    last_modified: 2026-10-31
  - id: tone-reader
    resource: ../../lib/features/companion/animation/tone_reader.dart
    title: readTones, the on-device tone of each sentence
    last_modified: 2026-10-22
  - id: tone-track
    resource: ../../lib/features/companion/animation/tone_track.dart
    title: ToneTrack, the tones timed by the playhead
    last_modified: 2026-10-22
  - id: look-controller
    resource: ../../lib/features/companion/state/companion_look_controller.dart
    title: companionOutfitProvider and companionLookRollProvider
    last_modified: 2026-11-03
  - id: customization
    resource: ../../lib/features/companion/state/companion_customization_controller.dart
    title: companionCustomizationProvider, her stored customization
    last_modified: 2026-10-22
  - id: parts
    resource: ../../lib/features/companion/model/companion_parts.dart
    title: Skin tones, hairstyles and hair colours
    last_modified: 2026-10-19
  - id: hair-styles
    resource: ../../lib/features/companion/rig/hair_styles_painter.dart
    title: The hairstyles' painters
    last_modified: 2026-11-03
  - id: settings-page
    resource: ../../lib/features/companion/ui/settings/companion_settings_page.dart
    title: The page that customizes her — she pinned, her choices in three tabs, Hear me
    last_modified: 2026-11-16
  - id: settings-tabs
    resource: ../../lib/features/companion/ui/settings/companion_settings_tabs.dart
    title: Her settings' tabs — look, voice, personality
    last_modified: 2026-11-16
  - id: settings-swatches
    resource: ../../lib/features/companion/ui/settings/companion_swatch_row.dart
    title: CompanionSwatchRow — colour swatches shared out evenly across rows
    last_modified: 2026-11-16
  - id: trousers
    resource: ../../lib/features/companion/rig/trousers_painter.dart
    title: Trouser legs, brogues, the seat and waistband
    last_modified: 2026-11-04
  - id: grandpa-outfit
    resource: ../../lib/features/companion/rig/grandpa_outfit_painter.dart
    title: The grandpa's shirt, braces, collar, bow tie and rolled sleeves
    last_modified: 2026-11-04
  - id: grandpa-head
    resource: ../../lib/features/companion/rig/grandpa_head_painter.dart
    title: The grandpa's beard, moustache and flat cap
    last_modified: 2026-11-04
  - id: aunt-outfit
    resource: ../../lib/features/companion/rig/aunt_outfit_painter.dart
    title: The aunt's boiler suit, belt and short sleeves
    last_modified: 2026-11-04
  - id: uncle-outfit
    resource: ../../lib/features/companion/rig/uncle_outfit_painter.dart
    title: The uncle's bomber jacket, tee, headphones and jacket sleeves
    last_modified: 2026-11-04
  - id: palette
    resource: ../../lib/features/companion/model/companion_palette.dart
    title: CompanionPalette, every character's colours
    last_modified: 2026-11-04
  - id: long-hair
    resource: ../../lib/features/companion/rig/long_hair_painter.dart
    title: The long, wavy and ponytail styles
    last_modified: 2026-11-04
  - id: face
    resource: ../../lib/features/companion/rig/face_painter.dart
    title: Eyes, brows (browShape, browLift), nose and mouth
    last_modified: 2026-11-04
  - id: short-hair
    resource: ../../lib/features/companion/rig/short_hair_painter.dart
    title: The short and balding cuts
    last_modified: 2026-11-04
  - id: playhead-clock
    resource: ../../lib/features/companion/animation/playhead_clock.dart
    title: PlayheadClock
    last_modified: 2026-10-15
---

# Companion

A drawn character, alive in a widget. In the app she stands beside the task
agent's AI summary, behind `enable_companion` (on by default), and speaks it with
the on-device voice ([agents UI surfaces](agents/ui-surfaces.md)); the
widgetbook (`lib/widgetbook.dart`) shows all of her. Her
[README](../../lib/features/companion/README.md) covers what she looks like
and how to try her; this concept is how a frame of her is made, and how she
speaks.

She ranks just above `tts` in the layer order
(`tool/architecture/layer_guard.dart`): she imports the voice and the design
system, and every surface that shows her ranks above her. So the words she
says are always the host's — the task agent's summary, the day's plan —
and she never reaches up for data.

# The frame loop

`CompanionView` owns a `Ticker`. Each tick advances one `CompanionAnimator`
by the frame's `dt` — capped at 1/20 s, so a stall moves her one short step,
not a jump — and repaints with the returned `CompanionPose`. The pose is the
only per-frame value; look, mood, framing and the speech track arrive as
widget parameters. Under reduced motion (`MediaQuery.disableAnimations`) the
ticker does not run: she holds the pose she stands in, and moves again once
the platform allows it.

![The frame loop](diagrams/companion-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["A"]}
  T[Ticker tick] -->|dt ≤ 1/20 s| A[CompanionAnimator.step]
  P[playhead reader] -->|position| A
  M[MouthTrack] -->|mouthAt / loudnessAt| A
  A --> Pose[CompanionPose]
  Pose --> CP[CompanionPainter]
  CP --> SS[SupersampledPainter]
  G[CompanionStageGround] --> Out[canvas]
  SS --> Out
  V[CompanionStageVignette] --> Out
```

</details>

**Only her edges are supersampled.** `SupersampledPainter` records the figure
at `factor` × the device pixels and halves it back down with `toImageSync`.
That costs a large texture per frame, and it exists for one case: Impeller on
a GL driver without multisampling (a Linux VM), which draws paths without
anti-aliasing. So `CompanionView.platformSupersample` is 4 on Linux and 1
everywhere else, an explicit `supersample` overrides it, and with `stage: true`
the ground and vignette are painted by their own painters around her layer,
not inside the supersampled pass — gradients have no edges to alias. Her
layer sits in its own `RepaintBoundary`, so the stage does not repaint per
frame. `CompanionPainter.stage` only casts her floor shadow.

# The animator

Gestures set targets; damped springs (`Spring` in `rig/rig_math.dart`) chase
them, which gives the ease-in, the overshoot and the settle. Independent
timed layers run on top: breathing, a sway, glances, blinks, the ear flick
and the tail. Every random choice comes from one generator seeded by
`CompanionView.seed`, so a test run is reproducible.

A gesture is a `CompanionGesture` reached by `GestureName`: arm targets plus
the face and body attitude, a `hold`, and `then` — later phases by the
seconds after the start at which they take over. `play` replaces whatever is
in play.

![The animator](diagrams/companion-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Ready
  Ready --> Phase: play(name)
  Phase --> Phase: then delay reached (next phase)
  Phase --> Phase: play(other) restarts
  Phase --> Ready: hold elapsed
```

</details>

Speech drives a second machine, on whether the playhead is inside the track:

![The animator](diagrams/companion-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Speaking"]}
  [*] --> Silent
  Silent --> Speaking: playhead enters the track (first talking gesture 0.4 s later)
  Speaking --> Speaking: autoGestures, none in play, every 2.2–4 s (picks a talking gesture)
  Speaking --> Silent: playhead leaves the track (she blinks)
```

</details>

While speaking, a rise of the voice's loudness through 0.55 — at most every
0.75 s — kicks a nod and a hand beat. Blinks (0.2 s) and ear flicks (0.35 s)
are timed pulses, scheduled by mood-scaled random intervals; `blink()` fires
one now.

**Her face can be lopsided.** `browSkew` and `smileSkew` lift her right
brow or mouth corner (screen right) and lower the left by as much, on top of
the symmetric `browRaise` and `smile`; the mood's and the gesture's add. The
smile runs from -1 to 1, so below zero the corners turn down. A gesture's
`lids` adds to the mood's resting lids, which is how a facepalm shuts her
eyes and an eye roll half-closes them.

**An elbow may be asked for.** The arm solver keeps the most relaxed elbow
it is allowed, which hangs; hands on the hips need it out. A `GestureArm`'s
`elbow` names the direction the upper arm would rather take, and the solver
weighs its choices against that instead of the hang, inside the same rules.

**A bounce of joy is in her upper body; her legs stay still.** A gesture's
and a mood's `bounce` add (a praise reaction such as `delighted` with
`celebrate` reaches 5) and become `CompanionPose.lift`, smoothly
`(1 − cos)/2` three times a second; an `|sin|` bob jolted at every landing.
The lift raises the torso frame by its height above the hem (`RigFrame`'s
lifted torso): her shoulders, arms, neck and head by all of it, her dress
by less the lower it reaches, the hem not at all. Her hips, knees and feet
hang from the pelvis itself and never move with it. A bob through the
pelvis, with the feet planted, had to go through the legs: solved afresh
each frame near full extension (153 units of leg, 146 of reach) it swung
the knees 14 units sideways, and with the knees held in place it squashed
and stretched the legs three times a second instead — both read as wrong.
`RigFrame.knee` still keeps each knee where the standing leg's solved knee
sits, as far down the hip-to-ankle line and as far out from it, so her slow
sway leans the legs without bending them. `rig_frame_test` gates it frame by
frame, as the dancing_cats rig gates its joints: through a celebration her
head bobs and her knees stay put.

`CompanionController` is the owner's handle: `play`, `blink` and `time`
reach the attached view's animator, and are no-ops while detached. Swapping
controllers in `didUpdateWidget` detaches the old one.

# Mouth tracks

The mouth is timed by the **playhead**, never by a clock of its own: each
frame asks the `MouthTrack` for the shape and loudness at the player's
position, so a stall or a seek cannot desync the lips from the voice.

| Track | Shapes from | Loudness from |
|-------|-------------|---------------|
| `TextLipSync` | the text, letter by letter, into the eight Rhubarb speaking shapes and the rest, at a fixed rate | how open the mouth is |
| `SpeechEnvelope` | the loudness (no words): rest, B, C, D only | a WAV's per-frame RMS |
| `VoicedTextTrack` | the text, pinned to the voice's sentences and then to each of its sounds | a WAV's envelope, which also gates the shapes |

**The eight shapes and the rest** (`Viseme`, the Rhubarb convention) are all
reached from the text: A closed lips (m, b, p); B teeth together (every other
consonant, "ee", "ck", "ng"); C open (e, i, u, y); D wide (a); E rounded (o,
r, "sh", "ch"); F puckered (w, q, "oo", "ou", "ow", "wh"); G the bite (f, v,
"ph"); H the tongue up (l, "th"); X rest at punctuation. A word's silent final
e ("have", "time"), the e of a final "-es" or "-ed" where English drops it
("dives", "walked", but not "faces" or "wanted"), and the second of a doubled
consonant ("waddle") take no shape and no time. Spelling is not sound; this is
a stand-in for Rhubarb, a native binary the app cannot ship on every
platform.

`TextLipSync` also keeps every sound in order as a `SoundUnit` with a broad
`SoundClass` — vowel, fricative (a hiss: f, v, s, z, x, j, "sh", "ch",
"ph"), stop (a closure), nasal (m, n, "ng"), approximant (l, r, w, "wh", and
"th", which is mostly the dark, voiced sound of "the") or pause — which is
what a recorded voice's sound is matched against.

Every track also answers `timeOf(offset)`: when the character at that offset
of its words is spoken, on the same clock as its shapes — `TextLipSync`
records the time it reaches each character, and `VoicedTextTrack` carries
that onto the voice as it does the shapes. A voice alone (`SpeechEnvelope`)
has no words and answers null. This is how her face is timed to the words.

## Pinning the words to the voice

The letters' fixed durations know the order of the shapes, not their timing.
A single stretch of the text over the voice spread the guess's error over the
clip: on a measured cloud voice the lips ran 0.3 s behind by the first comma.
`VoicedTextTrack` pins the words in two passes, both on the clip's own WAV
read once (`readPcm16`) into two per-window readings: loudness
(`SpeechEnvelope`) and brightness (`SoundFeatures`).

![Pinning the words to the voice](diagrams/companion-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["M"]}
  W[WAV] --> R[readPcm16]
  R --> E[SpeechEnvelope<br/>loudness per 1/60 s]
  R --> B[SoundFeatures<br/>brightness per 1/60 s]
  E --> G["voiced span + gaps<br/>silent ≥ 0.15 s"]
  T[clip's words] --> L[TextLipSync<br/>cues, pauses, sound units]
  G --> A[PauseAlignment.align<br/>sentence stops ↔ gaps]
  L --> A
  A --> Ph[phrases]
  Ph --> S[SoundAlignment.knots<br/>each sound over its windows]
  L --> S
  E --> S
  B --> S
  S --> M[ClockWarp<br/>text clock ⇄ voice clock]
  P[playhead] --> M
  M --> C[cue at the text time,<br/>blended on the voice's time]
  E --> Gate[loudness gate]
  C --> Gate --> F[mouth]
```

</details>

**Pass one: the pauses** (`PauseAlignment`).

- **Both clocks are squeezed to speech.** The text's pauses (punctuation, a
  run of stops and the spaces after them as one) and the voice's gaps
  (silences of at least `VoicedTextTrack.minGapSeconds` inside the voiced
  span; a stop consonant's closure is shorter) are taken out, so each side
  is a clock of speech alone.
- **Pauses are matched to gaps in order**, at the lowest total cost: a
  stretch between two pins costs how far its voice length strays from its
  text length at the clip's overall pace; a pause left unpinned costs its
  weight (a comma 0.5, a full stop 1.2, a line break 1.5); a gap left
  unpinned costs more the longer it is. The search is windowed (a stretch
  passes at most twelve pauses or gaps) and banded (a pin's two positions
  within 30% of the speech of each other), and the end is always reachable.
- **Given the sound, only sentences pin** (`minWeight` is
  `SoundAlignment.minPinWeight`, a full stop's weight). A voice often runs
  through a comma and breathes a word later; pinning the comma to that breath
  dragged a phrase half a second late. Commas, semicolons and colons are left
  for pass two. Without the sound (a track built from an envelope alone),
  every pause may pin.
- The pins split the clip into `phrases`, each with its span on both clocks.

**Pass two: the sounds** (`SoundAlignment`), inside each phrase.

- **Brightness** is the voice's root-mean-square frequency, read without a
  Fourier transform from the energy of the differenced signal over the
  signal's own (`4·sin²(πf/rate)` for a tone): an s reads 5–9 kHz, a vowel
  below 1 kHz, a hummed m lower still, true silence 0. It is the same at any
  sample rate and on every platform.
- **Each window is scored against each `SoundClass`** (`frameCost`) by its
  loudness and brightness: a vowel loud and dark, a fricative bright, a stop
  quiet, a nasal a darker hum, a pause silent.
- **The phrase's sounds are laid over its windows in order**, each over a
  run of windows, at the lowest total cost — a segmental search, as forced
  alignment does. A sound's run may stray from the length its letters give
  it, at `durationWeight` times the squared log-ratio. Every word break, and
  every unpinned comma, is a **free silence**: it may take no window or up to
  `maxSilenceSeconds`, at no price for its length, so a breath the text gave
  no comma for is a silence rather than a stretched word.
- The result is a knot at the start of every sound and silence; `ClockWarp`
  maps between the clocks through them, both ways. A phrase with more sounds
  than windows, or too large to search (`maxSearchCells`, about a minute
  without a sentence's end), keeps pass one's timing.
- **Shapes blend on the voice's clock.** The shape still comes from the
  letter, but a cue's 60 ms blend is measured in the voice's time since the
  cue began (`TextLipSync.cueAtSeconds`); measured in text time, a stretched
  hiss stayed half-blended from the vowel before it.

Measured on six Voxtral clips against word timestamps from a transcription
(rounded to 0.1 s), with two clips held out of the tuning, the mean error of a
word's start fell from 159 ms to 65 ms and the 90th percentile from 430 ms to
100 ms on the held-out words.

Both passes run in `loadSpokenTrack`'s `Isolate.run` (`VoicedTextTrack.fromWav`),
never on the UI isolate — a dozen seconds of voice take tens of milliseconds —
and the per-frame lookups are binary searches.

# Speaking with the on-device voice

`CompanionSpeaker` is `CompanionView` bound to the app-wide voice. The host
asks the voice to speak, exactly as it would without her
(`TtsPlaybackController.speak(sourceId:, text:)`), and gives her the same
`sourceId`. The voice knows nothing about her: she reads
`TtsPlaybackState`, whose `clip` carries the WAV and the words it was made
from.

![Speaking with the on-device voice](diagrams/companion-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Host as Host (AI summary card)
  participant Voice as TtsPlaybackController
  participant Her as CompanionSpeaker
  participant Loader as loadSpokenTrack
  Host->>Voice: speak(sourceId, text)
  Voice-->>Her: playing, sourceId, clip (path + words)
  Her->>Loader: the clip's path and words
  Loader-->>Her: VoicedTextTrack (or TextLipSync)
  Her->>Her: ToneTrack.read(the clip's words, that track)
  loop every frame
    Her->>Voice: read position (never watched)
    Her->>Her: PlayheadClock carries it to now
  end
  Voice-->>Her: stopped (clip cleared)
  Her->>Her: track dropped, she falls silent
```

</details>

- **Only the start and end of an utterance pass through Riverpod.** She
  listens to one selected value — the clip while *her* source plays,
  null otherwise — so the voice's position ticks never rebuild her. Another
  source playing leaves her silent.
- **The clip is read once, off the UI isolate.** `loadSpokenTrack` reads the
  WAV and computes its loudness in `Isolate.run`, because a long summary is
  minutes of samples. A clip already deleted (the utterance ended first) or
  not 16-bit PCM falls back to `TextLipSync` on the words: the voice still
  plays, so she still talks, less exactly in time.
- **Her words are the clip's, not the screen's.** The host's text can change
  while the voice is still synthesizing — the summary card expands, or a new
  report lands — so she never takes words from the host: the clip carries the
  text it was synthesized from.
- **A paused voice keeps her words and rests her mouth.** She holds the
  clip and its track while her source is `paused` — the track stays loaded
  (`spokenTrackProvider`, shared with the read-along, held by a listener),
  so continuing does not reload it — but her playhead is null, and the
  `PlayheadClock` starts again, so she does not resume ahead of the voice.
- **A late load never lands.** Each utterance start or end bumps a counter;
  a load that finishes for an utterance that is over is dropped.
- **The playhead is carried between reports.** The player reports its
  position in coarse steps. `PlayheadClock` carries the latest report forward
  by the time since it arrived, times the playback speed, and starts again
  from every report — at most `maxLead` (250 ms) past it, so a stalled player
  stops her mouth instead of letting it run on through the words. Each
  utterance gets a fresh clock: two clips both open at zero, and a clock that
  still held the first one's zero would start the second at its full lead.

She has six hosts, each with its own framing:

| Host | Framing | Box | Utterance (`sourceId`) |
|---|---|---|---|
| AI summary card (`agents/ui/ai_summary_card.dart`, placed by `agents/ui/ai_summary_card/companion_report_layout.dart`) | `full` beside the summary on a card body at least `CompanionPlacement.besideMinWidth` wide; `bust` in the header's badge tile below that | `ControlSizes.companionCard` high in a `CompanionSlot` as wide as the `bust` window, the rest of the `full` frame overhanging into the gutters; the badge tile at `ControlSizes.avatar`; a tap on the bust or on the wide card's figure opens her stage (`agents/ui/ai_summary_card/companion_stage_page.dart`) — on a phone a full-screen read-along under her bust, on a wider window a dialog with her `full` framing beside the read-along | the task id |
| Day page header ([Daily OS](daily_os_next/ui-surfaces.md#the-day-briefing)) | `bust` | `ControlSizes.avatar` square | `day-briefing:<yyyy-MM-dd>` |
| Onboarding welcome and first task ([onboarding](onboarding.md#the-companion)) | `full` in the welcome hero, `bust` on the first task | the hero frame's height; `ControlSizes.avatarHero` square | `onboarding-companion` |
| Coach's card on the Goals list and at the head of today's Agenda (`CoachCard`, `goals/ui/unified/goal_coach_card.dart`) | `bust` | `ControlSizes.avatar` tile; a tap on her opens her stage, dressed as on the card, whose play control says her line and the rows that wait | `goals-coach` (`goalsCoachSpeechSourceId`) on Goals, `day-coach:<yyyy-MM-dd>` on the Agenda |
| Goal agent's read card (`goals/ui/pages/goal_agent_detail_page_cards_part.dart`, placed by the shared `CompanionReportScaffold`) | as the AI summary card: `full` beside the read on a wide card, `bust` in the header's badge tile below that, in the goal's pose | as the AI summary card; a tap on her opens her stage | `goal-report:<agentId>` (`goalReportSpeechSourceId`) |
| Event agent's recap card (`events/ui/widgets/event_ai_summary_card.dart`, placed by the shared `CompanionReportScaffold`) | as the AI summary card | as the AI summary card; a tap on her opens her stage | the event id |
| [Front agent](front_agent.md#her-voice)'s surface (`front_agent/ui/front_companion_figure.dart`) | `bust` | a `ControlSizes.avatarCompact` rounded tile in the header, whose tap shows her `full` framing in a `CompanionFloatingCard` over the thread, in place, moved and resized by the user — or, beside a desktop's list, docked under it, collapsed to her `bust` until expanded — the tile hidden while the card is out, Hide in the card's menu putting it away ([front agent](front_agent.md#her-voice)) | `front-chat:<conversation>` (`frontVoiceSourceId`), her spoken reply in the voice of her own profile |

On the goal card and the goal agent's read card her pose carries the
goal's `GoalTrackStatus`
(`goalCompanionPose`), on the warm end of the [reaction
scale](#reactions): a held gesture for the verdict at a glance and a mood
for the face, because at 40 pixels the moods alone are a few pixels apart.
Doing well is a raised thumb (`celebrate` once achieved), on the way back a
clap, at risk a hand to the cheek, off track palms down — it is all right,
never a scold — and no data a hand at her ear, listening for news. Until
the health resolves she stands calm and at ready.

**What she wears.** Every host shows her as `companionLookRollProvider`
draws her, in `companion/state/`: each host calls `draw(subject)` in its
`build` (`CompanionSpeaker`, the goal card's silent bust, the front agent's
bust and the settings preview). No host passes a look. The subject is what
she presents — `CompanionSpeaker`'s `sourceId` (the task, the goal's report,
the day, onboarding) unless the host names another as `dressedFor`: the
front agent dresses her for `frontCompanionDressedFor`, one figure across its
conversations, and the goal card's bust for its goal's report, as the goal's
page does. The draw is a pure function of the roll and the subject, so a
rebuild, a remount, or the stage opened from a card never changes her
clothes: a host rebuilds on a voice starting or stopping, a sync, a setting,
and she must stay as she was. It is three things together:

![Speaking with the on-device voice](diagrams/companion-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["C"]}
  DB[(SettingsDb<br/>COMPANION_CUSTOMIZATION)] -->|loaded once| C[companionCustomizationProvider<br/>character · skin tone · hairstyle · hair colour · outfit? · sass]
  Settings[Settings › Preferences › Companion] -->|set| C
  Stage[stage palette button] -->|next| P[companionOutfitProvider<br/>the stage's pick, or none]
  C -->|a new outfit or character clears| P
  R[companionOutfitSeedProvider<br/>once per session] --> Roll
  C --> Roll[companionLookRollProvider<br/>customization · pick · seed]
  P --> Roll
  Roll -->|"draw(subject) in each host's build"| Hosts[CompanionSpeaker · front agent's bust · settings preview]
  Roll -.->|"outfitFor(subject): next steps from"| P
  C -->|sass| Speaker[CompanionSpeaker]
```

</details>

- **The outfit** (`companionOutfitProvider`): the stage's pick for the
  session wins; with none, the outfit chosen in her customization; with
  "Surprise me", one of the roll's `outfits` — the chosen character's looks,
  `CompanionLook.of(character)` — picked by an FNV-1a hash of the subject mixed with `companionOutfitSeedProvider`,
  a seed drawn once per session, which a test pins. So the same task shows
  her in the same outfit all session, another task may show another, and
  the next session draws afresh. The palette control on the stage calls
  `next` with `outfitFor(subject)`, the outfit she is shown in, stepping on
  among that outfit's character's looks and wrapping. A new outfit or
  another character chosen in settings clears the pick: with "Surprise me"
  kept, the outfit id does not change when the character does, so the pick
  watches both.
- **The customization** (`companionCustomizationProvider`): the character
  (`CompanionSpecies.choosable`, the humans: Lotti by default, the
  grandpa, the aunt or the uncle), the skin tone, hairstyle, hair colour,
  eye colour (`eyeColour`, brown by default, chosen freely and never tied to
  the skin tone), outfit, sass (default `cheeky`) and whether she
  answers a spoken question aloud (`speaksReplies`, default on; only an
  explicit false mutes her). `loaded` says whether that is known yet — the
  stored value read (nothing stored counts) or set. It stays false while the
  read is out, and after it failed unless a change made meanwhile was then
  stored; her voice never guesses at a mute. A change made while the read is
  out shows at once and is kept apart, with every part any change touched; once
  the read lands only those parts are laid over what it found
  (`CompanionCustomization.adopting`), so a stored part never touched — a
  mute — survives, and a part switched and switched back still counts. The
  character and its outfit are adopted together — an outfit belongs to one
  character — so an outfit picked for Lotti during the load is never laid
  over a stored grandpa. A
  reload sync asks for meanwhile waits until then. Stored as JSON
  under
  `COMPANION_CUSTOMIZATION` in `SettingsDb` (the keys are in
  `lib/utils/companion_settings_keys.dart`, which sync reads too). It starts at
  the default — Lotti as the videos draw her — and refines when the load
  lands; a change made before that wins. A part a newer version wrote, an
  outfit that no longer exists or is another character's, or an animal
  stored as the character, reads as the default — but a change is laid
  over the stored JSON (`CompanionCustomization.toJsonOver`), so a part it
  leaves alone keeps what the newer version wrote, and sync never carries an
  older build's defaults over a newer device's choice.
- **Her settings are one page, and she never leaves it**
  (`CompanionSettingsBody`). She stands pinned, head to toe and as a
  portrait — two `CompanionSpeaker`s on one source, dressed for
  `companionSettingsDressedFor`, still unless cued, on seeds of their own so
  they do not blink as one — over her choices on a phone, capped at
  `ControlSizes.companionCard`, and beside them, larger, from two thirds of
  the desktop breakpoint up. Only the choices scroll, so the body needs a
  bounded height: the mobile page hosts it with `fillRemaining`, the
  desktop panel unscrolled. The choices are three tabs
  (`CompanionSettingsTab`): **Look** — who she is and what she wears, her
  hair, her skin and eyes, three groups rather than a box per control;
  **Voice** — whether she answers aloud and, with read-aloud on, everything
  Settings › Speech holds (the on-device voice, the cloud voices, the speed,
  and under *Advanced* the model and preparing audio ahead), the same
  widgets on the same `TtsSettingsController`; **Personality** — her sass,
  which she acts out when it is picked. The tabs share the width where
  their labels fit and scroll where a long translation does not; a tab
  opens at its top. *Hear me* speaks a sample under
  `companionSettingsVoiceSource` in the on-device voice chosen, which both
  figures lip-sync; it is offered only with read-aloud on and an on-device
  voice on this platform, asks before the model is downloaded, turns to
  *Stop* while she speaks, and leaving the page ends it. With the companion
  on, the settings tree drops the Speech leaf (`buildSettingsTree`): the
  voice and the figure it speaks from are set in one place. The route
  stays, so a link to `/settings/speech` still opens.
- **Her voice follows her character until the user picks one.** Choosing a
  character calls `TtsSettingsController.matchVoice` with the gender of
  `CompanionSpecies.masculine`: the grandpa and the uncle take the male
  on-device voice of the same number (`ttsVoiceOfGender`, `F2` → `M2`),
  Lotti and the aunt the female one. A voice the user picked
  (`TtsSettings.voicePicked`, set by `setVoice`) is never moved.
- **Swatches are shared out evenly** (`companionSwatchRowWidth`): nine
  colours that do not fit one row break five and four, never eight and one.
- **It syncs** as the Daily OS greeting name does, last write wins:

  ![Speaking with the on-device voice](diagrams/companion-7.svg)

  <details>
  <summary>Mermaid source</summary>

  ```mermaid
  sequenceDiagram
    participant Page as Settings page
    participant C as Customization controller
    participant DB as SettingsDb
    participant Out as Outbox
    participant Peer as Other device
    Page->>C: set(customization)
    C->>DB: saveLocalSettingsGroup(JSON, stamp)
    C->>Out: SyncMessage.companionCustomization (debounced 250 ms)
    C->>DB: SYNCED_AT = stamp
    Out-->>Peer: message
    Peer->>Peer: saveSettingsItemsIfNewer (value, stamp, SYNCED_AT)
    Peer->>Peer: settingsNotification, controller reloads, never sends back
  ```

  </details>

  A customization stored but never published — while the outbox failed — is
  published once on the next load. A reload that a `settingsNotification`
  triggers while a local save is still committing waits for the save, so the
  page never shows the value the save is replacing. "Send settings" re-sends
  it with the other preferences.
- **Dressing** (`CompanionCustomization.dress`) lays the skin tone, the hair
  colour and the eye colour over the
  outfit's palette and sets its hairstyle; the outfit keeps
  its clothes and props. A deeper tone deepens plain lips, never lipstick an
  outfit paints (the rock look's red). `asCharacter` is how settings
  switches character: it clears the outfit, since outfits belong to one,
  and sets the hairstyle to that character's own
  (`CompanionSpecies.hairStyle`: the bun, the grandpa's short cut, the
  aunt's bob, the uncle's curls). As the character it already is it changes
  nothing, so tapping the chosen character's chip again never discards its
  outfit or hair.

Every part combines with every other, and none is named after a people:
skin tones are numbered, light to deep, and a screen reader says "Skin tone
3" (seven tones; the seventh, the deepest, was added last so a stored tone
keeps its number). Ten hairstyles share one dispatch,
`hair_styles_painter.dart`: each has
a back layer (behind the head and body), a front layer over the forehead
whose outline also shades it, and hanging parts that trail the head's motion
by the hair lag — the locs and the bob's ends; the bun keeps its painter,
`hair_painter.dart`, and the short and balding cuts theirs,
`short_hair_painter.dart`, and long, waves and ponytail theirs,
`long_hair_painter.dart` (the long sheets, the waves' ends and the tail
trail the lag). Neither close crop takes the lag. The bun's knot sits at
`bunCentre`, out beside the jaw where it shows; its waves and strands are
clipped to the hair and its sheen kept soft, so a dark colour reads as hair.

**A hat sits on the hair, not in it.** `hatSeat` gives each style a lift and
a widening about the hairline, and `seatHat` draws the beret, flat cap or
beanie through it: none for close styles, a little for the bob, locs, long
hair, waves and curls. An afro has no seat — `hatSeat` is null and
`seatHat` draws nothing — because a hat drawn for a head reads as floating
in it; a hat made for an afro would be a drawing of its own. An animal
wears a hat as the plain head does.

**A brow travels only as far as a brow can.** `browShape` turns a raise and
a tilt into the brow's inner end, peak and outer end: `browLift` saturates
the raise smoothly at `browMaxRise` and stops a fall at `browMaxFall`, and
the tilt is limited and gives way as the brow rises. The sum of mood,
gesture, flourish and spring overshoot reaches the painter unchanged; only
the geometry is bounded, so one brow up on a skeptical face no longer hooks
off the eye. Balding's
front is only a tuft over each ear and the light on the bare crown, so its
hairline is empty and `drawForeheadShadow` casts nothing. The curls and the afro are built of coils: a jittered,
staggered grid of puffs inside the hair and one on each point of its outline,
painted bottom-up so each overlaps and shades the one below, each lit as the
sheen lights the hair at its place, so the silhouette is scalloped and the
volume reads at 40 pixels. The afro's front mass comes down her sides to her
ears, leaving only its underside to the back layer. The locs sweep back from
the hairline to points spread over the crown, and each loc is a rope with a
shaded side, a lit one and slanted twists. The jitter is a fixed hash, never
`Random`, so a frame never shimmers.

# The grandpa, the aunt and the uncle

They are species of the same rig (`CompanionSpecies.grandpa`,
`CompanionSpecies.aunt`, `CompanionSpecies.uncle`) with clothes of their
own, none of them Lotti's or each other's. The painters ask the species'
traits rather than its name where a trait will do: `legs` (bare under a
dress, trousers, or an animal's paws) picks the leg painter, `shoes` the
trousers' footwear (brogues, high-tops or boots), `cuffedTrousers` the
turn-ups, `bearded` the beard, `lashes` the flicked lashes at the eyes'
outer corners, `aged` the laugh lines — an unaged face draws none, and
its brows fuller (`drawBrow`'s `fullness`) — `masculine` a man's face and
build, and `stubble` a shadow along the beard's outline (`drawStubble`). A
man's face takes every cue at once, since any one alone still read as a
woman's: narrower eyes with a smaller iris and a lighter lash line
(`drawEye`'s `open`, `irisRadius`, `lashLine`), heavy straight brows set
lower (`browShape`'s `arch`, `fullness`), a broad nose with a shaded bridge
(`drawNose`'s `broad`), thin lips (`drawMouth`'s `lipWeight`) in the skin's
own colour (`CompanionSkinTone.naturalLips`, laid on in `dress`), the
squarer jaw of `facePath`'s `jaw` with shade along its edge and under the
cheekbones, and no blush. Below the head: a thicker neck with an Adam's
apple (`drawNeck`), and a broad, straight shirt
(`tuckedTopPath`'s `broad`). Their garments' colours sit in
`CompanionPalette` (`model/companion_palette.dart`) beside hers, each
defaulting to its everyday outfit; the uncle's tee takes the shirt's
colours, his chinos the trousers', his beanie the cap's. Only the upper
garments and the sleeve are dispatched on the character itself, since each
character's are its own:

| Painter | Draws |
|---|---|
| `rig/trousers_painter.dart` | the trouser legs, straight from hip to hem, their turn-ups, and the character's shoes; the seat and waistband, in the torso frame; `tuckedTopPath`, the outline of any top tucked into them |
| `rig/grandpa_outfit_painter.dart` | the shirt, then the trousers' top over its tucked hem, the braces, the collar and the bow tie; the shirt sleeve rolled to the forearm |
| `rig/grandpa_head_painter.dart` | the beard, the moustache and the flat cap |
| `rig/aunt_outfit_painter.dart` | the boiler suit in the trousers' colours, its zip, chest pocket and open collar, then the seat and the belt over the band; the short sleeve turned up above the elbow |
| `rig/uncle_outfit_painter.dart` | the seat, the untucked tee, the bomber's two open fronts with their ribbed hem and collar, and the headphones on the collarbones; the jacket sleeve to a ribbed cuff at the wrist |

Her hoops (`EarringKind.hoop`), her headband (`CompanionLook.headband`) and
his beanie (`CompanionLook.beanie`) sit with the other things worn on the
head, in `head_painter.dart`.

His half-moon readers sit with the other frames in `head_painter.dart`
(`CompanionLook.readingGlasses`).

**The beard goes under the mouth, the moustache over it.** Inside the human
face the order is laugh lines, beard, mouth, moustache, so every mouth shape
opens over the beard and the moustache tops the upper lip.

**A bounce of joy never parts a tucked top from the trousers.** Like
Lotti's legs, trouser legs hang from the pelvis, which a bounce never moves; the seat
rides on the lifted torso frame. The seat reaches 30 below the waist, past
the legs' tops at the hips, and a bounce lifts it by at most a few units, so
a test walks each leg from the waistband to the ankle at the biggest bounce
and finds no gap.

`full` is head to toe, wide enough that both wrists stay inside it with room
for the hand in every gesture (a test walks each gesture through its phases).
`bust` is head, shoulders and raised hands, square, for small sizes.

A host cues her through `CompanionController.play` (a gesture once) or keeps a
gesture up with `CompanionView.holding` (`CompanionAnimator.hold`): played at
once, bounce of joy and all, then held in its settled phase — no replay, and no
bounce from it or her mood while it stands settled. Replayed at every hold, a
verdict kept up on the goal card for minutes bobbed her upper body three times a
second and restarted its phases every second or so. A gesture played over a
hold — a reaction while she reads — runs its course and hands back to it.
`CompanionController.gesture` reads the gesture in play;
`CompanionController.flourish` pulls a face and `flourishing` reads it (see
[flourishes](#flourishes-and-beats)).

# Reactions

`companionReaction(approval, sass:)` is how a host says how a piece of work
went: approval from `minApproval` (-3) to `maxApproval` (+3), sass `warm`,
`cheeky` or `sassy`. Each cell is a `CompanionCue` — a mood and a gesture to
hold. Warm is encouraging whatever happened; sassy is hands on hips, slow
claps and eye rolls. Two rules hold across the table, and its tests keep
them: her smile never falls as approval rises, and warm uses none of the
sassy faces or gestures. Disapproval stops at sass: no reaction is hurt or
sad, and none is ever tied to a notification.

The sass is the person's: Settings › Preferences › Companion stores it in her
customization (`CompanionCustomization.sass`, default `cheeky`), and
`CompanionSpeaker` hands it to her view, so every read — the AI summary, the
Day briefing, onboarding — reacts with it. Picking a level in settings has
the preview take a slip that way, so the difference shows before a read. The
goal card does not read it: it uses the table's warm end by design.

# Her face on the words

While she speaks, her face follows how the words land, not only the host's
mood. `readTones` reads the clip's text — Markdown and all — into cues, one
at the first character of each line and each sentence in it, with an
approval on the reaction scale or null where the words read neither way:

- A sentence's own words decide its tone: a short English and German list
  of word beginnings and phrases ("finish", "well done", "overdue",
  "blocked", "erledigt", "überfällig"), plus emoji that read the same in any
  language (✅ 🎉 ⚠️ ❌). Praise denied ("not done") counts as a concern,
  trouble denied ("no blockers") as good news; the sum is clamped to the
  scale.
- A sentence that reads neither way takes its **section's** tone, set by the
  heading above it, so every line under "⚠️ Risks" keeps her concerned.
- A report in another language reads neither way except by its emoji; the
  agent marking tone in its own report is the later step (plan 2026-10-12,
  "Revision").

`ToneTrack.read` times each cue with the mouth's `timeOf`, so a tone starts
when the voice reaches its sentence. `CompanionSpeaker` builds it with the
mouth, from the same clip, so the two never belong to different clips, and
drops both when the utterance ends.

`CompanionView` asks the tone for the approval at the playhead each frame,
as it asks the mouth for its shape:

![Her face on the words](diagrams/companion-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> HostMood
  HostMood --> Reaction: playhead in a sentence with a tone (its gesture cued once)
  Reaction --> Reaction: the tone changes (the new reaction's gesture cued once)
  Reaction --> HostMood: a sentence with no tone, or the playhead leaves the track
```

</details>

In a reaction her mood is `companionReaction(approval, sass:).mood`; the
gesture is played once when the tone changes, not held, so her talking
gestures resume after it. `sass` is warm unless the view is given another;
`CompanionSpeaker` gives the person's.

# Flourishes and beats

A reaction changes her face only when the tone changes, so a run of praise
would get one thumbs up and then nothing. On top of it runs a second,
face-only layer.

**Flourishes** (`CompanionFlourish`) are faces she pulls for a moment: a
brow pop, one brow up, the side-eye, the look over the glasses (chin down,
eyes up), a wink, a smirk, narrowed eyes, a head tilt. Each is a handful of
face and head offsets with an envelope — a quick rise, a hold, a fade over
its last third — that `CompanionAnimator.flourish` adds to the mood's and
the gesture's targets, pulling her gaze towards its own unless `lookAt` fixes
it. It never touches the arms, so it lands in the middle of a talking
gesture or a held reaction. The wink is the one that needs the pose:
`CompanionPose.wink` shuts one eye on top of `blink`, and both head painters
draw each eye at `blinkOf(side)`; it is applied unsprung, so it stays quick.

![Flourishes and beats](diagrams/companion-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> None
  None --> Showing: flourish(face)
  Showing --> Showing: flourish(another) replaces it
  Showing --> None: its duration runs out
```

</details>

**Beats** (`SassBeat`) are what a sentence turns on, read by `readTones`
alongside its tone: a question, an exclamation, a turn ("but", "however",
"aber"), the same thing again ("again", "still", "immer noch") and the wait
over ("finally", "at last", "endlich"). Words outrank the stop, so "Is it
finally done?" is a "finally". A cue with a beat is kept even in the same
tone. A word's beat gets a cue of its own at the word, so the side-eye lands
on the "but", not on the sentence's first word; a question or an exclamation
is cued at the sentence's start. `companionBeat(beat, approval, sass:)` maps each to a flourish: warm
only tilts her head or pops her brows; cheeky and sassy add the side-eye on a
turn, narrowed eyes or the look over the glasses on a slip said again, and a
smirk or a wink on praise exclaimed. Good news said "again" or "still" is
never scolded.

**Her last word** (`companionSignOff(approvals, sass:)`): when a read ends,
the view looks at every approval it held and pulls one more face — a wink
for all good news (a smirk, sassy), for only trouble a head tilt, a raised
brow or the look over the glasses, and for both the side-eye at full sass.
Words that read neither way leave her quiet. The speaker's playhead goes
null for a pause and for a stop alike (`TtsPlaybackStatus.stopped` covers a
finish and a user stop), so the view tells a read heard out by how far the
voice got: within a quarter second of `ToneTrack.end`, when the last word is
spoken (the clip's end for a track built without one). A read cut short
has no last word and keeps its place, so a resume does not pull the current
beat's face again.

![Flourishes and beats](diagrams/companion-10.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Reading"]}
  [*] --> Quiet
  Quiet --> Reading: playhead inside a tone
  Reading --> Reading: a new cue (its beat's face, if any)
  Reading --> Paused: playhead null short of the words' end
  Paused --> Reading: the same tone again
  Paused --> Reading: another tone (starts afresh)
  Reading --> Quiet: playhead gone at the words' end / companionSignOff
```

</details>

![Flourishes and beats](diagrams/companion-11.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["P"]}
  P[playhead] --> T[ToneTrack.indexAt]
  T -->|new cue with a beat| B[companionBeat] --> F[animator.flourish]
  T -->|tone changes| R[companionReaction] --> G[animator.play gesture]
  T -->|words heard out, then over| S[companionSignOff] --> F
```

</details>

# Reading along

Her stage shows the summary she reads as a read-along (`ReadAlongView`,
`ui/read_along_view.dart`) above the transport's dock. The summary is a
`ReadAlongPassage` — the Markdown the host gave, each line without its
Markdown, which is exactly the text the voice was given — so the sentence
being spoken is known from the playhead and the mouth track:
`passage.sentenceAt(position, track.timeOf)`, the last sentence whose first
character the track has started. That sentence stands out, the ones already
said step back. A clip of other words (another reading under the same
source) lights nothing; while a clip is still being made the track is the
words alone (`TextLipSync`), so the highlight is an estimate until the file
is whole.

The view keeps the current sentence in sight until the reader scrolls: it
scrolls the line the sentence starts on (`RenderParagraph.getBoxesForSelection`
and `getOffsetToReveal`) to a third of the way down, so a paragraph taller
than the pane is followed too, instantly under reduced motion; then it stops
following and offers "Follow along". Tapping a sentence does not move the
voice. On a phone her bust heads the page at `ControlSizes.avatarHero` and
folds to `avatarCompact` once the text is scrolled; on a wider window the
read-along and its dock stand beside her full figure, on one stage: the
page paints `CompanionStageGround` (its light fitted to her half,
`figureWidth`, and its vignette) under both halves, and she is drawn with
`ground: false`, keeping only her floor shadow, so no seam runs between her
and the words.

# Gotchas

- Hair has to fit the `bust` window: it leaves about 106 head units above
  the face's centre, and the bun tops out at 90. The afro is drawn wider
  than tall so its curls stop near 99; a taller style would be cut off on
  every bust (`hair_styles_painter_test.dart` measures the silhouettes).

- `CompanionPose` is rebuilt field by field in `_withTrail` to add the hair
  and hem lag; a new pose field must be carried there too.
- `SpeechEnvelope.fromWav` takes 16-bit PCM only.
- Her ticker runs for as long as she is mounted, so a widget test of any
  surface showing her pumps frames by hand; `pumpAndSettle` never settles.
- The illustration colours are deliberately not design-system tokens; the
  [design system](design_system/) governs interface colour, not a drawing's.
