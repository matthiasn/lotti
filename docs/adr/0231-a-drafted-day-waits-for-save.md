# ADR 0231: A Day Drafted in the Chat Waits Until the User Saves It

- Status: Proposed
- Date: 2026-12-27
- Amends: [ADR 0184](0184-a-day-plan-needs-no-sign-off.md) (a chat draft took
  effect at once), [ADR 0192](0192-due-work-goes-in-the-day-plan-unasked.md)
  (a draft without the due work was refused)
- Concepts: [Planning chat](../../knowledge/features/daily_os_next/planning-chat.md)

## Context

On a day still ahead, the planner's draft became the plan the moment it was
written. The user learned from prose what had changed, and could only undo it
by asking for another draft. On a day under way the same request came back as
one card per change, each with Accept and Reject.

Due work made it worse. A draft without every due task was refused unless the
user's words named the task to leave out. "Leave the rest open" names nothing,
so the planner put the work back, however often the user said it.

## Decision

1. **A draft made in the chat is stored, not applied.** It is a change set
   under `plan_draft:<uuid>` holding what turns the saved plan into the drafted
   one. A day has one waiting draft; a newer one retires it.
2. **One card for a draft and for changes to a live plan.** Every row can be
   taken off and put back. *Save* applies the rest in one transaction, and
   *Undo* restores the plan and the card.
3. **What is due and has no slot is the user's decision.** The planner is asked
   once per wake for due work a draft lacks, and may then leave it out. The
   card counts it. Saving stores the tasks left open on the plan
   (`leftOpenTaskIds`), and neither the planner nor the card brings them up
   again. A task taken off a card stays out of the next draft too.
4. **The Day page shows an unsaved block as an outline.** It counts toward
   nothing and cannot be edited there. A moved block stays where it is saved.
5. **No model judges the user's words here.** The word matching that decided
   whether a task had been set aside is gone.

The user's own edits on the timeline still apply directly, and nothing signs a
saved day off.

## Consequences

- A day has no plan until a draft is saved, so the evening banner, the planning
  goal and the briefing count it from then.
- The change set syncs like any other. A device on an older build shows the
  draft's rows as single proposals once the day has a plan, and nothing before.
- Undo is refused once a newer draft waits, once a block it changed was
  changed again, and for change sets decided before
  this change, which kept no record of the earlier blocks.
- *Keep as draft* folds the card for the session only; the draft waits either
  way.
