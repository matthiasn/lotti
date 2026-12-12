# 6. Measure work as history grows

**Question.** How much extra work does a fixed request perform when someone
adds years of unrelated data? Start with report history and journal paging.
Use the [Daily OS benchmark examples](../../../test/features/daily_os_next/benchmark/)
and their [measurement contract](../../../knowledge/features/daily_os_next/evaluation.md).

## Experiment

Build seeded synthetic fixtures for one month, one year and five years.
Hold the requested records, page size and clock fixed. Grow only older or
unrelated records. Add a separate case that grows the requested result to
distinguish necessary work from accidental full scans. Generate fixtures
outside the measured region and verify the returned IDs or content first.

| Workload | Fixed request | Primary measurements |
| --- | --- | --- |
| System health | Open newest report and list windows | Full bodies opened and bytes read |
| Journal | Load first page, then insert one entry | Queries and rows materialized per operation |
| Tasks | Filter and sort a fixed page | Rows read and objects sorted |
| Sync | Replay the same offline batch | Database operations per event and remaining backlog |
| Search | Request the first page of fixed matches | Rows materialized and elapsed time |
| Agents | Wake against a fixed active day | Queries, context size and selected entities |
| Backup | Stage a growing profile | Peak memory, temporary bytes and output size |

## Rollout

1. Record revision, seed, SDK, platform, data volume and cold or warm cache.
   Run repeat samples on the same worker. Report medians and ranges for time
   and memory. Keep machine-dependent observations diagnostic.
2. Measure the unmodified implementation before [changing report storage](04_async_failures.md).
   Assert that a readable newest report costs one full body read afterward.
   Count bounded metadata reads separately. For journal paging, isolate the
   query from fixture writes and background activity.
3. Propose deterministic limits from observed counts and the query contract.
   Prove each limit catches a deliberately reintroduced full read or per-row
   query. Tag expensive scenarios for the performance lane.

## Acceptance

Publish the fixture recipe and before/after counts with the implementing PR.
For fixed requests, verify equal content across history sizes. For growing
results, verify the expected IDs and content at each size against the fixture.
Enable a check only after repeat runs agree and a known regression fails.
Expand one workload at a time. Keep slower diagnostic runs opt-in.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
