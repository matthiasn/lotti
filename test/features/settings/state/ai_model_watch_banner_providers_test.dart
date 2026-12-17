import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model_watch/model_watch_providers.dart';
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/settings/service/ai_model_watch_banners.dart';
import 'package:lotti/features/settings/state/ai_model_watch_banner_providers.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

final _start = DateTime(2024, 3, 15, 9);

AiConfigInferenceProvider _provider(
  String id, {
  String? name,
  InferenceProviderType type = InferenceProviderType.mistral,
  bool watched = true,
}) => AiConfig.inferenceProvider(
  id: id,
  baseUrl: 'https://example.test/v1',
  apiKey: 'key',
  name: name ?? id,
  createdAt: _start,
  inferenceProviderType: type,
  watchNewModels: watched,
) as AiConfigInferenceProvider;

/// A watch that looked at its provider once and then found [newModels].
ProviderModelWatch _watchWithNew(
  List<String> newModels, {
  DateTime? lastCheckedAt,
}) => ProviderModelWatch(
  lastCheckedAt: lastCheckedAt ?? _start,
  models: {
    for (final id in newModels)
      id: WatchedModel(
        id: id,
        name: 'Name of $id',
        firstSeenAt: _start,
        isNew: true,
      ),
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  late MockSettingsDb settingsDb;
  late MockAiConfigRepository configs;
  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late FakeMistralInferenceRepository mistral;
  late String? stored;
  late List<AiConfig> providers;
  late Map<String, AgentDomainEntity> rows;
  late int rowReads;

  /// Completed by a test to let a held read of the stored banners answer.
  Completer<void>? rowsHeld;

  setUp(() {
    settingsDb = MockSettingsDb();
    configs = MockAiConfigRepository();
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    mistral = FakeMistralInferenceRepository([() async => []]);
    stored = null;
    providers = [_provider('mistral', name: 'Mistral')];
    rows = {};
    rowReads = 0;
    rowsHeld = null;
    when(
      () => settingsDb.itemByKey(modelWatchSettingsKey),
    ).thenAnswer((_) async => stored);
    when(
      () => settingsDb.saveSettingsItem(modelWatchSettingsKey, any()),
    ).thenAnswer((invocation) async {
      stored = invocation.positionalArguments.last as String;
      return 1;
    });
    when(
      () => configs.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) => Stream.value(providers));
    when(
      () => configs.getConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) async => providers);
    when(
      () => repository.getEntitiesByAgentId(
        aiModelWatchAgentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async {
      rowReads++;
      await rowsHeld?.future;
      return rows.values.toList();
    });
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.single as AgentDomainEntity;
      rows[entity.id] = entity;
    });
  });

  ProviderContainer world() {
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(settingsDb),
        aiConfigRepositoryProvider.overrideWithValue(configs),
        agentRepositoryProvider.overrideWithValue(repository),
        agentSyncServiceProvider.overrideWithValue(syncService),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        mistralInferenceRepositoryProvider.overrideWithValue(mistral),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// The source's entries once it has settled, kept alive by a listener.
  Future<List<NudgeBannerEntry>> entriesOf(ProviderContainer container) {
    container.listen(activeAiModelWatchNudgesProvider, (_, _) {});
    return container.read(activeAiModelWatchNudgesProvider.future);
  }

  GoalNudgeEntity row(String providerId) =>
      rows[aiModelWatchNudgeId('test-host', providerId)]! as GoalNudgeEntity;

  group('aiModelWatchProviderName', () {
    final messages = AppLocalizationsEn();

    test("is the provider's own name, trimmed", () {
      expect(
        aiModelWatchProviderName(
          _provider('p', name: '  My Mistral  '),
          messages,
        ),
        'My Mistral',
      );
    });

    test("is the kind's name for a provider without one", () {
      expect(
        aiModelWatchProviderName(_provider('p', name: ' '), messages),
        messages.aiProviderMistralName,
      );
    });
  });

  group('aiModelWatchAnnouncement', () {
    final messages = AppLocalizationsEn();
    final provider = _provider('mistral', name: 'Mistral');

    test('one new model: singular headline, its name as the second line', () {
      final announcement = aiModelWatchAnnouncement(
        provider,
        _watchWithNew(['flash']).newModels,
        messages,
      );

      expect(announcement.providerId, 'mistral');
      expect(announcement.modelIds, ['flash']);
      expect(announcement.headline, 'Mistral has a new model');
      expect(announcement.tagline, 'Name of flash');
      expect(announcement.cta, 'Review models');
    });

    test('up to three new models are all named', () {
      final announcement = aiModelWatchAnnouncement(
        provider,
        _watchWithNew(['a', 'b', 'c']).newModels,
        messages,
      );

      expect(announcement.headline, 'Mistral has 3 new models');
      expect(announcement.tagline, 'Name of a, Name of b, Name of c');
    });

    test('beyond three, the rest are counted, and every id is still in the '
        'announcement', () {
      final announcement = aiModelWatchAnnouncement(
        provider,
        _watchWithNew(['a', 'b', 'c', 'd', 'e']).newModels,
        messages,
      );

      expect(announcement.headline, 'Mistral has 5 new models');
      expect(
        announcement.tagline,
        'Name of a, Name of b, Name of c and 2 more',
      );
      expect(announcement.modelIds, ['a', 'b', 'c', 'd', 'e']);
    });
  });

  group('activeAiModelWatchNudgesProvider', () {
    test(
      'with nothing watched there is no banner and nothing is written',
      () async {
        final entries = await entriesOf(world());

        expect(entries, isEmpty);
        verifyNever(() => syncService.upsertEntity(any()));
      },
    );

    test('a watched provider with nothing new has no banner', () async {
      stored = encodeModelWatchState({
        'mistral': ProviderModelWatch(lastCheckedAt: _start),
      });

      expect(await entriesOf(world()), isEmpty);
      verifyNever(() => syncService.upsertEntity(any()));
    });

    test('a provider with unseen models speaks: a stored banner in the '
        "user's language that opens the provider's page", () async {
      stored = encodeModelWatchState({
        'mistral': _watchWithNew(['flash', 'large']),
      });

      final entry = (await entriesOf(world())).single;

      expect(entry.kind, NudgeBannerKind.aiModels);
      expect(entry.subjectTitle, 'Mistral');
      expect(entry.tapRoute, '/settings/ai/provider/mistral');
      expect(entry.nudge.id, aiModelWatchNudgeId('test-host', 'mistral'));
      expect(entry.nudge.brief.headline, 'Mistral has 2 new models');
      expect(entry.nudge.brief.tagline, 'Name of flash, Name of large');
      expect(row('mistral').status, NudgeStatus.active);
    });

    test(
      'several providers: one banner each, the latest raised first',
      () async {
        providers = [
          _provider('mistral', name: 'Mistral'),
          _provider(
            'gemini',
            name: 'Gemini',
            type: InferenceProviderType.gemini,
          ),
        ];
        stored = encodeModelWatchState({
          'mistral': _watchWithNew(['flash']),
        });
        final container = world();
        await entriesOf(container);
        // Gemini's news arrives later than Mistral's.
        rows[row('mistral').id] = row('mistral').copyWith(
          activatedAt: DateTime.utc(2020),
        );
        stored = encodeModelWatchState({
          'mistral': _watchWithNew(['flash']),
          'gemini': _watchWithNew(['pro']),
        });
        container.invalidate(modelWatchServiceProvider);

        final entries = await container.read(
          activeAiModelWatchNudgesProvider.future,
        );

        expect(entries.map((entry) => entry.subjectTitle), [
          'Gemini',
          'Mistral',
        ]);
      },
    );

    test('marking the models as seen takes the banner down', () async {
      stored = encodeModelWatchState({
        'mistral': _watchWithNew(['flash']),
      });
      final container = world();
      expect(await entriesOf(container), hasLength(1));

      await container
          .read(modelWatchControllerProvider.notifier)
          .markSeen('mistral');

      expect(
        await container.read(activeAiModelWatchNudgesProvider.future),
        isEmpty,
      );
      expect(row('mistral').status, NudgeStatus.retired);
    });

    test('a provider whose switch is off raises nothing, even while this '
        'device still holds unseen models of it', () async {
      providers = [_provider('mistral', name: 'Mistral', watched: false)];
      stored = encodeModelWatchState({
        'mistral': _watchWithNew(['flash']),
      });

      expect(await entriesOf(world()), isEmpty);
      verifyNever(() => syncService.upsertEntity(any()));
    });

    test(
      'unseen models of a provider that no longer exists raise nothing',
      () async {
        stored = encodeModelWatchState({
          'removed': _watchWithNew(['flash']),
        });

        expect(await entriesOf(world()), isEmpty);
        verifyNever(() => syncService.upsertEntity(any()));
      },
    );

    test('a banner whose provider was removed after it was raised is '
        'retired and no longer shown', () async {
      stored = encodeModelWatchState({
        'mistral': _watchWithNew(['flash']),
      });
      await entriesOf(world());
      providers = [];

      expect(await entriesOf(world()), isEmpty);
      expect(row('mistral').status, NudgeStatus.retired);
    });

    test('a snoozed banner stays in the list — the dock quiets it — and the '
        'list is read again when the snooze ends', () {
      fakeAsync((async) {
        stored = encodeModelWatchState({
          'mistral': _watchWithNew(
            ['flash'],
            lastCheckedAt: async.getClock(_start).now(),
          ),
        });
        final container = world();
        late List<NudgeBannerEntry> entries;
        entriesOf(container).then((value) => entries = value);
        async.flushMicrotasks();
        rows[row('mistral').id] = row('mistral').copyWith(
          snoozedUntil: _start.add(const Duration(hours: 3)).toUtc(),
        );
        container.invalidate(activeAiModelWatchNudgesProvider);
        container
            .read(activeAiModelWatchNudgesProvider.future)
            .then((value) => entries = value);
        async.flushMicrotasks();
        expect(entries, hasLength(1));
        final readsBefore = rowReads;

        async.elapse(const Duration(hours: 2, minutes: 59));
        expect(rowReads, readsBefore, reason: 'not before the snooze ends');

        async.elapse(const Duration(minutes: 1));
        expect(rowReads, greaterThan(readsBefore));
      }, initialTime: _start);
    });

    test('a banner dismissed for the day is read again at local midnight', () {
      fakeAsync((async) {
        stored = encodeModelWatchState({
          'mistral': _watchWithNew(
            ['flash'],
            lastCheckedAt: async.getClock(_start).now(),
          ),
        });
        final container = world();
        entriesOf(container);
        async.flushMicrotasks();
        rows[row('mistral').id] = row('mistral').copyWith(
          dismissedForDayAt: _start.toUtc(),
        );
        container
          ..invalidate(activeAiModelWatchNudgesProvider)
          ..read(activeAiModelWatchNudgesProvider.future);
        async.flushMicrotasks();
        final readsBefore = rowReads;

        // 09:00 → midnight is fifteen hours.
        async.elapse(const Duration(hours: 14, minutes: 59));
        expect(rowReads, readsBefore);

        async.elapse(const Duration(minutes: 1));
        expect(rowReads, greaterThan(readsBefore));
      }, initialTime: _start);
    });

    test('a banner goes quiet by itself a week after it was raised', () {
      fakeAsync((async) {
        stored = encodeModelWatchState({
          'mistral': _watchWithNew(
            ['flash'],
            // Checked a moment ago on every start, so the scheduler's own
            // checks stay out of this test.
            lastCheckedAt: DateTime(2100),
          ),
        });
        final container = world();
        List<NudgeBannerEntry>? entries;
        container.listen(
          activeAiModelWatchNudgesProvider,
          (_, next) => entries = next.value,
          fireImmediately: true,
        );
        async.flushMicrotasks();
        expect(entries, hasLength(1));

        async
          ..elapse(aiModelWatchBannerLifetime)
          ..flushMicrotasks();

        expect(entries, isEmpty);
        expect(
          row('mistral').status,
          NudgeStatus.active,
          reason: 'faded, not retired: the models are still unseen',
        );
      }, initialTime: _start);
    });

    test('a watch state that cannot be read takes no banner down, and the '
        'banner is back once it can', () {
      fakeAsync((async) {
        stored = encodeModelWatchState({
          'mistral': _watchWithNew(['flash']),
        });
        entriesOf(world());
        async.flushMicrotasks();
        final raised = row('mistral');
        clearInteractions(syncService);

        var readable = false;
        when(() => settingsDb.itemByKey(modelWatchSettingsKey)).thenAnswer(
          (_) async => readable ? stored : throw StateError('disk'),
        );
        final container = world()
          ..listen(activeAiModelWatchNudgesProvider, (_, _) {});
        async.flushMicrotasks();

        expect(
          container.read(activeAiModelWatchNudgesProvider).hasError,
          isTrue,
        );
        verifyNever(() => syncService.upsertEntity(any()));
        expect(row('mistral'), raised, reason: 'still active, untouched');

        readable = true;
        container.read(modelWatchServiceProvider).load();
        // The banner source reads again on the container's next turn, which
        // flushing microtasks alone does not reach.
        async
          ..flushMicrotasks()
          ..elapse(Duration.zero);

        final entries = container
            .read(activeAiModelWatchNudgesProvider)
            .requireValue;
        expect(entries.single.nudge.id, raised.id);
        verifyNever(() => syncService.upsertEntity(any()));
      }, initialTime: _start);
    });

    test('a read replaced while it waited for the providers raises '
        'nothing of its own', () async {
      final configsReady = StreamController<List<AiConfig>>();
      addTearDown(configsReady.close);
      when(
        () => configs.watchConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) => configsReady.stream);
      final container = world()
        ..listen(activeAiModelWatchNudgesProvider, (_, _) {});
      await pumpEventQueue();

      container.invalidate(activeAiModelWatchNudgesProvider);
      await pumpEventQueue();
      configsReady.add(providers);
      final entries = await container.read(
        activeAiModelWatchNudgesProvider.future,
      );

      expect(entries, isEmpty);
      expect(rowReads, 1, reason: 'only the read that replaced it reconciles');
    });

    test('a read replaced while it brought the banners in line leaves the '
        'list to the read that replaced it', () async {
      stored = encodeModelWatchState({
        'mistral': _watchWithNew(['flash']),
      });
      rowsHeld = Completer<void>();
      final container = world()
        ..listen(activeAiModelWatchNudgesProvider, (_, _) {});
      await pumpEventQueue();
      expect(rowReads, 1, reason: 'the first read is waiting for the rows');

      container.invalidate(activeAiModelWatchNudgesProvider);
      await pumpEventQueue();
      rowsHeld!.complete();
      final entries = await container.read(
        activeAiModelWatchNudgesProvider.future,
      );

      expect(entries.single.subjectTitle, 'Mistral');
      expect(row('mistral').activationCount, 1);
    });
  });
}
