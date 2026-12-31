---
type: Feature Module
title: Onboarding (FTUE)
description: The first-run path to the "speak a thought, watch it become a task" moment — a dedicated measurement store, an auto-show cadence, and two independently gated walkthroughs.
resource: ../../lib/features/onboarding
tags: [onboarding, ftue, metrics, activation]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-31T11:00:00Z }
stale_after: 2027-03-04
sources:
  - id: src
    resource: ../../lib/features/onboarding
    title: Onboarding feature source
    last_modified: 2026-12-29
  - id: metrics-db
    resource: ../../lib/database/onboarding_metrics_db.dart
    title: OnboardingMetricsDb
    last_modified: 2026-06-22
---

Onboarding guides a brand-new user to the core moment — **speak a thought, watch
it become a structured task** — and measures whether that landed.

**Status:** the measurement substrate, the welcome and connect-your-brain front
door, the first task made on the real task page under her guide, the auto-show trigger and re-show cadence, and
the Settings → Onboarding replay entry are implemented. The D1 return loop is
not.

**The welcome has no config flag** — it is released to everyone, with cadence and
completion state as its only gates. It is the **sole** first-run setup path; the
pre-FTUE provider-selection modal and setup-prompt service have been deleted.

The separate [Daily OS walkthrough](daily_os_next/ui-surfaces.md) remains in a
dark launch behind its own flag.

# The flow

![The flow](diagrams/onboarding-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["KEY"]}
    L[First launch · no provider configured] -->|eligible| W[OnboardingWelcomeModal]
    L -->|budget spent / already completed| NONE[no auto-show · replay via Settings › Onboarding]
    W --> WL[welcome · the companion + her promise + CTA]
    WL -->|Continue with email · account on offer| AC[account · address, then code]
    AC -->|signed in · Use my own key| CN
    AC -->|signed in · the account has AI| AR
    AC -->|close| SK
    WL -->|Get started with one key| CN[connect · the recommended card, chosen]
    CN -->|Other providers| CNO[the remaining provider cards]
    CN -->|Continue with the chosen provider| KEY[the key · verified live]
    CNO -->|choose a card| CN
    KEY -->|Connect| AR[areas · she says the key worked]
    AR -->|Continue| MK[a blank task in the first chosen area it can be guided in]
    MK -->|written| TP[pop · the real task page, her guide on it]
    MK -->|could not be written| DONE
    AR -->|Continue · no such area| DONE
    AR -->|Make a resolution| GS[pop · the guided goal setup]
    WL -->|Explore with sample data| DEMO[the demo world · nothing recorded]
    WL -->|close| SK[skip → onDismiss · no persistence, grace period preserved]
    CN -->|close| SK
    KEY -->|close| SK
    AR -->|close| DONE[pop · the welcome is completed, the key is kept]
