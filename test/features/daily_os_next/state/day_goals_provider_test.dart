import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/goals/model/goal_assessment.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../widget_test_utils.dart';

final _now = DateTime(2026, 6, 10, 9);

AgentIdentityEntity _identity(
  String id,
  String name, {
  Set<String> categories = const {},
}) => AgentDomainEntity.agent(
  id: id,
  agentId: id,
  kind: AgentKinds.goalAgent,
  displayName: name,
  lifecycle: AgentLifecycle.active,
  mode: AgentInteractionMode.autonomous,
  allowedCategoryIds: categories,
  currentStateId: '$id:state',
  config: const AgentConfig(),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  vectorClock: null,
) as AgentIdentityEntity;

GoalAgentHealth _health(String agentId, String? title) => (
  trackStatus: null,
  attainment: null,
  reportOneLiner: null,
  pendingProposals: 0,
  spec: title == null
      ? null
      : AgentDomainEntity.goalSpecVersion(
          id: '$agentId:spec',
          agentId: agentId,
          version: 1,
          status: GoalSpecVersionStatus.active,
          authoredBy: 'user',
          title: title,
          statement: 'Keep at it.',
          criteria: const GoalCriterion.allOf(
            criterionId: 'root',
            criteria: [],
          ),
          createdAt: DateTime(2026),
          vectorClock: null,
        ) as GoalSpecVersionEntity,
  direction: null,
  deficit: null,
  buffer: null,
);

class _Locked extends LockdownController {
  @override
  LockdownState build() => const LockdownState(categoryIds: {'cat-swim'});
}

void main() {
  late StreamController<Set<String>> updates;
  late TestGetItMocks mocks;
  late List<int?> requestedSpans;
  late int progressReads;

  setUp(() async {
    updates = StreamController<Set<String>>.broadcast();
    mocks = await setUpTestGetIt();
    when(
      () => mocks.updateNotifications.updateStream,
    ).thenAnswer((_) => updates.stream);
    requestedSpans = [];
    progressReads = 0;
  });

  tearDown(() async {
    await updates.close();
    await tearDownTestGetIt();
  });

  ProviderContainer container({bool locked = false}) {
    final c = ProviderContainer(
      overrides: [
        ...getItServiceOverrides(),
        if (locked) lockdownControllerProvider.overrideWith(_Locked.new),
        activeGoalAgentsProvider.overrideWith(
          (ref) async => [
            _identity('swim', 'swim agent', categories: {'cat-swim'}),
            _identity('walk', 'walk agent'),
            _identity('draft', 'Draft goal'),
          ],
        ),
        goalAgentHealthProvider.overrideWith(
          (ref, id) async => _health(id, switch (id) {
            'swim' => 'Swim twice a week',
            'walk' => 'Walk every day',
            _ => null,
          }),
        ),
        goalAgentProgressViewForSpanProvider.overrideWith((ref, request) async {
          requestedSpans.add(request.historyDays);
          progressReads++;
          return GoalProgressView(
            today: _now,
            habits: [
              if (request.agentId == 'swim')
                const GoalHabitProgressView(
                  habitId: 'swim',
                  name: 'Swim',
                  targetCount: 2,
                  successfulWeeks: null,
                  evaluatedSuccesses: 1,
                  days: [],
                ),
            ],
            // Oldest to newest, ending today: the day before is full for
            // the walk and empty for the swim.
            compositeCompactWindow: request.agentId == 'walk'
                ? const [DayMarkState.full, DayMarkState.none]
                : const [DayMarkState.none, DayMarkState.full],
          );
        }),
        goalAssessmentHistoryProvider.overrideWith(
          (ref, id) async => [
            if (id == 'swim')
              GoalAssessmentRecord(
                id: 'rating-1',
                day: DateTime(2026, 6, 8),
                specVersionId: 'swim:spec',
                rating: DayVerdict.met,
                createdAt: DateTime(2026, 6, 8, 21),
                provenance: DayVerdictProvenance.ratedByUser,
              ),
          ],
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<T> at<T>(Future<T> Function() body) =>
      withClock(Clock.fixed(_now), body);

  test("a past day reads each goal's measured state and verdict", () async {
    final goals = await at(
      () => container().read(dayGoalsProvider(DateTime(2026, 6, 9)).future),
    );

    expect(goals.achieved.map((g) => g.title), ['Walk every day']);
    // Without a spec there is nothing to measure; the name stands in.
    expect(goals.open.map((g) => g.title), ['Draft goal', 'Swim twice a week']);
    expect(goals.open.last.measured, DayMarkState.none);
    expect(requestedSpans, everyElement(7));
  });

  test("only today's goals carry their progress", () async {
    Future<Map<String, DayGoalProgress?>> progressOn(DateTime day) =>
        at(() async {
          final goals = await container().read(dayGoalsProvider(day).future);
          return {
            for (final goal in [...goals.open, ...goals.achieved])
              goal.agentId: goal.progress,
          };
        });

    final today = await progressOn(DateTime(2026, 6, 10));
    expect((today['swim']!.done, today['swim']!.target), (1, 2));
    expect(today['walk'], isNull);
    final yesterday = await progressOn(DateTime(2026, 6, 9));
    expect(yesterday.values, everyElement(isNull));
  });

  test('a verdict on the day outranks its measurement', () async {
    final goals = await at(
      () => container().read(dayGoalsProvider(DateTime(2026, 6, 8)).future),
    );

    final swim = goals.achieved.single;
    expect(swim.title, 'Swim twice a week');
    expect(swim.verdict, DayVerdict.met);
    // Two cells reach back one day only.
    expect(swim.measured, isNull);
  });

  test('a day further back stretches the span to reach it', () async {
    await at(
      () => container().read(dayGoalsProvider(DateTime(2026, 5, 31)).future),
    );

    expect(requestedSpans, everyElement(11));
  });

  test('a day ahead has every goal open, unmeasured', () async {
    final goals = await at(
      () => container().read(dayGoalsProvider(DateTime(2026, 6, 12)).future),
    );

    expect(goals.achieved, isEmpty);
    expect(goals.open, hasLength(3));
    expect(goals.open.every((g) => g.measured == null), isTrue);
    expect(progressReads, 0);
  });

  test('lockdown hides goals outside the locked categories', () async {
    final goals = await at(
      () => container(
        locked: true,
      ).read(dayGoalsProvider(DateTime(2026, 6, 12)).future),
    );

    expect(goals.open.map((g) => g.title), ['Swim twice a week']);
  });

  test('a habit completion refreshes the progress views', () async {
    await at(() async {
      final c = container();
      final day = DateTime(2026, 6, 9);
      final sub = c.listen(dayGoalsProvider(day), (_, _) {});
      addTearDown(sub.close);
      await c.read(dayGoalsProvider(day).future);
      final before = progressReads;

      updates.add({'unrelated'});
      await pumpEventQueue();
      await c.read(dayGoalsProvider(day).future);
      expect(progressReads, before);

      updates.add({habitCompletionNotification});
      await pumpEventQueue();
      await c.read(dayGoalsProvider(day).future);
      expect(progressReads, greaterThan(before));
    });
  });
}
