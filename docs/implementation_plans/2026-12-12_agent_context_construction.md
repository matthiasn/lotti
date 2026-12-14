# Agent context construction, retrieval and budgets

**Proposed · 12 December 2026** · [Research review](../research/2026-12-12_agent_context_and_prompt_caching.md) · Recommendations 2, 4, 5, 8, 9 and 10

## Goal and sequencing

Keep reusable evidence stable, bound the whole request and cut repeated work
on device. Use the [measurement plan](./2026-12-12_agent_cache_measurement.md) for comparisons. The
clock and ordering changes can start with offline regressions. Establish a
project baseline before selecting directory limits. Introduce the budget in
observation mode before enforcing it. Land each change independently.

## 1. Move goal clocks and order equivalent inputs consistently

- [ ] In [`GoalFactsRenderer.render`](../../lib/features/goals/workflow/goal_facts_renderer.dart),
  emit language, definition, criteria, charter and knowledge before live facts.
  Move `generatedAt` and `localTime` together to the end of the JSON object.
  Keep both values fresh and retain the existing time zone and offset. Leave
  evaluation references, time-based decisions and message content unchanged.
- [ ] In [`_composeFactsBlock`](../../lib/features/goals/workflow/goal_agent_workflow_wake.dart),
  preserve the final pending user message and refresh instructions. Evaluate
  duplication in `unansweredUserMessages` separately so the clock comparison
  changes only one variable.
- [ ] Add ID tie-breakers for equal creation times in
  [linked task input](../../lib/features/ai/repository/ai_input_repository.dart) and equal
  case-folded titles in [project options](../../lib/features/agents/workflow/task_project_options.dart).
  Give the project directory deterministic ordering. Preserve explicit
  checklist order, dialogue chronology and event positions.

In [goal renderer tests](../../test/features/goals/workflow/goal_facts_renderer_test.dart),
use the same facts one minute apart on the same day. Compare parsed fields
and the exact prefix up to the first changing field. Also cross local midnight
and a daylight-saving boundary. Expected changes in deterministic evaluation
must remain visible. Shuffle equal-key linked inputs and assert identical
output and unchanged selection. Revert the affected ordering change if a
fixture loses meaning.

## 2. Bound project context and add authorized retrieval

[`ProjectAgentContextBuilder.buildLinkedTasksContext`](../../lib/features/agents/workflow/project_agent_context_builder.dart)
loads all task summaries. Start with the admission and omission patterns in
[`LinkedTaskDirectory`](../../lib/features/agents/workflow/linked_task_directory.dart).
Project ranking has different needs from a single task.

1. Capture the full-list baseline with synthetic projects of 0, 1, 30, 100
   and 300 tasks. Include a blocked task, an older task tied to a deadline,
   duplicate titles, long translated text, a closed task and missing reports.
2. Compare 15, 30 and 60 rows under a separate serialized-size ceiling.
   Prefer actionable blockers and tasks relevant to the wake. Use stable IDs
   for ties and deterministic display order. Retain total, shown and omitted
   counts. Clip free text safely without clipping IDs. Reserve space for the
   omission notice and JSON framing before admitting rows.
3. Inline only ID, title, status and one-liner for selected rows. Provide a
   bounded way to discover omitted tasks and read a selected summary or
   report. Wire definitions, dispatch and authorization together in the
   [project workflow](../../lib/features/agents/workflow/project_agent_execute.dart).
   Do not truncate before the agent can retrieve material omissions.
4. Bind drill-down to the active project and IDs returned in this wake.
   Recheck membership, visibility, deletion and private-entry policy at
   read time. Reject guessed IDs, removed links and cross-project cursors.
   Return no hidden titles, excerpts or counts from outside the visible set.
5. In a separate comparison, replace previous-report prose with a compact
   briefing plus retrieval. Keep the full version if the smaller briefing
   undermines continuity, health assessment or next-step selection.

Extend the [project builder tests](../../test/features/agents/workflow/project_agent_context_builder_test.dart)
and [directory tests](../../test/features/agents/workflow/linked_task_directory_test.dart)
where shared behavior changes. Check exact boundaries, deterministic
omissions, revoked access, retrieval of a significant omitted blocker and
a stale cursor. Compare total tokens including retrieval turns. Choose the
smallest variant that preserves every critical fixture and reduces whole-wake
cost. Retain the full-list path during evaluation only.

## 3. Share preparation work within a task wake

