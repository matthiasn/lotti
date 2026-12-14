import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_task_picker.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_focus_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);
final _at = DateTime(2026, 6, 8, 9);
const _item = EveningPlanItem(
  id: 'task-1',
  title: 'Ship the sardine cargo',
  taskId: 'task-1',
);

Task _task({bool done = false}) => TestTaskFactory.create(
  id: 'task-1',
  title: 'Ship the sardine cargo',
  status: done
      ? TaskStatus.done(id: 's', createdAt: _at, utcOffset: 0)
      : TaskStatus.open(id: 's', createdAt: _at, utcOffset: 0),
);

late _Scope _scope;

/// A lockdown the test moves by hand, without the entity cache the real
/// controller mirrors its scope into.
class _Scope extends LockdownController {
  @override
  LockdownState build() => LockdownState.inactive;

  void lock(Set<String> categoryIds) =>
      state = LockdownState(categoryIds: categoryIds);
}

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentRepository repository;
  late MockAgentSyncService sync;
  late MockUpdateNotifications notifications;

  setUp(() {
    repository = MockAgentRepository();
    sync = MockAgentSyncService();
    notifications = MockUpdateNotifications();
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(() => sync.upsertEntity(any())).thenAnswer((_) async {});
  });
  tearDown(() => beamToNamedOverride = null);

  Future<void> pump(
    WidgetTester tester,
    DayFocus? focus, {
    DateTime? now,
    Task? picked,
    bool showPrivate = false,
  }) async {
    await withClock(Clock.fixed(now ?? DateTime(2026, 6, 8, 7)), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          SingleChildScrollView(child: DayFocusCard(date: _day)),
          overrides: [
            dayFocusProvider.overrideWith((ref, date) async => focus),
            configFlagProvider.overrideWith(
              (ref, name) => Stream.value(showPrivate),
            ),
            lockdownControllerProvider.overrideWith(() => _scope = _Scope()),
            agentRepositoryProvider.overrideWithValue(repository),
            agentSyncServiceProvider.overrideWithValue(sync),
            updateNotificationsProvider.overrideWithValue(notifications),
            dayBlockTaskPickerProvider.overrideWithValue(
              (context) async => picked,
            ),
          ],
          mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
        ),
      );
      await tester.pump();
      await tester.pump();
    });
  }

  testWidgets('shows the one thing and opens its task', (tester) async {
    String? opened;
    beamToNamedOverride = (path) => opened = path;
    await pump(tester, (item: _item, task: _task()));
    final messages = tester.element(find.byType(DayFocusCard)).messages;

    expect(find.text(messages.dailyOsNextAgendaFocus), findsOneWidget);
    expect(find.text('Ship the sardine cargo'), findsOneWidget);
    expect(find.byType(DayCategoryDot), findsOneWidget);
    expect(find.text(messages.dailyOsNextAgendaFocusDone), findsNothing);

    await tester.tap(find.text('Ship the sardine cargo'));
    expect(opened, '/tasks/task-1');
  });

  testWidgets('a done one thing wears the check and says so', (tester) async {
    await pump(tester, (item: _item, task: _task(done: true)));
    final messages = tester.element(find.byType(DayFocusCard)).messages;

    expect(
      find.byKey(const ValueKey('daily_os_agenda_focus_done')),
      findsOneWidget,
    );
    expect(find.text(messages.dailyOsNextAgendaFocusDone), findsOneWidget);
    expect(find.byType(DayCategoryDot), findsNothing);
  });

  testWidgets('its task gone, it keeps its own title and opens nothing', (
    tester,
  ) async {
    String? opened;
    beamToNamedOverride = (path) => opened = path;
    const item = EveningPlanItem(id: 'i', title: 'Feed the penguins');
    await pump(tester, (item: item, task: null));

    await tester.tap(find.text('Feed the penguins'));
    expect(opened, isNull);
  });

  testWidgets('the close button clears it', (tester) async {
    await pump(tester, (item: _item, task: _task()));

    await tester.tap(find.byKey(const ValueKey('daily_os_agenda_focus_clear')));
    await tester.pump();

    final written =
        verify(() => sync.upsertEntity(captureAny())).captured.single
            as EveningPlanEntity;
    expect(written.data.items, isEmpty);
    verify(() => notifications.notify({dailyOsPlannerAgentId})).called(1);
  });

  testWidgets('without one, today offers to pick it', (tester) async {
    await pump(tester, null, picked: TestTaskFactory.create(id: 'task-5'));
    final messages = tester.element(find.byType(DayFocusCard)).messages;

    await tester.tap(find.text(messages.dailyOsNextAgendaFocusPick));
    await tester.pump();

    final written =
        verify(() => sync.upsertEntity(captureAny())).captured.single
            as EveningPlanEntity;
    expect(written.data.mustDo?.taskId, 'task-5');
  });

  testWidgets('a pick still saves when a synced one thing replaced its row', (
    tester,
  ) async {
    final picking = Completer<Task?>();
    DayFocus? current;
    await withClock(Clock.fixed(DateTime(2026, 6, 8, 7)), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          SingleChildScrollView(child: DayFocusCard(date: _day)),
          overrides: [
            dayFocusProvider.overrideWith((ref, date) async => current),
            configFlagProvider.overrideWith((ref, name) => Stream.value(false)),
            agentRepositoryProvider.overrideWithValue(repository),
            agentSyncServiceProvider.overrideWithValue(sync),
            updateNotificationsProvider.overrideWithValue(notifications),
            dayBlockTaskPickerProvider.overrideWithValue(
              (context) => picking.future,
            ),
          ],
          mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
        ),
      );
      await tester.pump();
      await tester.pump();
      final messages = tester.element(find.byType(DayFocusCard)).messages;

      await tester.tap(find.text(messages.dailyOsNextAgendaFocusPick));
      await tester.pump();
      // While the picker is open, another device's one thing arrives.
      current = (item: _item, task: _task());
      ProviderScope.containerOf(
        tester.element(find.byType(DayFocusCard)),
      ).invalidate(dayFocusProvider(_day));
      await tester.pump();
      await tester.pump();
      expect(find.text(messages.dailyOsNextAgendaFocusPick), findsNothing);

      picking.complete(TestTaskFactory.create(id: 'task-5'));
      await tester.pump();
    });

    final written =
        verify(() => sync.upsertEntity(captureAny())).captured.single
            as EveningPlanEntity;
    expect(written.data.mustDo?.taskId, 'task-5');
  });

  testWidgets('dismissing the picker sets nothing', (tester) async {
    await pump(tester, null);
    final messages = tester.element(find.byType(DayFocusCard)).messages;

    await tester.tap(find.text(messages.dailyOsNextAgendaFocusPick));
    await tester.pump();

    verifyNever(() => sync.upsertEntity(any()));
  });

  for (final shown in [false, true]) {
    testWidgets('a private one thing shows only while private entries do '
        '(${shown ? 'shown' : 'hidden'})', (tester) async {
      final task = _task();
      final private = task.copyWith(meta: task.meta.copyWith(private: true));
      await pump(tester, (item: _item, task: private), showPrivate: shown);

      expect(
        find.text('Ship the sardine cargo'),
        shown ? findsOneWidget : findsNothing,
      );
      // Hidden, it offers no pick that would replace it either.
      expect(
        find.byKey(const ValueKey('daily_os_agenda_focus_pick')),
        findsNothing,
      );
    });
  }

  testWidgets('a lockdown hides it at once, before any reload', (
    tester,
  ) async {
    await pump(tester, (item: _item, task: _task()));
    expect(find.text('Ship the sardine cargo'), findsOneWidget);

    // The focus value stays as it was; only the scope changes.
    _scope.lock({'cat-elsewhere'});
    await tester.pump();
    expect(find.byKey(const ValueKey('daily_os_agenda_focus')), findsNothing);

    _scope.lock(const {});
    await tester.pump();
    expect(find.text('Ship the sardine cargo'), findsOneWidget);
  });

  testWidgets('a day gone by without one shows nothing', (tester) async {
    await pump(tester, null, now: DateTime(2026, 6, 9, 8));

    expect(find.byKey(const ValueKey('daily_os_agenda_focus')), findsNothing);
  });

  testWidgets('a day gone by still shows the one it had', (tester) async {
    await pump(
      tester,
      (item: _item, task: _task()),
      now: DateTime(2026, 6, 9, 8),
    );

    expect(find.text('Ship the sardine cargo'), findsOneWidget);
  });
}
