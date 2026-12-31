---
type: Feature Module
title: Scoped query conversations
description: Task, project and category conversations with isolated source checks, saved verbatim evidence, shared conclusions and live privacy enforcement.
resource: ../../../lib/features/agents/query
tags: [agents, chat, retrieval, evidence, privacy, sync]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-31T19:00:00Z }
stale_after: 2027-03-29
sources:
  - id: document-proposal-card
    resource: ../../../lib/features/agents/ui/ai_summary_card/document_proposal_card.dart
    title: The review card a chat answer renders for a proposed document
    last_modified: 2026-12-13
  - id: controller
    resource: ../../../lib/features/agents/query/query_chat_controller.dart
    title: Request lifecycle and safe failure diagnostics
    last_modified: 2026-10-31
  - id: providers
    resource: ../../../lib/features/agents/query/query_chat_providers.dart
    title: Query profile resolution and runtime wiring
    last_modified: 2026-12-13
  - id: models
    resource: ../../../lib/classes/agents/query_chat_models.dart
    title: Query scope, evidence and chat events
    last_modified: 2026-10-31
  - id: crawler
    resource: ../../../lib/features/agents/query/query_journal_crawler.dart
    title: Bounded journal discovery and project attribution
    last_modified: 2026-11-14
  - id: guards
    resource: ../../../lib/features/agents/query/query_answer_guards.dart
    title: The per-window source gate and the citation guard
    last_modified: 2026-11-14
  - id: builder
    resource: ../../../lib/features/agents/query/query_answer_builder.dart
    title: Summary-first routing and home-entry evidence verification
    last_modified: 2026-11-14
  - id: summary-reader
    resource: ../../../lib/features/agents/query/query_summary_reader.dart
    title: Maintained task and project report layers
    last_modified: 2026-10-04
  - id: summary-answer
    resource: ../../../lib/features/agents/query/query_summary_answer_builder.dart
    title: TLDR selection and attributed summary answers
    last_modified: 2026-10-04
  - id: inference
    resource: ../../../lib/features/agents/query/query_text_inference.dart
    title: Profile routing, fresh device clock context and lenient JSON escapes
    last_modified: 2026-12-13
  - id: access
    resource: ../../../lib/features/agents/query/query_source_access.dart
    title: Live visibility gate
    last_modified: 2026-10-31
  - id: store
    resource: ../../../lib/features/agents/query/query_chat_store.dart
    title: Synced history and atomic publication
    last_modified: 2026-10-31
  - id: action-planner
    resource: ../../../lib/features/agents/query/query_task_action_planner.dart
    title: Isolated task-tool proposal planning
    last_modified: 2026-11-05
  - id: action-answer
    resource: ../../../lib/features/agents/query/query_task_action_answer.dart
    title: What a planned change is planned from, and who a reply is for
    last_modified: 2026-12-29
  - id: task-chat-log
    resource: ../../../lib/features/agents/query/task_chat_log.dart
    title: What was said in a task's chats, as the task's context reads it
    last_modified: 2026-12-29
  - id: action-context
    resource: ../../../lib/features/agents/query/query_task_action_context.dart
    title: Live task action targets
    last_modified: 2026-10-04
  - id: action-service
    resource: ../../../lib/features/agents/query/query_chat_action_service.dart
    title: Human approval and guarded task dispatch
    last_modified: 2026-11-14
  - id: action-review
    resource: ../../../lib/features/agents/ui/query/query_action_review.dart
    title: Inline action review and retry
    last_modified: 2026-11-14
  - id: action-eval
    resource: ../../../test/features/ai/eval/query_actions_eval_live_test.dart
    title: Synthetic live action routing and review latency eval
    last_modified: 2026-10-04
  - id: audio-controller
    resource: ../../../lib/features/agents/query/query_audio_controller.dart
    title: Chat-owned audio and live authorization
    last_modified: 2026-12-13
  - id: audio-controls
    resource: ../../../lib/features/agents/ui/query/query_audio_controls.dart
    title: Playback, preparation and adjacent recovery actions
    last_modified: 2026-10-28
  - id: timing
    resource: ../../../lib/classes/audio_transcript_timing.dart
    title: Recording-bound transcript timing sidecar
    last_modified: 2026-09-11
  - id: alignment
    resource: ../../../lib/features/agents/query/query_audio_excerpt.dart
    title: Unique word matching and playback ranges
    last_modified: 2026-10-04
  - id: timing-provider
    resource: ../../../lib/features/agents/query/query_audio_timing_service.dart
    title: Explicit attributed timestamp generation
    last_modified: 2026-10-06
  - id: timing-writer
    resource: ../../../lib/features/agents/query/query_audio_timing_writer.dart
    title: Transactional source check and sidecar persistence
    last_modified: 2026-10-04
  - id: pane
    resource: ../../../lib/features/agents/ui/query/query_chat_pane.dart
    title: Conversation, navigation and deletion UI
    last_modified: 2026-12-13
  - id: companion
    resource: ../../../lib/features/agents/ui/query/query_companion.dart
    title: Retained task detail and adaptive chat companion
    last_modified: 2026-10-14
  - id: transcription-routing
    resource: ../../../lib/features/agents/query/query_transcription_provider.dart
    title: Dictation routing and visibility checks
    last_modified: 2026-11-01
  - id: evidence-card
    resource: ../../../lib/features/agents/ui/query/query_evidence_card.dart
    title: Source attribution and verbatim passage disclosure
    last_modified: 2026-11-14
---

# Ownership and entry points

The `enable_query_chat` configuration flag defaults to true (ADR 0237); a
database that seeded it off is switched on once (`defaultOnSinceSeededOff`),
and a later choice is kept. The Advanced Settings flag page exposes the
localized *Task chat* toggle. While it is
loading or disabled, Ask actions and query panes are hidden and their open
providers reject opening. Disabling it closes existing panes and cancels active
query requests and dictation; persisted history is retained. Enabling it does
not reopen a pane. Existing task-agent improvement chats are unaffected.

