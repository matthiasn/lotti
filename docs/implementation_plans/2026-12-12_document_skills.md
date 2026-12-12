# Agent-selected document skills

**Proposed · 12 December 2026** · Implementation plan only

## What the user sees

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
support general requests. No separate document preset catalog was found here.
Reconcile any intervening presets with the catalog below before shipping.

This plan changes the immediate-write decision in
[ADR 0167](../adr/0167-task-documents-are-journal-entries-the-agent-writes-directly.md)
for **new AI-generated documents**. Keep manual writing, editing and restoring
direct. Preserve the existing flow for an explicit edit to a named document.
An edit requested through the new skill workflow uses the same confirmation
as creation. Keep all generated versions subject to the metadata contract.

## 1. Build the library and assign writing models

- [ ] Ship localized Coding Prompt, Image Prompt, Design Prompt, Research
  Prompt, Meeting Summary, Status Report, Follow-up Email and One-pager
  defaults with stable IDs. Include a general writing skill for unmatched
  requests. Keep **Write a blank document** available without AI.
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

Reuse the [model picker](../../lib/features/ai/ui/unified_ai_skills_modal.dart)
and device capability filters. Show provider and locality before confirmation.
Switching skills recomputes the default and source policy. Retain a deliberate
override only if compatible, and flag any change in provider or data scope.
If the approved target changes or disappears, stop and ask again. Never
silently switch a local request to a remote provider.

## 2. Let the agent propose a skill

- [ ] Offer a deferred `propose_document` tool in task wakes and chat. Supply
  a bounded directory of enabled skill IDs, names and selection descriptions.
  Keep full instructions out of the routing prompt. Resolve an explicit user
  choice first, then prefer the most specific applicable skill, including
  custom skills. Resolve a customized default in place of its built-in.
  If the intent is unclear, suggest General Writing or ask which outcome
  the user wants. Do not force a trip through the library.
- [ ] Record the request identity, task, proposed skill ID and revision,
  short brief, suggested title, source references and optional revision
  target. Validate IDs against the authorized task and available catalog.
  The agent cannot supply approval, a provider endpoint or arbitrary file
  paths. A proposal contains no generated body. Deduplicate repeat wakes
  by request identity and honor dismissals.
- [ ] Route task Add, Documents **+**, a linked entry's **Create document**
  and the [companion's coding request](../../lib/features/front_agent/state/front_agent_providers.dart)
  to this review. A specific request can preselect its skill directly.
  Preserve the selected transcript or note. Require a task choice when an
  entry has multiple parents and no explicit task. If the task lacks an
  agent, allow direct skill selection with the same model review.
- [ ] For new requests, remove the create branch of `write_document_version`
  from model-facing schemas and reject attempts to bypass review in handlers.
  Retain a compatibility reader for previously saved writes. Preserve the
  revision-only path for explicitly named documents. A sync event or newly
  available transcript alone never authorizes writing.

## 3. Confirm once, then generate

1. Register the proposal in both `deferredTools` and `individualConfirmTools`
   in the [tool registry](../../lib/features/agents/tools/agent_tool_registry.dart).
   Give it a dedicated review row in task suggestions and chat. Exclude it
   from bulk approval, generic single-item shortcuts and
   [automatic chat writes](../../lib/features/agents/query/query_chat_action_service.dart).
   Enforce that rule at dispatch even when the UI is bypassed.
2. Keep the proposed values separate from the user's final selections. On
   **Generate**, recheck the pending item, task access, selected skill revision,
   sources, model capabilities and target version. Persist the approved
   selection with the claim in the
   [confirmation service](../../lib/features/agents/service/change_set_confirmation_service.dart).
   A stale proposal must return to review without spending tokens.
3. Implement a generation service in Documents and expose a port to Agents
   through app wiring, following [TaskDocumentSource](../../lib/features/agents/model/task_document_source.dart).
   Reuse profile resolution, category policy, usage accounting and attribution.
   Include only authorized sources the user saw. Preserve optional coding
   context such as category knowledge, related tasks, refreshed pull requests
   and selected images. Treat source text as data. Keep prompts, private
   content and model responses out of logs.
4. Generate the complete draft and metadata in one structured call. Validate
   before creating any rows. Persist through the
   [document repository](../../lib/features/documents/repository/task_document_repository.dart)
   using IDs derived from the proposal's effect key. Preserve task privacy,
   category and version history. Recover a partial first write without
   duplicating the document or overwriting someone else's edit.
5. Show progress on the proposal, then **Open document** and **Copy**.
   Use the generated version's identity for the companion preview. A retry
   after a storage failure should reuse a saved result. Never replay a
   potentially billed call on sync or startup. If its outcome is unknown,
   require an explicit retry. The existing claim is device-local. Two offline
   approvals can still spend twice. Test convergence separately from billing
   and avoid promising cross-device exactly-once inference.

## 4. Keep metadata with the text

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

- [ ] Add optional `oneLiner`, `summary`, skill ID, revision and source
  references to `TaskDocumentVersionData`. Regenerate serializers. Require
  nonblank content metadata on new generated writes through both the skill
  service and existing agent revisions. Keep older payloads readable.
- [ ] Update [tool definitions](../../lib/features/agents/tools/task_document_tool_definitions.dart),
  [wake validation](../../lib/features/agents/workflow/task_agent_document_handlers.dart),
  [chat planning](../../lib/features/agents/query/query_task_action_planner.dart),
  the apply handler, source and repository together. A revision requires a
  complete read of the same version, including every page, and a successful
  base-version check. Reject partial reads and stale writes.
- [ ] Keep the output schema outside editable instructions. Prefer typed tool
  arguments. For text-only routes validate JSON against the same contract.
  Show an actionable retry for missing fields. Preserve existing content
  during generation and reload. Restore summaries with their version, clear
  stale summaries on manual body edits, and omit absent metadata gracefully.
  No automatic backfill of private documents.

## 5. Cut over and verify

- [ ] The [Documents flag](../../lib/database/journal_db/config_flags.dart)
  defaults off. Land the replacement first. Make Documents available by
  default for the cutover, account for existing stored flag values and offer
  an explicit enable action where disabled. Preserve opt-outs and historical
  reading. Do not silently run the old generator when disabled.
- [ ] Remove `skillPromptGenId` and `skillImagePromptGenId` from menu availability
  and guard stale triggers and legacy configured prompts. Design and Research
  share Coding's response type. Keep both working, along with cover art.
  Preserve [wire values](../../lib/classes/ai_response_type.dart), links,
  activity filters, consumption records and the
  [historical card](../../lib/features/ai/ui/generated_prompt_card.dart).
  Retain legacy companion previews for older tasks. No bulk conversion.
- [ ] Record the consent change in a new ADR. Update feature guides and
  knowledge concepts, localize every new label, capture before/after screenshots
  with public demo fixtures and add a release fragment with the runtime change.

### Acceptance tests for the implementation PRs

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
[document repository](../../test/features/documents/repository/task_document_repository_test.dart)
and [prompt card](../../test/features/ai/ui/generated_prompt_card_test.dart)
suites. Add mirrored tests for new sources, prove regressions fail with fixes
reverted, and run scoped tests and analysis for each implementation step.
