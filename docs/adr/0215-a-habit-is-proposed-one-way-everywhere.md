# ADR 0215: A Habit Is Proposed One Way Everywhere, and Matched on the Device

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Goal agents](../../knowledge/features/goals.md#habits-the-coach-proposes),
  [Habits](../../knowledge/features/habits.md#a-habit-checked-off-by-its-medicines),
  [Health import](../../knowledge/features/health_import.md#medicines)

## Context

The guided setup made one generic routine from four fixed questions. "At least
one PR a day, one iOS release every week" ended under *Not included yet*, as a
sentence nobody could check off. "Every day for the past two weeks" was lost, so
a goal well under way opened with empty days and a warning. A habit the user
already had was made a second time. After the setup the coach had no way to
propose a habit at all.

Fixing this in the setup alone would have given the wake, the chat and the
check-in their own rules. Avoiding a duplicate by telling the model which habits
there are would have sent it every habit the user has.

## Decision

1. **One proposal, one apply.** `GoalHabitProposal` is a title, how often a week,
   the days already done and what checks it off. The setup and the
   `propose_goal_habit` tool share its fields, `parseGoalHabit`, the sheet that
   edits it and `GoalHabitProposalService`, which writes it.
2. **Matching happens on the device.** The model gives a title and other words
   for it. Lotti compares them with the user's habits. The same words in any
   order are taken for the same habit; a partial match is shown and the user
   chooses. The model is never told that a similar habit exists.
3. **Past days need the user's words.** Days count only when the quote the model
   gives stands in what the user said, and none is older than 90 days or in the
   future. The review shows the days on a calendar beside that quote.
4. **Nothing is written before the user accepts**, and accepting twice changes
   nothing. A new habit's id comes from the setup session or the change item. A
   day that has an outcome keeps it.
5. **The questions follow from the answers.** One fixed opener, then up to three
   questions from the model. Work under way is asked about tracking and history,
   not a first step. If a question cannot be had, the proposal comes next.
6. **The model sees what the user chose.** The setup sends the conversation, the
   name and unit of each measurable the user picked, and the names of habits the
   user spoke of. A private habit and a medicine are left out even then.
7. **Medicines stay on the device.** They are picked in Apple's own sheet, one by
   one, and what is picked there, the names, doses and intake, is in no prompt. A habit linked to several is
   an `and` rule with the standard dose of each, so the automatic check-off that
   exists needs no second engine.

## Consequences

- A habit with quite different words ("Ship it" for "Publish a release") is not
  found, and the user has to pick it in the sheet by renaming, or link it later.
- The coach may say it proposes a habit the user already has. The row then says
  so. The coach cannot, because it does not know.
- A cadence of less than once a week has no habit form. It is kept as something
  the coach remembers.
- An automatic check-off stays when a dose is taken back afterwards, as every
  automatic check-off does.
- A habit the user links to a goal is known to that goal's coach by its own title,
  as every linked habit is. The user decides whether that title names a medicine.
- Medicines need iOS 26. Daily totals sync like other health entries, so a habit
  is checked off on every device, but only the iPhone reads them.