The **Ask** action opens a discussion without running inference. Task and
project summary cards carry it as *Ask about this task* / *project*, the first
row of the card's menu (`AgentCardMenu.askScope`); a project with no agent yet
keeps the chat disc (`QueryAskButton(disc: true)`) beside its assign-agent row,
since project chat answers from the project's own data. Neither detail page has an Ask button of its own, and the task action bar
remains reserved for time tracking and capture. Documents are the other way in:
*New document*, *Discuss* on a proposed one, and the page of a written
one (see [Talking a document through](#talking-a-document-through)). Projects use the same companion
as tasks, preserving their detail content while chat is open.

**Category scope has no entry point.** The category page used to carry an *Ask
about this category* button and companion; both are hidden. No category agent
maintains a category report, so a category chat could answer only from its
tasks' reports and saw no category-level context at all. The scope, the
`category_agent` identity and category profile resolution below stay in place
for a future category agent that would supply that report.

Task and project pages use `QueryCompanion`, keeping the detail
subtree mounted and usable.
The companion wraps data-dependent loading/missing-task branches as well, so
a sync deletion cannot remove the chat Close control or strand its open flag. With
enough width, chat docks on the right with a keyboard- and pointer-resizable
divider. Fit uses the existing chat/detail reading measures at the current text
scale. `TasksRootPage` and `ProjectsTabPage` temporarily hide their mounted lists when both reading
columns would otherwise be squeezed. `TasksRootPage` also drops its metadata
column for as long as chat is open.
`AppScreen` hides its mounted day-view column while the selected task's chat is
open. Neither suppression writes the saved pane preferences. Close restores the
previous arrangement; explicitly showing the task list closes chat when space
cannot accommodate both.

On a smaller host the chat is a page of its own: it slides in over the whole
detail, its header starts with a back arrow, and back (the arrow, the system
back, or an iPhone's drag from the leading edge) slides it out again. There is
no half height and nothing to expand. The detail stays mounted beneath, so it is
found where it was left, and it is out of focus traversal and accessibility
semantics while covered. While the chat is open on a document page, back closes
the chat first and then an open review. Changing window size
reparents the same keyed chat state between page and dock; the detail retains
its parent. Close unmounts chat, once its page has slid out, so its recorder subscription cannot consume a
later unrelated recording. The host retains the chat's `PageStorageBucket` for
scroll restoration; selected chat, draft and running request remain owned by the
query controller. Close cancels recording and returns focus to the opener when
it is still mounted. Navigation away also cancels recording. The scope belongs
to the owning task page: selecting another task never reuses the old task's chat
with a new scope.

![Ownership and entry points](diagrams/query-chat-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Docked"]}
  [*] --> Closed
  Closed --> Docked: Ask with room for two reading columns
  Closed --> Page: Ask in a smaller host
  Docked --> Page: available width shrinks
  Page --> Docked: available width grows
  Docked --> Closed: Close
  Page --> Closed: Back
```

</details>

The header leads with the current scope title and provides a dedicated Close
control beside its task, or a back arrow in front of the title on a page of its
own. In the conversation view the chat picker always
has a row of its own; while a reader has an evidence source open
(`_sourceId`), the header shows neither the picker nor reach and filters. On a
header narrower than `kPageHeaderFoldWidth` at the current text scale the
agent attribution is dropped and search reach and filters open through a
labelled disclosure; a wider header shows the attribution and the filters
inline, in companion and standalone mode alike.
The scope title also exposes reach as an accessibility tooltip. The empty view offers three editable question suggestions; short landscape
reading areas omit the welcome heading to leave room for suggestions. Choosing a question populates an editable draft.

Each answer keeps its numbered evidence inside the reply surface. Evidence
starts with source metadata and a short summary; expanding replaces the
synopsis with selectable exact text, with explicit omission markers outside the quotation. Surrounding
text can be shown, while Copy quote always copies only the stored passage.
The shared card composer (`DesignSystemChatInput`) always offers the mic: it is
the teal control while the field is empty, and Send takes over the teal
emphasis once there is a draft. A running search keeps the next draft editable
while Send remains disabled. Scope filters keep
caption typography and a compact painted pill centered in the design-system
touch-height target.
Saved-text inspection shows the representation's edit/transcript date when
available; legacy records without a date show “Version date unavailable”.
Every expanded passage identifies itself as a saved excerpt, even when the
quote fills its entire stored text window. Copy excludes that disclosure.
Changed sources open through an “Open current entry” action. Inline numbered
citations expand, focus and scroll to the matching card in that answer after a
fresh visibility check. Returning from an entry restores focus to its evidence
card or summary-owner action when still mounted. Summary-owner actions load the
current task or project report into a read-only `QuerySummaryPreview` within
chat. Owner visibility is checked before and after the asynchronous report
lookup; missing reports show the existing no-report state. This is the current
report, not a historical snapshot of the answer's input. Citation text scales
once with its surrounding paragraph; duplicate citation numbers in other
answers are unrelated.
Evidence action labels include the source name and disclosure semantics expose
expanded state. The chat switcher exposes its selected title and expanded state;
archived-chat disclosure exposes its expanded state as well.

Query dictation (`queryDictationProvider`) follows the subject's
[transcription profile](../ai/profile-resolution.md#the-transcription-profile),
the rule of every agent chat: a task or project asks its agent's profile, its
own, its category's and then the Settings default
(`subjectDictationProvider`); a category asks its own and then the default
(`categoryDictationProvider`). It uses no automatic model discovery. Missing
or unusable setup (including undownloaded Sherpa models) fails with the
existing audio-setup error; it never silently chooses an installed Sherpa
model. The scope's visibility is checked before the route is resolved and
again after it, and the route is resolved a second time: one that changed
meanwhile gets no audio (`QueryScopeUnavailable`).

`queryChatTargetProvider` reuses the task or project summary's identity. If no
identity exists, the pane explains that an agent must first be assigned. A
category lazily gets the deterministic identity `category_agent:<categoryId>`;
this is a query-only identity with no wake subscription or automatic report.
It is not added to the template-driven Instances inventory.

Task/project queries resolve the agent's existing inference setup, including
an explicit disabled setup. Category queries resolve the live category default
profile. A missing usable setup retains the draft and presents a recoverable
error. These calls do not alter automatic-update preferences.

`queryProfileProvider` keeps itself and its watched setup dependencies alive
until its lookup completes, including a null result or error. Send and audio
preparation read its future imperatively without a widget subscription; an
unretained auto-disposed provider can otherwise fail during a database read
before a question is saved. The temporary keep-alive link closes in `finally`,
so completed lookups do not retain unused profiles or their dependencies.

# Journal-wide questions

A journal scope (kind `journal`) has no home. `QueryScope.journalIn` builds it
from a category selection: `journal` with none, which reads every category the
reader may see, or `journal:<sorted ids>` (`''` for uncategorized), which
reads only those (ADR 0153). No query chat pane hosts it —
`queryChatTargetProvider` throws `QueryScopeUnavailable` for it. It is used
headless by the [front agent](../front_agent.md): `FrontDoorWalker` answers a
`journal` question by building `QueryScope.journalIn` over her
`allowedCategoryIds` narrowed to the categories chosen for that message
(`frontNarrowedCategories`; an empty allow-list is unrestricted, so the
chosen categories alone apply) and calling `QueryAnswerBuilder.build` as
`front_agent`.

- **Profile:** no category's profile applies. `queryProfileProvider` resolves
  it standalone from the Settings default, then the built-in model.
- **Discovery:** the builder runs without a summary reader, so there is no
  report-first route and no home batch. The plan step rewrites the question and
  names one to three `searches`, one for each separate thing the answer needs
  (without them, the standalone question is the one search). It is also
  offered the names of the categories the scope can see and may name
  `categories` the question limits itself to; only offered names count, so
  they narrow the selection and never widen it; names that match none of
  them narrow it to nothing, and a journal that reads no category
  searches nothing.
  `QueryJournalCrawler` runs each search by meaning (`VectorSearchRepository`,
  in the selected categories, or in every shard when there is no selection or
  it holds the uncategorized bucket) while search by meaning is on and set up.
  It also runs the keyword terms and adds recent material, and every candidate
  is read through the selected categories the reader may see before the
  limit. Meaning hits come first in the document budget; a failed meaning
  search marks the answer incomplete and the crawl goes on.
- **Privacy:** `QueryCorpus.admits` replaces the single-category check — any
  category the snapshot shows, within the selection — and every source,
  passage and memory still passes `QueryAccessSnapshot` live, so a private
  category never reaches the model. The front agent keeps the answer's
  dependencies and rechecks them live before showing it.

![Journal-wide questions](diagrams/query-chat-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["S"]}
  Q["journal question<br/>to the front agent"] --> W["FrontDoorWalker<br/>journalIn(allow-list)"]
  W --> Plan["plan: question, terms,<br/>searches, named categories"]
  Plan --> M["meaning search per planned search<br/>(selected categories)"]
  Plan --> K["keyword terms"]
  M --> C["candidates in visible categories,<br/>meaning first"]
  K --> C
  C --> S["shortlist"]
  S --> D["each task followed by up to 4<br/>linked notes, recordings, photos, checklists"]
  D --> E["exact passages,<br/>task facts per evidence"]
  E --> A["FrontDoorAnswer with<br/>numbered evidence"]
```

</details>

**A task found is read with its details.** A search finds a task by what it
says; what was said and done about it, and when, is in what is linked to it.
After the shortlist, `QueryJournalCrawler.withTaskDetails` follows each
chosen task with up to four of its linked entries (`maxDetailsPerTask`),
newest first: notes, recordings, photos, checklists and their items, and
events while events are on — never another task or a project, which are
neighbours rather than details. Each passes the filters a
discovered document does: one of the source types discovery reads (an event
only while events are on), visible, in the corpus's categories — which keep
the categories the question named (`QueryCorpus.narrowedTo`), so a task in
one cannot bring in a note from another — and of the kind asked for. A
linked recording without a transcript is counted unread, as discovery counts
one. A detail already chosen is not read twice, and the corpus returned
knows the details so their sources and affiliations resolve. The details
are inspected like any source, inside the same call and evidence budgets.
A task-scoped chat already reads its home task's links as part of its home.

The planned searches feed the crawler for task, project and category scopes
too, within their own category, wherever the crawl expands past the home
(the category scope and the summary-less builder).

**Scope kinds decode tolerantly.** `QueryScopeKind` decodes a kind it does not
know as `unknown` (`@JsonKey(unknownEnumValue:)`), and
`QueryAccessSnapshot.allowsScope` never admits it, so a chat of a kind a newer
build adds is unavailable rather than undecodable. Builds before this one
cannot decode `journal`; no chat of that kind is ever stored.

# Summary-first discovery

The production `queryBuilderFactoryProvider` supplies a `QuerySummaryReader` to
`QueryAnswerBuilder`. Query chat first reads maintained task TL;DRs and the parent
project TL;DR, including completed tasks. One-liners do not enter retrieval.
Reports are authorized as artifacts using the owning task/project's current
visibility, deletion state and category. Query chat does not reconstruct their
underlying entry dependencies or generate substitute summaries. A new question
reads the latest published reports; a single question uses the same report
revision across its TL;DR and full-summary layers.

| Scope | Initial task summaries | Wider summary discovery |
|-------|------------------------|-------------------------|
| Task | Own task and direct visible linked tasks | Same-category tasks |
| Project | Visible same-category project tasks | Same-category tasks |
| Category | Visible tasks in the category | Same category only |
| Uncategorized task | Own task and directly linked uncategorized tasks | None |

The home-only chip disables wider task discovery. Hidden/deleted links grant no
access. The reader batches report lookup, includes all task statuses and caps
the task catalog at 200, prioritizing the home task and its neighbourhood.
Missing reports and bounds mark discovery incomplete. The selection request has
its own complete-input UTF-8 byte bound (24,000 by default); omitted TL;DRs also
mark incomplete coverage. These are byte bounds, not token estimates.

`QuerySummaryAnswerBuilder` uses one isolated call to select at most six task IDs
from the supplied TL;DRs. The second call reads full report bodies for the
selected tasks. This avoids declaring a gap merely because a TL;DR is thin.
Oversized full reports fall back to their TL;DR with incomplete coverage. Rejected
summary text stays out of synthesis. The answer identifies its summary basis and
attributes claims by owner title. Its structured owner IDs must match the
supplied reports; numbered original-evidence citations are rejected.
The selection guidance keeps ordinary factual questions on summaries even when
details are missing. Only explicit home-task original inspection or verbatim
requests ask for the evidence route, selecting the home owner alone. This is
model guidance; live access and cross-task raw-entry restrictions remain code
checks. Synthesis guidance puts the JSON contract first, requires exact owner
titles (rendered in bold), and permits an unresolved answer with no owner IDs
when no factual answer is supported. Malformed JSON or attribution still fails
validation; the pipeline does not feed errors back for automatic model repair.
The deterministic tolerances are two malformations models keep writing inside
string values: a backslash before a character JSON cannot escape (`\-` for a
markdown list dash) and a raw control character (an unescaped newline in an
answer). `QueryTextInference` drops the first and escapes the second, then
retries the decode — in the final parse and the streamed answer prefix alike,
tracking string boundaries so the JSON's own formatting is untouched. Anything
still invalid fails as before.
Action planning has one matching tolerance: a proposal naming a target outside
the scope (`QueryTaskActionTargetUnavailable`) is retried once like any
validation failure, and if it recurs the planner returns the model's answer
with no actions instead of failing the reply. A malformed response, or one
with no readable answer, still fails closed.

Summary answers have no `QueryEvidence` cards and create no shared durable
conclusion. The answer itself is saved as chat history with owner visibility
dependencies, a `summaryBased` marker and validated `summaryOwnerIds`. The IDs
identify actual answer attributions separately from broader privacy dependencies.
The UI labels summary answers and replaces original-source counts with a basis
disclosure. Links intersect attributed IDs with dependencies and currently
visible task/project entries. They open the current owner, with a note that its
summary may have changed; legacy answers have no fabricated owner links.
The marker survives sync and reload;
`QueryAccessSnapshot.allowsEvent` hides saved summary answers when an owner is
deleted or changes category. Historical exact-entry answers retain their
existing tombstone behavior. Summary reads do not increment original-source
inspection counts.
Every inference authorization reload also requires live history dependencies
in the active category, so a move or deletion during selection cannot carry
old context into synthesis. An entry the user deleted before the question was
asked is no dependency of it any more, so the chat it was used in goes on.
The final `unresolved` flag marks unanswered parts as incomplete coverage.
Questions left open by another task's full summary need that task's own agent;
agent-to-agent questions are not yet implemented, and the pipeline does not
substitute a crawl of that other task's original entries.

# Home-task original evidence

A question specifically requiring the home task's original wording/details can
request the original-entry route. An explicit notes/recordings filter in a task
chat also selects that route. The UI then selects and disables the home-only
chip and explains the direct-link boundary. Selecting All clears the source-kind
filter; it starts with summaries and can inspect home-task originals when needed.
Project/category chats omit unsupported original-entry filters and cannot
authorize other tasks' raw entries.

`QueryJournalCrawler` then inspects only the home task and directly linked
visible entries in its category, excluding linked task/project bodies. The
`ownTaskOnly` mode rejects non-task scopes. Neither insufficiency nor a summary
lookup failure silently expands this route across other tasks.

Fitting home inputs use one isolated whole-source inspection and evidence-only
synthesis. Larger inputs retain bounded shortlisting/windows. A preceding
summary-selection call, when needed to choose this route, is an additional
completion. The batch input is bounded to 24,000 UTF-8 bytes and its source text
to 12,000 Dart string characters. Source IDs, fingerprint, representation version
and representation date guard reuse within an attempt.

The original pipeline remains available to the matched evaluation control by
constructing `QueryAnswerBuilder` without a summary reader. That control permits
same-category keyword/recent-entry expansion, unlike production summary-first
routing. Its historical batching measurements are in the
[latency evaluation](../../../docs/perf/2026-09-12-penguin-query-latency-eval.md);
they are not measurements of summary-first retrieval. The harness can also load
a frozen, query-neutral generated report bundle through real agent storage using
`--summary-reports`; report preparation is separate from chat timing and is not
the task-agent wake workflow. Both modes retain the same factual questions;
summary mode additionally checks absence of raw inspection, evidence cards and
shared conclusions. Added paraphrase cases retain the original fact and
forbidden-value checks; an explicit home quote case instead requires validated
original evidence. Synthetic artifacts retain parsed responses and malformed
JSON diagnostics for prompt evaluation; production diagnostics stay content-free.
The task wake's compacted
prefix is not imported into query chat.

Visibility and category membership are checked around each batch and before
individual source inspection. A malformed batch, unknown ID or non-contiguous
quote fails the request into the normal Retry path. Missing transcripts and
limits contribute to incomplete coverage; a failed database or inference
operation is retryable, not a claim that no discussion occurred.

Text comes from one stored representation: `entryText.plainText` if present,
otherwise the newest audio transcript or a task/project/checklist title. Empty
descriptions on title-bearing entries fall back to the title; an intentionally
empty audio edit does not revive an older transcript. Notes-only queries do not
count excluded recordings as missing transcripts. Binary audio and
images are not inspected by this crawler.

# Request lifecycle and context

Every `QueryTextInference.complete` request appends a fresh `currentTime` object
with the device's `localDate` and a seconds-resolution `localTimestamp` including
its explicit UTC offset. Shared system guidance anchors relative dates to that
clock, not to dates in reports or prior messages. The clock refreshes for every
completion, including retries and chats left open across midnight. It is request
metadata, not evidence or a durable task conclusion. Injection preserves caller
input and replaces any stale top-level clock value.

The changing clock follows the existing source/context payload, preserving the
stable source prefix. `QueryTextInference.requestBytes` counts both the guidance
and clock metadata in summary-selection, full-summary and home-batch budgets.
No extra inference call is needed for clock context. Task chat can also prepare
changes for inline human review; project and category chat remain query-only.

## Task actions and inline approval

The existing TLDR selection completion may set `actionRequest=true` for an
explicit change requested in the current task chat. Ordinary unfiltered questions retain
the summary route and call count. Source filters still allow explicit actions;
non-action filtered task questions return to entry inspection after routing. Quoted text, reports and prior turns are
untrusted context, never authorization. `QueryAnswerBuilder` routes that flag
to an isolated `QueryTaskActionPlanner` request using the configured Chat model.
The planner receives the registry schemas for deferred task tools and bounded
live task metadata from `QueryTaskActionContextLoader`: owned checklist items,
linked time entries, visible same-category task targets, eligible labels and
the current timer when it belongs to the task. It also receives the task's own
words as `taskNotes`, newest first: the task's text, its linked notes, each
recording as edited or else as last transcribed, and the user's lines from the
task's other chats. They take at most half of the free input budget; the first
one that does not fit is cut (`textTruncated`) and `taskNotesOmitted` counts
the rest. No neighbour raw entries are
loaded. This supports checklist additions/updates, time recording and timer
text, task fields, labels, follow-up tasks, relationships, migrations and the
task's documents. It is not given `set_task_project`, `create_task_project` or
`link_pull_request`: the chat's context carries no project directory and no
pull request listing, so an id there could only be invented.

**Documents** ([Task documents](../documents.md), ADR 0167). With the
documents feature wired (`taskDocumentSourceProvider`), the loader reads the
task's documents through that port, text included, and the planner offers
`write_document_version` — the one tool it offers that is not deferred, and
which only revises a supplied document (`documentId` required) — and
`propose_document` for a new one: a title, what it should cover in the
user's words and the writing skill that fits, recorded trimmed and summed up
as `Write document "<title>"`, as a wake's proposal is (ADR 0190). Neither
is offered without the documents wired. Validation sets aside the keys the
review card adds at confirmation (`modelId`, `profileId`, `sources`), which
are no model arguments. A `write_document_version` that creates a document,
stored by an older build's chat, still validates as a creation (documents on,
a title and text) and applies; the model can no longer write one. The
planner lists each document by id, title and
version, with its text while the texts fit what the input budget leaves
(oldest first, keeping 1 KiB for a repair attempt). A text that does not fit
is marked `textOmitted`, and a revision of that document is dropped as an
unavailable target: without the text the model could only have rewritten it
from nothing. Listing stops at the first document whose entry does not fit
even without its text, and `documentsOmitted` counts the rest, so many
documents or one long title never push the request over the budget and
fail every action in the task's chat. A recorded item carries the document's `title` and
`baseVersionId` from the context, never from the model — the shape a task
wake dispatches, so one dispatcher handler applies both. The chat
history shows earlier document writes without their text.

**A proposed document is decided on its card.** `QueryActionReview` renders
a pending `propose_document` as the task's review card
(`DocumentProposalCard.decidedBy`), never as a row with buttons and never
counted toward the set-level ones. Its *Write it* calls
`QueryChatActionService.resolveItem` for that item with the skill, model and
sources chosen on the card — and the profile whose default model the card
showed, the task's (`subjectProfileIdProvider`), since a chat proposal
stores none — its effect key derived from the chat's set id
(`QueryChatStore.actionSetId`), and its Dismiss rejects it; the answer's
change set is read again after either. While one runs, its card stays
though the item is claimed at once, and the review's other decisions wait.

**An interrupted writing call comes back.** A chat set records no dispatch to
resume at start: its approval is the user's alone. So before that call the
review records the attempt on this device (the drafts' outcome-unknown mark)
and clears it once the call settles with no draft saved. An app that dies in
the call leaves the item claimed with that mark, or with its saved draft, and
no document (`proposedDocumentInterruptedProvider`); the review then shows
the card again. Its *Write it* finishes the write itself through
`applyProposedDocument` — storing a saved draft with no new call, or, with
none, after the card's warning that a call may already have run — and keeps
its record through a failure, until it is written; its Dismiss records the
dismissal on the device, so the row reads rejected rather than applied
(`ProposedDocumentRecovery`). At most one writing call runs per proposal in
the app (`proposedDocumentsWritingProvider`), so an answer left and opened
again during one shows no card to start a second. Nothing starts a
call by itself.

**A document version is written, not reviewed.** Once the answer is saved,
`QueryChatController.send` calls `QueryChatActionService.writeDocuments`,
which opens the answer's change set and applies its document items — and
only those — through the same confirmation service, scope checks and
fresh-context validation as an approval, with those two keys set aside. No
verdict on the set is recorded, so the answer's other changes still wait for
Accept or Dismiss. The turn stays running while it writes, and
`QueryActionReview` holds its buttons meanwhile (`applying`). A written
version reads as the agent's sentence on what is different, with *See the change*
and, on the newest, *Undo* (`DocumentChatSlots.written`); an
answer holding nothing but document versions has no heading. A version that could not be written stays pending and
is applied from its row like any other change, and a failure is logged by
type only and never fails the saved answer.
Checklist targets use the journal metadata ID; nullable or stale legacy IDs
inside checklist data cannot overwrite it. Chat-specific guidance allows
migration to a supplied existing task as well as a newly proposed follow-up.
Only a migration targeting the new follow-up shares its group ID;
a migration to an existing task does not inherit that grouping metadata.
An explicit checked-state request supplies the reason required for a user-set
item. Task language may only be initialized while unset; a configured language
must be changed through task settings. Validation repeats that restriction
against live state before approval.
Missing required details produce a question, with no proposed changes.

### Talking a document through

The planner may ask instead of proposing (ADR 0237). Its instructions are to
read `taskNotes` first, to ask only what would visibly change the document and
what they do not answer, one thing at a time, and to propose when the user
asks to have it written now. No number of questions is asked for and none is
the limit; code does not count them.

What is worth asking depends on the kind of document, so the planner is given
the writing skills (`writingSkills`: id, name and when to use it, read by
`QueryTaskActionContextLoader.readSkills`), whose descriptions say what usually
decides one: for a spec the behaviour wanted, what stays out and how to check
the result. It proposes with the skill that fits; an id it was not given is
dropped, and the user picks one on the card. The writer cannot ask, so the
proposal's request also names what the user left open, which a spec then lists
under *Open questions* instead of deciding it.

A question is an answer with a `QueryClarification`: up to four short replies
and whether it is about a document. The planner tidies the replies (trimmed,
distinct, at most 80 characters) and keeps none when fewer than two are left.
Under the answer to the chat's last question the pane shows them as
`AgentQuickReplyButton`s, with a quiet *Write it now* for a document.
Tapping one is `QueryChatController.send(id, text: …)`: it is said as it is and
leaves the draft alone. They go once the question is answered, while a request
runs and in an archived chat.

**A reply goes straight to the planner.** `continuesRequest`
(`QueryTaskActionAnswerBuilder`) is true for the message after a clarification
for the first of a chat about a proposal, and for every message in a chat about a document, so "the second one" is not sent through the TL;DR selection, which could not tell what it is
about. The planner receives the whole run of questions back to the request that
started it (`recentQueryTurns`), however long it got, with the replies each one
offered. A message that turns out to be about something else comes back as
`subjectChanged` and is answered as any other.

**A document has one chat** (ADR 0250). `startDocument` opens a chat whose
`created` event discusses `QueryChatHistory.newDocument`, an empty proposal; it
is named after the first message, and one never used is opened again. The planner
is then told that the message says what is needed. A document's id follows from
the answer that proposed it (`ChangeEffect.entityId`), so
`QueryChatHistory.createdDocumentIds` works out which documents a chat created
and nothing stores the link. `aboutDocument` opens the chat whose
`aboutDocumentId` is that document, or starts one on it
(`QueryChatCreated.documentId`). A chat belongs to the document it was opened on, else
the first one written in it, and keeps it: a second document written there gets a
chat of its own when it is first asked about. In the chat the planner
is given `aboutDocumentId` and that document's text before the others', a request
means that document, and a message about neither comes back as `subjectChanged`.
A line over the field names the document; letting it go opens the last chat
about the whole task (`aboutTask`).

**Who answers is the user's choice.** `queryChatProfileProvider` is the agent's
profile with its chat route replaced by the model picked under the field
(`queryChatModelChoiceProvider`), kept in the settings of this device per scope. A
picked model that is gone leaves the profile's.

**Discuss opens a chat about one proposal.** The task's
`DocumentProposalCard` offers it while the chat is on and no draft is saved.
`QueryChatController.discuss` opens the chat whose `created` event names that
proposal (`QueryChatCreated.discusses`, matched by fingerprint) if it can still
be read, or creates it
and sends the first message. The planner receives the proposal as
`discussedDocument` until the chat has a `propose_document` of its own. When
that one is written, `QueryChatActionService` retracts the card's original
through `SuggestionRetractionService`; until then both can be decided, and any
other change made in the chat leaves the original alone.

![Talking a document through](diagrams/query-chat-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Asking"]}
  [*] --> Planning: a request, New document, or a proposed one talked through
  Planning --> Asking: something open would change the document
  Asking --> Planning: a reply, tapped, typed or spoken
  Asking --> Planning: Write it now
  Planning --> Proposed: propose_document
  Asking --> Answered: the message is about something else
  Proposed --> Planning: the user wants it changed
  Proposed --> Written: Write it, the card's original withdrawn
  Written --> Planning: a change, asked for here or on the document's page
  Written --> [*]
  Answered --> [*]
```

</details>

### Validating a proposal

The planner validates registry schemas, local timestamp syntax/ranges and ID
allowlists, then uses `ChangeSetBuilder` to explode batches. Partial time edits
are checked against the unchanged endpoint from the live stored entry. Its output is a
`QueryChatAnswer.proposedActions` list, with no evidence cards or durable
conclusions. These inert arguments belong only to the chat until accepted;
no task-agent change set exists merely because a model proposed an action.
Invalid JSON or task-action validation gets one isolated repair completion.
The repair carries content-free corrective guidance, not provider error text
or partially built proposals, and remains within the input budget. A second
failure uses normal question recovery. Transport errors and cancellation are
not retried. Only the final valid attempt can become a proposal.
Proposal owners must remain visible for the answer to be shown, and live and in
their saved categories for a change to be applied (`QueryChatActionService`).
Deleting a note therefore leaves the conversation readable.

![Validating a proposal](diagrams/query-chat-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Review"]}
  Request[Explicit chat request] --> Plan[Isolated action planning]
  Plan --> Validate[JSON, schema and live target validation]
  Validate -->|valid| Review[Pending proposal]
  Validate -->|first failure| Repair[One isolated repair]
  Repair --> Validate
  Validate -->|second failure| Recovery[Question failure and Retry]
```

</details>

`QueryActionReview` renders the actual structured changes inside the answer,
including dates, time ranges and follow-up options. A single change gets Accept
and Dismiss. With more than one, every pending row also gets its own confirm
and reject (the proposal card's `RowActions`), and the set-level buttons read
Accept all and Dismiss all and act only on what is still pending.
Label assignments use the current privacy-filtered label name and localized
copy; an unavailable name falls back to the label ID rather than stale text.
There is no modal. The proposal's message heading is app-generated; a model's
premature execution claim cannot appear as a completed action. Prior proposals
enter later model context as tool names and arguments with execution unknown,
without saved human summaries (which may contain stale label names) or that
model's announcement of success. `QueryChatStore.decideActions` records
the set-level verdict once; `openActions` materializes the set for a per-item
decision without recording one. Both create the stable
`query-chat:<questionId>:actions` set from the persisted proposal, not from
arguments supplied by the UI, and reuse it once it exists. A dismissal before
any per-item decision never creates it and never dispatches anything; a
dismissal after one hands the opened set back so `QueryChatActionService`
rejects its pending rest, and closes it to further per-item decisions.
`QueryChatActionService.resolve` confirms every pending item through
`confirmAll` — except a status change and a proposed document, which
`confirmAll` leaves pending for their own row or card; a set of one item is
that item's own decision and goes through `confirmItem`, unless it is a
proposed document, which only its card's *Write it* writes. Once only status changes are pending, `QueryActionReview`
drops the set-level buttons but keeps its "could not be applied" line for a
row whose own confirm failed. `resolveItem` confirms or rejects one through
`confirmItem`/`rejectItem`, leaving the rest pending. Either way the service
authorizes the chat and live targets before every dispatch through the shared
task handlers and `ChangeSetConfirmationService`. One in-flight guard per
answer covers both paths, so a second tap while one decision applies is
ignored; retries reuse item statuses and skip applied items, and a failed
per-item confirm stays pending. The existing
confirmation service's persist-before-dispatch crash semantics still apply.
Checklist mutations additionally persist their human approval receipt with the
journal item. See [chat checklist approval provenance](task-agents.md#chat-checklist-approval-provenance)
for the receipt fields, confirmation-mode mapping and background reversal guard.
Failures show content-free app copy, never provider or handler error strings.

Chat action sets and their decisions are excluded before limits from wake
pending queues, proposal ledgers and template-decision feedback. Thus a task
wake cannot consolidate or withdraw an in-progress chat set. Deleting the
chat tombstones its action set and blocks further dispatch; already created
journal entries remain independent task data. Approval does not authorize
later model proposals. Changing scope or source visibility requires a new
live authorization, even after the initial click.

![Validating a proposal](diagrams/query-chat-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Applied"]}
    [*] --> Proposed: validated planner output saved in chat
    Proposed --> Dismissed: Dismiss
    Proposed --> Applying: Accept and live authorization
    Proposed --> Reviewing: confirm or reject one change
    Reviewing --> Reviewing: decide another change
    Reviewing --> Applied: last pending change decided
    Reviewing --> Applying: Accept all
    Reviewing --> Dismissed: Dismiss all rejects the pending rest
    Applying --> Applied: all handlers succeed
    Applying --> Partial: a handler fails
    Partial --> Applying: Retry pending items
    Proposed --> Deleted: delete chat
    Reviewing --> Deleted: delete chat
    Partial --> Deleted: delete chat
    Dismissed --> [*]
    Applied --> [*]
    Deleted --> [*]
```

</details>

The opt-in `query_actions_eval_live_test.dart` uses the production builder and
transport with a frozen report bundle and a declared action-only overlay on
the penguin database. The canonical ordinary-query corpus and expectations are
unchanged. The overlay supplies fixed owned checklist items, completed time,
an active timer, a label and same-category/foreign task targets, with a fixed
local clock. Its hash and source hashes accompany every artifact.
The cases and independent argument scorer live in
[`query_action_eval.dart`](../../../test/features/ai/eval/support/query_action_eval.dart);
[`query_action_eval_fixture.dart`](../../../test/features/ai/eval/support/query_action_eval_fixture.dart)
owns the overlay. Positive cases cover every exposed task tool. Grading checks
exact targets, requested fields, local time ranges, batch contents and
follow-up dependency ordering, with negative controls for unsupported or
underspecified requests, advice and quoted instructions. Passing proposal
checks does not establish that a live mutation executed successfully.

The harness records question-to-built-review time separately from each
completion; publication and UI rendering are excluded. It never wires an
approval service. `QUERY_ACTION_EVAL_CASES` optionally selects named cases for
iteration; omit it for the full suite. Keep expectations fixed between matched
runs. Set
`LOTTI_QUERY_ACTION_EVAL_LIVE=1`, explicit `QUERY_EVAL_MODEL`, an external
`QUERY_EVAL_OUTPUT`, `QUERY_EVAL_SUMMARY_REPORTS`, and Melious connection values
in the environment, then run that single test through Dart MCP. Generated
responses and timing artifacts stay outside the repository.

## Part of the task

What is said in a task's chats is context of the task (ADR 0237).
`TaskChatLog.read` gives the lines of every chat of the task, oldest first, as
`TaskChatLine`s: the user's messages and the agent's replies, a reply with
proposals naming them. It reads nothing while the chat is switched off. A
deleted chat is gone, an archived one stays, and one the pane would hide
(`QuerySourceAccess.readable`) is left out whole. A line names the entries its
chat drew on, so an answer another chat makes from it rests on them too. Two places read it:

- the task agent's log: `TaskAgentWorkflow` captures each line as a source, with
  the entry types `chat_user` and `chat_agent`
  ([memory](memory-and-compaction.md)). A chat that cannot be read skips
  the capture, because a missing line is withdrawn from the log;
- `AiInputRepository`, whose task log every document is written from. The
  agents feature implements the port `taskChatReaderProvider`, wired in
  `app_bootstrap.dart`.

`TaskAgentPromptBuilder.taskChatRule` tells the agent that `chat_user` is the
user speaking, that `chat_agent` is its own reply and no evidence, and that
what waits in the chat is decided there.

**The agent catches up once.** `QueryChatController` tells it by notifying the
task's id when a task's chat has been quiet for `quietPeriod` (a minute) after
the last exchange, or after a deletion. A new message holds that back until it is
answered; one that fails before it is saved restores it. From there the wake is
any other: scheduled, or marked out of date while automatic updates are off.
The timer lives with the controller, so an app closed within the minute tells
nothing, and the next wake reads the lines. The chat's events are inputs of the
wake ([coordination](wake-orchestration.md)), except the read markers.

`QueryChatController` maintains separate drafts, narrowing choices, cancellation
tokens and request status for each chat. Requests in different chats can run
concurrently. Drafts and running operations survive navigation in the current
app session; they are not synced or persisted across application restart.
History is persisted. A restarted unanswered question can be retried.

Pane actions share an error handler for asynchronous failures.
`QueryCancellation.collect` stops delivery as soon as a draft is rejected
or the request is cancelled, including cancellation during subscription setup.
It waits for that same cancellation to finish before returning.

The activity panel and conversation switcher describe the current phase:
searching during planning, shortlisting and memory selection, checking other
category entries only while inspecting an outside-home source, then preparing
an answer when final synthesis begins. Progress changes before each source
inspection and resets after inspection. Saved `coverage.expanded` records
whether any outside-home source was checked; it is separate from current
activity. The transient `answering` flag resets on each Send or Retry.

Synthesis alone can display a provisional answer. `QueryTextInference` decodes
only the leading JSON `answer` string incrementally, buffering incomplete
escapes and surrogate pairs; other field orders stay buffered. Inspection,
reasoning and the durable conclusion are never rendered. The draft uses plain
text with a visible unverified label, so citations and URLs are inert. The final
parsed text must extend the displayed prefix without changing it
(`QueryTextInference.complete`). The guards then run on it, and when one
drops something the draft showed — a citation naming no evidence, a roast
paragraph without a source — the builder replaces the draft on screen with
the guarded text (`onAnswerText`), so what is displayed is what is
published. The live-access checks still run before transactional
publication.

`QueryChatLocal.provisional` holds the answer's dependencies and text only in
memory. Active history notifications recheck those dependencies and category
membership, including sources not yet in persisted history. Privacy/lockdown
changes, unavailable access, forgotten recalled memory and chat deletion cancel
the request and clear the draft. Normal publication keeps it only until the
saved answer is visible in the history projection. A failed draft is removed
and a content-free verification message appears beside the same question's
Retry action. Nothing starts audio playback or TTS from provisional text.

A pinned activity row above the composer groups phase, a checked-source count
when nonzero and Cancel, with a live-region announcement. Provisional text stays
in the message history. The query composer omits the duplicate helper
status. The switcher exposes running/unread indicators, last-message previews,
an overflow menu per chat (under the design system's generic *Show menu*
label) and the archived count. The selected chat
uses the design-system activated row fill as well as selected semantics.
Archive confirms that conclusions
remain available; Delete names the selected keep/forget consequence.

Recovery appears outside the user bubble beneath each unanswered question,
including earlier failed turns, so system feedback is not attributed to the user.
Retry assembles conversation history only through the selected question and
excludes conclusions created later in the same chat.
`requestQuestionId` identifies the current/last attempt's saved question and
resets before a new send, so failures before question persistence retain footer
feedback and the draft rather than disappearing behind an older answer.
Unavailable inference setup links directly to AI settings beside its saved
question, alongside Retry so the saved request can resume after setup changes;
failures before persistence keep that recovery in the composer footer.
A short caption flags incomplete coverage above evidence cards; the expanded
coverage panel explains what missing evidence does and does not establish.
An answer that searched nothing, as a planned change or a question, has no panel.
Its counts and recovery rows share a leading alignment.

Coverage stores nullable home/category inspection counts (null for older
answers), plus references to unreadable recordings. These references also enter
answer dependencies and are rechecked for live visibility/category membership
before synthesis and publication. The UI describes their unreadable state as
historical, marks later category moves, and reauthorizes immediately before
opening a recording. Incomplete coverage is visible beside the answer; the
expanded disclosure lists scope counts and the excluded-category boundary.

Recalled conclusions expand into their visible saved text and links to visible
origin chats. Each accessible conclusion shows its saved timestamp. An absent
origin link makes no claim about deletion or privacy. The disclosure describes
past use by this answer; when no recalled conclusion remains accessible, it is
omitted entirely, without exposing hidden content or an empty disclosure.
Each expansion and selectable text has its own PageStorage key so saved booleans
and scroll offsets cannot collide. Evidence cards use stable storage identities
separate from their navigation keys to retain disclosure across chat switches.

Unexpected failures are logged under `chat/query.send` with their stage,
exception type and the numeric HTTP status of an `InferenceHttpException`
(any provider's) when available. Exception
messages and response bodies are not logged: they may contain private source
text or credentials. The diagnostic stack identifies the failing code path.
Cancellation, visibility changes and an unavailable inference setup do not
emit error logs. Failure copy does
not claim the question was saved, because setup or persistence can fail before
that write.

![Part of the task](diagrams/query-chat-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["provisional"]}
  [*] --> idle
  state running {
    [*] --> searching
    searching --> answering: Verified evidence ready for synthesis
    answering --> provisional: First decoded answer text
  }
  idle --> running: Send
  running --> idle: answer committed
  running --> failed: inference or persistence error
  running --> unavailable: inference setup missing
  running --> hidden: visibility check fails
  running --> cancelled: Cancel, flag disabled, deletion or visibility change
  failed --> running: Retry or Send
  unavailable --> running: Send after setup correction
  hidden --> running: Send after access restored
  cancelled --> running: Retry or Send
```

</details>

![Part of the task](diagrams/query-chat-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Validate"]}
  Question["Question and visible history"] --> TLDR["Read task and project TLDRs"]
  TLDR --> Select["Isolated task selection"]
  Select --> Full["Selected full summaries"]
  Select -->|home-task originals needed| Inspect["Home entry inspection and exact-span validation"]
  Filter["Task notes or recordings filter"] --> Inspect
  Full --> Synthesis["Summary-attributed synthesis; explicit open questions"]
  Inspect --> Exact["Evidence-only synthesis"]
  Synthesis --> Draft["Provisional answer"]
  Exact --> Draft
  Draft -->|cancel or access lost| Clear["Clear draft"]
  Draft --> Validate["Validate attribution and live access"]
  Validate -->|invalid| Retry["Retract draft; Retry"]
  Validate -->|valid| Publish["Transactional publication"]
  Publish --> SummaryHistory["Summary answer: history only"]
  Publish --> EvidenceHistory["Evidence answer: history and eligible conclusion"]
```

</details>

Long-source inspection uses overlapping 12,000-character windows with a 10,000
character stride, at most 90 inspection completions and 12 accepted passages.
Each source/window contributes at most three passages; discarding additional
passages marks coverage incomplete.
A batch consumes one inspection completion; planning, shortlist, separate memory
selection and synthesis are additional completions. Each completion has isolated
context, bounded response size and a two-minute collection deadline. Rejected
candidate text never reaches synthesis or durable history. Source instructions
are treated as untrusted data. Window extraction can discard a malformed quote
and mark coverage incomplete; batch response validation rejects malformed or
foreign passages as a whole. Evidence summaries are interpretations, not quotes.

**Rechecked before each window, skipped rather than failed.** Before every
window of a source, `sourceGate` (`query_answer_guards.dart`) reloads access
for what the answer already stands on and for the source with its linked
task and project. If something the answer already quoted can no longer be
read, the question ends (`QueryScopeUnavailable`): an answer never rests on
what cannot be seen. If only the source about to be read is hidden now, or
has left the scope, it is left out unread, it does not count as checked, and
coverage is marked incomplete; the question is still answered. Failing the
whole question for one entry the answer had not used made the front agent's
journal answers fail at random.

**Citations name evidence that exists.** Synthesis may cite only `[1]` to
`[n]` for the `n` pieces of evidence it was given. `withKnownCitations` drops
a citation outside that range, with the space before it, and keeps the
answer; only an answer left empty is rejected (`FormatException`). A model
sometimes numbers a remembered conclusion as if it were evidence, and
rejecting the whole answer for it failed the question for nothing. Every
citation that is published still opens its evidence card.

**An answer is written in the register it was asked in.** The synthesis
prompt asks for short paragraphs, one point each, every citation right after
the claim it supports and quotes of a few words at most; a plain fact gets a
sentence or two. Each piece of evidence carries the facts of the task it is
or belongs to (`queryTaskFacts`: status and since when, created, due, how
often the status changed), read from the live snapshot of the answer's
dependencies — which holds every task the evidence is linked to, whether or
not the crawl found it — and the input carries
today's date — so "due in October, still open" is stated, not inferred from a
quote.

**An answer has points.** `queryAnswerPoints` (`query_answer_points.dart`)
reads an answer as its paragraphs (`queryAnswerParagraphs`: split at blank
lines, `\n` or `\r\n`), each a point whose `[n]` citations —
those naming evidence — are lifted out as its sources, each once, in the
order first cited; a paragraph of citations alone adds them to the point
before it. The model writes text so the answer streams; a surface that
draws points, like the companion's `CitedPoints`, shows each claim with the
evidence it rests on instead of footnote numbers. `withCitedParagraphs`
reads paragraphs the same way (`queryAnswerParagraphs`).

**A roast is decided once, in the plan.** The plan step returns `roast`,
true only when the user asks to be roasted, teased or judged; the same flag
reaches synthesis and the guard, so the three never read the question
differently. A topic-less request (*roast me*, *how am I doing*) is planned
as searches for recent habits, struggles, slipped plans and complaints, since
searching for the words found nothing to say. A roast's material is the gap
between what the user said and what they did — a plan promised and slipped,
the same task put off, a due date long past on an open task, a status that
keeps moving, a project begun and left, a complaint that returns. Each
paragraph is one jab: a specific observation (a date, a count, the user's
own words), the joke, its citation. It aims at habits, never at body,
health, grief, money worries or another person, and says nothing the
evidence does not show; too little evidence is said in a line, not padded.

**A roast's jab without a source is not said.** `withCitedParagraphs`
(`query_answer_guards.dart`) drops every paragraph of a roast that cites
nothing, after `withKnownCitations` has removed citations that name no
evidence. A roast with no citation at all is left as it is: it had nothing
to cite and says so. Answers that are not roasts keep uncited paragraphs —
"nothing says when it will be done" is a fair sentence with no source.

`QueryTextInference` uses the profile's optional Chat route, falling back to
resolved Thinking only when Chat is unset. An unavailable selected Chat model
produces the existing recoverable setup error. This applies to selection,
inspection and synthesis, including their model limits and usage attribution;
agent wakes keep their Thinking route. The slot and override rules live in
[profile resolution](../ai/profile-resolution.md#choosing-a-chat-model).
Requests use the existing cloud inference repository. Synthesis requests `preferStreaming`; inspection
retains the accounting-oriented buffered path. The transport fallback and the
absence of streamed Melious cost/energy fields are described in
[provider routing](../ai/provider-routing.md#melious-reports-cost-and-impact-only-off-the-streaming-path).
The optional registered `AiInteractionCapture`
records agent/chat attribution, route IDs, usage and request/response digests;
it does not retain an additional raw prompt log. The live query evaluator
records first synthesis content-token time, first decoded visible-answer time
and total built-answer time separately. Streamed-answer equality is an explicit
quality gate; a missing provider cost is unavailable, never zero.

# Evidence, memory and deletion

`QueryEvidence` saves one identified source representation, its fingerprint,
version, source date, affiliations and character offsets within the saved
surrounding-text window (at most 12,000 characters). A long source is not copied
in full for every passage; overlapping windows deduplicate by original source
position before converting to saved-window offsets. Labels are capped at 120
characters. The offsets are Dart string offsets, **not audio timestamps**. The UI shows a short summary,
expandable exact text and optional surrounding text. Source edits, deletion or
category moves leave the saved quote intact with a note; machine transcripts
are identified as stored wording that has not been checked against the audio.
Opening or copying rechecks visibility immediately before acting.

A useful conclusion accompanied by verified evidence can be stored automatically
under the same agent. Other chats select only relevant visible conclusions from
the newest 40 eligible candidates. Recalled conclusions are distinguished from
newly verified evidence. This shared query memory is separate from the automatic
wake's working log, which holds what was said in a task's chats
([Part of the task](#part-of-the-task)) and never the conclusions;
unsuccessful source checks do not enter either log.

Chats can be renamed, archived/restored, switched and deleted. Archived chats
are readable but cannot accept new questions. Delete always asks whether to
keep or forget the chat's shared conclusions; Cancel changes nothing. Both
choices leave source entries untouched. Forget also invalidates retained
conclusions derived through chains of recall from that chat. Other chats'
already-written answers remain historical conversation content.

`AgentQueryChatEventEntity` uses the generic synced entity table, keyed by agent
and chat, without a schema migration. Creation, rename, archive, read, question,
answer, failure, cancellation, memory and deletion are append-only event data.
The pure projection orders events by timestamp and ID; any deletion marker wins
over later replies or edits. Deletion tombstones the chat's other events, with
optional retained memories. Answer/memory IDs derive from the question ID, and
publication checks the chat and memory projection inside the sync transaction,
preventing duplicate or late replies from resurrecting a deleted chat.

# Privacy and refresh invariants

- Current source metadata outranks the evidence's historical metadata. Public
  deletion tombstones permit saved quotes; private tombstones do not. An unknown
  or purged source fails closed.
- Summary answers follow their task/project owners' visibility; entry changes
  are handled by the existing summary lifecycle, not a query-side provenance graph.
- Hidden private sources also hide derived answers, recalled memory, titles and
  previews. The pane conservatively hides an entire chat if any of its events
  is no longer visible; it exposes no hidden-content counter or placeholder.
- Authoring privacy travels with a draft or open rename dialog across awaits;
  hiding private entries before the write completes rejects that write instead
  of relabeling its contents as public. The rename modal removes its text field
  before dismissal when source access or authoring visibility is lost.
- Content authored while private entries are shown is conservatively marked
  private even if its known source dependencies are public.
- Entry privacy, category privacy and lockdown apply before inference, before
  publication and at render time. The synchronous visibility setting overrides
  a snapshot fetched before the setting changed. Hiding private entries or
  changing lockdown cancels active requests and dictation.
- `queryChatDataProvider` observes both agent and journal table updates, including
  category and visibility changes. The provider merges these signals with
  lockdown changes. `switchMap` lets only the latest read publish data or an
  error. Established history survives background refresh/errors. Only an
  initial load uses the full loading/error shell.
- Controllers retain database subscriptions after leaving the pane only while
  requests are active. Keeping an unsent draft does not keep crawling history
  on every journal change.

# Voice input

The shared [agent recorder](chat-input-and-reasoning.md) provides record, stop,
transcribe and editable draft, the speech dictionary's proposed corrections
and the *Send when I finish speaking* switch. With it off, submitting the
question remains explicit; transcription may already have sent the audio to the configured transcription
provider. Both progress and draft feedback disclose this distinction.
Switching chats or
leaving the pane cancels pending dictation so a late transcript cannot land in
the next conversation.

# Audio evidence and spoken answers

`QueryEvidenceAudioControls` adds an explicit preparation or Listen action to
recording evidence. Opening a chat or expanding a quote does not transcribe
anything. Listen uses `media_kit` start/end boundaries on the original local
file; it does not create another recording or export a clip. A missing local
recording produces a recoverable state.

Preparation uses the agent/category profile's **transcription slot**, resolved
through the same `queryProfileProvider` as the question-answering setup. The
timing adapters support Melious Whisper models and the dedicated Mistral
`voxtral-mini-latest` / `voxtral-mini-transcribe-*` batch models. Melious Voxtral,
realtime and instruction-following audio models are excluded. A request never
substitutes a provider or model. The preparation action discloses the upload;
an unsupported profile explains what to configure. Timing preparation requires
a valid HTTPS provider URL and disables HTTP redirects, so the new upload path
cannot send credentials or private audio over an insecure connection.

Both the [Mistral segment timestamp contract](https://docs.mistral.ai/studio/audio/speech_to_text/offline_transcription)
and [Melious Whisper verbose JSON](https://melious.ai/docs/reference/audio) are
decoded by `parseTimedTranscriptSegments` in
`lib/features/ai/repository/transcription_repository.dart` into integer
milliseconds. Speaker labels are not needed to locate sound bites. Missing,
malformed, unordered or excessive segment lists fail as a whole. Ordinary
text transcription still accepts a response without timings. Melious reuses
the [bounded upload pipeline](../ai/provider-routing.md#melious); each
twenty-minute part is offset back into the original recording, and timing is
exposed only after all uploads succeed. The query preparation action currently
limits new uploads to 25 MB before reading bytes into memory. This bounds the
base64/multipart working set and avoids the upload pipeline’s whole-recording
PCM decoding on mobile. Larger recordings show an explicit size message; their
existing timing can still be played.

`QueryAudioTimingService` owns one cancellable HTTP client per request and uses
`AiInteractionCapture` for attribution when registered, including Melious cost
and environmental impact. Returned text stays out
of chat history, retrieval context and shared memory. The persisted
`AudioData.transcriptTimings` map retains a sidecar per source fingerprint. Each contains the submitted recording's SHA-256,
source text fingerprint/version, provider/model and timed text segments. Older
entries deserialize without it. Enrichment preserves the note and its existing
transcripts. `QueryAudioTimingWriter` compares the complete expected entry
inside a journal transaction before writing through normal persistence/sync;
a concurrent edit or deletion rejects the result. Preparing a newer source representation
preserves timing for older saved quotes.

`queryAudioExcerpt` matches the saved quote against those segments using a
linear word matcher. It tolerates case, punctuation, whitespace and generated
speaker labels, but does not infer substituted words. A repeated or unmatched
passage has no playable range. The sidecar must carry the saved source text
fingerprint, and the local recording's checksum is checked before playback.
A short quote gets about a minute of listening context, clamped to the recording;
a long quote retains its full segment span with a little context. When imported
duration metadata is zero, the last timed speech bounds the excerpt instead. Provider
segments determine every boundary: character offsets never become seconds.

Audio recovery stays beside the affected quote or answer. Preparation offers
Cancel; playback offers Stop audio. A missing recording offers Open recording
and Retry audio; an unmatched quote or oversized upload offers Open recording
without implying another identical request will help. Unsupported timing setup
offers a short explanation beside AI Settings and Retry audio, with detailed
provider requirements behind Setup details. Playback identifies the fixed
excerpt interval; speech identifies that the answer is being read aloud. These
are activity labels, not elapsed-time progress. Transient playback and speech
failures offer Retry audio. Opening a recording uses the pane's fresh source
access check. The upload notice remains visible before timing preparation,
including retries that can upload audio; opening an entry does not upload it.

A retained historical quote can use already-matching timing after a text edit.
Generating new timing requires the source text and category still to match the
saved evidence. Public deletion still retains the written quote, but does not
grant access to deleted audio. A changed recording requires another explicit
preparation; unambiguous text matching is still required afterward.

![Audio evidence and spoken answers](diagrams/query-chat-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["playing"]}
  [*] --> idle
  idle --> preparing: Prepare, Listen or Read aloud
  preparing --> playing: authorized range or local speech ready
  preparing --> unmatched: quote cannot be located
  preparing --> unavailable: configured model lacks timing
  preparing --> stale: recording needs new timing
  preparing --> missingFile: recording not local
  preparing --> tooLarge: new upload exceeds 25 MB
  preparing --> failed: provider or playback failure
  playing --> failed: playback call fails
  preparing --> idle: Stop or access lost
  playing --> idle: Stop, completion or access lost
  unmatched --> preparing: Retry
  unavailable --> preparing: Retry after configuration
  stale --> preparing: Explicit preparation
  missingFile --> preparing: Retry after file arrives
  tooLarge --> preparing: Retry with smaller recording
  failed --> preparing: Retry
```

</details>

`QueryAudioController` belongs to the selected visible chat, not to a scrolled
message. It re-reads the chat and all of its privacy dependencies before upload,
persistence and playback. Evidence must belong to a saved answer. Leaving the
chat, switching chats, hiding private entries or changing lockdown cancels work
and releases playback; a delayed provider/native completion cannot start it
again. Releasing a player clears ownership immediately. A subsequent stop or
play waits for native cleanup even when a player event initiated it. Disposal
reports failures in the speech logging domain without exposing recording paths or
content. Existing journal audio and query playback stop each other from
speaking simultaneously.

Read answer aloud goes through the app's [TTS playback](../tts.md), including
its settings and `enable_ai_summary_tts` gate, in the voice the chat's
profile names: a cloud speech model when the profile has one
(`TtsCloudRoute.fromProfile`), else the on-device engine. Playback is always user-triggered
and rechecks live chat visibility before starting. With the device-local
**Prepare chat audio automatically** preference enabled, the selected chat's
`QueryAudioController` schedules the latest published answer as soon as the
saved projection or preference becomes available. It does not synthesize the
whole history, streamed provisional text or questions, and a chat whose
profile names a cloud voice prepares nothing: a cloud voice is only ever
called on an explicit play. The latest answer is taken as it stands
(`_prepareLatestAnswer` does not look at `proposedActions`), so the text of an
answer that carries action proposals is prepared too, although the pane
offers no Play control for such an answer.

Preparation checks current access and saved answer identity/text before and
after native synthesis. Chat/source visibility loss, deletion, recording,
navigation, disabling TTS or opting out cancel the job and discard its temporary
WAV. Voice/model changes replace preparation. Duplicate projection refreshes do
not resynthesize the same reply. A reply deferred during playback is prepared
after completion; Stop invalidates queued preparation and does not restart it.
Tapping Play reuses a matching result or joins
its pending synthesis, with another fresh access check; it never autoplays.
An answer that played to its end stays with the voice as its replay clip, so
playing it again starts at once; the chat discards that clip itself on every
stop and detach (leaving or switching the chat, lost visibility, lockdown, the
private flag, recording, disabling TTS), because nothing is playing then for a
source-specific voice stop to reach, and whenever it reads another answer —
the voice may refuse the new one before replacing the clip itself. A clip is
only kept while the chat's access check still passes at completion, so one
finishing just as the chat detaches is deleted too.
The shared TTS controller serializes native synthesis and owns temporary-file
cleanup, including late results from cancelled work. No prepared audio enters
chat persistence or sync.

An agent face/avatar remains outside this implementation. Exporting audio clips,
realtime conversational turn-taking and additional timestamp-provider adapters
are separate follow-ups.