```

</details>

**Four panels, each asking for one thing — and then the app itself.** Nothing optional stands between
the welcome and the key, and no panel exists only to be tapped away: a
connected key opens the areas directly, and that step's bubble is where the
connection is confirmed. Her look and her voices are settings (Settings ›
Companion, Settings › Speech), not steps of the first run.

**A build with an account service has one more panel, and it is optional**: see
[Signing in, where an account is on offer](#signing-in-where-an-account-is-on-offer).

**The first task is not a panel.** Onboarding has no surface of its own for
it: the areas step makes a real, blank task and opens its page — see
[The first task, on the real task page](#the-first-task-on-the-real-task-page).

**Or a resolution.** Under the chips the areas step has a second, quieter
button, "Make a resolution" (`OnboardingCategoryView.onResolution`, disabled
until an area is picked). It writes the same areas, completes the welcome and
then, in place of the first task, `OnboardingWelcomeModal.show` beams to
`goalSetupPath`, the [guided goal setup](goals.md).

**The areas step also chooses the model that setup runs on.** The guided setup
resolves only the device's Settings default profile, which a fresh install
does not have. So either ending of the step calls
`_defaultToConnectedProfile`: when no default is chosen, the profile seeded
for the just-connected provider becomes it; a default someone chose is kept
(one set for TinyASR alone gives way to a provider that can think),
and a failed write is logged and never blocks the step
([ADR 0197](../../docs/adr/0197-goal-coaching-is-on-by-default.md),
[profile resolution](ai/profile-resolution.md)).

**Skipping preserves the grace period** — it records no completion, so the
welcome remains eligible to reappear within its cadence budget.

It is not, however, storage-neutral: the modal records a `welcomeSkipped` event,
and the auto-show path has already written the shown count and first-shown
timestamp *before* opening. What closing it costs you is a slot in the
cadence budget, not the offer itself.

# One stage for every step

Every step is built on one layout, `OnboardingStage`
(`ui/widgets/onboarding_stage.dart`), so that nothing moves between steps but
what the step is about. From the top:

- **A bar**: the way back, the progress, and the close button. Both buttons
  are in place on every step past the welcome, disabled — not removed — where
  a step cannot use them: back from the areas (a connected key is not undone
  here), close while the key is being set up or the areas and the first task
  written (`showBack`, `showClose`). The
  progress
  (`OnboardingProgress`) is three segments, one per thing asked for — the key,
  the areas, the first task — filled when done and part filled while in
  progress (the third is never filled here: writing the task is the
  last thing Continue does before the modal closes), in a neutral ink: the accent is the main button's. The welcome
  shows none, since nothing is started and its tray lists the three things.
- **The companion**, standing full length at one height on every step of a
  screen: full size only on a tall one (`OnboardingStage.fullFrom`), a size
  down on most phones and small on a short screen or window
  (`compactBelow`) — the tray, where each step's content is, needs the room
  more than she does.
- **Her speech bubble**, outlined on the panel's own surface so it reads as
  her speaking and not as one more raised block, with the step's headline and
  a second line on every step and phase.
- **A tray** holding the step's own content under an optional caption
  (`OnboardingTrayCaption`, a size below the labels it names) with a helper
  line under it, then the foot: a link a size below the main button, when
  the step has one (the welcome has two where an account is on offer), and
  the main button. The button is pinned at the tray's
  foot, so it is at one height either way, and a step without a link gives
  that room to its content.

**The bubble is one height on every step**: a headline over three lines on a
phone and two in the wider dialog (`OnboardingStage.bubbleHeight`), measured
from the very styles and text scale it is drawn in, its words from the top.
Every step's words are written to fit it, so the headline and the tray start
at the same height throughout; longer words or larger text grow it.

The host sets how tall a step is (`OnboardingStageHeight`): on a phone the
screen below the status bar, in a window what the window allows up to a
phone's height. **The tray takes exactly what is left**, its foot pinned and
only what is over it scrolling, under a fade where it runs into the foot — so
a list that opens never pushes the main button away, and she and her bubble
never move. Content starts at the top of the tray, at the same height on
every step.
Where no host sets a height the tray is its content's height or its least,
whichever is more.

**The tray takes the rest by its own layout** (`RenderStageColumn`). A column
cannot: under the modal's scroll view its height is unbounded, so nothing in
it can be told to take what is left.

**On a phone the panel is the whole screen**, so there is no dimmed app
around it to tap, and the close button in the bar is the way out on every
step. In a window the panel is a dialog, and a tap outside it closes the flow
on the welcome only: past it, one stray click must not throw away a key.

**Choices look one way.** Every choice is made on one
`OnboardingSelectableSurface`: a quiet outlined surface, the chosen one
marked by the accent on its outline and a check — never a solid fill, which
is the main button's alone. The provider cards (`OnboardingProviderCard`)
and the chips (`OnboardingChoiceChip`: an area, "Add your own") are built on
it, with one label style and one corner radius.

**System back and Escape do what the bar does.** On a step that shows the
back arrow they go back with it, or do nothing while it is disabled, instead
of closing the flow; on the welcome, which has none, they close it. The stage
catches them itself (a `PopScope` in `OnboardingStage`), so no step can opt
out; during a crossfade only the arriving step answers, so one press never
goes back twice.

**The keyboard does not resize the route.** The room it takes is added below
the panel instead, so the key field can be scrolled clear of it.

# Signing in, where an account is on offer

`accountAvailableProvider` ([account](account.md)) decides. Then the welcome's main button is *Continue with
email*, *Use my own key* and the demo are the two links above it, and both her
promise (`onboardingCompanionWelcomeLine`, `offersAccount`) and the first of the
three things name both ways in. Everywhere else the welcome is as it always was, the key
leading. **Someone signed in already gets the last face of the step below in
place of the welcome**, since asking them for a key could be asking for what the
account already has.

`OnboardingAccountPanel` is one step of the flow with three faces on the same
stage: the address, the code, and that it worked. It shows no progress, since
it is none of the three things. Back from the code is the address; back from
the address is the welcome; once signed in there is no way back, the code
being spent.

**A right code leads on in one move.** While it is checked the code stays up and
she thinks. `AccountSignInController` takes at least 0.6 seconds, so the keyboard
is down before anything changes, and waits up to two for the account's AI. Then
one fade (`OnboardingStepFade`, the one between all steps) brings the last face
with all it has to say. Only a slower answer still shows "one moment" there.

`show` first waits for the keystore to say who is signed in, two seconds at the
most, so the offer never changes while someone is about to tap it. Only one
welcome is ever open: the launch may ask for it just after the user opened it
from Settings, and a second one would greet them again once they are done.

**The last face goes by the account's AI** (`accountAiControllerProvider`,
[account](account.md#the-ai-it-brings)):

| The service | What it says | Main button | Link |
|---|---|---|---|
| is being asked | one moment | busy | none |
| has AI | she can think, listen and read aloud; where requests go | on to the areas | the own key |
| has none | one key is still needed | the own key | look around |
| did not answer | why | try again | the own key |

Going on with the AI counts as connecting a provider, of the type `lotti`.
Leaving instead keeps the account but counts as closing the welcome: it is
recorded as `welcomeSkipped` and the welcome may show again, now starting on this
face. She says nothing aloud on this step.

# The one key

The connect step (`OnboardingConnectPanel`) is built around one message: a
single API key is all it takes. It leads with one card,
`onboardingRecommendedProvider` (Mistral), under the tray's *Recommended*
caption and already chosen, with what its key covers in place of a tagline —
the seeded Mistral profile names a thinking, a transcription and a read-aloud
model. Every other provider (`onboardingOtherProviders`) waits behind the
*Other providers* disclosure. **A card chooses; only the main button goes
on**, and it names the provider chosen ("Continue with Mistral"), so no tap
on a card is a surprise. The cards wear no brand colour, so nothing but the
chosen one reads as chosen. The key step shows the same card under "Your
provider", with the state of its connection inside it in place of a check of
its own; once the key checks out she says so, and the button reads
"Continue with …" there too. The demo AI sheet reuses the panel without her, and states the
recommendation as a plain subtitle instead, and leaves TinyASR out, since it is
there to run the demo's agents.

**TinyASR has a download where the others have a key.** It takes the same place
in the flow (`OnboardingSpeechModelPanel`): nothing is fetched until the button
is pressed, the model of the language picked (at first the device's own) is
downloaded with its progress in the card, and only then are the provider, its model row and its seeded profile written. A
failure says so in the card and the same button tries again. A TinyASR provider
that already exists is kept instead of adding a second. It then sets up the
areas and the Settings default as any provider does, with these differences, because its profile can only
[transcribe](ai/profile-resolution.md#speech-only-profiles):

- new areas get the profile and automatic transcription, but no task-agent
  template;
- a reused area keeps the profile it has, so its agents keep the model they
  think with;
- the first task opens without her guide, which promises a title that only an
  agent can write;
- a provider that can think, connected in a later run of the flow, replaces it
  as the Settings default, unless the user gave the profile a thinking model.

# The companion

The [companion](companion.md) leads onboarding
(`ui/widgets/onboarding_companion.dart`) **whatever her own flag,
`enable_companion`, says**; the flag keeps gating her everywhere else in the
app. Her lines sit in speech bubbles (`OnboardingSpeechBubble`) whose tail
points at her.

She stands on the stage on every step of the welcome, at the same size, and
the bubble under her is that step's headline. On the task page she is a bust
beside her words.

- **The welcome.** Her bubble is her greeting, then the one key she needs
  (`onboardingCompanionWelcomeLine`). The tray lists the three things in
  order; the main button starts on the first, the demo is the link above it.
  `OnboardingHeroPanel` keeps its `heroStyle` artwork and its own promise only
  where a host passes no companion — the animation gallery.
- **The connect step.** She recommends the one key in her bubble.
- **The key step.** She is built for the key check as the user sees it
  (`OnboardingCompanionBeat.ofKeyCheck`): waiting while the field is empty,
  thinking while the key is checked and while the provider is set up after
  Connect, a thumbs-up when it is verified, a shrug when it is turned down.
  Her bubble asks for the key and says how to get one, but she says nothing
  aloud there; the status line under the field carries the answer.
- **The areas, and her first words.** The key step leads straight here, so
  this is where she says it worked: she celebrates over a bubble
  (`OnboardingCategoryView.companion`) that opens with her first words and
  goes on to explain the areas — one line, said as one. The provider's seeded
  profile is resolved (`onboardingFirstWords`, `resolveByProfileId`) and,
  where its read-aloud slot names a cloud voice — Mistral's does, Voxtral —
  the bubble opens "There, now you can hear me too!" and she says the whole
  line in that voice, in the app's language (`OnboardingCompanion.cloudVoice`).
  That line needs no device voice or model: it is fixed text, sent to the
  provider the user has just connected. It does need the read-aloud flag,
  which is on by default (ADR 0197): switched off, she stays silent here
  too, so the switch means no voice anywhere. Without such a voice,
  or when the profile does not resolve, the bubble opens with her being ready
  instead, and she speaks only by the rules every other line follows. While
  the profile is still being resolved the bubble shows that same line but she
  does not say it: said that early, it would start in the voice on hand and
  start over in the cloud voice a moment later. A lookup that fails is final
  (`onboardingConnectedProfileProvider` does not retry), for the same reason.
- **The first task.** On the task page she is the guide
  (`OnboardingTaskGuide`): her beat follows the task
  (`OnboardingCompanionBeat.of`), and her line is the guide's title and text.

Each moment is an `OnboardingCompanionBeat`:

| Beat | When | She |
|---|---|---|
| `welcome` | the welcome panel | waves once |
| `key` · `keyChecking` · `keyVerified` · `keyRejected` | the key step, by its check (`ofSpeechModel` maps TinyASR's download onto the same beats) | waits · holds `think` · thumbs up · shrugs |
| `account` · `accountChecking` · `accountReady` | the account step: something to enter, the code being checked, signed in | waits · holds `think` · thumbs up |
| `areas` | the area step, reached as the key works | celebrates once, saying her first words |
| `recommend` | the connect step | presents the recommended card once |
| `prompt` | the guide on an empty first task | waves once |
| `listening` | a take is running on the task | holds `listen` |
| `thinking` | the task has content but no title yet | holds `think` |
| `created` | the task has its title | celebrates once |

A held gesture is `CompanionView.holding`: replayed whenever it relaxes, for as
long as the beat lasts.

**Her lines are the captions on screen.** Each beat's line is the headline the
surface already shows. She speaks it only where the voice is on hand —
`enable_ai_summary_tts` on, a device voice, and its model **already
installed** — and never starts the model download: on a true first run she is
silent and the caption carries the words, the areas' line in a connected
provider's cloud voice excepted. The line is `null` while a take is
running, which stops her, so she never talks into the recording. Turning
read-aloud off, here or by sync from another device, silences her at once,
the areas' line in a cloud voice included; switched on, the line that is up
is said once. The welcome's
promise is said once per modal: back on the welcome from the connect step, she
waves but stays quiet.

**Each step speaks under its own source id**
(`OnboardingCompanionBeat.sourceId`: `onboarding-companion-` plus the step).
The steps crossfade, so the outgoing step is disposed after the incoming one
has started speaking; with one shared id, its `dispose` would stop the new
line. A new line instead stops whichever onboarding line is still playing, and
leaving a step ends only its own. She is dressed for one subject on every step
(`OnboardingCompanion.dressedFor`), so her outfit does not change between them.

**Her writes to the voice run after the frame.** A line changes in
`didUpdateWidget`, and leaving ends it in `dispose`; both run while the tree
builds or tears down, when Riverpod refuses a provider write. Written there, the
voice's `stop` threw before reaching the player and was swallowed, and she
talked on over the recording; `_sayLater` defers each to a microtask.

# The first task, on the real task page

Onboarding shows nothing the app does not show again. The step that used to
be a capture panel of its own — a round voice button, starter suggestions, a
"Rather type?" dialog and a preview card — is gone; the first task is made
where every task is made.

![The first task, on the real task page](diagrams/onboarding-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
    participant A as Areas step
    participant S as OnboardingFirstTaskService
    participant G as taskPageGuideProvider
    participant P as Task page (TaskForm)
    participant U as User
    A->>S: createFirstTask(first chosen area)
    S->>S: read the area from the repository
    S->>S: createTaskEntry · blank, open, the area's profile
    S->>S: assignCategoryDefaultTaskAgent · waits for content
    S-->>A: the task (null if it could not be written)
    A->>G: showOnboardingTaskGuide(taskId)
    A->>P: pop the modal · beam to /tasks/<id>
    P->>G: watchTaskPageGuide(taskId)
    G-->>P: OnboardingTaskGuide, between header and content
    U->>P: the action bar's microphone · speak · Stop
    P-->>U: recording → transcript → the agent's title and checklist
    U->>G: "Got it" or close · dismiss(taskId)
```

