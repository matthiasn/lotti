import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_wake_progress.dart';

final _t0 = DateTime(2026, 11, 3, 21);

DayAgentWakeProgress _wake({
  String dayId = 'dayplan-2026-11-04',
  DayAgentWakeStep step = DayAgentWakeStep.callingModel,
  DateTime? stepStartedAt,
  List<DayAgentWakeStepTiming> completedSteps = const [],
  List<DayAgentModelTurn> turns = const [],
}) => DayAgentWakeProgress(
  dayId: dayId,
  runKey: 'run-1',
  step: step,
  startedAt: _t0,
  stepStartedAt: stepStartedAt ?? _t0,
  completedSteps: completedSteps,
  turns: turns,
);

void main() {
  group('DayAgentWakeProgress', () {
    test('sums tokens over the turns that reported usage', () {
      final wake = _wake(
        turns: const [
          DayAgentModelTurn(index: 0, inputTokens: 1000, outputTokens: 50),
          DayAgentModelTurn(index: 1, inputTokens: 1200),
          DayAgentModelTurn(index: 2),
        ],
      );

      expect(wake.inputTokens, 2200);
      expect(wake.outputTokens, 50);
    });

    test('timeIn adds every visit of a step plus the running one', () {
      final wake = _wake(
        stepStartedAt: _t0.add(const Duration(seconds: 10)),
        completedSteps: const [
          DayAgentWakeStepTiming(
            step: DayAgentWakeStep.callingModel,
            elapsed: Duration(seconds: 4),
          ),
          DayAgentWakeStepTiming(
            step: DayAgentWakeStep.runningTool,
            elapsed: Duration(seconds: 1),
          ),
        ],
      );
      final now = _t0.add(const Duration(seconds: 13));

      expect(
        wake.timeIn(DayAgentWakeStep.callingModel, now: now),
        const Duration(seconds: 7),
      );
      expect(
        wake.timeIn(DayAgentWakeStep.callingModel),
        const Duration(seconds: 4),
        reason: 'without a now, only closed visits count',
      );
      expect(
        wake.timeIn(DayAgentWakeStep.runningTool, now: now),
        const Duration(seconds: 1),
      );
    });

    test('a finished wake no longer accrues time in its last step', () {
      final wake = _wake(step: DayAgentWakeStep.completed);

      expect(wake.isFinished, isTrue);
      expect(
        wake.timeIn(
          DayAgentWakeStep.completed,
          now: _t0.add(const Duration(minutes: 5)),
        ),
        Duration.zero,
      );
    });

    test('copyWith keeps identity fields and replaces the given ones', () {
      final wake = _wake();
      final updated = wake.copyWith(
        step: DayAgentWakeStep.failed,
        modelId: 'model-a',
        promptChars: 120,
        error: 'boom',
      );

      expect(updated.runKey, wake.runKey);
      expect(updated.startedAt, wake.startedAt);
      expect(updated.step, DayAgentWakeStep.failed);
      expect(updated.modelId, 'model-a');
      expect(updated.promptChars, 120);
      expect(updated.error, 'boom');
    });
  });

  group('DayAgentModelTurn', () {
    test('is running until it has an elapsed time', () {
      const turn = DayAgentModelTurn(index: 0);
      final done = turn.copyWith(
        elapsed: const Duration(seconds: 2),
        failed: true,
      );

      expect(turn.isRunning, isTrue);
      expect(done.isRunning, isFalse);
      expect(done.failed, isTrue);
      expect(done.index, 0);
    });
  });

  group('DayAgentWakeProgressBus', () {});
}
