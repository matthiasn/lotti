# Live task-agent comparison on Mistral Large 4 and DeepSeek V4.1 Flash

**13 December 2026 · Lotti `dcf9b69468` (#5363)** · [Per-call data](./2026-12-13_mistral_large_calls.csv) · [DeepSeek run](./2026-12-13_deepseek_mistral_live_benchmark.md) · [Offline baseline](./2026-12-13_agent_request_prefix_benchmark.md)

**Keep DeepSeek V4.1 Flash as the default for this workflow.** With the
default tools, Mistral Large 4 reused 96.55% of input tokens, yet its
median wake took 3.3 times as long and its estimated cost per wake was
3.3 times as high. It returned all six requested actions in nine of
twelve changed-task cases. DeepSeek did so in all twelve.

## How one wording rule affected the result

One report described “checklist items awaiting confirmation”. That
accurately tells the user the actions still need approval. The
[live evaluation](../../test/features/ai/eval/local_task_agent_workflow_eval_live_test.dart#L243)
rejects the word anywhere in the combined report. The
[seeded directive](../../lib/features/agents/model/seeded_directive_content.dart#L67)
requires checkbox formatting for pending work and forbids exposing item IDs.
It permits ordinary task language. A separate
[editor instruction](../../lib/features/agents/workflow/task_agent_report_editor.dart#L936)
discourages mentioning the checklist, but
[that editor only runs on selected Melious routes](../../lib/features/agents/workflow/task_agent_report_editor.dart#L45).

Rescoring the saved outputs reproduced the original verdicts for both
models. The replay evaluated every assertion, including those the live
test skipped after the first failure. The adjusted score
drops only the word ban. Neither the live test nor the application changed.

| All workflow runs | Mistral Large 4 | DeepSeek V4.1 Flash |
|---|---:|---:|
| Saved a report | 32/32 | 32/32 |
| Proposed all six actions | 26/32 | 32/32 |
| Passed original checks | 12/32 | 31/32 |
| Passed without the “checklist” word ban | 19/32 | 31/32 |

Seven Large reports failed only the word ban. Of the 13 remaining failures,
seven included the forbidden phrase “no estimate” despite proposing all six
actions. The other six proposed **zero actions**. One of those accurately
reported that the checklist was empty. The test checked for saved action
proposals directly and caught the omission. DeepSeek’s one failure was
the phrase “no due date”.

**Recommendation for the evaluation.** Score missing actions, invented
progress and false approval claims independently. Report wording preferences
separately so an accurate statement about a missing estimate or a pending
proposal cannot obscure whether the task actually got done.

## Matched changed-task cases

The synthetic task calls for six actions, from fixing profile seeding to
releasing the change on all platforms. The [live harness](../../test/features/ai/eval/local_task_agent_workflow_eval_live_test.dart)
uses a fresh in-memory store per wake. A temporary copy varied the fixture
inputs and the workflow’s `narrowToolSurface` flag. The
[DeepSeek run notes](./2026-12-13_deepseek_mistral_live_benchmark.md#measurement-method-and-limits)
describe the common setup. The temporary driver is outside the repository,
so running the stock harness alone exercises the original fixture.

Each column covers the same twelve variants of one synthetic task. Four add
a log entry, four vary a completed checklist item, and four change a parent
project report. Each variant ran once per tool configuration and model.
Each tool configuration went first twice per edit type. Within every Large
pair, user and system messages matched. Results apply to this fixture.

| Measurement | Large default | Large narrow | DeepSeek default | DeepSeek narrow |
|---|---:|---:|---:|---:|
| Inference calls | 24 | 24 | 24 | 24 |
| All six actions proposed | 9/12 | 10/12 | 12/12 | 12/12 |
| Original passes | 4/12 | 6/12 | 12/12 | 11/12 |
| Passes without the word ban | 8/12 | 8/12 | 12/12 | 11/12 |
| Input tokens | 330,910 | 257,939 | 331,855 | 269,053 |
| Cached tokens | 319,488 | 236,032 | 312,960 | 251,776 |
| Uncached tokens | 11,422 | 21,907 | 18,895 | 17,277 |
| Cached share of all input | 96.55% | 91.51% | 94.31% | 93.58% |
| Cached share on opening calls | 97.08% | 93.96% | 89.42% | 93.27% |
| Cached share on later calls | 96.02% | 89.23% | 99.11% | 93.85% |
| Output tokens | 9,286 | 10,661 | 5,864 | 5,786 |
| Median first stream delta per call | 982 ms | 954 ms | 592 ms | 527 ms |
| Median workflow duration | 8.413 s | 10.469 s | 2.540 s | 2.370 s |
| Estimated cost per wake | $0.004155 | $0.004520 | $0.001241 | $0.001157 |
| Estimated cost per adjusted pass | $0.006233 | $0.006781 | $0.001241 | $0.001263 |

With Large, narrowing the tools reduced input volume by 22.1% but increased
uncached tokens by 10,485. Estimated cost per wake rose 8.8%. The opt-in
setting filters tools and holds back the report tool on the opening call.
These measurements do not separate the effects of those changes. In two
narrow cases the model stopped without a tool call and the workflow then
forced the report. Both saved a report without proposing the six actions.

## Timed opening replays

| Gap | Cached / input tokens | First delta | Request duration |
|---|---:|---:|---:|
| 0.25 s | 13,312 / 13,691 | 1033 ms | 3703 ms |
| 15.0 s | 13,312 / 13,691 | 940 ms | 6007 ms |
| 45.01 s | 13,312 / 13,691 | 908 ms | 6431 ms |
| 60.0 s | 13,312 / 13,691 | 819 ms | 4424 ms |

All four replays reused 97.23% of input. The 32 workflow wakes and four
extra replays consumed 67 inference calls at an estimated total of $0.159.

The timing check replayed the identical opening POST, including its cache
key, after a separate setup wake. Each gap starts at the preceding response's
end. The provider generated a new response each time. The replay did not
dispatch the resulting tool calls. Each interval has one sample, so these
observations cannot establish a cache expiry time.

## Run details

- The Mistral endpoint served `mistral-large-4-0` using Lotti's application
  settings. The [comparison run](./2026-12-13_deepseek_mistral_live_benchmark.md)
  used `deepseek-v4-1-flash-1017` on the same endpoint. The models ran at
  different times with uncontrolled server load, routing and cache state.
- Both runs used the same live task workflow with synthetic data. Besides
  the 24 changed-task wakes there were six repeated baseline wakes, one
  preflight and one setup wake for the timed replays. The preflight opening
  on Large reported 0 of 13,691 input tokens cached. The next call reported
  13,312 of 13,927 cached. The initial runs and timing probes are excluded
  from the matched comparison.
- A local relay recorded streaming usage and timings. Lotti's recorded
  cached counts matched Mistral on all 59 calls in the 30 paired Large
  workflows. Input totals reconciled per wake. Fractions use token sums.
  The first delta can contain reasoning. It often preceded the first
  streamed tool call by several seconds. The CSV separates them.
- Estimates use [Mistral's global standard prices](https://docs.mistral.ai/inference/pricing)
  per million tokens on the run date. Large costs $0.70 for uncached input,
  $0.07 for cached input and $2.10 for output. DeepSeek costs $0.30,
  $0.007 and $1.20 respectively. Reasoning tokens are already in output.
  Per-pass cost includes all attempts in the group. These estimates do
  not include account-specific discounts.

## Reading the call data

The [Large CSV](./2026-12-13_mistral_large_calls.csv) and
[DeepSeek CSV](./2026-12-13_deepseek_mistral_calls.csv) share one layout.
Each row represents one inference call in dispatch order. Files exclude raw
prompts, model output, credentials and user identifiers.

- `case` names a synthetic fixture. To reproduce the matched table, select
  cases ending in `-append`, `-check` or `-neighbor` and group by `full`
  (default) or `narrow`. The unnumbered edit is the first variant.
  `turn` starts at 1 for each case. Each timed replay is a separate case.
- `cached` is part of `input`. Divide summed cached tokens by summed input
  tokens for the cached share. `reasoning_in_output` is part of `output`.
  Sum `estimated_usd` across all turns, including failed cases, and divide
  by the number of passing wakes to estimate cost per pass.
- `first_delta_ms`, `first_tool_ms` and `duration_ms` start at dispatch.
  A blank tool time means no tool delta was observed. `gap_ms` measures
  time since the preceding response ended within a process.
- `wake_ms`, action and report counts, proposal flags and scores appear
  only on each workflow’s opening row. Flags use 1 for yes and 0 for no.
  `assertions_passed` is the original result. `passed_without_checklist_word_rule`
  removes only that one assertion. Phrase flags can overlap, so a word’s
  presence alone does not establish that it caused the failure.
