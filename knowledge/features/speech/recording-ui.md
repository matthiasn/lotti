---
type: Feature Module
title: Recording UI
description: "The one recorder every surface wears — a level line over a timed Stop — the strip, the task bar and the sidebar that carry a take across the app, Stop that saves and commits it, and the one way every check-in surface shows a recording's words."
resource: ../../../lib/features/speech/ui/widgets/recording
tags: [speech, ui, recorder, recording-strip, visualization]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-26T18:00:00Z }
stale_after: 2027-04-02
sources:
  - id: src
    resource: ../../../lib/features/speech/ui/widgets/recording
    title: Recording UI source
    last_modified: 2026-11-26
  - id: strip
    resource: ../../../lib/features/speech/ui/widgets/recording/strip
    title: The recording strip and the layer that shows it
    last_modified: 2026-11-28
  - id: homes
    resource: ../../../lib/features/speech/state/recording_homes.dart
    title: recordingHomesProvider and takeAwayFromHome — which takes the strip and the sidebar carry
    last_modified: 2026-11-26
  - id: sidebar-recording
    resource: ../../../lib/beamer/chrome/sidebar_audio_recording_section.dart
    title: SidebarAudioRecordingSection — the running take in the desktop sidebar's activity
    last_modified: 2026-11-26
  - id: session
    resource: ../../../lib/features/speech/state/recording_session.dart
    title: RecordingSession — start, stop, discard and the way back
    last_modified: 2026-11-28
  - id: decision
    resource: ../../../docs/adr/0168-a-stopped-recording-shows-its-words-at-once.md
    title: ADR 0168 — Stop commits the take, and its raw transcript shows before the summary
    last_modified: 2026-11-28
  - id: start-guard
    resource: ../../../lib/features/speech/state/recording_start_guard.dart
    title: decideRecordingStart — the one start rule the strip and InlineRecorder share
    last_modified: 2026-11-24
  - id: return
    resource: ../../../lib/features/speech/state/recording_return.dart
    title: Scroll offsets owed to an origin page, and the arrival signal
    last_modified: 2026-11-24
  - id: transcript
    resource: ../../../lib/widgets/transcript
    title: RecordingTranscript, FoldedWords and the shared transcript status
    last_modified: 2026-10-31
  - id: playback
    resource: ../../../lib/features/speech/ui/widgets/recording_playback.dart
    title: RecordingPlayback — a recording played lightly in a history row
    last_modified: 2026-10-31
  - id: assessment
    resource: ../../../docs/design/check_in_transcripts/assessment.md
    title: Check-in transcripts — the Goals/People assessment behind the shared look
    last_modified: 2026-10-31
---

The recording UI is **one recorder on every surface**: a level line, a
transport row whose red Stop carries the running time, and nothing else. A
task's microphone, a project's, a goal's check-in and a person's all draw the
same thing, and a field that takes dictation draws the voice with the same
bars. There is no orb and no VU meter: both drew the one number the level
line already shows, as the largest thing on the screen.

