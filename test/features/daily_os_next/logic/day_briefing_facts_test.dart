import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';

import '../../../helpers/entity_factories.dart';
import '../../goals/helpers/goal_home_fixtures.dart';
import '../../goals/helpers/goal_task_fixtures.dart';

final _day = DateTime(2026, 6, 8);
const _ops = DayAgentCategory(
  id: 'ops',
  name: 'Penguin Ops',
  colorHex: '5ED4B7',
);

/// What a recording said: words that must never reach the model.
const _transcript = 'the colony vet said the chick has a cough';

TimeBlock _session(String id, String? taskId, String title, int minutes) {
  final start = DateTime(2026, 6, 8, 9);
  return TimeBlock(
    id: id,
    title: title,
    start: start,
    end: start.add(Duration(minutes: minutes)),
    type: TimeBlockType.manual,
    state: TimeBlockState.completed,
    category: _ops,
    taskId: taskId,
  );
}

ChecklistItem _item(String title, {bool checked = false, DateTime? at}) =>
    JournalEntity.checklistItem(
      meta: TestMetadataFactory.create(id: 'item-$title'),
      data: ChecklistItemData(
        title: title,
        isChecked: checked,
        linkedChecklists: const [],
        checkedAt: at,
      ),
    ) as ChecklistItem;

