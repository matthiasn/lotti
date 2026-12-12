# Provider cache routing, tool stability and local inference

**Proposed · 12 December 2026** · [Research review](../research/2026-12-12_agent_context_and_prompt_caching.md) · Recommendations 6, 7, 11, 12 and 13

## Decision sequence

Use the [measurement baseline](./2026-12-12_agent_cache_measurement.md) to distinguish a changed prefix
from an identical prefix that expired or was evicted. Resolve avoidable
[context changes](./2026-12-12_agent_context_construction.md) first. Prioritize recurring workflows with enough
eligible input and sufficiently short intervals to benefit. Compare one
variable at a time with the same model, provider, fixture and wake sequence.

The first three sections are independent implementation experiments. The
last two are feasibility studies. No step authorizes enabling remote storage
or changing the user's selected route.

## 1. Extend provider-aware routing

[`CloudInferenceWrapper`](../../lib/features/ai/repository/cloud_inference_wrapper.dart)
already accepts a key. [`_routeWithMessages`](../../lib/features/ai/repository/cloud_inference_generate_more.dart)
forwards it to [Mistral](../../lib/features/ai/repository/mistral_inference_repository.dart).
The [task](../../lib/features/agents/workflow/task_agent_execute.dart) and
[front](../../lib/features/front_agent/workflow/front_agent_workflow.dart) workflows provide
it. Preserve those paths as controls for the first experiment.

- [ ] Define capabilities per endpoint and model for routing keys, usage
  reporting, tool selection and explicit cache controls. Default unknown
  endpoints to their existing request shape. An OpenAI-compatible schema
  alone does not establish support for every option.
- [ ] Start with the [project workflow](../../lib/features/agents/workflow/project_agent_execute.dart).
  Compare an unkeyed request with a stable key on repeated Mistral wakes.
  Evaluate day, goal, relationship and event workflows separately. Compare
  short bursts and scheduled intervals before extending the policy.
- [ ] Derive opaque identifiers locally, scoped to profile, provider, agent
  and independent conversation where relevant. Keep stable across normal
  appends. Exclude timestamps, run keys, titles, user text and credentials.
  Avoid collisions for fixed agent IDs across profiles. Treat key rotation
  as a cold start. A routing key does not grant authorization.
