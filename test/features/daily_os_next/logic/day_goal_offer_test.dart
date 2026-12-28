import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

import '../../../helpers/entity_factories.dart';

/// A Wednesday: four days of its week are left after it.
final _today = DateTime(2026, 6, 10);

GoalHabitProgressView _habit(
  String name, {
  GoalWindow window = const GoalWindow.calendarWeek(),
  int target = 3,
}) => GoalHabitProgressView(
  habitId: name,
  name: name,
  targetCount: target,
  days: const [],
  successfulWeeks: null,
  window: window,
);

Task _task(String title, {DateTime? due, Duration? estimate}) {
  final task = TestTaskFactory.create(id: 't-$title', title: title);
  return task.copyWith(
    data: task.data.copyWith(due: due, estimate: estimate),
  );
}

GoalHomeEntry _goal(
  String title, {
  bool behind = true,
  List<GoalHabitProgressView> habits = const [],
  Task? nextStep,
}) => (
  agentId: 'g-$title',
  title: title,
  behind: behind,
  row: GoalHomeRow(
    group: GoalHomeGroup.today,
    openHabits: habits,
    nextStep: nextStep,
    count: (done: 1, target: 3, window: const GoalWindow.calendarWeek()),
  ),
);

TimeBlock _block(
  String title,
  double start,
  double end, {
  String? taskId,
  TimeBlockType type = TimeBlockType.ai,
  TimeBlockState state = TimeBlockState.drafted,
}) => TimeBlock(
  id: 'b-$title',
  title: title,
  taskId: taskId,
  start: _today.add(Duration(minutes: (start * 60).round())),
  end: _today.add(Duration(minutes: (end * 60).round())),
  type: type,
  state: state,
  category: const DayAgentCategory(id: 'c', name: 'Ice', colorHex: '3366CC'),
);

DraftPlan _plan(
  List<TimeBlock> blocks, {
  int capacity = 480,
  String? asked,
}) => DraftPlan(
  dayDate: _today,
  blocks: blocks,
  bands: const [],
  capacityMinutes: capacity,
  scheduledMinutes: 0,
  askedGoalId: asked,
);

/// Where [offer] goes, the block before it by its title.
({DateTime start, String? after})? _place(DayGoalOffer? offer) =>
    switch (offer?.spot) {
      null => null,
      (:final start, :final after) => (start: start, after: after?.title),
    };

