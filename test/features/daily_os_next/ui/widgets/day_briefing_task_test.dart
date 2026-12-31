import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/task_progress_state.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_task.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

const _ops = DayAgentCategory(id: 'c', name: 'Ops', colorHex: '5ED4B7');
DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);
final DateTime _now = _at(12);

TimeBlock _block(
  int from,
  int to, {
  String id = 'b',
  TimeBlockType type = TimeBlockType.manual,
}) => TimeBlock(
  id: id,
  title: 'Fix the feeder',
  start: _at(from),
  end: _at(to),
  type: type,
  state: TimeBlockState.committed,
  category: _ops,
  taskId: 'feeder',
);

Task _task({
  DateTime? due,
  Duration? estimate,
  String? categoryId = 'c',
  bool private = false,
}) {
  final task = TestTaskFactory.create(
    id: 'feeder',
    title: 'Fix the feeder',
    categoryId: categoryId,
    status: TaskStatus.inProgress(id: 's', createdAt: _at(8), utcOffset: 0),
  );
  return task.copyWith(
    meta: task.meta.copyWith(private: private),
    data: task.data.copyWith(due: due, estimate: estimate),
  );
}

ChecklistItem _item(String title, {DateTime? checkedAt, bool? checked}) =>
    JournalEntity.checklistItem(
      meta: TestMetadataFactory.create(id: 'item-$title'),
      data: ChecklistItemData(
        title: title,
        isChecked: checked ?? checkedAt != null,
        linkedChecklists: const [],
        checkedAt: checkedAt,
      ),
    ) as ChecklistItem;

