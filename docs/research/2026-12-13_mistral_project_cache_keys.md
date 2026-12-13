# Do Mistral routing keys improve project prompt reuse?

**13 December 2026 · DeepSeek V4.1 Flash on Mistral · [96 live calls](2026-12-13_mistral_project_cache_keys.csv)**

Both conditions reused **32,384 of 71,242 repeat input tokens (45.46%)**.
The experiment found no overall cost advantage. The small timing difference
doesn't establish a latency benefit. Mistral describes the
[cache key](https://docs.mistral.ai/inference/conversations/advanced/prompt-caching)
as a routing hint. The unkeyed requests also got cache hits.

| Repeat schedule | Hits with key | Hits without key | Median first delta with key | Without key |
|---|---:|---:|---:|---:|
| Immediate | 5/8 | 7/8 | 346 ms | 338 ms |
| Staggered | 6/16 | 4/16 | 370 ms | 382 ms |
| Combined | 11/24 | 11/24 | 354 ms | 364 ms |

## What ran

- A temporary test captured the opening messages and six tools from the
  [project workflow fixture](../../test/features/agents/workflow/project_agent_workflow_test.dart)
  at `1113b3fa21` with the seeded project directives, an active synthetic
  project and no linked tasks. A separate client replayed them to Mistral
  chat completions with `deepseek-v4-1-flash-1017`, streaming, temperature
  0.3, automatic tool choice and a 32-token output cap.
- Each block had two independent synthetic prefixes. A random marker at the
  start of each system message limited cross-warming. The keyed arm reused
  a stable 64-character HMAC digest for its two calls. The other omitted
  `prompt_cache_key`. The client alternated which arm went first by block.
  Each repeat changed the final trigger from `entity-a` to `entity-b`.
- For immediate repeats the client sent each pair back to back. For staggered
  repeats it primed all 32 prefixes first, then revisited them in order at
  least 20 seconds after each prime completed. All 48 primes reported zero
  cached tokens. Every hit reported 2,944. The first delta is the first
  streamed content, reasoning or tool call observed by the client.

These are opening-request probes. They don't measure completed wakes, tool
continuations, output quality or typical scheduled intervals. Independent
markers vary the prefixes slightly and server placement was uncontrolled.
The two schedules point in different directions. Measure each workflow
over its own wake intervals before attributing savings to the key or
extrapolating the [task benchmark](2026-12-13_deepseek_mistral_live_benchmark.md).
