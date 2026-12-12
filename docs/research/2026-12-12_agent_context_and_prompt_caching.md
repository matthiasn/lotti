# Agent context engineering and prompt caching in Lotti

12 December 2026 · [Reviewed revision `8a11c0d6d9`](https://github.com/matthiasn/lotti/tree/8a11c0d6d9db433100e3ceaf3426ce69aff9d083)

## Executive summary

Preserve the task agent's append-only memory and stable prompt ordering. Start
by fixing missing cache telemetry, moving the goal agent's clock to the end of
its facts, and bounding project context. These changes address confirmed
problems and give the team a way to evaluate more speculative changes to tool
selection, retrieval and provider routing.

This review extends the [November task-agent cache study](2026-11-08_task_agent_prompt_cache.md).
That study observed 411,904 cached tokens out of 643,724 input tokens across
eight executor rows on one Mistral-hosted model. The resulting 64% includes
later turns within each wake. It cannot tell us whether a new wake reused the
previous wake's history. The current task path already implements the study's
Mistral routing key, movement of labels and corrections behind the log, and
per-wake prompt fingerprint. The open question is which changes pay off
across agents, providers and intervals between requests.

**Evidence and limits.** This is a read-only source audit, a comparison with
research published between 12 June and 12 December 2026, and two synthetic
serialization experiments. The review used no private journal data or live
inference calls. Byte counts describe prompt construction. Actual cache hits,
latency, cost and model quality require the [benchmark below](#benchmark-design).
The impact rankings are estimates.

## Current architecture

A wake is one execution of an agent. It can involve several provider requests.
Each new task wake starts a fresh conversation and reconstructs the durable
context. Within the wake the conversation grows as the model calls tools.
Across wakes, reuse depends on rebuilding a compatible prefix and the serving
system retaining it.

```mermaid
flowchart TD
    A[Changes, schedules, chat or manual requests] --> B[WakeOrchestrator]
    B --> C[wireWakeExecutor]
    C --> D{Agent kind}
    D --> E[Task and project workflows]
    D --> F[Daily OS and other registered workflows]
    D --> G[Event and improver workflows]
    E --> H[Capture source versions]
    F -->|Daily OS| H
    H --> I[AgentWakeMemory and AgentLogCompactor]
    I --> J[System prompt, user context and tools]
    F -->|Specialist facts| J
    G --> J
    J --> K[ConversationRepository]
    K --> L[CloudInferenceWrapper and provider adapter]
    L --> M{Tool calls}
    M -->|Continue| N[Strategy, executor and tool results]
    N --> K
    M -->|Complete| O[Reports, observations, proposals and usage]
```

[WakeOrchestrator](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/wake/wake_orchestrator.dart) and
[`wireWakeExecutor`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/state/agent_wiring.dart#L50-L205)
route the identity, run key, trigger tokens and thread ID. Feature-owned
runners are registered by agent kind. Query chat follows a separate request
path. The diagram shows the shared conversation flow and omits auxiliary
one-shot calls such as summarization.

### Task wake preparation

[`TaskAgentExecute.executeImpl`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_execute.dart#L30-L320)
resolves state and the active task, renders linked sources, captures their
versions, resolves the template and optional soul, then uses
`ProfileResolver.resolveDetailed` to select the model and provider. It checks
for unchanged input before paying for compaction or inference.

[`taskWakeInputFingerprint`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_wake_input_fingerprint.dart)
hashes task state without ticking time spent, sorted rendered sources, sorted
link IDs, category knowledge, template and soul versions, and model ID.
Neighboring reports and pull request status are deliberately excluded.
[`_recordInputFingerprint`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_execute.dart#L919-L966)
skips a matching subscription wake. Manual, scheduled, creation and
transcription wakes still run. This saves an entire inference cycle and has
different semantics from a provider cache hit.

The workflow then reads the proposal ledger, adds resolved decisions to the
memory view, assembles the log, reads report state and observations, and
loads task details, parent project, neighboring tasks, category knowledge,
pull requests and documents concurrently. It checks attention claims and
report fact drift before rendering the prompts.

### System instructions and tool schemas

[`TaskAgentPromptBuilder.buildSystemPrompt`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_prompt_builder.dart#L23-L103)
orders the standard prompt as follows.

1. Core role and built-in report directive, where applicable.
2. Category-knowledge, project-context and remaining scaffold instructions.
3. Optional soul voice, tone, coaching and anti-sycophancy rules.
4. Operational directives or the legacy combined personality and directives.
5. Model-specific evidence guidance and any custom report directive.

The [compact variant](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_prompt_builder.dart#L177-L234)
uses a shorter core, category and document guidance, personality and directives,
then the built-in report contract where applicable, evidence guidance and any
custom report directive. [`TaskAgentEvidenceSynthesis`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_evidence_synthesis.dart#L256-L268)
selects it for specific Qwen, DeepSeek, GLM and Mistral model IDs. The main
execution temperature is 0.0 on this path and 0.3 otherwise. Other agent kinds
share [`composeAgentSystemPrompt`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/agent_system_prompt.dart)
where appropriate.

[`taskAgentToolList`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/tools/task_agent_tool_definitions.dart#L17-L27)
orders field, checklist, linking, project, pull request, document, time,
planning and memory-search tools. [`buildToolDefinitions`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_context_builder.dart#L478-L509)
preserves registry order while filtering and adapting function descriptions
and report parameters. Tools are separate request fields. The provider
determines their position in its internal token sequence.

[`visibleTaskAgentToolNames`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/tools/task_agent_tool_gate.dart)
depends on wake facts. [`narrowToolSurface` defaults to false](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_workflow.dart#L140-L164).
Even then, [availability checks](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_execute.dart#L372-L418)
cover repository access, linked pull requests, related-task search, linked
tasks, documents and folded history. Additional narrowing can depend on
checklists, time records, labels, proposals, attention and projects.

### User message in exact rendering order

[`TaskAgentContextBuilder.buildUserMessage`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_context_builder.dart#L510-L820)
omits empty optional sections. This table describes the captured-log path,
including wakes before the first summary fold.

| Order | Section | Format and expected change |
|---|---|---|
| 1 | Category knowledge | Trimmed Markdown brief, stable until edited |
| 2 | Task log | Earlier summary and append-only event lines between folds |
| 3 | Parent project | Fenced JSON with metadata, report author, date, one-liner and TLDR |
| 4 | Candidate projects | Guidance and fenced JSON for eligible unassigned tasks |
| 5 | Linked tasks | Bounded JSON directory, relationships and report one-liners |
| 6 | Pull requests | Refreshed external state |
| 7 | Documents | Directory with IDs, titles, versions and deletion information |
| 8 | Current task | Compact Markdown with live state and checklist |
| 9–10 | Labels and corrections | Available labels and recent checklist-title examples |
| 11–13 | Timer, editable entries and status | Current time evidence and conditional guidance |
| 14–15 | Attention and unmet requests | Fenced claim JSON and conditional text |
| 16 | Prior critical observations | Self-review reminders for notes absent from the verbatim tail |
| 17–18 | Report policy and changed entities | First or existing report, factual drift and sorted trigger IDs |
| 19–20 | Open proposal guard and closing instruction | Pending fingerprints and summaries, then final instruction |

The task's own previous report prose is withheld. Repeating an earlier
interpretation as evidence can reinforce mistakes. Resolved verdicts appear
as log events. Pending details appear once near the final instruction.

**Fallback.** When no usable captured log is available, the builder puts a
four-space-indented task JSON object with inline log entries immediately after
category knowledge. It omits the later Markdown state, restores the proposal
ledger after status guidance and emits a chronological agent journal after
critical reminders. This puts mutable facts ahead of history. A failed fold
can still use the existing log if assembly succeeds. Track fallback and fold
failure separately.

### State, evidence and retrieval

- [`AiInputRepository.generate`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/ai_input_repository.dart#L104-L242)
  reads linked entries and shown checklist items. [`renderTaskStateMarkdown`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/utils/task_state_markdown.dart)
  writes title, status, priority, estimate, time spent, creation and due dates,
  language, labels, suppressed IDs and checklist rows. Rows preserve item IDs,
  completion, attribution, approval and archival information where available.
- [`renderTaskSources`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_source_renderer.dart)
  captures text, edited audio text or the latest transcript, image notes and
  separate image analyses. It excludes a running timer's changing duration.
  [`renderCompactedSourceLine`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/projection/compaction_summary.dart#L148-L217)
  normalizes whitespace and includes source date, ID, type, optional model and
  image reference, edit marker and useful duration. Edits append evidence.
- [`LinkedTaskDirectory`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/linked_task_directory.dart)
  admits at most 30 rows and 12,000 Dart string code units. Titles and one-liners
  are clipped at 160 and 240. Admission favors open, newer tasks and breaks
  ties by ID. Selected rows retain input order. Each direction includes
  identity, status and date, priority, estimate, tracked time, creation date,
  labels, language, relationship and report metadata where available.
- [`RelatedTaskLookup`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/related_task_lookup.dart#L45-L187)
  limits semantic search to five results and a 300-character query.
  `get_task_tldr` and `get_task_report` accept listed or newly found IDs.
  Search excludes private tasks and detailed reads refuse private reports.
  [Document text](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_document_context.dart#L57-L69)
  enters on demand via `read_document`.

### Memory and budget lifecycle

[`AgentWakeMemory`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/agent_wake_memory.dart) coordinates
capture and [`AgentLogCompactor.compactAndAssemble`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/sync/agent_log_compactor.dart#L506-L660).
The compactor estimates the uncovered tail from serialized event content.
It reuses the loaded view if no fold occurs. After a successful fold it
re-projects the checkpoint and any concurrent synced input.

```mermaid
flowchart TD
    A[Resolve checkpoint and visible tail] --> B{Tail over budget}
    B -->|No| C[Render summary and verbatim tail]
    B -->|Yes| D[Select oldest resolved prefix down to retain target]
    D --> E[Summarize in batches]
    E --> F{Accepted}
    F -->|Yes| G[Persist new checkpoint and re-project]
    G --> C
    F -->|No| H[Reassemble existing history]
    H --> C
```

| Control | Reviewed value |
|---|---:|
| Default uncovered-tail trigger / retain target | 50,000 / 20,000 estimated tokens |
| Summary input batch target / maximum completion | 12,000 / 8,000 tokens |
| Freeze open summary section | Above 600 words |
| Frozen sections shown | Approximately 3,000 tokens, newest always retained, plus open section |
| Task observations / attention claims / correction examples | 20 / 20 / 50 |
| Resolved decisions read | 500 |
| Agent configuration default / manager history size | 10 turns per wake / 100 messages |

[Summary sections](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/projection/summary_sections.dart) freeze older
prose and rewrite only the open section. Older material remains searchable.
[`AgentLogLlmSummarizer`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/service/agent_log_llm_summarizer.dart)
rejects empty or cut-off results and checks for drastic shrinkage. The
compactor stops folding before an unresolved payload gap. A checkpoint change
or late synced event can legitimately change a reusable prefix.

These limits leave roughly 30,000 estimated tokens of growth between ordinary
folds. [`TextChunker.estimateTokens`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/service/text_chunker.dart#L70-L96)
uses 1.3 tokens per whitespace-delimited word with special handling for
whitespace-free input. Neither that estimate nor a tail threshold guarantees
that the full request fits the model window.

### Conversation and persistence

[`ConversationRepository.sendMessage`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/conversation/conversation_repository.dart#L241-L608)
resends the current history, selects tools for the turn, receives streamed
text and calls, strips earlier thinking blocks from persisted assistant text,
executes the strategy and appends tool results and continuation messages.
[`ConversationManager`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/conversation/conversation_manager.dart#L152-L211)
normalizes null assistant content and trims oversized histories on user
append, retaining the initial system message and a valid user-led tail.

A [forced report retry](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_workflow.dart#L305-L379)
restricts tools to `update_report` so a provider ignoring forced selection
cannot repeat a mutation. The [report editor](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_report_editor.dart#L126-L190)
opens a separate conversation with language, material task state, draft,
directive and optional repair details in JSON. Account for these passes
separately from ordinary continuations.

[`_persistWakePrompts`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_execute_setup.dart#L46-L140)
content-addresses the system prompt. For captured logs it stores the user
message head and tail, summary ID and last visible event position.
[`WakePromptReconstructor`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/service/wake_prompt_reconstructor.dart)
rebuilds the inspection view. This reduces storage and sync traffic. The
provider still receives the assembled conversation.

## Other agent paths

| Workflow | User context in rendering order | Reuse implications |
|---|---|---|
| [Project](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/project_agent_context_builder.dart#L148-L249) | Project log → project facts → linked tasks → previous report → fallback entries and observations → sorted triggers → proposal guard | Log leads. Every linked task and the complete previous report can still be expensive. Fallback shows up to 50 project entries. |
| [Event](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/event_agent_context_builder.dart#L115-L162) | Event facts and note → linked people, photos, notes, voice memos and tasks → previous recap → observations → sorted triggers | Early status or title edits precede linked evidence. |
| [Daily OS](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/daily_os_next/agents/workflow/day_agent_context_builder.dart#L67-L237) | Day ID and plan date → knowledge index → directive → log → up to 32 entries → attention → scoped knowledge → recent days and week ahead → capture, drafting, refine or chat → recent weeks and digest → fallback observations → sorted triggers → planning window → clock | Tagged text and JSON preserve a common day prefix within a mode. System instructions and tools change across modes. |
| [Goal](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/goals/workflow/goal_facts_renderer.dart#L149-L307) | Clock → language → goal and criteria → charter and knowledge → evaluation and signals → reporting and ads → tone → unanswered messages and dialogue → observations and digests → user voice | The clock changes the first JSON field. Pending text also appears at the end on interactive wakes. |
| [Relationship](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/relationships/workflow/relationship_facts_renderer.dart#L183-L467) | Person → goal and cadence → check-ins and related evidence → previous briefing → observations and digests → banners and proposals | Some early facts depend on the day. The workflow appends interactive or refresh instructions. |
| [Front](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/front_agent/workflow/front_agent_workflow.dart#L794-L889) | Routing index → recent turns → conversation tasks and pull requests → local time → pending message | Six recent turns, clipped at 400 characters each. Index changes and sliding history still shorten reuse. |
| [Query chat](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/query/query_answer_builder.dart#L769-L817) | Batch sources sorted by ID → question → conversation → memories → [clock](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/query/query_text_inference.dart#L198-L228) | Complete-source batch defaults to 24,000 input bytes and at most 12,000 source text code units. Larger corpora use selective inspection. |
| [Template improver](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/ritual_context_builder.dart) | Template evolution context → high-priority feedback → classified feedback and categories → session continuity | Specialized ritual with a feedback budget. [Evolution context](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/evolution_context_builder.dart#L34-L68) caps versions, instance reports, observations and past notes. |

## Caching audit

[`CloudInferenceWrapper.generateTextWithMessages`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/cloud_inference_wrapper.dart#L56-L97)
forwards the conversation to [`CloudInferenceGenerateMore._routeWithMessages`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/cloud_inference_generate_more.dart#L425-L537).
An application can prepare a matching prefix even if the server evicts it.
Conversely, an adapter can drop cache usage even when the server reuses tokens.

### Provider behavior and accounting

| Route | Current implementation | Follow-up |
|---|---|---|
| Mistral | Task and front workflows supply `promptCacheKey: agentId`. [`_generate`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/mistral_inference_repository.dart#L640-L679) sends `prompt_cache_key`. [Usage parsing](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/completion_usage_parser.dart) handles cached input. | Test keys on other recurring workflows. [Mistral](https://docs.mistral.ai/inference/conversations/advanced/prompt-caching) describes routing affinity, 64-token blocks and model-specific pricing. Hits remain opportunistic. |
| OpenAI | [Generic Chat Completions request](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/cloud_inference_request_helpers.dart#L31-L61) omits explicit cache controls and `stream_options.include_usage`. | Request usage where supported. [Streaming API](https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create) documents the final usage-only chunk. [Cache guidance](https://developers.openai.com/api/docs/guides/prompt-caching) varies by model generation. |
| Gemini | [Native multi-turn conversion](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/gemini_utils.dart#L197-L275) carries separate system instructions, tool declarations and signatures. No explicit cached-content handle found. | Fix the usage gap below. [Implicit reuse and explicit options](https://ai.google.dev/gemini-api/docs/caching) depend on API and model. |
| Anthropic and OpenRouter | Generic compatible route. No native `cache_control` markers found. Gateway support varies. | Validate the actual endpoint before adding controls. [Claude caching](https://platform.claude.com/docs/en/build-with-claude/prompt-caching) follows tools → system → messages. |
| Melious | [Dedicated adapter](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/melious_inference_repository.dart#L415-L460) can use non-streaming chat with an impact collector. No explicit routing key found. | Check usage and billing on the actual route before assuming support. |
| Ollama | [Local chat adapter](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/ollama_inference_repository.dart#L83-L154) resends role and content plus tools. [Final chunk handling](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/ollama_api_client.dart#L339-L390) reads evaluation counts. | Server owns KV residency. Test structured tool-call replay because the conversion retains text and role but omits some call metadata. |

**Confirmed Gemini accounting defect.** The [single-turn parser](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/gemini_inference_repository.dart#L188-L211)
reads `usageMetadata.cachedContentTokenCount` and [drops it on emission](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/gemini_inference_repository.dart#L355-L365).
The [multi-turn parser](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/gemini_multiturn_inference.dart#L120-L138)
does not read it. [`createUsageChunk`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/gemini_chunk_factories.dart#L119-L143)
has no cached-token parameter. The [existing test](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/test/features/ai/repository/gemini_inference_repository_test.dart#L922-L978)
supplies 10 cached tokens but asserts only input, completion and reasoning.
[Google's API reference](https://ai.google.dev/api/generate-content) defines
the cached count as part of the effective prompt. Preserve it through chunk
creation, per-turn capture, `InferenceUsage.merge` and [wake persistence](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/wake_token_usage.dart).
Cover single-turn, multi-turn, fallback, partial chunks and missing metadata.
Keep unknown counts distinct from explicit zeroes.

### Where reusable context is lost

1. **Goal clock.** [`GoalFactsRenderer.render`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/goals/workflow/goal_facts_renderer.dart#L89-L178)
   places `generatedAt` and `localTime` ahead of durable facts.
   [`_composeFactsBlock`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/goals/workflow/goal_agent_workflow_wake.dart#L328-L378)
   also supplies pending text inside `unansweredUserMessages` and again as a
   final instruction. Move the clock behind stable facts. Test whether removing
   duplicate text affects adherence before changing it.
2. **Project growth.** [`buildLinkedTasksContext`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/project_agent_context_builder.dart#L351-L424)
   batches database queries but emits every linked task with up to two summary
   fields in four-space-indented JSON. Reuse the task directory approach with
   omitted counts, project-specific ranking and authorized drill-down. Compare
   15, 30 and 60 rows against the current full list.
3. **Tool changes.** Adding a first document or crossing a fold can change
   schemas ahead of the history. [Daily OS](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/daily_os_next/agents/workflow/day_agent_prompt_builder.dart#L95-L149)
   also repeats enabled tool descriptions near the beginning of the system
   text. Compare the current gates with stable capability groups, a common
   instruction scaffold and smaller mode-specific instructions. Preserve
   authorization checks, model-call constraints and report-only recovery.
4. **Fallback and trimming.** Inline state can precede the entire log.
   History trimming inserts a notice and discards early turns. Record those
   transitions separately from ordinary append-only growth.
5. **Ordering.** [Linked input](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/ai_input_repository.dart#L424-L454)
   sorts by creation time without a secondary ID. The project directory
   preserves repository order and [candidate projects](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_project_options.dart#L77-L101)
   sort by lowercased title. Add ID tie-breakers for semantically unordered
   data. Test shuffled reads and sync rebuilds. Frequency of actual churn is unknown.

### Work that caching does not remove

- **Full-request size.** Reserve completion capacity, tools, system instructions
  and a safety margin against the resolved model window. Allocate the remainder
  across state, history, retrieval and subsequent turns. A 45,000-token history
  can still overflow a window after those additions. A [single oversized
  source](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/projection/summary_sections.dart#L190-L209) can exceed
  the nominal fold batch because splitting occurs between entries. Bound
  documents and full reports with versioned, paginated reads. Preserve current
  instructions, approvals, rejected actions, deadlines and evidence pointers.
- **Repeated local reads.** The fingerprint and prompt each call
  [`buildTaskStateMarkdown`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/ai_input_repository.dart#L303-L333).
  Each calls `generate`, which loads linked entities and image analyses
  even though Markdown ignores inline logs. Capture already renders sources.
  [`LinkedTaskContextBuilder.buildBatched`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/ai/repository/linked_task_context_builder.dart#L38-L90)
  resolves summaries that [task assembly](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/task_agent_context_builder.dart#L147-L216)
  removes before fetching report one-liners. Share immutable wake-scoped
  inputs and skip unused resolution. Recheck permissions before tool reads.
- **Additional inference.** Count forced retries, editor repairs, auxiliary
  filters and compaction separately. A smaller number of successful calls
  may outweigh a better hit rate. Preserve the report-only mutation guard.

## Synthetic serialization experiments

These are UTF-8 byte comparisons of isolated payloads. They exclude system
messages, tool schemas, tokenization, provider thresholds and eviction.

| Goal ordering | Total bytes | Shared leading bytes | Shared fraction |
|---|---:|---:|---:|
| Clock first | 1,386 | 110 | 7.9% |
| Same fields, clock last | 1,386 | 1,252 | 90.3% |

The example holds goal data constant and advances the clock one minute.
It isolates ordering with a subset of the fields. A real wake can change
evaluation results and other evidence at the same time.

| Project tasks | Four-space JSON | Compact JSON | Bytes saved |
|---:|---:|---:|---:|
| 30 | 19,650 | 16,578 | 3,072 |
| 100 | 65,430 | 55,218 | 10,212 |
| 300 | 196,230 | 165,618 | 30,612 |

Most project bytes remain after minification. Selective retrieval has more
potential here than whitespace changes alone.

<details>
<summary>Reproduce both comparisons with JavaScript</summary>

```js
const bytes = s => new TextEncoder().encode(s).length
function common(a, b) {
  let i = 0
  while (i < a.length && a[i] === b[i]) i++
  return bytes(a.slice(0, i))
}
function facts(minute, last) {
  const clock = {
    generatedAt: '2026-12-12T10:' + minute + ':00.000Z',
    localTime: {
      iso8601: '2026-12-12T11:' + minute + ':00.000',
      utcOffsetMinutes: 60, timeZoneName: 'CET'
    }
  }
  const goal = {
    language: 'English',
    goal: { id: 'g1', statement: 'Read more', criteria: [] },
    charter: { text: 'a'.repeat(1000) }
  }
  const obj = last ? { ...goal, ...clock } : { ...clock, ...goal }
  return 'FACTS (deterministic, authoritative — restate, never recompute):\n```json\n'
    + JSON.stringify(obj, null, 2) + '\n```'
}
for (const last of [false, true]) {
  const a = facts('00', last)
  console.log(bytes(a), common(a, facts('01', last)))
}
for (const n of [30, 100, 300]) {
  const project = {
    linked_tasks: Array.from({ length: n }, (_, i) => ({
      id: String(i).padStart(36, '0'), title: 'T'.repeat(40), status: 'OPEN',
      taskAgentId: String(i).padStart(36, '0'),
      latestTaskAgentReportOneLiner: 'o'.repeat(80),
      latestTaskAgentReportTldr: 'd'.repeat(240)
    }))
  }
  console.log(n, bytes(JSON.stringify(project, null, 4)), bytes(JSON.stringify(project)))
}
```

</details>

## Recent research and implications

These studies are preprints. Their workloads and serving configurations differ
from a personal journal. Treat their results as hypotheses for Lotti's evals.

- **7 December 2026.** Malvankar and Castro distinguish history rewrites from
  server eviction in [Residency Is Not Enough](https://arxiv.org/abs/2612.11419).
  Their history stabilizer reduced prefill per call by 40% on 100 live
  SWE-bench tasks. Compare Lotti's actual shared prefixes with cache reads
  and elapsed time between calls before attributing misses to prompt layout.
- **27 September 2026.** [EfficientAgent](https://arxiv.org/abs/2609.33762)
  relates the value of KV offloading to whether the concurrently active
  histories fit in the cache. Benchmark local agent interleaving and model
  unloading before changing wake scheduling.
- **19 November 2026.** [CompAct-Bench](https://arxiv.org/abs/2611.25673)
  inserts compression boundaries and measures subsequent task success. Its
  results show meaningful loss even with capable models. Test whether folded
  memories preserve user corrections, deadlines, commitments, resolved
  proposals and the distinction between plans and completed work.
- **25 November 2026.** [Search-Based Context Engineering for AI Agents](https://arxiv.org/abs/2612.02484)
  jointly tunes prompts, call budgets and retrieval size. Reported token
  reductions were 8–27% on fact verification and up to 23% on question
  answering. Test combinations of history size, linked rows, tool visibility,
  result size and turn limits against behavioral quality.

## Implementation plans

The three proposed plans cover the thirteen recommendations below. Start
with the measurement baseline and run the clock regression in parallel.

| Plan | Recommendations | First deliverable |
|---|---|---|
| [Measurement and accounting](../implementation_plans/2026-12-12_agent_cache_measurement.md) | 1, 3 | Reliable per-call cache counts and separate opening-request metrics |
| [Context construction and retrieval](../implementation_plans/2026-12-12_agent_context_construction.md) | 2, 4, 5, 8, 9, 10 | Stable goal facts and a bounded project directory |
| [Provider routing and tool stability](../implementation_plans/2026-12-12_agent_cache_providers.md) | 6, 7, 11, 12, 13 | A controlled project-agent routing experiment |

## Prioritized implementation candidates

Impact reflects expected improvement potential. S means a localized change,
M spans several components and L involves architecture or provider integration.
The first and third rows enable decisions rather than directly reducing spend.

| Rank | Candidate and verification | Cost | Latency | Quality | Effort |
|---:|---|---|---|---|---|
| 1 | Repair Gemini accounting and request compatible stream usage. Verify per-call and wake totals. | High indirect | High indirect | Better measurement | S |
| 2 | Move goal clocks behind stable facts. Verify prefix growth and relative-date accuracy. | High | High | Neutral expected | S |
| 3 | Benchmark full requests across agents and separate initial requests from continuations. | High indirect | High indirect | High | M |
| 4 | Bound project directories and progressively fetch reports. Check omission counts and recall of blocked tasks. | High | High | High potential | M |
| 5 | Enforce complete model-aware budgets including output reserves. Stress large entries and small windows. | High | High | High | L |
| 6 | Extend cache routing where supported, starting with recurring Mistral workflows. Compare repeat requests by interval. | High potential | Medium–high | Neutral expected | M |
| 7 | Compare stable tool groups and shared Daily OS instructions against existing gates. Check invalid calls and mutation safety. | High potential | High potential | Evaluate | M |
| 8 | Share wake-scoped source data. Compare query counts, allocations and rendered parity. | Low | High locally | Consistency | M |
| 9 | Page large tool results. Test recovery of evidence beyond the first page. | High | High | Evaluate | M |
| 10 | Canonicalize unordered rows and tie-breakers. Shuffle inputs in regression tests. | Medium potential | Medium potential | Neutral expected | S |
| 11 | Reduce report retries and editing passes by improving first-pass success. Preserve publication rules. | High potential | High potential | High | M |
| 12 | Evaluate native Claude cache controls and explicit storage only for supported routes with sufficient volume. | Route dependent | Route dependent | Neutral expected | L |
| 13 | Evaluate local cache-aware scheduling under concurrent wakes. Check responsiveness and fairness. | Low cloud impact | High locally | Neutral expected | L |

## Benchmark design

Start with the [task memory regressions](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/test/features/agents/workflow/task_agent_workflow_memory_test.dart#L1055-L1215),
[Daily OS wake benchmark](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/test/features/daily_os_next/benchmark/day_agent_wake_benchmark.dart#L168-L206),
[eval report](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/test/features/daily_os_next/eval/framework/eval_report.dart#L802-L844)
and [LottiGym](../../knowledge/features/ai/model-evaluation.md).
The day benchmark credits a conservative system-message prefix. The eval
report measures the common system prefix across wakes. Extend both with
pairwise comparisons of consecutive compatible requests.

[`promptFingerprint`](https://github.com/matthiasn/lotti/blob/8a11c0d6d9db433100e3ceaf3426ce69aff9d083/lib/features/agents/workflow/prompt_fingerprint.dart) hashes
the tool list, system text, user head, entire log and summary identity before
provider conversion. A changed hash and length cannot tell an ordinary
append from an edit plus growth. Compare normalized model-facing components
after conversion. Exclude transport fields and credentials. Use the actual
chat template and tokenizer when available. Otherwise label the result as
a byte proxy and report tools, system and message history separately.

### Scenarios

| Scenario | Expected check |
|---|---|
| Unchanged subscription vs manual wake | Subscription skips. Manual request retains an eligible prefix. |
| Running timer, checklist change, neighboring report edit | Prior captured history stays identical. |
| Append, edit or retract a journal entry | Earlier lines survive and new evidence supersedes old evidence. |
| First document, first fold, subsequent wake | Identify schema and checkpoint changes, then measure recovered reuse. |
| Capture failure, failed summary, late synced payload | Correct fallback or reconstruction without silent evidence loss. |
| Clock-only goal change | Stable definition, charter and knowledge survive. |
| Large project and oversized tool output | Stay within the configured budget while retrieving needed evidence. |
| Capture → drafting → refine, forced report retry and repair | Attribute changes to mode, tool set or new conversation. |
| Concurrent local agents, model reload and different wake intervals | Separate residency loss from rewrites. |

Use synthetic or penguin demo fixtures. Run cold and warm repeats with
provider, model, template, wake kind, tool set and interval recorded.
Compare each wake's **opening request** with prior compatible openings,
then analyze tool continuations separately. Report auxiliary work and
failures too. Never classify skipped calls as cache hits.

### Metrics and decision rule

- For providers where input includes cached reads, calculate coverage as
  `sum(cached input) / sum(input)` over requests with known counts. Report
  missing coverage, cache writes and storage charges separately. Normalize
  other billing conventions before comparing providers.
- Measure shared prefix length, total and uncached input, tool schema and
  result sizes, calls per wake, local preparation time, time to first token
  and end-to-end latency. Show median and p95 alongside sample sizes.
- Compare total cost per successful wake including retries, outputs, reasoning
  where billed, editor, compaction and retrieval. Check behavioral scores,
  rejected-action repetition and evidence recall before adopting a cheaper
  configuration.

For illustration, 100 wakes of 25,000 input tokens each at a cached-read
price of 10% of standard input yield the following input-only equivalents.
Output, cache writes, storage, retries and compaction are excluded.

| Cached fraction | Full-price input-token equivalents | Input saving |
|---:|---:|---:|
| 0% | 2,500,000 | 0% |
| 25% | 1,937,500 | 22.5% |
| 50% | 1,375,000 | 45% |
| 75% | 812,500 | 67.5% |
| 90% | 475,000 | 81% |

## Privacy and data sovereignty

Keep assembly, filtering and benchmark comparisons on device. Maintain the
user's selected provider and local-only routes. Revalidate visibility and
scope on every retrieval, including documents and previously indexed tasks.

Treat opportunistic prefix reuse, explicit remote cached content, stored
conversations and local KV caches as separate data-handling decisions.
Before introducing explicit remote storage, define user choice, retention,
deletion and behavior when a profile or permission changes. A stable agent
ID can correlate requests. Prefer opaque provider-scoped routing keys where
needed and exclude journal text, names and credentials.

Default performance diagnostics to counts, timing and structural differences.
Calculate comparisons in memory. Avoid raw prompts and persistent unkeyed
hashes of predictable personal text. Keep any necessary diagnostic digests
local, keyed and short-lived.

**First milestone.** Fix measurement, establish the opening-request baseline,
move goal clocks, bound project context and test routing on supported
providers. Use those results to decide whether changing tools, compaction
or local scheduling warrants the additional complexity.
