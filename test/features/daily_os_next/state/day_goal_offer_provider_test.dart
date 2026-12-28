import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_offer_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

final _day = DateTime(2026, 6, 8);
const _category = DayAgentCategory(id: 'c', name: 'Ice', colorHex: '3366CC');

TimeBlock _block(String title, int start, int end) => TimeBlock(
  id: 'b-$title',
  title: title,
  start: _day.add(Duration(hours: start)),
  end: _day.add(Duration(hours: end)),
  type: TimeBlockType.ai,
  state: TimeBlockState.drafted,
  category: _category,
);

const GoalHomeEntries _goals = (
  entries: [
    (
      agentId: 'goal-fit',
      title: 'Fit',
      behind: true,
      row: GoalHomeRow(
        group: GoalHomeGroup.today,
        openHabits: [
          GoalHabitProgressView(
            habitId: 'stretch',
            name: 'Stretch',
            targetCount: 3,
            days: [],
            successfulWeeks: null,
            window: GoalWindow.calendarWeek(),
          ),
        ],
      ),
    ),
  ],
  resolved: true,
);

void main() {
  /// The offer at [from], and again at each of [later] with the clock running.
  List<DayGoalOffer?> offers({
    GoalHomeEntries goals = _goals,
    List<PlanDiff> waiting = const [],
    List<DayMissedTask> missed = const [],
    DateTime? day,
    DateTime? from,
    List<DateTime> later = const [],
    bool planned = true,
  }) {
    final seen = <DayGoalOffer?>[];
    final start = from ?? DateTime(2026, 6, 8, 15);
    final plan = DraftPlan(
      dayDate: day ?? _day,
      blocks: [_block('Roll call', 9, 10), _block('Feeder', 15, 16)],
      bands: const [],
      capacityMinutes: 480,
      scheduledMinutes: 0,
    );
    fakeAsync((async) {
      final container = ProviderContainer(
        overrides: [
          currentDraftPlanProvider.overrideWith(
            (ref, date) async => planned ? plan : null,
          ),
          pendingPlanDiffsProvider.overrideWith((ref, date) async => waiting),
          dayMissedWorkProvider.overrideWith((ref, date) => missed),
          goalHomeEntriesProvider.overrideWithValue(goals),
        ],
      );
      final provider = dayGoalOfferProvider(day ?? _day);
      container.listen(provider, (_, _) {});
      void read() {
        for (var i = 0; i < 3; i++) {
          async.elapse(Duration.zero);
        }
        seen.add(container.read(provider));
      }

      read();
      var at = start;
      for (final moment in later) {
        async.elapse(moment.difference(at));
        at = moment;
        read();
      }
      container.dispose();
      expect(async.pendingTimers, isEmpty);
    }, initialTime: start);
    return seen;
  }

  test("offers the goal that is behind on today's plan", () {
    final offer = offers().single!;
    expect(offer.goal.goalId, 'goal-fit');
    expect(offer.goal.item, 'Stretch');
    expect(offer.spot?.start, DateTime(2026, 6, 8, 16));
    expect(offer.spot?.after?.title, 'Feeder');
  });

  test('waits for missed work, for a card still to save, for a plan, and '
      'until every goal has been read', () {
    expect(
      offers(
        missed: [(taskId: 't', title: 'Legal', block: _block('Legal', 9, 10))],
      ),
      [null],
    );
    expect(
      offers(
        waiting: [
          PlanDiff(
            id: 'd',
            changes: const [],
            currentPlan: DraftPlan.emptyForDay(_day),
          ),
        ],
      ),
      [null],
    );
    expect(offers(planned: false), [null]);
    expect(offers(goals: (entries: _goals.entries, resolved: false)), [null]);
  });

  test('is made on today only, also when the watched day begins', () {
    expect(offers(day: DateTime(2026, 6, 7)), [null]);
    final next = offers(
      from: DateTime(2026, 6, 7, 23, 50),
      later: [DateTime(2026, 6, 8, 0, 1)],
    );
    expect(next.first, isNull);
    expect(next.last?.goal.goalId, 'goal-fit');
  });

  test('moves the place on as the day passes', () {
    final seen = offers(
      later: [DateTime(2026, 6, 8, 16, 16), DateTime(2026, 6, 8, 23, 46)],
    );
    expect(seen[1]?.spot, (start: DateTime(2026, 6, 8, 16, 20), after: null));
    expect(seen[2]?.goal.goalId, 'goal-fit');
    expect(seen[2]?.spot, isNull);
  });
}
