import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:lotti/features/ai/helpers/profile_automation_resolver.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../agents/test_utils.dart';
import 'profile_automation_resolver_test_helpers.dart';

void main() {
  late MockTaskAgentService mockTaskAgentService;
  late MockAgentTemplateService mockTemplateService;
  late MockProfileResolver mockProfileResolver;
  late ProfileAutomationResolver resolver;

  setUpAll(() {
    registerFallbackValue(const AgentConfig());
    registerFallbackValue(makeTestTemplate());
    registerFallbackValue(makeTestTemplateVersion());
  });

  setUp(() {
    mockTaskAgentService = MockTaskAgentService();
    mockTemplateService = MockAgentTemplateService();
    mockProfileResolver = MockProfileResolver();
    resolver = ProfileAutomationResolver(
      subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
      templateService: mockTemplateService,
      profileResolver: mockProfileResolver,
      domainLogger: MockDomainLogger(),
    );
  });

  ResolvedProfile makeResolvedProfile() {
    return ResolvedProfile(
      thinkingModelId: 'models/gemini-3-flash-preview',
      thinkingProvider: testInferenceProvider(),
    );
  }

  group('ProfileAutomationResolver', () {
    test('resolves profile through full chain', () async {
      final agent = makeTestIdentity(
        config: const AgentConfig(profileId: 'profile-001'),
      );
      final template = makeTestTemplate();
      final version = makeTestTemplateVersion();
      final resolvedProfile = makeResolvedProfile();

      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-1'),
      ).thenAnswer((_) async => agent);
      when(
        () => mockTemplateService.getTemplateForAgent(agent.agentId),
      ).thenAnswer((_) async => template);
      when(
        () => mockTemplateService.getActiveVersion(template.id),
      ).thenAnswer((_) async => version);
      when(
        () => mockProfileResolver.resolve(
          agentConfig: agent.config,
          template: template,
          version: version,
        ),
      ).thenAnswer((_) async => resolvedProfile);

      final result = await resolver.resolveForSubject('task-1');

      // The profile comes back stamped with the agent that chose it, which is
      // how an AI output later names who ran it.
      expect(
        result,
        equals(
          resolvedProfile.forAgent(
            agentId: agent.agentId,
            agentName: agent.displayName,
          ),
        ),
      );
      expect(result?.agentId, agent.agentId);
      expect(result?.agentName, agent.displayName);
      verify(
        () => mockTaskAgentService.getTaskAgentForTask('task-1'),
      ).called(1);
      verify(
        () => mockTemplateService.getTemplateForAgent(agent.agentId),
      ).called(1);
      verify(
        () => mockTemplateService.getActiveVersion(template.id),
      ).called(1);
    });

    test('returns null when task has no agent and no profile lookup', () async {
      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-orphan'),
      ).thenAnswer((_) async => null);

      final result = await resolver.resolveForSubject('task-orphan');

      expect(result, isNull);
      verifyNever(
        () => mockTemplateService.getTemplateForAgent(any()),
      );
    });

    test('returns null when agent has no template', () async {
      final agent = makeTestIdentity();

      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-1'),
      ).thenAnswer((_) async => agent);
      when(
        () => mockTemplateService.getTemplateForAgent(agent.agentId),
      ).thenAnswer((_) async => null);

      final result = await resolver.resolveForSubject('task-1');

      expect(result, isNull);
      verifyNever(
        () => mockTemplateService.getActiveVersion(any()),
      );
    });

    // Goal and person agents are created without a template; their profile
    // lives in their config alone. Reading nothing for them let a category's
    // automated skill win over the profile the user gave the agent.
    group('a template-less agent', () {
      const setup = AgentInferenceSetup(
        mode: AgentInferenceSetupMode.configured,
        origin: AgentInferenceSetupOrigin.categorySnapshot,
        baseProfileId: 'mistral-eu',
      );

      void stubStandalone(AgentConfig config) {
        final agent = makeTestIdentity(config: config);
        when(
          () => mockTaskAgentService.getTaskAgentForTask('goal-1'),
        ).thenAnswer((_) async => agent);
        when(
          () => mockTemplateService.getTemplateForAgent(agent.agentId),
        ).thenAnswer((_) async => null);
      }

      test('resolves its typed setup, stamped with the agent', () async {
        final mistral = makeResolvedProfile();
        stubStandalone(const AgentConfig(inferenceSetup: setup));
        when(() => mockProfileResolver.resolveSetup(setup)).thenAnswer(
          (_) async => ResolvedAgentSetup(
            status: AgentSetupResolutionStatus.resolved,
            profile: mistral,
          ),
        );

        final result = await resolver.resolveForSubject('goal-1');

        expect(result?.thinkingModelId, mistral.thinkingModelId);
        expect(result?.agentId, kTestAgentId);
        verifyNever(() => mockTemplateService.getActiveVersion(any()));
      });

      test('resolves its legacy profileId when it has no setup', () async {
        final mistral = makeResolvedProfile();
        stubStandalone(const AgentConfig(profileId: 'mistral-eu'));
        when(
          () => mockProfileResolver.resolveByProfileId(
            'mistral-eu',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        ).thenAnswer((_) async => mistral);

        final result = await resolver.resolveForSubject('goal-1');

        expect(result?.thinkingModelId, mistral.thinkingModelId);
        expect(result?.agentId, kTestAgentId);
      });

      test('a disabled setup resolves nothing — no profile it still '
          'carries is used', () async {
        const disabled = AgentInferenceSetup(
          mode: AgentInferenceSetupMode.disabled,
          origin: AgentInferenceSetupOrigin.categorySnapshot,
          baseProfileId: 'mistral-eu',
        );
        stubStandalone(const AgentConfig(inferenceSetup: disabled));
        when(() => mockProfileResolver.resolveSetup(disabled)).thenAnswer(
          (_) async => const ResolvedAgentSetup(
            status: AgentSetupResolutionStatus.disabled,
          ),
        );

        expect(await resolver.resolveForSubject('goal-1'), isNull);
        verifyNever(
          () => mockProfileResolver.resolveByProfileId(
            any(),
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
      });
    });

    test('returns null when template has no active version', () async {
      final agent = makeTestIdentity();
      final template = makeTestTemplate();

      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-1'),
      ).thenAnswer((_) async => agent);
      when(
        () => mockTemplateService.getTemplateForAgent(agent.agentId),
      ).thenAnswer((_) async => template);
      when(
        () => mockTemplateService.getActiveVersion(template.id),
      ).thenAnswer((_) async => null);

      final result = await resolver.resolveForSubject('task-1');

      expect(result, isNull);
      verifyNever(
        () => mockProfileResolver.resolve(
          agentConfig: any(named: 'agentConfig'),
          template: any(named: 'template'),
          version: any(named: 'version'),
        ),
      );
    });

    test('returns null when profile resolver returns null', () async {
      final agent = makeTestIdentity();
      final template = makeTestTemplate();
      final version = makeTestTemplateVersion();

      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-1'),
      ).thenAnswer((_) async => agent);
      when(
        () => mockTemplateService.getTemplateForAgent(agent.agentId),
      ).thenAnswer((_) async => template);
      when(
        () => mockTemplateService.getActiveVersion(template.id),
      ).thenAnswer((_) async => version);
      when(
        () => mockProfileResolver.resolve(
          agentConfig: agent.config,
          template: template,
          version: version,
        ),
      ).thenAnswer((_) async => null);

      final result = await resolver.resolveForSubject('task-1');

      expect(result, isNull);
    });

    test('passes agent config to profile resolver', () async {
      const agentConfig = AgentConfig(profileId: 'custom-profile');
      final agent = makeTestIdentity(config: agentConfig);
      final template = makeTestTemplate(profileId: 'template-profile');
      final version = makeTestTemplateVersion(profileId: 'version-profile');
      final resolvedProfile = makeResolvedProfile();

      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-1'),
      ).thenAnswer((_) async => agent);
      when(
        () => mockTemplateService.getTemplateForAgent(agent.agentId),
      ).thenAnswer((_) async => template);
      when(
        () => mockTemplateService.getActiveVersion(template.id),
      ).thenAnswer((_) async => version);
      when(
        () => mockProfileResolver.resolve(
          agentConfig: agentConfig,
          template: template,
          version: version,
        ),
      ).thenAnswer((_) async => resolvedProfile);

      final result = await resolver.resolveForSubject('task-1');

      expect(result, isNotNull);
      // Verify the exact agentConfig was forwarded.
      verify(
        () => mockProfileResolver.resolve(
          agentConfig: agentConfig,
          template: template,
          version: version,
        ),
      ).called(1);
    });
  });

  test("the Settings default profile is the profile resolver's", () async {
    final profile = ResolvedProfile(
      thinkingModelId: 'thinking-native',
      thinkingProvider: testInferenceProvider(),
    );
    when(
      () => mockProfileResolver.resolveDefaultProfile(
        allowSpeechOnly: any(named: 'allowSpeechOnly'),
      ),
    ).thenAnswer((_) async => profile);

    expect(await resolver.resolveDefaultProfile(), same(profile));
  });

  group('task-profile fallback', () {
    late ProfileAutomationResolver resolverWithLookup;

    setUp(() {
      resolverWithLookup = ProfileAutomationResolver(
        subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
        templateService: mockTemplateService,
        profileResolver: mockProfileResolver,
        domainLogger: MockDomainLogger(),
        subjectProfileLookup: (taskId) async {
          if (taskId == 'task-with-profile') return 'inherited-profile-1';
          return null;
        },
      );
    });

    test('falls back to task profileId when no agent exists', () async {
      final resolvedProfile = makeResolvedProfile();

      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-with-profile'),
      ).thenAnswer((_) async => null);
      when(
        () => mockProfileResolver.resolveByProfileId(
          'inherited-profile-1',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).thenAnswer((_) async => resolvedProfile);

      final result = await resolverWithLookup.resolveForSubject(
        'task-with-profile',
      );

      expect(result, equals(resolvedProfile));
      verify(
        () => mockProfileResolver.resolveByProfileId(
          'inherited-profile-1',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).called(1);
    });

    test('prefers agent path over task-profile fallback', () async {
      final agent = makeTestIdentity(
        config: const AgentConfig(profileId: 'agent-profile'),
      );
      final template = makeTestTemplate();
      final version = makeTestTemplateVersion();
      final resolvedProfile = makeResolvedProfile();

      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-with-profile'),
      ).thenAnswer((_) async => agent);
      when(
        () => mockTemplateService.getTemplateForAgent(agent.agentId),
      ).thenAnswer((_) async => template);
      when(
        () => mockTemplateService.getActiveVersion(template.id),
      ).thenAnswer((_) async => version);
      when(
        () => mockProfileResolver.resolve(
          agentConfig: agent.config,
          template: template,
          version: version,
        ),
      ).thenAnswer((_) async => resolvedProfile);

      final result = await resolverWithLookup.resolveForSubject(
        'task-with-profile',
      );

      expect(result?.agentId, agent.agentId);
      // Agent path was used, not the task fallback.
      verifyNever(
        () => mockProfileResolver.resolveByProfileId(
          any(),
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      );
    });

    test('returns null when no agent and task has no profileId', () async {
      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-no-profile'),
      ).thenAnswer((_) async => null);

      final result = await resolverWithLookup.resolveForSubject(
        'task-no-profile',
      );

      expect(result, isNull);
      verifyNever(
        () => mockProfileResolver.resolveByProfileId(
          any(),
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      );
    });

    test('returns null when task profileId cannot be resolved', () async {
      when(
        () => mockTaskAgentService.getTaskAgentForTask('task-with-profile'),
      ).thenAnswer((_) async => null);
      when(
        () => mockProfileResolver.resolveByProfileId(
          'inherited-profile-1',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).thenAnswer((_) async => null);

      final result = await resolverWithLookup.resolveForSubject(
        'task-with-profile',
      );

      expect(result, isNull);
    });

    glados.Glados(
      glados.any.automationResolutionScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'matches generated agent-chain and task-fallback semantics',
      (scenario) async {
        const taskId = 'generated-task';
        const taskProfileId = 'generated-task-profile';
        final generatedTaskAgentService = MockTaskAgentService();
        final generatedTemplateService = MockAgentTemplateService();
        final generatedProfileResolver = MockProfileResolver();
        final agent = makeTestIdentity(
          agentId: 'generated-agent',
          config: const AgentConfig(profileId: 'generated-agent-profile'),
        );
        final template = makeTestTemplate(id: 'generated-template');
        final version = makeTestTemplateVersion(id: 'generated-version');
        final agentProfile = ResolvedProfile(
          thinkingModelId: 'generated-agent-model',
          thinkingProvider: testInferenceProvider(id: 'generated-agent-p'),
        );
        final taskProfile = ResolvedProfile(
          thinkingModelId: 'generated-task-model',
          thinkingProvider: testInferenceProvider(id: 'generated-task-p'),
        );
        var taskProfileLookupCount = 0;

        when(
          () => generatedTaskAgentService.getTaskAgentForTask(taskId),
        ).thenAnswer(
          (_) async => scenario.reachesTemplate ? agent : null,
        );

        if (scenario.reachesTemplate) {
          when(
            () => generatedTemplateService.getTemplateForAgent(agent.agentId),
          ).thenAnswer(
            (_) async => scenario.reachesVersion ? template : null,
          );
        }

        // A template-less agent is standalone: its own profile is asked. The
        // generated scenarios model one whose profile does not resolve, so
        // the walk still falls back to the task.
        final standalone =
            scenario.agentOutcome == GeneratedAgentResolutionOutcome.noTemplate;
        if (standalone) {
          when(
            () => generatedProfileResolver.resolveByProfileId(
              'generated-agent-profile',
              allowSpeechOnly: any(named: 'allowSpeechOnly'),
            ),
          ).thenAnswer((_) async => null);
        }

        if (scenario.reachesVersion) {
          when(
            () => generatedTemplateService.getActiveVersion(template.id),
          ).thenAnswer(
            (_) async =>
                scenario.reachesAgentProfileResolution ? version : null,
          );
        }

        if (scenario.reachesAgentProfileResolution) {
          when(
            () => generatedProfileResolver.resolve(
              agentConfig: agent.config,
              template: template,
              version: version,
            ),
          ).thenAnswer(
            (_) async => scenario.resolvesViaAgent ? agentProfile : null,
          );
        }

        if (scenario.fallsBackToTask && scenario.hasTaskProfileId) {
          when(
            () => generatedProfileResolver.resolveByProfileId(
              taskProfileId,
              allowSpeechOnly: any(named: 'allowSpeechOnly'),
            ),
          ).thenAnswer(
            (_) async => scenario.resolvesViaTask ? taskProfile : null,
          );
        }

        final generatedResolver = ProfileAutomationResolver(
          subjectAgentLookup: generatedTaskAgentService.getTaskAgentForTask,
          templateService: generatedTemplateService,
          profileResolver: generatedProfileResolver,
          domainLogger: MockDomainLogger(),
          subjectProfileLookup: (lookupTaskId) async {
            taskProfileLookupCount++;
            expect(lookupTaskId, taskId, reason: '$scenario');
            return scenario.hasTaskProfileId ? taskProfileId : null;
          },
        );

        final result = await generatedResolver.resolveForSubject(taskId);

        if (scenario.resolvesViaAgent) {
          expect(
            result,
            agentProfile.forAgent(
              agentId: agent.agentId,
              agentName: agent.displayName,
            ),
            reason: '$scenario',
          );
        } else if (scenario.resolvesViaTask) {
          // A profile the subject inherited names no agent.
          expect(result, same(taskProfile), reason: '$scenario');
          expect(result?.agentId, isNull, reason: '$scenario');
        } else {
          expect(result, isNull, reason: '$scenario');
        }

        expect(
          taskProfileLookupCount,
          scenario.fallsBackToTask ? 1 : 0,
          reason: '$scenario',
        );
        verify(
          () => generatedTaskAgentService.getTaskAgentForTask(taskId),
        ).called(1);
        if (standalone) {
          verify(
            () => generatedProfileResolver.resolveByProfileId(
              'generated-agent-profile',
              allowSpeechOnly: any(named: 'allowSpeechOnly'),
            ),
          ).called(1);
        }

        if (scenario.reachesTemplate) {
          verify(
            () => generatedTemplateService.getTemplateForAgent(agent.agentId),
          ).called(1);
        } else {
          verifyNever(
            () => generatedTemplateService.getTemplateForAgent(any()),
          );
        }

        if (scenario.reachesVersion) {
          verify(
            () => generatedTemplateService.getActiveVersion(template.id),
          ).called(1);
        } else {
          verifyNever(
            () => generatedTemplateService.getActiveVersion(any()),
          );
        }

        if (scenario.reachesAgentProfileResolution) {
          verify(
            () => generatedProfileResolver.resolve(
              agentConfig: agent.config,
              template: template,
              version: version,
            ),
          ).called(1);
        } else {
          verifyNever(
            () => generatedProfileResolver.resolve(
              agentConfig: any(named: 'agentConfig'),
              template: any(named: 'template'),
              version: any(named: 'version'),
            ),
          );
        }

        if (scenario.fallsBackToTask && scenario.hasTaskProfileId) {
          verify(
            () => generatedProfileResolver.resolveByProfileId(
              taskProfileId,
              allowSpeechOnly: any(named: 'allowSpeechOnly'),
            ),
          ).called(1);
        } else {
          verifyNever(
            () => generatedProfileResolver.resolveByProfileId(
              any(),
              allowSpeechOnly: any(named: 'allowSpeechOnly'),
            ),
          );
        }
      },
      tags: 'glados',
    );
  });

  // `resolveForSubject` answers which profile drives the task's agent. Once a
  // thinking model is picked by hand that answer is a bare model route with no
  // capability slots and no skill assignments, so automation needs the
  // profiles the task inherits as well.
  group('resolveAutomationFallbacks', () {
    ProfileAutomationResolver makeResolver({
      SubjectProfileLookup? subjectProfileLookup,
      CategoryProfileLookup? categoryProfileLookup,
      SubjectCategoryLookup? subjectCategoryLookup,
    }) {
      return ProfileAutomationResolver(
        subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
        templateService: mockTemplateService,
        profileResolver: mockProfileResolver,
        domainLogger: MockDomainLogger(),
        subjectProfileLookup: subjectProfileLookup,
        categoryProfileLookup: categoryProfileLookup,
        subjectCategoryLookup: subjectCategoryLookup,
      );
    }

    test(
      'returns the task profile before the category default',
      () async {
        final taskProfile = makeResolvedProfile();
        final categoryProfile = ResolvedProfile(
          thinkingModelId: 'category-thinking',
          thinkingProvider: testInferenceProvider(id: 'p-category'),
        );
        final fallbackResolver = makeResolver(
          subjectProfileLookup: (_) async => 'task-profile',
          subjectCategoryLookup: (_) async => 'cat-1',
          categoryProfileLookup: (categoryId) async =>
              categoryId == 'cat-1' ? 'category-profile' : null,
        );
        when(
          () => mockProfileResolver.resolveByProfileId(
            'task-profile',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        ).thenAnswer((_) async => taskProfile);
        when(
          () => mockProfileResolver.resolveByProfileId(
            'category-profile',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        ).thenAnswer((_) async => categoryProfile);

        final result = await fallbackResolver.resolveAutomationFallbacks(
          'task-1',
        );

        expect(result, [taskProfile, categoryProfile]);
        // The agent path belongs to `resolveForSubject`; the fallback walk must
        // not re-run it.
        verifyNever(() => mockTaskAgentService.getTaskAgentForTask(any()));
      },
    );

    test('resolves a shared profile id only once', () async {
      final profile = makeResolvedProfile();
      final fallbackResolver = makeResolver(
        subjectProfileLookup: (_) async => 'shared-profile',
        subjectCategoryLookup: (_) async => 'cat-1',
        categoryProfileLookup: (_) async => 'shared-profile',
      );
      when(
        () => mockProfileResolver.resolveByProfileId(
          'shared-profile',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).thenAnswer((_) async => profile);

      final result = await fallbackResolver.resolveAutomationFallbacks(
        'task-1',
      );

      expect(result, [profile]);
      verify(
        () => mockProfileResolver.resolveByProfileId(
          'shared-profile',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).called(1);
    });

    // A task created before its category had a default profile carries no
    // `profileId` of its own — the category is the only thing left that can
    // supply the capability.
    test(
      'falls through to the category when the task has no profile',
      () async {
        final categoryProfile = makeResolvedProfile();
        final fallbackResolver = makeResolver(
          subjectProfileLookup: (_) async => null,
          subjectCategoryLookup: (_) async => 'cat-1',
          categoryProfileLookup: (_) async => 'category-profile',
        );
        when(
          () => mockProfileResolver.resolveByProfileId(
            'category-profile',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        ).thenAnswer((_) async => categoryProfile);

        final result = await fallbackResolver.resolveAutomationFallbacks(
          'task-1',
        );

        expect(result, [categoryProfile]);
      },
    );

    // A deleted or broken profile must not hide the one behind it.
    test(
      'skips a candidate that cannot be resolved and keeps walking',
      () async {
        final categoryProfile = makeResolvedProfile();
        final fallbackResolver = makeResolver(
          subjectProfileLookup: (_) async => 'deleted-profile',
          subjectCategoryLookup: (_) async => 'cat-1',
          categoryProfileLookup: (_) async => 'category-profile',
        );
        when(
          () => mockProfileResolver.resolveByProfileId(
            'deleted-profile',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        ).thenAnswer((_) async => null);
        when(
          () => mockProfileResolver.resolveByProfileId(
            'category-profile',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        ).thenAnswer((_) async => categoryProfile);

        final result = await fallbackResolver.resolveAutomationFallbacks(
          'task-1',
        );

        expect(result, [categoryProfile]);
      },
    );

    test('returns nothing when the entry has no category', () async {
      final fallbackResolver = makeResolver(
        subjectProfileLookup: (_) async => null,
        subjectCategoryLookup: (_) async => null,
        categoryProfileLookup: (_) async =>
            fail('category profile must not be read without a category'),
      );

      final result = await fallbackResolver.resolveAutomationFallbacks(
        'task-1',
      );

      expect(result, isEmpty);
    });

    test('returns nothing when no lookups are wired', () async {
      final result = await resolver.resolveAutomationFallbacks('task-1');

      expect(result, isEmpty);
      verifyNever(
        () => mockProfileResolver.resolveByProfileId(
          any(),
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      );
    });
  });

  // The rule Goals and People recordings both transcribe by: the category's
  // profile, else the Settings default — whichever owns a transcription slot.
  group('resolveTranscriptionProfile', () {
    ResolvedProfile transcribing(String id, {bool model = true}) =>
        ResolvedProfile(
          profileId: id,
          thinkingModelId: 'thinking-$id',
          thinkingProvider: testInferenceProvider(),
          transcriptionModelId: model ? 'transcription-$id' : null,
          transcriptionProvider: testInferenceProvider(id: 'audio-$id'),
        );

    late List<String> logged;
    late MockDomainLogger logger;
    setUp(() {
      logged = [];
      logger = MockDomainLogger();
      when(
        () => logger.log(any(), any(), subDomain: any(named: 'subDomain')),
      ).thenAnswer((call) {
        if (call.namedArguments[#subDomain] == 'ProfileAutomationResolver') {
          logged.add(call.positionalArguments[1] as String);
        }
      });
    });

    ProfileAutomationResolver withCategories({
      Map<String, String> categoryProfiles = const {},
      Map<String, String> subjectProfiles = const {},
      SubjectCategoryLookup? subjectCategoryLookup,
    }) => ProfileAutomationResolver(
      subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
      templateService: mockTemplateService,
      profileResolver: mockProfileResolver,
      domainLogger: logger,
      subjectProfileLookup: (subjectId) async => subjectProfiles[subjectId],
      categoryProfileLookup: (categoryId) async => categoryProfiles[categoryId],
      subjectCategoryLookup: subjectCategoryLookup,
    );

    /// Gives [subjectId] a template-less agent (a goal's or a person's) whose
    /// user picked [profileId] in its setup sheet: a configured setup of
    /// `user` origin naming it, mirrored into the legacy field.
    void stubAgent(
      String subjectId, {
      String? profileId,
      AgentInferenceSetupOrigin origin = AgentInferenceSetupOrigin.user,
    }) {
      final agent = makeTestIdentity(
        agentId: 'agent-$subjectId',
        config: AgentConfig(
          profileId: profileId,
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: origin,
            baseProfileId: profileId,
          ),
        ),
      );
      when(
        () => mockTaskAgentService.getTaskAgentForTask(subjectId),
      ).thenAnswer((_) async => agent);
    }

    void stubNoAgent(String subjectId) => when(
      () => mockTaskAgentService.getTaskAgentForTask(subjectId),
    ).thenAnswer((_) async => null);

    void stubDefault(ResolvedProfile? profile) => when(
      () => mockProfileResolver.resolveDefaultProfile(
        allowSpeechOnly: any(named: 'allowSpeechOnly'),
      ),
    ).thenAnswer((_) async => profile);

    void stubProfile(String id, ResolvedProfile? profile) => when(
      () => mockProfileResolver.resolveByProfileId(
        id,
        allowSpeechOnly: any(named: 'allowSpeechOnly'),
      ),
    ).thenAnswer((_) async => profile);

    test('a profile that can only transcribe does, and drives no agent or '
        'other automation', () async {
      final configs = MockAiConfigRepository();
      when(() => configs.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => [
          testAiModel(id: 'speech-row', inferenceProviderId: 'speech'),
        ],
      );
      when(() => configs.getConfigById('speech')).thenAnswer(
        (_) async => testInferenceProvider(
          id: 'speech',
          inferenceProviderType: InferenceProviderType.tinyAsr,
        ),
      );
      when(() => configs.getConfigById('speech-only')).thenAnswer(
        (_) async => testInferenceProfile(
          id: 'speech-only',
          thinkingModelId: 'speech-row',
          transcriptionModelId: 'speech-row',
        ),
      );
      when(
        configs.getDefaultProfileId,
      ).thenAnswer((_) async => 'speech-only');
      stubNoAgent('task-1');
      final speechResolver = ProfileAutomationResolver(
        subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
        templateService: mockTemplateService,
        profileResolver: ProfileResolver(
          aiConfigRepository: configs,
          domainLogger: MockDomainLogger(),
        ),
        domainLogger: MockDomainLogger(),
        subjectProfileLookup: (_) async => 'speech-only',
        categoryProfileLookup: (_) async => 'speech-only',
      );

      for (final transcribing in [
        await speechResolver.resolveTranscriptionProfile(categoryId: 'work'),
        // Through the Settings default.
        await speechResolver.resolveTranscriptionProfile(),
        (await speechResolver.resolveAutomationFallbacks('task-1')).single,
      ]) {
        expect(transcribing?.profileId, 'speech-only');
      }
      expect(await speechResolver.resolveForSubject('task-1'), isNull);
      expect(await speechResolver.resolveForCategory('work'), isNull);
      expect(await speechResolver.resolveDefaultProfile(), isNull);
    });

    test(
      "the category's profile wins, and the default is never asked",
      () async {
        final category = transcribing('people-profile');
        stubProfile('people-profile', category);
        stubDefault(transcribing('default'));

        final result = await withCategories(
          categoryProfiles: {'people': 'people-profile'},
        ).resolveTranscriptionProfile(categoryId: 'people');

        expect(result, same(category));
        verifyNever(
          () => mockProfileResolver.resolveDefaultProfile(
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
        // Silent: render-time probes ask this on every rebuild.
        expect(logged, isEmpty);
      },
    );

    test(
      'a category profile that names no transcription model falls to the '
      'Settings default',
      () async {
        final fallback = transcribing('default');
        stubProfile('goals-profile', transcribing('goals', model: false));
        stubDefault(fallback);

        final result = await withCategories(
          categoryProfiles: {'goals': 'goals-profile'},
        ).resolveTranscriptionProfile(categoryId: 'goals');

        expect(result, same(fallback));
        expect(logged, isEmpty);
      },
    );

    test(
      'a category without a profile, and no category at all, both fall to '
      'the Settings default',
      () async {
        final fallback = transcribing('default');
        stubDefault(fallback);
        final resolver = withCategories();

        expect(
          await resolver.resolveTranscriptionProfile(categoryId: 'bare'),
          same(fallback),
        );
        expect(await resolver.resolveTranscriptionProfile(), same(fallback));
        verifyNever(
          () => mockProfileResolver.resolveByProfileId(
            any(),
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
      },
    );

    for (final missing in ['profile', 'model', 'provider']) {
      test(
        'nothing transcribes when the default has no $missing',
        () async {
          stubDefault(switch (missing) {
            'profile' => null,
            'model' => transcribing('default', model: false),
            _ => ResolvedProfile(
              thinkingModelId: 'thinking',
              thinkingProvider: testInferenceProvider(),
              transcriptionModelId: 'transcription',
            ),
          });

          expect(await withCategories().resolveTranscriptionProfile(), isNull);
          expect(logged, isEmpty);
        },
      );
    }

    // The regression: a goal agent assigned a Mistral profile transcribed on
    // the category's or the Settings default's model, because the agent was
    // never asked.
    test(
      "the subject's agent profile wins over its category and the default, "
      'which are never resolved',
      () async {
        final agentProfile = transcribing('mistral');
        stubAgent('goal-1', profileId: 'mistral');
        stubProfile('mistral', agentProfile);
        stubProfile('category-profile', transcribing('category-profile'));
        stubDefault(transcribing('default'));

        final result = await withCategories(
          categoryProfiles: {'goals': 'category-profile'},
        ).resolveTranscriptionProfile(subjectId: 'goal-1', categoryId: 'goals');

        expect(result, same(agentProfile));
        verifyNever(
          () => mockProfileResolver.resolveByProfileId(
            'category-profile',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
        verifyNever(
          () => mockProfileResolver.resolveDefaultProfile(
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
        expect(logged, isEmpty);
      },
    );

    test(
      'a disabled setup is not an assignment: the profile it still carries '
      "is passed over for the subject's category",
      () async {
        final category = transcribing('goals-profile');
        when(
          () => mockTaskAgentService.getTaskAgentForTask('goal-1'),
        ).thenAnswer(
          (_) async => makeTestIdentity(
            config: const AgentConfig(
              profileId: 'mistral',
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.disabled,
                origin: AgentInferenceSetupOrigin.categorySnapshot,
                baseProfileId: 'mistral',
              ),
            ),
          ),
        );
        stubProfile('goals-profile', category);

        final result = await withCategories(
          categoryProfiles: {'goals': 'goals-profile'},
        ).resolveTranscriptionProfile(subjectId: 'goal-1', categoryId: 'goals');

        expect(result, same(category));
        verifyNever(
          () => mockProfileResolver.resolveByProfileId(
            'mistral',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
      },
    );

    test(
      'an agent from an older client — no setup — is asked by its legacy '
      'profileId, else its template, and needs no template for the first',
      () async {
        final legacy = transcribing('legacy');
        final fromTemplate = transcribing('template-profile');
        final legacyAgent = makeTestIdentity(
          agentId: 'legacy-agent',
          config: const AgentConfig(profileId: 'legacy'),
        );
        final templated = makeTestIdentity(agentId: 'templated-agent');
        final template = makeTestTemplate(profileId: 'template-profile');
        when(
          () => mockTaskAgentService.getTaskAgentForTask('goal-1'),
        ).thenAnswer((_) async => legacyAgent);
        when(
          () => mockTaskAgentService.getTaskAgentForTask('goal-2'),
        ).thenAnswer((_) async => templated);
        when(
          () => mockTemplateService.getTemplateForAgent('templated-agent'),
        ).thenAnswer((_) async => template);
        when(
          () => mockTemplateService.getActiveVersion(template.id),
        ).thenAnswer((_) async => makeTestTemplateVersion());
        stubProfile('legacy', legacy);
        stubProfile('template-profile', fromTemplate);
        final rule = withCategories();

        expect(
          await rule.resolveTranscriptionProfile(subjectId: 'goal-1'),
          same(legacy),
        );
        verifyNever(
          () => mockTemplateService.getTemplateForAgent('legacy-agent'),
        );
        expect(
          await rule.resolveTranscriptionProfile(subjectId: 'goal-2'),
          same(fromTemplate),
        );
      },
    );

    test(
      "an agent profile that cannot transcribe falls to the subject's own "
      'profile',
      () async {
        final own = transcribing('person-profile');
        stubAgent('person-1', profileId: 'thinking-only');
        stubProfile('thinking-only', transcribing('thinking', model: false));
        stubProfile('person-profile', own);
        stubDefault(transcribing('default'));

        final result = await withCategories(
          subjectProfiles: {'person-1': 'person-profile'},
        ).resolveTranscriptionProfile(subjectId: 'person-1');

        expect(result, same(own));
        verifyNever(
          () => mockProfileResolver.resolveDefaultProfile(
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
      },
    );

    test(
      "a subject with no agent and no profile takes its own category's "
      'profile when no category is passed',
      () async {
        final category = transcribing('goals-profile');
        stubNoAgent('goal-1');
        stubProfile('goals-profile', category);
        stubDefault(transcribing('default'));

        final result = await withCategories(
          categoryProfiles: {'goals': 'goals-profile'},
          subjectCategoryLookup: (subjectId) async =>
              subjectId == 'goal-1' ? 'goals' : null,
        ).resolveTranscriptionProfile(subjectId: 'goal-1');

        expect(result, same(category));
      },
    );

    test(
      "a passed category — the recording's — outranks the subject's",
      () async {
        final recording = transcribing('recording-profile');
        stubNoAgent('goal-1');
        stubProfile('recording-profile', recording);

        final result =
            await withCategories(
              categoryProfiles: {
                'goals': 'goals-profile',
                'filed': 'recording-profile',
              },
              subjectCategoryLookup: (_) async => 'goals',
            ).resolveTranscriptionProfile(
              subjectId: 'goal-1',
              categoryId: 'filed',
            );

        expect(result, same(recording));
        verifyNever(
          () => mockProfileResolver.resolveByProfileId(
            'goals-profile',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        );
      },
    );

    test(
      'a profile reached through several tiers is resolved once, then the '
      'default is asked',
      () async {
        final fallback = transcribing('default');
        stubAgent('goal-1', profileId: 'shared');
        stubProfile('shared', transcribing('shared', model: false));
        stubDefault(fallback);

        final result = await withCategories(
          categoryProfiles: {'goals': 'shared'},
          subjectProfiles: {'goal-1': 'shared'},
        ).resolveTranscriptionProfile(subjectId: 'goal-1', categoryId: 'goals');

        expect(result, same(fallback));
        verify(
          () => mockProfileResolver.resolveByProfileId(
            'shared',
            allowSpeechOnly: any(named: 'allowSpeechOnly'),
          ),
        ).called(1);
      },
    );

    // People check-ins have always transcribed through the Settings default
    // when the person could not be read; the subject tiers must not throw
    // that away.
    test(
      'subject reads that throw pass their tier over, and the category and '
      'the Settings default still answer',
      () async {
        final fallback = transcribing('default');
        final category = transcribing('goals-profile');
        when(
          () => mockTaskAgentService.getTaskAgentForTask('goal-1'),
        ).thenAnswer((_) async => throw StateError('agents closed'));
        stubProfile('goals-profile', category);
        stubDefault(fallback);
        final broken = ProfileAutomationResolver(
          subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
          templateService: mockTemplateService,
          profileResolver: mockProfileResolver,
          domainLogger: logger,
          subjectProfileLookup: (_) async => throw StateError('journal closed'),
          categoryProfileLookup: (categoryId) async =>
              categoryId == 'goals' ? 'goals-profile' : null,
          subjectCategoryLookup: (_) async =>
              throw StateError('journal closed'),
        );

        expect(
          await broken.resolveTranscriptionProfile(
            subjectId: 'goal-1',
            categoryId: 'goals',
          ),
          same(category),
        );
        expect(
          await broken.resolveTranscriptionProfile(subjectId: 'goal-1'),
          same(fallback),
        );
        // agent + own profile on both calls, the category read on the second.
        verify(
          () => logger.error(
            LogDomain.ai,
            any<Object>(that: isA<StateError>()),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'ProfileAutomationResolver',
            message: any(named: 'message'),
          ),
        ).called(5);
      },
    );

    test('categoryOfSubject reads the wired lookup, and is null without '
        'one', () async {
      final wired = withCategories(
        subjectCategoryLookup: (subjectId) async =>
            subjectId == 'goal-1' ? 'goals' : null,
      );

      expect(await wired.categoryOfSubject('goal-1'), 'goals');
      expect(await wired.categoryOfSubject('other'), isNull);
      expect(await resolver.categoryOfSubject('goal-1'), isNull);
    });
  });

  // The resolution end to end over a real config store: what a device with a
  // Settings default and one categorised profile actually resolves to.
  group('resolveTranscriptionProfile over real configs', () {
    late AiConfigDb configDb;
    late ProfileAutomationResolver realResolver;
    final created = DateTime(2026, 8);

    Future<void> save(AiConfig config) => configDb.saveConfig(config);

    setUp(() async {
      configDb = AiConfigDb(inMemoryDatabase: true);
      final settingsDb = SettingsDb(inMemoryDatabase: true);
      addTearDown(configDb.close);
      final repo = AiConfigRepository(configDb, settingsDb: settingsDb);
      for (final provider in [
        ('mistral', InferenceProviderType.mistral),
        ('melious', InferenceProviderType.melious),
      ]) {
        await save(
          AiConfig.inferenceProvider(
            id: provider.$1,
            name: provider.$1,
            baseUrl: 'https://example.test',
            apiKey: 'test-key',
            createdAt: created,
            inferenceProviderType: provider.$2,
          ),
        );
      }
      for (final model in [
        ('voxtral-mini-latest', 'Voxtral Mini Transcribe', 'mistral'),
        ('whisper-large-v3', 'Whisper large v3', 'melious'),
        ('mistral-small-latest', 'Mistral Small', 'mistral'),
      ]) {
        await save(
          AiConfig.model(
            id: model.$1,
            name: model.$2,
            providerModelId: model.$1,
            inferenceProviderId: model.$3,
            createdAt: created,
            inputModalities: const [Modality.audio, Modality.text],
            outputModalities: const [Modality.text],
            isReasoningModel: false,
          ),
        );
      }
      for (final profile in [
        ('default-profile', 'voxtral-mini-latest'),
        ('family-profile', 'whisper-large-v3'),
      ]) {
        await save(
          AiConfig.inferenceProfile(
            id: profile.$1,
            name: profile.$1,
            thinkingModelId: 'mistral-small-latest',
            transcriptionModelId: profile.$2,
            createdAt: created,
          ),
        );
      }
      await settingsDb.saveSettingsItem(
        AiConfigRepository.defaultProfileSettingsKey,
        'default-profile',
      );
      realResolver = ProfileAutomationResolver(
        subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
        templateService: mockTemplateService,
        profileResolver: ProfileResolver(
          aiConfigRepository: repo,
          domainLogger: MockDomainLogger(),
        ),
        domainLogger: MockDomainLogger(),
        categoryProfileLookup: (categoryId) async => switch (categoryId) {
          'family' => 'family-profile',
          _ => null,
        },
      );
    });

    test(
      'a goal or person in no category transcribes with the Settings '
      "default's model",
      () async {
        final profile = await realResolver.resolveTranscriptionProfile();

        expect(profile!.profileId, 'default-profile');
        expect(profile.transcriptionModel!.name, 'Voxtral Mini Transcribe');
        expect(profile.transcriptionProvider!.id, 'mistral');
      },
    );

    test(
      "one in a category with no profile still gets the default's model",
      () async {
        final profile = await realResolver.resolveTranscriptionProfile(
          categoryId: 'work',
        );

        expect(profile!.transcriptionModel!.name, 'Voxtral Mini Transcribe');
      },
    );

    test(
      "one in a category with a profile gets that profile's model",
      () async {
        final profile = await realResolver.resolveTranscriptionProfile(
          categoryId: 'family',
        );

        expect(profile!.profileId, 'family-profile');
        expect(profile.transcriptionModel!.name, 'Whisper large v3');
        expect(profile.transcriptionProvider!.id, 'melious');
      },
    );

    test(
      "an agent created with a copy of its category's Whisper profile "
      'transcribes with Voxtral once the category names Voxtral',
      () async {
        // As `RelationshipAgentService` created it while the family
        // category still named the Whisper profile.
        final agent = makeTestIdentity(
          agentId: 'person-agent',
          config: const AgentConfig(
            profileId: 'family-profile',
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.categorySnapshot,
              baseProfileId: 'family-profile',
              originEntityId: 'family',
            ),
          ),
        );
        when(
          () => mockTaskAgentService.getTaskAgentForTask('person'),
        ).thenAnswer((_) async => agent);
        when(
          () => mockTemplateService.getTemplateForAgent('person-agent'),
        ).thenAnswer((_) async => null);
        final familyNowNamesVoxtral = ProfileAutomationResolver(
          subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
          templateService: mockTemplateService,
          profileResolver: ProfileResolver(
            aiConfigRepository: AiConfigRepository(configDb),
            domainLogger: MockDomainLogger(),
          ),
          domainLogger: MockDomainLogger(),
          categoryProfileLookup: (categoryId) async =>
              categoryId == 'family' ? 'default-profile' : null,
        );

        final profile = await familyNowNamesVoxtral.resolveTranscriptionProfile(
          subjectId: 'person',
          categoryId: 'family',
        );

        expect(profile!.transcriptionModel!.name, 'Voxtral Mini Transcribe');
        expect(profile.transcriptionProvider!.id, 'mistral');
      },
    );

    group('a goal whose agent is assigned the Voxtral profile', () {
      setUp(() {
        // No template, and the profile the user picked in the agent's setup
        // sheet in a configured setup alone.
        final agent = makeTestIdentity(
          agentId: 'goal-agent',
          config: const AgentConfig(
            profileId: 'default-profile',
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.user,
              baseProfileId: 'default-profile',
            ),
          ),
        );
        when(
          () => mockTaskAgentService.getTaskAgentForTask('goal-entry'),
        ).thenAnswer((_) async => agent);
        when(
          () => mockTemplateService.getTemplateForAgent('goal-agent'),
        ).thenAnswer((_) async => null);
      });

      test(
        'transcribes with Voxtral although its category names Whisper',
        () async {
          final profile = await realResolver.resolveTranscriptionProfile(
            subjectId: 'goal-entry',
            categoryId: 'family',
          );

          expect(profile!.transcriptionModel!.name, 'Voxtral Mini Transcribe');
          expect(profile.transcriptionProvider!.id, 'mistral');
        },
      );

      test(
        'transcribes with Voxtral although the Settings default names '
        'Whisper',
        () async {
          final settingsDb = SettingsDb(inMemoryDatabase: true);
          addTearDown(settingsDb.close);
          await settingsDb.saveSettingsItem(
            AiConfigRepository.defaultProfileSettingsKey,
            'family-profile',
          );
          final whisperDefault = ProfileAutomationResolver(
            subjectAgentLookup: mockTaskAgentService.getTaskAgentForTask,
            templateService: mockTemplateService,
            profileResolver: ProfileResolver(
              aiConfigRepository: AiConfigRepository(
                configDb,
                settingsDb: settingsDb,
              ),
              domainLogger: MockDomainLogger(),
            ),
            domainLogger: MockDomainLogger(),
          );

          // The device default alone would pick Whisper…
          expect(
            (await whisperDefault.resolveTranscriptionProfile())!
                .transcriptionModel!
                .name,
            'Whisper large v3',
          );
          // …but a check-in about the goal goes through its agent's profile.
          final profile = await whisperDefault.resolveTranscriptionProfile(
            subjectId: 'goal-entry',
          );
          expect(profile!.transcriptionModel!.name, 'Voxtral Mini Transcribe');
        },
      );
    });
  });
}
