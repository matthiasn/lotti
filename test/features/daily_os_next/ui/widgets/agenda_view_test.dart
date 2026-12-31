// ignore_for_file: avoid_redundant_argument_values

import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_events_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/agenda_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_summary.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/time_spent_card.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fake_entry_controller.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';

Widget _wrap(Widget child, {List<Override> overrides = const []}) =>
    makeTestableWidgetNoScroll(
      child,
      overrides: overrides,
      mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
    );

const _category = DayAgentCategory(
  id: 'cat_work',
  name: 'Work',
  colorHex: '5ED4B7',
);

DraftPlan _draft({String? taskId, String? eventId}) {
  final day = DateTime(2026, 5, 26);
  return DraftPlan(
    dayDate: day,
    blocks: const [],
    bands: const [],
    capacityMinutes: 480,
    scheduledMinutes: 60,
    agendaItems: [
      AgendaItem(
        id: 'agenda-1',
        title: 'Complete client animation',
        category: _category,
        linkedBlockIds: const ['block-1'],
        taskId: taskId,
        eventId: eventId,
        totalEstimateMinutes: 60,
      ),
    ],
  );
}

JournalImage _image({String id = 'image-1'}) {
  final now = DateTime(2026, 5, 26, 9);
  return JournalImage(
    meta: Metadata(
      id: id,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now,
    ),
    data: ImageData(
      imageId: 'image-data-$id',
      imageFile: '$id.jpg',
      imageDirectory: '/covers/',
      capturedAt: now,
    ),
  );
}

