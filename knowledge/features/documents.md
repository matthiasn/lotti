---
type: Feature Module
title: Task documents
description: Markdown documents a task holds, written and revised by its agent when asked and edited by hand, every version kept — partly built.
resource: ../../lib/features/documents
tags: [documents, tasks, agents, markdown, versions, review]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-26T22:00:00Z }
stale_after: 2027-04-03
sources:
  - id: skill-sheet
    resource: ../../lib/features/documents/ui/new_document_sheet.dart
    title: The New document sheet, written by hand or at once with a skill
    last_modified: 2026-12-13
  - id: writing-controls
    resource: ../../lib/features/agents/ui/ai_summary_card/document_writing_controls.dart
    title: Skill, model, source and image controls shared by the card and the sheet
    last_modified: 2026-12-13
  - id: chat-action-review
    resource: ../../lib/features/agents/ui/query/query_action_review.dart
    title: A chat answer's proposal card, decided as its own item
    last_modified: 2026-12-13
  - id: tool-definitions
    resource: ../../lib/features/agents/tools/task_document_tool_definitions.dart
    title: read_document, write_document_version and propose_document
    last_modified: 2026-12-17
  - id: strategy-handlers
    resource: ../../lib/features/agents/workflow/task_agent_document_handlers.dart
    title: The strategy's document handlers
    last_modified: 2026-12-17
  - id: tool-registry
    resource: ../../lib/features/agents/tools/agent_tool_registry.dart
    title: repeatableDeferredTools — a wake may propose several documents
    last_modified: 2026-12-17
  - id: summarizer
    resource: ../../lib/features/documents/service/task_document_summarizer.dart
    title: TaskDocumentSummarizer — a hand-written version described afterwards
    last_modified: 2026-12-17
  - id: summary-call
    resource: ../../lib/features/ai/services/skill_inference_runner_text_runs.dart
    title: summarizeTaskDocument — the describing call
    last_modified: 2026-12-17
  - id: labels
    resource: ../../lib/features/documents/ui/task_document_labels.dart
    title: taskDocumentOneLiner — the line under a document's title
    last_modified: 2026-12-26
  - id: skill-library
    resource: ../../lib/features/ai/state/document_skill_library.dart
    title: DocumentSkillLibrary — the writing skills the agent chooses from
    last_modified: 2026-12-13
  - id: document-context
    resource: ../../lib/features/agents/workflow/task_document_context.dart
    title: The wake's Documents section and the read answer
    last_modified: 2026-12-01
  - id: source-port
    resource: ../../lib/features/agents/model/task_document_source.dart
    title: TaskDocumentSource — the port the documents feature implements
    last_modified: 2026-12-01
  - id: skill-generator
    resource: ../../lib/features/documents/service/task_document_skill_generator.dart
    title: TaskDocumentSkillGenerator — a proposed document's writing call
    last_modified: 2026-12-13
  - id: proposed-document-spec
    resource: ../../specs/tla/ProposedDocumentRecovery.tla
    title: ProposedDocumentRecovery — a paid draft across a crash and a second device
    last_modified: 2026-12-13
  - id: agent-source
    resource: ../../lib/features/documents/service/task_document_agent_source.dart
    title: TaskDocumentAgentSource
    last_modified: 2026-12-01
  - id: apply-handler
    resource: ../../lib/features/agents/workflow/task_document_tool_handler.dart
    title: applyDocumentVersion
    last_modified: 2026-11-27
  - id: page
    resource: ../../lib/features/documents/ui/task_document_page.dart
    title: TaskDocumentPage
    last_modified: 2026-12-29
  - id: review-view
    resource: ../../lib/features/documents/ui/widgets/document_review_view.dart
    title: DocumentReviewView — the side-by-side review and its gate
    last_modified: 2026-12-29
  - id: history
    resource: ../../lib/features/documents/ui/task_document_history.dart
    title: TaskDocumentHistory and TaskDocumentVersionActions
    last_modified: 2026-12-29
  - id: navigation
    resource: ../../lib/features/documents/ui/task_document_navigation.dart
    title: openTaskDocument
    last_modified: 2026-12-29
  - id: tasks-location
    resource: ../../lib/beamer/locations/tasks_location.dart
    title: The document route and the review route
    last_modified: 2026-11-27
  - id: section
    resource: ../../lib/features/documents/ui/task_documents_section.dart
    title: TaskDocumentsSection and TaskDocumentRow
    last_modified: 2026-12-29
  - id: editor
    resource: ../../lib/features/documents/ui/task_document_editor.dart
    title: TaskDocumentEditor, which edits an existing document
    last_modified: 2026-12-13
  - id: add-row
    resource: ../../lib/features/documents/ui/new_document_item.dart
    title: NewDocumentItem and newDocumentAction
    last_modified: 2026-11-22
  - id: providers
    resource: ../../lib/features/documents/state/task_document_providers.dart
    title: taskDocumentsProvider and the summarizer's wiring
    last_modified: 2026-12-17
  - id: repository
    resource: ../../lib/features/documents/repository/task_document_repository.dart
    title: TaskDocumentRepository
    last_modified: 2026-12-17
  - id: version-query
    resource: ../../lib/database/database_task_document_queries.dart
    title: getTaskDocumentVersions and getDeletedTaskDocuments
    last_modified: 2026-12-01
  - id: document-data
    resource: ../../lib/classes/task_document_data.dart
    title: TaskDocumentData, TaskDocumentDescription, TaskDocumentVersionRef, TaskDocumentVersionData
    last_modified: 2026-12-17
  - id: document-merge
    resource: ../../lib/classes/task_document_merge.dart
    title: mergeConcurrentTaskDocumentVersions
    last_modified: 2026-11-30
  - id: lean-concurrent-merge
    resource: ../../specs/lean/LottiMerge/ConcurrentMerge.lean
    title: Lean proof that the concurrent-version merges converge in any arrival order
    last_modified: 2026-11-30
  - id: conversions
    resource: ../../lib/database/conversions.dart
    title: Journal row type and subtype for both variants
    last_modified: 2026-11-22
  - id: adr-0189
    resource: ../../docs/adr/0189-every-new-document-goes-through-its-review-card.md
    title: "ADR 0189: Every New Document Goes Through Its Review Card"
    last_modified: 2026-12-13
  - id: adr-0167
    resource: ../../docs/adr/0167-task-documents-are-journal-entries-the-agent-writes-directly.md
    title: "ADR 0167: Task Documents Are Journal Entries the Agent Writes Directly, With Version History"
    last_modified: 2026-11-27
  - id: agent-entities
    resource: ../../lib/classes/agents/agent_domain_entity.dart
    title: Soul document, version and head — the versioning model reused here
    last_modified: 2026-10-31
  - id: change-set
    resource: ../../lib/classes/agents/change_set.dart
    title: ChangeItem — what a version written from task chat is applied from
    last_modified: 2026-11-05
  - id: journal-entities
    resource: ../../lib/classes/journal_entities.dart
    title: JournalEntity union the two variants join
    last_modified: 2026-10-11
  - id: entity-merge
    resource: ../../lib/database/database_entity_ops.dart
    title: Concurrent-version merge, with the pull request pair as precedent
    last_modified: 2026-10-11
  - id: confirmation
    resource: ../../lib/features/agents/service/change_set_confirmation_service.dart
    title: ChangeSetConfirmationService
    last_modified: 2026-11-14
  - id: chat-actions
    resource: ../../lib/features/agents/query/query_chat_action_service.dart
    title: QueryChatActionService.writeDocuments
    last_modified: 2026-11-27
  - id: review-state
    resource: ../../lib/features/documents/state/document_review_providers.dart
    title: The review's snapshot and what is live around it
    last_modified: 2026-11-27
  - id: dispatcher
    resource: ../../lib/features/agents/workflow/task_tool_dispatcher.dart
    title: TaskToolDispatcher
    last_modified: 2026-11-03
  - id: port-precedent
    resource: ../../lib/features/agents/model/pull_request_link_source.dart
    title: PullRequestLinkSource — the interface pattern for a feature above agents
    last_modified: 2026-11-01
  - id: query-companion
    resource: ../../lib/features/agents/ui/query/query_companion.dart
    title: QueryCompanion — docked chat and its width budget
    last_modified: 2026-10-14
  - id: tasks-root
    resource: ../../lib/features/tasks/ui/pages/tasks_root_page.dart
    title: A document beside its task, and the list stepping aside for it, chat or a review
    last_modified: 2026-12-29
  - id: shell-layout
    resource: ../../lib/beamer/beamer_app_layout_part.dart
    title: Day column offstage for a document beside its task, chat or a review
    last_modified: 2026-12-29