void main() {
  setUpAll(registerAllFallbackValues);

  late RecordingDayAgent agent;
  late MockPersistenceLogic persistence;
  late Task stored;
  late List<DateTime?> dues;
  late List<(String, bool)> ticks;

  setUp(() {
    agent = RecordingDayAgent();
    persistence = MockPersistenceLogic();
    stored = _task(due: _at(0));
    dues = [];
    ticks = [];
    when(
      () => persistence.updateTask(
        journalEntityId: 'feeder',
        change: any(named: 'change'),
      ),
    ).thenAnswer((invocation) async {
      final change =
          invocation.namedArguments[#change] as TaskData Function(TaskData);
      stored = stored.copyWith(data: change(stored.data));
      dues.add(stored.data.due);
      return stored;
    });
  });
  tearDown(() => beamToNamedOverride = null);

  late AppLocalizations messages;

  Future<void> pump(
    WidgetTester tester, {
    Task? task,
    List<ChecklistItem> items = const [],
    List<TimeBlock> blocks = const [],
    List<TimeBlock> others = const [],
    bool done = false,
    bool hasPlan = true,
    int minutesToday = 0,
    String? line,
    (int, int)? progress,
    bool showsPrivate = false,
    DateTime? day,
    Future<void>? Function()? reading,
    bool unfold = true,
    FutureOr<bool> saves = true,
  }) => withClock(Clock.fixed(_now), () async {
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            // Goes with its task, as the page takes it out.
            child: ValueListenableBuilder(
              valueListenable: _shown = shown,
              builder: (context, shows, _) => shows
                  ? DayBriefingTaskItem(
                      entry: (taskId: 'feeder', done: done, blocks: blocks),
                      draft: DraftPlan.emptyForDay(
                        day ?? DateTime(2026, 6, 8),
                      ).copyWith(blocks: [...blocks, ...others]),
                      hasPlan: hasPlan,
                      minutesToday: minutesToday,
                      line: line,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        overrides: [
          dayAgentProvider.overrideWithValue(agent),
          persistenceLogicProvider.overrideWithValue(persistence),
          dayBriefingTaskProvider.overrideWith(
            (ref, id) async => (task: task ?? _task(), items: items),
          ),
          taskProgressControllerProvider.overrideWith2(
            (id) => _Progress(id, progress),
          ),
          configFlagProvider.overrideWith(
            (ref, name) => Stream.value(showsPrivate),
          ),
          for (final item in items)
            checklistItemControllerProvider((
              id: item.meta.id,
              taskId: 'feeder',
            )).overrideWith(() => _Item(item, ticks, reading, saves)),
        ],
        mediaQueryData: const MediaQueryData(size: Size(900, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
    messages = tester.element(find.byType(Scaffold)).messages;
    final folded = find.byIcon(LottiIcons.chevronDown);
    if (unfold && folded.evaluate().isNotEmpty) {
      await tester.tap(folded);
      await tester.pump();
    }
  });

  Future<void> tap(WidgetTester tester, String label) =>
      withClock(Clock.fixed(_now), () async {
        await tester.tap(find.text(label));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      });

  testWidgets("folded it is one line with its time, today's work and the "
      "planner's words; a tap shows the rest and hides it again", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      blocks: [_block(14, 15)],
      items: [_item('Oil the hinge')],
      minutesToday: 35,
      line: 'One screw is missing.',
      unfold: false,
    );
    for (final text in [
      'Fix the feeder',
      '2:00 PM',
      '35m today',
      'One screw is missing.',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    void folded({required bool isFolded}) {
      final rest = isFolded ? findsNothing : findsOneWidget;
      expect(find.text('Oil the hinge'), rest);
      expect(find.text(messages.dailyOsNextBlockEditOpenTask), rest);
      expect(find.textContaining('Planned at'), rest);
      expect(
        tester.getSemantics(find.text('Fix the feeder')),
        isSemantics(isButton: true, isExpanded: !isFolded),
      );
    }

    folded(isFolded: true);
    await tap(tester, 'Fix the feeder');
    folded(isFolded: false);
    await tap(tester, 'Fix the feeder');
    folded(isFolded: true);
    semantics.dispose();
  });

  testWidgets('folded, an overdue task says so before the line; an unplanned '
      'one shows its priority in place of a time', (tester) async {
    await pump(
      tester,
      task: _task(due: DateTime(2026, 6, 5)),
      line: 'One screw is missing.',
      unfold: false,
    );
    expect(
      find.text(
        '${messages.taskOverdueByDays(3)} · One screw is missing.',
      ),
      findsOneWidget,
    );
    expect(find.byType(TaskShowcasePriorityGlyph), findsOneWidget);
  });

  testWidgets('only the task running now is marked so', (tester) async {
    for (final (blocks, done, now) in [
      ([_block(11, 13)], false, true),
      ([_block(11, 13)], true, false),
      ([_block(9, 10), _block(14, 15, id: 'ahead')], false, false),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, blocks: blocks, done: done, unfold: false);
      expect(
        find.text(messages.dailyOsNextAgendaNow),
        now ? findsOneWidget : findsNothing,
      );
    }
  });

  for (final (priority, shown) in [
    (TaskPriority.p0Urgent, 1),
    (TaskPriority.p1High, 1),
    (TaskPriority.p2Medium, 0),
  ]) {
    testWidgets('a planned task names a priority of $priority '
        '${shown == 1 ? 'at once' : 'unfolded'}', (tester) async {
      final task = _task();
      await pump(
        tester,
        task: task.copyWith(data: task.data.copyWith(priority: priority)),
        blocks: [_block(14, 15)],
        unfold: false,
      );
      final glyph = find.byType(TaskShowcasePriorityGlyph);
      expect(glyph, findsNWidgets(shown));
      await tap(tester, 'Fix the feeder');
      expect(glyph, findsOneWidget);
    });
  }

  testWidgets('unfolded it says when it is planned and due, its status, time '
      'today and in all, and its budget', (tester) async {
    await pump(
      tester,
      task: _task(due: _at(0)),
      blocks: [_block(14, 15)],
      minutesToday: 35,
      line: 'One screw is missing.',
      progress: (90, 120),
    );

    expect(find.text('Fix the feeder'), findsOneWidget);
    expect(find.text('Planned at 2:00 PM · Due today'), findsOneWidget);
    expect(find.text('Due today · One screw is missing.'), findsOneWidget);
    expect(
      find.text('In progress · 35m today, 1h 30m in all'),
      findsOneWidget,
    );
    expect(
      find.textContaining('30m of budget left', findRichText: true),
      findsOneWidget,
    );
    expect(
      tester.widget<DayProgressBar>(find.byType(DayProgressBar)).value,
      0.75,
    );
  });

  testWidgets('without a plan, a line, time or an estimate it says only what '
      'is known', (tester) async {
    await pump(tester, task: _task(due: DateTime(2026, 6, 5)));

    expect(find.text('Overdue by 3 days · Not planned'), findsOneWidget);
    expect(find.text('In progress · no time today'), findsOneWidget);
    expect(find.byType(DayProgressBar), findsNothing);
  });

  testWidgets("on another day the time is that day's, and none is not said", (
    tester,
  ) async {
    await pump(tester, day: DateTime(2026, 6, 5), minutesToday: 35);
    expect(find.text('In progress · 35m that day'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, day: DateTime(2026, 6, 9));
    expect(find.text('In progress'), findsOneWidget);
  });

  testWidgets('is not missed while a longer block that began earlier runs', (
    tester,
  ) async {
    await pump(
      tester,
      blocks: [
        _block(8, 15),
        _block(10, 11, id: 'short'),
      ],
    );
    expect(find.textContaining('Planned at 8:00 AM'), findsOneWidget);
    expect(find.byIcon(LottiIcons.calendar), findsNothing);
  });

  for (final (due, words) in [
    (DateTime(2026, 6, 7), 'Due yesterday'),
    (DateTime(2026, 6, 9), 'Due tomorrow'),
    (DateTime(2026, 6, 20), 'Due: 6/20/2026'),
  ]) {
    testWidgets('names a due date: $words', (tester) async {
      await pump(tester, task: _task(due: due));
      expect(find.text('$words · Not planned'), findsOneWidget);
      // On the folded row only what presses.
      expect(
        find.text(words),
        due.isBefore(_at(0)) ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('a done task is struck and offers only to open it', (
    tester,
  ) async {
    String? opened;
    beamToNamedOverride = (path) => opened = path;
    await pump(
      tester,
      done: true,
      blocks: [_block(9, 10)],
      items: [_item('Oil the hinge')],
    );

    expect(
      tester.widget<Text>(find.text('Fix the feeder')).style?.decoration,
      TextDecoration.lineThrough,
    );
    // Done as planned: nothing was missed.
    expect(find.text('Planned at 9:00 AM'), findsOneWidget);
    expect(find.text('Oil the hinge'), findsNothing);
    expect(find.text(messages.dailyOsNextDayRelationTomorrow), findsNothing);
    expect(find.byIcon(LottiIcons.calendar), findsNothing);

    await tap(tester, messages.dailyOsNextBlockEditOpenTask);
    expect(opened, '/tasks/feeder');
  });

  testWidgets('a private task shows only while private entries do', (
    tester,
  ) async {
    await pump(tester, task: _task(private: true));
    expect(find.text('Fix the feeder'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, task: _task(private: true), showsPrivate: true);
    expect(find.text('Fix the feeder'), findsOneWidget);
  });

  group('checklist', () {
    testWidgets('lists what is open or was ticked that day, and ticks in '
        'place', (tester) async {
      await pump(
        tester,
        items: [
          _item('Oil the hinge'),
          _item('Buy screws', checkedAt: _at(9)),
          _item('Old item', checkedAt: DateTime(2026, 6, 2)),
        ],
      );

      expect(find.text('Old item'), findsNothing);
      final boxes = tester.widgetList<DesignSystemCheckbox>(
        find.byType(DesignSystemCheckbox),
      );
      expect(boxes.map((box) => (box.label, box.value)), [
        ('Oil the hinge', false),
        ('Buy screws', true),
      ]);

      await tap(tester, 'Oil the hinge');
      expect(ticks, [('item-Oil the hinge', true)]);

      // Beside the words the row ticks too.
      await tester.tapAt(
        tester.getTopLeft(find.byType(DesignSystemCheckbox).last) +
            const Offset(2, -4),
      );
      await tester.pump();
      expect(ticks.last, ('item-Buy screws', false));
    });

    testWidgets('a tick made before the item is read is not lost', (
      tester,
    ) async {
      final reading = Completer<void>();
      await pump(
        tester,
        items: [_item('Oil the hinge')],
        reading: () => reading.future,
      );
      await tap(tester, 'Oil the hinge');
      expect(ticks, isEmpty);

      reading.complete();
      await tester.pump();
      expect(ticks, [('item-Oil the hinge', true)]);
    });

    testWidgets('a tick on an item that cannot be read says so, and the next '
        'one tries again', (tester) async {
      final reading = Completer<void>();
      Future<void>? read = reading.future;
      await pump(
        tester,
        items: [_item('Oil the hinge')],
        reading: () => read,
      );
      await tap(tester, 'Oil the hinge');
      reading.completeError(StateError('disk gone'));
      read = null;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(ticks, isEmpty);
      expect(find.text(messages.saveFailedRetry), findsOneWidget);

      await tap(tester, 'Oil the hinge');
      expect(ticks, [('item-Oil the hinge', true)]);
    });

    testWidgets('a tick that is not saved goes, and says so', (tester) async {
      for (final saves in [true, false]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pump(tester, items: [_item('Oil the hinge')], saves: saves);
        await tap(tester, 'Oil the hinge');
        expect(
          tester
              .widget<DesignSystemCheckbox>(find.byType(DesignSystemCheckbox))
              .value,
          saves,
        );
        expect(
          find.text(messages.saveFailedRetry),
          saves ? findsNothing : findsOneWidget,
        );
      }
    });

    testWidgets('folding the task while a tick is being saved hides no '
        'failure', (tester) async {
      final saving = Completer<bool>();
      await pump(
        tester,
        items: [_item('Oil the hinge')],
        saves: saving.future,
      );
      await tap(tester, 'Oil the hinge');
      await tap(tester, 'Fix the feeder');
      expect(find.byType(DesignSystemCheckbox), findsNothing);

      saving.complete(false);
      await tester.pump();
      await tester.pump();
      expect(find.text(messages.saveFailedRetry), findsOneWidget);

      await tap(tester, 'Fix the feeder');
      expect(
        tester
            .widget<DesignSystemCheckbox>(find.byType(DesignSystemCheckbox))
            .value,
        isFalse,
      );
    });

    testWidgets('names at most as many as the planner was told of, and says '
        'how many more there are', (tester) async {
      await pump(
        tester,
        items: [
          for (var i = 0; i < dayBriefingMaxChecklistItems + 3; i++)
            _item('Step $i'),
        ],
      );
      expect(
        find.byType(DesignSystemCheckbox),
        findsNWidgets(dayBriefingMaxChecklistItems),
      );
      expect(find.text(messages.dailyOsPlannerOpenerMore(3)), findsOneWidget);
    });
  });

  group('planning', () {
    testWidgets('puts an unplanned task at the next free time, for its '
        'estimate', (tester) async {
      await pump(
        tester,
        task: _task(estimate: const Duration(minutes: 45)),
        others: [_block(12, 13, id: 'lunch')],
      );
      await tap(tester, messages.dailyOsBriefingPlanAt('1:00 PM'));

      expect(agent.addedTasks, [
        (taskId: 'feeder', start: _at(13), end: _at(13, 45)),
      ]);
      expect(
        find.text(messages.dailyOsBriefingPlannedAt('1:00 PM')),
        findsOneWidget,
      );
    });

    testWidgets('moves the block of a task whose time has passed, in its own '
        'length', (tester) async {
      await pump(tester, blocks: [_block(9, 11)]);
      expect(
        find.textContaining(messages.dailyOsBriefingWasPlannedAt('9:00 AM')),
        findsOneWidget,
      );
      await tap(tester, messages.dailyOsBriefingPlanAt('12:15 PM'));

      expect(agent.addedTasks, isEmpty);
      // Taken meanwhile, the slot is refused.
      expect(agent.guardedEdits, ['b']);
      final edit = agent.editedBlocks.single;
      expect(
        (edit.blockId, edit.start, edit.end),
        (
          'b',
          _at(12, 15),
          _at(14, 15),
        ),
      );
    });

    for (final (name, options) in [
      ('time still ahead', (blocks: [_block(14, 15)])),
      ('time running', (blocks: [_block(11, 13)])),
      (
        'a missed appointment',
        (blocks: [_block(9, 10, type: TimeBlockType.cal)]),
      ),
    ]) {
      testWidgets('is not offered for $name', (tester) async {
        await pump(tester, blocks: options.blocks);
        expect(find.byIcon(LottiIcons.calendar), findsNothing);
      });
    }

    testWidgets('is not offered without a plan, without a category, or on '
        'another day', (tester) async {
      await pump(tester, hasPlan: false);
      expect(find.byIcon(LottiIcons.calendar), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, task: _task(categoryId: null));
      expect(find.byIcon(LottiIcons.calendar), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, day: DateTime(2026, 6, 9));
      expect(find.byIcon(LottiIcons.calendar), findsNothing);
      expect(find.text(messages.dailyOsNextDayRelationTomorrow), findsNothing);
    });

    testWidgets('a plan that cannot be changed says so', (tester) async {
      agent = RecordingDayAgent(blockActionError: StateError('locked'));
      await pump(tester);
      await tap(tester, messages.dailyOsBriefingPlanAt('12:15 PM'));
      expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
    });
  });

  group('tomorrow', () {
    testWidgets('makes it due tomorrow and frees its time; Undo puts both '
        'back, even once its row is gone', (tester) async {
      await pump(
        tester,
        task: _task(due: _at(0)),
        blocks: [_block(14, 15)],
      );
      await tap(tester, messages.dailyOsNextDayRelationTomorrow);

      expect(dues, [DateTime(2026, 6, 9)]);
      expect(agent.blockActions.single.action, 'remove');
      expect(
        find.text(messages.dailyOsBriefingMovedToTomorrow),
        findsOneWidget,
      );

      _shown.value = false;
      await tester.pump();
      expect(find.byType(DayBriefingTaskItem), findsNothing);
      await tap(tester, messages.designSystemUndoLabel);

      expect(tester.takeException(), isNull);
      expect(dues.last, _at(0));
      expect(agent.blockActions.last, (
        action: 'restore',
        blockId: 'b',
        taskId: null,
      ));
    });

    testWidgets('Undo puts the time back though the due date cannot be, and '
        'says that not all is back', (tester) async {
      await pump(
        tester,
        task: _task(due: _at(0)),
        blocks: [_block(14, 15)],
      );
      await tap(tester, messages.dailyOsNextDayRelationTomorrow);
      when(
        () => persistence.updateTask(
          journalEntityId: 'feeder',
          change: any(named: 'change'),
        ),
      ).thenAnswer((_) async => null);
      await tap(tester, messages.designSystemUndoLabel);

      expect(agent.blockActions.last.action, 'restore');
      expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
    });

    testWidgets('keeps the time it was worked on', (tester) async {
      await pump(
        tester,
        blocks: [
          _block(9, 10, id: 'worked'),
          _block(14, 15, id: 'ahead'),
        ],
        minutesToday: 50,
      );
      await tap(tester, messages.dailyOsNextDayRelationTomorrow);
      expect(agent.blockActions.map((a) => a.blockId), ['ahead']);
    });

    testWidgets('is not offered for a task due later still', (tester) async {
      await pump(tester, task: _task(due: DateTime(2026, 6, 12)));
      expect(find.text(messages.dailyOsNextDayRelationTomorrow), findsNothing);
    });

    testWidgets('takes the due date back when its time cannot be freed', (
      tester,
    ) async {
      agent = RecordingDayAgent(blockActionError: StateError('locked'));
      await pump(
        tester,
        task: _task(due: _at(0)),
        blocks: [_block(14, 15)],
      );
      await tap(tester, messages.dailyOsNextDayRelationTomorrow);

      expect(dues, [DateTime(2026, 6, 9), _at(0)]);
      expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
      expect(find.text(messages.dailyOsBriefingMovedToTomorrow), findsNothing);
    });

    testWidgets('leaves the plan alone when the due date is not saved', (
      tester,
    ) async {
      when(
        () => persistence.updateTask(
          journalEntityId: 'feeder',
          change: any(named: 'change'),
        ),
      ).thenAnswer((_) async => null);
      await pump(tester, blocks: [_block(14, 15)]);
      await tap(tester, messages.dailyOsNextDayRelationTomorrow);

      expect(agent.blockActions, isEmpty);
      expect(find.text(messages.dailyOsNextBlockEditFailed), findsOneWidget);
    });
  });
}

late ValueNotifier<bool> _shown;

class _Progress extends TaskProgressController {
  new(super.id, this._minutes);

  final (int, int)? _minutes;

  @override
  Future<TaskProgressState?> build() async => switch (_minutes) {
    (final spent, final estimate) => TaskProgressState(
      progress: Duration(minutes: spent),
      estimate: Duration(minutes: estimate),
    ),
    null => null,
  };
}

class _Item extends ChecklistItemController {
  new(this._item, this._ticks, this._reading, this._saves)
    : super((id: _item.meta.id, taskId: 'feeder'));

  final ChecklistItem _item;
  final List<(String, bool)> _ticks;
  final Future<void>? Function()? _reading;
  final FutureOr<bool> _saves;

  @override
  Future<ChecklistItem?> build() async {
    // Outlives a folded row, as the real one does for a while.
    ref.keepAlive();
    await _reading?.call();
    return _item;
  }

  @override
  Future<bool> updateChecked({required bool checked}) async {
    _ticks.add((id, checked));
    state = AsyncData(
      _item.copyWith(data: _item.data.copyWith(isChecked: checked)),
    );
    return _saves;
  }
}