void main() {
  tearDown(() => beamToNamedOverride = null);

  group('AgendaView', () {
    testWidgets('opens task-backed agenda items through app navigation', (
      tester,
    ) async {
      String? openedPath;
      beamToNamedOverride = (path) => openedPath = path;

      await tester.pumpWidget(_wrap(AgendaView(draft: _draft(taskId: 't1'))));
      await tester.pump();

      // The agenda title and the link badge both carry the item title
      // when no live task title resolves; tap the card title.
      await tester.tap(find.text('Complete client animation').first);
      await tester.pump();

      expect(openedPath, '/tasks/t1');
    });

    testWidgets("lists the day's events after its plan", (tester) async {
      final days = <DateTime>[];
      await tester.pumpWidget(
        _wrap(
          AgendaView(draft: _draft()),
          overrides: [
            dayEventsProvider.overrideWith((ref, date) async {
              days.add(date);
              return [testRehearsalEvent];
            }),
          ],
        ),
      );
      await tester.pump();

      expect(days, [DateTime(2026, 5, 26)]);
      expect(
        tester.getTopLeft(find.text(testRehearsalEvent.data.title)).dy,
        greaterThan(
          tester.getBottomLeft(find.text('Complete client animation')).dy,
        ),
      );
    });

    for (final (events, path) in [
      (true, '/events/${testRehearsalEvent.meta.id}'),
      (false, null),
    ]) {
      testWidgets('shows an event the plan holds time for once, under the plan '
          'with its status — events ${events ? 'on' : 'off'}', (tester) async {
        String? openedPath;
        beamToNamedOverride = (path) => openedPath = path;
        final mocks = await setUpTestGetIt();
        addTearDown(tearDownTestGetIt);
        when(
          () => mocks.journalDb.journalEntityById(testRehearsalEvent.meta.id),
        ).thenAnswer((_) async => testRehearsalEvent);

        await tester.pumpWidget(
          _wrap(
            AgendaView(draft: _draft(eventId: testRehearsalEvent.meta.id)),
            overrides: [
              dayEventsProvider.overrideWith(
                (ref, date) async => [testRehearsalEvent],
              ),
              configFlagProvider(
                enableEventsFlag,
              ).overrideWith((ref) => Stream.value(events)),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();

        final row = find.byType(DayAgendaRow);
        final title = find.text(testRehearsalEvent.data.title);
        expect(title, findsOneWidget);
        expect(find.descendant(of: row, matching: title), findsOneWidget);
        expect(
          find.descendant(of: row, matching: find.textContaining('Tentative')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.byIcon(EventStatus.tentative.icon),
          ),
          findsOneWidget,
        );

        await tester.tap(title);
        expect(openedPath, path);
      });
    }

    testWidgets(
      'a private event is not named once private entries are hidden',
      (
        tester,
      ) async {
        final mocks = await setUpTestGetIt();
        addTearDown(tearDownTestGetIt);
        final id = testRehearsalEvent.meta.id;
        when(() => mocks.journalDb.journalEntityById(id)).thenAnswer(
          (_) async => testRehearsalEvent.copyWith(
            meta: testRehearsalEvent.meta.copyWith(private: true),
          ),
        );
        final showsPrivate = StreamController<bool>();
        addTearDown(showsPrivate.close);
        final block = TimeBlock(
          id: 'block-1',
          title: 'Complete client animation',
          start: DateTime(2026, 5, 26, 9),
          end: DateTime(2026, 5, 26, 10),
          type: TimeBlockType.ai,
          state: TimeBlockState.drafted,
          category: _category,
          eventId: id,
          reason: 'The ice pad is free then',
        );

        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: _draft(eventId: id).copyWith(blocks: [block]),
            ),
            overrides: [
              configFlagProvider(
                privateFlag,
              ).overrideWith((ref) => showsPrivate.stream),
            ],
          ),
        );
        showsPrivate.add(true);
        await tester.pump();
        await tester.pump();
        expect(find.text(testRehearsalEvent.data.title), findsOneWidget);

        showsPrivate.add(false);
        await tester.pump();
        await tester.pump();
        expect(find.text('Private entry'), findsOneWidget);
        // Nor by what the plan stored of it.
        for (final words in ['rehearsal', 'client animation', 'ice pad']) {
          expect(find.textContaining(words), findsNothing);
        }
      },
    );

    testWidgets('marks a task whose time went by with nothing recorded', (
      tester,
    ) async {
      final day = DateTime(2026, 5, 26);
      Future<void> pump(List<DayMissedTask> missed) => tester.pumpWidget(
        _wrap(
          AgendaView(draft: _draft(taskId: 't1')),
          overrides: [
            dayMissedWorkProvider.overrideWith((ref, date) => missed),
          ],
        ),
      );
      await pump([
        (
          taskId: 't1',
          title: 'Feed',
          block: TimeBlock(
            id: 'b1',
            title: 'Feed',
            start: day,
            end: day,
            type: TimeBlockType.ai,
            state: TimeBlockState.drafted,
            category: _category,
          ),
        ),
      ]);
      await tester.pump();
      final label = tester
          .element(find.byType(AgendaView))
          .messages
          .dailyOsNextAgendaStateUntouched;
      expect(find.textContaining(label), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(const []);
      await tester.pump();
      expect(find.textContaining(label), findsNothing);
    });

    testWidgets('leaves standalone agenda items inert', (tester) async {
      String? openedPath;
      beamToNamedOverride = (path) => openedPath = path;

      await tester.pumpWidget(_wrap(AgendaView(draft: _draft())));
      await tester.pump();

      await tester.tap(find.text('Complete client animation'));
      await tester.pump();

      expect(openedPath, isNull);
    });

    testWidgets('uses live task title for linked agenda items', (
      tester,
    ) async {
      final updates = StreamController<Set<String>>.broadcast();
      addTearDown(updates.close);
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);

      var task = TestTaskFactory.create(
        id: 't1',
        title: 'Updated task title',
      );
      when(() => mocks.journalDb.journalEntityById('t1')).thenAnswer(
        (_) async => task,
      );

      await tester.pumpWidget(
        _wrap(AgendaView(draft: _draft(taskId: 't1'))),
      );
      await tester.pump();

      // The live task name renders on the row's meta line; the row title
      // keeps the agenda intent line.
      expect(find.text('Updated task title'), findsOneWidget);
      // Not the plan's own wording for it besides.
      expect(find.text('Complete client animation'), findsNothing);

      task = TestTaskFactory.create(
        id: 't1',
        title: 'Renamed from task detail',
      );
      updates.add({'t1'});
      // Two idle/pump cycles are required, not padding. `updateStream` is a
      // broadcast `StreamController`: the first idle lets the broadcast event
      // reach the watching provider's subscription and schedule a refetch, the
      // first pump runs that microtask and the async `journalEntityById` lookup
      // resolves the new task; the second idle/pump then flushes the resulting
      // provider state change into a rebuild so the renamed title is rendered.
      await tester.idle();
      await tester.pump();
      await tester.idle();
      await tester.pump();

      expect(find.text('Renamed from task detail'), findsOneWidget);
      expect(find.text('Updated task title'), findsNothing);
    });

    testWidgets("a planned task finished on its own page is not what's left", (
      tester,
    ) async {
      final updates = StreamController<Set<String>>.broadcast();
      addTearDown(updates.close);
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);
      Task task({required bool done}) {
        final at = DateTime(2026, 5, 26, 9);
        return TestTaskFactory.create(
          id: 't1',
          title: 'Animate the penguins',
          status: done
              ? TaskStatus.done(id: 's', createdAt: at, utcOffset: 0)
              : TaskStatus.open(id: 's', createdAt: at, utcOffset: 0),
        );
      }

      var stored = task(done: false);
      when(
        () => mocks.journalDb.journalEntityById('t1'),
      ).thenAnswer((_) async => stored);
      // Its block stays open in the plan throughout.
      final draft = _draft(taskId: 't1');
      await tester.pumpWidget(
        _wrap(
          AgendaView(
            draft: draft,
            header: DayAgendaSummary(
              draft: draft,
              actualBlocks: const [],
            ),
          ),
          overrides: [
            dayAgendaLeftOnlyProvider.overrideWithBuild((_, _) => true),
          ],
        ),
      );
      await tester.pump();
      expect(find.text('Animate the penguins'), findsOneWidget);
      expect(find.text('1 of 1 left'), findsNWidgets(2));

      stored = task(done: true);
      updates.add({'t1'});
      await tester.idle();
      await tester.pump();
      await tester.idle();
      await tester.pump();

      expect(find.text('Animate the penguins'), findsNothing);
      final messages = tester.element(find.byType(AgendaView)).messages;
      expect(find.text(messages.dailyOsNextAgendaPlanDone), findsOneWidget);
    });

    testWidgets(
      'projects task category reassignment and category edits immediately',
      (tester) async {
        final updates = StreamController<Set<String>>.broadcast();
        addTearDown(updates.close);
        final mocks = await setUpTestGetIt();
        addTearDown(tearDownTestGetIt);
        when(
          () => mocks.updateNotifications.updateStream,
        ).thenAnswer((_) => updates.stream);

        var task = TestTaskFactory.create(
          id: 't1',
          title: 'Move the penguins',
          categoryId: 'cat-work',
        );
        var personal = CategoryTestUtils.createTestCategory(
          id: 'cat-personal',
          name: 'Personal',
          color: '#34D399',
        );
        final work = CategoryTestUtils.createTestCategory(
          id: 'cat-work',
          name: 'Work',
          color: '#4F9DDE',
        );
        when(() => mocks.journalDb.journalEntityById('t1')).thenAnswer(
          (_) async => task,
        );
        when(() => mocks.journalDb.getCategoryById(any())).thenAnswer(
          (invocation) async =>
              switch (invocation.positionalArguments.single as String) {
                'cat-work' => work,
                'cat-personal' => personal,
                _ => null,
              },
        );

        await tester.pumpWidget(
          _wrap(AgendaView(draft: _draft(taskId: 't1'))),
        );
        await tester.pump();

        DayAgendaRow agendaCard() =>
            tester.widget<DayAgendaRow>(find.byType(DayAgendaRow));
        expect(agendaCard().item.category.id, 'cat-work');
        expect(agendaCard().item.category.name, 'Work');
        expect(agendaCard().item.category.colorHex, '4F9DDE');

        task = TestTaskFactory.create(
          id: 't1',
          title: 'Move the penguins',
          categoryId: 'cat-personal',
        );
        updates.add({'t1'});
        await tester.idle();
        await tester.pump();
        await tester.idle();
        await tester.pump();

        expect(agendaCard().item.category.id, 'cat-personal');
        expect(agendaCard().item.category.name, 'Personal');
        expect(agendaCard().item.category.colorHex, '34D399');

        personal = personal.copyWith(
          name: 'Penguin Logistics',
          color: '#A855F7',
        );
        updates.add({categoriesNotification});
        await tester.idle();
        await tester.pump();
        await tester.idle();
        await tester.pump();

        expect(agendaCard().item.category.id, 'cat-personal');
        expect(agendaCard().item.category.name, 'Penguin Logistics');
        expect(agendaCard().item.category.colorHex, 'A855F7');
      },
    );

    testWidgets('leaves linked task cover art to the task page', (
      tester,
    ) async {
      final updates = StreamController<Set<String>>.broadcast();
      addTearDown(updates.close);
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);

      final baseTask = TestTaskFactory.create(
        id: 't1',
        title: 'Task with cover art',
      );
      final task = baseTask.copyWith(
        data: baseTask.data.copyWith(
          coverArtId: 'image-1',
          coverArtCropX: 0.25,
        ),
      );
      when(() => mocks.journalDb.journalEntityById('t1')).thenAnswer(
        (_) async => task,
      );

      await tester.pumpWidget(
        _wrap(
          AgendaView(draft: _draft(taskId: 't1')),
          overrides: [createEntryControllerOverride(_image())],
        ),
      );
      await tester.pump();

      // The category dot is the row's only mark; the cover stays on the
      // task page and in the companion's cards.
      expect(find.byType(DayAgendaRow), findsOneWidget);
      expect(find.byType(CoverArtThumbnail), findsNothing);
    });

    testWidgets('shows a visible fallback when a linked task is missing', (
      tester,
    ) async {
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);

      await tester.pumpWidget(
        _wrap(AgendaView(draft: _draft(taskId: 'missing-task'))),
      );
      await tester.pump();
      await tester.pump();

      final messages = tester.element(find.byType(AgendaView)).messages;
      expect(
        find.text(messages.conflictDetailEntryNotFoundTitle),
        findsOneWidget,
      );
      expect(find.text('Complete client animation'), findsOneWidget);
    });

    testWidgets(
      "shows the task's own one-liner, never why the planner placed it",
      (tester) async {
        final draft = DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: [
            TimeBlock(
              id: 'block-1',
              title: 'Deep work',
              start: DateTime(2026, 5, 26, 9),
              end: DateTime(2026, 5, 26, 10),
              type: TimeBlockType.ai,
              state: TimeBlockState.drafted,
              category: _category,
              reason: 'High-energy window 8-10:30.',
            ),
          ],
          bands: const [],
          capacityMinutes: 480,
          scheduledMinutes: 60,
          agendaItems: const [
            AgendaItem(
              id: 'agenda-1',
              title: 'Deep work',
              category: _category,
              linkedBlockIds: ['block-1'],
              taskId: 'task-1',
            ),
          ],
        );
        await tester.pumpWidget(
          _wrap(
            AgendaView(draft: draft),
            overrides: [
              taskOneLinerProvider.overrideWith(
                (ref, id) => id == 'task-1' ? 'Two tables are moved.' : null,
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Two tables are moved.'), findsOneWidget);
        expect(find.text('High-energy window 8-10:30.'), findsNothing);
      },
    );

    testWidgets("a private task's one-liner shows only while private entries "
        'do', (tester) async {
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      final task = TestTaskFactory.create(id: 't1');
      when(() => mocks.journalDb.journalEntityById('t1')).thenAnswer(
        (_) async => task.copyWith(meta: task.meta.copyWith(private: true)),
      );
      for (final showsPrivate in [true, false]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _wrap(
            AgendaView(draft: _draft(taskId: 't1')),
            overrides: [
              taskOneLinerProvider.overrideWith((ref, id) => 'Two are moved.'),
              configFlagProvider(
                privateFlag,
              ).overrideWith((ref) => Stream.value(showsPrivate)),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(
          find.text('Two are moved.'),
          showsPrivate ? findsOneWidget : findsNothing,
        );
      }
    });

    group('order and card', () {
      TimeBlock block(String id, int hour, {bool dropped = false}) => TimeBlock(
        id: id,
        title: id,
        start: DateTime(2026, 5, 26, hour),
        end: DateTime(2026, 5, 26, hour + 1),
        type: TimeBlockType.ai,
        state: dropped ? TimeBlockState.dropped : TimeBlockState.drafted,
        category: _category,
      );
      AgendaItem item(String id, List<String> blocks) => AgendaItem(
        id: id,
        title: 'Item $id',
        category: _category,
        linkedBlockIds: blocks,
      );
      DraftPlan plan(List<TimeBlock> blocks, List<AgendaItem> items) =>
          DraftPlan(
            dayDate: DateTime(2026, 5, 26),
            blocks: blocks,
            bands: const [],
            capacityMinutes: 480,
            scheduledMinutes: 0,
            agendaItems: items,
          );
      List<(String, DateTime?)> rowsOf(WidgetTester tester) => [
        for (final row in tester.widgetList<DayAgendaRow>(
          find.byType(DayAgendaRow),
        ))
          (row.item.id, row.start),
      ];

      AgendaItem done(String id, List<String> blocks) => AgendaItem(
        id: id,
        title: 'Item $id',
        category: _category,
        linkedBlockIds: blocks,
        state: AgendaItemState.done,
      );
      final doneRun = find.byKey(const ValueKey('daily_os_agenda_done_run'));

      testWidgets(
        'two or more finished items at the head of the day fold into one '
        'row that unfolds them in place',
        (tester) async {
          await tester.pumpWidget(
            _wrap(
              AgendaView(
                draft: plan(
                  [block('b8', 8), block('b9', 9), block('b10', 10)],
                  [
                    done('first', ['b8']),
                    done('second', ['b9']),
                    item('open', ['b10']),
                  ],
                ),
              ),
            ),
          );
          final messages = tester.element(find.byType(AgendaView)).messages;

          // Folded: the run is one row at the first item's time, and only
          // the open item is listed.
          expect(doneRun, findsOneWidget);
          expect(find.text(messages.dailyOsNextAgendaDoneRun(2)), findsOne);
          expect(
            find.descendant(of: doneRun, matching: find.text('8:00 AM')),
            findsOneWidget,
          );
          expect(rowsOf(tester).map((r) => r.$1), ['open']);
          // Its own chevron: the folded briefing at the foot has one too.
          expect(
            find.descendant(
              of: doneRun,
              matching: find.byIcon(LottiIcons.chevronDown),
            ),
            findsOneWidget,
          );
          expect(
            tester.getSemantics(doneRun),
            matchesSemantics(
              label: messages.dailyOsNextAgendaShowDone,
              isButton: true,
              hasExpandedState: true,
              hasTapAction: true,
            ),
          );

          await tester.tap(doneRun);
          await tester.pump();

          expect(rowsOf(tester).map((r) => r.$1), ['first', 'second', 'open']);
          // Its own chevron: the folded briefing at the foot has one too.
          expect(
            find.descendant(
              of: doneRun,
              matching: find.byIcon(LottiIcons.chevronUp),
            ),
            findsOneWidget,
          );
          expect(
            tester.getSemantics(doneRun),
            matchesSemantics(
              label: messages.dailyOsNextAgendaHideDone,
              isButton: true,
              hasExpandedState: true,
              isExpanded: true,
              hasTapAction: true,
            ),
          );

          await tester.tap(doneRun);
          await tester.pump();
          expect(rowsOf(tester).map((r) => r.$1), ['open']);
        },
      );

      testWidgets('a single finished item is listed as it is', (tester) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b8', 8), block('b10', 10)],
                [
                  done('first', ['b8']),
                  item('open', ['b10']),
                ],
              ),
            ),
          ),
        );

        expect(doneRun, findsNothing);
        expect(rowsOf(tester).map((r) => r.$1), ['first', 'open']);
      });

      testWidgets('a folded run with no blocks shows a dash for its time', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(const [], [done('a', const []), done('b', const [])]),
            ),
          ),
        );

        expect(
          find.descendant(of: doneRun, matching: find.text('—')),
          findsOneWidget,
        );
      });

      testWidgets('the header scrolls in above the rows', (tester) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b9', 9)],
                [
                  item('only', ['b9']),
                ],
              ),
              header: const Text('briefing'),
            ),
          ),
        );

        expect(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.text('briefing'),
          ),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(find.text('briefing')).dy,
          lessThan(tester.getTopLeft(find.byType(DayAgendaRow)).dy),
        );
      });

      testWidgets('orders the rows by their first block, not plan order', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b9', 9), block('b13', 13), block('b11', 11)],
                [
                  item('late', ['b13']),
                  item('early', ['b9', 'b11']),
                ],
              ),
            ),
          ),
        );

        expect(rowsOf(tester), [
          ('early', DateTime(2026, 5, 26, 9)),
          ('late', DateTime(2026, 5, 26, 13)),
        ]);
      });

      testWidgets('an item with several blocks takes the earliest start', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b14', 14), block('b8', 8)],
                [
                  item('split', ['b14', 'b8']),
                ],
              ),
            ),
          ),
        );

        expect(rowsOf(tester).single.$2, DateTime(2026, 5, 26, 8));
      });

      testWidgets('items with no block sort last, in plan order', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b10', 10)],
                [
                  item('loose-a', const []),
                  item('timed', ['b10']),
                  item('loose-b', ['missing']),
                ],
              ),
            ),
          ),
        );

        expect(rowsOf(tester), [
          ('timed', DateTime(2026, 5, 26, 10)),
          ('loose-a', null),
          ('loose-b', null),
        ]);
      });

      testWidgets('items starting together keep plan order', (tester) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('x', 9), block('y', 9)],
                [
                  item('second', ['y']),
                  item('first', ['x']),
                ],
              ),
            ),
          ),
        );

        expect(rowsOf(tester).map((r) => r.$1), ['second', 'first']);
      });

      testWidgets('a dropped block holds no time', (tester) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('gone', 7, dropped: true), block('kept', 12)],
                [
                  item('moved', ['gone', 'kept']),
                ],
              ),
            ),
          ),
        );

        expect(rowsOf(tester).single.$2, DateTime(2026, 5, 26, 12));
      });

      testWidgets('the rows share one card, each keyed by its item', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b9', 9), block('b10', 10)],
                [
                  item('a', ['b9']),
                  item('b', ['b10']),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(DsRowsCard), findsOneWidget);
        expect(find.byKey(const ValueKey('a')), findsOneWidget);
        expect(find.byKey(const ValueKey('b')), findsOneWidget);
      });

      testWidgets('renaming a standalone row hands the item and its title up', (
        tester,
      ) async {
        final renames = <(String, String)>[];
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b9', 9)],
                [
                  item('solo', ['b9']),
                ],
              ),
              onRenameItem: (item, title) => renames.add((item.id, title)),
            ),
          ),
        );

        await tester.tap(find.text('Item solo'));
        await tester.pump();
        await tester.enterText(
          find.byKey(const Key('daily_os_editable_title_field')),
          'Renamed',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(renames, [('solo', 'Renamed')]);
      });

      testWidgets('renaming a standalone row hands the item and its title up', (
        tester,
      ) async {
        final renames = <(String, String)>[];
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: plan(
                [block('b9', 9)],
                [
                  item('solo', ['b9']),
                ],
              ),
              onRenameItem: (item, title) => renames.add((item.id, title)),
            ),
          ),
        );

        await tester.tap(find.text('Item solo'));
        await tester.pump();
        await tester.enterText(
          find.byKey(const Key('daily_os_editable_title_field')),
          'Renamed',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(renames, [('solo', 'Renamed')]);
      });

      testWidgets('a plan with no items draws no card', (tester) async {
        await tester.pumpWidget(
          _wrap(AgendaView(draft: plan(const [], const []))),
        );

        expect(find.byType(DsRowsCard), findsNothing);
      });
    });

    testWidgets('the "No plan yet" row starts the check-in when tapped', (
      tester,
    ) async {
      var started = 0;
      await tester.pumpWidget(
        _wrap(
          AgendaView(
            draft: DraftPlan.emptyForDay(DateTime(2026, 5, 26)),
            hasPlan: false,
            onStartCheckIn: () => started++,
          ),
        ),
      );
      final messages = tester.element(find.byType(AgendaView)).messages;

      expect(
        find.descendant(
          of: find.byType(AgendaView),
          matching: find.byIcon(LottiIcons.chevronRight),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(messages.dailyOsNextAgendaNoPlanTitle));
      expect(started, 1);
    });

    testWidgets(
      'a day without a plan keeps the Plan header over its row and the '
      "day's time per task under it, never the session list",
      (tester) async {
        final start = DateTime(2026, 5, 26, 9);
        await tester.pumpWidget(
          _wrap(
            AgendaView(
              draft: DraftPlan.emptyForDay(DateTime(2026, 5, 26)),
              hasPlan: false,
              actualBlocks: [
                TimeBlock(
                  id: 'actual:walk',
                  title: 'Walk',
                  start: start,
                  end: start.add(const Duration(minutes: 40)),
                  type: TimeBlockType.manual,
                  state: TimeBlockState.completed,
                  category: _category,
                  taskId: 't-walk',
                ),
              ],
            ),
          ),
        );
        final messages = tester.element(find.byType(AgendaView)).messages;
        double top(Finder f) => tester.getTopLeft(f).dy;

        final header = find.text(messages.dailyOsNextTimelinePlanned);
        final row = find.text(messages.dailyOsNextAgendaNoPlanTitle);
        final tracked = find.byKey(const Key('daily_os_task_totals_card'));
        expect(header, findsOneWidget);
        expect(tracked, findsOneWidget);
        // The session-by-session list is the Activity tab's.
        expect(find.byType(TimeSpentCard), findsNothing);
        expect(top(header), lessThan(top(row)));
        expect(top(row), lessThan(top(tracked)));
        expect(find.text('Walk'), findsOneWidget);
      },
    );

    testWidgets('a day without a plan or tracked time has no time per task', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          AgendaView(
            draft: DraftPlan.emptyForDay(DateTime(2026, 5, 26)),
            hasPlan: false,
          ),
        ),
      );

      expect(find.byKey(const Key('daily_os_task_totals_card')), findsNothing);
    });

    testWidgets('a planned task that is also due is under Plan only', (
      tester,
    ) async {
      DateTime? asked;
      await tester.pumpWidget(
        _wrap(
          AgendaView(draft: _draft(taskId: 't1')),
          overrides: [
            dayDueTasksProvider.overrideWith((ref, date) async {
              asked = date;
              return (
                notDone: [
                  TestTaskFactory.create(
                    id: 't1',
                    title: 'Complete client animation',
                  ),
                  TestTaskFactory.create(id: 'due-1', title: 'File taxes'),
                ],
                done: const <Task>[],
              );
            }),
          ],
        ),
      );
      await tester.pump();
      final messages = tester.element(find.byType(AgendaView)).messages;
      double top(Finder f) => tester.getTopLeft(f).dy;

      expect(asked, DateTime(2026, 5, 26));
      final planned = find.text('Complete client animation');
      expect(planned, findsOneWidget);
      final due = find.text(messages.dailyOsNextAgendaDueNotPlanned);
      expect(top(planned), lessThan(top(due)));
      expect(top(due), lessThan(top(find.text('File taxes'))));
    });

    testWidgets('on a Mac, pulling past the top leaves the list where it is', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          // Longer than the window: a list that fits does not scroll at all.
          AgendaView(
            draft: _draft(),
            header: const SizedBox(height: 1200, child: Text('summary')),
          ),
        ),
      );
      final summary = find.text('summary');
      final rest = tester.getTopLeft(summary).dy;

      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      await gesture.panZoomStart(tester.getCenter(find.byType(AgendaView)));
      await gesture.panZoomUpdate(
        tester.getCenter(find.byType(AgendaView)),
        pan: const Offset(0, 120),
      );
      await tester.pump();
      expect(tester.getTopLeft(summary).dy, rest);
      await gesture.panZoomEnd();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(summary).dy, rest);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'the focus marks its plan row; the plan comes first, then events, '
      'what is due, goals, the time spent and the written briefing',
      (
        tester,
      ) async {
        final asked = <String, DateTime>{};
        await withClock(Clock.fixed(DateTime(2026, 5, 26, 8)), () async {
          await tester.pumpWidget(
            _wrap(
              AgendaView(
                draft: _draft(taskId: 't1'),
                actualBlocks: [
                  TimeBlock(
                    id: 'session',
                    title: 'Write report',
                    start: DateTime(2026, 5, 26, 7),
                    end: DateTime(2026, 5, 26, 7, 30),
                    type: TimeBlockType.manual,
                    state: TimeBlockState.completed,
                    category: _category,
                    taskId: 't2',
                  ),
                ],
              ),
              overrides: [
                dayEventsProvider.overrideWith(
                  (ref, date) async => [testRehearsalEvent],
                ),
                dayFocusProvider.overrideWith((ref, date) async {
                  asked['focus'] = date;
                  return (
                    item: const EveningPlanItem(
                      id: 'i',
                      title: 'Complete client animation',
                      taskId: 't1',
                    ),
                    task: null,
                  );
                }),
                dayDueTasksProvider.overrideWith(
                  (ref, date) async => (
                    notDone: [
                      TestTaskFactory.create(id: 'due-1', title: 'File taxes'),
                    ],
                    done: const <Task>[],
                  ),
                ),
                goalHomeEntriesProvider.overrideWithValue((
                  entries: const [],
                  resolved: true,
                )),
                dayGoalsProvider.overrideWith((ref, date) async {
                  asked['goals'] = date;
                  return (
                    open: [
                      (
                        agentId: 'swim',
                        title: 'Swim twice a week',
                        measured: null,
                        verdict: null,
                        progress: null,
                      ),
                    ],
                    achieved: const <DayGoal>[],
                  );
                }),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();
        });
        double top(Finder f) => tester.getTopLeft(f).dy;

        expect(asked, {
          'focus': DateTime(2026, 5, 26),
          'goals': DateTime(2026, 5, 26),
        });
        // No card of its own: the plan row names its task once and says
        // "Focus" on its meta line; the due task without it does not.
        final messages = tester.element(find.byType(AgendaView)).messages;
        expect(
          find.textContaining('Complete client animation'),
          findsOneWidget,
        );
        final focusLabel = find.textContaining(
          messages.dailyOsNextAgendaFocus,
          findRichText: true,
        );
        expect(focusLabel, findsOneWidget);
        final planned = find.text('Complete client animation');
        final order = [
          planned,
          focusLabel,
          find.text(testRehearsalEvent.data.title),
          find.text('File taxes'),
          find.text('Swim twice a week'),
          find.text('Write report'),
        ].map(top).toList();
        expect(order, [...order]..sort());
        // Every name starts on one line, whatever leads its row.
        expect(
          {
            for (final name in [
              planned,
              find.text(testRehearsalEvent.data.title),
              find.text('File taxes'),
              find.text('Swim twice a week'),
              find.text('Write report'),
            ])
              tester.getTopLeft(name).dx,
          },
          hasLength(1),
        );
      },
    );

    testWidgets('without a way to check in, the row is not a button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          AgendaView(
            draft: DraftPlan.emptyForDay(DateTime(2026, 5, 26)),
            hasPlan: false,
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(AgendaView),
          matching: find.byIcon(LottiIcons.chevronRight),
        ),
        findsNothing,
      );
      expect(
        find.byKey(const Key('daily_os_agenda_start_check_in')),
        findsNothing,
      );
    });

    testWidgets(
      'no-plan day shows one "No plan yet" row; a real plan with zero '
      'agenda items does not',
      (tester) async {
        final draft = DraftPlan(
          dayDate: DateTime(2026, 5, 26),
          blocks: const [],
          bands: const [],
          capacityMinutes: 240,
          scheduledMinutes: 0,
          agendaItems: const [],
        );
        await tester.pumpWidget(
          _wrap(AgendaView(draft: draft, hasPlan: false)),
        );

        final messages = tester.element(find.byType(AgendaView)).messages;
        expect(
          find.text(messages.dailyOsNextAgendaNoPlanTitle),
          findsOneWidget,
        );
        // The invitation to check in is the briefing's and the footer's;
        // the row only says there is no plan.
        expect(find.byType(DayRowScaffold), findsOneWidget);
        expect(find.byType(DayAgendaRow), findsNothing);
        // No tracked time -> no time per task either.
        expect(
          find.byKey(const Key('daily_os_task_totals_card')),
          findsNothing,
        );

        // With a real (if empty) plan the no-plan copy would be a lie.
        await tester.pumpWidget(_wrap(AgendaView(draft: draft)));
        expect(
          find.text(messages.dailyOsNextAgendaNoPlanTitle),
          findsNothing,
        );
      },
    );
  });
}
