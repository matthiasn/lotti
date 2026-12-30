# Daily OS

Daily OS is Lotti's day planner. Instead of dragging tasks onto a calendar, the
user talks to the day's planner — typed or spoken — and it turns what they say
into an actual plan for the day, shown beside the conversation.

It is the `/calendar` tab. On desktop, one piece of it also lives outside the
tab: the docked day-view column on the right edge of the app shell
(`ui/widgets/day_view_side_panel.dart`) reuses the day timeline to keep a day's
planned-vs-recorded time visible beside the tasks list while the Tasks tab is
active. It opens on today and steps through days with the same compact date
strip the planner header uses. It starts hidden as a slim rail, is brought up
via the rail's calendar button and resized by its edge; both survive restarts.

## What it does for the user

- **Plans a day in a chat with its planner.** The day's conversation is open
  beside the Day page on a wide window; on a phone "Plan" sits on the bottom row beside the menu and opens it over the whole
  screen, navigation included. Until Daily OS has a model to plan with, that
  place offers "Set up Daily OS" instead, the way into its settings. Its mic transcribes through the Settings default profile. Say what you want to get done; the planner finds the tasks you mean, proposes
  the ones that do not exist yet, and drafts a timed plan. The draft waits on
  one card and as outlines on the day: take a block off, put it back, save the
  rest at once, undo it after
  ([ADR 0231](../../../docs/adr/0231-a-drafted-day-waits-for-save.md)). A
  question with a few likely answers offers them to
  tap. Each day keeps its own conversation; a check-in later in the day is
  one more message in it.
- **Plans what is due without being asked.** An empty chat for today or a
  day ahead opens with the planner speaking: the tasks due on that day, and
  one question, any fixed appointments? "No fixed appointments, plan my day"
  is one tap. A plan it drafts carries the due work unless you say to leave it
  ([ADR 0192](../../../docs/adr/0192-due-work-goes-in-the-day-plan-unasked.md)).
  The card counts what has no slot; saving leaves that open, and it is not
  brought up again.
  Overdue and undated work goes in only when you name it, so a long backlog
  never fills the day
  ([ADR 0198](../../../docs/adr/0198-overdue-work-is-not-due-today.md)).
- **Opens the chat on the day as it stands.** What is planned now and next, and
  what is done, head the chat. On a day with a plan the planner asks where work
  you did not get to should go, or whether you have to leave at a set time. It
  remembers that time as a block of the plan and plans before it
  ([ADR 0232](../../../docs/adr/0232-the-planner-chat-knows-the-day.md)).
- **Offers a goal that is behind a place on today.** Once a day, after work you
  did not get to: the goal's count, and where its habit or next step would fit.
  Yes puts it on the plan card; "Not today" holds for the day
  ([ADR 0233](../../../docs/adr/0233-the-planner-offers-a-goal-that-is-behind.md)).
- **Starts today with your coach.** Today's Agenda opens with the coach's
  card: one line on the goals that need you and the tasks that wait, *Play
  aloud*, and *Go through today*, the page's one filled button. Under it,
  *Your goals today* lists each goal that asks for something today, with
  *Mark done*. This needs no model. A goal shown there is not repeated under
  Goals further down
  ([ADR 0196](../../../docs/adr/0196-goal-blocks-are-one-catalog-seen-and-heard.md)).
- **Briefs the day when asked.** A folded card at the foot of the Agenda
  holds the written briefing: where the day stands and what remains. Unfold
  it and *Update now* writes it with the planner profile's model, from
  titles, statuses, minutes, checklist items and goals only; no recording,
  transcript or note is sent
  ([ADR 0193](../../../docs/adr/0193-the-day-briefing-sends-only-typed-facts.md)).
- **Remembers what you did on each task.** Once a day is over, each task you
  tracked time on gets one line on what you did, from that day's notes,
  recordings and checked-off items, wherever its category allows automatic AI.
  The time tunnel shows it
  ([Task lines of a day](../../../knowledge/features/daily_os_next/task-lines.md)).
- **Changes a day under way only with your say.** A day still ahead is
  redrafted as you talk; once it has begun, what you ask for comes back as
  changes on a card like the draft's. A plan
  committed before the sign-off step was removed counts as begun too. There is
  no sign-off step.
- **Respects what's real.** The plan knows about tasks already tracked today, due
  dates, estimates, and which tasks are blocked by others.
- **Opens on the calendar.** The Day timeline is the default view, plan or no
  plan: recorded time, imported workouts, check-ins with a length and events
  with a start and end sit on its recorded lane, and an event opens from its block. Agenda, Activity and
  Map are a tap away. The date is the page's title — *Today · Sunday* over *November 9* —
  and a strip of the week's seven days under it picks another day; a swipe
  pages a week. Under them, on every tab, one sentence says what the day holds
  and what is next, over a thin line showing how full it is by category.
- **Marks the day's focus.** The one task that must happen that day,
  picked or cleared from the page's ⋮ menu and stored as the must-do of the
  day's `evening_plan:<dayId>` register, says "Focus" on its plan and due
  rows; the readout names it.
