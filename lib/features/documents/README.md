# Documents

Lets a task hold Markdown documents, such as a client one-pager, a meeting
summary or a spec. *New document* starts a chat for it on the task: the user says
what they need, the agent asks back where the answer matters, and proposes the
text. The user picks which model writes it. The same chat is there for every
change after that, whether it is asked for there or on the document's page. A
second document written in that chat gets its own when it is first asked about. A change is
made at once and marked in the text; every earlier version is kept, and going back
is one tap. The user can also edit the text on its page, and copy it out. An event
holds a document too: its [report](../events/README.md), with a page of its own.

Still to come: a notification that a model wrote a version in the background.

## What it does

All of it sits behind the `enable_task_documents` flag (Settings → Advanced →
Config Flags, "Task documents"), which is on by default: an install that
seeded it off and never changed it is switched on once, and a value someone
set is kept (ADR 0190). Off, the section, the Add sheet row, the
companion's spec and the agent's document tools are all hidden;
documents already written stay stored and keep syncing.

- **Shows a Documents section on the task**, on every task that is set up: the
  documents the agent proposes, then the task's own, oldest first, each with its
  title, what it holds in a line, which model wrote it and when it last changed.
  "New document", on the section's top border and as "Write a document" in the Add
  sheet, opens a chat of its own for the new document. Without an agent on the task, or
  with the chat off, it opens an empty one to write in.
- **Shows a document on its own page**: title, who it is from, and the text. A tap
  on a line picks it; the field at the bottom asks for a change to that line or to
  the whole text. What a change did is marked where it happened, with *Undo*. A
  point the text leaves open stands out and can be decided from there. The menu
  has Copy text, Copy as Markdown, Versions, Read aloud and Delete. On desktop
  the page opens beside its task; the task list and the day column make room where
  they must, and a pane too narrow for both shows the document over the task. On a
  phone it is pushed.
- **Edits on the page itself**: the text stays where it is read, headings, lists and
  bold as they look. What is stored is the Markdown, untouched where the user did
  not type.
- **Lists its versions**, each with what it changed, who wrote it and what was asked
  for, and goes back to any of them.
- **Lays a version beside the one before it**, block by block, with what was
  added, removed and rewritten marked. It opens from the versions, on a window with the room.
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
(`ui/task_documents_section.dart`), what starts a document
(`ui/new_document.dart`, `ui/new_document_item.dart`), the document page
(`ui/task_document_page.dart`) with its lines, its field and its editing view
(`ui/widgets/document_lines_view.dart`, `document_ask_bar.dart`,
`document_edit_view.dart`), its versions (`ui/task_document_history.dart`), and the
editor sheet reports and month chapters use (`ui/task_document_editor.dart`).
The chat itself is the agents feature's; what documents show in it is
`ui/task_document_chat_slots.dart`.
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
implements the interfaces the agents feature defines for reading documents,
writing a version and showing one in the chat.

See [Task documents](../../../knowledge/features/documents.md) for how it
works at runtime.
