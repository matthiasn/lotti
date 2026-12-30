import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';

const _snapshotCategory = DayAgentCategory(
  id: 'cat-snapshot',
  name: 'Snapshot',
  colorHex: '5ED4B7',
);

void main() {
  test('is over once the task is closed, or the event was completed or did not '
      'take place', () {
    expect(const LiveTaskMetadata().isOver, isFalse);
    expect(const LiveTaskMetadata(closed: true).isOver, isTrue);
    expect(
      EventStatus.values.where((s) => !LiveTaskMetadata(eventStatus: s).isOver),
      [
        EventStatus.tentative,
        EventStatus.planned,
        EventStatus.ongoing,
        EventStatus.rescheduled,
      ],
    );
  });

  group('LiveTaskMetadata.categoryOr', () {
    test('keeps the persisted category when no live assignment exists', () {
      const metadata = LiveTaskMetadata();

      expect(metadata.categoryOr(_snapshotCategory), _snapshotCategory);
    });

    test('merges live identity and normalized color over the snapshot', () {
      const metadata = LiveTaskMetadata(
        categoryId: 'cat-live',
        categoryName: 'Penguin Logistics',
        categoryColorHex: '#A855F7CC',
      );

      expect(
        metadata.categoryOr(_snapshotCategory),
        const DayAgentCategory(
          id: 'cat-live',
          name: 'Penguin Logistics',
          colorHex: 'A855F7',
        ),
      );
    });

    test('expands a live CSS shorthand category color', () {
      const metadata = LiveTaskMetadata(
        categoryId: 'cat-live',
        categoryName: 'Penguin Logistics',
        categoryColorHex: '#a5F',
      );

      expect(
        metadata.categoryOr(_snapshotCategory).colorHex,
        'AA55FF',
      );
    });

    test('uses safe snapshot fallbacks for incomplete live definitions', () {
      const changedAssignment = LiveTaskMetadata(
        categoryId: 'cat-new',
        categoryName: ' ',
        categoryColorHex: '#BA',
      );
      const sameAssignment = LiveTaskMetadata(
        categoryId: 'cat-snapshot',
        categoryName: '',
      );

      expect(
        changedAssignment.categoryOr(_snapshotCategory),
        const DayAgentCategory(
          id: 'cat-new',
          name: 'cat-new',
          colorHex: '5ED4B7',
        ),
      );
      expect(
        sameAssignment.categoryOr(_snapshotCategory),
        _snapshotCategory,
      );

      expect(
        const LiveTaskMetadata(
          categoryId: 'cat-invalid',
          categoryName: 'Legacy category',
          categoryColorHex: '#NOPE!!',
        ).categoryOr(_snapshotCategory),
        const DayAgentCategory(
          id: 'cat-invalid',
          name: 'Legacy category',
          colorHex: '5ED4B7',
        ),
      );
    });
  });

  group('liveTaskMetadataProvider', () {
    late StreamController<Set<String>> updates;
    late TestGetItMocks mocks;
    late ProviderContainer container;

    setUp(() async {
      updates = StreamController<Set<String>>.broadcast();
      mocks = await setUpTestGetIt();
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);
      container = ProviderContainer(overrides: getItServiceOverrides());
    });

    tearDown(() async {
      container.dispose();
      await updates.close();
      await tearDownTestGetIt();
    });

    test('resolves task title, cover art, crop, and category', () async {
      final baseTask = TestTaskFactory.create(
        id: 'task-1',
        title: 'Feed the penguins',
        categoryId: 'cat-work',
      );
      final task = baseTask.copyWith(
        data: baseTask.data.copyWith(
          coverArtId: 'penguin-portrait',
          coverArtCropX: 0.25,
        ),
      );
      final category = CategoryTestUtils.createTestCategory(
        id: 'cat-work',
        name: 'Aquarium Operations',
        color: '#4F9DDE',
      );
      when(() => mocks.journalDb.journalEntityById('task-1')).thenAnswer(
        (_) async => task,
      );
      when(() => mocks.journalDb.getCategoryById('cat-work')).thenAnswer(
        (_) async => category,
      );

      final metadata = await container.read(
        liveTaskMetadataProvider('task-1').future,
      );

      expect(metadata.title, 'Feed the penguins');
      expect(metadata.coverArtId, 'penguin-portrait');
      expect(metadata.coverArtCropX, 0.25);
      expect(metadata.categoryId, 'cat-work');
      expect(metadata.categoryName, 'Aquarium Operations');
      expect(metadata.categoryColorHex, '#4F9DDE');
      expect(metadata.missing, isFalse);
    });

    test('says whether the task is closed', () async {
      final open = TestTaskFactory.create(id: 'task-1', title: 'Feed');
      final done = open.copyWith(
        data: open.data.copyWith(
          status: TaskStatus.done(
            id: 's',
            createdAt: DateTime(2026, 6, 8),
            utcOffset: 0,
          ),
        ),
      );
      when(
        () => mocks.journalDb.journalEntityById('task-1'),
      ).thenAnswer((_) async => open);
      when(
        () => mocks.journalDb.journalEntityById('task-2'),
      ).thenAnswer((_) async => done);

      Future<LiveTaskMetadata> read(String id) =>
          container.read(liveTaskMetadataProvider(id).future);
      expect((await read('task-1')).closed, isFalse);
      expect((await read('task-2')).closed, isTrue);
    });

    test('resolves an event with its title, category and status', () async {
      when(() => mocks.journalDb.journalEntityById('event-1')).thenAnswer(
        (_) async => testRehearsalEvent.copyWith(
          meta: testRehearsalEvent.meta.copyWith(categoryId: 'cat-work'),
        ),
      );
      when(() => mocks.journalDb.getCategoryById('cat-work')).thenAnswer(
        (_) async => CategoryTestUtils.createTestCategory(
          id: 'cat-work',
          name: 'Aquarium Operations',
        ),
      );

      final metadata = await container.read(
        liveTaskMetadataProvider('event-1').future,
      );

      expect(metadata.title, testRehearsalEvent.data.title);
      expect(metadata.categoryName, 'Aquarium Operations');
      expect(metadata.eventStatus, EventStatus.tentative);
      expect(metadata.missing, isFalse);
      expect(metadata.closed, isFalse);
    });

    test('reports a missing linked task without querying a category', () async {
      final metadata = await container.read(
        liveTaskMetadataProvider('missing-task').future,
      );

      expect(metadata.missing, isTrue);
      expect(metadata.title, isNull);
      verifyNever(() => mocks.journalDb.getCategoryById(any()));
    });

    test(
      'normalizes blank task metadata without querying a category',
      () async {
        final baseTask = TestTaskFactory.create(
          id: 'task-blank',
          title: '   ',
        );
        final task = baseTask.copyWith(
          data: baseTask.data.copyWith(coverArtId: '  '),
        );
        when(() => mocks.journalDb.journalEntityById('task-blank')).thenAnswer(
          (_) async => task,
        );

        final metadata = await container.read(
          liveTaskMetadataProvider('task-blank').future,
        );

        expect(metadata.title, isNull);
        expect(metadata.coverArtId, isNull);
        expect(metadata.categoryId, isNull);
        expect(metadata.coverArtCropX, task.data.coverArtCropX);
        verifyNever(() => mocks.journalDb.getCategoryById(any()));
      },
    );

    test('refreshes for task and category notifications only', () async {
      var task = TestTaskFactory.create(
        id: 'task-1',
        title: 'Old task title',
        categoryId: 'cat-work',
      );
      var category = CategoryTestUtils.createTestCategory(
        id: 'cat-work',
        name: 'Work',
      );
      when(() => mocks.journalDb.journalEntityById('task-1')).thenAnswer(
        (_) async => task,
      );
      when(() => mocks.journalDb.getCategoryById(any())).thenAnswer(
        (_) async => category,
      );

      final provider = liveTaskMetadataProvider('task-1');
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      expect((await container.read(provider.future)).title, 'Old task title');

      updates.add({'unrelated'});
      await Future<void>.value();
      verify(() => mocks.journalDb.journalEntityById('task-1')).called(1);

      task = TestTaskFactory.create(
        id: 'task-1',
        title: 'Renamed task title',
        categoryId: 'cat-personal',
      );
      category = CategoryTestUtils.createTestCategory(
        id: 'cat-personal',
        name: 'Personal',
      );
      updates.add({'task-1'});
      await Future<void>.value();
      final reassigned = await container.read(provider.future);
      expect(reassigned.title, 'Renamed task title');
      expect(reassigned.categoryId, 'cat-personal');

      category = category.copyWith(name: 'Penguin Logistics');
      updates.add({categoriesNotification});
      await Future<void>.value();
      final renamedCategory = await container.read(provider.future);
      expect(renamedCategory.categoryName, 'Penguin Logistics');
    });
  });

  testWidgets('watchLiveTaskMetadata projects the resolved task on rebuild', (
    tester,
  ) async {
    final mocks = await setUpTestGetIt();
    addTearDown(tearDownTestGetIt);
    when(
      () => mocks.updateNotifications.updateStream,
    ).thenAnswer((_) => const Stream<Set<String>>.empty());
    when(() => mocks.journalDb.journalEntityById('task-watch')).thenAnswer(
      (_) async => TestTaskFactory.create(
        id: 'task-watch',
        title: 'Count the penguins again',
      ),
    );

    await tester.pumpWidget(
      makeTestableWidget(
        Consumer(
          builder: (context, ref, _) {
            final metadata = watchLiveTaskMetadata(ref, 'task-watch');
            return Text(metadata.title ?? 'Resolving task');
          },
        ),
        overrides: getItServiceOverrides(),
      ),
    );
    expect(find.text('Resolving task'), findsOneWidget);

    await tester.pump();

    expect(find.text('Count the penguins again'), findsOneWidget);
  });

  // What the plan stored of an event may be private, so it stands in for the
  // event only where private entries are shown.
  for (final (showsPrivate, deleted, pending, resolved) in [
    (true, false, 'stored', 'stored'),
    (true, true, 'stored', 'stored'),
    (false, false, '', 'Private entry'),
    (false, true, '', 'Private entry'),
  ]) {
    testWidgets('an event not looked up yet, then '
        '${deleted ? 'deleted' : 'unreadable'}, is named by what the plan '
        'stored: $showsPrivate', (tester) async {
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      final lookup = Completer<JournalEntity?>();
      when(
        () => mocks.journalDb.journalEntityById('event-1'),
      ).thenAnswer((_) => lookup.future);
      await tester.pumpWidget(
        makeTestableWidget(
          Consumer(
            builder: (context, ref, _) => Text(
              watchLiveTaskMetadata(ref, 'event-1', isEvent: true).title ??
                  'stored',
            ),
          ),
          overrides: [
            ...getItServiceOverrides(),
            configFlagProvider(
              privateFlag,
            ).overrideWith((ref) => Stream.value(showsPrivate)),
          ],
        ),
      );
      await tester.pump();
      expect(find.text(pending), findsOneWidget);

      if (deleted) {
        lookup.complete(null);
      } else {
        lookup.completeError(ArgumentError('unreadable'));
      }
      await tester.pump();
      await tester.pump();
      expect(find.text(resolved), findsOneWidget);
    });
  }

  group('readLiveTaskTitle', () {
    Future<WidgetRef> pumpRef(WidgetTester tester) async {
      late WidgetRef captured;
      await tester.pumpWidget(
        makeTestableWidget(
          Consumer(
            builder: (context, ref, _) {
              captured = ref;
              return const SizedBox.shrink();
            },
          ),
          overrides: getItServiceOverrides(),
        ),
      );
      return captured;
    }

    testWidgets("reads the task's current title once, with nothing watching", (
      tester,
    ) async {
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(() => mocks.journalDb.journalEntityById('task-read')).thenAnswer(
        (_) async =>
            TestTaskFactory.create(id: 'task-read', title: 'Renamed since'),
      );
      final ref = await pumpRef(tester);

      final title = await tester.runAsync(
        () => readLiveTaskTitle(ref, ' task-read '),
      );

      expect(title, 'Renamed since');
    });

    testWidgets('names a private event only while private entries are shown', (
      tester,
    ) async {
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(() => mocks.journalDb.journalEntityById('event-1')).thenAnswer(
        (_) async => testRehearsalEvent.copyWith(
          meta: testRehearsalEvent.meta.copyWith(private: true),
        ),
      );
      final ref = await pumpRef(tester);

      for (final (shown, title) in [
        (true, testRehearsalEvent.data.title),
        (false, 'Private entry'),
      ]) {
        when(
          () => mocks.journalDb.getConfigFlag(privateFlag),
        ).thenAnswer((_) async => shown);
        expect(
          await tester.runAsync(() => readLiveTaskTitle(ref, 'event-1')),
          title,
        );
      }
      // One that is gone is not named by its snapshot either.
      expect(
        await tester.runAsync(
          () => readLiveTaskTitle(ref, 'gone', isEvent: true),
        ),
        'Private entry',
      );
    });

    testWidgets('a read that fails is no live title, so the caller keeps its '
        'snapshot', (tester) async {
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(
        () => mocks.journalDb.journalEntityById('task-broken'),
      ).thenThrow(StateError('database unavailable'));
      final ref = await pumpRef(tester);

      final title = await tester.runAsync(
        () => readLiveTaskTitle(ref, 'task-broken'),
      );

      expect(title, isNull);
      // An event's snapshot may be private, so it is not named by it.
      expect(
        await tester.runAsync(
          () => readLiveTaskTitle(ref, 'task-broken', isEvent: true),
        ),
        'Private entry',
      );
    });

    testWidgets('a blank id or a graph without the services reads nothing', (
      tester,
    ) async {
      final ref = await pumpRef(tester);

      // No services registered: nothing to resolve against.
      expect(await readLiveTaskTitle(ref, 'task-read'), isNull);
      expect(await readLiveTaskTitle(ref, '   '), isNull);
      expect(await readLiveTaskTitle(ref, null), isNull);
    });
  });

  test(
    'live resolution is available only with its two core services',
    () async {
      expect(canResolveLiveTaskMetadata(), isFalse);

      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);

      expect(canResolveLiveTaskMetadata(), isTrue);
    },
  );
}