- [ ] Validate other routes against their supported API and model versions.
  Follow [Mistral's key guidance](https://docs.mistral.ai/inference/conversations/advanced/prompt-caching)
  and [OpenAI's model-specific guidance](https://developers.openai.com/api/docs/guides/prompt-caching).
  Avoid equating a key with a guaranteed hit.

Extend [Mistral request tests](../../test/features/ai/repository/mistral_inference_repository_test.dart)
and [router tests](../../test/features/ai/repository/cloud_inference_generate_more_test.dart).
Assert stability within scope, separation across profiles, omission on
unsupported routes and no raw identity or user content in new keys. Disable
a route's key if it raises errors, fragments reuse or shows no benefit.
Never replay an already-started generation just to change a cache option.

## 2. Compare stable tool sets and mode-specific prompts

Use [task visibility rules](../../lib/features/agents/tools/task_agent_tool_gate.dart)
and the [Daily OS system builder](../../lib/features/daily_os_next/agents/workflow/day_agent_prompt_builder.dart)
as the starting points. Measure the actual serialized tools and system
instructions after every strategy override.

| Variant | Change | Hold constant |
|---|---|---|
| Baseline | Existing gating, staged exposure and tool descriptions | Fixture, route and settings |
| Stable groups | Group tools by supported capability and mode, preserving registry order | Execution authorization and preconditions |
| Shorter instructions | Reduce repeated schema descriptions in Daily OS system text | Required tool contracts and mode rules |
| Common scaffold | Place shared instructions before mode-specific guidance | Enabled tools and actions for that wake |

Exercise the first linked pull request, first document, first fold, unavailable
semantic search, capture → draft → refine and forced recovery. Verify ordered
schemas in [gate tests](../../test/features/agents/tools/task_agent_tool_gate_test.dart)
and [day prompt tests](../../test/features/daily_os_next/agents/workflow/day_agent_prompt_builder_test.dart).
A provider serializing tools first can still miss after the system text
stabilizes. Measure that separately.

**Adoption rule.** Compare uncached input, total calls and time to first
token alongside invented IDs, invalid calls and missed actions. A cache
gain never justifies exposing a prohibited operation. Keep the existing
narrower set where stability increases errors or cost.

## 3. Reduce forced report retries and editing passes

Instrument [report recovery](../../lib/features/agents/workflow/task_agent_workflow.dart),
[finalization](../../lib/features/agents/workflow/task_agent_execute_report.dart) and the
[editor](../../lib/features/agents/workflow/task_agent_report_editor.dart) separately.
Classify missing mandatory reports, optional no-change outcomes, validation
failures, repairs, rejected drafts and provider errors. Count each call once
under its actual model. Avoid recording report text.

1. Establish first-pass publication success, retry frequency and additional
   input, output and latency on the same fixtures.
2. Test clearer first-pass instructions or a smaller report schema one at
   a time. Preserve [publication policy](../../lib/features/agents/workflow/task_agent_report_policy.dart),
   language, material facts and explicit user corrections.
3. Keep the forced retry restricted to `update_report`, including when a
   provider ignores forced tool choice. Do not widen the tool list for reuse.
   A future experiment that changes this must demonstrate an independent
   execution guard against every other action first.

Check the [editor suite](../../test/features/agents/workflow/task_agent_report_editor_test.dart)
and workflow cases for no report, first publication, material change, stale
facts, malformed tool arguments and a failed repair. Require zero duplicate
mutations and no loss of required reports. Compare cost per accepted report
including failed attempts. Revert any prompt variant that shifts work into
extra editor passes or lowers correctness.

## 4. Evaluate native cache controls only where justified

Before proposing a new adapter, measure eligible prefix volume, observed
reuse and provider support on the actual endpoint. Compare expected savings
against cache writes, storage, cache reads and operational complexity.

- For [Claude](https://platform.claude.com/docs/en/build-with-claude/prompt-caching),
  compare native tool, system and message boundaries with the current
  compatible route. Verify tool-call IDs, result ordering, streaming errors,
  usage conventions and recovery semantics before considering migration.
- For [Gemini](https://ai.google.dev/gemini-api/docs/caching), measure implicit
  reuse first. Only consider explicit handles on a supported model and API.
  Preserve thought signatures and grouped tool responses.
- Document data classes, provider retention, user choice, invalidation on
  scope or profile changes, expiration, deletion and cleanup after failures.
  Never reuse a handle across profiles or continue using a revoked context.
  A local-only profile must make zero cloud requests.

**Decision artifact.** Record a per-route recommendation, assumptions,
measured break-even point and privacy implications. If explicit storage
cannot meet the user's policy, preserve the current route. Any new persistent
provider state warrants a separate design decision and implementation PR.

## 5. Measure local cache residency and scheduling

Use [Ollama chat conversion](../../lib/features/ai/repository/ollama_inference_repository.dart)
and [final evaluation counts](../../lib/features/ai/repository/ollama_api_client.dart) as
entry points. Start with [adapter tests](../../test/features/ai/repository/ollama_inference_repository_test.dart)
for multi-call assistant messages, IDs, tool results and continuation order.
Resolve replay discrepancies before interpreting timing.

Replay a single warm conversation, two alternating agents on one model,
a model switch and a confirmed reload. Compare a serial control with current
[orchestrator scheduling](../../lib/features/agents/wake/wake_orchestrator.dart).
Record model, context size, memory pressure where observable, queue wait,
first-token latency, completion time and failures. Evaluation counts alone
do not establish cached reads.

Only prototype provider-local grouping if interleaving causes repeatable
regressions. Preserve per-agent ordering, cancellation, fairness and timely
interactive wakes. Compare queue wait and end-to-end p95 for every agent
class. Keep current scheduling if faster prefill merely moves delay into the
queue or increases memory pressure.
