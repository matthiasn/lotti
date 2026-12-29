# Documents

Lets a task hold markdown documents, such as a client one-pager, a meeting
summary or a coding prompt. A writing skill writes a new one from what the
task already holds: at once when the user asks for it from the task, and
after the user checks its proposal card when the task's agent, its chat or
the companion suggests it. The agent revises a document at once, with no
confirmation; every earlier version is kept, and going back is one action.
The user can also edit by hand, restore an older version, and copy the
markdown out. An event holds one too: its
[report](../events/README.md), with a page of its own.

The feature is being built in steps (ADR 0167). Today a user can write a
document by hand, read it, edit it, look back through its versions, restore
one, delete it and copy it out, and the task's agent writes and revises
documents when a voice note, a note or the task's chat asks it to. A new
document is written by the writing skill that fits — a coding prompt, a
meeting summary, a status report — on the model and from the sources the
user confirms: on the agent's or the chat's proposal card (ADR 0187,
ADR 0189, ADR 0190), or on the New document sheet the user opens from the
task, which writes it at once — or lets the user write it by hand. Coding and image prompts are such
documents; the entry AI menu no longer makes them (ADR 0190). The user edits
the skills in Settings → AI → Writing skills. A version
can be laid beside the one before it, and the document page opens the task's
chat beside the document. Still to come: a notification that the agent wrote
a version.

## What it does

All of it sits behind the `enable_task_documents` flag (Settings → Advanced →
Config Flags, "Task documents"), which is on by default: an install that
seeded it off and never changed it is switched on once, and a value someone
set is kept (ADR 0190). Off, the section, the Add sheet row, the
companion's coding prompt and the agent's document tools are all hidden;
documents already written stay stored and keep syncing.

- **Shows a Documents section on the task** while the task holds a
  document, oldest first: each one's title, what
  it holds — a line somebody wrote of it, else how its text begins, read on
  the device — when it was created, and apart from that which version it
  shows, when that was edited and that the agent wrote it, when it did. The
  rows have no controls. The Add sheet's
  "Write a document" row and the "New document" pill on the section's top
  border are the one way in: the New document sheet takes
  a title and a writing skill — general writing unless another is picked —
  with what it should cover, model, sources and, for a model that sees
  images, the task's images, whose Generate has the agent write it at once;
  "Write it yourself", the picker's last choice, takes the text and Save.
  The skill and model pickers slide in as the sheet's next pages.
  Tapping a document opens its page.
- **Shows a document on its own page**: one bar with Delete, Copy, History
  and Edit, then a header set as a task's is — its title, what it is in a
  line, which version is on show and who wrote it — and its text on a card,
  at the size of the task timeline's text. History lists the versions, each with what it changed, who wrote it
  and when, and opens one in the same sheet,
  with Restore pinned under it; a restore over a version the document
  showed can be undone from its toast. While the version on show is the
  agent's, the page shows the agent's own summary of it when it left one,
  and says the agent wrote it when it did not, with how much it changed. On desktop the page
  opens beside its task, so the task can be worked on while reading; the
  task list and the day column make room where they must, and a pane too
  narrow for both shows the document over the task, which comes back as it
  was on close. On a phone it is pushed.
- **Lays a version beside the one before it**, block by block, with what was
  added, removed and rewritten marked, and offers going back to the earlier
  one. It opens from the page for the agent's version, and from the history
  for any version written over another.
- **Keeps each document on its task.** A document is a `TaskDocumentEntry`
  linked from the task, in the task's category and with its private flag,
  so it syncs, filters and hides with the task.
- **Keeps every version.** The text lives in append-only
  `TaskDocumentVersionEntry` rows; the document only names the version it
  shows. A restore writes the old text as a new version instead of moving
  the document back.
- **Never overwrites a newer version.** A version is written over the
  version it was based on, and only while the document still shows that
  one. An edit or an agent version based on an older version comes back
  stale, with nothing changed — so the agent never replaces text the user
  changed after the agent read it.
- **Says what a hand-written version holds.** After an edit by hand, the
  thinking model of the task's profile reads the title and the new text and
  writes the line shown under the title — only where automatic inference
  is switched on for the task's category, since saving a document is not a
  request for a model call. The save does not wait for it, a task no
  profile drives sends nothing, and a failed call leaves the row saying who
  wrote the version and when.
- **Deletes a document with its versions**, so nothing is left that the app
  can no longer reach.

## What it owns, and what it delegates

It owns the document repository
(`repository/task_document_repository.dart`): creating, writing versions,
restoring, renaming and deleting — and the summarizer
(`service/task_document_summarizer.dart`) the repository hands each
hand-written version to. It owns the section
(`ui/task_documents_section.dart`), the editor for an existing document
(`ui/task_document_editor.dart`), the Add sheet row (`ui/new_document_item.dart`),
the New document sheet (`ui/new_document_sheet.dart`, on the writing
controls the proposal card shares), and the document page with
its history (`ui/task_document_page.dart`, `ui/task_document_history.dart`).
The tasks feature shows the page in its detail pane, beside the task where
`documentBesideTaskMinWidth` allows, and the app shell routes
`/tasks/:taskId/documents/:documentId` to it. The tasks feature places
the section in its page, and the app shell wires the row into the journal's
Add sheet through `JournalDetailSlots.taskCreateActions`.

It delegates storage and sync to the journal. The entities live in
`lib/classes/task_document_data.dart`, a document's versions are read by an
indexed query on `JournalDb`, and `updateJournalEntity` merges two
concurrent versions of a document with `mergeConcurrentTaskDocumentVersions`
instead of raising a conflict.

It implements the task agent's `TaskDocumentSource` port
(`service/task_document_agent_source.dart`), through which the agent lists
and reads a task's documents and writes a version of one; the agent's
tools, and the checks they make before writing, live in the agents feature.

It owns the side-by-side review of what a version changed
(`ui/widgets/document_review_view.dart`), a mode of the document page: the
versions side by side where the pane is wide enough and stacked where it is
not, with "Restore v…" restoring the earlier one through the repository
and "Ask for changes" opening the task's chat. Its block alignment is
in `logic/markdown_block_diff.dart` and its state in
`state/document_review_providers.dart`, which also tells the task split
and the app shell when a review is on screen, so the task list and the day
column step aside for it. The app shell routes
`/tasks/:taskId/documents/:documentId/review/:versionId` to it.

## Where it sits

`documents` ranks directly below `tasks` in
`tool/architecture/layer_guard.dart`: tasks shows its section, and it
implements the interface the agents feature defines for reading documents
and writing a version.

See [Task documents](../../../knowledge/features/documents.md) for how it
works at runtime.