**A microphone starts the take at once, and the take lives where it was
started.** On a task's page the recorder sits at the foot of the task's
sticky action bar ([`ActionBarRecording`](#on-its-own-task)). Away from
it, the take shows in one place with the way back: on a phone, the
*recording strip*, a slim glass band along the bottom edge whose body takes
the user back; on a wide window, the sidebar's activity, whose card does
the same. Stop saves the take and commits it at once: its transcription
starts, and nothing takes the strip's place. There is no recording sheet any
more. The check-ins — a goal's and a person's —
record in place too, with [`InlineRecorder`](#the-inline-recorder), and
hand a running take to the strip when their screen closes.

Every recorder is made of the same parts in
[`recording_controls.dart`](../../../lib/features/speech/ui/widgets/recording/recording_controls.dart).
The check-ins lay them out as `RecordingStage`: one centred column whose
parts share one measure — the level line takes the
transport row's width (`RecordingTransportControls.rowWidth`: two rings, two
gaps and the Stop pill at its held width), so the two share their edges in
every host. Top to bottom:

- **The level line** — `RecordingLevelLine`, the app's one voice waveform
  ([`DesignSystemVoiceWaveform`](../../../lib/features/design_system/components/chat_input/design_system_voice_waveform.dart),
  see [the chat input](../design_system/component-contracts.md#one-chat-input-for-typing-and-talking)):
  thin accent bars travelling from *now*, at the right, towards the past,
  over a hairline that is what silence looks like, fading out at the oldest
  end. Each bar stands for 40 ms of the take wherever it is drawn, so the
  bars move at one pace on the recorder and in a chat field. The line keeps
  a window of normalised levels (`normaliseDbfs`, in
  [`recording_levels.dart`](../../../lib/utils/recording_levels.dart) — the
  one loudness scale, the chat recorder's too), one per recorder sample — a
  steady level too, so silence ages loud bars out — holds still while
  paused and empties when a take stops. Under reduced motion the hairline
  lies still and no bar is drawn.
- **The transport row** — `RecordingTransportControls`: discard ✕ and
  pause ⏸ / resume ▶ (filled glyphs, a size below the stroked ✕ so the
  two weigh the same) as 48px border-only rings either side
  of Stop, which carries the running time. Stop is the app's running-clock
  control,
  [`DesignSystemTimerPill`](../../../lib/features/design_system/components/buttons/design_system_timer_pill.dart)
  — the pill a task's *Track time* wears while it runs: alert red, a white
  stop square in an inset circle, the elapsed time (`formatElapsed` in
  [`entry_tools.dart`](../../../lib/utils/entry_tools.dart), `mm:ss` then
  `hh:mm:ss` — as a saved take's length, playback and a chat field's
  dictation clock read too) in tabular figures, its width held to `00:00`
  so the rings never shift mid-take. Here its whole body stops the take, so
  it is one button named *Stop* whose value is the time. The controls have
  one name and one key each on every surface (`discardKey`, `pauseKey`,
  `stopKey`). Taps are felt (a firmer one on Stop) when the user's haptics
  switch is on.
- **A footer**, where a host has something to add under the controls.

There is no per-take *Transcribe* option: a take linked to a subject whose
profile automates transcription is transcribed once stopped, and one that
is not, is not.

The level line is one semantics label the host names; it is a live region
where no status line of the host's announces each transition.

**A recorder shows no model or provider name, and no hint about what to
say.** Where the words are made is an implementation detail of the user's AI
profile, shown in its settings; the strip's leading part, or a check-in
sheet's title, says what the recording is about.

The dBFS values come from `AudioRecorderController`, which samples amplitude
every 20 ms. See [the speech overview](overview.md).

# The recording strip

Every microphone that is not a check-in's goes through one call,
`RecordingSession.start` in
[`recording_session.dart`](../../../lib/features/speech/state/recording_session.dart)
— a task's, project's, goal's and entry's action bar and the Add sheet's *Record a
voice note* (all through `EntryCreationService.startRecording`), a task's
first-run actions, and a goal's charter card and reflection voice note. It:

- asks the one start rule,
  [`decideRecordingStart`](../../../lib/features/speech/state/recording_start_guard.dart),
  which `InlineRecorder` asks too. `AudioRecorderController.record` is a
  toggle that would stop a running take and file it under the new subject,
  so: nothing running is **start**; a take already running for this subject
  is **attach** — nothing opens over the page, since the take already shows in
  its bar, on the strip or in the sidebar, and the caller gets that take's
  own future; a take running for anything else is **busy** — reported (below),
  and the caller gets `null`;
- starts the app-wide recorder with the take's
  [`RecordingOrigin`](../../../lib/features/speech/state/recording_origin.dart)
  — the route on screen (`NavService.activeRoute`), the subject id, and the
  scroll offset its page reported, captured by `captureRecordingOrigin` —
  which the recorder holds in its state for as long as the take runs;
- reports a start the recorder refuses (`microphoneDenied`, `startFailed`);
- returns a future that completes when the take is **saved**, with the
  audio entry's id, or with `null` when it is discarded or never started.

`RecordingSession.stop` saves the take and commits it at once
([ADR 0168](../../../docs/adr/0168-a-stopped-recording-shows-its-words-at-once.md)):
`AudioRecorderController.stop` starts its automatic prompts in the
background and the caller hears the id. There is no receipt and no Undo — a
take is deleted the way any entry is — and nothing navigates on its own.

**A failure is said in the app's own dialog or toast.** The session reports it
through `recordingFailureProvider`; the shell, mounted on every page, listens
and calls `showRecordingFailure`
([`recording_failure.dart`](../../../lib/features/speech/ui/widgets/recording/recording_failure.dart)).
A failure the user can act on is a question (`showConfirmationModal`): *Open
settings* for a refused microphone, *Stop that recording* where another
subject's take holds the recorder. A start that failed, or a take that could
not be saved, is an error toast. The provider notifies on every report, so a
microphone refused twice is said twice. No recorder floats over the page.

## What the strip's place shows

The shell mounts one
[`RecordingStripLayer`](../../../lib/features/speech/ui/widgets/recording/strip/recording_strip_layer.dart);
`recordingStripContentProvider` decides what it shows, and the shell
reserves room by the same rule: **the held place** while a take shown on
the strip saves; else **the strip**
while a take is recording or paused that nothing draws in place — no
check-in screen (`inlineHostVisible`), and no home of its subject on screen
(`recordingHomesProvider`; both read through `takeAwayFromHome`); else
nothing. A recorder that fails to build counts
as nothing recording, so it never takes the shell down. The layer cross-fades
and slides its content in `RecordingStripLayer.motion`, at once under
reduced motion. The strip, and the place it holds while a take saves, run
edge to edge on the bottom edge with the safe area inside their glass. The pages keep `RecordingStripLayer.lift`
clear. With `showsTake: false` — a wide window whose sidebar carries the
take — the layer draws nothing. Where the
shell puts it is in
[navigation](../../architecture/navigation.md#the-recording-strip-shell).

![What the strip's place shows](diagrams/recording-ui-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["strip"]}
    [*] --> none
    none --> strip: microphone — RecordingSession.start, the take starts at once
    none --> none: start refused — said in a dialog or a toast
    strip --> saving: Stop
    saving --> none: saved — committed, its prompts start
    saving --> none: not saved, the take is lost — said in a toast
    strip --> none: Discard, confirmed
    none --> inlineHost: a check-in records in place
    inlineHost --> strip: the check-in screen closes mid-take
    strip --> inlineHost: the check-in reopens and attaches to its take
    inlineHost --> none: stopped or discarded in place
    note right of inlineHost
      inlineHostVisible — the strip stays
      hidden; the check-in draws the take
    end note
    none --> taskBar: the task's microphone, its page on screen
    taskBar --> strip: the task's page leaves the screen mid-take
    strip --> taskBar: back on the take's task
    taskBar --> none: Stop — saved and committed, no held place
    note right of taskBar
      the task is a recording home — the
      strip never shows its take there,
      not even while it saves
    end note
```

</details>

## The row

[`RecordingStrip`](../../../lib/features/speech/ui/widgets/recording/strip/recording_strip.dart)
wears the sticky action bar's glass (`DesignSystemGlassStrip`: hairline,
blur, scrim) edge to edge — a shrunk action bar, with no capsule or card
around it. Its row is 56 px at the default text size and grows with the
text scale (`RecordingStrip.height`);
the glass reaches into the bottom safe area under it
(`RecordingStrip.extent`). It carries no words: a title cut to a few
letters said little, so the level takes that room. Left to right:

- **The leading glyph**
  ([`RecordingStripLeading`](../../../lib/features/speech/ui/widgets/recording/strip/recording_strip_leading.dart)), a `spacing.step9` square that follows the route on
  screen (`NavService.activeRouteChanges`):
  - **away** from the origin — ↩, one button back
    (`RecordingSession.returnToOrigin`), named *Back to …* with the status
    (*Recording for* / *Paused*) as its value;
  - **here**, on the origin — a red dot (a pause glyph while paused),
    labelled *Recording here* (*Paused here*), not a button.
    `isOnRecordingOrigin` compares the two routes without query or trailing
    slash;
  - **voice note** — a take linked to nothing, or whose subject is gone —
    the dot, labelled *Voice note*, never a button. A subject that is there
    but has no title keeps its way back.

  The words are a live region, so a pause or resume is announced once, not
  every second.
- **The bars** — the level line over all the room between the glyph and
  discard, held still while paused; the one part of the row that watches
  every sample.
- **Discard ✕** — asks first (`confirmDiscardRecording`), then
  `RecordingSession.discard`. It lives where a take is away from its page: here
  and on the sidebar's card. An action bar's row has none; there Stop saves,
  and the entry can be deleted.
- **Pause / resume** — the transport row's ring; while paused, resume is the
  filled accent disc, the one primary on the row.
- **Stop** — the timer pill carrying the running time, always last; a quiet
  neutral fill while paused. **Stop always saves**.

The buttons keep their size and the level gives way; where even they do not
fit — a small phone at a large text size — the whole row scales down, so Stop
is never cut off.

**A tap on the row's body** — anywhere outside its buttons — takes the user
back to where the take started (`RecordingSession.returnToOrigin`), as the
glyph does. On the origin already, for a take with no origin, or where the
way back finds nowhere to go (a deleted subject), it does nothing. The row keeps clear of the side safe
areas too, the glass running into them.

From the Stop tap until the take is saved, `recordingSavingProvider` holds
the strip's place with inert empty glass of the strip's extent
(`RecordingStripContent.saving`), so a second tap lands on nothing — only
for a take the strip was showing (`takeAwayFromHome` at the tap). A take a
home's action bar or a check-in drew sets no held place: there was no strip
to hold, and holding one would push the page, and its sticky bar, up for
the length of the save.

The row watches the recorder through selectors — status, whole seconds,
origin, subject — so a level sample never rebuilds it.

## On its own task

[`ActionBarRecording`](../../../lib/features/speech/ui/widgets/recording/action_bar_recording.dart)
hosts `TaskActionBar`'s actions. While a take linked to the task runs
(`isActiveSessionFor`) and the task's page is the one on screen, the bar's
microphone leaves the row of actions and becomes the round Stop at the end of
a recording row beside them or under them: the live dot (never a way back:
`RecordingStripLeading(here: true)`), the level over all the room left, the running
time as words (`formatElapsed`, whole seconds), pause
(`RecordingPauseRing`, shared with the strip) and Stop
(`RecordingStopButton`: the alert disc with the stop square, neutral while
paused; it carries the time for a screen reader as its value). There is no
border around the row, the bar's glass is around it.

**Beside the actions when there is room.**
[`ActionBarRecordingLayout`](../../../lib/features/speech/ui/widgets/recording/action_bar_recording_layout.dart)
lays the actions out at their own width first. When the room left beside
them is at least `kActionBarRecordingRowMinWidth` (280: the row's fixed
parts, about 190, plus about 90 of level), the row shares their line and
takes that room, up to `kActionBarRecordingRowMaxWidth` (360, a phone's width of row), the whole line centred;
the bar's `between` slot then sits under the line. Otherwise the row wraps
under the actions (and `between`) across the bar, capped at that same
width and centred. The rule is the room the actions leave, not a window
breakpoint, because the level has no width of its own (it draws over
whatever room it gets) and the actions differ per bar: on a phone it always
wraps, the event bar goes inline from about 480 wide, the task bar from
about 670.

**The mic flies.** When the take arrives, a disc leaves from where the mic
was and lands where Stop now is, turning from the accent ring and glyph
into the red disc with the square (`ActionBarRecording.flight`, the motion
tokens' standard curve), while the row fades in. When the take ends, Stop
flies back up into the mic, the curve mirrored, while the row fades out.
Whatever sits `above` the actions — the task bar's AI-running bars — is under
an `AiRunningHold` from the frame the take ends until Stop lands, so the
transcription the stop starts grows its bars after the flight, not during it.
A flight ends only on reaching where it was going: a page opened on a running
take never flew down, so the flight home starts by jumping the controller to
Stop, and that jump is not a landing.
Where it leaves from is still laid out from the last frame; where it lands
is measured after the next one, so the real mic and Stop stay hidden until
the disc lands. Under reduced motion, or where the bar has no mic to leave
from or land on, or once the page has left the screen, it does not fly.

**On screen is what the tree says, not the URL.** The bar reads
`TickerMode`: the shell mutes every tab but the active one, an open document
mutes the task beneath it, and an opaque page mutes the one it covers. A URL
cannot answer it: a linked task in the desktop pane, or any page inside the
time tunnel, is shown under a URL that is not its own, and a bar that compared
the two let its take go to the sidebar, with nothing where the mic was tapped.

**The page is its subject's recording home.** While the task's page is on
screen — whether or not anything records — the bar enters the subject in
`recordingHomesProvider` (counted, as two bars for one subject can overlap
for a frame), so a take started there never shows on the strip, not even
for a frame. Leaving the page, including one kept mounted behind another
tab, leaves the home, and the strip or the sidebar carries the take with
the way back. Both changes run after the frame, since a provider may not
change while the tree builds or is torn down.

## On a wide window: the sidebar

With the desktop sidebar open, the content column's shell is told
`showsTake: false`, and a running take lives in the sidebar's activity
disclosure (`SidebarActivitySummary`) — unless something draws it in place
(`takeAwayFromHome`), the strip's own rule: a red mic metric with the
running time while it is folded, and, unfolded,
[`SidebarAudioRecordingSection`](../../../lib/beamer/chrome/sidebar_audio_recording_section.dart)
— the `SidebarLiveCard` in the alert red with the subject's title, the time
(its record dot still and its status *Paused* while the take is paused) 
discard ✕ (asked first, as on the strip) and Stop (`RecordingSession.stop`). Its body takes
the user back to the origin; a take with no origin has no way back, and the
card is no button. A collapsed sidebar, or lockdown (which drops the
disclosure), gives the take back to the strip at the foot of the content
column.

## Back to the exact place

`RecordingSession.returnToOrigin` goes to the origin route (a task's
through `NavService.openTask`, so a linked task opened since does not stay over
it in the desktop pane) when
`NavService.canBeamTo` says an enabled tab owns it; else to the subject's
own page by kind (`recordingSubjectRoute` — a task, project, person or
journal entry; a goal has none by entry id); a subject deleted since leaves
nowhere to go. A page that opts in with
[`RecordingOriginScrollAnchor`](../../../lib/features/speech/ui/widgets/recording/recording_origin_scroll_anchor.dart)
— task detail does — reports its scroll offset under its route, and the way
back restores it once, clamped (`recordingOriginScrollProvider`); a page
that does not lands at its top. Arriving at a subject signals
`recordingArrivalProvider`, and that subject's live `GlassRecordButton`
swells once (`GlassRecordButton.arrivalDuration`), not under reduced motion.

# The inline recorder

[`InlineRecorder`](../../../lib/features/speech/ui/widgets/recording/inline_recorder.dart)
is the recorder a check-in draws in place — a person's check-in composer and
page, a goal's daily check-in panel and the voice notes of its reflection sheet.
It starts the app-wide
`AudioRecorderController` on mount — the user already pressed a mic or
*Dictate*, so no surface asks for a second tap — with the subject as
`linkedId`, captures the take's origin as the strip does, marks the take as
drawn in place (`setInlineHostVisible(visible: true)`, which hides the
strip), and hands back the saved entry id and the length the clock stood at
(`onRecorded`), a confirmed discard (`onDiscarded`), or why there is nothing
to hand back (`onFailed`, an `InlineRecordingFailure`: `microphoneDenied`,
`startFailed`, `recorderBusy`, `notSaved`). The host decides what each means
and who transcribes (`transcriptionHandledByCaller`), may put an option
under the controls (`footer`) and may say in its own words what a discard
loses (`discardMessage`).

A check-in draws the reason itself, in the composer or on its page; its own
record button is the retry.

![The inline recorder](diagrams/recording-ui-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["recording"]}
    [*] --> starting: mounted
    starting --> recording: record() landed
    starting --> [*]: onFailed(microphoneDenied | startFailed)
    starting --> [*]: onFailed(recorderBusy) — another subject's take is live
    starting --> recording: attaches to this subject's running take
    starting --> [*]: host already leaving — nothing touched
    recording --> paused: Pause
    paused --> recording: Resume
    recording --> [*]: Stop — onRecorded(id, length) or onFailed(notSaved)
    paused --> [*]: Stop — onRecorded(id, length) or onFailed(notSaved)
    recording --> [*]: Discard, confirmed — onDiscarded
    paused --> [*]: Discard, confirmed — onDiscarded
```

</details>

**It never takes a running take over.** Before starting it asks
`decideRecordingStart`, the strip's rule: a take running for another subject
is `recorderBusy` and `record` is never called; a take already running for
this subject is attached to, not restarted. The subject is compared on every
start; there is no host flag that skips it. A recorder mounted on a host that
is already on its way out (a popped route is mounted until its exit
animation ends) does nothing at all: it neither hides the strip nor starts a
take behind a sheet that is gone. Dismissing the host mid-take does not stop
it. The recorder hands a take it drew to the strip
(`setInlineHostVisible(visible: false)`) when it is disposed or when its page
goes behind another tab (`TickerMode`), and draws it again when the page is
back. The strip's Stop ends it meanwhile.

*Discard* pauses the take while its question stands, and *Keep recording*
resumes it. `checkInDay` files the take under a day and leaves it unconfirmed
([Goal agents](../goals.md#the-daily-check-in-panel)).

`spokenClockLabel` reads a take's length to assistive technology in words.
`appSettingsOpenerProvider` (`speech/state/app_settings_opener.dart`) is the
seam over the system's settings page that a refused microphone's *Open
settings* goes through, on every surface.

# Where the indicators are, and are not

| Surface | Shows |
|---------|-------|
| Recording strip | Edge-to-edge glass along the bottom: the leading glyph (↩ back / the live dot), the bars filling the row, discard ✕, pause, and the Stop pill carrying the running time — no words — on every page where no check-in or the take's own task draws it; on a wide window only while the sidebar is collapsed. Its body takes the user back. Not on Flatpak |
| Task, entry, project, goal and person action bars (tasks, logbook entries, events, projects, goals and their check-in history, people) | The mic becomes the round Stop at the end of a recording row beside the actions when the bar has the room, under them when not — the live dot, the level, the time as words, pause, Stop — flying there when the take starts and back when it ends; the bar never moves for the save |
| Desktop sidebar activity | A red mic metric with the time, folded; unfolded, the recording card — subject, time, discard ✕, Stop — whose body takes the user back. Not on Flatpak |
| Check-in page dock | The stage embedded in place by `CheckInInlineRecorder` (the person's wrapper over `InlineRecorder`), with its own status line in the stage's notice slot (`showStatus`: `● Recording` / `Paused` in the composer header's grammar, a live region), since no header above it says so |
| Goal check-in panel | The stage in place, under the day and the line *Recording for …* or *Paused for …*; the day's tile in the week above turns to the alert colour |
| Check-in composer and *Speak about …* sheet from a People row | The stage, under the composer's header and its status line, or under the sheet's title |
| Chat and dictation fields | The same bars in the field's own row: ✕, a red dot, the time, the bars, ✓ Done — the take becomes words in the field, not an entry, so Done is a check rather than Stop |
| Task, entry, event, project, goal and person action bars | `GlassRecordButton`: the accent-ringed mic takes the alert fill while a session linked to *that* subject is recording or paused, and swells once when the strip brings the user back to it — **no level, no time** |

The phone island shows no recording any more: it is timer-only. The
desktop sidebar's activity summary carries a take no page draws in place,
beside the timer and agent wakes ([the sidebar](#on-a-wide-window-the-sidebar)).

The action bars' mic
([`glass_record_button.dart`](../../../lib/features/speech/ui/widgets/recording/glass_record_button.dart))
is inert to level by construction, not just by design: it watches the
recorder's state through a selector on
`AudioRecorderState.isActiveSessionFor(linkedId)` — recording or paused, and
linked to its own task or entry — so the level and progress updates streaming
through the state during a recording rebuild neither the button nor the bar
around it. Both sticky bars render this one widget, which is what keeps the
app's lead-action mic to one look, one active state and one accessibility
story. Pressed while its own take runs, it neither starts again nor opens
anything.

# The words under a recording

What a recording's words look like after it stops is shared too, in
[`lib/widgets/transcript/`](../../../lib/widgets/transcript), so a check-in
recording reads the same on a goal's rail and charter, in the People
composer and on the person timeline, and on the events rail. The
[assessment](../../../docs/design/check_in_transcripts/assessment.md)
records why the People patterns became the standard.

- **One status.** `TranscriptStatus` is `heard`, `transcribing`,
  `notTranscribed` or `failed`, and `transcriptStatusOf` is the one rule:
  - words win;
  - otherwise a running transcription is transcribing and a failure on
    record is failed;
  - otherwise a recording is transcribing until `kTranscriptGrace`
    (10 minutes) after it started, then not transcribed.

  A host that cannot see a run's progress, such as the person timeline,
  passes neither flag and gets the grace rule alone, so an old recording
  stops promising words. A host that stays on screen arms
  `TranscriptGraceRebuild`, so the window closing is itself a rebuild.
- **One look.** `RecordingTranscript` draws heard words through
  `FoldedWords`. Every other state is one status line:
  - a spinner while the words are coming, or the warning glyph in the
    warning tone when they are not;
  - the one caption label for that state, at full ink when it is news;
  - a tertiary dense *Retry* on the two missing states, when the host can
    honour one;
  - the host's own detail under the label: a provider's reason, or the
    composer's *you can save now*.

  The status line is a live region. The host draws the recording above it
  (a player, or a take's header), and the recording is never withheld for
  want of words.
- **One fold.** `FoldedWords` is the user's words, typed or spoken: `bodySmall`
  at full ink, three lines, then a quiet-ink *Show more* that announces
  its expanded state and can lead with a summary. It keeps itself alive in a
  lazy list while open, so scrolling never undoes it. The People composer
  shows a take's words unfolded (`folded: false`), because there the user is
  reviewing what they just said.
- **Light playback.** A history row plays its recording through
  `RecordingPlayback`
  ([`recording_playback.dart`](../../../lib/features/speech/ui/widgets/recording_playback.dart)):
  closed, one small tertiary *Play audio* action (its length in the
  semantics label — the row's meta already shows it); tapped, it plays and
  the row eases open (`AnimatedSize`, motion tokens) to the one-row
  `AudioPlayerWidget` (play, waveform, one time label, speed; 40 px tall on
  every width) while that recording is the one the app's single
  player holds and has not finished, folding back when it stops or another
  starts. A row may hand it one more quiet action (`trailing`; a goal's
  *Change day*): after *Play audio* while there is room, under it on a
  narrow row or at large text, and under the open player. The design panel
  chose this over a player card under every recording, unanimously: a
  history is for reading. The person timeline
  plays a voice note's recording and a check-in's newest; its waiting
  recordings watch their inference status and offer *Retry*
  (`PersonTimelineActions.retryTranscript`), as a goal's do.

![The words under a recording](diagrams/recording-ui-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["heard"]}
    [*] --> transcribing: recording saved
    transcribing --> heard: words land
    transcribing --> failed: run fails (live error or durable failure)
    transcribing --> notTranscribed: grace window closes, nothing running
    failed --> transcribing: Retry
    notTranscribed --> transcribing: Retry
    notTranscribed --> heard: words land late
    failed --> heard: words land late
```

</details>