</details>

**The task is made the way the Tasks page's create button makes one**
(`OnboardingFirstTaskService`, `services/onboarding_first_task_service.dart`):
blank, open, carrying its area's inference profile, with the area's default
agent assigned and waiting for content ([task agents](agents/task-agents.md)).

**Which area.** The first chosen one, in the order the options are shown (not
the order they were tapped), that a spoken task can actually be guided in:
`automaticInferenceEnabled` is true (the recording is transcribed) and
`automaticAgentWakesEnabled` is not false (its agent may act unasked). Every
area onboarding creates qualifies; a reused one the user had switched either
off in keeps that choice and is passed over. If none qualifies, no task is
made and the flow ends on the areas — the guide never promises a title that
cannot arrive.

**Its agent starts with automatic updates on**, whatever the area's default
(`assignCategoryDefaultTaskAgent(automaticUpdatesEnabled: true)`). The
creation wake of a blank task is dropped by the content gate, and a transcript
only *wakes* an agent whose updates are on — otherwise it just marks the
report stale, and the task would never get its title.

**No agent, no guide.** `createFirstTask` reports whether the agent was
assigned. Where it was not (the area could not be read, or the assignment
failed) the task still opens, as a plain one, but the guide is not shown:
nothing would name the task, and the page's own first-run block offers the
agent there.

