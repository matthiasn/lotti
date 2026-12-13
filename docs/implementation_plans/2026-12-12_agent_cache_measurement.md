# Measuring agent context reuse and inference cost

**Accounting, offline benchmark and first live task comparison complete · 13 December 2026** · [Research review](../research/2026-12-12_agent_context_and_prompt_caching.md) · Recommendations 1 and 3

## Goal and sequencing

Determine how much of a wake's opening request survives from the previous
wake, how much the provider actually reuses, and how much the whole wake costs.
The [November study](../research/2026-11-08_task_agent_prompt_cache.md)
shows why a single percentage for the whole wake cannot answer these questions.

The [offline baseline](../research/2026-12-13_agent_request_prefix_benchmark.md)
covers the request comparison matrix. The first
[live comparison](../research/2026-12-13_mistral_large_live_benchmark.md)
measured reuse, latency and outcomes for one synthetic task on two models
served by Mistral. Use both baselines to evaluate
[context changes](./2026-12-12_agent_context_construction.md) and
[provider experiments](./2026-12-12_agent_cache_providers.md).
Other workflows and providers still need their own live measurements.

## 1. Preserve cache counts through the adapters

Start with the existing fixture in
[gemini_inference_repository_test.dart](../../test/features/ai/repository/gemini_inference_repository_test.dart#L922-L978).
Assert that the final usage event carries its ten cached tokens. Reproduce
the loss in the [multi-turn suite](../../test/features/ai/repository/gemini_multiturn_inference_test.dart)
and the [non-streaming fallback](../../test/features/ai/repository/gemini_payload_processing_test.dart).

- [x] In [`GeminiUsage` and `createUsageChunk`](../../lib/features/ai/repository/gemini_chunk_factories.dart),
  carry the nullable cached input count through `PromptTokensDetails`
  only when available. Preserve prompt, completion and reasoning
  counts. Cached tokens are already part of Gemini's prompt total.
- [x] Extract `cachedContentTokenCount` in [multi-turn streaming](../../lib/features/ai/repository/gemini_multiturn_inference.dart)
  and [fallback processing](../../lib/features/ai/repository/gemini_payload_processing.dart).
  Forward the count already read by [single-turn streaming](../../lib/features/ai/repository/gemini_inference_repository.dart).
  Retain the latest non-null value across cumulative chunks within one request.
- [x] In [`createBaseRequest`](../../lib/features/ai/repository/cloud_inference_request_helpers.dart)
  and [the router](../../lib/features/ai/repository/cloud_inference_generate_more.dart),
  request streaming usage for endpoints known to support it. Snapshot the
  serialized request for supported and unknown endpoints. Leave unknown
  endpoints unchanged. Avoid retrying a partially consumed stream for metrics.
- [x] Follow usage through [`ConversationRepository.sendMessage`](../../lib/features/ai/conversation/conversation_repository.dart),
  [`InferenceUsage.merge`](../../lib/features/ai/model/inference_usage.dart) and
  [`persistWakeTokenUsage`](../../lib/features/agents/workflow/wake_token_usage.dart).
  Verify that ordinary turns and forced retries contribute once. Keep the
  editor's model and compaction attribution separate.

| Fixture | Required result |
|---|---|
| 100 prompt tokens, 10 cached, 50 completion, 25 reasoning | Preserve all four fields. Uncached input is 90. |
| Cached count 10, absent, then cumulative 12 | Final count 12 |
| Explicit zero vs absent metadata | Zero vs unknown |
| Empty choices with final usage | Record usage once without generating an assistant turn |
| Interrupted stream without final usage | Mark incomplete and do not manufacture a zero |
| Two calls, only one reports cache data | Keep both calls and expose incomplete coverage |

**Exit criterion.** The adapter tests fail against the original implementation
and pass with the repair. Per-call records reconcile with the existing wake
aggregate for fully reported fixtures. Historical missing counts remain
unknown. No backfill or new synced schema is required for this step.

## 2. Compare consecutive provider requests offline

Extend the [Daily OS benchmark](../../test/features/daily_os_next/benchmark/day_agent_wake_benchmark.dart)
and [evaluation report](../../test/features/daily_os_next/eval/framework/eval_report.dart)
using a shared test helper. The existing system-only metric stays separately
named so historical results remain interpretable.

1. Capture synthetic requests at the adapter's serialization boundary using
   fake clients. Include ordered tools, system instructions, message parts,
   tool choice, signatures where applicable and generation settings. Exclude
   credentials, endpoints, transient transport IDs and headers. Preserve IDs
   that participate in the conversation.
2. Compare opening requests for the same fixture, route and agent across
   wakes. Compare ordinary continuations against the preceding request in
   the same conversation. Report retries, editor, repairs and folds as distinct
   phases. Count skipped wakes separately. Report an unmatched sample as such.
3. Compute longest common prefix on UTF-8 bytes for each ordered component
   and identify the first changed section. Where an exact model tokenizer
   and chat template are available, also compare rendered token sequences.
   JSON field order alone cannot reveal an opaque provider's template.
4. Keep comparisons in memory. Emit numeric lengths, first changed section,
   phase, scenario, route class and counts. Keep user text, IDs, raw payloads
   and reusable hashes out of artifacts. Reuse the repository's synthetic
   fixtures and [LottiGym](../../knowledge/features/ai/model-evaluation.md).

### Minimum regression matrix

| Pair | What the comparison should expose |
|---|---|
| Identical manual wakes vs unchanged subscription | Full comparable prefix vs skipped call |
| One append vs one earlier edit of equal final length | Prefix ends at the actual first divergence |
| Timer tick, checklist approval or neighbor report change | Stable task history and a changed tail |
| First document or first fold | Changed tools or summary recorded separately |
| Goal clock advances by one minute | Clock-last rendering vs a clock-first counterfactual |
| Daily OS capture then draft | System and tool differences even if the day log matches |
| Incomplete capture, late sync or rejected fold | Distinct fallback and recovery reasons |
| Forced report retry | Narrow tool surface, no second mutation |

Extend [task memory regressions](../../test/features/agents/workflow/task_agent_workflow_memory_test.dart)
where the invariant belongs to task assembly. Use fixed clocks and vary
one input at a time. Include multibyte text, shuffled rows and a common
prefix ending inside a multibyte character. Byte-only comparisons should
return a byte count without decoding a truncated string.

## 3. Establish the baseline and decide what to ship

Run offline fixtures first. A live evaluation is a separate opt-in run with
synthetic data on the selected route. Record configuration, revision,
sample count, spacing between calls and cold or warm conditions. A long
gap is a proxy for eviction unless the server confirms the cache state.

| Measure | Calculation |
|---|---|
| Reporting completeness | Requests with known cache accounting divided by attempted requests, broken down by phase |
| Cached input fraction | Sum of reported cached reads divided by sum of effective input on the same eligible calls |
| Preparation and inference | Database reads, serialized size, preparation time, time to first token and total duration |
| Cost per success | All attempted work including failed calls, auxiliary passes, reads, writes, storage and output divided by successful wakes |
| Behavior | Completion, invalid calls, missed commitments, repeated rejected actions and evidence recall |

Normalize provider billing conventions first. An unknown denominator or
zero successful wakes produces an unavailable metric. Publish paired deltas,
sample counts, medians and p95 where sample sizes support them. Separate
opening requests from continuations and group by model and wake interval.

**Decision.** If the prefix is short, use the [context plan](./2026-12-12_agent_context_construction.md).
If a long eligible prefix remains cold, use the [provider plan](./2026-12-12_agent_cache_providers.md).
If reads are high but total cost still grows, inspect payload size, calls
per wake and retries. Keep any optimization experimental until the paired
fixtures preserve correctness and demonstrate a benefit on the target route.
If a usage option breaks a compatible endpoint, disable that option for that
route while retaining the parser fixes.
