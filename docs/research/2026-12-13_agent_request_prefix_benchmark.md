# How much agent context survives the next request?

**Offline baseline · 13 December 2026** · [Measurement plan](../implementation_plans/2026-12-12_agent_cache_measurement.md) · [Architecture review](./2026-12-12_agent_context_and_prompt_caching.md)

Two places deserve the next experiments. On a small task, the tool schema
alone occupied **31,612 bytes** and the system instruction **25,040 bytes**.
Both survived a log append unchanged. On Daily OS, capture → draft and
draft → refine each preserved only **532 bytes of system instructions**.
Test a smaller task schema and a shared Daily OS instruction block separately.
Keep the existing tool permissions and compare successful outcomes as well
as input size.

These numbers describe serialized requests. The provider controls the order
in which it renders messages, system instructions and tools into tokens.
No request in this offline run reached a server. The subsequent
[live task-agent comparison](./2026-12-13_mistral_large_live_benchmark.md)
measures provider-reported cache reuse, latency and task outcomes on
DeepSeek V4.1 Flash and Mistral Large 4. It estimates costs from those
usage records.

## Reproduce

From the repository root with dependencies installed, use the pinned Flutter
3.50.1 SDK. The baseline uses the production code at `b26e1f74ba` plus this
test harness. All data is synthetic. No API key, personal database, live
evaluation flag or remote cache is needed.

```sh
fvm flutter test --no-pub -r expanded --dart-define=LOTTI_BENCHMARK=1 \
  test/features/ai/benchmark/{request_prefix,offline_request}_test.dart \
  test/features/agents/service/agent_log_llm_summarizer_test.dart \
  test/features/agents/sync/agent_log_compactor_test.dart \
  test/features/agents/workflow/task_agent_{report_editor,workflow,workflow_memory}_test.dart \
  test/features/goals/workflow/goal_facts_renderer_test.dart \
  test/features/daily_os_next/benchmark/day_agent_wake_benchmark_test.dart \
  test/features/daily_os_next/eval/framework/eval_{report,runner}_test.dart
```

Save only lines starting with `REQUEST_PREFIX ` or `REQUEST_COUNTS ` for
comparison. Sort by scenario, route, days and phase because test files
can finish in any order. Keep the rest of the Flutter log local. Existing
evaluation judge bundles have their own content and privacy rules.

## What was measured

[OfflineRequest](../../test/features/ai/benchmark/offline_request.dart)
uses the OpenAI SDK request builder with `gpt-4o`, the native Gemini
multi-turn builder with `gemini-2.5-flash` and an in-process HTTP client
that intercepts the Mistral POST with `mistral-small-latest`. These are
fixed comparison profiles. They do not identify a user's configured model.