void main() {
  group('goalsBehind', () {
    List<String> titles(List<GoalHomeEntry> goals) => [
      for (final goal in goalsBehind(goals, _today)) goal.title,
    ];

    test('leaves out a goal that is on track, and one today cannot move', () {
      expect(
        titles([
          _goal('On track', behind: false, habits: [_habit('Swim')]),
          _goal('Nothing open'),
          _goal('Behind', habits: [_habit('Stretch')]),
        ]),
        ['Behind'],
      );
    });

    test('puts the one with the least time left first', () {
      expect(
        titles([
          _goal('No date', nextStep: _task('Order ice')),
          _goal(
            'Month',
            habits: [_habit('Sail', window: const GoalWindow.calendarMonth())],
          ),
          _goal(
            'Rolling',
            habits: [
              _habit('Dive', window: const GoalWindow.rollingDays(count: 7)),
            ],
          ),
          _goal('Week', habits: [_habit('Stretch')]),
          _goal(
            'Due tomorrow',
            nextStep: _task('Pack fish', due: DateTime(2026, 6, 11)),
          ),
          _goal(
            'Every day',
            habits: [
              _habit(
                'Swim',
                window: const GoalWindow.rollingDays(count: 7),
                target: 7,
              ),
            ],
          ),
        ]),
        ['Every day', 'Due tomorrow', 'Week', 'Rolling', 'Month', 'No date'],
      );
    });

    test('keeps the order of the Goals page between equals', () {
      expect(
        titles([
          for (final name in ['C', 'A', 'B'])
            _goal(name, habits: [_habit('x')]),
        ]),
        ['C', 'A', 'B'],
      );
    });

    test('offers the next step before a habit, and of several habits the one '
        'that runs out first', () {
      final both = goalsBehind([
        _goal('Fit', habits: [_habit('Stretch')], nextStep: _task('Buy mat')),
      ], _today).single;
      expect(both.item, 'Buy mat');
      expect(both.task?.meta.id, 't-Buy mat');

      final habits = goalsBehind([
        _goal(
          'Fit',
          habits: [
            _habit('Stretch'),
            _habit('Swim', window: const GoalWindow.day(), target: 1),
          ],
        ),
      ], _today).single;
      expect(habits.item, 'Swim');
      expect(habits.task, isNull);
    });
  });

  group('goalOfferFor', () {
    final stretch = _goal('Fit', habits: [_habit('Stretch')]);
    DayGoalOffer? offer(
      DraftPlan plan, {
      List<GoalHomeEntry>? goals,
      double? from = 15,
    }) => goalOfferFor(
      goalsBehind(goals ?? [stretch], _today),
      plan,
      from: from == null
          ? null
          : _today.add(Duration(minutes: (from * 60).round())),
    );
    DateTime at(int hour, [int minute = 0]) =>
        DateTime(2026, 6, 10, hour, minute);

    test('goes after the next block with room behind it', () {
      final made = offer(
        _plan([
          _block('Roll call', 9, 10),
          _block('Launch review', 15, 16),
          _block('Fish feeder', 16.25, 17),
          _block('Walk', 18, 19),
        ]),
      )!;
      expect(made.goal.title, 'Fit');
      // A quarter hour after the review is too short.
      expect(_place(made), (start: at(17), after: 'Fish feeder'));
    });

    test('with nothing ahead, goes at the next free start', () {
      expect(_place(offer(_plan([_block('Roll call', 9, 10)]))), (
        start: at(15),
        after: null,
      ));
    });

    test('never names a break or the time the user leaves, and stays before '
        'it', () {
      final leaving = _block('Leaving', 18, 24, type: TimeBlockType.buffer);
      expect(
        offer(
          _plan([
            _block('Feeder', 15, 17.75),
            _block('Pause', 14, 15, type: TimeBlockType.buffer),
            leaving,
          ]),
        )!.spot,
        isNull,
      );
      expect(_place(offer(_plan([_block('Feeder', 15, 17), leaving]))), (
        start: at(17),
        after: 'Feeder',
      ));
    });

    test('goes behind a break without naming it', () {
      expect(
        _place(
          offer(
            _plan([
              _block('Roll call', 9, 10),
              _block('Pause', 15, 15.25, type: TimeBlockType.buffer),
            ]),
          ),
        ),
        (start: at(15, 15), after: null),
      );
    });

    test('says there is no room on a day whose capacity is spent, or that is '
        'over', () {
      final plan = [_block('Feeder', 9, 16)];
      expect(offer(_plan(plan, capacity: 440))!.spot, isNull);
      expect(offer(_plan(plan, capacity: 450))!.spot, isNotNull);
      expect(offer(_plan(plan), from: null)!.spot, isNull);
      expect(offer(_plan([_block('Late', 9, 10)]), from: 23.75)!.spot, isNull);
    });

    test('gives a next step the time it was estimated at', () {
      final goals = [
        _goal(
          'Fit',
          nextStep: _task('Build a slide', estimate: const Duration(hours: 2)),
        ),
      ];
      expect(
        _place(
          offer(
            _plan([_block('Feeder', 15, 16), _block('Walk', 17, 18)]),
            goals: goals,
          ),
        ),
        (start: at(18), after: 'Walk'),
      );
    });

    test('passes over a goal the plan already holds, by its habit, its title '
        'or its task, unless that block was dropped', () {
      final step = _goal('Colony', nextStep: _task('Order ice'));
      String? offered(TimeBlock block) => offer(
        _plan([block]),
        goals: [stretch, step],
      )?.goal.title;
      expect(offered(_block('Morning stretch', 9, 10)), 'Colony');
      expect(offered(_block('Get fit', 9, 10)), 'Colony');
      expect(offered(_block('Roll call', 9, 10)), 'Fit');
      expect(
        offer(
          _plan([_block('Renamed since', 9, 10, taskId: 't-Order ice')]),
          goals: [step],
        ),
        isNull,
      );
      expect(
        offer(
          _plan([
            _block('Stretch', 9, 10, state: TimeBlockState.dropped),
            _block('Roll call', 9, 10),
          ]),
        )?.goal.title,
        'Fit',
      );
    });

    test('finds a goal in a block by whole words only', () {
      String? offered(String title) =>
          offer(_plan([_block(title, 9, 10)]))?.goal.title;
      expect(offered('Profit review'), 'Fit');
      expect(offered('Stretching the budget'), 'Fit');
      expect(offered('Coffee, then: stretch!'), isNull);

      // Vowel signs are part of a word.
      final yoga = goalOfferFor(
        [
          (goalId: 'yoga', title: 'योग', count: null, item: 'योग', task: null),
        ],
        _plan([_block('युग', 9, 10)]),
        from: DateTime(2026, 6, 8, 11),
      );
      expect(yoga?.goal.goalId, 'yoga');
    });

    test('is made once a day, and only on a day that is planned', () {
      final blocks = [_block('Roll call', 9, 10)];
      expect(offer(_plan(blocks, asked: 'another goal')), isNull);
      expect(offer(_plan(const [])), isNull);
      expect(offer(_plan(blocks)), isNotNull);
    });
  });
}
