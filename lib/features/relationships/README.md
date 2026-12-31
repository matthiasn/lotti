# Relationships

A personal CRM for a small, deliberately curated set of people. Each person
has a **timeline**: their check-ins — interaction type, sentiment, topics and
narrative — together with notes, voice notes, photos, tasks and meetings
linked to them. Marking someone important
opts them into a dedicated agent that tracks contact cadence and prepares
briefings from captured check-ins.

The feature is behind `enable_relationships`. The **People** tab (`/people`)
groups people into *Due*, *On track* and *No reminders*, with a summary of
who is due and who lapses next; each group is one card of rows, and a search
field over the list finds a person by name or nickname. Rows lead with the
name, with the state (overdue, due this week) and the last contact under it
and, where there is one, how often a reminder comes. Turning reminders on — in the person
editor, the contact-import review or the person page's card — always shows
how often, with monthly preselected, and stores what it shows.
Desktop uses a list/detail split; phones open a dedicated person page. A
long press on a person starts speaking about them without opening the page.

The person page opens with a cover: the person's picture, or a field in their
own colour, with their face, category, name, nickname and last contact on it.
The picture is blurred and darkened behind those words, so they read on any
photo. The category is one tap from the category picker, which moves the
person and everything they hold, as on a journal entry. The cover folds to a
bar with the name while the page scrolls. Under it are call, message and email
where the device can, then — for someone with reminders — whether a check-in
is overdue and how often reminders come, which one tap
changes or turns off. *Before you talk* follows as one card whose headline
is the note the user left themselves to bring up, with what to avoid under it,
a way into the check-in they came from, and the next meeting; then the
agent's briefing and what the user pinned *About* the person — on a phone,
when the user's own notes lead, *About* folds to a line and opens in place. Then the timeline, newest first under *Upcoming*, *Today*, *This week* and each month,
filterable by kind; a day's photos share one row. On a wide window the
cover crosses the page and *Before you talk* sits beside the timeline under it,
the two together no wider than an event's page. The cover opens the agent
conversation, and its menu — the same menu, over the same dimmed page, as a
goal's — the person editor, a page like the goal editor's in the same
container, which reads like it too: *Who* —
with the category, whose AI profile the agent briefs with (or the Settings
default when it names none) — *How to reach them*, *Your agent* — reminders
and how often, the person's status and the names its transcripts should
know — and the *Photo* last, whose changes save right away; tapping the avatar opens the
person's photo: choose
one from the library or paste one, pick which part of it is the face, adjust that
later, or remove it. The photo shows wherever the person does, inside their
usual colour; it stays on the user's devices and never enters agent context.
Both pictures are managed from the person editor's Photo section — the cover's,
called the banner there, is dragged sideways into place — and the face from the
page's avatar too.
The editor also keeps a birthday, which the agent's briefings count down to.
The bottom bar carries the round mic and *+*, as a task's, an event's and a
goal's page do. The mic records right in the bar — it turns into a red Stop
beside the level and the running time — whatever is on your mind: a
conversation you had, something to remember, a plan. Once it is saved,
*Speak about Pip* opens on it and keeps it as a voice note on the timeline
at once. Its words are
then sorted, by the model the briefing names, into a check-in, a note, a
meeting or a task, for you to review: nothing is filed until you save, and
how a conversation felt is never guessed. A voice note that was not sorted
offers *Sort this* on its row. A voice note shows the one-line summary its
sort wrote, and opens to the whole transcript with *Show more*; a spoken
check-in shows a one-line summary of its recording the same way, written by
the model the briefing names — for someone with reminders on, whose
briefing already reads their check-ins. Typed check-ins are never summarized. *+* offers a check-in, a meeting, a note about the person (which
can be pinned to *About*), a task, or photos, chosen or pasted. A meeting gets a title, a day,
a start and a length; it lands under *Upcoming*, keys *Before you talk* to its
day, and shows on the Daily OS Day view even with the Events feature off. An
overdue person's warning line opens the same meeting sheet.

## Briefings and suggestions

The agent card has six states: not enrolled, no briefing, running, failed,
current and out of date — the last not reached today, since nothing yet
marks a relationship briefing stale. It is the card every agent shares: the
briefing, with *more* at its end, and a pill on the border that offers the
one thing to do — *Update*, or *Thinking…* while a briefing is written. A line
above the briefing says what the pill cannot: that the agent is watching, or
that the last run failed and why, with *Choose a model* when none is set up.
Its menu opens *Agent details*, which name and change the model and provider.
**Listen** reads the briefing with the device's own voice only. Without
reminders the card is an offer: how often, and *Turn on reminders*. Open task
proposals sit under the briefing. A current briefing names its sources, and
why its band says what it does, with its full text. *Update* starts at once, with no
confirmation; while a new briefing is written the previous one stays readable,
and after a failed run it
stays readable under the failure, with its age. The agent keeps private notes
between briefings — a corrected name, a complaint about its briefing, how
things feel — shown under *Agent details*, and reads them back the next
time it writes. The chat talks to the briefing agent about the person, never
to the person.

The agent can propose tasks from explicit commitments in check-ins. The
card and chat show the source check-in and any proposed due date before
confirmation. Confirming creates a task with inherited category/privacy,
links it to the person and briefly highlights its row on the timeline. History
provides a task destination and undo while the task remains unchanged.
More than three suggestions fold, and same-kind suggestions can be
confirmed together. Call scheduling and task-note suggestions are not
implemented yet.

