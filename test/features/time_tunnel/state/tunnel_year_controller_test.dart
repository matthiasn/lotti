import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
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

const _chosen = AudioHighlight(
  source: AudioHighlightSource.user,
  quote: 'I should go to bed earlier though.',
);

class _MockRepository extends Mock implements TimeTunnelRepository;

void main() {
  late _MockRepository repository;
  late MockLoggingService logging;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(TunnelMark.none);
    registerFallbackValue(_chosen);
  });

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.load(any()),
    ).thenAnswer((_) async => penguinTunnelSources());
    when(() => repository.setMark(any(), any())).thenAnswer((_) async => true);
    logging = MockLoggingService();
    container = ProviderContainer(
      overrides: [
        timeTunnelRepositoryProvider.overrideWithValue(repository),
        loggingServiceProvider.overrideWithValue(logging),
      ],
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

  test('reads a day only once the traveller stays on it', () {
    fakeAsync((async) {
      when(() => repository.loadDay(any())).thenAnswer((_) async => const []);
      final passed = DateTime(2026, 12, 20);
      final stayed = DateTime(2026, 12, 19);
      container.listen(tunnelDayEntriesProvider(passed), (_, _) {}).close();
      container.listen(tunnelDayEntriesProvider(stayed), (_, _) {});
      async.elapse(const Duration(seconds: 1));
      verify(() => repository.loadDay(stayed)).called(1);
      verifyNever(() => repository.loadDay(passed));
    });
  });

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
    expect(await done, isTrue);
    expect(moment('liftoff').mark, TunnelMark.mattered);
    verify(() => repository.setMark('liftoff', TunnelMark.mattered)).called(1);
  });

  test('marks add up across moments', () async {
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    await notifier.setMark('liftoff', TunnelMark.mattered);
    await notifier.setMark('snow', TunnelMark.quiet);
    expect(moment('liftoff').mark, TunnelMark.mattered);
    expect(moment('snow').mark, TunnelMark.quiet);
    await notifier.setMark('liftoff', TunnelMark.none);
    expect(moment('liftoff').mark, TunnelMark.none);
    expect(moment('snow').mark, TunnelMark.quiet);
  });

  test('a mark that could not be saved is taken back', () async {
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    await notifier.setMark('snow', TunnelMark.quiet);

    when(
      () => repository.setMark('liftoff', any()),
    ).thenAnswer((_) async => false);
    expect(await notifier.setMark('liftoff', TunnelMark.mattered), isFalse);
    expect(moment('liftoff').mark, TunnelMark.none);
    // The mark saved earlier is still there.
    expect(moment('snow').mark, TunnelMark.quiet);
  });

  test('a failed save puts back the mark the moment had, not none', () async {
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    await notifier.setMark('liftoff', TunnelMark.quiet);

    when(
      () => repository.setMark('liftoff', TunnelMark.mattered),
    ).thenAnswer((_) async => false);
    await notifier.setMark('liftoff', TunnelMark.mattered);
    expect(moment('liftoff').mark, TunnelMark.quiet);
  });

  test('a save that fails late leaves a newer mark alone', () async {
    // Regression: the failed save restored the whole year from before it
    // started, wiping a mark that was set in the meantime.
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    final first = Completer<bool>();
    when(
      () => repository.setMark('liftoff', TunnelMark.mattered),
    ).thenAnswer((_) => first.future);

    final slow = notifier.setMark('liftoff', TunnelMark.mattered);
    // Meanwhile: the same memory is marked again, and another one too.
    final again = notifier.setMark('liftoff', TunnelMark.quiet);
    final other = notifier.setMark('snow', TunnelMark.mattered);
    expect(moment('liftoff').mark, TunnelMark.quiet);
    expect(moment('snow').mark, TunnelMark.mattered);

    first.complete(false);
    expect(await slow, isFalse);
    expect(await again, isTrue);
    expect(await other, isTrue);
    expect(moment('liftoff').mark, TunnelMark.quiet);
    expect(moment('snow').mark, TunnelMark.mattered);
  });

  test('the same mark set again survives an older save of it that '
      'fails', () async {
    // Regression: the roll-back compared mark values, so a failed first
    // "mattered" took back a later "mattered" that was saved.
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    final answers = [Completer<bool>(), Completer<bool>()];
    var asked = 0;
    when(
      () => repository.setMark('liftoff', TunnelMark.mattered),
    ).thenAnswer((_) => answers[asked++].future);

    final first = notifier.setMark('liftoff', TunnelMark.mattered);
    final cleared = notifier.setMark('liftoff', TunnelMark.none);
    final second = notifier.setMark('liftoff', TunnelMark.mattered);

    answers[0].complete(false);
    expect(await first, isFalse);
    expect(await cleared, isTrue);
    answers[1].complete(true);
    expect(await second, isTrue);
    expect(moment('liftoff').mark, TunnelMark.mattered);
  });

  test('saves reach storage one after another, in the order asked', () async {
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    final first = Completer<bool>();
    final order = <TunnelMark>[];
    when(() => repository.setMark('liftoff', any())).thenAnswer((invocation) {
      final mark = invocation.positionalArguments[1] as TunnelMark;
      order.add(mark);
      return mark == TunnelMark.mattered
          ? first.future
          : Future.syncValue(true);
    });

    final slow = notifier.setMark('liftoff', TunnelMark.mattered);
    final next = notifier.setMark('liftoff', TunnelMark.quiet);
    await pumpEventQueue();
    // The second save waits for the first, so storage cannot end on the
    // older mark.
    expect(order, [TunnelMark.mattered]);

    first.complete(true);
    expect(await slow, isTrue);
    expect(await next, isTrue);
    expect(order, [TunnelMark.mattered, TunnelMark.quiet]);
  });

  test('when the latest save fails, the year shows the last mark that was '
      'stored', () async {
    await load();
    final notifier = container.read(tunnelYearControllerProvider.notifier);
    await notifier.setMark('liftoff', TunnelMark.quiet);
    when(
      () => repository.setMark('liftoff', TunnelMark.mattered),
    ).thenAnswer((_) async => false);
    when(
      () => repository.setMark('liftoff', TunnelMark.none),
    ).thenAnswer((_) async => false);

    // Two failures in a row: not back to the first one's unsaved mark.
    final first = notifier.setMark('liftoff', TunnelMark.mattered);
    final second = notifier.setMark('liftoff', TunnelMark.none);
    expect(await first, isFalse);
    expect(await second, isFalse);
    expect(moment('liftoff').mark, TunnelMark.quiet);
  });

  test(
    'a save that ends after the screen has closed changes nothing',
    () async {
      await load();
      final notifier = container.read(tunnelYearControllerProvider.notifier);
      final saving = Completer<bool>();
      when(
        () => repository.setMark('liftoff', TunnelMark.mattered),
      ).thenAnswer((_) => saving.future);
      final done = notifier.setMark('liftoff', TunnelMark.mattered);

      container.dispose();
      saving.complete(false);
      // Regression: the roll-back wrote to a disposed notifier and threw.
      expect(await done, isFalse);
    },
  );

  test('a new visit waits for the mark the last one is still saving', () async {
    // Regression: each visit had its own queue, so an older save could end
    // after a newer one and storage kept the older mark.
    await load();
    final saving = Completer<bool>();
    when(
      () => repository.setMark('liftoff', TunnelMark.mattered),
    ).thenAnswer((_) => saving.future);
    unawaited(
      container
          .read(tunnelYearControllerProvider.notifier)
          .setMark('liftoff', TunnelMark.mattered),
    );
    await pumpEventQueue();
    clearInteractions(repository);

    // The screen closes and opens again.
    container.invalidate(tunnelYearControllerProvider);
    final again = load();
    await pumpEventQueue();
    verifyNever(() => repository.load(any()));

    saving.complete(true);
    await again;
    verify(() => repository.load(any())).called(1);
  });

  test('a mark whose save throws is taken back and the error logged', () async {
    await load();
    final error = StateError('disk full');
    when(
      () => repository.setMark('liftoff', any()),
    ).thenAnswer((_) async => throw error);

    // Nobody awaits a tap: the error must not escape as an unhandled one.
    final saved = await container
        .read(tunnelYearControllerProvider.notifier)
        .setMark('liftoff', TunnelMark.mattered);

    expect(saved, isFalse);
    expect(moment('liftoff').mark, TunnelMark.none);
    verify(
      () => logging.captureException(
        error,
        domain: 'TIME_TUNNEL',
        subDomain: 'setMark',
        stackTrace: any<dynamic>(named: 'stackTrace', that: isNotNull),
      ),
    ).called(1);
  });

  group('another best moment', () {
    Future<bool> choose(String id) => container
        .read(tunnelYearControllerProvider.notifier)
        .setHighlight(id, _chosen);

    setUp(() {
      when(() => repository.load(any())).thenAnswer(
        (_) async => penguinTunnelSources(checkIns: penguinCheckIns()),
      );
    });

    test('shows once it is saved on the recording', () async {
      await load();
      final before = moment('said-choir').title;
      final saving = Completer<bool>();
      when(
        () => repository.setHighlight('said-choir', _chosen),
      ).thenAnswer((_) => saving.future);

      final done = choose('said-choir');
      expect(moment('said-choir').title, before);
      saving.complete(true);

      expect(await done, isTrue);
      expect(moment('said-choir').title, _chosen.quote);
    });

    test('that is not saved, or throws, leaves the one before', () async {
      await load();
      final before = moment('said-choir').title;
      when(
        () => repository.setHighlight(any(), any()),
      ).thenAnswer((_) async => false);
      expect(await choose('said-choir'), isFalse);

      final error = StateError('disk full');
      when(() => repository.setHighlight(any(), any())).thenThrow(error);
      expect(await choose('said-choir'), isFalse);

      expect(moment('said-choir').title, before);
      verify(
        () => logging.captureException(
          error,
          domain: 'TIME_TUNNEL',
          subDomain: 'setHighlight',
          stackTrace: any<dynamic>(named: 'stackTrace', that: isNotNull),
        ),
      ).called(1);
    });

    test('still being saved is waited for by the next visit', () async {
      await load();
      final saving = Completer<bool>();
      when(
        () => repository.setHighlight('said-choir', _chosen),
      ).thenAnswer((_) => saving.future);
      unawaited(choose('said-choir'));
      await pumpEventQueue();
      clearInteractions(repository);

      container.invalidate(tunnelYearControllerProvider);
      final again = load();
      await pumpEventQueue();
      verifyNever(() => repository.load(any()));
      saving.complete(true);
      await again;
      verify(() => repository.load(any())).called(1);
    });

    test('needs a recording to sit on', () async {
      await load();
      expect(await choose('call-flaps'), isFalse);
      expect(await choose('liftoff'), isFalse);
      verifyNever(() => repository.setHighlight(any(), any()));
    });
  });

  test('a mark set before the year has loaded is ignored', () async {
    final loading = Completer<Never>();
    when(() => repository.load(any())).thenAnswer((_) => loading.future);
    container.listen(tunnelYearControllerProvider, (_, _) {});
    final saved = await container
        .read(tunnelYearControllerProvider.notifier)
        .setMark('liftoff', TunnelMark.mattered);
    expect(saved, isFalse);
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
    when(
      () => agents.getEntitiesByIds(any()),
    ).thenAnswer((_) async => {});
    final cache = MockEntitiesCacheService();
    var showPrivate = false;
    when(() => cache.showPrivateEntries).thenAnswer((_) => showPrivate);

    ProviderContainer wire({required bool withCache}) {
      final wired = ProviderContainer(
        overrides: [
          journalDbProvider.overrideWithValue(db),
          agentRepositoryProvider.overrideWithValue(agents),
          persistenceLogicProvider.overrideWithValue(MockPersistenceLogic()),
          if (withCache) entitiesCacheServiceProvider.overrideWithValue(cache),
        ],
      );
      addTearDown(wired.dispose);
      return wired;
    }

    Future<Iterable<String>> eventIds(TimeTunnelRepository repository) async {
      final sources = await repository.load(DateTime(2026, 12, 21));
      return sources.events.map((e) => e.id);
    }

    // One repository throughout: the switch is read on every load, not once
    // when the provider is built.
    final wired = wire(withCache: true).read(timeTunnelRepositoryProvider);
    expect(await eventIds(wired), ['shared']);
    showPrivate = true;
    expect(await eventIds(wired), unorderedEquals(['shared', 'secret']));
    showPrivate = false;
    expect(await eventIds(wired), ['shared']);

    // Before the cache is up, private entries stay out.
    showPrivate = true;
    expect(
      await eventIds(wire(withCache: false).read(timeTunnelRepositoryProvider)),
      ['shared'],
    );
  });
}
