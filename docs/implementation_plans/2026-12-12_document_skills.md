# Agent-selected document skills

**Proposed · 12 December 2026** · Implementation plan only

## Delivery order

1. **First implementation PR — Coding Prompt written directly (#5345, ADR 0185).**
   When the request for a coding prompt is explicit and the task's profile
   names a high-end thinking model, the agent's `write_coding_prompt` has the
   Coding Prompt skill write the document at once, with no card. The version
   records the skill and its summary; revisions keep to the skill's
   instructions. Without a high-end model the call is refused and the agent
   says so in its report.
2. **Library PR.** Add the other defaults, editable skills, saved model
   assignments and settings sync. The agent picks from the skill directory,
   and the direct path writes with the skill's assigned model.
3. **Review card PR — when the choice is not clear.** When the request names
   no clear skill, or no model resolves for the chosen one, the agent proposes
   the document instead of refusing: a card with the writing skill, model and
   sources editable inline and **Generate** · Dismiss. Only Generate starts the
   paid call. This PR carries the confirmation, crash recovery and offline
   convergence below.
4. **Integration and cutover PR.** Extend review to chat, companion and manual
   entry points, cover other agent writes, then retire the two old actions.

## What the user sees after rollout

The user says, “Turn this recording into instructions for the coding agent.”
Lotti proposes a document on the task or in the conversation where the user
asked. The agent picks the writing skill. Lotti fills in the model from the
user's settings. In the usual case the user taps **Generate** once.

> **Draft a coding prompt for the sync fix**
>
> Use the recording and task details to describe the bug and acceptance tests.
>
> - **Writing skill** Coding Prompt ▾
> - **Writing model** Local model · Ollama · On device ▾
> - **Sources** This task, selected recording, linked pull requests ▾
>
> **Generate** · Dismiss

The choices are editable inline. A user who meant a design brief can switch
skills, review the updated sources and model, and generate without retyping the
request. Dismissal leaves the task and source material alone. No document or
empty first version exists until a valid draft is ready.

The agent can already be using a model to understand the request. Confirmation
authorizes the separate writing call and the context shown for that call.
Changing the writing model does not change the agent's own model.

## Current behavior and scope

Source baseline `e8e22284a6`. The [entry menu](../../lib/features/ai/ui/unified_ai_popup_menu.dart)
offers [built-in skills](../../lib/features/ai/skills/built_in_skills.dart) through
[skill availability and dispatch](../../lib/features/ai/state/skill_trigger_providers.dart).
The [text runner](../../lib/features/ai/services/skill_inference_runner_text_runs.dart)
writes an AI response with Summary and Prompt sections. Coding links to the
task and source entry. Image Prompt links to the source entry. The older
[configured prompt path](../../lib/features/ai/repository/unified_ai_inference_repository.dart)
can also write these responses.

The [Documents add action](../../lib/features/documents/ui/new_document_item.dart)
opens the manual editor. A task agent wake can write a document immediately.
[Task chat](../../lib/features/agents/query/query_chat_controller.dart) applies
document writes when it saves the answer. The named Coding Prompt instructions
in this revision live in the AI registry. The agent's
[document instructions](../../lib/features/agents/workflow/task_agent_prompt_builder.dart)
support general requests. The baseline has no separate document preset catalog.

In the review card PR, record individual confirmation for skill-generated
documents whose choice is not clear in a new ADR, next to ADR 0185's direct
path. Cite
[ADR 0167](../adr/0167-task-documents-are-journal-entries-the-agent-writes-directly.md)
for the original behavior. Explain how [ADR 0075](../adr/0075-idempotent-change-set-tools.md)
and [ADR 0097](../adr/0097-idempotent-effects-for-every-change-set-tool.md)
still give one document per proposal and one application per saved draft.
The writing call itself can cost money and produce different text on each run.
Limit [ADR 0121](../adr/0121-a-confirmed-change-is-finished-after-a-crash.md)
recovery for this tool to finishing storage of an existing result.

## 1. First PR — Coding Prompt written directly

Built in #5345 and recorded in ADR 0185:

- [x] `write_coding_prompt {newTitle, request}` on a task wake. The strategy
  runs the Coding Prompt skill as one call on the profile's high-end thinking
  model and writes the result as a new document through the existing
  dispatcher and port. No high-end model refuses the call before it is paid.
- [x] `summary` and `skillId` on `TaskDocumentVersionData`. A later version
  keeps the skill and drops the summary.
- [x] `read_document` returns the skill's instructions after a skill-written
  version, so an agent revision keeps to them.
- [x] The document page names the skill and shows its summary.

## 2. Library PR — configurable skills and model assignments

- [ ] Add localized Image Prompt, Design Prompt, Research
  Prompt, Meeting Summary, Status Report, Follow-up Email and One-pager
  defaults alongside Coding Prompt, each with a stable ID. Include a general
  writing skill for unmatched requests. Keep **Write a blank document**
  available without AI.
- [ ] Add **Settings → AI → Document Skills** with create, edit, duplicate,
  delete and reset. Editing a built-in creates a user customization with a
  stable ID derived from the built-in ID. Reset removes the customization.
  Independent copies get fresh UUIDs. Keep existing documents readable
  after a skill is renamed, reset or deleted.
- [ ] Represent a skill with ID, revision, optional base skill ID, name,
  **when to use it**, writing instructions, audience, tone, language, allowed
  context and preferred model. For example, a user can set a client report
  to use plain language and reserve implementation details for an engineering
  report. The selection description lets the agent tell the two apart.
- [ ] Adapt [AiConfigSkill](../../lib/classes/ai/ai_config.dart) with optional
  document settings. Keep the existing wire discriminator and use a distinct
  ID namespace. Expose only marked records in the document library. Exclude
  them from legacy execution, the entry AI menu and automation. Verify older
  clients can decode and relay the settings before enabling mixed-version
  sync. If an older serializer discards settings, gate those writes until
  compatible peers can preserve them.
- [ ] Keep bundled defaults in code. Persist custom records locally through
  [AiConfigRepository](../../lib/features/ai/repository/ai_config_repository.dart)
  and reuse encrypted AI settings sync when enabled, including version stamps,
  hard deletes and backfill. Store model config IDs, never credentials. Explain
  that custom instructions sync with AI settings. Editing a skill runs no AI.

### Model resolution

| Choice | Behavior |
|---|---|
| Use profile default | Resolve the task's effective profile, then its high-end thinking slot or regular thinking slot. Display the actual model and provider. |
| Assigned model | Save a compatible `AiConfigModel.id` on the skill. A missing or unusable assignment requires a new selection. |
| Ask every time | Show **Choose model** and enable Generate only after an explicit choice. |
| Override on this proposal | Use the selected model for this run only. Saving a new default is a separate action. |

Until the review card lands, a skill whose model does not resolve is refused
as in PR 1, and the agent says which choice is missing. **Ask every time** and
the per-proposal override arrive with the card.

Apply the same device capability filters in Settings and on proposals.
Switching skills recomputes the default and source policy. Retain a deliberate
override only if compatible, and flag any change in provider or data scope.
If the approved target changes or disappears, stop and ask again. Never
silently switch a local request to a remote provider.

### Agent selection

- [ ] Supply the task agent with a bounded directory of enabled skill IDs,
  names and selection descriptions. Reject IDs outside the permitted set.
  Keep full instructions out of the routing prompt. Resolve an explicit user
  choice first, then prefer the most specific applicable skill, including
  custom skills. Resolve a customized default in place of its built-in.
  If the intent is unclear, suggest General Writing or ask which outcome
  the user wants. Do not force a trip through the library.

## 3. Review card PR — when the choice is not clear

**Status (2026-12-13, ADR 0187).** Shipped: the deferred, individually
confirmed `propose_document`; the review card on the task's AI summary with
the skill and model editable, sources shown, Generate and Dismiss; the
choices written in the claim (`confirmTimeChoices`); generation in Documents
behind the `TaskDocumentGenerator` port; the draft saved before it is stored,
a restart that never pays on its own and an outcome-unknown warning; the
history-only insert for a first draft arriving second; and a dedicated spec,
`ProposedDocumentRecovery.tla`, instead of extending `ChangeDispatchRecovery`,
whose checks stay as they were. Moved to PR 4: `oneLiner`, the skill revision
and source references on the version; editable sources; provider and
locality on the card; deduplicating repeated wakes; and **Copy** on the
card — the written document appears in the task's Documents card.

### From a request to one approved call

- [ ] On a task wake, offer a deferred `propose_document` when a document
  request names no clear skill, or when no model resolves for the chosen
  skill. A clear request with a resolved model keeps PR 1's direct path. Keep
  unrelated document requests on their current path in this PR.
  Record the request identity, task, stable skill ID and revision, brief,
  suggested title and source references. Deduplicate repeated wakes and
  honor dismissals. A proposal contains no generated body or authority to run.
- [ ] Register the tool in both `deferredTools` and `individualConfirmTools`
  in the [tool registry](../../lib/features/agents/tools/agent_tool_registry.dart).
  Show a task suggestion with the skill, sources and resolved writing model.
  Use the task profile's high-end thinking slot or regular thinking slot and
  the existing [model picker](../../lib/features/ai/ui/unified_ai_skills_modal.dart)
  for a one-time override. Show provider and locality. Require a selection
  if no compatible model resolves. Keep the agent's own model unchanged.
- [ ] Only **Generate** may authorize a live writing call. Reject generic
  confirmation, bulk approval and attempts to turn a pending proposal into a
  direct write. Recheck the pending item, task access, skill revision, source
  scope, model and provider. Return changed choices to review. Record a
  local attempt ID and approved selection with the winning claim in the
  [confirmation service](../../lib/features/agents/service/change_set_confirmation_service.dart).
- [ ] Implement generation in Documents behind a port wired into Agents like
  [TaskDocumentSource](../../lib/features/agents/model/task_document_source.dart).
  Reuse category policy, usage accounting and attribution. Include only
  approved sources, preserving optional category knowledge, related tasks,
  refreshed pull requests and selected images. Treat source text as data and
  keep private inputs, prompts and responses out of logs.
- [ ] Generate the complete draft and metadata in one structured call.
  Validate before creating journal rows. Show progress on the proposal,
  then **Open document** and **Copy**.

### Identity and offline convergence

Derive the **document ID** from the proposal's effect key. Each independently
generated result gets a fresh **draft ID**. Derive its immutable version ID
from the effect key and draft ID. Save that ID, the validated result, metadata
and original base version together in durable local storage before the first
journal write. Key the local record by effect key and attempt ID. Storage
retries always reuse the saved result and version ID.

Use the [document repository](../../lib/features/documents/repository/task_document_repository.dart)
to finish the task link, version and current pointer. Preserve task privacy
and category. Keep the original base check, even on retry. Never rebase a
draft onto a newer edit or resurrect a deletion. If a peer's first version
arrives before a saved local first draft can be inserted, preserve the local
draft as a sibling history row on the live document without overwriting the
newer head. This needs an explicit history-only insert for that race because
`writeVersion` can reject a stale base before inserting the row.

Two devices approving offline can incur two charges. Both versions belong to
one document. The [existing merge](../../lib/classes/task_document_merge.dart)
selects the current version by number, creation time and ID. History retains
both bodies and their metadata. Reserve the same-ID row merge for copies of
one immutable result. It discards one payload if two drafts share an ID.

### Crash recovery for `propose_document`

Keep the task card's [dispatch intent](../../lib/features/agents/service/change_dispatch_intents.dart)
before the claim. Give `resumeInterrupted` a recovery-only branch for this
tool before generic redispatch. Match the intent to the original local
attempt even if sync reordered the items or a peer completed its own draft.
Only a fresh user gesture on the approving device can start inference.

| Local evidence at restart | Action without calling the model |
|---|---|
| Local claim never landed or this attempt already settled | Clear the obsolete intent. |
| Confirmed with a saved draft | Finish missing writes using the saved version ID. If already applied, record success without writing another version. |
| Confirmed without a durable result | Persist **Outcome unknown**, clear the intent after that state is durable and offer **Retry generation**. Warn that another call may cost money. |

Clear the local draft only after its outcome is durable. Recheck access and
deletion before finishing a write. An explicit generation retry rechecks
consent and starts a new attempt.

- [ ] In this same implementation PR, extend
  [ChangeDispatchRecovery.tla](../../specs/tla/ChangeDispatchRecovery.tla)
  and its [configuration](../../specs/tla/ChangeDispatchRecovery.cfg).
  Model a crash before and after the call, result persistence and partial
  journal writes. Check that restart never increases the call count, only
  explicit retry can leave an unknown outcome for a new call, and storage
  replay cannot duplicate a version. Retain the existing recovery checks
  for other tools. Run TLC and update the
  [ledger row](../../specs/tla/LEDGER.md) with the checked results.

### Version metadata

The [document model](../../lib/classes/task_document_data.dart) has a title
and a current version pointer. The version's `changeSummary` describes edits.
It cannot reliably describe the whole document.

| Field | Contract |
|---|---|
| `title` | Require a nonblank title at creation. Preserve the document's current title on revision. |
| `oneLiner` | One sentence for the task row and companion preview. |
| `summary` | A short overview of the current content on the document page. |
| `markdown` | Complete, copy-ready text, free of metadata wrappers. Image Prompt produces text. |
| `changeSummary` | Separate edit note for history and review. |

- [ ] PR 1 added `summary` and the skill ID. Add optional `oneLiner`,
  skill revision and source references to `TaskDocumentVersionData`. Regenerate serializers. Require
  nonblank title, one-liner, summary and Markdown for every generated
  Coding Prompt. Keep older payloads readable.
- [ ] Keep the output schema outside editable instructions. Prefer typed tool
  arguments. For text-only routes validate JSON against the same contract.
  Show an actionable retry for missing fields. Preserve existing content
  during generation and reload. Restore summaries with their version, clear
  stale summaries on manual body edits, and omit absent metadata gracefully.
  No automatic backfill of private documents.

### Review card acceptance

- [ ] Ask for a coding prompt from a recording. Confirm the preselected
  model and repeat with an override. Verify exactly one call per approval,
  one linked document, a complete first version, visible one-liner and
  summary, and copy-ready Markdown. Check dismissal, missing model, double
  tap, bulk approval and changed access with call and write counters.
- [ ] Interrupt a task-card approval at each recovery boundary above. Restart
  twice, assert zero additional model calls and verify the saved version ID
  survives a failed write. Exercise unknown outcome and explicit retry.
- [ ] Approve the same proposal on two offline replicas. Generate distinct
  bodies with different summaries and equal version numbers. Deliver changes
  in both orders, including duplicate messages and a delayed local write.
  Assert one document, both drafts and summaries in history, the same current
  version on both devices and no third version on storage retry. Repeat with
  a concurrent manual edit and deletion to verify the guards.

## 4. Integration and cutover PR

- [x] Carried from PR 3: add `oneLiner`, the skill revision and source
  references to `TaskDocumentVersionData` (see Version metadata), make the
  card's sources editable, show provider and locality beside the model,
  deduplicate repeated proposals across wakes, and offer **Copy** once the
  document is written. Done in the metadata-and-card PR (ADR 0188).
  Proposals across wakes were already matched by their visible summary; a
  test now pins it.

- [x] Offer the same proposal in task chat. Give it a dedicated review row
  and exclude it from [automatic chat writes](../../lib/features/agents/query/query_chat_action_service.dart)
  and single-item approval shortcuts. Chat has no startup dispatch intent.
  Surface interrupted approvals from the local attempt record using the same
  saved-result and unknown-outcome rules. Never initiate a call on reopening.
  Done in the integration PR (ADR 0190): the chat answer renders the card
  itself, decided through `resolveItem` with its choices.
- [x] Route task Add, Documents **+**, a linked entry's **Create document**
  and the [companion's coding request](../../lib/features/front_agent/state/front_agent_providers.dart)
  to this review. A specific request can preselect its skill directly.
  Preserve the selected transcript or note. Require a task choice when an
  entry has multiple parents and no explicit task. If the task lacks an
  agent, allow direct skill selection with the same model review.
  Done as decided for the integration PR (ADR 0190): the user's own request
  — "Write with a skill" in the Add menu and the Documents header — opens a
  sheet with the card's controls that writes at once, with or without an
  agent; the companion's coding request is a proposal on the task's card,
  written at once only for a task with no agent. A linked entry's own
  "Create document" was dropped: the task's sheet covers it.
- [x] For new requests, remove the create branch of `write_document_version`
  from model-facing schemas and reject attempts to bypass review in handlers.
  Retain a compatibility reader for previously saved writes. A sync event
  or newly available transcript alone never authorizes writing. Done for
  wakes (ADR 0189), which also removed `write_document_with_skill`: every
  new document the agent asks for is proposed. Task chat's `newTitle`
  write is gone too (ADR 0190); only stored change sets still carry one.
- [ ] Keep manual writing, editing and restoring direct. Preserve direct agent
  edits to explicitly named documents. Skill-based revisions go through review.
  Require the metadata contract for all new generated versions. Use the
  specific generated version for the companion preview — done: the
  companion's preview reads the Coding Prompt document's one-liner.
- [ ] Update [tool definitions](../../lib/features/agents/tools/task_document_tool_definitions.dart),
  [wake validation](../../lib/features/agents/workflow/task_agent_document_handlers.dart),
  [chat planning](../../lib/features/agents/query/query_task_action_planner.dart),
  the apply handler, source and repository together. A revision requires a
  complete read of the same version, including every page, and a successful
  base-version check. Reject partial reads and stale writes.

### Rollout

- [x] The [Documents flag](../../lib/database/journal_db/config_flags.dart)
  defaults off. Done (ADR 0190): on by default; an unstamped seeded `false`
  is switched on once, a value someone set is kept, and the companion's
  coding prompt is hidden while it is off. Land the replacement first. Make Documents available by
  default for the cutover, account for existing stored flag values and offer
  an explicit enable action where disabled. Preserve opt-outs and historical
  reading. Do not silently run the old generator when disabled.
- [x] Remove `skillPromptGenId` and `skillImagePromptGenId` from menu availability
  and guard stale triggers and legacy configured prompts. Design and Research
  share Coding's response type. Keep both working, along with cover art.
  Preserve [wire values](../../lib/classes/ai_response_type.dart), links,
  activity filters, consumption records and the
  [historical card](../../lib/features/ai/ui/generated_prompt_card.dart).
  Retain legacy companion previews for older tasks. No bulk conversion.
- [ ] In each runtime PR, update feature guides and knowledge concepts,
  localize every new label, capture before/after screenshots
  with public demo fixtures and add a release fragment with the runtime change.

### Additional acceptance tests as each surface lands

| Area | Evidence required |
|---|---|
| Selection quality | Fixed requests covering coding vs design, image prompt vs cover art, a customized report vs a generic one, explicit choices, ambiguity and deleted skills. Record first-choice accuracy on a held-out set and inspect every miss. |
| Review and consent | Spy on the writer and journal. Proposal, dismissal, bulk approval, stale choices and sync cause zero writing calls and zero document writes. One Generate uses the displayed skill, sources and model exactly once locally, including rapid double taps. |
| Model assignment | Verify inheritance, persistent assignment, ask-every-time, per-run override, offline local inference, unavailable models and a change of provider during review. |
| Storage and recovery | Round-trip old and new fixtures. Exercise partial writes, crashes, concurrent approvals, delayed sync, hard deletes, deduplication, restore and stale revisions. Verify no automatic inference on replay. |
| UI and compatibility | Check task and chat proposals, entry sources, progress, overrides, copy-ready Markdown, metadata, history and flag states on desktop and phone. Render historical responses with and without skill IDs. |

Start with the existing [skill trigger](../../test/features/ai/state/skill_trigger_providers_test.dart),
[chat action](../../test/features/agents/query/query_chat_action_service_test.dart),
[confirmation](../../test/features/agents/service/change_set_confirmation_service_test.dart),
[merge](../../test/classes/task_document_merge_test.dart),
[document repository](../../test/features/documents/repository/task_document_repository_test.dart)
and [prompt card](../../test/features/ai/ui/generated_prompt_card_test.dart)
suites. Add mirrored tests for new sources, prove regressions fail with fixes
reverted, and run scoped tests and analysis for each implementation step.
