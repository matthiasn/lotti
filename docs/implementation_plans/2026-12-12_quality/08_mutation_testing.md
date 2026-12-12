# 8. Pilot targeted mutation testing in CI

**Decision to make.** Would a small, optional CI report reveal missed behavior
at a reasonable cost? The [testing convention](../../../knowledge/conventions/testing.md#mutation-testing)
currently calls for manual, per-file checks. Begin there. Moving to a
recurring run requires evidence and agreement to revise that convention.

## Manual pilot

1. Follow the [isolated tool setup](../../../test/README.md#mutation-testing-with-dart_mutant).
   Record the SDK, resolved tool version, source commit, test mapping and
   elapsed time. Keep the tool outside the app's dependency graph.
2. Start with [calendar utilities](../../../lib/utils/date_utils_extension.dart)
   and [their tests](../../../test/utils/date_utils_extension_test.dart).
   Run the unchanged tests first. Select a second pure decision function
   from sync conflict resolution, scheduling or goal evaluation only after
   the first run has been triaged.
3. Inspect each surviving change. Classify it as a behavioral gap, equivalent
   implementation, irrelevant noise or behavior exercised in another file.
   Check the test mapping before adding an assertion. For real gaps, write a
   minimal test and rerun the specific mutation to demonstrate detection.
4. Save an example diff, affected behavior, test added, runtime and triage
   time. Treat timeouts, tool failures and compilation errors separately
   from surviving mutations.

## Optional CI experiment

If the manual runs reveal useful gaps, propose a bounded, manually triggered
Buildkite job. Use a disposable checkout, a pinned tool version, an explicit
target list and a runtime cap derived from pilot results. Run serially within
a checkout to avoid Flutter build collisions. Publish a machine-readable
report and short triage summary with the revision and test mapping.

## Acceptance and stop conditions

Repeat on the same revision and explain any differences. Compare actionable
gaps found against compute and review time. Propose a small rotating schedule
only if runs are reproducible, affordable and consistently useful. Otherwise
keep the documented manual workflow and remove any experimental job.
No repository-wide run, mutation percentage threshold or merge gate is
part of this plan.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