The one other difference from the create button is where the area
is read from: the repository, not the entities cache the button uses. The
area was written a moment earlier in the same flow and the cache catches up
off the notification stream — too late, so a task made from it would land
with neither profile nor agent. A task that cannot be written ends the flow
as closing the areas does; an agent that cannot be assigned leaves a plain
task, and both are logged under `LogDomain.onboarding`.

**The guide is a guest of the task page, not part of it.** The tasks feature
ranks below onboarding in the layer order and may not import it, so the page
offers a slot instead: `taskPageGuideProvider`
(`lib/features/tasks/ui/widgets/task_page_guide.dart`) holds at most one
`TaskPageGuide` — a task id and a builder — and `TaskForm` draws it in a
size-reported band between the header and the task's content, for that task
only. Onboarding fills the slot (`showOnboardingTaskGuide`); the page knows
nothing about who is guiding or why. The guide is not persisted: it lasts
until it is dismissed or the app is closed, and a dismissal names its task,
so a late one never removes a successor.

**The guide follows the task rather than driving it.** Its phase
(`OnboardingTaskGuidePhase`, `onboardingTaskGuidePhaseProvider`) is read
from what is really there:

![The first task, on the real task page](diagrams/onboarding-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["created"]}
    [*] --> invite
    invite --> listening: a take starts on the task
    invite --> thinking: content without a take (typed, a checklist)
    listening --> thinking: the take ends · the recording is linked
    listening --> invite: the take is discarded
    thinking --> listening: another take starts
    thinking --> created: the task has a title
    invite --> created: the user names the task
    created --> listening: another take starts
    listening --> created: the take ends on a titled task