- **Shows what each day had due, and its goals.** The Agenda lists every task
  due on the shown day, from every category, by priority — the done ones
  folded into one row. A task that is the due next step of a goal in today's
  briefing is shown once, as that goal's row. On a day gone by the ones still open say they are
  overdue; a day ahead shows what falls due on it. The day's events follow the plan,
  each with its status, and today also those of the two days before that are
  not completed yet; one the plan holds time for is listed under the plan only. Then come the active goals as
  they stand on that day, those whose part is done folded the same way. Then
  the day's recorded time adds up per task, each row opening its task;
  Activity keeps the session-by-session list.
- **Goes through the day on a map.** The Map tab lists the recordings, tracked time,
  photos and notes of the day in order. One map has the photos, the stays and the work at
  their places and flies from entry to entry; on a wide window it shows each one there with
  its photo or player and its words. An entry without a saved position says so.
  On a day with precise positions those off by more than 100 m stay off the map, unless that is
  turned off in the settings. The map can be hidden, moved
  and zoomed. A click on a dot, the hours of the day and the steps between entries lead to
  an entry in the list, which opens in the logbook. A wrong location can be removed.
- **Reads the day out.** The sentence over every tab, and the briefing the
  companion speaks, name the focus and count the due tasks done and the
  goals met, for any day.
- **Briefs the day aloud.** With the companion on, she sits in the Day header;
  tap her and she says how many blocks are planned, what is next, the longest
  block and the time still free — from the plan alone, with the on-device
  voice. Without a plan, she invites you to plan it.
- **Shows time that overlapped.** A call taken during a tracked session sits
  inset on top of it, and sessions started together share the lane side by
  side — on the Day view and in the docked day column alike.
- **Keeps everything even when things fail.** A recording is saved before anything
  is transcribed, and a failed transcription is retried in the background rather
  than losing the recording. Closing the app mid-plan does not lose the request.
- **Reviews and edits by hand.** Blocks can be dragged, resized, retitled,
  recategorized or deleted, tied to a task or an event or turned into one, and a
  recording's text can be corrected in the normal
  editor — corrected text is respected and never overwritten by a late machine
  transcript.
- **Hears how the day went in the same chat.** Tell the planner what got done
  and what did not; for today or yesterday it keeps a short note that later
  days' planning reads. The next day's chat offers the work left open: tasks
  the day planned or had due that are still open, unless they are now due
  after that day — those can still come up among the open work, not as
  leftovers.
- **Plans tomorrow in the evening.** A banner offers "Plan tomorrow" at a time
  you pick, or when a goal it follows (your daily journal, say) is done; it
  opens tomorrow's chat. A "Tomorrow is planned" goal can count the evenings
  you planned. The prompt, its time and the goal it follows are set in Daily OS
  settings.
- **Remembers across days.** The planner keeps durable notes about how the user
  works, reviews the past week each morning, and carries commitments forward.

## What it owns

The Day surface and its Agenda / Day / Activity / Map views; the per-day planning
chat; the day-agent workflow, prompt assembly and planning tools; the
day-plan store; the evening banner and planning goal; the device-local
processing outbox that transcribes day recordings; and Daily OS settings and
personalization.

It does not own the agent runtime itself — wake scheduling, memory and the review
gates live in [agents](../agents/README.md) — nor transcription and model routing,
which belong to [ai](../ai/README.md). The chat view is the shared agent chat
from [agents](../agents/README.md). The banner dock the evening prompt
shows in belongs to [nudges](../nudges/README.md), and "one goal's done
day wakes another goal" belongs to [goals](../goals/README.md).

## Where the code lives

```text
lib/features/daily_os_next/
├── agents/     # day-agent workflow, services, prompt building
├── database/   # day_processing.sqlite (device-local job outbox)
├── logic/      # pure predicates (availability, recorded time)
├── services/   # transcription jobs, outbox repository and runtime,
│               # evening plan prompts
├── state/      # providers, selected date, runtime wiring
├── ui/         # Day page, planning chat pane, timeline, editors
└── util/
```

The shared day-plan aggregate lives in `lib/classes/day_plan.dart` and is extended
here rather than duplicated.

## The week a recording belongs to

Weekly totals bucket each recorded entry by the wall clock of the device that
recorded it, so an hour worked at 9am in Tokyo counts to that Tokyo Monday on
every device the user owns — rather than shifting with whichever device happens
to be doing the summing.

The mechanism, the convergence argument it rests on, and how older registers are
migrated are in
[the coordination protocol concept](../../../knowledge/features/daily_os_next/coordination-protocol.md).

## Performance envelope

Daily OS carries deterministic offline regression gates and live model
evaluations so planning cost and quality remain visible as the feature evolves.
The authoritative performance contract, current baselines, commands, and live
Melious evidence are in
[day-planning evaluation and benchmarks](../../../knowledge/features/daily_os_next/evaluation.md).

## How it works

The runtime architecture — agent identities and the per-day cutover, the wake
prompt and its caching contract, the planning tools, the transcription
outbox, the coordinator protocol, dependency-aware planning, the UI surfaces and
the evaluation harness — is documented in the knowledge bundle:

**→ [knowledge/features/daily_os_next/](../../../knowledge/features/daily_os_next/)**
