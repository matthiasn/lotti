# Live task-agent inference on DeepSeek V4.1 Flash via Mistral

**13 December 2026 · Lotti `dcf9b69468` (#5363)** · [Per-call data](./2026-12-13_deepseek_mistral_calls.csv) · [Mistral Large comparison](./2026-12-13_mistral_large_live_benchmark.md) · [Offline baseline](./2026-12-13_agent_request_prefix_benchmark.md)

The run covered 32 synthetic wakes and four additional opening replays,
71 live inferences in total. The estimated total cost was $0.04292.

**Keep the default tool set for now.** Narrowing the tools cut input tokens
by 18.9% across 12 matched pairs of changed tasks. The default cost less
in nine pairs. One unusually expensive pair reversed the aggregate ranking.
A cheaper successful wake has yet to be demonstrated for this model.

## Changed tasks

Each arm saw four log appends, four checklist edits and four parent-project
report changes on the same synthetic task. The workflow completed every
wake with six checklist actions and a saved report. The evaluation also
checks content, coverage of the planned steps and unsupported claims.

| Measurement | Default | `narrowToolSurface` |
|---|---:|---:|
| Tools on opening → follow-up | 23 → 23 | 15 → 16 |
| Wakes / inference calls | 12 / 24 | 12 / 24 |
| Full evaluation passes | 12 / 12 | 11 / 12 |
| Input tokens | 331,855 | 269,053 |
| Cached input tokens | 312,960 | 251,776 |
| Uncached input tokens | 18,895 | 17,277 |
| Output tokens | 5,864 | 5,786 |
| Cached share of input | 94.31% | 93.58% |
| Cached share on opening calls | 89.42% | 93.27% |
| Cached share on follow-ups | 99.11% | 93.85% |
| Median time to first streamed content or tool delta, all calls | 592 ms | 527 ms |
| Median workflow duration | 2.540 s | 2.370 s |
| Estimated total cost | $0.014896 | $0.013889 |
| Estimated cost per wake | $0.001241 | $0.001157 |
| Estimated cost per passing wake, including failed attempts | $0.001241 | $0.001263 |

- **Price sensitivity.** In the second append pair, after a 52.4 s gap
  between runs, the default opening got zero cached tokens out of 13,727.
  The narrower opening that followed got 5,888 of 10,439. The pair cost
  $0.004826 versus $0.002858. Keeping all pairs gives the narrower
  setting a 6.8% lower estimated total. Excluding that one pair as a
  sensitivity check makes it 9.5% more expensive on the other 11 pairs.
  Each setting was faster in six pairs. The sample is too small to
  establish a consistent latency advantage.
- **Changing tools between calls.** The default follow-ups used 1,489
  uncached tokens in total, versus 8,863 with narrower tools. The
  [staged strategy](../../lib/features/agents/tools/task_agent_staged_tool_exposure.dart)
  withholds `update_report` until the second turn. The comparison changes
  gating and staging together. It cannot attribute the difference to
  either mechanism alone.
- **Behavior.** The third narrow append failed the existing report assertion
  against “no due date”. This was a wording failure. All six intended actions
  were present. In the changed cases each arm also proposed a time estimate
  once. A proposal is subject to review. It does not imply a user-approved
  change.

## Other live observations

The initial unmodified workflow run saw zero cached tokens on the first
13,685-token call and 13,824 of 13,917 on the follow-up. Mistral reported
50.08% cached input for the wake as a whole. A single whole-wake percentage
hides the difference between the two calls.

Both settings passed all three repeats of the original input. The default
used three calls on each of those runs and the narrower setting used two.
The narrower setting also proposed a time estimate in two of those three
runs. These repeats are reported separately because the default prompt had
already been sent in the initial run. The stock end-to-end harness omits
cached counts from its report, so the temporary test copy added a field for
this comparison. Per-call cached counts from Lotti matched the streamed
Mistral usage on all 63 calls across the 30 paired workflow runs, including
the zero. Input token totals reconciled for each wake.

## Identical opening requests after a delay

| Gap | Cached / input | First delta | Request duration |
|---:|---:|---:|---:|
| 0.31 s | 13,568 / 13,685 | 463 ms | 634 ms |
| 15.01 s | 13,568 / 13,685 | 487 ms | 584 ms |
| 45.01 s | 13,568 / 13,685 | 1262 ms | 1432 ms |
| 60.01 s | 13,568 / 13,685 | 771 ms | 910 ms |

All four replays reused 99.15% of the input. The 60-second hit makes
a fixed expiry at 52 seconds an inadequate explanation for the earlier
miss.

Each replay sent the captured opening POST byte for byte, including the same
model, tool definitions and cache key. The first replay followed the setup
wake's last call. Later gaps start at the prior response's end. These are
separate live inferences whose proposed tools were never executed. One
observation per interval cannot establish a cache lifetime or eviction
policy.

## Measurement method and limits

- The [live workflow test](../../test/features/ai/eval/local_task_agent_workflow_eval_live_test.dart)
  drove production `TaskAgentWorkflow.execute`, conversation handling and
  the Mistral serializer against `deepseek-v4-1-flash-1017`. All timestamps
  and data in the task fixture were synthetic. Each wake started with a
  fresh in-memory harness. This measures repeated inference on controlled
  inputs. It does not simulate a continuously evolving user journal.
- A temporary test copy varied the existing `narrowToolSurface` constructor
  option and fixture inputs. The change cases added a note that work was
  pending, inserted a completed unrelated item into the fixture's checklist
  JSON, or reworded the parent project's summary. Within each pair, the
  user and system messages matched. Each setting went first twice per
  change type. The test assertions stayed intact. The original fixture uses
  inline task details, without a live synced event-log store.
- Two serial batches contained the paired workflows. The first included
  three repeat pairs and one pair per edit type. The second added three
  more pairs per type. Both settings shared the same synthetic agent.
  Cache state and server routing were uncontrolled. The CSV lists actual
  send order. A blank gap marks a new process. Timings include network
  overhead and fresh upstream HTTP connections. First delta measures when
  client code observed a nonempty delta, which may contain a tool call.
- The loopback relay forwarded requests to Mistral, collected usage from
  streaming responses and retained only numeric measurements and fixed
  labels in the attached data. Cached fractions use sums of tokens.
  Estimated USD uses [Mistral's standard global pricing](https://docs.mistral.ai/inference/pricing)
  on the run date, per million tokens. Uncached input costs $0.30,
  cached input $0.007 and output $1.20. No invoice or account discounts
  were consulted.
- In the CSV, `full` denotes the default configuration, `narrow` the
  opt-in configuration, and `check` the checklist case. The first edit
  pair for each change type has no numeric suffix. Workflow measurements
  and assertion outcomes appear on each wake's first row. Empty values
  are unavailable or inapplicable. See the [column guide](./2026-12-13_mistral_large_live_benchmark.md#reading-the-call-data)
  for scoring and timing fields shared by both files.

## Next experiment

Compare a stable, precondition-filtered tool set on both turns with
the current default and the staged variant. Preserve the existing
authorization checks. Counterbalance which configuration goes first after
each gap. Measure cost per passing wake, extra proposals, cached input
on follow-ups and completion latency over a larger range of tasks.