[RequestSnapshot](../../test/features/ai/benchmark/request_prefix.dart)
retains ordered model-facing fields in memory, including conversation tool
IDs and signature parts. It compares compact JSON byte by byte, including
a partial shared UTF-8 character. Independent section measurements include
their own JSON framing. Tool results and native signatures also occur in
message parts, so section sizes cannot be added. Token estimates use
[Lotti's budget heuristic](../../lib/features/ai/conversation/context_budget.dart).
No matching provider tokenizer and chat template were available.

Openings compare against prior openings for the same fixture, route,
model and agent. Continuations and retries compare with the preceding send
in that conversation. The explicit editor repair pair spans two conversations
within one edit. A null overlap means there was no baseline. A skipped
subscription contributes zero sends. Each controlled pair below varies one
input. These are deterministic examples, too few for latency percentiles.

## Workflow findings

| Fixture and replay profile | Previous → current bytes | Shared bytes | First change |
|---|---:|---:|---|
| Task appends a note, Gemini | 57,533 → 57,589 | 134 | Messages |
| Same task with database rows reversed, Gemini | 57,589 → 57,589 | 57,589 | None |
| Neighbor republishes a report, Gemini | 57,707 → 57,707 | 254 | Messages |
| Failed capture → successful capture, Gemini | 57,462 → 57,540 | 49 | Messages |
| Editor → repair, OpenAI | 6,513 → 7,858 | 2,797 | System |
| Goal facts one minute apart, OpenAI | 4,127 → 4,127 | 3,949 | Messages |
| Same facts with clocks moved first, OpenAI | 4,127 → 4,127 | 172 | Messages |

- [Task memory](../../test/features/agents/workflow/task_agent_workflow_memory_test.dart)
  captures the workflow's system and user prompts, tools and choice. Gemini
  emits `contents` before the other sections. The short whole-body prefix
  coexists with identical tools and system instructions, estimated at 7,903
  and 6,260 tokens respectively. The task append request totals an estimated
  14,398 tokens. In the failure case the workflow excludes stale captured
  evidence. The [unchanged subscription](../../test/features/agents/workflow/task_agent_workflow_test.dart)
  skipped inference altogether.
- [Goal facts](../../test/features/goals/workflow/goal_facts_renderer_test.dart)
  gained **3,777 shared bytes** with the existing clock-last order. This
  isolates the renderer inside one user message. The clock-first comparison
  uses the same fields and whitespace.
- [Editor repair](../../test/features/agents/workflow/task_agent_report_editor_test.dart)
  kept all 2,819 tool bytes while adding corrections and changing the
  system prompt. The pair cost an estimated 1,629 + 1,965 input tokens.
  The scripted revision passed the existing validation checks.
- [Log compaction](../../test/features/agents/sync/agent_log_compactor_test.dart)
  isolates the rendered log in one user message. A rejected fold retained
  all 251 bytes. Late sync expanded the folded request from 195 to 324
  bytes and restored the missing note. Refolding restored the 195-byte
  size. Both changes shared 60 bytes. The recovery tests check the newest
  entry and checkpoint coverage.
  In the [rolling summarizer](../../test/features/agents/service/agent_log_llm_summarizer_test.dart),
  successive batches shared 905 bytes out of 1,114 → 1,105 bytes.

### Daily OS

The [aged-corpus benchmark](../../test/features/daily_os_next/benchmark/day_agent_wake_benchmark.dart)
replays all six scripted sends after the workflow timers stop. The table
uses Mistral serialization. Request measurements matched across **30, 182
and 365 days** of history. Reads are per wake. A dash means no prior
comparable request or no separate read measurement for that turn.

| Send | Bytes | Shared | System shared / current | Tools shared / current | Est. input tokens | Agent repository reads |
|---|---:|---:|---:|---:|---:|---:|
| Coordinator digest | 20,633 | — | — / 7,117 | — / 8,344 | 5,159 | 26 |
| Digest continuation | 21,173 | 12,230 | 7,117 / 7,117 | 8,344 / 8,344 | 5,294 | — |
| Day capture | 4,595 | — | — / 2,365 | — / 908 | 1,149 | 21 |
| Day draft | 17,720 | 563 | 532 / 10,666 | 49 / 5,565 | 4,430 | 19 |
| Day refine | 22,608 | 563 | 532 / 12,141 | 49 / 8,133 | 5,652 | 22 |
| Refine continuation | 23,521 | 14,417 | 12,141 / 12,141 | 8,133 / 8,133 | 5,881 | — |

The two continuations include tool results estimated at 32 and 89 tokens.
They resend the full histories. The older benchmark's `inputTokens`
estimate covers messages and tools only. The table includes request settings
and framing. Scripted workflow duration includes local fixture work and
excludes provider latency.

### Controlled adapter comparisons

[Paired probes](../../test/features/ai/benchmark/offline_request_test.dart)
hold a small synthetic conversation fixed and use production task tool
definitions. These gate settings differ from the workflow fixture above.
Each cell gives the shared body prefix in bytes.

| Change | OpenAI | Gemini | Mistral |
|---|---:|---:|---:|
| Identical manual replay | 38,709 | 36,754 | 38,712 |
| Append | 150 | 93 | 164 |
| Insert earlier, same final length | 118 | 61 | 132 |
| Timer tick | 172 | 115 | 186 |
| Checklist approval | 180 | 123 | 194 |
| Neighbor report | 199 | 142 | 213 |
| First document enables tools | 16,086 | 14,909 | 16,089 |
| Summary replaces old history, tools held fixed | 106 | 49 | 120 |
| Force report tool and choice, history held fixed | 299 | 318 | 302 |

The report-only schema drops from 38,438 to 6,626 bytes on OpenAI and
Mistral and from 36,404 to 6,535 on Gemini. This isolates the schema change.
Actual retries also carry history and instructions. The task regressions
check that only `update_report` remains available on forced retries.

## How to use this baseline

The run produced **60 request records** with 53 comparisons and seven
unmatched openings, plus one skipped subscription. Compare like scenarios
on the same profile. A byte regression should identify which component
changed before anyone changes a cache key or disables a tool.

1. **Task tools.** Measure a shorter schema against the existing gate.
   Include a first document and a forced report. Check invalid tool calls,
   missed actions, evidence recall and total calls per successful wake.
2. **Daily OS.** Try a common system opening across capture, draft and
   refine. Preserve the mode rules. Compare both system and tool overlap
   and rerun plan validity and rejection checks.
3. **Live validation, separately enabled.** Use synthetic data and one
   route at a time. Record actual dispatches, interval, reported cached and
   effective input, time to first token, output, failures and price. The
   [eval report](../../test/features/daily_os_next/eval/framework/eval_report.dart)
   distinguishes logical submissions from consumption records. Its coverage
   denominator includes only recorded events. A missing event can hide an
   attempt. Avoid extrapolating these figures to all calls.
