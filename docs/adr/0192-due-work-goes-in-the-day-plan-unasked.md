# ADR 0192: Due Work Goes in the Day Plan Unasked

- Status: Proposed
- Date: 2026-12-14
- Amends: the planning chat's "what the user names is the plan" rule (#5308)
- Concepts: [Daily OS planning chat](../../knowledge/features/daily_os_next/planning-chat.md)

## Context

The day planner's chat saw the user's open work, overdue and due first, but
planned only what the user named. A task due that day went into the plan
only when the user mentioned it, and otherwise into the reply's question.
`DayChatContext.checkDraft` enforced the rule, because the model kept
slipping unrequested work into plans. The planner also never spoke first:
an empty chat waited for the user to type.

A due date is a commitment, though. The work due on a day, and overdue work,
belongs in that day's plan without being asked for. It is changed only by
negotiation: the user sets it aside or moves its date.

## Decision

1. **Due work is its own input.** The chat context names the open tasks due on
   the plan day or before it (`dueTasks`).
2. **Every draft carries it.** It goes in named or not, at its estimate or 30
   minutes. `checkDraft` refuses a draft that leaves an unblocked due task
   out, unless one of the user's turns names that task (setting it aside).
   It accepts a due block without the user's words. "Plan my day"
   (`fitsAvailable`) starts with the due work and fills the rest around it.
   A full day keeps the due work and says what does not fit.
3. **A live plan gets it by proposal.** A due task missing from a plan whose
   day has begun is added through the planner's proposed change, which the
   user accepts.
4. **The planner speaks first.** An empty chat for today or a day ahead opens
   with what is due and one question, "any fixed appointments?". A one-tap
   "No fixed appointments, plan my day" sends the user's first turn. The
   opener is drawn from local data, so no model is waited for.

Other open work still goes in only when the user names it.

## Consequences

- The model cannot drop due work silently. Setting a task aside needs the
  user's own words in the chat.
- Moving a due date is still the user's action; the planner asks which work
  to move. A proposal card that moves a due date is left for later.
- The live day-chat evals now expect due work in every draft.

## Related

- [ADR 0181](0181-each-days-plan-is-a-chat-with-its-planner.md)
- [ADR 0184](0184-a-day-plan-needs-no-sign-off.md)
