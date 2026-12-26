# Day briefing: where it stands and four playable directions

Design exploration, 2026-12-26, against base `3074852c80`. No app code changes
here. The runtime behaviour is described in
[Daily OS surfaces](../../../knowledge/features/daily_os_next/ui-surfaces.md);
this note covers what to build next and why.

**Recommendation: build [One card](#1-one-card).** Lotti already has a
model-written day briefing. It sits at the foot of the Agenda, below other
places that also describe the day, and it doesn't say when it is out of date.
The most useful change is to bring those places together in one card at the top.

- [Play the prototypes](#play-the-prototypes)
- [What exists today](#what-exists-today)
- [What the briefing is](#what-the-briefing-is)
- [The four directions](#the-four-directions)
- [Comparison and recommendation](#comparison-and-recommendation)
- [Production plan](#production-plan)
- [Open questions](#open-questions)
- [What was checked, and what was not](#what-was-checked-and-what-was-not)

## Play the prototypes

Open [`prototypes/index.html`](prototypes/index.html) in a browser. It needs no
build, server or network. From the repository root:

```sh
xdg-open docs/design/day_briefing/prototypes/index.html   # macOS: open
node docs/design/day_briefing/prototypes/day_test.js      # checks the counting
```

If the browser blocks local files, serve the repository instead and open
`http://localhost:8000/docs/design/day_briefing/prototypes/`:

```sh
python3 -m http.server 8000 --bind 127.0.0.1
```

Each direction has its own link: `#one-card`, `#report`, `#walk` and `#now`.
The controls above the frame set the time (7:40 AM or 3:55 PM), the day (busy,
empty or loading), the next update (works, fails once or no model), the window
and the look.

To see the main idea, open the briefing at 7:40 AM, go back, switch to 3:55 PM
and open it again.

**What is simulated.** Tasks, goals, times and checklist items are sample data
from the penguin demo world. A script writes the briefing sentences after a
short delay, and the page labels them as sample text. No model or agent runs.
Planning, browsing tasks, the other tabs and the week strip do nothing. The
companion is a still picture exported from the app's own drawing.

**How they were made.** The request asked for the "Glados design capability".
Nothing by that name was available, so **Glados was not used**. In this
repository, `glados` is only a Dart property-testing package. The prototypes are
hand-written HTML that use the values in
[`tokens.json`](../../../assets/design_system/tokens.json).

## What exists today

### PR #3221 is not a blocker

[#3221](https://github.com/matthiasn/lotti/pull/3221) merged on 2026-05-26. The
work this exploration builds on has also merged:

| PR | Merged | What it added |
|---|---|---|
| [#5384](https://github.com/matthiasn/lotti/pull/5384), [#5389](https://github.com/matthiasn/lotti/pull/5389) | 2026-12-13, 12-14 | Due tasks on the Agenda, grouped into open and done; goals; time per task |
| [#5401](https://github.com/matthiasn/lotti/pull/5401) | 2026-12-15 | The model-written day briefing ([ADR 0193](../../adr/0193-the-day-briefing-sends-only-typed-facts.md)) |
| [#5426](https://github.com/matthiasn/lotti/pull/5426) | 2026-12-18 | The coach's card at the head of the Agenda; the written briefing moved to the foot |
| [#5493](https://github.com/matthiasn/lotti/pull/5493) | 2026-12-24 | One shell for all agent cards; the companion on them became 72 px |

### The page

![Today's Agenda on a desktop](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/before/day_desktop.png)

![The written briefing, at the foot of the Agenda on a phone](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/before/written_phone.png)

These are the real widgets with sample data, drawn by the screenshot tests. The
numbers below mark every place that speaks about the day.

```text
┌──────────┬──────────────────────────────────────────┬─────────────────┐
│ Sidebar  │ June 8  [Agenda|Day|Activity|Map]   (1)  │ (4) Planner     │
│          │ M8  T9  W10  T11  F12  S13  S14          │     chat, 400px │
│          │ (2) Summary strip: focus, counts, plan   │                 │
│          │     "2 things I noticed"                 │                 │
│          ├────────────── scrolls ───────────────────┤                 │
│          │ (3) Your coach: "Go through today"       │                 │
│          │     Your goals today / Due / Plan        │                 │
│          │     Events / Goals / Time per task       │                 │
│          │ (5) Written briefing, with Update        │                 │
└──────────┴──────────────────────────────────────────┴─────────────────┘
```

| # | Place | Code | Who writes it |
|---|---|---|---|
| 1 | Companion in the header, 48 px; reads the strip aloud | [`day_briefing_companion.dart`](../../../lib/features/daily_os_next/ui/widgets/day_briefing_companion.dart) | Counted |
| 2 | Summary strip: focus, next up, tallies, planned time | [`day_page.dart`](../../../lib/features/daily_os_next/ui/pages/day_page.dart), [`day_briefing.dart`](../../../lib/features/daily_os_next/logic/day_briefing.dart) | Counted |
| 3 | Coach's card, 48 px; starts "Go through today" | [`day_coach_section.dart`](../../../lib/features/daily_os_next/ui/widgets/day_coach_section.dart), [`goal_coach_card.dart`](../../../lib/features/goals/ui/unified/goal_coach_card.dart) | Counted |
| 4 | Planner chat | [`day_page.dart`](../../../lib/features/daily_os_next/ui/pages/day_page.dart) | Planning agent |
| 5 | Written briefing, 72 px | [`day_briefing_card.dart`](../../../lib/features/daily_os_next/ui/widgets/day_briefing_card.dart) | Model, when asked |

### Navigation

```mermaid
flowchart TD
  start[App start] --> day[Day tab, the default]
  day <--> agenda[Agenda tab]
  day <--> activity[Activity tab]
  day <--> map[Map tab]
  agenda -->|coach's card| session[Go through today, a page]
  agenda -->|scroll to the foot| written[Written briefing, unfolds in place]
  day & agenda -->|Plan| chat{Room for a 400 px pane?}
  chat -->|yes| pane[Planner beside the day]
  chat -->|no| page[Planner as a page]
  link["/calendar/plan/date"] --> chat
```

The app starts on the **Day** tab
([`plan_view_provider.dart`](../../../lib/features/daily_os_next/state/plan_view_provider.dart)
starts empty and `day_page.dart` falls back to `PlanView.day`), so nobody sees
the briefing without changing tabs. It has no link of its own;
[`daily_os_next_routes.dart`](../../../lib/features/daily_os_next/ui/daily_os_next_routes.dart)
only knows `plan`.

### Where the data comes from

| What | Source |
|---|---|
| Due tasks, open and done | [`day_due_tasks_provider.dart`](../../../lib/features/daily_os_next/state/day_due_tasks_provider.dart), grouped by [`day_due_tasks.dart`](../../../lib/features/daily_os_next/logic/day_due_tasks.dart), drawn by `DayOpenDoneGroup` in [`day_done_fold_row.dart`](../../../lib/features/daily_os_next/ui/widgets/day_done_fold_row.dart) |
| Goals and how they stand | [`day_goals_provider.dart`](../../../lib/features/daily_os_next/state/day_goals_provider.dart), [`day_goal_steps_provider.dart`](../../../lib/features/daily_os_next/state/day_goal_steps_provider.dart) |
| Counts in the strip | [`day_tally_provider.dart`](../../../lib/features/daily_os_next/state/day_tally_provider.dart) |
| Focus | [`day_focus_provider.dart`](../../../lib/features/daily_os_next/state/day_focus_provider.dart) |
| Recorded time | [`actual_time_blocks_provider.dart`](../../../lib/features/daily_os_next/state/actual_time_blocks_provider.dart), [`recorded_time.dart`](../../../lib/features/daily_os_next/logic/recorded_time.dart) |
| Everything the model may see | `DayBriefingFacts` in [`day_briefing_facts.dart`](../../../lib/features/daily_os_next/logic/day_briefing_facts.dart) |
| The model call | [`day_briefing_writer.dart`](../../../lib/features/daily_os_next/agents/service/day_briefing_writer.dart), run by [`day_briefing_controller.dart`](../../../lib/features/daily_os_next/state/day_briefing_controller.dart) |

### The companion's sizes

| Where | Size | Shows |
|---|---|---|
| Day header, coach's card | 48 (`ControlSizes.avatar`) | Bust |
| Agent cards, including the written briefing | 72 (`companionEdge`) | Bust |
| "Go through today", goal setup | 168 (`companionCard`) | Full figure |
| Stage dialog | Dialog of up to 1152 × 864 | Full figure |

On desktop the Agenda shows her at 48 and 72, both on phones too. The larger
figure exists but isn't used on this page.

**About 1.5 inches** is 144 logical pixels on a nominal 96 dpi screen and about
190 on a laptop with 127 logical pixels per inch. The existing 168 lies between
the two, so no new size is needed. This is arithmetic, not a measurement: how
large she looks depends on the screen and its scaling.

### What gets in the way

1. **Five places speak about the same day.** On a desktop, four are in view
   before scrolling.
2. **They disagree.** In one capture, the strip says "1 of 3 due tasks done" and
   the Due header says "1 of 2 done". `dayTallyProvider` counts every due task;
   [`day_due_tasks_section.dart`](../../../lib/features/daily_os_next/ui/widgets/day_due_tasks_section.dart)
   leaves out those already shown as a goal's next step.
3. **The briefing never looks old.** The card passes `isStale: false` and always
   offers Update. A sentence from the morning reads the same at 4 PM.
4. **It is lost on restart** and does not reach other devices. ADR 0193 chose
   this for the first version.
5. **The prompt asks for judgement.** The `time` field asks "whether it went to
   what the day is for", and the system message says "judge them". That conflicts
   with leaving out views such as time "spent well".
6. **Status changes are missing.** The facts hold a task's status now, not what
   it was this morning. `TaskData.statusHistory` in
   [`task.dart`](../../../lib/classes/task.dart) has the dates to work it out.
7. **The model rewrites things the app can count**, such as what was checked off.
   #5426 moved the written card because it was still a wall of text.

## What the briefing is

**Purpose.** On any day and at any time, answer: where do I stand, what changed,
what is left?

### Beyond due tasks and goals

| Question | Shown as | Counted or written |
|---|---|---|
| What matters now? | One or two sentences | Written by the model, dated |
| What is due? | The Agenda's existing open and done group | Counted |
| How are today's goals doing? | Count, target and today's step | Counted |
| What did I work on? | Each task with its status change, "Open → In progress" | Counted |
| Where did time go? | Minutes per task, and time on no task | Counted |
| What got done? | Checked-off items | Counted |
| What is left? | Open tasks and their open checklist items | Counted |
| Is this current? | The time it was written and what changed since | Counted |

**Facts and interpretation stay apart.** The app counts every figure from one
set of facts, so two places can't disagree. The model writes only the opening
sentences, and they carry their time. If they are out of date, a counted line
takes their place as the headline.

**No verdicts.** "1h 35m on the launch review" is a fact. "A productive morning"
is not allowed. The model may name what is due, next or unplanned.

### What it may contain

- **Allowed:** titles of tasks, goals and checklist items; status, priority and
  due date; planned and recorded minutes; category names; event titles that are
  already in the plan.
- **Never:** audio, transcripts, meeting notes, note text, event reports or task
  summaries. An untitled recording appears as time in its category, because its
  title can be the first line of a transcript.
- **Limits:** keep today's 12 tasks and 8 items per task for the model. The page
  itself can show everything.
- **On an empty day** nothing is sent.

`DayBriefingFacts` already enforces this by type, and a test feeds it transcript
text to prove none gets through. Titles do reach the model that the planner's
profile names, which may be a cloud service. People can write anything in a
title, so "What the model is told" in the second prototype says this plainly.

### When it is refreshed

```mermaid
stateDiagram-v2
  [*] --> Counted
  Counted --> Writing: open or Update
  Writing --> Current: written
  Writing --> Failed: call failed
  Current --> Outdated: a fact changed
  Outdated --> Current: the change was undone
  Outdated --> Writing: open or Update
  Current --> Writing: Update
  Failed --> Writing: Try again
```

- **Landing on the Agenda never calls a model.** The counted part is always live.
- **Opening the briefing is the request.** It writes if there is no briefing or
  the facts have changed. If nothing changed, it shows what is there.
- **Update always writes again.**
- **While it writes**, and if it fails, everything already shown stays.
- **"Changed" means the facts changed**, not that time passed.

This widens decision 1 of ADR 0193, "an Update tap writes it", so it needs a new
ADR.

## The four directions

All four share the same facts, refresh rules, companion and states. They differ
in where the briefing lives and how you move through it.

### 1. One card

`prototypes/index.html#one-card`

![One card, open, on a desktop](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/written_desktop.png)

![One card on a phone, with changes since the morning](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/day_phone.png)

The companion stands in one card at the top of the Agenda. It replaces the
strip, the coach's card, "Time per task" and the written card.

- **In the morning:** *Brief me* writes the sentences. *Show details* unfolds
  time and what is still open.
- **Later:** the card is in the same place and says what changed. *Update*
  rewrites it.
- **Good:** one place to look, no new navigation, and the briefing sits directly
  above the due tasks and goals.
- **Costs:** an open card pushes the due tasks down. The coach's session loses
  its card and needs a button here.
- **Effort:** medium, mostly moving existing parts.
- **Privacy:** same data as today.

### 2. Report beside the day

`prototypes/index.html#report`

![The report beside the Agenda](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/report_desktop.png)

![The report as a page on a phone](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/report_phone.png)

The briefing is a page of its own. On a desktop it takes the planner's place
beside the day; on a phone it covers the screen, with Back.

- **In the morning:** *Open the briefing* writes and shows it. **Later:** the same
  button, or a link such as `/calendar/briefing/2026-06-08`, which is what a
  morning notification would open.
- **Good:** the most room, a natural home for earlier days, and the clearest
  place to say what the model is told.
- **Costs:** one more place to go. On a desktop, the planner and the report can't
  be open together. Due tasks appear twice.
- **Effort:** medium to high: a route, pane switching and Back on each platform.
- **Privacy:** same data. A link must carry only the date.

### 3. Walk through the day

`prototypes/index.html#walk`

![A step of the walk on a desktop](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/walk_step_desktop.png)

![The first step on a phone](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/walk_phone.png)

The companion takes you through the day one thing at a time, and you tick things
off as you go. It extends "Go through today" from goals to the whole day.

- **In the morning:** *Go through the day*. **Later:** the same button; steps with
  nothing to say are left out. Arrow keys move and Escape closes.
- **Good:** the most guided, nothing to scan, and the largest companion.
- **Costs:** slow for a quick look, and you never see the whole day at once.
- **Effort:** medium on top of
  [`goal_today_session_page.dart`](../../../lib/features/goals/ui/pages/goal_today_session_page.dart).
- **Privacy:** same data, but one task fills the screen in large type.

### 4. She stands at now

`prototypes/index.html#now`

![The Agenda split at the present moment](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/now_desktop.png)

![The same on a phone](https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/pr-screenshots/day-briefing-exploration/72b7fc5bd5013b9ef14b848220912ae359539a1a/after/now_phone.png)

The Agenda becomes the briefing. What happened is above the companion, what is
left is below, and she moves down the page as the day goes on.

- **In the morning:** she is at the top with the whole day below. **Later:** the
  page opens where she stands.
- **Good:** no duplicated lists, and past and future are clear at a glance.
- **Costs:** the done and not-done group is split in two. The page changes shape
  during the day, and it only makes sense for today.
- **Effort:** high. It rebuilds an Agenda that has changed several times this
  month.
- **Privacy:** same data; recorded work is always in view.

## Comparison and recommendation

| | One card | Report | Walk | At now |
|---|---|---|---|---|
| Read at a glance | **Yes** | After opening | No | **Yes** |
| Places that speak about the day, today five | **2**: card and planner | 3 | 3 | **2** |
| Taps to the full briefing | 1 | 1 | 1, then up to 5 | 0 |
| Keeps the merged due-task group | **Yes** | **Yes** | **Yes** | No |
| Planner stays visible on a desktop | **Yes** | No | No | **Yes** |
| Works for past days | Yes | **Best** | Poorly | Poorly |
| Has a link of its own | No | **Yes** | Possible | No |
| Room to grow | Some | **Most** | Some | Little |
| Effort | **Medium** | Medium to high | Medium | High |

These ratings are my judgement from building and using the prototypes. No users
tested them.

**Build One card first.** It meets the request for a prominent companion card,
fixes the competing summaries and the disagreeing counts, and leaves the merged
Agenda intact. Keep "Go through today" as an action on the card. Add the report
page later if people want earlier days or a link from a notification. Its content
would be the card's opened details, so little work is lost.

**What moves out of the strip.** The prototypes leave out three things the strip
shows today, and none should disappear by accident:

- *Planned and free time:* move to the Plan section's header.
- *"2 things I noticed":* keep it directly under the card.
- *Read aloud:* keep the existing button on the card, where the owner has it on.

### Accessibility and small screens

- Headings, lists and checkboxes are real ones. Every action works from the
  keyboard and is at least 44 px high.
- Status always has words; colour is never the only sign.
- A finished or failed update is announced. Focus stays where it was when a box
  is ticked, and returns to the button after Back or Escape.
- The companion is decorative to a screen reader; her words are text.
- Below 560 px she is 128 px tall and stands beside the headline. Text and
  buttons then use the full width.
- Motion is off when the system asks for less.

In Flutter this needs the same checks again with VoiceOver and TalkBack.

## Production plan

Each phase is one pull request against `main` and works without the next.

### Phase 1: one set of counts

- Have `dayTallyProvider`, the Due header and the coach's line count from one
  place. A due task shown as a goal's step still counts as due.
- Add status changes to `DayBriefingFacts`: the status before the day's first
  change and the status now, from `statusHistory`.
- Tests: the three counts agree with a goal step among the due tasks; a status
  changed yesterday, changed twice today, and changed and reversed.

### Phase 2: the card

- Build the card on `AgentCardShell`, at the head of
  [`agenda_view.dart`](../../../lib/features/daily_os_next/ui/widgets/agenda_view.dart),
  above the existing due-task group. Replace the strip, coach's card, "Time per
  task" and the foot card.
- Give the shell a full-figure variant at `ControlSizes.companionCard` (168) for
  cards at least 560 px wide. Narrow cards need a size: 128 is drawn here and has
  no token, so ask the owner before adding one.
- Hide the header companion on the Agenda, so she appears once.
- Decide whether the first visit of the day opens the Agenda
  ([open question 2](#open-questions)).
- Widget tests: every state below, both themes, 200% text, long German titles.

| State | What shows |
|---|---|
| Loading, first time | Placeholder rows; the companion is already there |
| Nothing written | The counted line and *Brief me* |
| Writing | Everything already shown, plus "Writing…" |
| Current | The sentences and when they were written |
| Out of date | The counted line, what changed, and *Update* as the main button |
| Failed | The last sentences and their time, the reason, *Try again* |
| Empty day | "Nothing is due, planned or recorded", *Plan the day*, *Browse tasks* |
| No model | All counted parts, and a link to the profile's settings |

### Phase 3: refresh

- Keep the facts a briefing was written from beside it. It is out of date when
  the current facts differ.
- Write on open when it is missing or out of date. Ignore a second tap while one
  is running.
- Reduce the tool call to the headline. Remove "judge them" and "whether it went
  to what the day is for" from the prompt, and forbid verdicts.
- Run the prompt on the owner's usual models before merging, and check that each
  sentence is supported by the facts.
- Record the refresh rule in a new ADR.
- Tests: opening unchanged facts makes no call; changed facts make exactly one; a
  failure keeps the old sentences; the clock alone never makes it out of date.

### Phase 4: keep it

- Store the last briefing and its facts for each day, and sync them, so a restart
  or another device shows the same words. ADR 0193 names the day agent's report as
  the place.
- Tests: restart, two devices writing the same day, and deleting a day's data.

### Integration tests

Add one test in `integration_test/` against a real database and a fake model:

1. **Data selection.** Seed due, planned, worked-on and unrelated tasks, private
   entries, a transcript, a meeting note and an untitled recording. Assert that
   the outgoing request holds exactly the allowed titles and none of the text.
2. **Refresh.** Open, go back, check off an item, reopen. Assert that the card says
   what changed, that one new request was sent, and that it holds the new state.
3. **Empty day.** Assert that no request is sent and both actions work.

## Open questions

1. **Read or spoken?** "Read out" could mean a summary to read or spoken audio.
   This exploration assumes **a summary to read**. Lotti can already read the
   strip, the coach's card and the written briefing aloud, behind a setting. The
   prototypes make no sound and the plan adds no speech work. Should *Brief me*
   also speak?
2. **Should the Agenda open first?** Today the Day tab does. I suggest opening the
   Agenda on the first visit of a day, then keeping the last tab used.
3. **Is opening it enough to call the model?** It makes the briefing current, and
   each changed reopening costs a call. The alternative is to call only on
   *Update*.
4. **Which agent signs it?** Today the briefing is one call with the planner's
   profile, not an agent run. If the coach, planner and briefing should be one
   agent with one memory, settle that before phase 4 stores anything. Phases 1–3
   don't depend on it.
5. **Is 168 large enough** on your laptop? Please judge it at 100% zoom in the
   prototype.

## What was checked, and what was not

**Checked**

- The code paths, sizes, routes and prompt wording above, by reading them at
  `3074852c80`; the pull requests' state, on GitHub.
- The current page, by running `day_page_screenshots_test.dart`: 71 tests passed.
- The prototypes in Firefox: 152 scripted checks across all four, at full and
  phone width. They cover open, back, refresh, failure and retry, no model, empty,
  loading, keyboard use, focus and 200% text. The script is not in the repository.
- The counting in `day.js`, with `day_test.js`.

**Not checked**

- **The app was not run on a device, and no live agent or model was called.** This
  machine lacks libraries that the Linux build needs. How well a real model writes
  these sentences is unknown.
- The prototypes were not opened in Chrome or Safari, on a real phone, or with a
  screen reader.
- The companion's size in inches was not measured on a screen.
- The effort ratings are estimates.
