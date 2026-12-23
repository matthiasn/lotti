import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/service/tunnel_month_banners.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_providers.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

class _MockRepository extends Mock implements TimeTunnelRepository;

class _Language extends ManualLanguageController {
  new(this._chosen);

  final ManualLanguage? _chosen;

  @override
  FutureOr<ManualLanguage?> build() => _chosen;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    registerAllFallbackValues();
    await initializeDateFormatting();
  });

  late Map<String, AgentDomainEntity> rows;
  late MockAgentSyncService sync;
  late bool holds;
  late StreamController<bool> private;

  /// The source over the real banners, with [now] on the clock.
  void on(
    DateTime now,
    void Function(
      FakeAsync async,
      ProviderContainer container,
      List<NudgeBannerEntry> Function() entries,
    )
    body, {
    bool isOn = true,
    bool holdsAtFirst = true,
    ManualLanguage? language,
    Duration reading = Duration.zero,
  }) => fakeAsync((async) {
    rows = {};
    holds = holdsAtFirst;
    private = StreamController<bool>()..add(true);
    final agents = MockAgentRepository();
    when(() => agents.getEntity(any())).thenAnswer(
      (it) async => rows[it.positionalArguments.single],
    );
    sync = MockAgentSyncService();
    when(() => sync.upsertEntity(any())).thenAnswer((it) async {
      final entity = it.positionalArguments.single as AgentDomainEntity;
      rows[entity.id] = entity;
    });
    final tunnel = _MockRepository();
    when(() => tunnel.holdsMemories(any(), any())).thenAnswer((_) async {
      if (reading > Duration.zero) await Future<void>.delayed(reading);
      return holds;
    });
    final updates = StreamController<Set<String>>.broadcast();
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    when(
      () => notifications.localUpdateStream,
    ).thenAnswer((_) => updates.stream);
    when(() => notifications.notifyUiOnly(any())).thenAnswer(
      (it) => updates.add(it.positionalArguments.single as Set<String>),
    );
    final container = ProviderContainer(
      overrides: [
        agentRepositoryProvider.overrideWithValue(agents),
        agentSyncServiceProvider.overrideWithValue(sync),
        timeTunnelRepositoryProvider.overrideWithValue(tunnel),
        updateNotificationsProvider.overrideWithValue(notifications),
        manualLanguageControllerProvider.overrideWith(
          () => _Language(language),
        ),
        configFlagProvider(
          enableTimeTunnelFlag,
        ).overrideWith((ref) => Stream.value(isOn)),
        configFlagProvider(privateFlag).overrideWith((ref) => private.stream),
      ],
    )..listen(activeTunnelMonthNudgesProvider, (_, _) {});
    async.elapse(reading);
    body(
      async,
      container,
      () => container.read(activeTunnelMonthNudgesProvider).requireValue,
    );
    container.dispose();
    updates.close();
    private.close();
    async.elapse(Duration.zero);
  }, initialTime: now);

  test('says that the month is ready, and leads to its end', () {
    on(DateTime(2026, 12, 1, 8), (async, container, entries) {
      final entry = entries().single;
      expect(entry.kind, NudgeBannerKind.month);
      expect(entry.subjectTitle, 'November');
      expect(entry.nudge.brief.headline, 'Your November is ready.');
      expect(entry.nudge.brief.cta, 'Look back');
      expect(entry.tapRoute, '/tunnel?month=2026-11');
    });
  });

  test('speaks the language chosen for the app, not that of the device', () {
    on(DateTime(2026, 12), language: ManualLanguage.czech, (
      async,
      container,
      entries,
    ) {
      final entry = entries().single;
      expect(entry.subjectTitle, 'listopad');
      expect(
        entry.nudge.brief.headline,
        'Tvůj měsíc listopad je připravený.',
      );
      expect(entry.nudge.brief.cta, 'Ohlédnout se');
    });
  });

  test('goes quiet on time, however long the reading took', () {
    const reading = Duration(minutes: 1);
    on(DateTime(2026, 12), reading: reading, (async, container, entries) {
      expect(entries(), hasLength(1));
      async.elapse(
        DateTime(2026, 12, 8).difference(clock.now()) +
            const Duration(seconds: 1),
      );
      expect(entries(), isEmpty);
    });
  });

  test('is silent while the tunnel is off', () {
    on(DateTime(2026, 12), isOn: false, (async, container, entries) {
      expect(entries(), isEmpty);
      expect(rows, isEmpty);
    });
  });

  test('goes once the month was opened', () {
    on(DateTime(2026, 12), (async, container, entries) {
      expect(entries(), hasLength(1));
      container
          .read(tunnelMonthBannersProvider)
          .opened(DateTime(2026, 11))
          .ignore();
      async.elapse(Duration.zero);
      expect(entries(), isEmpty);
    });
  });

  test('goes quiet after a week, and speaks again when the next month is '
      'over', () {
    on(DateTime(2026, 12), (async, container, entries) {
      async.elapse(const Duration(days: 6, hours: 23));
      expect(entries(), hasLength(1));
      async.elapse(const Duration(hours: 2));
      expect(entries(), isEmpty);
      async.elapse(const Duration(days: 24));
      expect(clock.now().isAfter(DateTime(2027)), isTrue);
      expect(entries().single.subjectTitle, 'December');
      expect(
        rows.keys,
        {'time_tunnel_month:2026-11', 'time_tunnel_month:2026-12'},
      );
    });
  });

  test('looks again when the app is resumed', () {
    on(DateTime(2026, 12), (async, container, entries) {
      final id = tunnelMonthNudgeId(DateTime(2026, 11));
      rows[id] = (rows[id]! as GoalNudgeEntity).copyWith(
        status: NudgeStatus.dismissed,
      );
      expect(entries(), hasLength(1));
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(
        TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged,
      );
      async.elapse(Duration.zero);
      expect(entries(), isEmpty);
    });
  });

  test('looks again when a memory arrives from another device', () {
    on(DateTime(2026, 12), holdsAtFirst: false, (async, container, entries) {
      expect(entries(), isEmpty);
      holds = true;
      final notifications = container.read(updateNotificationsProvider)
        ..notifyUiOnly({'some-task', taskNotification});
      async.elapse(Duration.zero);
      expect(entries(), isEmpty);
      notifications.notifyUiOnly({'feast', eventNotification});
      async.elapse(Duration.zero);
      expect(entries().single.subjectTitle, 'November');
    });
  });

  test('looks again when private entries are hidden', () {
    on(DateTime(2026, 12), (async, container, entries) {
      holds = false;
      private.add(false);
      async.elapse(Duration.zero);
      expect(entries(), isEmpty);
    });
  });

  test('looks again when a snooze is over, and on the day after "not '
      'today"', () {
    final id = tunnelMonthNudgeId(DateTime(2026, 11));
    for (final (quieted, until) in [
      (
        (GoalNudgeEntity it) =>
            it.copyWith(snoozedUntil: DateTime(2026, 12, 1, 11).toUtc()),
        DateTime(2026, 12, 1, 11),
      ),
      (
        (GoalNudgeEntity it) =>
            it.copyWith(dismissedForDayAt: DateTime(2026, 12, 1, 8).toUtc()),
        DateTime(2026, 12, 2),
      ),
    ]) {
      on(DateTime(2026, 12, 1, 8), (async, container, entries) {
        rows[id] = quieted(rows[id]! as GoalNudgeEntity);
        container.read(updateNotificationsProvider).notifyUiOnly({
          tunnelMonthAgentId,
        });
        async.elapse(Duration.zero);
        var reads = 0;
        container.listen(activeTunnelMonthNudgesProvider, (_, next) {
          if (!next.isLoading) reads++;
        });
        async.elapse(
          until.difference(clock.now()) - const Duration(seconds: 1),
        );
        expect(reads, 0);
        async.elapse(const Duration(seconds: 2));
        expect(reads, 1);
      });
    }
  });

  test('a banner from another device shows as it is', () {
    on(DateTime(2026, 12), (async, container, entries) {
      final id = tunnelMonthNudgeId(DateTime(2026, 11));
      rows[id] = (rows[id]! as GoalNudgeEntity).copyWith(
        status: NudgeStatus.dismissed,
      );
      container.read(updateNotificationsProvider).notifyUiOnly({
        tunnelMonthAgentId,
      });
      async.elapse(Duration.zero);
      expect(entries(), isEmpty);
      verify(() => sync.upsertEntity(any())).called(1);
    });
  });
}