[`_renderWakeSources`](../../lib/features/agents/workflow/task_agent_execute_setup.dart),
[`_recordInputFingerprint`](../../lib/features/agents/workflow/task_agent_execute.dart)
and [`buildTaskStateMarkdown`](../../lib/features/ai/repository/ai_input_repository.dart)
overlap. Count reads and allocations on skipped and completed wakes first.

- [ ] Build an immutable input snapshot scoped to one wake. Share the task,
  linked entries and image analyses already fetched. Load expensive optional
  sections only after the skip check. Do not retain snapshots across wakes.
- [ ] Render the fingerprint without ticking time and the visible state with
  time from the same materialized input. Avoid constructing inline log objects
  for the Markdown path. Preserve the full JSON fallback when capture fails.
- [ ] Let [`LinkedTaskContextBuilder.buildBatched`](../../lib/features/ai/repository/linked_task_context_builder.dart)
  skip summary resolution when the caller discards it. Keep the existing
  report selection rule for one-liners and detailed reads.
- [ ] Refresh authorization, vector clocks and mutation preconditions at use.
  A snapshot must never authorize a later write or mask a revoked permission.

**Exit criterion.** Compare request text and fingerprints byte for byte with
the baseline on frozen inputs. A running timer still permits the intended
subscription skip, a stopped timer changes evidence and a later edit reaches
the next wake. Assert fewer duplicate reads without doing more work for a
skipped wake. Revert individual reuse sites that change semantics.

## 4. Budget the full request and each continuation

**14 December 2026 · First four measured Mistral routes implemented.**
See the [live token comparison](../research/2026-12-14_mistral_context_budgets.md)
and [request policy](../../knowledge/features/ai/conversations-and-tools.md#context-budgets).
The first version budgets history before opening assembly and limits optional
tool pages during the conversation. Once assembled, a request is indivisible.

```text
available input = model window − output reserve − safety margin
optional capacity = available input − system − tools − mandatory evidence
```

Preserve current instructions, authoritative state, approvals, open proposals,
critical corrections and tool-call/result pairs. Account for framing and
the latest user request. Fit optional history and related evidence in what
remains. If mandatory content alone cannot fit, use the existing controlled
failure path with an actionable diagnostic. Never silently omit approvals or
switch to a remote model.

- [x] Derive trigger and retain targets for [`AgentWakeMemory`](../../lib/features/agents/workflow/agent_wake_memory.dart)
  from the available history allowance, preserving hysteresis. Keep the
  [compactor](../../lib/features/agents/sync/agent_log_compactor.dart) responsible for
  checkpoint coverage and late-sync handling. Avoid rewriting synced history
  merely because a different device has a smaller window.
- [x] Handle a single oversized event in [summary batching](../../lib/features/agents/projection/summary_sections.dart)
  and [the summarizer](../../lib/features/agents/service/agent_log_llm_summarizer.dart).
  Preserve source identity and stable chunk order. Advance coverage only
  after every part succeeds. Reject incomplete or collapsed summaries.
- [x] Recompute remaining capacity before each provider request in
  [`ConversationRepository.sendMessage`](../../lib/features/ai/conversation/conversation_repository.dart).
  Reserve space for the next answer. Avoid splitting assistant tool calls
  from their results or stripping Gemini signatures.
- [x] Bound [document reads](../../lib/features/agents/workflow/task_document_context.dart),
  [related reports](../../lib/features/agents/workflow/related_task_lookup.dart) and
  [memory results](../../lib/features/agents/memory/memory_search.dart). Pass a per-call
  allowance, return versioned continuation information and invalidate stale
  pages after edits. Account for result formatting and cumulative prior pages.

### Enforcement and recovery

Test below, at and above each limit, one entry larger than a batch, a failed
middle chunk, missing sync payloads, fallback assembly, repeated tool reads
and a user correction near a fold. Reconstruct the persisted prompt after a
later append. A partial fold must leave the prior checkpoint usable.

- [ ] Compare provider overflows, preparation time, cost per successful
  wake and preservation of commitments, deadlines and rejected actions
  on longer histories. Include tasks with several linked reports and
  conversations that change the advertised tools between turns.
- [ ] Measure how often an opening is refused because optional sections
  consume space needed by mandatory evidence. Evaluate finer allocations
  before rendering, keeping stored prompt reconstruction exact.
- [ ] Verify endpoint-specific limits and calibrate in observation mode
  before enforcing additional routes. Preserve unknown local capacity
  until the serving runtime supplies its actual window. If measurements
  regress, return that route to observation and retain valid checkpoints.