The conversation uses the shared agent chat surface under an identity header.
Phones open `/people/<id>/chat`; on desktop the chat opens in the shared side
sheet over the person's page, which stays in view behind the scrim. The cover's
menu opens the agent's internals in the same sheet.
Check-in banners use the shared nudge system and open the person page.
Cadence reminders also have an OS-notification projection for when the app
is closed; with the wording switch on, that reminder takes the words of the
agent's banner. The deterministic cadence tier does not require an AI model.

## Capturing and linking

Check-ins are user-authored. One composer opens on the note, with Dictate
inside the field. Under it, the check-in page's own fact lane gives the
type, the start, the duration and the feeling, each opening its picker, and
its last lever folds out the topics and the notes for next time (already
open when editing a saved check-in). While a recording runs the recorder is the sheet. The
recorder and its failure
cards render in place of the text. Each recording then sits under the note
as its own entry-to-be, with its words once they arrive, and is saved as one
of the check-in's entries — never merged into the note, so nothing typed is
replaced. Voice capture records against the person and transcribes with the
profile of the person's category, or the system default profile when the
category has none that can transcribe; dictating into the person's chat does
the same. Save does not wait for the words: a few words or a
recording are enough, and words still on their way land on the recording
after the check-in is saved. A recording whose words never came can be asked
for again without recording again, or left out. When the words say when it
happened, for how long or how you connected — "a video call at 3, about 45
minutes" — those facts fill in from them, read on the device, unless you
already picked them yourself; a caption says so, and every fact stays
editable. A missing transcription model is explained before recording. Dictated words are checked against
the person's name and nickname, the names that come up with them (set in the
person editor), the other people in their category and the category's speech
dictionary; a name that may be misheard is asked about on the timeline.
Editing a saved check-in edits its own fields; recordings are added from its
timeline. Closing the composer with unsaved words, a recording, or while one
is running, asks first; confirming discards a running recording too, while
finished ones stay in the journal. An untouched draft closes at once. A
failure card offers its own Try again, and typing under it dismisses it.
The started chip shows the time in the
device's own clock format, the same one its picker uses. At a large text setting the header keeps its whole title and
shortens its status line word by word, keeping the person's name, rather
than cutting it off.

On Android and iOS, contact import lets the user select contacts and set
importance and cadence before creating people. Linking or refreshing a
contact preserves hand-edited channels and names. Available call, message
and email actions use the device's capabilities; returning after a contact
action offers a prefilled check-in under the person's name — *Yes, log it*
opens it recording — and the page's *+ Add* check-in opens prefilled the
same way. Otherwise the
composer starts from how the two of you last connected. Desktop retains manual
channel entry.

Tasks can be linked or created from the person's task picker, and unlinked
with a long press on their row. A task shows the people it is with in its
header and changes them from its details' People row, with the same picker an
event uses; either way it is the same link, so the task appears on, or leaves,
each person's timeline. The task agent reads each linked person's name and
their briefing's summary, never their contact channels. Deleting a person removes their check-ins,
the notes, voice notes and photos on their timeline, and their agent; it does
not delete tasks or meetings linked to them.

## Ownership and privacy

- `lib/classes/` owns the relationship/check-in journal variants and data.
- `repository/` owns person and check-in persistence and relationship links.
- `runtime/` owns deterministic cadence evaluation; `workflow/` owns agent
  context, tool policy, briefing production and deferred task proposals.
- `service/` owns agent lifecycle, chat, proposal confirmation, reminders,
  contact integration and the post-contact check-in loop.
- `state/` and `ui/` own the People surfaces and their reactive state.
  Shared agents, tasks, speech, nudges and design-system modules provide the
  underlying capabilities.

A check-in holds its comments, recordings and photos as entries of its own;
the text older check-ins were saved with reads as their first entry. Tapping
a check-in opens it the way a task opens, in the task page's own header: the
person's category and name above the title, its when, how, how long and how
it felt as words with their glyphs that edit in place, its topics after
them, and *Edit check-in* in its ⋮ menu; the words it was
logged with under a faint rule, then its timeline, with a floating bar
that adds a dictation, a comment or photos — and, behind its plus, the
logbook's Add sheet for a timer, a linked task or a pasted image; its row in
the log says what it
holds. Adding
to a check-in, or a recording's transcript arriving later, brings the
briefing up to date, and everything a check-in holds is part of what the
agent reads.

People live in the People tab. Their check-ins also appear in the Logbook,
as a filter type of their own, named for the person and opening on the
person's page. Check-ins are found by a Logbook search like any entry;
a person's name alone is not a search term there — the People tab's own
search finds people. Data stays on-device and syncs through the user's own end-to-end
encrypted Matrix rooms. Private people are hidden from both list and detail
routes when private entries are hidden; new check-ins inherit that privacy.
Contact channels never enter agent context.

Phases 1–8 of the original implementation plan are built; phase 9's privacy
manuals and release readiness remain outstanding. The architecture,
lifecycles, invariants, original plan and decision records are mapped in
[the relationship knowledge concept](../../../knowledge/features/relationships.md).
