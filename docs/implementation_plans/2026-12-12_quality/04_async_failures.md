# 4. Keep report history correct across overlapping work

**Contract.** A completed analysis stays readable even when writing or
refreshing history fails. Users can retrieve every successful save and a late
response cannot undo a more recent selection.

## First change · controller ordering

In the [controller](../../../lib/features/system_health/state/system_health_controller.dart),
give each history request a generation. Apply a completion only while mounted
and current. Keep the last good list on a read failure. Handle listing errors
locally with redacted diagnostics so an initial error is observed and a later
one cannot turn successful analysis into a failed run. Preserve explicit
selection and the current document while work is pending.

Use controlled completions in the [controller tests](../../../test/features/system_health/state/system_health_controller_test.dart).
Start the initial read, finish an analysis, return the refreshed list and
then release the old read. Repeat with errors and disposal between stages.
Assert the document, selected path, complete history, failure and busy state.

## Second change · collision-free storage

1. In the [store](../../../lib/features/system_health/service/system_health_report_store.dart),
   reserve a unique destination per save even for identical clock readings.
   Stage complete content before publishing. Define a stable tie breaker for
   equal timestamps. Retain the old filename parser for existing reports.
2. Separate history metadata from full bodies. Keep the window dates used by
   [the page](../../../lib/features/system_health/ui/system_health_page.dart)
   through a bounded header read or rebuildable index. Load full Markdown on
   selection. For a late selection read, check that its path is still selected.
3. Share newest-readable lookup with initial restoration. Inspect candidates
   in order and stop at the first readable document. Remove any unused helper
   after migrating callers. Use stable report identity for history rows.

## Acceptance

- [ ] A listing failure causes no uncaught async error. A failed save still
      leaves the analysis readable. Refresh preserves the last good history.
- [ ] [Store tests](../../../test/features/system_health/service/system_health_report_store_test.dart)
      recover both bodies after two simultaneous saves at a fixed instant.
      Mixed legacy and new files sort consistently after reopening.
- [ ] Ignore partial files and fall back from an unreadable newest document.
      Verify that an older body is never read once a usable document is found.
- [ ] Apply [plan 6](06_history_benchmarks.md) to compare bytes read before
      and after the change. Capture the page before any visual work.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
