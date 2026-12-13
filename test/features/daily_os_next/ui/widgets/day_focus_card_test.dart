import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_task_picker.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_focus_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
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
  }) async {
    await withClock(Clock.fixed(now ?? DateTime(2026, 6, 8, 7)), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          SingleChildScrollView(child: DayFocusCard(date: _day)),
          overrides: [
            dayFocusProvider.overrideWith((ref, date) async => focus),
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
    });
  }

  testWidgets('shows the one thing and opens its task', (tester) async {
    String? opened;
    beamToNamedOverride = (path) => opened = path;
    await pump(tester, (item: _item, task: _task(), hidden: false));
    final messages = tester.element(find.byType(DayFocusCard)).messages;

    expect(find.text(messages.dailyOsNextAgendaFocus), findsOneWidget);
    expect(find.text('Ship the sardine cargo'), findsOneWidget);
    expect(find.byType(DayCategoryDot), findsOneWidget);
    expect(find.text(messages.dailyOsNextAgendaFocusDone), findsNothing);

    await tester.tap(find.text('Ship the sardine cargo'));
    expect(opened, '/tasks/task-1');
  });

  testWidgets('a done one thing wears the check and says so', (tester) async {
    await pump(tester, (item: _item, task: _task(done: true), hidden: false));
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
    await pump(tester, (item: item, task: null, hidden: false));

    await tester.tap(find.text('Feed the penguins'));
    expect(opened, isNull);
  });

  testWidgets('the close button clears it', (tester) async {
    await pump(tester, (item: _item, task: _task(), hidden: false));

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

  testWidgets('dismissing the picker sets nothing', (tester) async {
    await pump(tester, null);
    final messages = tester.element(find.byType(DayFocusCard)).messages;

    await tester.tap(find.text(messages.dailyOsNextAgendaFocusPick));
    await tester.pump();

    verifyNever(() => sync.upsertEntity(any()));
  });

  testWidgets('a hidden one thing shows nothing and offers no pick', (
    tester,
  ) async {
    await pump(tester, (item: _item, task: _task(), hidden: true));

    expect(find.byKey(const ValueKey('daily_os_agenda_focus')), findsNothing);
    expect(find.text('Ship the sardine cargo'), findsNothing);
  });

  testWidgets('a day gone by without one shows nothing', (tester) async {
    await pump(tester, null, now: DateTime(2026, 6, 9, 8));

    expect(find.byKey(const ValueKey('daily_os_agenda_focus')), findsNothing);
  });

  testWidgets('a day gone by still shows the one it had', (tester) async {
    await pump(
      tester,
      (item: _item, task: _task(), hidden: false),
      now: DateTime(2026, 6, 9, 8),
    );

    expect(find.text('Ship the sardine cargo'), findsOneWidget);
  });
}
