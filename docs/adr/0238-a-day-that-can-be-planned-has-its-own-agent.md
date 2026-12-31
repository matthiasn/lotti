# ADR 0238: A Day That Can Still Be Planned Has Its Own Agent

- Status: Proposed
- Date: 2026-12-29
- Amends: [ADR 0032](0032-hierarchical-day-agent-coordination.md)
- Concepts: [Day-agent identities](../../knowledge/features/daily_os_next/agent-identities.md),
  [Planning chat](../../knowledge/features/daily_os_next/planning-chat.md)

## Context

ADR 0032 split planning into one coordinator and one agent per day. To avoid a
migration, a day for which the coordinator already had a plan or a capture stayed
with the coordinator for good. That was meant for days from before the split.

The rule had no date in it, and the coordinator could still plan. After its morning
digest it may schedule a wake for the day, and that wake was offered the planning
tools. One plan from it made the coordinator the owner of today. The planning chat
refuses a day the coordinator owns, so every message for that day failed before it
was stored, and trying again could not help.

## Decision

1. **Today and every day ahead belong to their own agent**, whatever the coordinator
   wrote for them. Only a day gone by stays with the coordinator.
2. **The coordinator gets no planning tools.** It briefs the day's agent with
   `issue_day_directive`; the day's agent plans, with the user.
3. **What the coordinator wrote for a day is the day agent's to change.** It can save
   or discard the coordinator's proposed changes and delete its plan, as it could
   already read them. The agent of another day cannot.

## Consequences

- A day that is locked now opens again with no data change, on every device that runs
  this version. A plan from a device with an older version no longer locks the day.
- The coordinator no longer prepares a draft before the user is up. Those drafts
  appeared as the live plan without anyone saving them, which
  [ADR 0231](0231-a-drafted-day-waits-for-save.md) had already ruled out for the chat.
- A day can hold messages under two agents: the coordinator's from before, and the
  day agent's. The chat shows the day agent's.
