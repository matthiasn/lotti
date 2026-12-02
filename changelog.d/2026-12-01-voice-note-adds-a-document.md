### Fixed
- **Asking for a document in a voice note now creates one, even on a task
  that already has documents.** Saying "add a document…" in a voice note,
  note or chat message could be read by the task's agent as already done by
  a document the task held, and nothing was created. The agent now treats a
  request to add, create or write a document as one for a new document, and
  acts on any request made after the task's documents were written. It is
  also told about the documents you deleted, to help it avoid recreating
  one.