```

</details>

A running take on this task outranks everything, then a title, then content.
"Content" is what the task page itself counts: a checklist, body text, or a
linked entry such as the recording — not a linked task, which the page shows
in a section of its own. The guide points at the action bar's microphone,
not at the first-run block's "Record a voice note" row: that block stands
down once an agent is on the task
([task detail](tasks/detail-composition.md#the-first-run-band)), which the
first task's is, while the microphone is on every task. "Got it" is offered
only once the task is created; the close button is there throughout. Either
leaves the task exactly as it is — a blank one included, as the create button
would.

**The funnel is counted from the same phases**
(`OnboardingTaskGuideFunnel`), each event once per task for the session, so
the page coming and going counts nothing twice: `firstAudioCaptured` (a
saved recording is linked to the task, `onboardingTaskHasRecordingProvider`)
or `typedCaptureUsed` (none is) together with `makeTaskTapped` when the task
first has content, and `realAha` when the task gets its first title with a
recording on it. A take that was discarded leaves nothing and counts as
nothing; a title that arrives with no recording is a task too, but not that
moment, and a recording made afterwards does not earn it. The first title
is seen whenever it lands (`onboardingTaskHasTitleProvider`), a take running
over it included, and nothing is counted or marked while the recording
answer is still loading (null), except that a title landing under a running
take is marked even then — a page that comes back to a titled task
knows its phase before it knows what is linked under it. The guide listens
to all three, so the answer arriving is what counts it. A title already
there when a take starts is not one that landed under it, and waits for the
answer like any other. All of this holds only while the guide is mounted:
once it is dismissed, or while its page is away, nothing listens, and what
happens then is counted on the next look or not at all. The
guide
hands them to the modal's own recorder with the provider that was connected.
`structuringFailed` and `structuringFloorUsed` are no longer emitted: there
is no structuring call of onboarding's own to fail, the task agent does that
work as it does for every task.

# A dedicated measurement store

Onboarding metrics live in their **own** database (`onboarding_metrics.sqlite`),
not in the journal. The separation is deliberate: activation measurement is
device-local, never synced, and must not entangle itself with user content.

**The first-seen signal is recorded at startup**, not when the welcome shows —
that way users upgrading into the build are tagged as the baseline cohort even if
they never trigger the welcome, which is essential for a clean before/after
retention comparison. The write is fire-and-forget with its own try/catch so a
metrics failure cannot surface as an uncaught startup error.

**Two funnel derivations are partitioned by event vocabulary**, so Daily OS
walkthrough events never shift the general FTUE active-day or activation metrics
even though both reuse the same store.

# Cadence

Auto-show is bounded: a small number of shows within a fixed window, persisted
under a private settings key prefix, and **retired entirely on completion**. The
Daily OS walkthrough mirrors the same cadence shape with its own prefix, so the
two never spend each other's budget.

Eligibility for the Daily OS walkthrough additionally requires a **real
readiness check** — the exact planner template, model/profile and provider chain
must resolve a thinking route — evaluated **read-only**, never creating the
planner. See
[Daily OS onboarding](daily_os_next/ui-surfaces.md).

# Where the consent flag is written

Onboarding sets a category's `automaticInferenceEnabled` to `true` at the moment
it creates the areas: having just connected a provider and picked those areas *is*
the consent. It is written **before** the first task is made, not because of it —
otherwise the flow would teach "speak and it transcribes" while the app stopped
doing so the next day.

It is not the only writer — the category settings form carries a switch for the
same flag — but it is the only place the flag is set *without* the user touching
one, which is why the consent has to be established by the step itself.

**Reused categories are the exception**: an existing `false` is the user having
switched automation off, so onboarding only fills in a `null`. See
[categories](categories.md).
