---
type: Feature Module
title: Day-planner evaluation and benchmarks
description: The live planning-chat eval, and the offline benchmarks for full-workflow prompt and token cost and for storage cost as history grows.
resource: ../../../test/features/daily_os_next/eval
tags: [daily-os, evaluation, benchmark, testing]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-12-18T23:45:00Z }
stale_after: 2027-03-18
sources:
  - id: eval
    resource: ../../../test/features/daily_os_next/eval
    title: Planning-chat live runner and its read-back helpers
    last_modified: 2026-12-18
  - id: integration
    resource: ../../../test/features/daily_os_next/integration
    title: Pipeline harness and realistic planning scenarios
    last_modified: 2026-12-18
  - id: benchmark
    resource: ../../../test/features/daily_os_next/benchmark
    title: Storage and full-workflow aged-corpus benchmarks
    last_modified: 2026-12-18
---

# Two lanes, and the distinction matters

- **The live runner is opt-in and never in CI.** It spends money against a real
  provider and is non-deterministic, so it **always passes and reports** rather
  than failing — a red build people learn to ignore is worse than no signal.
- **Everything else runs in ordinary CI.** The runner's read-back helpers
  (`eval/framework/`), the fixture-coherence checks on the realistic scenarios,
  and the two aged-corpus benchmarks are deterministic and provider-free.

The capture → draft matrix runner, its constraint scorers and the full-journey
runner went with the wakes they measured (ADR 0181). Their results stay in the
Gym reports under `docs/evaluations/`; the planning chat is now what a run
measures.

# The planning-chat runner

`day_planner_chat_eval_live_test.dart` talks to the planner the way the
[planning chat](planning-chat.md) does: every turn goes through
`DayPlannerChatService` into a real chat wake on the pipeline harness. A case
(`day_planner_chat_eval_cases.dart`) is one conversation — a first turn that
should draft the day, then a change request that should come back as a proposal
on a live day and as a redraft on one still ahead. The runner saves each draft
from its card in between, as the user would
([ADR 0231](../../../docs/adr/0231-a-drafted-day-waits-for-save.md)). The cases
cover a morning check-in with fixed times, an overcommitted afternoon, planning
tomorrow the evening before, "plan tomorrow for me" with nothing named, work no
task holds yet, and "leave the rest open".

```sh
set -a; source .env; set +a
LOTTI_DAY_CHAT_EVAL_LIVE=1 DAY_CHAT_EVAL_PROVIDER_TYPE=mistral \
DAY_CHAT_EVAL_MODEL=deepseek-v4-1-flash-1017 \
  fvm flutter test \
  test/features/daily_os_next/eval/day_planner_chat_eval_live_test.dart
```

The Gym runs it as the `day-chat` suite (default adapter). `passed` is the
objective checks: both turns answered, a plan drafted, the case's `mustPlace`
tasks placed, nothing unrelated placed, the user's fixed times kept, planned
work within capacity where the planner chooses the amount, and a follow-up
proposal made in that turn that touches the block it asked about
(`followUpTouches`). Whether a reply is any good is not scored: the artifact carries the
whole conversation, the drafted blocks, the proposed changes and every tool
answer the model got, for a judge to read.

Three harness details are load-bearing:

- **The clock moves.** A manual wake's run key hashes its enqueue time, so a
  frozen clock gives both turns one key and the second reply overwrites the
  first. Each case starts at its hour and advances in real time.
- **`match_to_corpus` finds what the app would.** `seedScenarioCorpus` takes
  the harness's `Fts5Db` and answers it from the seeded tasks as
  `ftsMatchExpression` would: every word must be a title word, and only the
  last, from two letters on, may be a prefix of one.
- **Tool calls and answers are kept whole.** The workflow deletes its
  conversation at the end of a wake; the runner's recorder copies the messages
  first, since the agent log keeps a tool's result only as "a result
  happened". The artifact's `toolTurns` hold every call's arguments and every
  answer, without the system prompt and context.

# The storage benchmark

`test/features/daily_os_next/benchmark/` seeds a synthetic corpus at 1, 6 and 12
simulated months and measures the operations a user action actually triggers.
Two lanes use the same corpus:

- the ordinary-CI regression gate compares 1 and 12 months using deterministic
  SQL statement counts, returned-row counts and query-plan scan steps; and
- the opt-in diagnostic sweep reports wall-clock medians at all three ages.

Run the diagnostic sweep with:

```sh
fvm flutter test --dart-define=LOTTI_BENCHMARK=1 \
  test/features/daily_os_next/benchmark/
```

The corpus deliberately has the shape a real install has — **a small pending
head over a large terminal ledger** — because leaving every job pending would
measure a backlog nobody has and hide the property under test. The
executor-level counter sees rows before repository mapping or Dart filtering,
so a regression that loads broad history and discards it in memory still
fails. The capture metric invokes the production
`AgentRepository.getCaptureEventMetaForDay` method rather than an equivalent
fixture query. The counter also runs `EXPLAIN QUERY PLAN` for each measured
statement and requires the bounded index family plus equality constraints for
agent, type, and subtype on every `agent_entities` day lookup; this catches a
removed index, broad fallback index, or non-sargable predicate even when the
final row count stays bounded.

