import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);
const _id = 'evening_plan:dayplan-2026-06-08';
final _at = DateTime(2026, 6, 7, 21);

EveningPlanEntity _plan(
  List<EveningPlanItem> items, {
  DateTime? deletedAt,
}) => AgentDomainEntity.eveningPlan(
  id: _id,
  agentId: dailyOsPlannerAgentId,
  dayId: 'dayplan-2026-06-08',
  data: EveningPlanData(planDate: _day, items: items),
  createdAt: _at,
  updatedAt: _at,
  vectorClock: null,
  deletedAt: deletedAt,
) as EveningPlanEntity;

const _mustDo = EveningPlanItem(
  id: 'item-1',
  title: 'Ship the sardine cargo',
  taskId: 'task-1',
);
const _other = EveningPlanItem(id: 'item-2', title: 'Feed the penguins');

class _Locked extends LockdownController {
  new(this.categories);

  final Set<String> categories;

  @override
  LockdownState build() => LockdownState(categoryIds: categories);
}

void main() {
  setUpAll(registerAllFallbackValues);

  group('dayFocusProvider', () {
    late StreamController<Set<String>> updates;
    late TestGetItMocks mocks;
    late MockAgentRepository repository;
    late ProviderContainer container;

    setUp(() async {
      updates = StreamController<Set<String>>.broadcast();
      mocks = await setUpTestGetIt();
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);
      repository = MockAgentRepository();
      container = ProviderContainer(
        overrides: [
          ...getItServiceOverrides(),
          agentRepositoryProvider.overrideWithValue(repository),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await updates.close();
      await tearDownTestGetIt();
    });

    test('is null when the day has no plan register', () async {
      when(() => repository.getEntity(_id)).thenAnswer((_) async => null);

      expect(await container.read(dayFocusProvider(_day).future), isNull);
    });

    test('is null when the register is deleted or has no must-do', () async {
      for (final stored in [
        _plan([_mustDo], deletedAt: _at),
        _plan(const []),
      ]) {
        when(() => repository.getEntity(_id)).thenAnswer((_) async => stored);
        container.invalidate(dayFocusProvider(_day));

        expect(await container.read(dayFocusProvider(_day).future), isNull);
      }
    });

    test('is the must-do with its task as it stands now', () async {
      final task = TestTaskFactory.create(id: 'task-1', title: 'Renamed');
      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_mustDo, _other]));
      when(
        () => mocks.journalDb.journalEntityById('task-1'),
      ).thenAnswer((_) async => task);

      final focus = await container.read(dayFocusProvider(_day).future);

      expect(focus?.item, _mustDo);
      expect(focus?.task?.data.title, 'Renamed');
    });

    test('a must-do without a task, or with one gone, has no task', () async {
      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_other]));
      expect(
        (await container.read(dayFocusProvider(_day).future))?.task,
        isNull,
      );

      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_mustDo]));
      when(
        () => mocks.journalDb.journalEntityById('task-1'),
      ).thenAnswer((_) async => null);
      container.invalidate(dayFocusProvider(_day));
      final focus = await container.read(dayFocusProvider(_day).future);
      expect(focus?.item, _mustDo);
      expect(focus?.task, isNull);
    });

    test('hides a private task while private entries are hidden', () async {
      final task = TestTaskFactory.create(id: 'task-1', title: 'Secret');
      final private = task.copyWith(meta: task.meta.copyWith(private: true));
      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_mustDo]));
      when(
        () => mocks.journalDb.journalEntityById('task-1'),
      ).thenAnswer((_) async => private);
      final sub = container.listen(dayFocusProvider(_day), (_, _) {});
      addTearDown(sub.close);

      expect(
        (await container.read(dayFocusProvider(_day).future))?.hidden,
        isTrue,
      );

      // Showing private entries reveals it, on the toggle's notification.
      when(
        () => mocks.journalDb.getConfigFlag('private'),
      ).thenAnswer((_) async => true);
      updates.add({privateToggleNotification});
      await pumpEventQueue();
      expect(
        (await container.read(dayFocusProvider(_day).future))?.hidden,
        isFalse,
      );
    });

    test('hides a task outside the locked categories', () async {
      final task = TestTaskFactory.create(
        id: 'task-1',
        title: 'Elsewhere',
        categoryId: 'cat-home',
      );
      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_mustDo]));
      when(
        () => mocks.journalDb.journalEntityById('task-1'),
      ).thenAnswer((_) async => task);
      for (final (locked, hidden) in [
        (const <String>{}, false),
        ({'cat-work'}, true),
        ({'cat-home'}, false),
      ]) {
        final scoped = ProviderContainer(
          overrides: [
            ...getItServiceOverrides(),
            agentRepositoryProvider.overrideWithValue(repository),
            lockdownControllerProvider.overrideWith(() => _Locked(locked)),
          ],
        );
        addTearDown(scoped.dispose);
        expect(
          (await scoped.read(dayFocusProvider(_day).future))?.hidden,
          hidden,
          reason: '$locked',
        );
      }
    });

    test("reloads on the planner's writes and on task changes", () async {
      when(() => repository.getEntity(_id)).thenAnswer((_) async => null);
      final sub = container.listen(dayFocusProvider(_day), (_, _) {});
      addTearDown(sub.close);
      await container.read(dayFocusProvider(_day).future);

      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_other]));
      updates.add({dailyOsPlannerAgentId});
      await pumpEventQueue();
      expect(
        (await container.read(dayFocusProvider(_day).future))?.item,
        _other,
      );

      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_mustDo]));
      when(
        () => mocks.journalDb.journalEntityById('task-1'),
      ).thenAnswer((_) async => null);
      updates.add({taskNotification});
      await pumpEventQueue();
      expect(
        (await container.read(dayFocusProvider(_day).future))?.item,
        _mustDo,
      );

      when(() => repository.getEntity(_id)).thenAnswer((_) async => null);
      updates.add({'unrelated'});
      await pumpEventQueue();
      expect(
        (await container.read(dayFocusProvider(_day).future))?.item,
        _mustDo,
      );
    });
  });

  group('setDayFocus', () {
    late MockAgentRepository repository;
    late MockAgentSyncService sync;
    late MockUpdateNotifications notifications;
    final now = DateTime(2026, 6, 8, 7, 30);
    final task = TestTaskFactory.create(
      id: 'task-9',
      title: 'Count the penguins',
    );

    setUp(() {
      repository = MockAgentRepository();
      sync = MockAgentSyncService();
      notifications = MockUpdateNotifications();
      when(() => sync.upsertEntity(any())).thenAnswer((_) async {});
    });

    Future<EveningPlanEntity> write(Task? task) async {
      await withClock(
        Clock.fixed(now),
        () => setDayFocus(
          repository: repository,
          syncService: sync,
          notifications: notifications,
          date: _day,
          task: task,
        ),
      );
      verify(() => notifications.notify({dailyOsPlannerAgentId})).called(1);
      return verify(() => sync.upsertEntity(captureAny())).captured.single
          as EveningPlanEntity;
    }

    test('starts the register on a day without one', () async {
      when(() => repository.getEntity(_id)).thenAnswer((_) async => null);

      final written = await write(task);

      expect(written.id, _id);
      expect(written.agentId, dailyOsPlannerAgentId);
      expect(written.dayId, 'dayplan-2026-06-08');
      expect(written.createdAt, now);
      expect(written.updatedAt, now);
      expect(written.data.planDate, _day);
      expect(written.data.confirmedAt, now);
      expect(
        written.data.mustDo,
        const EveningPlanItem(
          id: 'task-9',
          title: 'Count the penguins',
          taskId: 'task-9',
        ),
      );
    });

    test('replaces the must-do and keeps the rest of the plan', () async {
      final stored = _plan([_mustDo, _other]);
      when(() => repository.getEntity(_id)).thenAnswer((_) async => stored);

      final written = await write(task);

      expect(written.createdAt, _at);
      expect(written.data.items.map((i) => i.id), ['task-9', 'item-2']);
    });

    test('clearing promotes no other item and loses none', () async {
      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_mustDo, _other]));

      final written = await write(null);

      expect(written.data.mustDo, isNull);
      expect(written.data.items, isEmpty);
      expect(written.data.candidates, [_other]);
    });

    test('a deleted register is started afresh', () async {
      when(
        () => repository.getEntity(_id),
      ).thenAnswer((_) async => _plan([_mustDo], deletedAt: _at));

      final written = await write(task);

      expect(written.createdAt, now);
      expect(written.deletedAt, isNull);
      expect(written.data.items.map((i) => i.id), ['task-9']);
    });
  });
}
