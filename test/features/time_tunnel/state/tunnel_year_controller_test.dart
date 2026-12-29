import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_goal_reader.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_goal_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_posts_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/l10n/app_localizations_de.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/social_post_fixtures.dart';
import '../../../mocks/mocks.dart';
import '../test_utils.dart';

const _chosen = AudioHighlight(
  source: AudioHighlightSource.user,
  quote: 'I should go to bed earlier though.',
);

final _steps = {DateTime.utc(2026, 12, 20): 8000};
final _runs = {DateTime.utc(2026, 12, 20): 1};

class _MockRepository extends Mock implements TimeTunnelRepository;

class _MockGoals extends Mock implements TunnelGoalReader;

void main() {
  late _MockRepository repository;
  late MockLoggingService logging;
  late _MockGoals goals;
  late MockSettingsDb settings;
  late StreamController<Set<String>> changes;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(TunnelMark.none);
    registerFallbackValue(TunnelPosts.all);
    registerFallbackValue(_chosen);
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.load(any()),
    ).thenAnswer((_) async => penguinTunnelSources());
    when(
      () => repository.life(any(), posts: any(named: 'posts')),
    ).thenAnswer((_) async => const (first: null, years: <int>[]));
    when(() => repository.setMark(any(), any())).thenAnswer((_) async => true);
    logging = MockLoggingService();
    goals = _MockGoals();
    when(
      () => goals.read(any(), any()),
    ).thenAnswer((_) async => (goal: const TunnelGoal(), byDay: _steps));
    settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    changes = StreamController.broadcast();
    addTearDown(changes.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => changes.stream);
    container = ProviderContainer(
      overrides: [
        updateNotificationsProvider.overrideWithValue(notifications),
        timeTunnelRepositoryProvider.overrideWithValue(repository),
        loggingServiceProvider.overrideWithValue(logging),
        tunnelGoalReaderProvider.overrideWithValue(goals),
        settingsDbProvider.overrideWithValue(settings),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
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

  group('reads the years around a day again', () {
    TunnelSources without(String id) {
      final it = penguinTunnelSources();
      return TunnelSources(
        now: it.now,
        categories: it.categories,
        projects: it.projects,
        events: [
          for (final event in it.events)
            if (event.id != id) event,
        ],
        daySeconds: it.daySeconds,
        marks: it.marks,
      );
    }

    bool shows(String id) => container
        .read(tunnelYearControllerProvider)
        .value!
        .moments
        .any((it) => it.id == id);

    Future<void> readAgain(DateTime at) =>
        container.read(tunnelYearControllerProvider.notifier).readAgain(at);

    test('and shows what changed there', () async {
      await load();
      expect(shows('feast'), isTrue);
      when(
        () => repository.load(any()),
      ).thenAnswer((_) async => without('feast'));
      await readAgain(DateTime(2026, 9, 19));
      expect(shows('feast'), isFalse);
      expect(shows('market'), isTrue);
    });

    test('but none that is not loaded', () async {
      await load();
      clearInteractions(repository);
      await readAgain(DateTime(2019, 9, 19));
      verifyNever(() => repository.load(any()));
    });

    test('and keeps what is there when that fails', () async {
      await load();
      when(() => repository.load(any())).thenThrow(StateError('locked'));
      await readAgain(DateTime(2026, 9, 19));
      expect(shows('feast'), isTrue);
      verify(
        () => logging.captureException(
          any<Object>(),
          domain: any(named: 'domain'),
          subDomain: any(named: 'subDomain', that: contains('readAgain')),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test('once more when a mark was made meanwhile', () async {
      await load();
      clearInteractions(repository);
      final read = Completer<TunnelSources>();
      when(() => repository.load(any())).thenAnswer((_) => read.future);
      final again = readAgain(DateTime(2026, 9, 19));
      await pumpEventQueue();
      final marked = container
          .read(tunnelYearControllerProvider.notifier)
          .setMark('feast', TunnelMark.mattered);
      read.complete(penguinTunnelSources());
      await marked;
      await again;
      verify(() => repository.load(any())).called(2);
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

  group('a cover that is not on the device yet', () {
    late File file;

    setUp(() {
      final folder = Directory.systemTemp.createTempSync('tunnel_cover_');
      addTearDown(() => folder.deleteSync(recursive: true));
      file = File('${folder.path}/liftoff.webp');
    });

    TunnelSources waiting() => TunnelSources(
      now: penguinTunnelNow,
      events: [
        TunnelEventSource(
          id: 'liftoff',
          at: penguinTunnelNow.subtract(const Duration(days: 9)),
          title: 'Lift-off',
          summary: 'Up we go.',
          mediaCount: 2,
          stars: 4,
          awaitedPhoto: (id: 'photo', path: file.path),
        ),
      ],
    );

    test('shows once its file arrives, and all else stays', () async {
      when(() => repository.load(any())).thenAnswer((_) async => waiting());
      await load();
      final before = moment('liftoff');
      expect(before.photoPath, isNull);
      final states = <AsyncValue<TunnelYear>>[];
      container.listen(
        tunnelYearControllerProvider,
        (_, next) => states.add(next),
      );

      // Told of it before the file is there, or of another one.
      changes.add({'photo'});
      await pumpEventQueue();
      file.writeAsBytesSync([1]);
      changes.add({'elsewhere'});
      await pumpEventQueue();
      expect(states, isEmpty);

      changes.add({'photo'});
      await pumpEventQueue();
      expect(states.single.isLoading, isFalse);
      final after = moment('liftoff');
      expect(after.photoPath, file.path);
      expect(after.title, before.title);
      expect(after.at, before.at);

      // It is there now: nothing is left to wait for.
      changes.add({'photo'});
      await pumpEventQueue();
      expect(states, hasLength(1));
      verify(() => repository.load(any())).called(1);
    });

    test('shows when it arrives while the year is being read', () async {
      when(() => repository.load(any())).thenAnswer((_) async {
        final read = waiting();
        file.writeAsBytesSync([1]);
        return read;
      });
      await load();
      expect(moment('liftoff').photoPath, file.path);
    });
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
    await db.updateJournalEntity(
      socialPostEntry(
        id: 'joined',
        at: DateTime(2026, 5, 13),
        text: null,
        data: const SocialPostData(
          platform: SocialPlatform.facebook,
          kind: SocialPostKind.joined,
        ),
      ),
    );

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
          manualLanguageControllerProvider.overrideWithBuild(
            (_, _) => ManualLanguage.german,
          ),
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
    // What has no words is named in the language chosen for the app.
    expect(
      (await wired.load(DateTime(2026, 12, 21))).checkIns.single.checkIn.words,
      AppLocalizationsDe().socialPostJoined('Facebook'),
    );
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

  group('the light', () {
    TunnelYear year() => container.read(tunnelYearControllerProvider).value!;
    Future<void> pick(String? id) =>
        container.read(tunnelGoalProvider.notifier).pick(id);

    setUp(
      () => when(() => goals.read('run', any())).thenAnswer(
        (_) async => (
          goal: const TunnelGoal(id: 'run', title: 'Run on the ice'),
          byDay: _runs,
        ),
      ),
    );

    test('changes in place with the goal that is picked', () async {
      await load();
      expect(year().goal.id, isNull);
      expect(year().weeks[0].goalValue, 8000);
      await container
          .read(tunnelYearControllerProvider.notifier)
          .setMark('liftoff', TunnelMark.mattered);

      await pick('run');
      await pumpEventQueue();
      expect(year().goal.title, 'Run on the ice');
      expect(year().weeks[0].goalValue, 1);
      // The rest of the year is not read again, and marks stay.
      verify(() => repository.load(any())).called(1);
      expect(moment('liftoff').mark, TunnelMark.mattered);
    });

    test('is the goal picked while the year was still being read', () async {
      final steps = Completer<TunnelGoalSource>();
      when(
        () => goals.read(any(that: isNull), any()),
      ).thenAnswer((_) => steps.future);
      final loaded = load();
      await pumpEventQueue();
      await pick('run');
      await pumpEventQueue();
      steps.complete((goal: const TunnelGoal(), byDay: _steps));
      await loaded;
      await pumpEventQueue();
      expect(year().goal.id, 'run');
      expect(year().weeks[0].goalValue, 1);
    });

    test('is the goal picked while only the first entry was awaited', () async {
      final life = Completer<TunnelLife>();
      when(() => repository.life(any(), posts: any(named: 'posts')))
          .thenAnswer((_) => life.future);
      final loaded = load();
      await pumpEventQueue();
      await pick('run');
      await pumpEventQueue();
      // How far the tunnel goes is not known yet, so none is shown.
      expect(container.read(tunnelYearControllerProvider).hasValue, isFalse);
      life.complete((first: null, years: const <int>[]));
      await loaded;
      await pumpEventQueue();
      expect(year().goal.id, 'run');
      expect(year().weeks[0].goalValue, 1);
    });

    test('is the goal picked last, whichever is read first', () async {
      await load();
      final slow = Completer<TunnelGoalSource>();
      when(() => goals.read('slow', any())).thenAnswer((_) => slow.future);
      await pick('slow');
      await pick('run');
      await pumpEventQueue();
      slow.complete((goal: const TunnelGoal(id: 'slow'), byDay: _steps));
      await pumpEventQueue();
      expect(year().goal.id, 'run');
    });

    test('is read again when the same goal is picked again', () async {
      await load();
      when(() => goals.read('gone', any()))
          .thenAnswer((_) async => throw StateError('busy'));
      await pick('gone');
      await pumpEventQueue();
      expect(year().goal.id, isNull);
      when(() => goals.read('gone', any())).thenAnswer(
        (_) async => (goal: const TunnelGoal(id: 'gone'), byDay: _runs),
      );
      await pick('gone');
      await pumpEventQueue();
      expect(year().goal.id, 'gone');
    });

    test('keeps the newer of two reads of the same goal', () async {
      await load();
      final reads = [
        for (var i = 0; i < 2; i++) Completer<TunnelGoalSource>(),
      ];
      var next = 0;
      when(
        () => goals.read('swim', any()),
      ).thenAnswer((_) => reads[next++].future);
      await pick('swim');
      await pick('swim');
      const swim = TunnelGoal(id: 'swim');
      reads[1].complete((goal: swim, byDay: _runs));
      await pumpEventQueue();
      reads[0].complete((goal: swim, byDay: _steps));
      await pumpEventQueue();
      expect(year().goal.id, 'swim');
      expect(year().weeks[0].goalValue, 1);
    });

    test('leaves the year open when it cannot be read at first', () async {
      when(() => repository.load(any())).thenAnswer(
        (_) async =>
            penguinTunnelSources().withGoal(const TunnelGoal(), const {}),
      );
      when(
        () => goals.read(any(that: isNull), any()),
      ).thenAnswer((_) async => throw StateError('no database'));
      expect((await load()).moments, isNotEmpty);
      expect(year().weeks.map((w) => w.goalValue), everyElement(isNull));
      await pick('run');
      await pumpEventQueue();
      expect(year().weeks[0].goalValue, 1);
    });

    test('stays as it was when the goal cannot be read, which is '
        'logged', () async {
      await load();
      final error = StateError('no database');
      when(() => goals.read('gone', any()))
          .thenAnswer((_) async => throw error);
      await pick('gone');
      await pumpEventQueue();
      expect(year().goal.id, isNull);
      verify(
        () => logging.captureException(
          error,
          domain: 'TIME_TUNNEL',
          subDomain: 'lightBy',
          stackTrace: any<dynamic>(named: 'stackTrace', that: isNotNull),
        ),
      ).called(1);
    });
  });

  test('narrows and widens without reading again, and keeps marks', () async {
    await load();
    final controller = container.read(tunnelYearControllerProvider.notifier);
    Set<String> ids() => {
      for (final it
          in container.read(tunnelYearControllerProvider).value!.moments)
        it.id,
    };
    final all = ids();
    controller.narrow(const TunnelFilter(TunnelFilterKind.person, 'krill'));
    expect(ids().length, lessThan(all.length));
    await controller.setMark('snow', TunnelMark.quiet);
    expect(ids(), isNot(contains('snow')));

    // All of one week comes back beside it, and goes again.
    final snow = container
        .read(tunnelYearControllerProvider)
        .value!
        .weeksBack(
          penguinTunnelSources().events
              .singleWhere(
                (it) => it.id == 'snow',
              )
              .at,
        )
        .floor();
    const krill = TunnelFilter(TunnelFilterKind.person, 'krill');
    controller.narrow(krill, alsoWeek: snow);
    expect(ids(), contains('snow'));
    controller.narrow(krill);
    expect(ids(), isNot(contains('snow')));

    controller.narrow(null);
    expect(ids(), all);
    expect(moment('snow').mark, TunnelMark.quiet);
    verify(() => repository.load(any())).called(1);
  });

  test('knows where one can go, whatever it is narrowed to', () async {
    final controller = container.read(tunnelYearControllerProvider.notifier);
    expect(controller.places, isEmpty);
    when(() => repository.load(any())).thenAnswer(
      (_) async => penguinTunnelSources(checkIns: penguinCheckIns()),
    );
    await load();
    List<(String, int)> places() => [
      for (final (:about, :count) in controller.places) (about.name, count),
    ];
    final all = places();
    final counts = [for (final (_, count) in all) count];
    expect(counts, [...counts]..sort((a, b) => b.compareTo(a)));
    expect(all.map((it) => it.$1).toSet(), hasLength(all.length));
    expect(
      controller.places.map((it) => it.about.filter.kind).toSet(),
      {
        TunnelFilterKind.person,
        TunnelFilterKind.project,
        TunnelFilterKind.category,
      },
    );

    controller.narrow(const TunnelFilter(TunnelFilterKind.person, 'krill'));
    expect(places(), all);
    // As many as there are to fly through then, what was said included,
    // besides the person.
    final krill = container.read(tunnelYearControllerProvider).value!.moments;
    expect(
      all.firstWhere((it) => it.$1 == 'Captain Krill').$2,
      krill.where((it) => !it.isPerson).length,
    );
    controller.narrow(null);
    // What is quiet counts only while it is shown.
    await controller.setMark('feast', TunnelMark.quiet);
    expect(places().map((it) => it.$2).sum, lessThan(counts.sum));
    controller.showQuiet(value: true);
    expect(places().map((it) => it.$2).sum, counts.sum);
  });

  test('knows the name of what it is narrowed to', () async {
    final controller = container.read(tunnelYearControllerProvider.notifier);
    String? name(TunnelFilterKind kind, String id) =>
        controller.nameOf(TunnelFilter(kind, id));
    expect(name(TunnelFilterKind.person, 'krill'), isNull);
    await load();
    expect(name(TunnelFilterKind.person, 'krill'), 'Captain Krill');
    expect(name(TunnelFilterKind.project, 'waddle'), 'Project Waddle');
    expect(name(TunnelFilterKind.category, 'colony'), 'Colony');
    expect(name(TunnelFilterKind.category, 'waddle'), isNull);
    expect(name(TunnelFilterKind.event, 'liftoff'), isNotEmpty);
    expect(name(TunnelFilterKind.event, 'waddle'), isNull);
  });

  group('what is around an event', () {
    const liftoff = TunnelFilter(TunnelFilterKind.event, 'liftoff');
    Set<String> ids() => {
      for (final moment
          in container.read(tunnelYearControllerProvider).value!.moments)
        moment.id,
    };
    TunnelYearController controller() =>
        container.read(tunnelYearControllerProvider.notifier);

    test('is read once it is asked for, and leaves with it', () async {
      final reading = Completer<TunnelAround?>();
      when(
        () => repository.loadAround('liftoff'),
      ).thenAnswer((_) => reading.future);
      await load();
      final all = ids();
      controller().narrow(liftoff);
      // The event is there before what is told of it.
      expect(ids(), {'liftoff'});
      reading.complete(penguinAround());
      await pumpEventQueue();
      expect(ids(), {'liftoff', 'plan', 'report', 'memo'});
      expect(controller().nameOf(liftoff), 'Liftoff');
      expect(moment('report').at, DateTime(2026, 5, 14, 21));

      controller().narrow(null);
      expect(ids(), all);
      controller().narrow(liftoff);
      expect(ids(), contains('report'));
      verify(() => repository.loadAround('liftoff')).called(1);
    });

    test('that comes when something else is asked for already stays '
        'away', () async {
      final reading = Completer<TunnelAround?>();
      when(
        () => repository.loadAround('liftoff'),
      ).thenAnswer((_) => reading.future);
      await load();
      controller()
        ..narrow(liftoff)
        ..narrow(const TunnelFilter(TunnelFilterKind.person, 'krill'));
      final before = ids();
      reading.complete(penguinAround());
      await pumpEventQueue();
      expect(ids(), before);
    });

    test('asked for twice shows the last answer, not the older one that came '
        'later', () async {
      final readings = [Completer<TunnelAround?>(), Completer<TunnelAround?>()];
      var asked = 0;
      when(
        () => repository.loadAround('liftoff'),
      ).thenAnswer((_) => readings[asked++].future);
      when(
        () => repository.setHighlight('memo', _chosen),
      ).thenAnswer((_) async => true);
      await load();
      controller()
        ..narrow(liftoff)
        ..narrow(null)
        ..narrow(liftoff);
      readings[1].complete(penguinAround());
      await pumpEventQueue();
      await controller().setHighlight('memo', _chosen);
      readings[0].complete(penguinAround());
      await pumpEventQueue();

      expect(moment('memo').title, _chosen.quote);
    });

    test('is read again when some of it changes, and stays until '
        'then', () async {
      final again = Completer<TunnelAround?>();
      final readings = [
        Future.syncValue(penguinAround()),
        again.future,
        Future.syncValue(penguinAround()),
      ];
      var asked = 0;
      when(
        () => repository.loadAround('liftoff'),
      ).thenAnswer((_) => readings[asked++]);
      await load();
      controller().narrow(liftoff);
      await pumpEventQueue();

      changes.add({'elsewhere'});
      await pumpEventQueue();
      expect(asked, 1);

      changes.add({'report'});
      await pumpEventQueue();
      expect(asked, 2);
      expect(ids(), {'liftoff', 'plan', 'report', 'memo'});
      final around = penguinAround();
      again.complete((
        eventId: around.eventId,
        title: around.title,
        sources: around.sources.where((it) => it.id != 'memo').toList(),
      ));
      await pumpEventQueue();
      expect(ids(), {'liftoff', 'plan', 'report'});

      // Something else is shown: it is read when it is asked for again.
      controller().narrow(null);
      changes.add({'liftoff'});
      await pumpEventQueue();
      expect(asked, 2);
      controller().narrow(liftoff);
      await pumpEventQueue();
      expect(asked, 3);
    });

    test('is reached also where it is older than all that counts for the '
        'length of the tunnel', () async {
      final sketch = penguinAround().sources.first;
      when(() => repository.loadAround('liftoff')).thenAnswer(
        (_) async => (
          eventId: 'liftoff',
          title: 'Liftoff',
          sources: [
            TunnelCheckInSource(
              id: 'sketch',
              at: penguinTunnelNow.subtract(const Duration(days: 700)),
              checkIn: sketch.checkIn,
            ),
          ],
        ),
      );
      when(
        () => repository.load(any(), yearsBack: 1),
      ).thenAnswer(
        (_) async => TunnelSources(
          now: penguinTunnelNow.subtract(const Duration(days: 364)),
        ),
      );
      await load();
      TunnelYear shown() => container.read(tunnelYearControllerProvider).value!;
      expect(shown().hasOlder, isFalse);

      controller().narrow(liftoff);
      await pumpEventQueue();
      expect(shown().hasOlder, isTrue);
      await controller().reach(999);
      expect(shown().weeks, hasLength(102));
      expect(ids(), {'liftoff', 'sketch'});
      expect(
        shown().lifeYears,
        contains(moment('sketch').at.year),
      );

      // The traveller, who can be back there, stays at the same date.
      controller().narrow(null);
      expect(shown().weeks, hasLength(102));
      expect(shown().hasOlder, isFalse);
    });

    test('that cannot be read leaves the event, and says so', () async {
      final error = StateError('damaged');
      when(
        () => repository.loadAround('liftoff'),
      ).thenAnswer((_) async => throw error);
      await load();
      controller().narrow(liftoff);
      await pumpEventQueue();
      expect(ids(), {'liftoff'});
      verify(
        () => logging.captureException(
          error,
          domain: 'TIME_TUNNEL',
          subDomain: 'readAround',
          stackTrace: any<dynamic>(named: 'stackTrace', that: isNotNull),
        ),
      ).called(1);
    });

    test('takes another best moment of its recording', () async {
      when(
        () => repository.loadAround('liftoff'),
      ).thenAnswer((_) async => penguinAround());
      when(
        () => repository.setHighlight('memo', _chosen),
      ).thenAnswer((_) async => true);
      await load();
      controller().narrow(liftoff);
      await pumpEventQueue();
      expect(await controller().setHighlight('memo', _chosen), isTrue);
      expect(moment('memo').title, _chosen.quote);
    });
  });

  group('older years', () {
    final asked = <int>[];

    /// Three years and a bit, each with one event of its own.
    TunnelSources yearOf(int back) => TunnelSources(
      now: penguinTunnelNow.subtract(Duration(days: 364 * back)),
      events: [
        TunnelEventSource(
          id: 'event-$back',
          at: penguinTunnelNow.subtract(Duration(days: 364 * back + 30)),
          title: 'Event $back',
        ),
      ],
      marks: {if (back == 1) 'event-1': TunnelMark.quiet},
    );

    setUp(() {
      asked.clear();
      when(() => repository.life(any(), posts: any(named: 'posts'))).thenAnswer(
        (_) async => (
          first: penguinTunnelNow.subtract(const Duration(days: 1200)),
          years: const [2026, 2025, 2024, 2023],
        ),
      );
      when(
        () => repository.load(any(), yearsBack: any(named: 'yearsBack')),
      ).thenAnswer((call) async {
        final back = call.namedArguments[#yearsBack] as int;
        asked.add(back);
        return yearOf(back);
      });
    });

    TunnelYear shown() => container.read(tunnelYearControllerProvider).value!;
    TunnelYearController controller() =>
        container.read(tunnelYearControllerProvider.notifier);

    test('reach a first check-in that is filed under an earlier day', () async {
      // Said in the last 52 weeks, about a day before them.
      final said = penguinTunnelNow.subtract(const Duration(days: 363));
      final about = goalCheckInDayChoices(said).last;
      when(
        () => repository.life(any(), posts: any(named: 'posts')),
      ).thenAnswer((_) async => (first: said, years: const [2026, 2025]));
      final year = await load();
      expect(
        year.lifeWeeks * 7,
        greaterThan(penguinTunnelNow.difference(about).inDays),
      );
      expect(year.hasOlder, isTrue);
      // It is still the day it was said.
      expect(year.firstEntry, said);
    });

    test('go back to the first post only while posts are shown', () async {
      final own = penguinTunnelNow.subtract(const Duration(days: 500));
      final joined = penguinTunnelNow.subtract(const Duration(days: 1200));
      when(
        () => repository.life(any(), posts: TunnelPosts.none),
      ).thenAnswer((_) async => (first: own, years: const [2026, 2025]));
      when(() => repository.life(any())).thenAnswer(
        (_) async => (first: joined, years: const [2026, 2025, 2024, 2023]),
      );
      when(
        () => repository.load(any(), yearsBack: any(named: 'yearsBack')),
      ).thenAnswer((call) async {
        final year = yearOf(call.namedArguments[#yearsBack] as int);
        return TunnelSources(
          now: year.now,
          events: year.events,
          checkIns: [
            penguinPost(
              'post-${year.events.single.id}',
              year.now.subtract(const Duration(days: 40)),
            ),
          ],
        );
      });
      List<String> moments() => [for (final it in shown().moments) it.id];
      final posts = container.read(tunnelPostsProvider.notifier);
      final pictured = container.read(tunnelPicturedPostsProvider.notifier);
      final album = penguinTunnelNow.subtract(const Duration(days: 900));
      when(
        () => repository.life(any(), posts: TunnelPosts.pictured),
      ).thenAnswer(
        (_) async => (first: album, years: const [2026, 2025, 2024]),
      );

      await load();
      final whole = shown().lifeWeeks;
      expect(shown().firstEntry, joined);
      expect(moments(), contains('post-event-0'));

      await pictured.toggle();
      expect(shown().firstEntry, album);
      expect(moments(), ['event-0']);
      await pictured.toggle();

      await posts.toggle();
      expect(shown().firstEntry, own);
      expect(shown().lifeYears, [2026, 2025]);
      expect(moments(), ['event-0']);
      expect(controller().lastYear!.moments.map((it) => it.id), ['event-0']);

      // Hidden from the start, it is only as long as what is the owner's own.
      container.invalidate(tunnelYearControllerProvider);
      await container.read(tunnelYearControllerProvider.future);
      expect(shown().lifeWeeks, lessThan(whole));
      await posts.toggle();
      expect(shown().lifeWeeks, whole);
      expect(moments(), contains('post-event-0'));
    });

    test('count among what one can go to', () async {
      when(
        () => repository.load(any(), yearsBack: any(named: 'yearsBack')),
      ).thenAnswer((call) async {
        final back = call.namedArguments[#yearsBack] as int;
        final year = yearOf(back);
        final now = penguinTunnelSources();
        return TunnelSources(
          now: year.now,
          people: now.people,
          events: [
            for (final event in year.events)
              TunnelEventSource(
                id: event.id,
                at: event.at,
                title: event.title,
                personIds: ['krill', if (back == 2) 'flaps'],
              ),
          ],
        );
      });
      List<(String, int)> places() => [
        for (final (:about, :count) in controller().places) (about.name, count),
      ];
      await load();
      expect(places(), [('Captain Krill', 1)]);
      await controller().reach(150);
      expect(places(), [('Captain Krill', 3), ('Sir Flaps-a-Lot', 1)]);
    });

    test('are read once they are asked for, and no further', () async {
      final year = await load();
      expect(year.weeks, hasLength(52));
      expect(year.hasOlder, isTrue);
      expect(year.lifeYears, [2026, 2025, 2024, 2023]);
      expect(asked, [0]);

      await controller().reach(52);
      expect(asked, [0]);
      await controller().reach(60);
      expect(asked, [0, 1]);
      expect(shown().weeks, hasLength(104));
      expect({for (final it in shown().moments) it.id}, {'event-0', 'event-1'});

      // To the first entry, and not beyond it.
      await controller().reach(999);
      expect(asked, [0, 1, 2, 3]);
      expect(shown().weeks, hasLength(173));
      expect(shown().hasOlder, isFalse);
      await controller().reach(9999);
      expect(asked, [0, 1, 2, 3]);
      verify(() => goals.read(any(), any())).called(4);
    });

    test('are each read once, however often they are asked for', () async {
      await load();
      await Future.wait([
        controller().reach(60),
        controller().reach(80),
        controller().reach(120),
      ]);
      expect(asked, [0, 1, 2]);
      expect(shown().weeks, hasLength(156));
    });

    test('end the tunnel where one cannot be read, which is logged', () async {
      await load();
      expect(
        shown().firstEntry,
        penguinTunnelNow.subtract(const Duration(days: 1200)),
      );
      when(() => repository.load(any(), yearsBack: 2)).thenAnswer((_) async {
        asked.add(2);
        throw StateError('damaged');
      });
      await controller().reach(999);
      expect(asked, [0, 1, 2]);
      expect(shown().weeks, hasLength(104));
      expect(shown().hasOlder, isFalse);
      expect(shown().lifeYears, [2026, 2025, 2024]);
      // It is not where it all began.
      expect(shown().firstEntry, isNull);
      verify(
        () => logging.captureException(
          any<Object>(),
          domain: 'TIME_TUNNEL',
          subDomain: 'reach',
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
        ),
      ).called(1);
      // Not tried again on this visit.
      await controller().reach(9999);
      expect(asked, [0, 1, 2]);
    });

    test('that arrive after the screen has closed change nothing', () async {
      await load();
      final reading = Completer<TunnelSources>();
      when(
        () => repository.load(any(), yearsBack: 1),
      ).thenAnswer((_) => reading.future);
      final reached = controller().reach(60);
      container.dispose();
      reading.complete(yearOf(1));
      await reached;
      verifyNever(() => repository.load(any(), yearsBack: 2));
    });

    test('take a mark, and give it back when it is not saved', () async {
      await load();
      await controller().reach(60);
      expect(moment('event-1').mark, TunnelMark.quiet);
      when(
        () => repository.setMark('event-1', TunnelMark.mattered),
      ).thenAnswer((_) async => false);
      final saved = controller().setMark('event-1', TunnelMark.mattered);
      expect(moment('event-1').mark, TunnelMark.mattered);
      expect(await saved, isFalse);
      expect(moment('event-1').mark, TunnelMark.quiet);
    });

    test('are lit by another goal together with the last one', () async {
      await load();
      await controller().reach(60);
      when(() => goals.read('run', any())).thenAnswer((call) async {
        final now = call.positionalArguments[1] as DateTime;
        return (
          goal: const TunnelGoal(id: 'run', title: 'Run'),
          byDay: {now.subtract(const Duration(days: 3)): 1},
        );
      });
      unawaited(container.read(tunnelGoalProvider.notifier).pick('run'));
      await pumpEventQueue();
      expect(shown().goal.id, 'run');
      expect(shown().weeks[0].goalValue, isNotNull);
      expect(shown().weeks[52].goalValue, isNotNull);
      expect(shown().weeks[1].goalValue, isNull);
    });

    test('keep their light when it changes while one is read', () async {
      await load();
      final reading = Completer<TunnelSources>();
      when(
        () => repository.load(any(), yearsBack: 1),
      ).thenAnswer((_) => reading.future);
      final reached = controller().reach(60);
      when(() => goals.read('run', any())).thenAnswer(
        (call) async => (
          goal: const TunnelGoal(id: 'run', title: 'Run'),
          byDay: {
            (call.positionalArguments[1] as DateTime).subtract(
              const Duration(days: 3),
            ): 1,
          },
        ),
      );
      unawaited(container.read(tunnelGoalProvider.notifier).pick('run'));
      await pumpEventQueue();
      reading.complete(yearOf(1));
      await reached;
      expect(shown().goal.id, 'run');
      expect(shown().weeks[52].goalValue, isNotNull);
    });

    test(
      'leave the last one as it is, for the view that shows no more',
      () async {
        expect(controller().lastYear, isNull);
        await load();
        await controller().reach(60);
        final last = controller().lastYear!;
        expect(last.weeks, hasLength(52));
        expect([for (final it in last.moments) it.id], ['event-0']);
      },
    );

    test('hold quiet memories that speak only when asked to', () async {
      await load();
      await controller().reach(60);
      expect(moment('event-1').staysLight, isTrue);
      controller().showQuiet(value: true);
      expect(moment('event-1').staysLight, isFalse);
      expect(moment('event-1').isQuiet, isTrue);
      controller().showQuiet(value: false);
      expect(moment('event-1').staysLight, isTrue);
      expect(asked, [0, 1]);
    });
  });
}