void main() {
  final feed = TestTaskFactory.create(
    id: 'feed',
    title: 'Feed the emperor penguins',
    plainText: _transcript,
    status: TaskStatus.inProgress(
      id: 's1',
      createdAt: DateTime(2026, 6, 8, 8),
      utcOffset: 0,
    ),
  );
  final ice = TestTaskFactory.create(id: 'ice', title: 'Order ice blocks');
  final shed = TestTaskFactory.create(id: 'shed', title: 'Paint the shed');

  DayBriefingFacts facts({
    List<TimeBlock> actual = const [],
    List<AgendaItem> agenda = const [],
    List<GoalHomeEntry> goalsToday = const [],
    List<TimeBlock> blocks = const [],
    Map<String, ({int spent, int estimate})> totals = const {},
    Map<String, String> agentLines = const {},
    Map<String, int> shownFrom = const {},
  }) => DayBriefingFacts.of(
    totals: totals,
    agentLines: agentLines,
    shownFrom: shownFrom,
    goalsToday: goalsToday,
    day: _day,
    now: DateTime(2026, 6, 8, 12, 5),
    due: (notDone: [feed], done: [ice]),
    otherTasks: [shed],
    draft: DraftPlan(
      dayDate: _day,
      blocks: blocks,
      bands: const [],
      capacityMinutes: 480,
      scheduledMinutes: 0,
      agendaItems: agenda,
    ),
    actual: actual,
    goals: (
      open: const [
        (
          agentId: 'g1',
          title: 'Swim daily',
          measured: null,
          verdict: null,
          progress: null,
        ),
      ],
      achieved: const [
        (
          agentId: 'g2',
          title: 'Stretch',
          measured: DayMarkState.full,
          verdict: null,
          progress: null,
        ),
      ],
    ),
    checklists: {
      'feed': [
        _item('Thaw the fish'),
        _item('Weigh the chicks', checked: true, at: DateTime(2026, 6, 8, 10)),
        _item('Old item', checked: true, at: DateTime(2026, 6)),
      ],
    },
    focusTaskId: 'feed',
  );

  test('tells each task by title and latest status, due ones first, with '
      'its minutes and checklist', () {
    final briefed = facts(
      actual: [
        _session('a', 'feed', 'Feeding', 45),
        _session('b', null, 'x', 15),
      ],
    );

    expect(briefed.tasks.map((t) => t.id), ['feed', 'ice', 'shed']);
    final first = briefed.tasks.first;
    expect(first.status, 'IN PROGRESS');
    expect(first.dueToday, isTrue);
    expect(first.focus, isTrue);
    expect(
      (briefed.toJson()['tasks']! as List<Map<String, Object?>>).map(
        (task) => task['focus'],
      ),
      [true, ...List<Object?>.filled(briefed.tasks.length - 1, null)],
    );
    expect(first.spentMinutes, 45);
    expect(first.openItems, ['Thaw the fish']);
    expect(first.checkedToday, ['Weigh the chicks']);
    expect(briefed.tasks.last.dueToday, isFalse);
    expect(briefed.minutesByCategory, {'Penguin Ops': 60});
    expect(briefed.goals.map((goal) => (goal.title, goal.met)), [
      ('Swim daily', false),
      ('Stretch', true),
    ]);
    // Not today's goals: only their names and whether the day met them.
    expect(briefed.toJson()['goals'], [
      {'goal': 1, 'title': 'Swim daily', 'metToday': false},
      {'goal': 2, 'title': 'Stretch', 'metToday': true},
    ]);
    expect(briefed.isEmpty, isFalse);
    expect(briefed.toJson()['minutesRecordedTotal'], 60);
  });

  test('a task says when it is planned and due, its time in all beside its '
      "estimate, and its agent's one line; what is not known is left out", () {
    final briefed = facts(
      blocks: [
        for (final hour in [15, 9])
          TimeBlock(
            id: 'at-$hour',
            title: 'Feeding',
            start: DateTime(2026, 6, 8, hour, 5),
            end: DateTime(2026, 6, 8, hour, 35),
            type: TimeBlockType.manual,
            state: TimeBlockState.committed,
            category: _ops,
            taskId: 'feed',
          ),
      ],
      agenda: const [
        AgendaItem(
          id: 'plan-1',
          title: 'Feeding',
          category: _ops,
          linkedBlockIds: ['at-15', 'at-9'],
          taskId: 'feed',
        ),
      ],
      totals: const {
        'feed': (spent: 90, estimate: 120),
        'ice': (spent: 0, estimate: 0),
      },
      agentLines: const {'feed': 'Waiting for the fish delivery.'},
    );

    final [first, second, _] =
        briefed.toJson()['tasks']! as List<Map<String, Object?>>;
    expect(first['task'], 1);
    expect(first['plannedAt'], '09:05');
    expect(first['spentMinutesInAll'], 90);
    expect(first['estimateMinutes'], 120);
    expect(first['itsAgentSays'], 'Waiting for the fish delivery.');
    expect(second['task'], 2);
    for (final key in [
      'plannedAt',
      'spentMinutesInAll',
      'estimateMinutes',
      'itsAgentSays',
    ]) {
      expect(second, isNot(contains(key)));
    }
  });

  test('today a goal says what it still asks for: the habits open, how far '
      'its week is, whether it is behind, and its next step', () {
    final today = DateTime.utc(2026, 6, 8);
    final briefed = facts(
      shownFrom: const {'g1': 19 * 60 + 30},
      goalsToday: [
        goalTestHomeEntry(
          goalTestIdentity('g1', 'Swim daily'),
          goalTestOpenRow(
            'Morning swim',
            today: today,
            nextStep: goalTestTask('goggles', title: 'Buy goggles'),
            nextStepDue: true,
          ),
          behind: true,
        ),
        // Read, but asking for nothing today.
        goalTestHomeEntry(goalTestIdentity('g2', 'Stretch'), GoalHomeRow.none),
        // Not one of the day's goals: never told.
        goalTestHomeEntry(
          goalTestIdentity('g9', 'Archived'),
          goalTestOpenRow('Old habit', today: today),
        ),
      ],
    );

    final swim = briefed.goals.first;
    expect(swim.needsYou, isTrue);
    expect(swim.behind, isTrue);
    expect(swim.openToday, ['Morning swim']);
    expect(swim.count, (done: 1, target: 3));
    expect(swim.nextStep, (title: 'Buy goggles', dueToday: true));
    expect(briefed.toJson()['goals'], [
      {
        'goal': 1,
        'title': 'Swim daily',
        'metToday': false,
        'needsYouToday': true,
        'behind': true,
        'openToday': ['Morning swim'],
        'doneThisPeriod': 1,
        'targetThisPeriod': 3,
        'nextStep': {'title': 'Buy goggles', 'dueToday': true},
        'worthRaisingFrom': '19:30',
      },
      {'goal': 2, 'title': 'Stretch', 'metToday': true},
    ]);
  });

  test(
    'time later today is not recorded yet: only the elapsed part counts',
    () {
      TimeBlock block(String id, int startHour, int startMinute) {
        final start = DateTime(2026, 6, 8, startHour, startMinute);
        return TimeBlock(
          id: id,
          title: 'Meeting',
          start: start,
          end: start.add(const Duration(hours: 1)),
          type: TimeBlockType.cal,
          state: TimeBlockState.committed,
          category: _ops,
          taskId: 'feed',
        );
      }

      // At 12:05: an hour from 10:00 is spent, a meeting since 11:35 has
      // run 30 minutes, one at 15:00 none.
      final briefed = facts(
        actual: [
          block('done', 10, 0),
          block('now', 11, 35),
          block('later', 15, 0),
        ],
      );

      expect(briefed.minutesByCategory, {'Penguin Ops': 90});
      expect(briefed.tasks.first.spentMinutes, 90);
      expect(briefed.toJson()['minutesRecordedTotal'], 90);
    },
  );

  test('the focus leads the tasks, so the cap never drops it', () {
    final many = [
      for (var i = 0; i < dayBriefingMaxTasks; i++)
        TestTaskFactory.create(id: 'due-$i', title: 'Due $i'),
    ];

    final briefed = DayBriefingFacts.relevantTasks(
      due: (notDone: many, done: const []),
      otherTasks: [shed],
      focusTaskId: 'shed',
    );

    expect(briefed, hasLength(dayBriefingMaxTasks));
    expect(briefed.first.meta.id, 'shed');
  });

  test('a day with nothing due, planned, recorded or aimed at is empty', () {
    final empty = DayBriefingFacts.of(
      day: _day,
      now: _day,
      due: (notDone: const [], done: const []),
      otherTasks: const [],
      draft: DraftPlan(
        dayDate: _day,
        blocks: const [],
        bands: const [],
        capacityMinutes: 480,
        scheduledMinutes: 0,
      ),
      actual: const [],
      goals: (open: const [], achieved: const []),
      checklists: const {},
    );

    expect(empty.isEmpty, isTrue);
  });

  test('no transcript, note or recording text reaches the prompt: a task '
      'gives its title, never its text, and a session never its own title, '
      "which can be an entry's first line", () {
    final prompt = dayBriefingPrompt(
      facts(
        actual: [
          // An untitled recording's session: its title is the transcript.
          _session('rec', null, _transcript, 20),
          _session('work', 'feed', _transcript, 30),
        ],
        agenda: const [
          AgendaItem(
            id: 'plan-1',
            title: 'Plan label',
            category: _ops,
            linkedBlockIds: [],
            taskId: 'feed',
            totalEstimateMinutes: 60,
          ),
        ],
      ),
    );

    expect(prompt, isNot(contains(_transcript)));
    expect(prompt, isNot(contains('cough')));
    expect(prompt, contains('Feed the emperor penguins'));
    // A planned task is named by its own title, not the plan's label.
    expect(prompt, isNot(contains('Plan label')));
    expect(prompt, isNot(contains('feed"')));
  });
}
