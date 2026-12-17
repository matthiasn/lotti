# Task-agent wake latency: DeepSeek V4.1 Flash on Melious and on Mistral

*Measured 2026-12-17, 15:35–16:10 UTC, from one machine in Europe.*

A task-agent wake was reported at about 45 s on Melious against 5–7 s on
Mistral for "the same" DeepSeek V4.1 Flash. This note records what a direct
benchmark and a trace of Lotti's two request paths found.

## Verdict

- **Not a transport problem in Lotti, and not a slow Melious as such.** The
  pinned `deepseek-v4.1-flash-1017` on Melious is as fast as Mistral's
  `deepseek-v4-1-flash-1017` or faster, sent directly and sent through Lotti's
  own code.
- **The two providers do not run the same workload.** Neither request carries
  `reasoning_effort`. Mistral's default for this model is no reasoning; Melious'
  default is to reason on every turn. About two thirds of the tokens Melious
  generates in a wake are reasoning.
- **Melious serves its snapshots at very different speeds.** Over a whole
  request `-1017` delivered 265–450 tokens/s; the undated alias
  `deepseek-v4.1-flash` and the new `deepseek-v4.1-flash-1214` 120–185.
- Reasoning on a slow snapshot is the slowdown: a wake on `-1214` took 9.7 s
  against 2.5 s with `reasoning_effort: none`. A real wake has more turns than
  the two measured here, which scales both numbers.

In the app, wakes on `-1017` took 14–22 s on Melious against 4–5 s on Mistral.
The production wake workflow, run below, reproduces the direction on a small
demo task: the opening request on Melious reasons for 1,300–2,050 tokens, and
`reasoning_effort: none` takes the whole wake to 1.4–3.5 s, faster than
Mistral. The 45 s figure itself was not reproduced; it is consistent with a
longer wake on the alias or on `-1214`.

## Method

`tool/provider_latency_bench.py` sends recorded request bodies straight to each
provider, alternating between targets, with no retries, and reports time to
first token, time to first answer token (text or tool call, as opposed to
reasoning), total time, token counts and tokens per second over the whole
request.

The workload, `tool/benchmarks/task_agent_wake_workload.json`, is one wake as
Lotti sent it: the scenario `task_agent_first_wake_metadata_and_report` from
the task-agent inference evaluation, recorded with the tool's `record` proxy.
Two turns, 33 tools, about 16,000 prompt tokens, `temperature` 0.3,
`tool_choice` `auto`, no `max_tokens`. Every target gets the same bytes apart
from `model` and the overrides its row names.

```sh
python3 tool/provider_latency_bench.py run --runs 6 \
  --target melious=deepseek-v4.1-flash-1017 \
  --target mistral=deepseek-v4-1-flash-1017 \
  --target 'melious=deepseek-v4.1-flash-1214?reasoning_effort=none'
```

To measure a wake of your own, record it and replay the log:

```sh
python3 tool/provider_latency_bench.py record \
  --upstream https://api.melious.ai --port 18081 --log ~/melious-wake.jsonl
# In Lotti, set the Melious provider's base URL to http://127.0.0.1:18081/v1,
# let one task agent wake, then restore the URL.
python3 tool/provider_latency_bench.py run --workload ~/melious-wake.jsonl \
  --target melious=deepseek-v4.1-flash-1017 --target mistral=deepseek-v4-1-flash-1017
```

The log holds prompts and replies in clear text. Keep it out of Git.

## Direct to the provider

Median over the runs, range in brackets. 292 requests in all, every one
HTTP 200, none retried. Melious answered every request from `melious/FR`.

The three token columns give turn 1 / turn 2.