The always-on gate's threshold is exactly zero growth. Both corpus sizes expose
the same current day, pending head, empty pending-diff set and seven-day
lookback; only terminal history differs. Each operation is one SQL statement
whose retained-table plan steps use the bounded index family, returning
respectively 1 claim row, 3 capture rows, 6 status rows, 1 ownership row,
0 pending diffs and 7 plans. The test failure names the offending metric and
reports its 1- and 12-month values.

Baseline on a dev machine (median of 9, microseconds; absolute values are
machine-specific, **the slope is the point**):

| metric | 1 month | 6 months | 12 months |
|---|---|---|---|
| `outbox.claimNext` | 157 | 94 | 127 |
| `dayView.captures` | 224 | 144 | 136 |
| `dayView.statusEvents` | 313 | 344 | 159 |
| `dayView.plannerOwnsDay` | 122 | 113 | 86 |
| `planEditor.pendingDiffs` | 80 | 56 | 53 |
| `planWriter.lookback` | 666 | 445 | 262 |

The table was measured on the pre-#3717 corpus of 12 entities per day (360 /
2,184 / 4,380); since 2026-08-02 the corpus seeds 20 per day — plan, three
captures, six status events, four observations as message plus payload, two
change sets — plus one digest-watermark milestone, so 601 / 3,641 / 7,301
entities, with 90 / 546 / 1,095 processing jobs either way. Absolute numbers
need a re-run; the slope argument stands. **Every metric is flat or lower at twelve months than at one**, across a 12×
increase in stored history — the property the partial indexes and day-scoped
subtypes were built for. (Values drifting *down* with size is measurement noise
and cache warming, not a real speedup.)

# The full-workflow wake benchmark

`day_agent_wake_benchmark.dart` uses the same 1 / 6 / 12-month corpus ages and
the production `DayAgentWorkflow`. Identities, prompt construction, tool
dispatch, plan persistence, coordinator digest, knowledge, week context, soul,
day-audio context, log compaction wiring, and agent-repository reads are real;
only provider responses are scripted. Tools drive the same continuation loop
as production, so each wake includes its follow-up provider request. It
reports three wakes separately: the coordinator digest, a chat turn that
drafts the day (`chatDraft`), and the next chat turn proposing a change to
that draft (`chatEdit`):

- `promptBytes`: aggregate UTF-8 bytes in the serialized provider messages
  across every turn in the wake;
- `stablePrefixBytes`: UTF-8 bytes in the system message, the conservative
  byte-identical prefix before volatile user context;
- `inputTokens`: the larger of `TextChunker`'s estimate and UTF-8 bytes / 4,
  summed across turns and including tool schemas;
- `outputTokens`: the same estimate over scripted assistant content and tool
  calls, summed across turns;
- `durationMicros`: monotonic end-to-end workflow time;
- `agentRepositoryReads`: counted `AgentRepository` calls during the wake;
  Journal DB and task-repository reads are not included;
- `captureMetadataRowsReturned`: capture ordering rows returned to the
  workflow for the active workspace — only the digest reads them; this is a
  context-shape metric, while the storage gate independently instruments the
  production day-subtype SQL query;
- `outputTokenCeiling`: the production cap selected for that wake; and
- `providerTurns`: provider requests made by the wake.

The benchmark has an always-on two-day schema smoke and shares the storage
benchmark's opt-in command. Its ordinary-CI age gate compares 1 and 12 months.
Prompt bytes must be identical for every wake because both fixtures expose the
same current day and bounded seven-day context; agent-repository reads must not
grow, and returned capture metadata row counts must be identical. The
in-memory repository counts through one shared read boundary, so a newly used
inherited read cannot bypass the workflow metric. It does not claim to measure
database traversal: the paired storage gate runs the production capture
metadata method under SQL row and query-plan instrumentation. Older plans
therefore must not disappear from or enter the prompt, nor add repository
work. A separate always-on integration assertion verifies that aged plans and
weekly rollups seeded under their production deterministic IDs actually reach
the model-facing `<recent_days>` and `<recent_weeks>` sections:

```sh
fvm flutter test --dart-define=LOTTI_BENCHMARK=1 \
  test/features/daily_os_next/benchmark/
```

Baseline on a dev machine, 2026-12-18 (1 / 6 / 12 months):

| wake | prompt bytes | stable prefix bytes | input tokens | output tokens | agent-repository reads | provider turns | duration range |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chat draft | 42,624 / 42,624 / 42,624 | 17,673 / 17,673 / 17,673 | 17,562 / 17,562 / 17,562 | 107 / 107 / 107 | 17 / 17 / 17 | 2 / 2 / 2 | 7.7–21.6 ms |
| Chat edit | 42,963 / 42,963 / 42,963 | 17,673 / 17,673 / 17,673 | 17,648 / 17,648 / 17,648 | 118 / 118 / 118 | 22 / 22 / 22 | 2 / 2 / 2 | 6.3–13.6 ms |
| Digest | 24,916 / 24,916 / 24,916 | 6,955 / 6,955 / 6,955 | 10,397 / 10,397 / 10,397 | 55 / 55 / 55 | 26 / 26 / 26 | 2 / 2 / 2 | 6.5–72.8 ms |

Every size-dependent value is byte-for-byte flat across a twelvefold age
increase. Stopwatch variation is scheduler noise; prompt growth and read-count
growth are both zero.
