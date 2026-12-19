import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/features/daily_os_next/agents/domain/daily_os_planner_wake_context.dart';

void main() {
  const dayId = 'dayplan-2026-05-25';

  DailyOsPlannerWakeContext build(Set<String> tokens) {
    return DailyOsPlannerWakeContext.fromTokens(
      dayId: dayId,
      triggerTokens: tokens,
    );
  }

  test('triggerTokens are stored unmodifiable', () {
    final ctx = build({dayAgentPlanningDayToken(dayId)});
    expect(() => ctx.triggerTokens.add('x'), throwsUnsupportedError);
  });
}
