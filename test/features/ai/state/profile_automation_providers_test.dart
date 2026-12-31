import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider, journalDbProvider;
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  test(
    'subjectProfileIdProvider names the profile that drives a subject, and '
    'none when no profile resolves',
    () async {
      final resolver = MockProfileAutomationResolver();
      when(() => resolver.resolveForSubject('task-1')).thenAnswer(
        (_) async => ResolvedProfile(
          profileId: 'profile-penguin',
          thinkingModelId: 'm-fast',
          thinkingProvider: AiTestDataFactory.createTestProvider(id: 'p1'),
        ),
      );
      when(
        () => resolver.resolveForSubject('task-2'),
      ).thenAnswer((_) async => null);
      final container = ProviderContainer(
        overrides: [
          profileAutomationResolverProvider.overrideWithValue(resolver),
        ],
      );
      addTearDown(container.dispose);

      expect(
        await container.read(subjectProfileIdProvider('task-1').future),
        'profile-penguin',
      );
      expect(
        await container.read(subjectProfileIdProvider('task-2').future),
        isNull,
      );
    },
  );

  group('Profile automation providers', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: withServiceOverrides([
          aiConfigRepositoryProvider.overrideWithValue(
            MockAiConfigRepository(),
          ),
          automationSubjectAgentLookupProvider.overrideWithValue(
            MockSubjectAgentResolver().call,
          ),
          automationTemplateLookupProvider.overrideWithValue(
            MockAgentTemplateService(),
          ),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        ]),
      );
    });

    tearDown(() => container.dispose());

    test(
      'profileResolverProvider wires the repo into a working resolver',
      () async {
        final mockAiConfigRepo = MockAiConfigRepository();
        final profile = AiTestDataFactory.createTestProfile(id: 'profile-1');
        when(
          () => mockAiConfigRepo.getConfigById('profile-1'),
        ).thenAnswer((_) async => profile);
        when(
          () => mockAiConfigRepo.getConfigsByType(AiConfigType.model),
        ).thenAnswer(
          (_) async => [
            AiTestDataFactory.createTestModel(
              id: 'model-1',
              providerModelId: profile.thinkingModelId,
              inferenceProviderId: 'provider-1',
            ),
          ],
        );
        when(() => mockAiConfigRepo.getConfigById('provider-1')).thenAnswer(
          (_) async => AiTestDataFactory.createTestProvider(id: 'provider-1'),
        );

        final scoped = ProviderContainer(
          overrides: withServiceOverrides([
            aiConfigRepositoryProvider.overrideWithValue(mockAiConfigRepo),
            automationSubjectAgentLookupProvider.overrideWithValue(
              MockSubjectAgentResolver().call,
            ),
            automationTemplateLookupProvider.overrideWithValue(
              MockAgentTemplateService(),
            ),
            domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          ]),
        );
        addTearDown(scoped.dispose);

        final resolver = scoped.read(profileResolverProvider);
        final resolved = await resolver.resolveByProfileId('profile-1');

        expect(resolved, isNotNull);
        expect(resolved!.thinkingModelId, profile.thinkingModelId);
        expect(resolved.thinkingProvider.id, 'provider-1');
        verify(() => mockAiConfigRepo.getConfigById('profile-1')).called(1);
      },
    );

    test(
      "categoryProfileLookupProvider reads the category's profile at each "
      'call, so a change to the category is seen by the next run',
      () async {
        final mockDb = MockJournalDb();
        var category = categoryMindfulness.copyWith(defaultProfileId: 'first');
        when(
          () => mockDb.getCategoryById(categoryMindfulness.id),
        ).thenAnswer((_) async => category);
        when(() => mockDb.getCategoryById('missing')).thenAnswer(
          (_) async => null,
        );
        final scoped = ProviderContainer(
          overrides: withServiceOverrides([
            journalDbProvider.overrideWithValue(mockDb),
          ]),
        );
        addTearDown(scoped.dispose);
        final lookup = scoped.read(categoryProfileLookupProvider);

        expect(await lookup(categoryMindfulness.id), 'first');
        category = category.copyWith(defaultProfileId: 'second');
        expect(await lookup(categoryMindfulness.id), 'second');
        expect(await lookup('missing'), isNull);
      },
    );

    test(
      'profileAutomationServiceProvider reports no automation when nothing '
      'is configured',
      () async {
        final mockAiConfigRepo = MockAiConfigRepository();
        final mockDb = MockJournalDb();
        final mockSubjectAgentResolver = MockSubjectAgentResolver();
        when(
          () => mockAiConfigRepo.getConfigById(any()),
        ).thenAnswer((_) async => null);
        when(
          () => mockAiConfigRepo.getConfigsByType(AiConfigType.model),
        ).thenAnswer((_) async => []);
        when(
          () => mockDb.journalEntityById(any()),
        ).thenAnswer((_) async => null);
        when(
          () => mockSubjectAgentResolver(any()),
        ).thenAnswer((_) async => null);

        final scoped = ProviderContainer(
          overrides: withServiceOverrides([
            aiConfigRepositoryProvider.overrideWithValue(mockAiConfigRepo),
            automationSubjectAgentLookupProvider.overrideWithValue(
              mockSubjectAgentResolver.call,
            ),
            automationTemplateLookupProvider.overrideWithValue(
              MockAgentTemplateService(),
            ),
            domainLoggerProvider.overrideWithValue(MockDomainLogger()),
            journalDbProvider.overrideWithValue(mockDb),
          ]),
        );
        addTearDown(scoped.dispose);

        final service = scoped.read(profileAutomationServiceProvider);
        final hasTranscription = await service.hasAutomatedSkillType(
          subjectId: 'task-1',
          skillType: SkillType.transcription,
        );

        expect(hasTranscription, isFalse);
        // The category gate denies first — an entry with no category has
        // nobody who opted in — so the agent lookup is never reached.
        verifyNever(() => mockSubjectAgentResolver('task-1'));
        verify(() => mockDb.journalEntityById('task-1')).called(1);
      },
    );
  });

  // The lookup the resolver hands to every subject kind. Reading only the
  // task variant is what left a spoken check-in with no profile to
  // transcribe through, so each kind that stores one gets its own case.
  group('subjectProfileIdOf', () {
    Metadata meta(String id) => Metadata(
      id: id,
      createdAt: DateTime(2026, 8, 14),
      updatedAt: DateTime(2026, 8, 14),
      dateFrom: DateTime(2026, 8, 14),
      dateTo: DateTime(2026, 8, 14),
    );

    test("reads a task's own profileId", () {
      expect(
        subjectProfileIdOf(
          testTask.copyWith(data: testTask.data.copyWith(profileId: 'task-p')),
        ),
        'task-p',
      );
    });

    test("reads a project's own profileId", () {
      final project = ProjectEntry(
        meta: meta('project-1'),
        data: ProjectData(
          title: 'Kitchen',
          status: ProjectStatus.active(
            id: 'p-status',
            createdAt: DateTime(2026, 8, 14),
            utcOffset: 0,
          ),
          dateFrom: DateTime(2026, 8, 14),
          dateTo: DateTime(2026, 8, 14),
          profileId: 'project-p',
        ),
      );

      expect(subjectProfileIdOf(project), 'project-p');
    });

    test("reads a relationship's own profileId", () {
      expect(
        subjectProfileIdOf(
          testRelationship.copyWith(
            data: testRelationship.data.copyWith(profileId: 'person-p'),
          ),
        ),
        'person-p',
      );
    });

    test('is null for a subject kind that stores no profile', () {
      expect(subjectProfileIdOf(testAudioEntry), isNull);
    });

    test('is null when the subject carries no profile of its own', () {
      expect(subjectProfileIdOf(testRelationship), isNull);
    });

    // A recording whose subject was deleted mid-flight must decline, not
    // crash the background transcription.
    test('is null when the entity could not be loaded', () {
      expect(subjectProfileIdOf(null), isNull);
    });
  });

  group('subjectProfileLookup via resolveForSubject', () {
    late MockJournalDb mockDb;
    late MockSubjectAgentResolver mockSubjectAgentResolver;
    late MockAiConfigRepository mockAiConfigRepo;

    setUp(() {
      mockDb = MockJournalDb();
      mockSubjectAgentResolver = MockSubjectAgentResolver();
      mockAiConfigRepo = MockAiConfigRepository();
      // Stub getConfigById so it doesn't throw on unstubbed calls.
      when(
        () => mockAiConfigRepo.getConfigById(any()),
      ).thenAnswer((_) async => null);
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          aiConfigRepositoryProvider.overrideWithValue(mockAiConfigRepo),
          automationSubjectAgentLookupProvider.overrideWithValue(
            mockSubjectAgentResolver.call,
          ),
          automationTemplateLookupProvider.overrideWithValue(
            MockAgentTemplateService(),
          ),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          journalDbProvider.overrideWithValue(mockDb),
        ]),
      );
      addTearDown(container.dispose);
      return container;
    }

    test(
      'resolveForSubject falls back to task profileId when no agent',
      () async {
        // No agent for this task — agent path returns null.
        when(
          () => mockSubjectAgentResolver('task-1'),
        ).thenAnswer((_) async => null);

        // Task has a profileId.
        when(() => mockDb.journalEntityById('task-1')).thenAnswer(
          (_) async => JournalEntity.task(
            meta: Metadata(
              id: 'task-1',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              dateFrom: DateTime(2024),
              dateTo: DateTime(2024),
            ),
            data: TaskData(
              status: taskStatusFromString(''),
              title: 'Test',
              statusHistory: [],
              dateTo: DateTime(2024),
              dateFrom: DateTime(2024),
              estimate: Duration.zero,
              profileId: 'profile-abc',
            ),
          ),
        );

        final container = createContainer();
        final resolver = container.read(profileAutomationResolverProvider);
        // resolveForSubject exercises the taskProfileLookup closure.
        // It will return null because profile-abc is not a real config,
        // but the lookup itself is executed (covering the provider lines).
        final result = await resolver.resolveForSubject('task-1');
        // The profile can't be resolved (no real AI config), so result is null.
        // But we verify the DB was queried for the task.
        verify(() => mockDb.journalEntityById('task-1')).called(1);
        expect(result, isNull);
      },
    );

    test('resolveForSubject returns null when entity is not a Task', () async {
      when(
        () => mockSubjectAgentResolver('entry-1'),
      ).thenAnswer((_) async => null);

      when(() => mockDb.journalEntityById('entry-1')).thenAnswer(
        (_) async => JournalEntity.journalEntry(
          meta: Metadata(
            id: 'entry-1',
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            dateFrom: DateTime(2024),
            dateTo: DateTime(2024),
          ),
          entryText: const EntryText(plainText: 'some text'),
        ),
      );

      final container = createContainer();
      final resolver = container.read(profileAutomationResolverProvider);
      final result = await resolver.resolveForSubject('entry-1');
      expect(result, isNull);
    });

    test('resolveForSubject returns null when task has no profileId', () async {
      when(
        () => mockSubjectAgentResolver('task-2'),
      ).thenAnswer((_) async => null);

      when(() => mockDb.journalEntityById('task-2')).thenAnswer(
        (_) async => JournalEntity.task(
          meta: Metadata(
            id: 'task-2',
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            dateFrom: DateTime(2024),
            dateTo: DateTime(2024),
          ),
          data: TaskData(
            status: taskStatusFromString(''),
            title: 'Test',
            statusHistory: [],
            dateTo: DateTime(2024),
            dateFrom: DateTime(2024),
            estimate: Duration.zero,
          ),
        ),
      );

      final container = createContainer();
      final resolver = container.read(profileAutomationResolverProvider);
      final result = await resolver.resolveForSubject('task-2');
      expect(result, isNull);
    });

    test('resolveForSubject returns null when entity not found', () async {
      when(
        () => mockSubjectAgentResolver('gone'),
      ).thenAnswer((_) async => null);

      when(() => mockDb.journalEntityById('gone')).thenAnswer(
        (_) async => null,
      );

      final container = createContainer();
      final resolver = container.read(profileAutomationResolverProvider);
      final result = await resolver.resolveForSubject('gone');
      expect(result, isNull);
    });
  });

  group('categoryProfileLookup via resolveForCategory', () {
    late MockJournalDb mockDb;
    late MockAiConfigRepository mockAiConfigRepo;

    setUp(() {
      mockDb = MockJournalDb();
      mockAiConfigRepo = MockAiConfigRepository();
      when(
        () => mockAiConfigRepo.getConfigById(any()),
      ).thenAnswer((_) async => null);
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          aiConfigRepositoryProvider.overrideWithValue(mockAiConfigRepo),
          automationSubjectAgentLookupProvider.overrideWithValue(
            MockSubjectAgentResolver().call,
          ),
          automationTemplateLookupProvider.overrideWithValue(
            MockAgentTemplateService(),
          ),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          journalDbProvider.overrideWithValue(mockDb),
        ]),
      );
      addTearDown(container.dispose);
      return container;
    }

    CategoryDefinition makeCategory({String? defaultProfileId}) {
      return CategoryDefinition(
        id: 'cat-1',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        name: 'Journal',
        vectorClock: null,
        private: false,
        active: true,
        defaultProfileId: defaultProfileId,
      );
    }

    test(
      'resolveForCategory queries the DB and forwards defaultProfileId',
      () async {
        when(
          () => mockDb.getCategoryById('cat-1'),
        ).thenAnswer((_) async => makeCategory(defaultProfileId: 'profile-x'));

        final container = createContainer();
        final resolver = container.read(profileAutomationResolverProvider);
        // The profile-x lookup returns null (mockAiConfigRepo default), so the
        // resolver returns null — but the closure ran, covering the lines.
        final result = await resolver.resolveForCategory('cat-1');

        verify(() => mockDb.getCategoryById('cat-1')).called(1);
        verify(() => mockAiConfigRepo.getConfigById('profile-x')).called(1);
        expect(result, isNull);
      },
    );

    test(
      'resolveForCategory returns null when category has no defaultProfileId',
      () async {
        when(
          () => mockDb.getCategoryById('cat-no-profile'),
        ).thenAnswer((_) async => makeCategory());

        final container = createContainer();
        final resolver = container.read(profileAutomationResolverProvider);
        final result = await resolver.resolveForCategory('cat-no-profile');

        verify(() => mockDb.getCategoryById('cat-no-profile')).called(1);
        verifyNever(() => mockAiConfigRepo.getConfigById(any()));
        expect(result, isNull);
      },
    );

    test('resolveForCategory returns null when category not found', () async {
      when(
        () => mockDb.getCategoryById('cat-missing'),
      ).thenAnswer((_) async => null);

      final container = createContainer();
      final resolver = container.read(profileAutomationResolverProvider);
      final result = await resolver.resolveForCategory('cat-missing');

      verify(() => mockDb.getCategoryById('cat-missing')).called(1);
      verifyNever(() => mockAiConfigRepo.getConfigById(any()));
      expect(result, isNull);
    });

    // The fallback walk needs the task's category, not just its profileId:
    // a task created before its category had a default profile carries no
    // profileId of its own.
    group('taskCategoryLookup via resolveAutomationFallbacks', () {
      JournalEntity taskWith({String? categoryId, String? profileId}) {
        return JournalEntity.task(
          meta: Metadata(
            id: 'task-1',
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            dateFrom: DateTime(2024),
            dateTo: DateTime(2024),
            categoryId: categoryId,
          ),
          data: TaskData(
            status: TaskStatus.open(
              id: 'status-1',
              createdAt: DateTime(2024),
              utcOffset: 0,
            ),
            title: 'Task',
            statusHistory: const [],
            dateFrom: DateTime(2024),
            dateTo: DateTime(2024),
            estimate: Duration.zero,
            profileId: profileId,
          ),
        );
      }

      test('walks the task profile and then the category default', () async {
        when(() => mockDb.journalEntityById('task-1')).thenAnswer(
          (_) async => taskWith(categoryId: 'cat-1', profileId: 'profile-task'),
        );
        when(
          () => mockDb.getCategoryById('cat-1'),
        ).thenAnswer(
          (_) async => makeCategory(defaultProfileId: 'profile-cat'),
        );

        final container = createContainer();
        final resolver = container.read(profileAutomationResolverProvider);
        // Both profile lookups return null (mockAiConfigRepo default), so the
        // walk yields nothing — what matters is which ids it reached for.
        final result = await resolver.resolveAutomationFallbacks('task-1');

        expect(result, isEmpty);
        verify(() => mockAiConfigRepo.getConfigById('profile-task')).called(1);
        verify(() => mockAiConfigRepo.getConfigById('profile-cat')).called(1);
      });

      test('reaches the category default with no task profile', () async {
        when(
          () => mockDb.journalEntityById('task-1'),
        ).thenAnswer((_) async => taskWith(categoryId: 'cat-1'));
        when(
          () => mockDb.getCategoryById('cat-1'),
        ).thenAnswer(
          (_) async => makeCategory(defaultProfileId: 'profile-cat'),
        );

        final container = createContainer();
        final resolver = container.read(profileAutomationResolverProvider);
        await resolver.resolveAutomationFallbacks('task-1');

        verify(() => mockAiConfigRepo.getConfigById('profile-cat')).called(1);
      });

      test('reads no category when the entry is missing', () async {
        when(
          () => mockDb.journalEntityById('task-gone'),
        ).thenAnswer((_) async => null);

        final container = createContainer();
        final resolver = container.read(profileAutomationResolverProvider);
        final result = await resolver.resolveAutomationFallbacks('task-gone');

        expect(result, isEmpty);
        verifyNever(() => mockDb.getCategoryById(any()));
      });
    });

    // The gate the service applies before any automation: the entry's
    // category must have automatic inference switched on.
    group('categoryAutomationLookup', () {
      JournalEntity taskEntity({String? categoryId}) {
        return JournalEntity.task(
          meta: Metadata(
            id: 'entry-1',
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            dateFrom: DateTime(2024),
            dateTo: DateTime(2024),
            categoryId: categoryId,
          ),
          data: TaskData(
            status: taskStatusFromString(''),
            title: 'Test',
            statusHistory: const [],
            dateTo: DateTime(2024),
            dateFrom: DateTime(2024),
            estimate: Duration.zero,
          ),
        );
      }

      Future<bool> lookupFor({
        required JournalEntity? entity,
        CategoryDefinition? category,
      }) async {
        when(
          () => mockDb.journalEntityById('entry-1'),
        ).thenAnswer((_) async => entity);
        when(
          () => mockDb.getCategoryById(any()),
        ).thenAnswer((_) async => category);

        final container = createContainer();
        final service = container.read(profileAutomationServiceProvider);
        // The lookup is private to the service; exercise it through the one
        // public entry point that consults it and nothing else.
        when(
          () => mockAiConfigRepo.getConfigsByType(AiConfigType.model),
        ).thenAnswer((_) async => const <AiConfig>[]);
        return service.hasAutomatedSkillType(
          subjectId: 'entry-1',
          skillType: SkillType.imageAnalysis,
        );
      }

      test('denies when the entry has no category', () async {
        final allowed = await lookupFor(
          entity: taskEntity(),
        );

        expect(allowed, isFalse);
        verifyNever(() => mockDb.getCategoryById(any()));
      });

      test('denies when the category never opted in', () async {
        final allowed = await lookupFor(
          entity: taskEntity(categoryId: 'cat-1'),
          category: makeCategory(),
        );

        expect(allowed, isFalse);
      });

      test('denies an event that waits for a yes, though its category opted '
          'in', () async {
        final allowed = await lookupFor(
          entity: testRehearsalEvent.copyWith(
            meta: testRehearsalEvent.meta.copyWith(categoryId: 'cat-1'),
            data: testRehearsalEvent.data.copyWith(
              modelConsent: EventModelConsent.asked,
            ),
          ),
          category: makeCategory(),
        );

        expect(allowed, isFalse);
        // It is not even asked.
        verifyNever(() => mockDb.getCategoryById(any()));
      });

      test('denies when the entry is missing entirely', () async {
        final allowed = await lookupFor(entity: null);

        expect(allowed, isFalse);
      });
    });

    /// Decides whether the category settings form offers the automatic-
    /// inference switch. It must answer yes for everything the switch
    /// governs — transcription, analysis and pull request summaries — or
    /// that automation would run with no visible control.
    group('categoryAutomationAvailableProvider', () {
      AiConfigInferenceProfile profileWith({required bool automated}) {
        return AiTestDataFactory.createTestProfile(id: 'profile-1').copyWith(
          skillAssignments: [
            SkillAssignment(skillId: 'skill-transcribe', automate: automated),
          ],
        );
      }

      /// The Settings default can transcribe when [available]: a selected
      /// default profile whose transcription and thinking slots resolve.
      void stubFallbackAvailable({
        required bool available,
        InferenceProviderType type = InferenceProviderType.anthropic,
      }) {
        when(
          () => mockAiConfigRepo.getConfigsByType(AiConfigType.model),
        ).thenAnswer(
          (_) async => [
            AiTestDataFactory.createTestModel(
              id: 'stt-model',
              providerModelId: 'stt-native',
              inferenceProviderId: 'provider-1',
              inputModalities: const [Modality.audio],
            ),
            AiTestDataFactory.createTestModel(
              id: 'thinking-model',
              providerModelId: 'thinking-native',
              inferenceProviderId: 'provider-1',
            ),
          ],
        );
        when(() => mockAiConfigRepo.getConfigById('provider-1')).thenAnswer(
          (_) async => AiTestDataFactory.createTestProvider(
            id: 'provider-1',
            type: type,
          ),
        );
        when(
          () => mockAiConfigRepo.getConfigById('default-profile'),
        ).thenAnswer(
          (_) async => AiTestDataFactory.createTestProfile(
            id: 'default-profile',
            thinkingModelId: 'thinking-native',
            transcriptionModelId: 'stt-native',
          ),
        );
        when(
          mockAiConfigRepo.getDefaultProfileId,
        ).thenAnswer((_) async => available ? 'default-profile' : null);
      }

      Future<bool> availableFor(String? profileId) async {
        final container = createContainer();
        return container.read(
          categoryAutomationAvailableProvider(profileId).future,
        );
      }

      test(
        'true when the selected profile carries an automated skill',
        () async {
          when(
            () => mockAiConfigRepo.getConfigById('profile-1'),
          ).thenAnswer((_) async => profileWith(automated: true));
          stubFallbackAvailable(available: false);

          expect(await availableFor('profile-1'), isTrue);
        },
      );

      // A profile whose skills are all manual still leaves the Settings
      // default, so the switch stays offered rather than silently
      // disappearing.
      test(
        'falls through to the Settings default for a manual profile',
        () async {
          when(
            () => mockAiConfigRepo.getConfigById('profile-1'),
          ).thenAnswer((_) async => profileWith(automated: false));
          stubFallbackAvailable(available: true);

          expect(await availableFor('profile-1'), isTrue);
        },
      );

      // No profile is selected on the category, but the Settings default can
      // transcribe. Hiding the switch here would strand that fallback.
      test('true from the Settings default when the category has no '
          'profile', () async {
        stubFallbackAvailable(available: true);

        expect(await availableFor(null), isTrue);
      });

      // The fallback asks the category's own profile first, so a manual
      // profile that can transcribe is automation the switch must control —
      // whatever the Settings default can do.
      test("true from the category profile's own transcription slot, even "
          'with nothing automated and no Settings default', () async {
        stubFallbackAvailable(available: false);
        when(() => mockAiConfigRepo.getConfigById('profile-1')).thenAnswer(
          (_) async => AiTestDataFactory.createTestProfile(
            id: 'profile-1',
            thinkingModelId: 'thinking-native',
            transcriptionModelId: 'stt-native',
          ),
        );

        expect(await availableFor('profile-1'), isTrue);
      });

      // The switch also governs pull request summaries, which need only the
      // profile's thinking model.
      test('true for a manual category profile that cannot transcribe: its '
          'thinking model summarises pull requests', () async {
        stubFallbackAvailable(available: false);
        when(() => mockAiConfigRepo.getConfigById('profile-1')).thenAnswer(
          (_) async => AiTestDataFactory.createTestProfile(
            id: 'profile-1',
            thinkingModelId: 'thinking-native',
          ),
        );

        expect(await availableFor('profile-1'), isTrue);
      });

      // A profile that can only transcribe is still automation to control.
      for (final asDefault in [true, false]) {
        test('true for a speech-only '
            '${asDefault ? 'Settings default' : 'category profile'}', () async {
          stubFallbackAvailable(
            available: asDefault,
            type: InferenceProviderType.tinyAsr,
          );

          expect(
            await availableFor(asDefault ? null : 'default-profile'),
            isTrue,
          );
        });
      }

      test('false when the category profile does not resolve and there is no '
          'Settings default', () async {
        stubFallbackAvailable(available: false);
        when(
          () => mockAiConfigRepo.getConfigById('profile-1'),
        ).thenAnswer((_) async => profileWith(automated: false));

        expect(await availableFor('profile-1'), isFalse);
      });

      test('false when nothing can be automated', () async {
        stubFallbackAvailable(available: false);

        expect(await availableFor(null), isFalse);
      });
    });
  });

  group('automation ports', () {
    for (final (name, provider) in [
      (
        'automationSubjectAgentLookupProvider',
        automationSubjectAgentLookupProvider,
      ),
      ('automationTemplateLookupProvider', automationTemplateLookupProvider),
    ]) {
      test('$name throws until the composition root wires it', () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final reader = container.read;

        expect(
          () => reader(provider),
          throwsA(
            isA<ProviderException>().having(
              (e) => e.exception,
              'exception',
              isA<UnimplementedError>(),
            ),
          ),
        );
      });
    }
  });
}
