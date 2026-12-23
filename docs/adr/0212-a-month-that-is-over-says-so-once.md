# ADR 0212: A Month That Is Over Says So Once

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Time tunnel](../../knowledge/features/time_tunnel.md),
  [Nudges](../../knowledge/features/nudges.md)

## Context

The time tunnel only shows what somebody goes looking for. The end of a month is
a natural moment to look back, and nothing in the app marked it. A replay that
starts by itself would take the pace out of the user's hands.

## Decision

1. **One banner per month**, in the banner dock the agents use: *Your November is
   ready.* It is raised by the app and needs no model.
2. **Its id is the month.** Every device derives the same id, so the month is
   announced once for all of them. A row in any state means it was.
3. **A month without a memory is not announced.** It needs an event that took
   place or a check-in with words.
4. **It opens the tunnel on the last day of that month** and marks the month on
   the year strip. Nothing plays.
5. **Being there takes the banner down**, on every device. The row becomes
   *dismissed*, since that also wins over a device that raises the same month
   before it hears of the visit.
6. **After seven days it goes quiet by itself.**

## Consequences

- Only the month that ended last is announced. Whoever opens the app in January
  after a long break hears of December and of nothing before it.
- The words are stored in the language of the device that raised the banner.
- The banner can be snoozed and rated like any other. A rating teaches no agent
  anything.
- Narrowing the year from there leaves the month, and with it the mark.
