# 2. Resolve dates by calendar day

**Contract.** Relative due anchors use the caller's calendar. Absolute dates
must describe a possible instant or date. Existing valid offsets, date-only
inputs and the absence of an anchor retain their meaning.

## Implementation

1. Exercise the [shared resolver](../../../lib/features/daily_os_next/agents/service/day_agent_capture_service.dart)
   directly and through direct creation and [proposal dispatch](../../../lib/features/daily_os_next/agents/service/day_agent_plan_tool_dispatcher.dart).
   Use the examples in the report as failing cases. Assert year, month, day,
   time and zone. Check that bad input stops before persistence.
2. Replace elapsed-day addition with
   [`addCalendarDays(1)`](../../../lib/utils/date_utils_extension.dart).
   Check the [end-of-day conversion](../../../lib/utils/day_agent_capture_helpers.dart)
   separately. It currently distinguishes local time and UTC. If using a
   named-zone fixture, preserve its location through this step too.
3. Validate calendar components before accepting a parsed ISO value. Compare
   the source calendar fields before converting an explicit offset to UTC.
   Preserve valid inputs that cross midnight in UTC and reuse the tool's
   structured error for impossible ones.
4. Audit day loops and `.difference(...).inDays` in goals, charts,
   relationships and agent projections. Classify each as calendar math,
   normalized UTC dates or elapsed time. Change only sites with a failing
   example. Keep elapsed timeouts and valid UTC bucketing intact.

## Acceptance

- [ ] Both Berlin transitions in the report pass with a fixed clock, including
      a control in UTC. Results are independent of the test host's timezone.
- [ ] Leap day, month and year rollover, blank input, invalid dates and signed
      offsets have explicit expectations through both callers.
- [ ] A tagged property test generates valid dates and checks the next date
      against an independent calendar construction. Include a short day and
      a long day. Do not compute the oracle with the helper under test.
- [ ] Add cases to the [date utility tests](../../../test/utils/date_utils_extension_test.dart)
      only if their implementation changes. Document any other confirmed
      calendar defects separately with the input that exposes each one.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
