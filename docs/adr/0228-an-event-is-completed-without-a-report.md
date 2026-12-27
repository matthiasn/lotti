# ADR 0228: An Event Is Completed Without a Report

- Status: Proposed
- Date: 2026-12-26
- Supersedes: point 1 of
  [ADR 0218](0218-an-event-is-completed-by-closing-its-report.md)
- Concepts: [Events](../../knowledge/features/events.md)

## Context

Since ADR 0218 an event became completed only when its report was closed. Picking
"Completed" led to the report instead. An event the user had nothing to say about could
not be completed at all, and stayed among the open ones.

## Decision

1. **Picking "Completed" completes the event**, with or without a report. Closing the
   report still completes it as well.
2. **A missing final report is mentioned once, afterwards.** The message offers to write
   one, can be closed and leaves by itself. It never changes the status.
3. **Events without a final report can be found** with a filter of their own on the
   events page, whatever their status.

The other points of ADR 0218 stand.

## Consequences

- "Completed" no longer says that there is a report. What needs to know asks the report
  (`TaskDocumentData.isClosed`).
- A report can be written and closed after the event was completed.