| Target | Runs | Wake, s | Completion tokens | Of which reasoning | Tokens/s |
|---|---|---|---|---|---|
| Melious `-1017`, streamed | 6 | 2.58 (2.43–3.27) | 322 / 605 | 182 / 278 | 351 / 376 |
| Mistral `-1017`, streamed | 6 | 3.36 (2.58–3.85) | 156 / 301 | 0 / 0 | 104 / 161 |
| Melious `-1017`, prompt cache defeated | 5 | 3.00 (2.70–4.51) | 572 / 652 | 431 / 347 | 324 / 443 |
| Mistral `-1017`, prompt cache defeated | 5 | 2.92 (2.33–4.51) | 152 / 309 | 0 / 0 | 158 / 197 |
| Melious `-1017`, not streamed, cache defeated | 5 | 2.83 (2.25–3.68) | 366 / 584 | 225 / 267 | 366 / 450 |
| Mistral `-1017`, not streamed, cache defeated | 5 | 4.63 (2.14–5.39) | 149 / 287 | 0 / 0 | 119 / 102 |
| Melious `-1017:speed` | 5 | 2.95 (2.14–3.62) | 261 / 663 | 120 / 350 | 315 / 308 |
| Melious `-1017`, `reasoning_effort: none` | 5 | 2.00 (1.56–2.12) | 153 / 348 | 0 / 0 | 277 / 265 |
| Melious `-1017`, `reasoning_effort: high` | 5 | 2.44 (2.23–4.70) | 248 / 628 | 107 / 295 | 288 / 355 |
| Mistral `-1017`, `reasoning_effort: none` | 5 | 3.48 (2.67–4.39) | 159 / 308 | 0 / 0 | 114 / 173 |
| Mistral `-1017`, `reasoning_effort: high` | 5 | 6.96 (4.76–8.93) | 620 / 575 | 478 / 226 | 182 / 200 |
| **Melious alias `deepseek-v4.1-flash`** | 5 | **8.90 (6.57–14.81)** | 782 / 669 | 617 / 358 | 185 / 163 |
| **Melious `-1214`** | 5 | **7.08 (4.91–11.22)** | 546 / 359 | 405 / 272 | 130 / 122 |
| **Melious `-1214`**, second run | 5 | **9.66 (8.70–10.98)** | 633 / 610 | 492 / 364 | 144 / 128 |
| Melious `-1214`, `reasoning_effort: none` | 5 | 2.46 (2.15–2.63) | 149 / 108 | 0 / 0 | 126 / 97 |
| Melious `-1214`, `none`, not streamed | 5 | 2.13 (2.03–3.05) | 152 / 105 | 0 / 0 | 129 / 98 |
| Melious alias, `reasoning_effort: none` | 5 | 3.05 (2.26–3.92) | 159 / 292 | 0 / 0 | 142 / 151 |
| Melious `-1017`, six wakes at once | 3×6 | 4.26 (3.04–4.91) | 310 / 618 | 170 / 287 | 213 / 246 |
| Mistral `-1017`, six wakes at once | 3×6 | 3.26 (2.54–5.28) | 153 / 316 | 0 / 0 | 112 / 173 |
| Melious alias, six wakes at once | 3×6 | 9.97 (5.47–13.90) | 649 / 674 | 494 / 378 | 139 / 145 |

Tokens per second divide a turn's completion tokens by the whole request, so
they include the wait for the first token and understate pure generation
speed; a short reply reads slower than a long one on the same host. The
like-for-like comparison is between rows with similar token counts: `-1017`
produced about six hundred tokens in 1.6–1.7 s, the alias and `-1214` needed
4.7–5.0 s for the same.

Time to first token was 0.34–0.67 s on Melious and 0.62–1.23 s on Mistral.
With reasoning on, the first answer token on Melious came at 0.7–2.2 s on
`-1017` and at 2.8–5.0 s on the alias and `-1214`.

## Through Lotti's own request path

The task-agent inference evaluation runs the production `ConversationRepository`
and `CloudInferenceRepository`. Its default scenario set, 18 wakes, was sent
through the `record` proxy, one sample per row:

| Model, as Lotti sends it | Reasoning | Median wake, s | Slowest wake, s | Set, s | Quality checks | Wakes with no failure |
|---|---|---|---|---|---|---|
| Melious `-1017` | on, provider default | 2.5 | 3.6 | 42 | 130/130 | 18/18 |
| Melious `-1017`, effort `none` | off | 1.4 | 2.3 | 25 | 129/130 | 16/18 |
| Melious `-1214` | on, provider default | 8.8 | 13.5 | 147 | 130/130 | 17/18 |
| Melious `-1214`, effort `none` | off | 2.9 | 5.0 | 57 | 122/130 | 16/18 |
| Mistral `-1017` | off, provider default | 3.4 | 5.6 | 58 | 120/130 | 12/18 |

In-app and direct timings agree for every model, so the request code adds
nothing to the provider's time. That is narrower than "a wake in the app": the
evaluation drives the chat loop on a small fixture task. A real wake also
folds the agent's log with the same model before the loop once the log passes
its token watermark (`AgentWakeMemory.compactAndAssemble`), and carries the
task's real history into every turn; neither was measured here. The quality
columns are one sample each and swing between runs; they show the direction,
that reasoning helps, and no more.

## The production wake workflow

`test/features/ai/eval/penguin_wake_workflow_eval_live_test.dart` drives the
real `TaskAgentWorkflow` (tools, persistence, memory assembly) on the penguin
demo world. Run through the `record` proxy on the `requalification` and
`materialChange` scenarios, every wake passed and every request was HTTP 200.
Times are the sum of the wake's requests:

