# ADR 0227: A Conflict Shows the Values of Every Type

- Status: Accepted — implemented in `entry_details.dart` and
  `entry_detail_text.dart` (`lib/features/sync/ui/widgets/conflicts/`).
- Date: 2026-12-26
- Extends: [ADR 0107](0107-a-conflict-shows-every-task-field.md), which did this
  for tasks, and [ADR 0224](0224-a-conflict-is-decided-on-the-entry-itself.md).

## Context

The page modelled what every entry has, and the fields of a task. For anything
else — an event's stars, a measured value, a habit's outcome, a person's birthday —
it said *Other details differ*, and all of it followed the version started from.
The user could see that something was lost, not what.

## Decision

1. **One table by type and JSON path** says what is compared, what is shown and
   what a pick takes over. Three separate lists would drift apart, and a value
   shown but not copied would be a silent loss.
2. **A value is what the user sees as one.** Who set it and when comes along and
   is no difference by itself: two devices that check the same item agree.
3. **What only makes sense together moves together**: the blocks of a day plan, a
   rating's answers, all data of a measurement, health sample, workout or survey.
4. **What the journal only copies is shown, not offered.** A goal's title and
   definition belong to its coach ([ADR 0053](0053-goal-driven-agents-per-goal-producers.md)),
   whose store settles on one version by itself. `GoalMirrorService` writes that one
   into the journal again at every start, so a pick made here would not last.
5. **Lists that only grow are joined**: statuses, approvals, links to an address
   book, labels taken off a task. Nothing is asked. One entry of such a list that
   says two things stays a difference. Transcripts are no such list: one can be
   deleted, and a join would bring it back.
6. **Two different values never read the same.** Where their wording is equal, the
   page adds that other details differ. A picture is drawn, with its crop.
7. **What is left is still said.** The guard of ADR 0107 stays for what has no
   wording a user would know: a file's path, the entry a rating belongs to, the
   data an AI response was made with.

A test changes each field of the data of every type and expects a named part, or an
entry in its list of exceptions.

## Consequences

- A new field of a type needs a line in the table, or in the test's exceptions.
- A task's own fields keep their entries of ADR 0107: they are compared by other
  rules, such as the calendar day of a due date.
- Values both versions share are shown only where they say what the entry is, such
  as a status or a measured value.
- A checklist item can hold approvals of a title it does not have. The one that
  counts is the one its title was set by, found by its time
  (`ChecklistItemData.titleApproval`), not the newest.
- The resolution protocol does not change.
