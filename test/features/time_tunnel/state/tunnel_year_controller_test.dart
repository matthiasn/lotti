import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../test_utils.dart';

class _MockRepository extends Mock implements TimeTunnelRepository;

void main() {
  late _MockRepository repository;
  late ProviderContainer container;

  setUpAll(() => registerFallbackValue(TunnelMark.none));

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.load(any()),
    ).thenAnswer((_) async => penguinTunnelSources());
    when(() => repository.setMark(any(), any())).thenAnswer((_) async => true);
    container = ProviderContainer(
      overrides: [timeTunnelRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  /// Starts the load and keeps the auto-dispose controller alive.
  Future<TunnelYear> load() {
    container.listen(tunnelYearControllerProvider, (_, _) {});
    return container.read(tunnelYearControllerProvider.future);
  }

  TunnelMoment moment(String id) => container
      .read(tunnelYearControllerProvider)
      .value!
      .moments
      .singleWhere((m) => m.id == id);

  test('loads the year that ends today', () async {
    final today = DateTime(2026, 12, 21, 15);
    final year = await withClock(Clock.fixed(today), load);
    verify(() => repository.load(today)).called(1);
    expect(year.now, penguinTunnelNow);
    expect(year.weeks, hasLength(52));
    expect(year.moments, isNotEmpty);
  });

  test('a mark shows at once and is then saved', () async {
    await load();
    final saving = Completer<bool>();
    when(
      () => repository.setMark('liftoff', TunnelMark.mattered),
    ).thenAnswer((_) => saving.future);
    final week = container
        .read(tunnelYearControllerProvider)
        .value!
        .weeksBack(DateTime(2026, 5, 13))
        .floor();
    final before = container
        .read(tunnelYearControllerProvider)
        .value!
        .weeks[week]
        .weight;

    final done = container
        .read(tunnelYearControllerProvider.notifier)
        .setMark('liftoff', TunnelMark.mattered);

    // Before the save has finished, the week is already deeper.
    expect(moment('liftoff').mark, TunnelMark.mattered);
    final year = container.read(tunnelYearControllerProvider).value!;
    expect(year.weeks[week].weight, greaterThan(before));
    expect(year.weeks[week].unmarkedWeight, before);

    saving.complete(true);
    await done;
    expect(moment('liftoff').mark, TunnelMark.mattered);
    verify(() => repository.setMark('liftoff', TunnelMark.mattered)).called(1);
  });

  test('marks add up across moments', () async {
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    await notifier.setMark('liftoff', TunnelMark.mattered);
    await notifier.setMark('snow', TunnelMark.shrink);
    expect(moment('liftoff').mark, TunnelMark.mattered);
    expect(moment('snow').mark, TunnelMark.shrink);
    await notifier.setMark('liftoff', TunnelMark.none);
    expect(moment('liftoff').mark, TunnelMark.none);
    expect(moment('snow').mark, TunnelMark.shrink);
  });

  test('a mark that could not be saved is taken back', () async {
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    await notifier.setMark('snow', TunnelMark.shrink);

    when(
      () => repository.setMark('liftoff', any()),
    ).thenAnswer((_) async => false);
    await notifier.setMark('liftoff', TunnelMark.mattered);
    expect(moment('liftoff').mark, TunnelMark.none);
    // The mark saved earlier is still there.
    expect(moment('snow').mark, TunnelMark.shrink);
  });

  test(
    'a mark whose save throws is taken back and the error passed on',
    () async {
      await load();
      when(
        () => repository.setMark('liftoff', any()),
      ).thenThrow(StateError('disk full'));
      await expectLater(
        container
            .read(tunnelYearControllerProvider.notifier)
            .setMark('liftoff', TunnelMark.mattered),
        throwsStateError,
      );
      expect(moment('liftoff').mark, TunnelMark.none);
    },
  );

  test('a mark set before the year has loaded is ignored', () async {
    final loading = Completer<Never>();
    when(() => repository.load(any())).thenAnswer((_) => loading.future);
    container.listen(tunnelYearControllerProvider, (_, _) {});
    await container
        .read(tunnelYearControllerProvider.notifier)
        .setMark('liftoff', TunnelMark.mattered);
    verifyNever(() => repository.setMark(any(), any()));
    expect(container.read(tunnelYearControllerProvider).isLoading, isTrue);
  });

  test('a failed load is an error, not an empty year', () async {
    when(() => repository.load(any())).thenThrow(StateError('no database'));
    await expectLater(load(), throwsStateError);
    expect(container.read(tunnelYearControllerProvider).hasError, isTrue);
    expect(container.read(tunnelYearControllerProvider).value, isNull);
  });

  test('the repository reads the device database and follows the private '
      'switch', () async {
    final db = JournalDb(inMemoryDatabase: true);
    addTearDown(db.close);
    JournalEntity event(String id, {required bool private}) =>
        JournalEntity.event(
          meta: Metadata(
            id: id,
            createdAt: DateTime(2026, 7),
            updatedAt: DateTime(2026, 7),
            dateFrom: DateTime(2026, 7),
            dateTo: DateTime(2026, 7),
            private: private,
          ),
          data: EventData(
            title: id,
            stars: 0,
            status: EventStatus.completed,
          ),
        );
    await db.updateJournalEntity(event('shared', private: false));
    await db.updateJournalEntity(event('secret', private: true));

    final agents = MockAgentRepository();
    when(
      () => agents.getLinksToMultiple(any(), type: any(named: 'type')),
    ).thenAnswer((_) async => {});
    when(
      () => agents.getLatestReportsByAgentIds(any(), any()),
    ).thenAnswer((_) async => {});
    final cache = MockEntitiesCacheService();
    var showPrivate = false;
    when(() => cache.showPrivateEntries).thenAnswer((_) => showPrivate);

    Future<Iterable<String>> eventIds({required bool withCache}) async {
      final wired = ProviderContainer(
        overrides: [
          journalDbProvider.overrideWithValue(db),
          agentRepositoryProvider.overrideWithValue(agents),
          persistenceLogicProvider.overrideWithValue(MockPersistenceLogic()),
          if (withCache) entitiesCacheServiceProvider.overrideWithValue(cache),
        ],
      );
      addTearDown(wired.dispose);
      final sources = await wired
          .read(timeTunnelRepositoryProvider)
          .load(DateTime(2026, 12, 21));
      return sources.events.map((e) => e.id);
    }

    expect(await eventIds(withCache: true), ['shared']);
    // The switch is read on every load, not once when the provider is built.
    showPrivate = true;
    expect(
      await eventIds(withCache: true),
      unorderedEquals(['shared', 'secret']),
    );
    // Before the cache is up, private entries stay out.
    expect(await eventIds(withCache: false), ['shared']);
  });
}
