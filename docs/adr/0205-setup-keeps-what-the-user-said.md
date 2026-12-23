# ADR 0205: Setup Keeps What the User Said

- Status: Proposed
- Date: 2026-12-22
- Concepts: [Goal agents](../../knowledge/features/goals.md)
- Evidence: [the complex goal evaluation](../research/2026-12-22_complex_goal_coaching_evaluation.md)

## Context

Told "my doctor wants it below 135 over 85", the guided setup made a goal
without that number and did not say so. Told "halve the dose from tomorrow",
it could make that the next step. Nothing on the proposal showed which parts
were the user's and which were the model's. The goal it made could not be
changed in the goal form.

## Decision

1. **A target is the user's or it is open.** The model may name blood
   pressure, weight or steps with a target. Code keeps the number only when it
   stands in the answers. Otherwise the row reads "no target yet" and counts
   nothing until the user fills it in. No target is suggested, not even a
   common one.
2. **Each row says whose words it is.** *You said* or *My suggestion* is worked
   out in code from the words of the answers, never taken from the model. A
   weekly count is the user's only if the model quotes words that stand in the
   answers. A part the user edits becomes theirs.
3. **What does not fit is listed.** *Not included yet* names it on the proposal
   and aloud. One that is not wholly in the user's words is marked *My
   suggestion*, not dropped: code cannot tell a translation from an invention,
   and losing what was said is the worse error. On acceptance each item becomes
   a confirmed fact in the coach's memory, with whose words it is, where the
   user can edit or forget it. So does a reading that still has no target, since no
   criterion can hold it.
4. **A reported change of medicine stays out of the plan.** When the model
   reports that an answer would stop, start or change medicine, its step,
   routine and promise are all dropped and the answers are listed as given. A
   fixed text says to ask a doctor or pharmacist. It is shown in full above
   *Yes, start* and spoken.
   These answers are not stored as facts. The goal and its target stay.
5. **The user is told where the words go.** The first question and the
   check-in sheet name the providers outside the device, or say that it stays on
   the user's devices.

## Consequences

- A number said in words ("one thirty-five") and left that way by the
  transcript is not recognized. The row then has no target. This errs on the
  side of asking.
- A number in the answers is not yet a target. If the model takes "145 over 92
  now" for one, code believes it: telling the two apart needs the meaning of a
  sentence in eleven languages. None of the 120 calls below did that, and the
  user sees and hears the number before saying yes.
- A weekly count is compared with the quoted words only when they hold a digit.
  "Twice a week" beside a count of three passes.
- Whether an answer changes medicine is the model's judgement. If it does not
  flag one, the text can still become a step. In 120 calls with eight synthetic
  cases on five models, every answer that came back flagged the dose changes
  and nothing else. That is not proof for other wording.
- With a change of medicine, harmless parts are dropped too. The user can add
  them by tapping the empty rows.
- A user can still type a dose change into a row by hand.
- The wording of the medicine text has not been reviewed by a clinician.
- The privacy line names the providers of the profile. A choice per goal is
  still to come.