---

# Task documents

**Behind a flag.** The `enable_task_documents` configuration flag defaults to
true; the Advanced Settings flag page exposes it as "Task documents". An
install that seeded it `false` and never changed it is switched on once at
start, while a value some device set — one its version row stamps — is kept
(`_turnOnUnlessChosen` in [config flags](../../lib/database/journal_db/config_flags.dart),
[ADR 0190](../../docs/adr/0190-documents-replace-the-prompt-menu.md)).
`taskDocumentsEnabledProvider` reads it, false while it loads. Off, a task
shows no Documents section and no "Write a document" row, the companion offers no spec, and the composition
root wires no `TaskDocumentSource`, so neither a task agent wake nor the
task's chat is offered a document tool. Nothing stored is touched: documents
written while it was on stay in the journal, keep syncing and merging, and
show again when it is switched back on.

> **Partly built.** This concept describes the design agreed in
> [ADR 0167](../../docs/adr/0167-task-documents-are-journal-entries-the-agent-writes-directly.md).
> What runs today: the two journal variants, their merge, the repository,
> the user's side of the UI — the Documents section, the Add sheet row, the
> editor, and the document page with history, restore and delete — and the
> agent's side: the task agent lists the task's documents, reads one on
> request, revises one when asked, from a wake and from task chat, and
> proposes a new one on a review card, as the chat does; the user writes one
> by hand or with a skill from the task's New document sheet
> ([How a version is made](#how-a-version-is-made),
> [Writing an agent version](#writing-an-agent-version)). The document page
> hosts the task's chat, says when the version it shows is the agent's, and
> lays a version beside the one before it
> ([Side-by-side review](#side-by-side-review)). Still to build: a
> notification that the agent wrote a version. The page moves to `stable`
> when that lands.

A task can hold several markdown documents, such as a client one-pager, a
meeting summary or a follow-up email. The task agent writes and revises them
from what the task already holds, and only when asked. Its version becomes
the document's text at once, with no confirmation: every earlier version is
kept, and going back is one action. The user can also edit by hand, and
copies the markdown out.

A month holds a document too, its
[chapter](time_tunnel.md#the-chapter-of-a-month), and so does an event, its [report](events.md#the-report). It is the
same entity behind the same repository; what is said below of a task's agent,
its chat and the writing skills does not reach it.

## Entities

Both are `JournalEntity` variants
([`journal_entities.dart`](../../lib/classes/journal_entities.dart)) with
payloads in [`task_document_data.dart`](../../lib/classes/task_document_data.dart),
modelled on the soul document's version and head in
[`agent_domain_entity.dart`](../../lib/classes/agents/agent_domain_entity.dart).

![Entities](diagrams/documents-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["D"]}
  T[Task] -- EntryLink --> D["TaskDocument<br/>title, currentVersionId"]
  D -. current .-> V3["TaskDocumentVersion v3"]
  V1["TaskDocumentVersion v1"] --> D
  V2["TaskDocumentVersion v2"] --> D
  V3 --> D
```

</details>

- **`TaskDocumentEntry`** is the only mutable row: its `title` and
  `current`, a `TaskDocumentVersionRef` naming the version it shows (null
  until the first one). The ref repeats the version's `number` and
  `createdAt` so the merge never has to read version rows. The document is
  linked to exactly one task or event. A report's `closings` name each version
  the user confirmed, under what title, and when; it is closed (`isClosed`) while it shows one of
  them ([ADR 0217](../../docs/adr/0217-an-event-has-one-closed-report.md)). Its `description`, a
  `TaskDocumentDescription`, holds the one-liner and summary of a version
  the user wrote by hand, with that version's id: it is said after the
  version is stored, and a version row never changes
  ([Describing a hand-written version](#describing-a-hand-written-version)).
- **`TaskDocumentVersionEntry`** is written once and never changed:
  `documentId`, `number`, `markdown`, `author` (`user` or `agent`; an author
  a newer build added reads as `user`), and provenance: `baseVersionId`,
  `changeSummary`, `changeEffectKey` (the change item's effect key) for an
  agent version written from task chat, `restoredFromVersionId` for a
  restore. A version a writing skill drafted also carries the skill's
  `skillId`, its `summary` of the whole text, a `oneLiner`, the
  `skillRevision` (a digest of the skill's instructions as they were) and
  the `sources` the call read besides the task (`DocumentSource` names). A
  version written over it keeps the `skillId` and drops the rest
  (ADR 0185, ADR 0188); a restore repeats the older text, so it also
  repeats that version's `summary` and `oneLiner`. One that gave the document
  another `title` carries it. A report's version also carries its `passages`,
  the sentences the agent wrote and the entries each rests on, and the
  `sourceIds` of every entry the agent read for it.
- **A document's versions are an indexed lookup.**
  [`toDbEntity`](../../lib/database/conversions.dart) writes a version's
  `documentId` into the `subtype` column (the goal snapshot precedent), and
  types the rows `TaskDocument` and `TaskDocumentVersion`.
- **Writing a version notifies its document.** A version's `affectedIds`
  include its `documentId` as well as `taskDocumentNotification`, so a
  watcher of the document refreshes when a version lands.
- **Search finds a document by its title.** Versions contribute nothing to
  the index, so search never lists every revision.
- Neither entity is meant for the journal list: the entry-type filter does
  not offer them, and the journal card renders them only so its switch stays
  exhaustive. A document is kept out of the task's history list by
  `JournalEntity.hasOwnTaskSection`, the check the history shares with
  tasks and pull requests. A version is never linked from the task, so the
  history never sees one.

## The repository

[`TaskDocumentRepository`](../../lib/features/documents/repository/task_document_repository.dart)
is the only writer. A write in it is the user's own or the agent's, each
recorded as such.

- **`create`** stores a document with no version yet, linked from its task
  (`createDbEntity` with `linkedId`), in the task's category and with its
  private flag. **`forTask`** lists a task's live documents oldest first, so
  a new one joins the end and none moves.
- **`writeVersion`** is the compare-and-set. It refuses a write whose
  `baseVersionId` is not the version the document shows, before anything is
  stored, so nothing syncs. Otherwise it stores the version row (number one
  past the base, the document's category and private flag), then points the
  document at it through `writeOnStored`, which rebuilds on every version
  stored meanwhile and checks the base again each time. If the document
  moved on in that window, the write comes back `stale` and the version row
  stays, unshown, in history: a peer applying the same chat write may hold
  the same derived row and show it, and a deletion would win over its copy
  too ([Merging across devices](#merging-across-devices)). A document that
  already shows this very version is `written`. If the document was deleted,
  the row is deleted with it and the result is `missing`.
- **`restore`** writes an older version's text as the next version, by the
  user, with `restoredFromVersionId` and what was said of the older text:
  by the version itself, else by the document's `description` while it
  still names that version.
- **`onHandWritten`** is told of every version the user wrote that the
  document now shows and that carries no one-liner — an edit, a first
  text, a restore of a version that had none. An empty text, the agent's
  version and a write refused as stale are not announced.
- **`describe`** records a version's one-liner and summary on the document
  row, through `writeOnStored`, only while the document still shows that
  version. **`taskIdOf`** names the live task that links to a document.
- **`createReport`** gives an event its one report, and **`createChapter`** a month its
  one chapter. The id comes from the event's or the month's,
  so two devices that write it make the same one; after a deletion the next id in
  the row is taken, on every device alike.
- **`close`** adds a closing for the version the report shows. It is
  refused as `stale` when the report shows another one by now, and changes nothing
  on one that is closed. The agent's `writeVersion` on a report that was ever closed
  is `stale`, unless it names the report's `closing` (`overClosing`), as the user's
  own request to add something does: that of the version it shows, or else the last.
- **`rename`** is built on the stored row, so a version written meanwhile
  is kept. On a report that was closed it writes a version with the new title instead,
  as its history has to hold every change.
- **`delete`** deletes the document and every version of it, like the pull
  request feature deletes an entry's summaries: nothing reaches a version
  once its document is gone.
- **`versions`** reads
  [`getTaskDocumentVersions`](../../lib/database/database_task_document_queries.dart),
  newest first in the merge's own order.

![The repository](diagrams/documents-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["B"]}
  W[writeVersion with baseVersionId] --> B{Document shows the base?}
  B -->|no| S1[stale, nothing stored]
  B -->|yes| R[Store version row]
  R --> P[Point document at it, rebuilt on every stored version]
  P --> C{Base, or this version, still shown?}
  C -->|yes| OK[written]
  C -->|moved on| S2[stale, row kept unshown]
  C -->|document gone| D[Delete the version row]
  D --> M[missing]
```

</details>

## How a version is made

![How a version is made](diagrams/documents-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["WRITE"]}
  VN[Voice note or note asks for a document] --> W[Task agent wake]
  CH[Change request in task chat] --> P[QueryTaskActionPlanner]
  W --> RD["read_document, for a document that has text"]
  RD --> TOOL["write_document_version: a revision only"]
  W --> PROP["propose_document: a new document, on its review card"]
  PROP --> GEN["Generate: the chosen writing skill writes the text"]
  GEN --> X
  P --> ITEM["write_document_version: a revision, applied when the answer is saved"]
  P --> CPROP["propose_document: its review card in the chat answer"]
  CPROP --> GEN
  SHEET["New document sheet with a skill, started by the user"] --> GEN
  TOOL --> X[TaskToolDispatcher]
  ITEM --> X
  X --> PORT[Interface defined by agents, implemented by documents]
  PORT --> WRITE[Store the version, then point the document at it]
  HAND[Hand edit or restore by the user] --> WRITE
```

</details>

- **The agent writes only when asked.** A voice note, text entry or chat
  message has to ask for a document or name one. In chat, the router's
  `actionRequest` counts writing or revising a task document as a change
  request, and the planner works from the documents' text and the task's own
  notes and recordings. It may ask what is open before it proposes one, and
  **Discuss** on a proposal's card opens the chat about it
  ([Talking a document through](agents/query-chat.md#talking-a-document-through)).
  What is said in the chat is in the log a document is written from. New material on the task
  does not revise documents by itself. The system prompt's `## Documents`
  rules and the tool description carry this; nothing in code can tell a
  request from other text, and no confirmation stands behind it any more
  (ADR 0167, decision 6). What bounds a misjudged wake is below.
- **A request to add a document asks for a new one.** "Add", "create",
  "write" or "make a document" is proposed with `propose_document` even
  when the task already holds documents; a listed document answers it only when the
  user names it or asks to change it. The directory says when each
  document's version was written, so a request made after every listed
  document is read as still open and acted on in that wake, whatever else
  changed. Without that, a task holding an earlier document read a new
  request as already answered. The documents the user deleted are listed
  after the live ones, by title, with when each was last written and when
  it was deleted (`TaskDocumentSource.deletedDocumentsOf`,
  `JournalDb.getDeletedTaskDocuments`, through the same visible, live links
  and private filter as the live ones): a request one of them answered is
  closed, and the prompt tells the agent not to write it again. That is
  guidance, not a check — a proposal is not refused for matching a
  deleted document, and a deleted list that cannot be read is left empty
  for that wake. They carry no id, so the tools cannot reach them. Both
  system-prompt scaffolds, the full one and the compact one, carry these
  document rules (`TaskAgentPromptBuilder.taskAgentScaffoldDocuments`).
- **What the agent reads.** Every wake gets a directory of the task's
  documents (id, quoted title, version, and when that version was written),
  then the documents the user deleted.
  Full text comes only
  through the local read tool `read_document(id)`. This is a deliberate
  exception to the task agent omitting its prior report's prose (see
  [Task agents](agents/task-agents.md)), and the ADR gives the reason.
- **The write** carries `documentId`, the full `markdown` and a
  `changeSummary`, and is written over `baseVersionId`, which is never taken
  from the model. It becomes the document's current version at once. In a
  wake it only revises: a call without a listed `documentId` is refused and
  pointed at `propose_document` (ADR 0189), and on a task with no document
  the tool is not offered. Task chat's write takes a required `documentId`
  too: a new document there is a `propose_document`, whose card renders in
  the chat answer and is written only by that card's Generate, through
  `QueryChatActionService.resolveItem` with the skill, model and sources
  chosen on it and the task's profile the card showed; a set-level Accept
  never starts the call, and a Generate the app died in comes back as the
  card (ADR 0190, [task chat](agents/query-chat.md)).
- **What stands in for the confirmation**, checked before anything is
  written ([`task_agent_document_handlers.dart`](../../lib/features/agents/workflow/task_agent_document_handlers.dart)):
  - **Read before revising.** In a wake, a document that has text must have
    been read with `read_document` in that wake; the version is written over
    the version that read returned. In chat, a document may be revised only
    when its text was supplied to the model, over the version supplied.
  - **Never over newer text.** The repository's compare-and-set refuses a
    version whose base the document no longer shows — the user edited
    meanwhile. Nothing is written; a wake's agent is told to read again, and
    must, before another try.
  - **One version per document in a wake.** A repeat is refused.
- **Where it shows that the agent wrote.** The version is the agent's
  (`author: agent`), and the task's document row, the document page and the
  history say so ([Where it shows](#where-it-shows)).
- **Every new document the agent asks for is proposed** (ADR 0189,
  superseding the direct writes of ADR 0185 and ADR 0186). The wake's
  Documents section lists the library's skills — id, name, when to use it —
  and the agent calls `propose_document` with the skill that fits, the
  general writing skill when no other does, a title and the request, never
  the text. A request for several documents — three specs, say — is
  one `propose_document` per document, in one wake: the tool is in
  `AgentToolRegistry.repeatableDeferredTools`, the prompt and the tool's
  answer both say so, and a second proposal under a title already proposed
  in the wake is dropped. Each becomes its own card. Before this the tool was
  single-use: the agent proposed the first document, was refused the rest and
  told the user it could not do what was asked. Task chat's planner records
  each as its own item too. A revision is an ordinary `write_document_version`, and
  `read_document` returns the skill's instructions, the user's own if they
  changed them, after the text.
- **A document the agent proposes is generated on its card** (ADR 0187).
  The card opens with the agent's skill, the skill's own model or else the
  task profile's high-end thinking model, and every source on, so a clear
  choice is one tap; the user can change any of them and presses Generate;
  the sources left on there are the only ones the call reads (ADR 0188).
  Under the model, for a model whose thinking Lotti sets
  (`thinkingLevelsFor`: Mistral, DeepSeek V4.1 Flash on Melious, Gemini 3), a
  switch or a level picker (`ProfileThinkingLevelField`, `inCard`) shows how
  hard it thinks, with a line on what a higher level costs. It reads
  "· default" until the user picks a level — the profile's level for its
  high-end slot where that slot's model writes, else the model row's saved
  one — and the picker's sheet marks the same row. A level picked there goes
  out as the `thinkingMode` choice, is dropped if the model does not take
  it, and reaches the runner as the per-call override of
  `_thinkingModeForTarget`; choosing another skill or model drops the pick,
  and none is sent for a model whose thinking Lotti does not set. The level in force, the model row's included, is recorded with the other choices, so a saved draft keeps the level it was written with. The card
  owns the field's spacing (a step4 gap above, like its other fields) and
  eases it in and out (`AnimatedSize`) so what follows does not jump. The New
  document sheet has the same field.
  The task itself is always read, so it is said under Sources, not offered
  as a chip. For a model that takes images, the task's linked images
  (`taskDocumentImagesProvider`) follow as thumbnails, none picked, at most
  `kMaxReferenceImages`; the picked ids go out as the `imageIds` choice
  and the runner shows them to the model through `generateWithImages`; an
  image whose file is missing or unreadable is logged and left out, and with
  none left the call is text-only. A text-only model hides them and sends
  none. Each thumbnail is a focusable button: Tab reaches it, Enter or Space
  picks it. The card's type is the
  design system's small set: Subtitle 2 for its title and field labels,
  Body Small for the request and chips, Caption for helper lines; the card
  carries no cost line, the New document sheet does. The paid text is saved on the
  device before it is stored, a restart stores a saved draft and never pays
  again on its own, and a first draft written while another device's first
  draft of the same document is already there joins its history
  ([`keepFirstDraftInHistory`](../../lib/features/documents/repository/task_document_repository.dart))
  without changing what the document shows. The generation runs in
  [`TaskDocumentSkillGenerator`](../../lib/features/documents/service/task_document_skill_generator.dart).
- **The writing-skill library**
  ([`DocumentSkillLibrary`](../../lib/features/ai/state/document_skill_library.dart))
  is the defaults in code
  ([`documentSkillDefaults`](../../lib/features/ai/skills/document_skills.dart))
  with each replaced by the user's customization where one is stored, then
  the user's own skills. Customizations and own skills are `AiConfigSkill`
  rows that sync with the AI settings, told apart by their ids; a version
  records the default's id. Settings → AI → Writing skills edits them
  ([`DocumentSkillEditPage`](../../lib/features/ai/ui/settings/document_skills/document_skill_edit_page.dart)).
  The runner appends the output format (one-liner, summary, document) to
  every skill ([`documentSkillOutputFormat`](../../lib/features/ai/skills/document_skills.dart)).
  The one-liner is asked for in one or two sentences on what the document
  holds, never its title again, since it is read under the title.
- **Hand edits** are the user's own writes, through the same repository.
  What the new text is, is then said for them
  ([Describing a hand-written version](#describing-a-hand-written-version)).

## Writing an agent version

`agents` ranks below `documents`, so the task agent depends on a port,
[`TaskDocumentSource`](../../lib/features/agents/model/task_document_source.dart),
the pattern
[`PullRequestLinkSource`](../../lib/features/agents/model/pull_request_link_source.dart)
set. The documents feature implements it in
[`TaskDocumentAgentSource`](../../lib/features/documents/service/task_document_agent_source.dart),
over the repository, and `app_bootstrap.dart` wires it into
`taskDocumentSourceProvider`. Unwired, the provider is null, the tools are
not offered, and the dispatcher answers that the tool is not configured.

Both ways in end at `TaskToolDispatcher`, which hands the arguments to
[`applyDocumentVersion`](../../lib/features/agents/workflow/task_document_tool_handler.dart):

- **From a wake**, the strategy validates the call and runs it through the
  tool executor, which enforces the category policy and records the call
  and its result. The wake's dispatcher is given the port for this. There is
  no change item and no effect: the ids of what it writes are derived from
  a key unique to the call.
- **From task chat**, the planner records the version as a `ChangeItem` of
  the answer, like every change it plans. Once the answer is saved,
  `QueryChatController` calls
  [`QueryChatActionService.writeDocuments`](../../lib/features/agents/query/query_chat_action_service.dart),
  which applies the document items — and only those — through
  `ChangeSetConfirmationService`, re-checking the chat's scope and the
  item against fresh context as any chat approval is. The other items of
  the answer still wait for the user. A version that could not be written
  stays pending on its row in the chat, where it is applied like any other
  change; a failure never fails the answer.
- **Once, however often it applies** (ADR 0075). A chat item may be applied
  on two devices before they sync, so the document and the version take ids
  derived from its effect (`entityInput('task-document')`,
  `entityInput('task-document-version')`). `create` and `writeVersion`
  given a `uuidV5Input` first look for the entity that id names. A version
  already there that the document shows, or that a later version was written
  over, is the effect having happened and comes back `written` with nothing
  written. One there unshown is an attempt that stopped short — or that found
  the document moved on — and the compare-and-set runs again with that row,
  over the base it was drafted on rather than the one the retry passes: a
  new document's retry passes what the document shows now. Still over that
  base, the document is pointed at it; moved on, `stale`. A
  version there deleted went with its document, and comes back `stale`. A
  new document deleted since is not brought back.
- **Over its base.** The version is written with the repository's
  compare-and-set, as the agent's (`author: agent`), with its
  `changeSummary` and, from chat, the effect key as `changeEffectKey`. A
  `newTitle` item, which only a change set stored by an older build still
  carries, creates its document first and is written over what it shows.
- **Refused for good, or for now.** A stale base, a deleted document or one
  not on the task is `TaskDocumentApplyRefused(permanent: true)`, which the
  dispatcher returns `nonRetryable`: a wake's agent is told why, and a chat
  item is withdrawn. A failed write is not permanent: a chat item stays
  pending, to apply again.

## Merging across devices

Versions never conflict because they are never edited. Two concurrent
versions of a `TaskDocumentEntry` (say a rename on the phone and an agent's
version on the desktop) are merged in
[`database_entity_ops.dart`](../../lib/database/database_entity_ops.dart)
without a user-facing conflict, like the pull request pair already is, by
[`mergeConcurrentTaskDocumentVersions`](../../lib/classes/task_document_merge.dart):

- **`current`** goes to the newer ref by `compareTaskDocumentVersionRefs`:
  number, then `createdAt`, then id. Two devices writing over the same
  version both produce the same number, and the id still picks one on every
  device. The other version keeps its row and stays in history.
- **The title and the rest of the row** come from the later edit by
  `meta.updatedAt`, ties broken by `concurrentContentKey`: the row's JSON
  without the clock, the deletion, `current`, the `description` and the `closings`. Never by the clock: the
  merged row carries the joined clock, so a clock tie-break compared a key
  neither version had, and three devices receiving the same versions in
  different orders kept different titles under one clock.
- **The `description`** is kept for the version the merged row shows, from
  whichever side holds it — of two, the greater by its JSON — and dropped
  when it names another version. `describe` does not move `updatedAt`, so a
  rename made on one device while another was describing its edit keeps
  both the new title and the line.
- **Every closing of either side stays**, in the order of their times, whatever
  version the merged row shows. Of two for one version the earlier one does.
- **A deletion on either side survives**, at the earlier time. Against a
  purge's tombstone the deletion wins under the joined clock, as for pull
  requests.
- **The clock** is the join of both.

Every field is a maximum, a minimum or a join, so any order of arguments
or arrivals gives the same row. `specs/lean/LottiMerge/ConcurrentMerge.lean`
proves that for every list of versions (`converges`) and shows the
counterexample to the clock tie-break; property tests check the Dart for two
and three versions.

One chat write applied on two devices before either synced writes the same
version row twice: both derive its id from the effect. Those two
copies merge without a conflict too, by
[`mergeConcurrentTaskDocumentVersionRows`](../../lib/classes/task_document_merge.dart):
their text is the same by construction, so the later write is kept (ties
broken by content, as above), under the joined clock — except that a deleted
copy wins over a live one. Deleted first, then later, is one total order, so
devices keep the same copy whichever copies the joined clock already dropped
as dominated. It used to be the other way round: a live copy won over one its
device took back because the document had moved on. Under a joined clock the
merge cannot tell which copies a deletion covers, so three copies and one
deletion left devices with different copies, or different liveness, for good
([#5255](https://github.com/matthiasn/lotti/issues/5255)). That is why
`writeVersion` no longer takes a copy back. The only deletion of a version row
is now its document's own, which every copy should follow. The cost is an
orphan, a version the document never showed, left in its history, which ADR
0167 accepts. An older build still takes its copy back, and against a newer
device's shown copy that deletion now wins.

A device on an older build skips both variants as undeserializable.

## Where it shows

- **Task section.**
  [`TaskDocumentsSection`](../../lib/features/documents/ui/task_documents_section.dart)
  is the last band of
  [`task_form.dart`](../../lib/features/tasks/ui/task_form.dart), after
  linked tasks and pull requests. It shows only while the task holds a
  document (`taskDocumentsProvider`, the task's live linked entries, oldest
  first), so it never stands empty and needs no opt-in flag. The order is by
  `meta.createdAt`, ties by id, and never by an edit; every row says when its
  document was created. The card has no title, as "New document" on its border
  names it, and no word on the order.
  Each row shows, in this order and none of it conditional on the others:
  - the title;
  - **what the text is**: its one-liner (`taskDocumentOneLiner` reads the
    version's own, else the document's `description` when it names that
    version; one that only gives the title back, ignoring case and
    punctuation, is no one-liner), else the summary written of it
    (`taskDocumentWrittenSummary`), both in `aiCard.accent` as AI-written
    one-liners read everywhere. Where nobody wrote either, it is how the text
    begins, in the row's grey
    ([`documentExcerpt`](../../lib/features/documents/logic/document_excerpt.dart):
    the first words without their markdown, worked out on the device from the
    text alone, with no model call and nothing stored). A document without
    words says "No text yet", and one whose version has not synced yet says
    that the text is not on this device;
  - **"Created"** with the date and time in the device's own convention,
    never cut, then what happened since: `v3 · Edited 2 h ago` from the second
    version on, and who wrote it where that was the agent, which is where the
    task itself shows that the agent wrote without asking. The row's icon is
    then the agent's spark in `aiCard.accent` rather than the page a
    hand-written version shows.

  The section card itself stays neutral: it lists the
  user's documents beside the agent's. The row reads the
  version with `.value`, so its lines stay while the next version
  loads. Tapping it opens the document page, where everything that can be done
  with the document is: a row has no controls of its own.
  "New document" is the one way in and opens the New document sheet. The card is
  a [`DsEdgeActionCard`](../../lib/features/design_system/components/cards/ds_edge_action_card.dart),
  as the linked tasks are: the action is a
  [`DsEdgePill`](../../lib/features/design_system/components/chips/ds_edge_pill.dart)
  on the card's top border, the shape and place of *Update* on an
  [agent card](agents/ui-surfaces.md#the-shared-card), in the section card's
  own colours. The room its upper half needs belongs to the section, or taps
  there would be lost. Above `TextScales.large` it moves inside the card.
  The first row starts at the card's top edge (`childClearsPill`): its own
  padding is as tall as the pill's lower half, so its hover fill meets the
  border and its title still clears the pill. The first and last row round
  their focus border to the card's corners (`DesignSystemGroupedListCorners`).
- **Add sheet.** `NewDocumentItem`, wired into
  `JournalDetailSlots.taskCreateActions` ahead of pull request tracking, is
  offered on every task while task documents are switched on; it closes the
  sheet and opens the New document sheet.
- **New document sheet.**
  [`NewDocumentSheet`](../../lib/features/documents/ui/new_document_sheet.dart)
  takes a title and a writing skill: General Writing
  (`documentSkillGeneralId`) unless the user picks another, so leaving the
  skill alone still has the agent write; "Write it yourself" is the
  picker's last row. The skill and model pickers are the sheet's next
  pages (`SheetPages`), not sheets on top; since Wolt builds only the page
  that shows, what the user typed and chose lives in a `NewDocumentDraft`
  that lasts as long as the sheet. Written by hand, it takes the text and Save creates the document (a
  version only when there is text), publishes `TaskFocusTarget.documents`
  so the page scrolls to the band, and a retry after a failed text write
  never creates it twice. A version that lands on the new document first
  makes the Save `stale`: the text stays, the sheet says so, and the next
  Save is written over that version, as the editor does. With a skill, it
  takes what the document should cover and the proposal card's own writing controls
  ([`DocumentWritingControls`](../../lib/features/agents/ui/ai_summary_card/document_writing_controls.dart):
  skill, model, sources, images). Generate needs a title, a request, a skill and a
  model, and writes at once through `applyProposedDocument`, the card's
  handler, with one effect key per sheet: a failure keeps the sheet open and
  a retry stores the saved draft without paying again — with the request,
  skill, model and sources then locked, as the card locks them, since that
  text is what is stored. A sheet closed while it writes lets the write
  finish but neither closes nor scrolls anything. It needs no task
  agent: the user asked, so there is nothing to review (ADR 0190).
- **Editor.**
  [`TaskDocumentEditor`](../../lib/features/documents/ui/task_document_editor.dart),
  a modal with the title and a plain markdown text box. It opens on the
  current version, read again rather than taken from the row. Save writes
  only what changed: a new title alone renames, new text is `writeVersion` over
  the version it opened on, by the user. A `stale` result keeps the modal
  open with the typed text and says the document changed meanwhile; the
  form then takes the version that landed as its base, so saving again is
  the user's choice to keep their text, written over that version, which
  stays in the history. It edits only an existing document: a new one is
  made on the New document sheet.
- **Document page.**
  [`TaskDocumentPage`](../../lib/features/documents/ui/task_document_page.dart):
  one bar — the way back on the pane's leading edge, and on the trailing
  edge of the reading measure, so on a wide pane they stay over the text:
  Delete, Copy and History, three quiet labelled buttons (Delete first;
  its confirmation carries the warning), then Edit, the bar's one accent
  and its last control, as far from Delete as the bar allows. On a pane
  narrower than `kPageHeaderFoldWidth` at the text size in use — the bar's
  own measured width, never the window's, since the desktop pane is
  narrower than its window — the three are icons with their names as
  tooltips, Delete set a little apart, and the bar stays one row. The
  actions keep to the lane beside the way back: where even the icon row
  is too wide for it — a long label at a large text size in a very narrow
  pane — it is scaled to fit rather than reaching over the back arrow or
  past the pane's edge. A first load and a deleted document
  keep the way back alone. Beside its task the page is a panel with nothing
  behind it, so the way back gives its place to a × after Edit, on the
  pane's trailing edge. A review has its one labelled way out there
  instead ("Close review", on the trailing edge of the review's wider
  column). Under the bar, the header is set as a task's is: the title
  (`detailPageTitleStyle`), the version's one-liner where a skill left one, in
  full, `bodySmall` in `aiCard.accent`, then the version on show
  ([`TaskDocumentVersionLine`](../../lib/features/documents/ui/widgets/task_document_version_line.dart):
  an outlined tag, "v2", then who wrote it and when, "Written by Mistral Large
  4 · 2 h ago", led by what a default writing skill made it: "Spec · Written
  by Mistral Large 4" — the one way a version is named on the page, in History
  and in the review, and on the task's row), in `caption`. The model is
  `taskDocumentModelProvider`'s: the id the version carries
  (`TaskDocumentVersionData.modelId`, stored on a revision the agent wrote in
  its wake or a chat), else the one on the usage record of the writing call
  that produced it, which also covers documents written before the id was
  stored and is read again when a record syncs in; shown by its name in the AI
  settings, or by the id once it is gone from them. "Written by the agent"
  stands where neither names one. A user's version never names a model. The text stands under it on a
  `DesignSystemSectionCard`, as an entry in the task's timeline does, rendered
  by `AgentMarkdownView` in that view's default style: the timeline's own
  `bodySmall` with its headings above it. An opened version in History is set
  the same, and the review's blocks at the same size.
  Header and card share `kProseMeasureWidth`. A leading `# heading` that only
  repeats the title is not shown a second time (`withoutRepeatedTitle` in
  [`markdown_title.dart`](../../lib/widgets/markdown/markdown_title.dart));
  the page and the version view both do this, and Copy
  still copies the markdown whole. It reads
  `taskDocumentCurrentVersionProvider`, which re-reads only when the
  document moves to another version (a rename reads nothing) and keeps the
  version on show while the next loads, so the text is replaced in place.
  While the version on show is the agent's over an earlier one — a first
  version changes nothing, and has no card — one card in the agent cards' fill
  (`dsCardSurface`) and a violet outline, between the version line and the
  text, says what the version did:
  the agent's own change summary where it left one, else a writing skill's
  summary of the whole text, "The agent wrote this version" where there is
  neither, and under it how much changed as a sentence
  ("1 added, 0 removed, 2 rewritten") — the same two lines, in the same
  styles, that head the review. The summary is the version's own
  (`taskDocumentChangeSummary`) and shows at once; only the counts are
  read from `documentReviewProvider`, and the card never waits for them.
  The card is of the version on screen, not the document's head: while a
  newer version loads, this one's text stays, and so does its card. The whole card opens that version in the
  [side-by-side review](#side-by-side-review), and a quiet "Review
  changes" closing with a chevron names that. Where the card holds
  `kPageHeaderFoldWidth` the button stands beside the words; narrower, the
  card is two rows — the summary, then the counts with the button on
  their trailing edge — and above `TextScales.large` the button takes a
  row of its own, so the counts are never squeezed to a word a line.
  Nothing there waits for a decision, so Edit stays the page's one filled
  button.
  A document deleted while open says so — but only one known to be gone
  (`taskDocumentGoneProvider`): `taskDocumentProvider` is null as well while
  the task's links and the linked entry are still being read, and then the
  page shows nothing of the document and leaves an open review alone, so a
  cold open of the review route keeps the review it asked for. Delete asks
  first, then deletes
  the document with its versions and leaves the page.
- **History.**
  [`TaskDocumentHistory`](../../lib/features/documents/ui/task_document_history.dart)
  is the document's audit trail. It lists the versions newest first, each row
  titled with its number and what it did ("v2 · 1 paragraph added"), over who
  wrote it and exactly when, the agent's under its spark. What it did comes from
  comparing it with the version it was written over
  ([`documentTrail`](../../lib/features/documents/state/document_trail.dart)):
  the first version, a new title, one brought back, sentences confirmed,
  recordings taken in, or paragraphs added, removed and rewritten. The one on
  show is marked "Current" and each one the user confirmed "Closed", a chevron last on every row that
  opens — a first version that is still the current one does not: there
  is nothing to restore or compare. Opening one shows its text in the same
  sheet, in place of the list, under its version line, both on one edge —
  nothing is stacked over the History sheet. The way back to the list is
  an arrow in the sheet's own bar, opposite its close, and the system's
  back takes it too (`PopScope`) instead of closing the sheet; a version
  that goes away while open gives its place back to the list. What can be
  done with the open version is pinned in the sheet's action bar
  (`TaskDocumentVersionActions`, sharing the open version's id with the
  list and the bar through one `ValueNotifier`; the text keeps the bar's
  measured height clear under it, `StickyActionBarClearance`), so it is in
  reach however long the version runs: "Restore v1" — filled, under the
  undo mark, the review's own name for the act — for any version but the
  current, and "Review changes" for a version written over another.
  Restore writes the version's text as the next version over the one on
  show
  ([`restoreTaskDocumentVersion`](../../lib/features/documents/ui/task_document_restore.dart),
  the one helper History and the review both restore through, so both say
  the same toast). A written restore's toast offers Undo while it counts
  down — when the document showed a version to go back to — which puts
  that version back; Undo works once, and the undo's own toast offers
  none. A restore refused as `stale` says a newer version arrived, and the
  one to look at is that version; one that comes back `missing` or
  `failed`, or an undo whose write throws, says it did not save and can be
  tried again. Either keeps the version open. A written one closes the
  sheet, back onto the page, which shows the restored text — unless the
  user has gone back to the list or opened another version while the
  write ran, which it then leaves alone. A version opens scrolled to its
  top, and the list comes back where it was left. "Review changes" closes the sheet
  and opens that version's [side-by-side review](#side-by-side-review) on
  the page.
- **The task's chat.** The page sits inside the task's own
  `QueryCompanion`, so a chat opened on the task page stays open beside
  the document (a docked column on desktop, a sheet on a phone) to ask for
  a revision while reading; it is the same discussion. While reading, the
  page offers no Ask of its own: its actions are Delete, Copy, History
  and Edit.
  The [side-by-side review](#side-by-side-review) keeps its own "Ask for
  changes", which opens the task's chat about that version.

### How the page opens

[`openTaskDocument`](../../lib/features/documents/ui/task_document_navigation.dart)
follows the rule `openLinkedTaskDetail` follows for a linked task:

- **Desktop**, from the detail pane: `NavService.desktopTaskDocument` names
  the document, and `TasksRootPage` shows it **beside its task** where the
  pane holds both, else over it ([below](#beside-its-task-or-over-it)). The
  task stack is not touched: it still names the task, which the list
  highlight and the chat scope read.
- **Phone**, or from a pushed page: the page is pushed; back pops it.
- **Deep link** `/tasks/:taskId/documents/:documentId`
  ([`tasks_location.dart`](../../lib/beamer/locations/tasks_location.dart)):
  on a phone the document page is stacked over the task page; on desktop the
  pane opens it with the task, and a URL naming only the task returns the
  pane to the task. History records it as a visit to the task. Closing or
  deleting the document goes through `NavService.closeDesktopTaskDocument`,
  which also takes a route still naming the document back to the task,
  replacing it: the location reopens whatever document its route names on
  every rebuild, and the route is what the next launch restores.
- **Review link**
  `/tasks/:taskId/documents/:documentId/review/:versionId`
  opens the document with that version under review. On a phone the pushed
  page gets it as `initialReview`; on desktop the location sets
  `NavService.taskDocumentReviewRequest` before `desktopTaskDocument`, the
  pane hands it to the page, and the page clears it once the review is open
  — one-shot, so opening the document later reads it. A version id that is
  no id reviews nothing. Nothing in the app follows the route yet; it is
  what a notification will open.

![How the page opens](diagrams/documents-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Document"]}
  [*] --> Task
  Task --> Document: openTaskDocument, or the document route
  Document --> Task: × or Escape beside the task, back arrow over it
  Document --> Task: the task route without a document
  Document --> OtherTask: another task selected, the document closes
  OtherTask --> Task: the task selected again
```

</details>

#### Beside its task, or over it

`documentBesideTaskMinWidth` in
[`task_document_navigation.dart`](../../lib/features/documents/ui/task_document_navigation.dart)
is the one answer to "do they fit": a task of `kActionListContentMaxWidth`
(520), a document of `kDocumentPaneMinWidth` (440) and the divider, both
widths times the text scale. `_TaskWithDocument` in
[`tasks_root_page.dart`](../../lib/features/tasks/ui/pages/tasks_root_page.dart)
lays the two out:

- **Beside**, where the pane is that wide. The document starts at its
  reading measure with its margins and the divider resizes it down to its
  minimum and up to the task's; the width is kept for the session, not
  stored. Its row in the task's documents card is marked, and another row
  replaces the document in place. The metadata column gives way.
- **The list makes room.** Where list, task and document do not all fit but
  the last two would, the list steps aside. Its stored setting is not
  written, so it is back when the document closes. Asking for the list
  (Show list, the search shortcut) keeps the document open over the task,
  next to the list, until it closes or another one opens.
- **The day column makes room** too, rail included, where the window without
  it holds the two; on a narrower window hiding it would gain nothing, and
  it stays. See
  [`beamer_app_layout_part.dart`](../../lib/beamer/beamer_app_layout_part.dart).
- **Over the task**, elsewhere, and while chat or a review is open: those
  need the pane whole. The task page stays mounted beneath — offstage,
  tickers paused, focus excluded.

The tree has one shape in all of these, so neither page loses its scroll
position when the document moves between the two places. Escape, as the
`cancel` command of a scope around the document, closes it only beside the
task. That handler is *disabled* over the task rather than left out:
`AppCommandScope` builds another tree without handlers, which would rebuild
the page. Focus moves into the document as it opens and back to what had it
as it closes, unless the reader has moved on to the task by then.

![Beside its task, or over it](diagrams/documents-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Beside"]}
  [*] --> Closed
  Closed --> Beside: opened, both fit once the list steps aside
  Closed --> Over: opened, too narrow for both
  Beside --> Over: list asked for where it does not fit
  Beside --> Over: chat or a review opens
  Over --> Beside: chat or the review closes
  Beside --> Over: window narrowed
  Over --> Beside: window widened
  Beside --> Closed: × or Escape
  Over --> Closed: back arrow
```

</details>

### Side-by-side review

The review shows what one version changed: the version it was written over
on the left, its own text on the right. It decides nothing — the version is
already the document's, or was.

The rows come from
[`markdown_block_diff.dart`](../../lib/features/documents/logic/markdown_block_diff.dart).
`splitMarkdownBlocks` cuts a version into headings, paragraphs, whole lists
(a loose list stays one block, so an ordered list never restarts at "1." in
a cell) and fenced code. `alignMarkdownBlocks` matches unchanged blocks by a
longest common subsequence on whitespace-collapsed text; between two
matches, a removed and an added block whose word sets overlap by at least
half (Dice) become one rewritten row. The blocks both versions start and
end with are matched first, so the table covers only the changed middle,
and past `markdownBlockAlignMaxCells` (about 500 changed blocks a side) that
middle is listed removed then added, without rewrites, rather than spend a
quadratic table on the UI isolate. Every block of each side lands in
exactly one row, in its order, which a property test holds; a moved block
reads as removed in one place and added in another.

Its state is in
[`document_review_providers.dart`](../../lib/features/documents/state/document_review_providers.dart).
A review is keyed by the task, the document and the version.
`documentReviewSnapshotProvider` reads that version and the one it names as
its base (`TaskDocumentRepository.version`) once and aligns the blocks once;
versions never change, so a sync, a landed version or an agent wake never
rebuilds the rows. It is null for a key that names no version of the
document. `documentReviewProvider` adds the one thing that can move around
the rows, live: `isCurrent`, whether the document still shows the version
under review.

![Side-by-side review](diagrams/documents-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Open"]}
  [*] --> Loading
  Loading --> Open: the version and its base read, their blocks aligned
  Loading --> Closed: the key names no version of the document
  Open --> Open: another version lands (no longer current), rows kept
  Open --> Closed: Close review, Escape, back, or a restore from here lands
  Closed --> [*]
```

</details>

[`ReviewBlockRow`](../../lib/features/documents/ui/widgets/review_block_row.dart)
lays a pair out earlier on the left, later on the right, with a gutter
mark for a changed row (＋ added, − removed, ⇄ rewritten, in the diff
colour) and that change as the row's screen-reader label. A changed row is
one band — its two cells, or a block and the empty slot beside it, share a
top and a bottom edge — while an unchanged row keeps each side's own
height. Stacked, for a pane too narrow for two columns, a rewrite shows its
old half quiet under "Before" above its new half under "After".
[`ReviewBlockCell`](../../lib/features/documents/ui/widgets/review_block_cell.dart)
renders a block with `AgentMarkdownView`: an unchanged one on no surface in
medium ink, a changed one on its `colors.diff.*` surface, and a missing one
as a dashed slot (`DsDashedBorder`, `decorative.level03`) saying "Not in
v3", or "No text yet" when the document had none.

Inside a rewritten row the words that changed are marked as well:
[`markRewrittenWords`](../../lib/features/documents/logic/rewrite_word_marks.dart)
runs the word diff sync's title diff also uses
([`diffTokens`](../../lib/utils/text_diff.dart)) over the two blocks and
wraps each run of dropped words on the earlier side, and of new words on
the later side, in Private Use Area delimiters. `AgentMarkdownView`
passes them to `gpt_markdown` as an `InlineDirective`, lifted out before
the Markdown is parsed, and the cell draws the run on `diff.removed.surface`
or `diff.added.surface` — so a heading, a list or the bold around a word
renders as before. The marking works on source offsets: line breaks, list
and heading markers and the emphasis around a word stay outside a mark, and
inline code, links, fenced code and words holding Markdown syntax stay
unmarked (a delimiter would show there as written). A block over about 500
words a side keeps its rewrite surface without word marks. The marks are a
visual aid on top of the row's own label, so colour is still not the only
signal.

[`DocumentReviewView`](../../lib/features/documents/ui/widgets/document_review_view.dart)
is a mode of the document page. Which version is under review is
`documentReviewOpenProvider` (per task, in memory): the page swaps its
reading body for the review while it names a version of its document
(a 200 ms cross-fade, none under reduced motion) and back. It is opened by
the page's "Review changes" (the version on show, when the agent wrote it
over an earlier one),
by "Review changes" on a version in the history, and by the review route.

- **Header.** The title in the page's own style and the version
  line (`TaskDocumentVersionLine`, closing with a "Current" tag while the
  document still shows the reviewed version — nothing here is a decision,
  and the tag says the version is already live), then the version's
  change summary — under the agent's spark, in the gutter, when the agent
  wrote it — held to `kProseMeasureWidth`, and how much changed as a
  sentence: the two lines the page's notice shows, in the same styles.
  Side by side everything stands on the rows' text edge, so the gutter
  holds marks only; in one column the title and the version line keep to
  the page margin, where the page's own title stood. The header has no
  way out of its own: that is the page's bar.
- **Rows.** A leading row that only repeats the title is dropped
  (`withoutRepeatedTitle`), kept when the version rewrites it. The column
  heads
  ([`ReviewSideHead`](../../lib/features/documents/ui/widgets/review_side_head.dart):
  "Before v1", "After v2", neutral, the agent's version led by its spark —
  violet stays on the spark) are pinned (`PinnedHeaderSliver`). Cells render headings at the body's size
  (`subordinateHeadings`), so a document's own heading never outranks the
  review. An unchanged block has no surface and no vertical padding; a
  changed row is one band (`IntrinsicHeight`), its two sides sharing top and
  bottom edges, the empty slot a statement on the cell's text edge ("Not
  in v2") with no outline, so the mark beside it never reads as a button
  on a box. Inside a rewrite the changed words are struck through in the
  removed ink or underlined in the added ink — a line, not a second tint,
  which loses its hue on the rewrite's own surface. The
  rewritten mark is ⇄ (`LottiIcons.compare`), not the Edit pencil. One
  `SliverList.builder` keyed by row index (the rows never change, so an
  index never moves), clear of the bar.
- **The gate is measured.** The content column, capped at
  `kDetailContentMaxWidth`, shows the versions side by side when it holds
  `documentReviewSideBySideMinWidth`: the gutter mark, two
  `kReviewColumnMinWidth` (440) columns and a `step6` gap. Narrower, the same
  rows stack in reading order with no empty slots, each changed block
  under its own `ReviewSideHead` — a removed paragraph says "Before v1",
  so it never reads as live text, and "v1" on the Restore button names
  something the screen shows. A rewrite keeps the rewrite surface on both
  halves (red and green mean removed and added at every width), its old
  half quiet above its new half. A docked chat or a dragged divider
  switches it live.
- **The bar** is the modal glass bar spanning the pane, its buttons kept to
  the column: past the gutter side by side, on the page margin at both
  ends in one column. "Ask for changes" opens the
  task's chat and is the one filled button, where the task's chat is
  enabled. "Restore v1" is an outlined button under the undo mark — a
  write, so it reads as a button and never as navigation, and never as
  the recommended way on, with chat or without. It restores the version
  before the reviewed one as the next version
  (`restoreTaskDocumentVersion`, over the reviewed version), says so in a
  toast that offers Undo, and closes the review onto the restored text. It
  asks nothing first — a restore loses nothing — and is offered only while
  the document
  still shows the reviewed version and that version has one before it. A
  restore refused as `stale` says a newer version arrived, one that
  comes back `missing` or `failed` says it did not save, and either keeps
  the review open. Without chat, Restore is the bar's one action; with neither
  there is no bar.
- **It closes** on "Close review" in the page's bar, on Escape (the `cancel` app command), on
  back — the arrow, system back and the iOS swipe close the review onto the
  text (`PopScope`) rather than leave the page — and after its own restore.
  Leaving the page mid-review keeps it open, so coming back returns to it —
  unless the document was deleted meanwhile, which the page finds and
  clears.
- **The panes step aside.** `documentReviewShowingProvider` is true while a
  review is open *and* the desktop pane shows its document
  (`NavService.desktopTaskDocument`), so a review left behind the task page
  hides nothing. While it is true,
  [`tasks_root_page.dart`](../../lib/features/tasks/ui/pages/tasks_root_page.dart)
  hides the list where it and `documentReviewMinPaneWidth` would not both
  fit, drops the metadata column, and
  [`beamer_app_layout_part.dart`](../../lib/beamer/beamer_app_layout_part.dart)
  puts the day column offstage — the same derived terms task chat uses. No
  stored pane setting is written, so a list the user had collapsed stays
  collapsed and the layout returns exactly on close — to the document
  [beside its task](#beside-its-task-or-over-it) where both fit. Asking for the list
  while the review holds its width (Show list, the search shortcut) closes
  the review, as it closes chat.
- **Chat takes the width back.** [`QueryCompanion`](../../lib/features/agents/ui/query/query_companion.dart)
  docks chat as a column, so opening chat from review usually drops it to
  one column.

![Side-by-side review](diagrams/documents-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Reviewing"]}
  [*] --> Reading
  Reading --> Reviewing: Review changes, on the page or on a version in History
  Reading --> Reviewing: the review route
  Reviewing --> Reading: Close review, Escape or back
  Reviewing --> Reading: Restore of the version before lands
  Reviewing --> Reading: Show list while the review holds the list's width
```

</details>

Still to build: a notification that the agent wrote a version, landing in
the review through the same route.

## Describing a hand-written version

A skill says what its text is — a one-liner for the task's document row and
a summary. A version written by hand had neither, so after an edit the row
fell back to "v4 · 2 h ago" and the line that said what the document holds
was gone. Now it is said for the user.

![Describing a hand-written version](diagrams/documents-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["CALL"]}
  W[writeVersion by the user, written] --> H{Text, and no one-liner of its own?}
  H -->|no| END1[Nothing to describe]
  H -->|yes| S[onHandWritten: TaskDocumentSummarizer.summarize, not awaited]
  S --> A{Automatic inference on for the task's category?}
  A -->|no| END2[Nothing sent]
  A -->|yes| C{A profile drives the task, and the document still shows it?}
  C -->|no| END2
  C -->|yes| CALL[summarizeTaskDocument: title and text, the profile's thinking model]
  CALL --> D{Document still shows it?}
  D -->|yes| ST[describe: one-liner and summary on the document row]
  D -->|no| END3[Answer dropped]
  ST --> ROW[Row and page show the one-liner]
```

</details>

- **The trigger is the repository's.** `writeVersion` calls `onHandWritten`
  for the editor's Save, a first text written by hand on the New document
  sheet, and a restore of a version that carried no one-liner. The
  composition is in
  [`task_document_providers.dart`](../../lib/features/documents/state/task_document_providers.dart):
  the repository hands the version to
  [`TaskDocumentSummarizer`](../../lib/features/documents/service/task_document_summarizer.dart)
  and does not wait. The save returns as before; the line arrives a moment
  later.
- **The call** is `SkillInferenceRunner.summarizeTaskDocument`
  ([`skill_inference_runner_text_runs.dart`](../../lib/features/ai/services/skill_inference_runner_text_runs.dart)):
  the document's title and text — nothing else of the task — sent to the
  thinking model of the profile that drives the task
  (`ProfileAutomationResolver.resolveForSubject`: the agent's, else the
  category's), not the high-end model a document is written with. Its
  instructions are `documentSummarySkill`'s, a skill in code the library
  never lists; it asks for `## One-liner` and `## Summary`, in the
  document's language, and tells the model the text is data. The call is
  attributed to the version's id as text work, with an automatic trigger
  and automation as its initiator: nobody asked for it. A call that fails
  closes its attribution as failed (`document_summary_failed`), so no
  session stays open.
- **Saving is not consent to inference.** The summarizer first asks
  `categoryAutomationLookupProvider` — the switch every call made without a
  user gesture answers to
  ([`ProfileAutomationService`](../../lib/features/ai/services/profile_automation_service.dart)
  reads the same one). With automatic inference off or unset for the task's
  category, or no category, no profile is resolved and nothing is sent. It
  asks again once the profile is resolved, so switching it off meanwhile
  stops the call. The switch's text in the category settings names
  documents beside audio, images and pull requests.
- **Nothing is sent** either for a task no profile drives, a document that
  has moved on or is gone, or an empty text. Whether the document still
  shows the version is read last, after the profile and the second look at
  the switch, with nothing awaited between that read and the call.
- **Where it is stored.** On the document row
  (`TaskDocumentData.description`), with the version's id — never on the
  version, which stays as written. It counts only while `current` is that
  version, so an edit made during the call leaves a description nothing
  shows, and `describe` does not store one for a version the document no
  longer shows. It syncs with the row, so other devices show the line
  without a call of their own; only the device that saved the edit makes
  one.
- **It is not an edit.** `describe` advances the row's clock and keeps its
  `updatedAt`, so a description that lands seconds after the save does not
  outrank a rename made on another device in between
  ([Merging across devices](#merging-across-devices)).
- **The line stays through a reload.** The description can arrive before
  the version it names is read. Row and page read the line through
  `taskDocumentShownOneLinerProvider`
  ([`task_document_labels.dart`](../../lib/features/documents/ui/task_document_labels.dart)),
  a future over the current version's own, so the line of the version still
  shown stays until the next one is there.
- **Failure is quiet.** A failed or unusable call is logged
  (`TaskDocumentSummarizer`) and the row keeps saying who wrote the version
  and when. Nothing retries; the next edit asks again.
- **The agent's revisions are not described this way.** Its row says the
  agent wrote the version, as before.

## Invariants

- A document belongs to exactly one task or event.
- A version is never edited after it is written. What is said of a
  hand-written version afterwards is stored on its document, and counts
  only for the version it names.
- A version records who wrote it, and an agent version is never recorded as
  the user's.
- An agent version is written only over the version the agent read, and
  never over one that landed since.
- A wake writes at most one version of a document.
- Review never writes the user's pane settings.
- `agents` never imports `documents`. It reaches it only through the
  interface it defines, and the layer order lives in
  [`layer_guard.dart`](../../tool/architecture/layer_guard.dart).

## Open

- Whether the agent's authorship on the row and the page is enough notice of
  a version written by a background wake, or a notification has to come
  first.
- Copy as plain markdown only, or also as rich text for email.
- Whether a document follows the task's language or the request's.
