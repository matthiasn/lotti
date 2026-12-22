---
type: Feature Module
title: Task lines of a day
description: One line per task and past day saying what was done on it — what is read for it, who may be asked, when it is written, and how it converges.
resource: ../../../lib/features/daily_os_next/agents/service/day_task_notes_service.dart
tags: [daily-os, summaries, privacy, digest, time-tunnel]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-22T18:00:00Z }
stale_after: 2027-04-03
sources:
  - id: service
    resource: ../../../lib/features/daily_os_next/agents/service/day_task_notes_service.dart
    title: DayTaskNotesService — what is missing, what is read, what is stored
    last_modified: 2026-12-22
  - id: writer
    resource: ../../../lib/features/daily_os_next/agents/service/day_task_notes_writer.dart
    title: writeDayTaskNotes — the one forced tool call
    last_modified: 2026-12-22
  - id: tracked
    resource: ../../../lib/features/daily_os_next/logic/day_tracked_work.dart
    title: loadDayTracked — which task a time entry belongs to
    last_modified: 2026-12-22
  - id: provider
    resource: ../../../lib/features/daily_os_next/state/day_task_notes_provider.dart
    title: The service and the lines of a day
    last_modified: 2026-12-22
  - id: adr-0206
    resource: ../../../docs/adr/0206-a-line-per-task-once-the-day-is-over.md
    title: ADR 0206 — A line per task once the day is over
    last_modified: 2026-12-22
---

`DayTaskNotesEntity` (`day_task_notes:<dayId>`, owned by the coordinator)
holds a map from task id to one line: what the user did on it that day. The
[time tunnel](../time_tunnel.md) shows it under the task.

# When a line is written

`DayTaskNotesService.ensure(day)` is the only writer and can be called any
number of times. It asks for the tasks that are not in the record yet, and
makes no call when there are none.

![When a line is written](diagrams/task-lines-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Missing: time tracked on the task that day
  Missing --> Missing: today, no consent, no active planner or model, nothing recorded
  Missing --> Missing: the call failed
  Missing --> Written: the model gave a line
  Missing --> Empty: the model had nothing to say
  Written --> [*]
  Empty --> [*]
```

</details>

Two things call it:

- **The morning digest**, for the day before. `DayAgentWorkflow.onDayOver`
  runs after a [digest wake](coordination-protocol.md#the-digest-wake) however
  that wake ended, on the one device that holds its lease. The wake does not
  wait for it.
- **`dayTaskNotesProvider(day)`**, a second after someone stays on a day. It
  gives what is stored first, and reads it again when the planner's data
  changes, so a line from another device shows without a new call.

# What is read for it

`loadDayTracked` gives the time entries of the day, cut at midnight, with the
task each belongs to: the newest one that has a category. For each such task
`DayTaskFacts` holds:

| Fact | From |
| --- | --- |
| Minutes | The entries of the day, overlapping ones counted once |
| Words | The time entries themselves, and the notes and recordings of that day linked to the task or to one of them. A recording without a text gives its newest transcript |
| Checked off | Checklist items whose `checkedAt` is that day |
| Closed as | The task's status, when it is done or rejected since that day |

A task without words, checked items or a closing is not asked about. Each text
is cut at `maxCharsPerText` and each task at `maxCharsPerTask`; one call takes
the `maxTasks` with the most time, and the next `ensure` the others.

# Who may be asked

The call goes to the planner's thinking model, once for all missing tasks.
Tasks are numbered; no id is sent.

- **The category decides.** `categoryAutomationLookupProvider` must say yes
  for the task, since nobody asked for the line by hand. A task it says no to
  is not recorded, so it gets its line once the switch is on.
- **It is asked twice**, before a task's words are read and right before they
  are sent, because the switch can change in between.
- **A paused or stopped planner makes no call.**
- **A restricted planner stays in its categories.**
- **A private note or item stays out of a task that is not private.** The line
  is visible wherever the task is.
- **A recording with undecided transcript corrections** keeps its task
  waiting, as it does its own summary.

`DayBriefingFacts` is deliberately not reused: that type is what keeps notes
and transcripts out of the day briefing
([ADR 0193](../../../docs/adr/0193-the-day-briefing-sends-only-typed-facts.md)).

# Pitfalls

- **A line is not rewritten.** A note added to a past day later does not
  change the line of that day.
- **An item checked again** counts for the day of the last check.
- **Newest write wins for the whole day.** The service reads the record again
  after the call and keeps lines it finds there. Two offline devices can still
  each write the day, and one of the two stays.
