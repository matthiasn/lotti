import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/vector_search_repository.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/time_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../../ai_consumption/test_utils.dart';
import '../../projects/test_utils.dart';
import '../test_data/ai_config_factories.dart';
import '../test_data/entity_factories.dart';
import '../test_data/template_factories.dart';
import 'query_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  test(
    'chat action state streams local writes without wake notifications',
    () async {
      final bench = QueryPersistenceBench();
      addTearDown(bench.close);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          agentDatabaseProvider.overrideWithValue(bench.agentDb),
        ]),
      );
      addTearDown(container.dispose);
      final provider = queryActionChangeSetProvider((
        agentId: 'agent',
        questionId: 'q',
      ));
      final values = <ChangeSetEntity?>[];
      final subscription = container.listen(provider, (_, value) {
        if (value.hasValue) values.add(value.value);
      });
      addTearDown(subscription.close);
      expect(await container.read(provider.future), isNull);
      final set = ChangeSetEntity(
        id: 'query-chat:q:actions',
        agentId: 'agent',
        taskId: 'task',
        threadId: 'chat',
        runKey: 'query-chat:q',
        status: ChangeSetStatus.pending,
        items: const [
          ChangeItem(
            toolName: 'add_checklist_item',
            args: {'title': 'Feeder'},
            humanSummary: 'Feeder',
          ),
        ],
        createdAt: DateTime(2026, 9, 13),
        vectorClock: null,
      );
      final changed = Completer<void>();
      final changeSubscription = container.listen(provider, (_, value) {
        if (value.value?.items.single.status == ChangeItemStatus.confirmed &&
            !changed.isCompleted) {
          changed.complete();
        }
      });
      addTearDown(changeSubscription.close);
      await bench.store.sync.upsertEntity(set);
      await bench.store.sync.upsertEntity(
        set.copyWith(
          status: ChangeSetStatus.resolved,
          items: [
            set.items.single.copyWith(status: ChangeItemStatus.confirmed),
          ],
        ),
      );
      await changed.future;
      expect(values.last!.items.single.status, ChangeItemStatus.confirmed);
      final wrongAgent = queryActionChangeSetProvider((
        agentId: 'foreign',
        questionId: 'q',
      ));
      final other = container.listen(wrongAgent, (_, _) {});
      addTearDown(other.close);
      expect(await container.read(wrongAgent.future), isNull);
    },
  );

  for (final destroyed in [false, true]) {
    test(
      'project scope reuses its current identity and excludes destroyed=$destroyed agents',
      () async {
        final bench = QueryTestBench();
        final project = makeTestProject(
          id: 'project',
          categoryId: categoryMindfulness.id,
        );
        bench.entries['project'] = project;
        final identity = makeTestIdentity(
          lifecycle: destroyed
              ? AgentLifecycle.destroyed
              : AgentLifecycle.active,
        );
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            querySourceAccessProvider.overrideWithValue(bench.crawler.access),
            projectAgentProvider(
              'project',
            ).overrideWith((ref) async => identity),
          ]),
        );
        addTearDown(container.dispose);
        final target = await container.read(
          queryChatTargetProvider(
            const QueryScope(kind: QueryScopeKind.project, id: 'project'),
          ).future,
        );
        expect(target.label, project.data.title);
        expect(target.agent, destroyed ? isNull : same(identity));
        expect(target.categoryId, categoryMindfulness.id);
      },
    );
  }

  test(
    'a category provisions its query-only identity with the live profile',
    () async {
      final bench = QueryTestBench();
      final category = bench.categories.single.copyWith(
        defaultProfileId: 'category-profile',
      );
      bench.categories[0] = category;
      final id = '${AgentKinds.categoryAgent}:${category.id}';
      final service = MockAgentService();
      final identity = makeTestIdentity(
        id: id,
        agentId: id,
        kind: AgentKinds.categoryAgent,
      );
      when(() => service.getAgent(id)).thenAnswer((_) async => null);
      when(
        () => service.createAgent(
          kind: AgentKinds.categoryAgent,
          displayName: category.name,
          agentId: id,
          allowedCategoryIds: {category.id},
          config: const AgentConfig(profileId: 'category-profile'),
        ),
      ).thenAnswer((_) async => identity);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
          agentServiceProvider.overrideWithValue(service),
        ]),
      );
      addTearDown(container.dispose);
      final target = await container.read(
        queryChatTargetProvider(
          QueryScope(kind: QueryScopeKind.category, id: category.id),
        ).future,
      );
      expect(target.agent, same(identity));
      verify(
        () => service.createAgent(
          kind: AgentKinds.categoryAgent,
          displayName: category.name,
          agentId: id,
          allowedCategoryIds: {category.id},
          config: const AgentConfig(profileId: 'category-profile'),
        ),
      ).called(1);
    },
  );

  test('without the embedding pipeline there is no vector search', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(vectorSearchRepositoryProvider), isNull);
  });

  group('journal-wide', () {
    const id = 'asking-agent';

    test('no query chat opens on it: its answers live in the front '
        "agent's thread", () async {
      final bench = QueryTestBench();
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
        ]),
      );
      addTearDown(container.dispose);
      final sub = container.listen(
        queryChatTargetProvider(QueryScope.journal),
        (_, _) {},
      );
      addTearDown(sub.close);

      await expectLater(
        container.read(queryChatTargetProvider(QueryScope.journal).future),
        throwsA(isA<QueryScopeUnavailable>()),
      );
    });

    test('a scope of a kind a newer build added is unavailable', () async {
      final bench = QueryTestBench();
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
        ]),
      );
      addTearDown(container.dispose);
      const future = QueryScope(kind: QueryScopeKind.unknown, id: 'future');
      final sub = container.listen(queryChatTargetProvider(future), (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(queryChatTargetProvider(future).future),
        throwsA(isA<QueryScopeUnavailable>()),
      );
    });

    test(
      "its profile is the Settings default, never the asking agent's",
      () async {
        final resolver = MockProfileResolver();
        final profile = ResolvedProfile(
          thinkingModelId: 'journal-model',
          thinkingProvider: testInferenceProvider(),
        );
        when(
          () => resolver.resolveStandalone(
            agentConfig: const AgentConfig(),
            legacyModelId: any(named: 'legacyModelId'),
          ),
        ).thenAnswer(
          (_) async => ResolvedAgentSetup(
            status: AgentSetupResolutionStatus.resolved,
            profile: profile,
          ),
        );
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            profileResolverProvider.overrideWithValue(resolver),
            defaultInferenceProfileControllerProvider.overrideWith(
              _NoDefaultProfile.new,
            ),
          ]),
        );
        addTearDown(container.dispose);

        final resolved = await container.read(
          queryProfileProvider((agentId: id, scope: QueryScope.journal)).future,
        );

        expect(resolved, same(profile));
      },
    );

    test('its builder reads no reports and searches every category', () async {
      final bench = QueryPersistenceBench()
        ..add('note', category: categoryMindfulness.id);
      addTearDown(bench.close);
      final vectorSearch = MockVectorSearchRepository();
      when(
        () => vectorSearch.searchRelatedEntries(
          query: any(named: 'query'),
          categoryIds: any(named: 'categoryIds'),
        ),
      ).thenAnswer(
        (_) async => VectorSearchResult(
          entities: [bench.entries['note']!],
          elapsed: Duration.zero,
        ),
      );
      final settings = MockSettingsDb();
      when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          settingsDbProvider.overrideWithValue(settings),
          journalDbProvider.overrideWithValue(bench.db),
          vectorSearchRepositoryProvider.overrideWithValue(vectorSearch),
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
          agentRepositoryProvider.overrideWithValue(bench.repository),
          cloudInferenceRepositoryProvider.overrideWithValue(
            MockCloudInferenceRepository(),
          ),
          queryProfileProvider((
            agentId: id,
            scope: QueryScope.journal,
          )).overrideWith(
            (ref) async => ResolvedProfile(
              thinkingModelId: 'journal-model',
              thinkingProvider: testInferenceProvider(),
            ),
          ),
        ]),
      );
      addTearDown(container.dispose);

      final builder = await container.read(queryBuilderFactoryProvider)(
        QueryScope.journal,
        id,
        'chat',
      );

      expect(builder.summaryReader, isNull);
      expect(builder.readActionContext, isNull);
      expect(await builder.crawler.meaning!('fish stores', null), ['note']);
      verify(
        () => vectorSearch.searchRelatedEntries(
          query: 'fish stores',
          // ignore: avoid_redundant_argument_values
          categoryIds: null,
        ),
      ).called(1);
    });
  });

  group('runtime wiring', () {
    setUp(() async {
      await setUpTestGetIt();
    });
    tearDown(tearDownTestGetIt);
    test(
      'action providers use live timer context and enforce the live feature flag',
      () async {
        final bench = QueryPersistenceBench();
        addTearDown(bench.close);
        bench.entries['task'] = testTask.copyWith(
          meta: testTask.meta.copyWith(
            id: 'task',
            private: false,
            categoryId: null,
          ),
          data: testTask.data.copyWith(checklistIds: []),
        );
        bench
          ..add('timer')
          ..link('task', 'timer');
        final time = MockTimeService();
        when(time.getCurrent).thenAnswer((_) => bench.entries['timer']);
        when(bench.db.getAllLabelDefinitions).thenAnswer((_) async => []);
        getIt
          ..registerSingleton<TimeService>(time)
          ..registerSingleton<PersistenceLogic>(MockPersistenceLogic());
        var enabled = true;
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            journalDbProvider.overrideWithValue(bench.db),
            querySourceAccessProvider.overrideWithValue(bench.crawler.access),
            queryChatStoreProvider.overrideWithValue(bench.store),
            agentRepositoryProvider.overrideWithValue(bench.repository),
            agentSyncServiceProvider.overrideWithValue(bench.store.sync),
            documentSkillLibraryProvider.overrideWithValue(_noSkills()),
            taskAgentServiceProvider.overrideWithValue(MockTaskAgentService()),
            projectRepositoryProvider.overrideWithValue(
              MockProjectRepository(),
            ),
            journalRepositoryProvider.overrideWithValue(
              MockJournalRepository(),
            ),
            checklistRepositoryProvider.overrideWithValue(
              MockChecklistRepository(),
            ),
            labelsRepositoryProvider.overrideWithValue(MockLabelsRepository()),
            queryChatEnabledProvider.overrideWith((_) => enabled),
          ]),
        );
        addTearDown(container.dispose);
        final service = container.read(queryChatActionServiceProvider);
        final context = await service.readContext('task', []);
        expect(context.runningTimerId, 'timer');
        // The live timer is an editable entry like any other.
        expect(context.timeEntryIds, {'timer'});
        expect(service.enabled(), isTrue);
        enabled = false;
        container.invalidate(queryChatEnabledProvider);
        expect(service.enabled(), isFalse);
        await expectLater(
          service.resolve(
            agentId: 'agent',
            chatId: 'chat',
            questionId: 'q',
            approved: true,
          ),
          throwsA(isA<QueryScopeUnavailable>()),
        );
        verify(time.getCurrent).called(1);
      },
    );

    test('unavailable chat slot uses the setup recovery path', () async {
      final bench = QueryPersistenceBench()
        ..add('task', category: categoryMindfulness.id);
      addTearDown(bench.close);
      final cloud = MockCloudInferenceRepository();
      const scope = QueryScope(kind: QueryScopeKind.task, id: 'task');
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          journalDbProvider.overrideWithValue(bench.db),
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
          agentRepositoryProvider.overrideWithValue(bench.repository),
          cloudInferenceRepositoryProvider.overrideWithValue(cloud),
          queryProfileProvider((agentId: 'agent', scope: scope)).overrideWith(
            (ref) async => ResolvedProfile(
              thinkingModelId: 'thinking',
              thinkingProvider: testInferenceProvider(),
              chatModelUnavailable: true,
            ),
          ),
        ]),
      );
      addTearDown(container.dispose);
      await expectLater(
        container.read(queryBuilderFactoryProvider)(scope, 'agent', 'chat'),
        throwsA(isA<QueryInferenceUnavailable>()),
      );
      verifyZeroInteractions(cloud);
    });

    for (final kind in const [
      QueryScopeKind.task,
      QueryScopeKind.project,
      QueryScopeKind.category,
    ]) {
      test(
        '$kind keeps profile loading alive across frames for a query',
        () async {
          final bench = QueryPersistenceBench()
            ..add('task', category: categoryMindfulness.id);
          addTearDown(bench.close);
          final attribution = AiInteractionCaptureTestBench.create()
            ..register();
          addTearDown(attribution.unregister);
          final fts = Fts5Db(inMemoryDatabase: true);
          getIt.registerSingleton<Fts5Db>(fts);
          addTearDown(fts.close);
          final provider = testInferenceProvider();
          final profile = ResolvedProfile(
            thinkingModelId: 'query-model',
            thinkingProvider: provider,
          );
          final cloud = MockCloudInferenceRepository();
          when(
            () => cloud.generate(
              any(),
              model: 'query-model',
              temperature: 0.2,
              baseUrl: provider.baseUrl,
              apiKey: provider.apiKey,
              provider: provider,
              systemMessage: any(named: 'systemMessage'),
              maxCompletionTokens: any(named: 'maxCompletionTokens'),
              geminiThinkingMode: any(named: 'geminiThinkingMode'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).thenAnswer(
            (invocation) {
              expect(
                invocation.namedArguments[#systemMessage],
                allOf(startsWith('inspect'), contains('device clock')),
              );
              final input = jsonDecode(
                invocation.positionalArguments.single as String,
              ) as Map<String, dynamic>;
              expect(input['source'], 'Only the feeder note');
              expect(input['currentTime'], isA<Map<String, dynamic>>());
              expect(input.keys, unorderedEquals(['source', 'currentTime']));
              return Stream.value(
                const ChatStreamEvent(
                  id: 'response',
                  object: 'chat.completion.chunk',
                  created: 0,
                  choices: [
                    ChatStreamChoice(
                      index: 0,
                      delta: ChatDelta(
                        content: '{"passages":[]}',
                      ),
                    ),
                  ],
                ),
              );
            },
          );
          bench.categories[0] = bench.categories.single.copyWith(
            defaultProfileId: 'category-profile',
          );
          final started = Completer<void>();
          final lookup = Completer<void>();
          final identity = makeTestIdentity();
          final template = makeTestTemplate();
          final version = makeTestTemplateVersion(agentId: template.id);
          final resolver = MockProfileResolver();
          when(
            () => resolver.resolveByProfileId('category-profile'),
          ).thenAnswer((_) async => profile);
          when(
            () => resolver.resolveDetailed(
              agentConfig: identity.config,
              template: template,
              version: version,
            ),
          ).thenAnswer(
            (_) async => ResolvedAgentSetup(
              status: AgentSetupResolutionStatus.resolved,
              profile: profile,
            ),
          );
          // The factory checks access once before reading the category profile.
          // Hold that profile's own database lookup across the disposal frame.
          var categoryReads = 0;
          when(bench.db.getAllCategories).thenAnswer((_) async {
            if (kind == QueryScopeKind.category && ++categoryReads == 2) {
              started.complete();
              await lookup.future;
            }
            return bench.categories;
          });
          // Search by meaning is set up on this device.
          final vectorSearch = MockVectorSearchRepository();
          when(
            () => vectorSearch.searchRelatedEntries(
              query: any(named: 'query'),
              categoryIds: any(named: 'categoryIds'),
            ),
          ).thenAnswer(
            (_) async => VectorSearchResult(
              entities: [bench.entries['task']!],
              elapsed: Duration.zero,
            ),
          );
          final container = ProviderContainer(
            overrides: withServiceOverrides([
              journalDbProvider.overrideWithValue(bench.db),
              vectorSearchRepositoryProvider.overrideWithValue(vectorSearch),
              agentSyncServiceProvider.overrideWithValue(bench.store.sync),
              documentSkillLibraryProvider.overrideWithValue(_noSkills()),
              agentRepositoryProvider.overrideWithValue(bench.repository),
              cloudInferenceRepositoryProvider.overrideWithValue(cloud),
              profileResolverProvider.overrideWithValue(resolver),
              agentIdentityProvider('agent').overrideWith((ref) async {
                started.complete();
                await lookup.future;
                return identity;
              }),
              templateForAgentProvider('agent').overrideWith(
                (ref) async => template,
              ),
              activeTemplateVersionProvider(template.id).overrideWith(
                (ref) async => version,
              ),
            ]),
          );
          addTearDown(container.dispose);
          final scope = QueryScope(
            kind: kind,
            id: kind == QueryScopeKind.category
                ? categoryMindfulness.id
                : 'task',
          );
          final pending = container.read(queryBuilderFactoryProvider)(
            scope,
            'agent',
            'chat',
          );
          final completion = expectLater(pending, completes);
          await started.future;
          // Database reads take real frames in the app. An immediate mock
          // resolution conceals disposal of a profile read without a listener.
          await container.pump();
          lookup.complete();
          await completion;
          final builder = await pending;
          expect(builder.summaryReader?.repository, same(bench.repository));
          await container.pump();
          expect(
            container.read(
              queryProfileProvider((agentId: 'agent', scope: scope)).exists,
            ),
            isFalse,
            reason: 'Completed profile reads must not retain unused providers',
          );
          final corpus = await builder.crawler.discover(scope, ['feeder']);
          expect(corpus.documents.map((d) => d.entry.meta.id), ['task']);
          // Its crawler searches by meaning, in the scope's own category.
          expect(
            await builder.crawler.meaning!('fish stores', {'some-category'}),
            ['task'],
          );
          verify(
            () => vectorSearch.searchRelatedEntries(
              query: 'fish stores',
              categoryIds: {'some-category'},
            ),
          ).called(1);
          expect(
            await builder.inference.complete(
              system: 'inspect',
              input: {'source': 'Only the feeder note'},
              cancellation: QueryCancellation(),
            ),
            {'passages': <Object>[]},
          );
          // A registered capture boundary records the query's model call.
          final captured = attribution.recordedInteractions.single;
          expect(captured.agentId, 'agent');
          expect(captured.threadId, 'chat');
          final id = await container
              .read(queryChatStoreProvider)
              .create('agent', scope, 'Feeder');
          expect((await bench.store.load('agent')).chats.single.id, id);
          if (kind == QueryScopeKind.category) {
            verify(
              () => resolver.resolveByProfileId('category-profile'),
            ).called(1);
          } else {
            verifyNever(() => resolver.resolveByProfileId(any()));
          }
        },
      );
    }
  });
  for (final unavailable in [false, true]) {
    test(
      'profile loading releases its lifetime after unavailable=$unavailable',
      () async {
        final started = Completer<void>();
        final resolved = Completer<ResolvedAgentSetup?>();
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            agentResolvedSetupProvider('agent').overrideWith((ref) {
              started.complete();
              return resolved.future;
            }),
          ]),
        );
        addTearDown(container.dispose);
        final provider = queryProfileProvider((
          agentId: 'agent',
          scope: const QueryScope(kind: QueryScopeKind.project, id: 'project'),
        ));
        final error = StateError('Setup lookup failed');
        final pending = container.read(provider.future);
        final expectation = expectLater(
          pending,
          unavailable ? completion(isNull) : throwsA(same(error)),
        );
        await started.future;
        await container.pump();
        if (unavailable) {
          resolved.complete();
        } else {
          resolved.completeError(error);
        }
        await expectation;
        await container.pump();
        expect(container.read(provider.exists), isFalse);
      },
    );
  }
  test(
    'task query resolves the existing summary agent and live scope',
    () async {
      final bench = QueryTestBench();
      final task = testTask.copyWith(
        meta: testTask.meta.copyWith(categoryId: categoryMindfulness.id),
      );
      bench.entries[task.meta.id] = task;
      final identity = makeTestIdentity();
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
          taskAgentProvider(task.meta.id).overrideWith((ref) async => identity),
        ]),
      );
      addTearDown(container.dispose);
      final target = await container.read(
        queryChatTargetProvider(
          QueryScope(kind: QueryScopeKind.task, id: task.meta.id),
        ).future,
      );
      expect(target.agent, same(identity));
      expect(target.label, task.data.title);
      expect(target.categoryId, categoryMindfulness.id);
    },
  );

  test(
    'category query reuses its deterministic identity without creating another agent',
    () async {
      final bench = QueryTestBench();
      final id = '${AgentKinds.categoryAgent}:${categoryMindfulness.id}';
      final identity = makeTestIdentity(
        id: id,
        agentId: id,
        kind: AgentKinds.categoryAgent,
      );
      final service = MockAgentService();
      when(() => service.getAgent(id)).thenAnswer((_) async => identity);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
          agentServiceProvider.overrideWithValue(service),
        ]),
      );
      addTearDown(container.dispose);
      final target = await container.read(
        queryChatTargetProvider(
          QueryScope(kind: QueryScopeKind.category, id: categoryMindfulness.id),
        ).future,
      );
      expect(target.agent?.id, id);
      expect(target.label, categoryMindfulness.name);
      verify(() => service.getAgent(id)).called(1);
      verifyNoMoreInteractions(service);
    },
  );

  test(
    'hidden home is rejected before resolving or provisioning an identity',
    () async {
      final bench = QueryTestBench()..add('task', private: true);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
        ]),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        queryChatTargetProvider(
          const QueryScope(kind: QueryScopeKind.task, id: 'task'),
        ),
        (_, _) {},
      );
      addTearDown(subscription.close);
      await expectLater(
        container.read(
          queryChatTargetProvider(
            const QueryScope(kind: QueryScopeKind.task, id: 'task'),
          ).future,
        ),
        throwsA(isA<QueryScopeUnavailable>()),
      );
    },
  );

  test(
    'history observes synced events and live journal visibility changes',
    () => withClock(Clock.fixed(DateTime(2026, 9, 11)), () async {
      final bench = QueryPersistenceBench()..add('home');
      final journal = JournalDb(inMemoryDatabase: true, background: false);
      addTearDown(bench.close);
      addTearDown(journal.close);
      const scope = QueryScope(kind: QueryScopeKind.task, id: 'home');
      const key = (agentId: 'agent', scope: scope);
      final id = await bench.store.create('agent', scope, 'Feeder');
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          queryChatStoreProvider.overrideWithValue(bench.store),
          agentDatabaseProvider.overrideWithValue(bench.agentDb),
          journalDbProvider.overrideWithValue(journal),
        ]),
      );
      addTearDown(container.dispose);
      final provider = queryChatDataProvider(key);
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      final initial = await container.read(provider.future);
      expect(initial.projection.chats.single.title, 'Feeder');
      Future<QueryChatData> nextWhere(bool Function(QueryChatData) predicate) {
        final result = Completer<QueryChatData>();
        final sub = container.listen(provider, (_, next) {
          if (!result.isCompleted &&
              next.value != null &&
              predicate(next.value!)) {
            result.complete(next.value);
          }
        });
        return result.future.whenComplete(sub.close);
      }

      final questionArrives = nextWhere(
        (value) => value.projection.chats.single.questions.isNotEmpty,
      );
      await bench.store.ask('agent', id, 'Which feeder?');
      final withQuestion = await questionArrives;
      final question = withQuestion.projection.chats.single.questions.single;
      expect(withQuestion.access.allowsEvent(question.data), isTrue);
      final privateArrives = nextWhere(
        (value) => value.access.entries['home']!.meta.private == true,
      );
      bench.add('home', private: true);
      journal.notifyUpdates({TableUpdate(journal.journal.actualTableName)});
      final withPrivate = await privateArrives;
      expect(withPrivate.access.allowsEvent(question.data), isFalse);
      final failure = Completer<Object>();
      final errorSubscription = container.listen(provider, (_, next) {
        if (next.hasError && !failure.isCompleted) {
          failure.complete(next.error!);
        }
      });
      addTearDown(errorSubscription.close);
      when(
        bench.db.getAllCategories,
      ).thenThrow(StateError('journal unavailable'));
      journal.notifyUpdates({
        TableUpdate(journal.categoryDefinitions.actualTableName),
      });
      expect(await failure.future, isA<StateError>());
      when(bench.db.getAllCategories).thenAnswer((_) async => bench.categories);
      final deletionArrives = nextWhere(
        (value) => value.projection.chats.isEmpty,
      );
      await bench.store.delete('agent', id, forget: true);
      expect((await deletionArrives).projection.chats, isEmpty);
    }),
  );
  for (final enabled in [true, false]) {
    test('a scope pane opens only while query chat is enabled '
        '(enabled=$enabled)', () {
      const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-waddle');
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          queryChatEnabledProvider.overrideWithValue(enabled),
        ]),
      );
      addTearDown(container.dispose);
      final pane = container.read(queryPaneOpenProvider(scope).notifier);
      expect(pane.open, isFalse);

      pane.open = true;

      expect(pane.open, enabled);
      expect(container.read(queryPaneOpenProvider(scope)), enabled);
      expect(
        container.read(
          queryPaneOpenProvider(
            const QueryScope(kind: QueryScopeKind.task, id: 'other-task'),
          ),
        ),
        isFalse,
      );
    });
  }
}

class _NoDefaultProfile extends DefaultInferenceProfileController {
  @override
  Future<String?> build() async => null;
}

/// The writing skills of a user who has none of their own.
DocumentSkillLibrary _noSkills() {
  final configs = MockAiConfigRepository();
  when(
    () => configs.getConfigsByType(AiConfigType.skill),
  ).thenAnswer((_) async => []);
  return DocumentSkillLibrary(configs);
}
