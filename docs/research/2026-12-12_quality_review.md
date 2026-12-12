# Lotti quality review · 12 December 2026

**Start with task retries and calendar dates.** A retry can leave two real
tasks for one capture. A daylight-saving transition can move a deadline by a
day. Both have small, observable examples that can become regression tests.
Treat the restore handoff as a prerequisite for exposing restore to users.

This targeted review covers [main at 8a11c0d6d9](https://github.com/matthiasn/lotti/commit/8a11c0d6d9db433100e3ceaf3426ce69aff9d083).
It updates the review of 1.1.122. The date results below were reproduced.
Other risks come from tracing code and tests. The performance work proposes
measurements. No production incidents or benchmark regressions are assumed.

## Implementation order

Each plan describes a separate change with its own acceptance criteria.
Effort is relative to the other proposals. The first four address correctness.
The remaining four give maintainers better ways to detect regressions.

| Order | Plan | First verifiable outcome | Effort |
| --- | --- | --- | --- |
| 1 | [Safe retries for captured tasks](../implementation_plans/2026-12-12_quality/01_capture_retries.md) | One task and one active link after an interrupted write | Medium |
| 2 | [Calendar dates and input validation](../implementation_plans/2026-12-12_quality/02_calendar_dates.md) | Tomorrow lands on the next local date in both clock transitions | Small |
| 3 | [Durable restore commitment](../implementation_plans/2026-12-12_quality/03_restore_commit.md) | Recovery preserves every restore acknowledged as complete | Medium |
| 4 | [Async failures and report history](../implementation_plans/2026-12-12_quality/04_async_failures.md) | Old reads cannot erase new history and two saves survive the same second | Medium |
| 5 | [Explicit dependencies](../implementation_plans/2026-12-12_quality/05_dependency_injection.md) | Journal creation and inference can be exercised with injected collaborators | Medium |
| 6 | [Benchmarks with years of history](../implementation_plans/2026-12-12_quality/06_history_benchmarks.md) | Work for a fixed request is measured as unrelated history grows | Medium |
| 7 | [Library complexity reporting](../implementation_plans/2026-12-12_quality/07_library_complexity.md) | Reviewers can see the size of a library across all of its parts | Small |
| 8 | [Targeted mutation testing](../implementation_plans/2026-12-12_quality/08_mutation_testing.md) | A pilot determines whether an optional CI report is worth its cost | Medium |

## Findings

### 1. A direct capture retry can create another task

[Direct task creation](../../lib/features/daily_os_next/agents/service/day_agent_capture_service_tools.dart)
validates the category, creates a task and attempts agent assignment before
loading the optional capture item. The later transaction covers the parsed
item and link. A failure there can leave the task persisted with no link.
Replaying the call can create a second task. A missing or foreign item can
also leave an unlinked task even though a capture ID was supplied.

The scope has narrowed since 1.1.122. [Chat turns](../../lib/features/daily_os_next/agents/workflow/day_agent_strategy.dart)
reject direct creation. [Approved proposals](../../lib/features/daily_os_next/agents/service/day_agent_task_proposals.dart)
already derive the task ID from the proposal and can reuse a previous write.
The direct path still omits that argument.

### 2. Two callers share a calendar error

Both direct creation and [proposal dispatch](../../lib/features/daily_os_next/agents/service/day_agent_plan_tool_dispatcher.dart)
use [`dueFromAnchor`](../../lib/features/daily_os_next/agents/service/day_agent_capture_service.dart).
It adds 24 elapsed hours before selecting the end of tomorrow. A standalone
probe ran the helper and [`endOfDay`](../../lib/utils/day_agent_capture_helpers.dart)
from this revision with the pinned Dart SDK and `TZ=Europe/Berlin`.

| Local input | Anchor | Observed result | Expected |
| --- | --- | --- | --- |
| 28 Mar 2026, 23:30 | `tomorrow` | 30 Mar, 23:59:59.999 | End of 29 Mar |
| 25 Oct 2026, 00:30 | `tomorrow` | 25 Oct, 23:59:59.999 | End of 26 Oct |
| Any reference date | `2026-02-30` | 2 Mar, 00:00 | Invalid date error |

The last row comes from Dart normalizing overflowing fields. An impossible
date can pass the current malformed-input check and reach persistence.

### 3. Restore can signal completion before its journal is durable

[ProfileSwitcher](../../lib/features/profiles/service/profile_switcher.dart)
signals completion and releases its busy flag before the
[coordinator](../../lib/features/backup_restore/service/profile_restore_coordinator.dart)
calls `swap.commit()`. If the marker write fails, the new profile may be
usable while [startup recovery](../../lib/features/backup_restore/service/profile_root_swap.dart)
still rolls it back. Subsequent edits could disappear on relaunch. A cleanup
failure after the marker has the opposite recovery semantics. There is no
user-facing restore action at this revision. The risk concerns the upcoming
integration.

### 4. Report history can go stale, collide or become expensive to load

The [controller](../../lib/features/system_health/state/system_health_controller.dart)
protects a newly generated document from a late initial read. That same read
can still replace the whole history after a newer refresh. Listing errors
can escape the initial unawaited call or appear as analysis failures after
a successful run.

The [store](../../lib/features/system_health/service/system_health_report_store.dart)
names files to the second. Two reports with the same timestamp target one
path. Listing reads every Markdown body, including when `loadLatest()` calls
it. The page itself uses the list for history. Plan 4 covers correctness and
compatible storage changes. Plan 6 measures how much data the page reads.

## Where the existing checks help

The [layer baseline](../../tool/architecture/baseline.json) has no exceptions.
The [file-size baseline](../../test/architecture/file_size_baseline.json)
allows one file above 1,000 lines, `agent_domain_entity.dart` at 1,248.
Keep both checks. A file limit cannot describe how many collaborators share
one library's private state.

The [dependency baseline](../../tool/di/baseline.json) now records **420
lookups and 127 registration checks across 234 files**, down from 559 total
uses across 239 files in the original review. These are counts of recorded
allowances. The next migrations should target operations where hidden
dependencies make failure tests hard to write.

Build on the [shared testing conventions](../../knowledge/conventions/testing.md),
the [Daily OS cost checks](../../test/features/daily_os_next/benchmark/)
and the [reload contract](../../knowledge/conventions/stay-while-reload.md).
For every proposed fix, first demonstrate the failure, then repeat the test
with the fix reverted. Use deterministic clocks, controlled completions and
synthetic histories. Keep broader runs in CI and publish the exact cases
and measurements that justify any new gate.
