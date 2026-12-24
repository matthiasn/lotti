# ADR 0218: An Event Is Completed by Closing Its Report

- Status: Proposed
- Date: 2026-12-24
- Concepts: [Events](../../knowledge/features/events.md),
  [Daily OS UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md)

## Context

An event has a status the user picks, and a report the user closes
([ADR 0217](0217-an-event-has-one-closed-report.md)). Both say that the event is over
and dealt with. The Day page is to show which events are, and a second word beside the
status would have to be explained. "Completed" was picked by hand and meant little, and
the report was offered only after that.

## Decision

1. **Closing the report sets the event to completed.** It is the only way there:
   picking "Completed" without a closed report leads to the report instead.
2. **The report is offered once the event has started**, unless it was cancelled, missed
   or postponed.
3. **What is completed stays so.** Events completed before this have no report and keep
   their status, and so does one whose report is changed or deleted later.
4. **The Day page shows the status**, and no word of its own for the report: the events
   of the day, and today also those of the two days before that wait to be completed.

## Consequences

- An event nobody writes about stays planned or tentative. That changes nothing about
  the time it took, the people it was with or the time tunnel, which ask only whether it
  took place. It leaves the Day page after two days.
- Its stars show once it is completed, as before, and so only after its report is closed.
- The rule holds where the status is picked, not in the data. The closing and the status
  are two writes and sync as two; when the second fails, the user is told, and can pick
  "Completed", as the report is closed.
