# ADR 0236: A Document Stands Beside Its Task Where Both Fit

- Status: Proposed
- Date: 2026-12-29
- Concepts: [Task documents](../../knowledge/features/documents.md#beside-its-task-or-over-it),
  [Tasks](../../knowledge/features/tasks/overview.md)

## Context

On desktop a document covered the task it belongs to. A document is mostly read to
do something in the task: check off an item, record a note, compare it with
another document. Each of these meant closing it and opening it again, while a
wide window left half of the pane empty.

## Decision

1. **The document opens beside its task** where the task keeps 520 points and
   the document 440, both times the text scale. At 440 a line of a document still
   holds as many words as on a large phone. The divider between them can be dragged;
   its position lasts for the session.
2. **The list and the day column step aside** where that makes the two fit. No
   stored setting changes, so both are back when the document closes. This is what
   chat and a review already do ([ADR 0167](0167-task-documents-are-journal-entries-the-agent-writes-directly.md)).
3. **Asking for the list wins.** The document then covers the task, as it does in every
   pane too narrow for both, and stays open.
4. **Chat and a review still get the pane whole.** A third column would leave each of
   them too narrow.
5. **A panel closes with a × or Escape**, not with a back arrow: the task is on screen,
   so there is nothing to go back to. Over the task and on phones the arrow stays.

## Consequences

- On a 1440 point window an open document hides the task list. Changing the task means
  showing the list again, which leaves the document open.
- The details column and a document share one place; the document wins while it is open.
- Linked tasks still replace the task in the pane. They are places to go to, not
  something to read next to the task.
