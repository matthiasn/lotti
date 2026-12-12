# 7. Report complexity across Dart library parts

**Question.** Which libraries deserve closer review even though each source
file fits the existing [size rule](../../../test/architecture/file_size_ratchet_test.dart)?
For example, the [capture service](../../../lib/features/daily_os_next/agents/service/day_agent_capture_service.dart)
has 799 lines and [its part](../../../lib/features/daily_os_next/agents/service/day_agent_capture_service_tools.dart)
has 320. They share private state across 1,119 handwritten lines.
That count is a reason to inspect responsibilities, not a defect.

## Implementation

1. Reuse the repository's Dart analyzer tooling and generated-file exclusions.
   Parse library units and resolve each `part` URI relative to its owner.
   Count each handwritten unit once. Report missing, ambiguous or unparseable
   units explicitly. Keep imported libraries separate.
2. Output a stable JSON record per library with paths, line counts, distinct
   imported libraries and mutable instance fields per class. Report individual
   function complexity with file and line. Document how branches, loops,
   catches, boolean operators, switch cases and nested closures are counted.
3. Compare base and head by library. Show the largest changes and the methods
   responsible in a short Markdown report. Let reviewers inspect whether a
   change introduced additional responsibilities or just moved code.
4. Pilot locally, then consider an informational CI artifact. Keep the
   [existing architecture guard](../../../tool/architecture/layer_guard.dart)
   and size baseline unchanged. Do not rank contributors or fail a PR on a
   composite score.

## Acceptance

Use small fixture libraries with and without parts, a generated part, a
broken URI, duplicate references and nested closures. Verify exact totals,
stable ordering and explicit diagnostics. Moving a method into another part
of the same library preserves its complexity and accounts for directive
lines only. Compare the capture example manually. Review the highest deltas
and retain the report only if it reveals actionable design questions.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