| Target | Wakes | Wake, s | Opening request | Reasoning tokens |
|---|---|---|---|---|
| Mistral `-1017`, as Lotti sent it | 7 | 3.4–5.1 | 0.6–2.3 s | 0 on every request |
| Melious `-1017`, as Lotti sent it | 14 | 4.7–8.3 | 3.4–6.5 s, 1,600–2,400 tokens | 1,290–2,050 on the opening request, 1–420 after |
| Melious `-1017`, `reasoning_effort: none` injected | 6 | 1.4–3.5 | 0.4–1.4 s | 0 on every request |

Eight of the Melious wakes alternated the model row's reasoning flag off and
on: the opening request was the same 67,146 bytes either way and took as long.
The flag is a label; it sends nothing (see the provider routing concept).

## What differs between the two providers

| | Melious | Mistral |
|---|---|---|
| Model id | `deepseek-v4.1-flash-1017` (also the alias `deepseek-v4.1-flash`, released 2026-09-10, and `-1214`) | `deepseek-v4-1-flash-1017` |
| Catalog reasoning type | `reasoning` for `-1017` and `-1214`, `hybrid` for the alias; no default effort listed | `reasoning_efforts`: `none`, `low`, `high`, `xhigh`, `max` |
| Reasoning when the field is omitted | on | off |
| Price per million tokens | €0.30 in, €1.20 out (`-1017`, `-1214`); €0.20 / €1.00 (alias) | not in the catalog reply |
| Served from | Melious' own capacity in France (`environment_impact`) | behind Cloudflare; region not disclosed |
| Routing | `balanced` by default; `:speed` made no difference | none |
| Quantization | not documented | not documented |
| Rate limit headers | 240 requests/min | 1,300 requests/min, 14M tokens/min |
| `max_tokens` when omitted | the model's maximum, per the docs | not documented; 128K is the model's maximum |

## What differs in Lotti

Traced from `TaskAgentWorkflow` through `CloudInferenceRepository
.generateTextWithMessages` (`lib/features/ai/repository/cloud_inference_generate_more.dart`):

1. **The thinking setting reaches Mistral and not Melious.** The wake builds a
   `CloudInferenceWrapper` with the model row's `geminiThinkingMode`. The
   Mistral branch passes it on as `thinkingMode`; the Melious branch passes only
   `reasoningEffort`, which a wake never sets. On Melious the provider's default
   therefore always applies, and no setting in the app can change it.
2. **On Mistral the setting is dropped for DeepSeek too.**
   `MistralInferenceRepository.reasoningEffortWireValue` sends
   `reasoning_effort` only for `mistralAdjustableReasoningModelIds`, and
   `deepseek-v4-1-flash-1017` is not in that set although Mistral's catalog
   lists five efforts for it. The model is seeded as the profile's thinking
   model and never thinks.
3. **Streaming.** Mistral is always streamed. Melious is sent `stream: false`
   whenever a cost collector is attached, which is every agent wake, so the
   whole reply arrives at once under a 300 s timeout. This costs no time (2.83 s
   against 3.00 s above), only visible progress.
4. **Prompt cache key.** `prompt_cache_key` is sent to Mistral only. Melious
   cached the prefix without one (15,616 of 15,985 prompt tokens).
5. **Prompt profile by exact id.** `TaskAgentEvidenceSynthesis` gives the compact
   scaffold and temperature 0 to the alias `deepseek-v4.1-flash` only. The
   pinned `-1017` and `-1214` get the standard prompt at temperature 0.3.
6. No retries, backoff, extra passes or serialization differences: the report
   editor route applies to two older Melious models, not to DeepSeek.

## Recommendation

1. **On Melious, run task agents on the pinned `deepseek-v4.1-flash-1017`.** It
   was the fastest configuration measured with reasoning on, and the one with
   the best quality checks. Avoid the alias and `-1214` for now.
2. **Give DeepSeek the thinking switch** (items 1 and 2 above). Done with this
   note: each model slot of an inference profile now carries a thinking level,
   sent to Melious as `none` when off and to Mistral as `none` or `high`. That
   makes the two providers comparable and turns the cost of reasoning into a
   choice. Off is the default, which is what Mistral did before; reasoning on
   scored better on quality in the one sample above.
3. **Tell Melious about `-1214` and the alias.** They run at roughly a quarter
   of `-1017`'s speed on the same host. The benchmark's JSON output carries the
   `x-request-id` of every request.
4. **Keep Melious for early model access.** There is no reason to route this
   workload to Mistral for speed while `-1017` is available.

## Limits

- One afternoon, one location, one small wake. Provider speed varies by hour.
- The wake has two turns and about 16,000 prompt tokens. A long task with
  recordings and linked work has more of both and was not measured.
- The 45 s report was not reproduced, and the demo task is smaller than a real
  one: reasoning grows with the task's real context, and Mistral spends none.
  The wake logs `wake stages: … preparationMs=… modelToolsMs=… persistenceMs=…`
  under the `timings` sub-domain, which says which stage holds the time;
  recording a real wake as shown above says which requests do.
