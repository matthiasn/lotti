---
type: Feature Module
title: Agent chat input and reasoning
description: Shared voice-recorder state, waveform feedback, and reasoning disclosure used by agent conversations and improvement flows.
resource: ../../../lib/features/agents/ui/chat
tags: [agents, chat, recording, reasoning]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-30T19:21:00Z }
stale_after: 2027-01-31
sources:
  - id: reply-a2ui
    resource: ../../../lib/features/agents/ui/a2ui
    title: The shared A2UI reply catalog and surface host
    last_modified: 2026-12-07
  - id: chat
    resource: ../../../lib/features/agents/ui/chat
    title: Shared agent chat components
    last_modified: 2026-12-30
  - id: evolution
    resource: ../../../lib/features/agents/ui/evolution/widgets
    title: Agent improvement conversation widgets
    last_modified: 2026-12-30
---

# Ownership and consumers

`AgentChatView` supplies the shared conversation surface used by goal and
relationship agents and [scoped queries](query-chat.md). Query hosts supply
their own projected history and conversation ID, activity and footer slots,
and turn off scrolling on new replies (`scrollOnReplies: false`) so a reader
stays on earlier evidence. A thread opens at its latest message (one jump —
opening is no arrival to watch); after that **nothing arriving moves the
viewport on the frame it lands**. A new user turn, or the start of sending,
catches up with a quick glide (about 0.6 s, however far up the reader was);
in a host that keeps replies where they start, that catch-up reads the end
live only until it is laid out — before that it is the list's estimate — and
holds it from then on, so an answer growing under it is not followed.
While the reader is at the bottom the thread **follows its latest message as
it grows** — a reply, its cards, a door's answer and a lazily built list's
real height all arrive after the reply's own frame — by gliding toward the
end at reading pace (80 px/s, eased in, braking evenly into the end) rather
than jumping, so a chart or a long block is read into view.
`ChatGlideScrollActivity` is that glide: a scroll activity that re-reads the
end every frame, so a growing reply is followed without restarting, and,
unlike `animateTo`'s activity, leaves cards under it tappable. As an ordinary
activity it is replaced by whatever the reader does: a touch holds the list,
a mouse click stops it where it is, a wheel or drag takes over, and no glide
starts — not even for the reader's own turn — under a held finger or
pressed button, or into a scroll of theirs. Under reduced motion
(`MediaQuery.disableAnimationsOf`) nothing glides: the thread goes where the
glide would have taken it at once (a jump from far up lands on the list's
estimate of its end, so a landing its layout shows short is jumped once
more), and a glide running when the setting turns on lands there. A reply that arrives while the
reader is scrolled up leaves them where they are. The reader turning back
up (`UserScrollNotification`, `ScrollDirection.forward`) stops the following
at once; where any scroll ends decides whether it resumes (within
`spacing.step9` of the bottom). The first is what keeps a long thread
readable: while the following held through a slow drag still near the
bottom, every row laid out above corrected the list's extent, each
correction pulled back to the end, and the reader never got off the bottom.
A chat always **opens at its bottom, with nothing to watch scroll by**, like
any chat app: on its first messages, and again when the same view is handed
another conversation (`conversationId` changes — the day planner's next day).
The opening jumps to the end and then holds it (`_pinnedToEnd`): rows laid
out, cards and answers that load after the first frame each land at once
instead of gliding there at reading pace, which made opening a long thread
crawl. The hold ends when the reader touches the thread or turns it up, when
any scroll ends away from the end, or when a new message arrives — from then
on growth glides as above. A chat that follows its replies no longer
reopens where it was left. A host that keeps replies where they start
(`scrollOnReplies: false`, query chat, which steps away to a cited source
and back) still restores its conversation's place: what is already there,
even an unanswered question, is no new turn to bring down.

![Ownership and consumers](diagrams/chat-input-and-reasoning-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Following"]}
    [*] --> Following: opened (jump to the end)
    [*] --> Reading: restored conversation
    Following --> Gliding: thread grows (reading pace)
    Gliding --> Gliding: grows again (end re-read)
    Gliding --> Following: reached the end
    Gliding --> Held: touch or click
    Following --> Held: touch
    Held --> Following: let go near the bottom
    Held --> Reading: let go further up
    Following --> Reading: scrolled up
    Reading --> Following: scroll ends near the bottom
    Reading --> Gliding: own turn (catch-up)
    Following --> Gliding: own turn (catch-up)
```

</details>

While a reply is on its way the thread shows `AgentTypingIndicator`'s
pulsing dots (unspaced inside the bubble), stopped under reduced motion; a
test of a sending thread pumps frames rather than settling.
`groupAttachmentsWithReply` places a consumer's supporting widgets inside the
reply surface and its reading width, under a transparent Material ancestor for
interactive disclosures; other hosts keep separate attachments.
`composerLeading` is a host's own control at the start of the composer's
controls row, in its helper line's place (the front agent's category chip),
and `mentionOptions` what `@` offers there (the front agent's categories);
every other chat passes neither, so its composer is unchanged.

Three opt-ins turn the surface into a conversation with someone rather than a
log; the front agent uses all three, every other host keeps the defaults.
`conversational` sets the agent's replies as unboxed prose (her thinking
state too, so a turn never changes shape on answering), keeps the user's
words in a soft, neutral bubble (`background.level02` — a log's keeps
`surface.selected`) capped short of the far edge on a phone, and drops the
author-and-time line. `voiceFirst` makes talking lead: on a desktop-width window the field
takes the keyboard at once, while a phone keeps its keyboard down until the
field is tapped, so talking stays one tap. **Nothing said goes out by
itself**, in any chat: Done ends a take and its words land in the field —
after anything already there — to be read, corrected and sent like typed
words. A draft that came from what was said still goes out through
`onSendSpoken` when the host gives one (`_draftSpoken`, cleared once the
field is emptied or sent), so the host knows the turn was spoken; starting to
record stops any voice that is speaking first
(`ChatRecorderController.start`), so the microphone never records the
app. `contentMaxWidth` gives the thread and the composer's controls one
centred reading column: the list's side gutter grows with the window (never
under `step5`) and the composer keeps its controls to the same width, so the
field's edges line up with the messages while the whole pane scrolls; the
front agent passes `kProseMeasureWidth`, other hosts take the full width.
`replyBodyBuilder` lets a host draw an agent reply's body itself, given a
`prose` function that renders a stretch of Markdown as the view renders
replies; a null return keeps the usual collapsible Markdown. The front agent
uses it to draw her lists of tasks as task rows.
A reply that carries more than words is stored as an A2UI surface
(`AgentReplySurface`, in its payload's `surface`; the chat projection hands
it on as `AgentChatMessage.surface`) and drawn through the shared reply
pieces in `lib/features/agents/ui/a2ui`: one `AgentReplySurfaces` — a
message processor of the host's catalogs for the whole thread, updating a
changed reply in place and deleting one that left — and, per reply, an
`A2uiSurface` in an `AgentReplyScope` that gives the components the view's
`prose`, whether a quick reply can be tapped, whether quick replies are drawn
at all (the day's planning chat leaves them out once answered) and how the host
draws a task the turn made. `agentReplyComponents` are what every chat draws: `Reply`,
`Text`, `QuickReplies` (a tap comes back through `onQuickReply` as the
user's words) and `MadeTasks` (one card of the host's rows). The day's
planning chat draws `agentReplyCatalog` alone; the front agent's catalog adds
its own components to them.
A view with `composerEnabled` off ignores the shared recorder's results — no
error toast, no draft. A view under a route that covers it
(`ModalRoute.isCurrentOf` false) leaves a finished result pending: a view
covered by a page opened mid-transcription takes it once it is in front
again (`didChangeDependencies`, after the frame). Taking it clears it, so what was said lands once.
Whether the draft was spoken lives in the view, unless the host keeps it
(`draftSpoken`, told by `onDraftSpoken`): the front agent does, in
`FrontChatComposerState.draftSpoken`, so a draft said in one mount of her
thread and sent from the next — the list opened over it and closed again —
still goes out as a spoken turn.
`replyTextStyle` lets the host select the conversation's typography from design
tokens, for the agent's replies, the user's words and the composer alike (it
reaches `DesignSystemChatInput.textStyle`, so words are typed in the size they
are shown in once sent); scoped queries and the day planner chat use
`bodySmall` (a task's own text size), while other hosts retain `bodyMedium`.
Hosts can supply `onLinkTap` to resolve each link against its containing message.
That opt-in preserves the rich reply's accessible text and link actions, with
only author/time on the enclosing semantic node. Other hosts keep the existing
flattened message announcement.
**One chat input everywhere.** Every chat's composer — the companion's,
the in-task query chat's, a goal's, a person's — and the Daily OS composer
are the design system's `DesignSystemChatInput` (see
[component contracts](../design_system/component-contracts.md#one-chat-input-for-typing-and-talking)),
driven here by `chatRecorderControllerProvider`: its phase from the
recorder's status, its levels from `getNormalizedAmplitudeHistory`, Done to
`stopAndTranscribe`, cancel to `cancel`. Recording changes only the input's
bottom row, so nothing jumps as it starts, and the voice runs across all the
width the row has (`DesignSystemVoiceWaveform`, the recorder's own bars at
the recorder's own pace). The companion's stage carries the conversation's own composer, so it
records the same way. There is no per-host recording layout.

Its composer and the agent improvement input widgets use
the same voice-input primitives under `agents/ui/chat/`:

- `ChatRecorderController` and `ChatRecorderState` manage a temporary recording,
  streamed transcript feedback, and typed errors. A take runs until Done, as
  a recording on a task does: the controller never stops one on its own.
  **A take is never thrown away because its words could not be read.** The
  temp file is deleted once its words have been handed back or the user
  cancelled. A host that passes `onTake` gets the file with the words
  (`SpokenTake`) and deletes it itself; only the day chat does. When transcription fails — a failed request or no audio model —
  the controller first saves the take to the journal as an unlinked
  recording (`importAudioXFiles`, behind the `ChatFailedTakeKeeper` seam)
  and sets `ChatRecorderState.keptInJournal`; `chatRecorderErrorMessage`
  then says where the recording is instead of asking the user to say it all
  again. If the journal cannot take it either, the file is renamed to
  `lotti_unsaved_*` beside the recorder's temp directory, or — should
  the rename fail too — left inside it, and the message claims nothing about
  the recording. Two things make that hold: the file's path is dropped from
  the controller *before* the keep step is awaited, so neither the cleanup
  that follows nor a teardown racing the await deletes it; and the temp
  directory is only ever removed when empty.
- `chat_amplitude_history.dart` keeps the bounded dBFS history;
  `getNormalizedAmplitudeHistory` puts it on the recorder's own loudness scale
  (`normaliseDbfs`), and the design system's `DesignSystemVoiceWaveform`
  draws it (the evolution chat and the goal charter sheet use it directly).
- `chatRecorderErrorMessage` maps error kinds to localized messages.
- `thinking_parser.dart` separates reasoning from visible assistant text;
  `ThinkingDisclosure` renders it collapsed by default in improvement replies.

These helpers have no dependency on a standalone chat feature. Inference and
model discovery belong to [AI batch transcription](../ai/batch-transcription.md).
Daily OS calls that service directly without depending on the agent recorder.
The goal/relationship hosts retain ownership of sending and durable history;
improvement conversations retain their own evolution workflow.

# Sending when the user stops speaking

A host that passes `offersAutoSend` (the goal chat) and the guided goal setup show
*Send when I finish speaking* under the field (`VoiceAutoSendToggle`). The choice
is one setting for all of them (`voice_auto_send`), off until someone turns it on,
and kept on the device (`voiceAutoSendProvider`). With it on, the finished
transcript of a take goes through the host's own send, once, since the recorder
hands a transcript over once. A partial, failed or empty transcript is never sent.
Words with a correction to decide on, and words finished while the last turn is
still being answered, wait in the field. A tap on send works either way.

# Recorder lifecycle

![Recorder lifecycle](diagrams/chat-input-and-reasoning-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["recording"]}
  [*] --> idle
  idle --> recording: start succeeds
  recording --> processing: stopAndTranscribe
  recording --> idle: cancel
  processing --> idle: transcript completed
  processing --> idle: transcription failed or cancelled
```

</details>

Start checks microphone permission, records to an app-scoped temporary `.m4a`
file (or a followed `.wav`, see [Live words](#live-words)) and samples
amplitude. The injected clock
also supplies elapsed capture time on amplitude updates; a new recording resets
it to zero; the input shows it in tabular figures, so the clock crossing a
minute never moves the controls. Stop moves to
`processing`, streams transcription chunks into `partialTranscript`, then
publishes the finished `transcript` or a typed error and returns to `idle`.
The UI consumes the finished transcript into its editable composer. During
processing the partial text shows where the words will land — in the input,
after anything already written, in quieter ink, up to the field's six lines —
with Cancel and a spinner in the controls' place, so a stalled transcription
always has its way out. Empty progress has a localized transcription label.
Partial text is never sent or copied into the draft before transcription
finishes.

Hosts can pass a lazy `resolveTranscriptionTarget` callback into `start`. It is
captured for that recording and awaited immediately before transcription
(a followed take keeps the route found at its start);
cancellation or disposal during resolution prevents submission. Scoped queries
supply the same route behind their [visibility checks](query-chat.md); goal and People chats,
and the goal charter sheet, supply their subject's
[transcription profile](../ai/profile-resolution.md#the-transcription-profile)
through `subjectDictationProvider`. Callers that omit the callback retain the
transcription service's automatic discovery behavior.

An optional `proposeCorrections` callback (`ChatCorrectionProposer`) belongs
to the same take and is used only with an explicit route: once the words are
in, it receives them and the route that heard them, and proposes corrections
that are handed back beside the words as heard. The subject dictation's
proposer runs the speech-dictionary correction on the profile's
post-processing model when a speech-to-text engine heard the words. A proposer
that throws, and silence, propose nothing. A third, `resolveDictionaryCategory`
(`ChatDictionaryCategoryResolver`), names the category whose speech
dictionary the explicit route's request carries, so a multimodal model reads
the subject's terms in its prompt and a speech-to-text engine gets them as a
hint; discovery never asks for one. `AgentChatView` forwards all three
callbacks to `start`. Without a goal to name, `goalDictationProvider` hands
the chat `SubjectDictation.unavailable()`, whose every take fails as "no
audio model" rather than falling back to discovery.

Every recording captures a monotonically increasing operation ID before the
first startup await. Cancellation also recognizes pending startup while its
visible status is still idle. Permission, temporary-directory creation and
native start recheck the operation before proceeding. An abandoned startup
releases its local recorder/files before cancellation or disposal finishes; a
new start cannot overtake that cleanup. Amplitude
and transcription callbacks must match that ID and `ref.mounted` before writing
state. Cancel increments the ID before cleanup, so stale callbacks cannot
replace a newer recording's state. Stop captures that operation's recorder,
file and transcription route before awaiting native work, and rechecks its ID
after stop. A stale completion never cleans up shared resources. Cleanup
captures and detaches the owned resources synchronously, and concurrent cancel
calls join one cleanup. Completion and cancellation publish `idle` only after
cleanup finishes, so a new capture cannot overlap deletion of the previous
recording. Disposal invalidates the operation and joins an existing cleanup;
cleanup failures remain best-effort and are caught. If amplitude setup fails
after native recording starts, startup releases the transferred resources before
publishing an idle `startFailed` result, so the composer can record again.

`ChatRecorderState.copyWith` clears transcript, partial transcript, and error
fields when omitted. Status, amplitude history and elapsed time retain their previous values.
Callers preserving a partial result must explicitly pass it again.

# Live words

Where the take's model can follow speech
([TinyASR](../ai/embedded-speech.md#live-words)), its words appear in the input
while the user is still talking. `start` first asks `canTranscribeLiveProvider`
whether such a model is on this device at all; without one the microphone opens
right away. With one it resolves the route, for a second at most, and asks
`liveTranscriberProvider`; no route, a slow one or a failing one means an
ordinary take, and a failure is reported at the end as always.

A followed take is a `ChatStreamedTake`. One raw microphone stream is both
written to a temp `.wav` and handed to the transcriber. It is one stream
because a second recorder could take the microphone from the first: Android
gives audio focus to one at a time. The words so far are
`ChatRecorderState.partialTranscript`, during `recording` as well, and stay up
through `processing` until the transcript replaces them.

**The live words are a preview.** The transcript comes from the finished file
through the same request as any take, on the route the take was followed by.
So live words that fail cost nothing: they stop, are logged, and the recording
goes on. A microphone that cannot stream is recorded to `.m4a` instead. When
the file can no longer be written, as on a full disk, the take ends at once as
a failed one, and what was recorded until then is kept.

A `.wav` of more than about ten minutes is first resampled to 16 kHz in its
place (`shrinkWav`), since transcription holds the file in memory more than
once. The journal stores only M4A, so `ChatTakeKeeper` encodes the `.wav` when
a take outlives its transcription, for a failed one and for a host's `onTake`.
The `.wav` is deleted only once the M4A is as long as it
(`convertWavToM4a`); if encoding fails, the `.wav` is set aside like any take
that could not be kept, unless the take was cancelled. So is one above
`maxAndroidEncodeBytes` on Android (about fifty minutes at 16 kHz), whose
encoder holds all of the sound in memory.

The goal charter sheet dictates into a plain text field and shows no live
words.

# Reasoning rendering

The parser preserves the order of visible and thinking segments, including
open-ended markers during streaming. `EvolutionChatBubble` renders the thinking
segments through `ThinkingDisclosure`, separately from the visible answer.
The disclosure supports keyboard toggling, expanded/collapsed semantics,
Markdown selection, and copying. Collapsing reasoning is presentation; it does
not remove that text from any inference context.

# Invariants

- Cancelled or disposed recording operations do not publish stale results.
- Recording errors reach the UI through localized error kinds, not diagnostic
  English exception strings.
- Waveform history is bounded and normalization clamps out-of-range samples.
- These shared UI primitives own neither user-managed chat persistence nor
  agent wake scheduling.
