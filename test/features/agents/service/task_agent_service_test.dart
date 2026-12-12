import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agent_wake_cadence.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/category_snapshot_setup.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../agent_test_device.dart';
import '../test_utils.dart';

class _PostCommitFailingAgentSyncService extends MockAgentSyncService {
  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) async {
    await action();
    throw StateError('outbox flush failed after commit');
  }
}

enum _GeneratedTaskTemplateSlot {
  explicitValid,
  explicitDeleted,
  explicitMissing,
  explicitWrongType,
  defaultFirst,
  defaultLaura,
  defaultNone,
}

enum _GeneratedTaskStateSlot { present, missing }

enum _GeneratedTaskDisplaySlot { defaultName, customName }

enum _GeneratedTaskProfileSlot { none, profile }

enum _GeneratedTaskCategorySlot { empty, single, pair }

class _GeneratedTaskAgentCreateScenario {
  const new({
    required this.templateSlot,
    required this.duplicateExists,
    required this.stateSlot,
    required this.awaitContent,
    required this.displaySlot,
    required this.profileSlot,
    required this.categorySlot,
  });

  final _GeneratedTaskTemplateSlot templateSlot;
  final bool duplicateExists;
  final _GeneratedTaskStateSlot stateSlot;
  final bool awaitContent;
  final _GeneratedTaskDisplaySlot displaySlot;
  final _GeneratedTaskProfileSlot profileSlot;
  final _GeneratedTaskCategorySlot categorySlot;

  bool get usesExplicitTemplate {
    return switch (templateSlot) {
      _GeneratedTaskTemplateSlot.explicitValid ||
      _GeneratedTaskTemplateSlot.explicitDeleted ||
      _GeneratedTaskTemplateSlot.explicitMissing ||
      _GeneratedTaskTemplateSlot.explicitWrongType => true,
      _GeneratedTaskTemplateSlot.defaultFirst ||
      _GeneratedTaskTemplateSlot.defaultLaura ||
      _GeneratedTaskTemplateSlot.defaultNone => false,
    };
  }

  bool get templateIsValid {
    return switch (templateSlot) {
      _GeneratedTaskTemplateSlot.explicitValid ||
      _GeneratedTaskTemplateSlot.defaultFirst ||
      _GeneratedTaskTemplateSlot.defaultLaura => true,
      _GeneratedTaskTemplateSlot.explicitDeleted ||
      _GeneratedTaskTemplateSlot.explicitMissing ||
      _GeneratedTaskTemplateSlot.explicitWrongType ||
      _GeneratedTaskTemplateSlot.defaultNone => false,
    };
  }

  bool get stateExists => stateSlot == _GeneratedTaskStateSlot.present;

  bool get shouldCreateAgent => templateIsValid && !duplicateExists;

  bool get shouldSucceed => shouldCreateAgent && stateExists;

  String? get inputTemplateId {
    return switch (templateSlot) {
      _GeneratedTaskTemplateSlot.explicitValid => kTestTemplateId,
      _GeneratedTaskTemplateSlot.explicitDeleted =>
        'generated-deleted-template',
      _GeneratedTaskTemplateSlot.explicitMissing =>
        'generated-missing-template',
      _GeneratedTaskTemplateSlot.explicitWrongType =>
        'generated-version-template',
      _GeneratedTaskTemplateSlot.defaultFirst ||
      _GeneratedTaskTemplateSlot.defaultLaura ||
      _GeneratedTaskTemplateSlot.defaultNone => null,
    };
  }

  String? get resolvedTemplateId {
    return switch (templateSlot) {
      _GeneratedTaskTemplateSlot.explicitValid => kTestTemplateId,
      _GeneratedTaskTemplateSlot.explicitDeleted =>
        'generated-deleted-template',
      _GeneratedTaskTemplateSlot.explicitMissing =>
        'generated-missing-template',
      _GeneratedTaskTemplateSlot.explicitWrongType =>
        'generated-version-template',
      _GeneratedTaskTemplateSlot.defaultFirst => 'generated-default-template',
      _GeneratedTaskTemplateSlot.defaultLaura => lauraTemplateId,
      _GeneratedTaskTemplateSlot.defaultNone => null,
    };
  }

  String? get displayName {
    return switch (displaySlot) {
      _GeneratedTaskDisplaySlot.defaultName => null,
      _GeneratedTaskDisplaySlot.customName => 'Generated Task Agent',
    };
  }

  String get expectedDisplayName => displayName ?? 'Task Agent';

  String? get profileId {
    return switch (profileSlot) {
      _GeneratedTaskProfileSlot.none => null,
      _GeneratedTaskProfileSlot.profile => 'generated-profile',
    };
  }

  Set<String> get allowedCategoryIds {
    return switch (categorySlot) {
      _GeneratedTaskCategorySlot.empty => const <String>{},
      _GeneratedTaskCategorySlot.single => {'generated-cat-1'},
      _GeneratedTaskCategorySlot.pair => {'generated-cat-1', 'generated-cat-2'},
    };
  }

  @override
  String toString() {
    return '_GeneratedTaskAgentCreateScenario('
        'templateSlot: $templateSlot, duplicateExists: $duplicateExists, '
        'stateSlot: $stateSlot, awaitContent: $awaitContent, '
        'displaySlot: $displaySlot, profileSlot: $profileSlot, '
        'categorySlot: $categorySlot)';
  }
}

extension _AnyGeneratedTaskAgentServiceScenario on glados.Any {
  glados.Generator<_GeneratedTaskTemplateSlot> get taskTemplateSlot =>
      glados.any.choose(_GeneratedTaskTemplateSlot.values);

  glados.Generator<_GeneratedTaskStateSlot> get taskStateSlot =>
      glados.any.choose(_GeneratedTaskStateSlot.values);

  glados.Generator<_GeneratedTaskDisplaySlot> get taskDisplaySlot =>
      glados.any.choose(_GeneratedTaskDisplaySlot.values);

  glados.Generator<_GeneratedTaskProfileSlot> get taskProfileSlot =>
      glados.any.choose(_GeneratedTaskProfileSlot.values);

  glados.Generator<_GeneratedTaskCategorySlot> get taskCategorySlot =>
      glados.any.choose(_GeneratedTaskCategorySlot.values);

  glados.Generator<_GeneratedTaskAgentCreateScenario>
  get taskAgentCreateScenario => glados.any.combine7(
    taskTemplateSlot,
    glados.any.bool,
    taskStateSlot,
    glados.any.bool,
    taskDisplaySlot,
    taskProfileSlot,
    taskCategorySlot,
    (
      _GeneratedTaskTemplateSlot templateSlot,
      bool duplicateExists,
      _GeneratedTaskStateSlot stateSlot,
      bool awaitContent,
      _GeneratedTaskDisplaySlot displaySlot,
      _GeneratedTaskProfileSlot profileSlot,
      _GeneratedTaskCategorySlot categorySlot,
    ) => _GeneratedTaskAgentCreateScenario(
      templateSlot: templateSlot,
      duplicateExists: duplicateExists,
      stateSlot: stateSlot,
      awaitContent: awaitContent,
      displaySlot: displaySlot,
      profileSlot: profileSlot,
      categorySlot: categorySlot,
    ),
  );
}

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentService mockAgentService;
  late MockAgentRepository mockRepository;
  late MockWakeOrchestrator mockOrchestrator;
  late MockAgentSyncService mockSyncService;
  late MockUpdateNotifications mockUpdateNotifications;
  late TaskAgentService service;

  /// Project agents the service asked to arm, or to consume, update slots.
  final armedAgentIds = <String>[];
  final consumedAgentIds = <String>[];

  /// Task agents the service asked to arm a due-date wake for.
  final dueDateArmedAgentIds = <String>[];

  Future<void> recordArm(String agentId) async => armedAgentIds.add(agentId);
  Future<void> recordConsume(String agentId) async =>
      consumedAgentIds.add(agentId);

  AgentIdentityEntity makeIdentity({
    String agentId = 'agent-1',
    String kind = 'task_agent',
    String displayName = 'Task Agent',
    AgentLifecycle lifecycle = AgentLifecycle.active,
    AgentConfig config = const AgentConfig(),
  }) {
    return makeTestIdentity(
      id: agentId,
      agentId: agentId,
      kind: kind,
      displayName: displayName,
      lifecycle: lifecycle,
      currentStateId: 'state-$agentId',
      config: config,
    );
  }

  AgentStateEntity makeState({
    String id = 'state-agent-1',
    String agentId = 'agent-1',
    String? activeTaskId,
  }) {
    return makeTestState(
      id: id,
      agentId: agentId,
      revision: 0,
      slots: AgentSlots(activeTaskId: activeTaskId),
    );
  }

  setUp(() {
    armedAgentIds.clear();
    consumedAgentIds.clear();
    dueDateArmedAgentIds.clear();
    mockAgentService = MockAgentService();
    mockRepository = MockAgentRepository();
    mockOrchestrator = MockWakeOrchestrator();
    mockSyncService = MockAgentSyncService();

    // Stub syncService write methods
    when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {});
    when(() => mockSyncService.upsertLink(any())).thenAnswer((_) async {});
    when(() => mockRepository.upsertEntity(any())).thenAnswer((_) async {});
    when(
      () => mockOrchestrator.disableAutomaticUpdatesRuntime(any()),
    ).thenReturn(null);
    when(
      () => mockOrchestrator.enableAutomaticUpdatesRuntime(any()),
    ).thenReturn(null);
    // Returns the wake's run key, so an unstubbed call fails on the null
    // return rather than on the verification.
    when(
      () => mockOrchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
        supersede: any(named: 'supersede'),
        initiator: any(named: 'initiator'),
      ),
    ).thenReturn('run-key');

    // Stub template existence for all tests that provide kTestTemplateId.
    when(
      () => mockRepository.getEntity(kTestTemplateId),
    ).thenAnswer((_) async => makeTestTemplate());
    when(
      () => mockRepository.getAgentStatesByAgentIds(any()),
    ).thenAnswer((_) async => const {});
    when(
      mockRepository.getTaskIdsWithSeveralAgentLinks,
    ).thenAnswer((_) async => const <String>{});
    when(
      () => mockRepository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => mockRepository.getLinksFrom(
        any(),
        type: AgentLinkTypes.agentProject,
      ),
    ).thenAnswer((_) async => []);
    when(
      () => mockAgentService.getAgent('agent-1'),
    ).thenAnswer((_) async => makeIdentity());

    mockUpdateNotifications = MockUpdateNotifications();
    when(() => mockUpdateNotifications.notifyUiOnly(any())).thenReturn(null);

    service = TaskAgentService(
      agentService: mockAgentService,
      repository: mockRepository,
      orchestrator: mockOrchestrator,
      syncService: mockSyncService,
      updateNotifications: mockUpdateNotifications,
      domainLogger: DomainLogger(loggingService: LoggingService())
        ..enabledDomains.add(LogDomain.agentRuntime),
      armProjectUpdate: recordArm,
      cancelProjectUpdates: recordConsume,
      armDueDateWake: (agentId) async => dueDateArmedAgentIds.add(agentId),
    );
  });

  group('TaskAgentService', () {
    group('createTaskAgent', () {
      for (final enabled in [true, false]) {
        test(
          'finishes a committed assignment once when the outbox fails '
          '(inference enabled: $enabled)',
          () async {
            final device = AgentTestDevice('host-a', background: false);
            addTearDown(device.close);
            await device.repository.upsertEntity(makeTestTemplate());
            final logger = MockDomainLogger();
            final agents = AgentService(
              repository: device.repository,
              orchestrator: mockOrchestrator,
              syncService: device.sync,
              domainLogger: logger,
            );
            final tasks = TaskAgentService(
              agentService: agents,
              repository: device.repository,
              orchestrator: mockOrchestrator,
              syncService: device.sync,
              domainLogger: logger,
              updateNotifications: mockUpdateNotifications,
            );
            Future<AgentIdentityEntity> create() => tasks.createTaskAgent(
              taskId: 'task-1',
              templateId: kTestTemplateId,
              allowedCategoryIds: {'cat-1'},
              profileId: enabled ? 'profile-1' : null,
              automaticUpdatesEnabled: true,
              awaitContent: true,
            );

            device.outboxFails = true;
            await expectLater(
              create(),
              throwsA(
                isA<StateError>().having(
                  (e) => e.message,
                  'message',
                  'outbox unavailable after commit',
                ),
              ),
            );
            final links = await device.repository.getLinksTo(
              'task-1',
              type: AgentLinkTypes.agentTask,
            );
            final id = links.single.fromId;
            final agent = await agents.getAgent(id);
            expect(agent!.config.automaticUpdatesEnabled, isTrue);
            final state = await device.repository.getAgentState(id);
            expect(state!.awaitingContent, isTrue);
            expect(state.slots.activeTaskId, 'task-1');
            verify(
              () => mockUpdateNotifications.notifyUiOnly({
                id,
                'task-1',
                agentNotification,
              }),
            ).called(1);

            device.outboxFails = false;
            await expectLater(
              create(),
              throwsA(
                isA<StateError>().having(
                  (e) => e.message,
                  'message',
                  contains('already exists for task task-1 (agent $id)'),
                ),
              ),
            );
            expect(await agents.listAgents(), [agent]);
            expect(device.sent, isEmpty);
            verifyNever(() => mockUpdateNotifications.notifyUiOnly(any()));
            if (!enabled) {
              expect(agent.lifecycle, AgentLifecycle.dormant);
              verifyZeroInteractions(mockOrchestrator);
              return;
            }
            final calls = verify(
              () => mockOrchestrator.addSubscription(captureAny()),
            ).captured;
            final subscription = calls.single as AgentSubscription;
            expect(subscription.agentId, id);
            expect(subscription.matchEntityIds, contains('task-1'));
            verify(() => mockOrchestrator.mirrorTaskWakeCadence(agent))
                .called(1);
            verify(() => mockOrchestrator.enableAutomaticUpdatesRuntime(id))
                .called(1);
            verify(
              () => mockOrchestrator.setAwaitingContent(id, awaiting: true),
            ).called(1);
            verify(
              () => mockOrchestrator.enqueueManualWake(
                agentId: id,
                reason: 'creation',
                triggerTokens: {'task-1'},
              ),
            ).called(1);
          },
        );
      }

      glados.Glados(
        glados.any.taskAgentCreateScenario,
        glados.ExploreConfig(numRuns: 180),
      ).test('matches generated create-flow invariants', (scenario) async {
        final generatedAgentService = MockAgentService();
        final generatedRepository = MockAgentRepository();
        final generatedOrchestrator = MockWakeOrchestrator();
        final generatedSyncService = MockAgentSyncService();
        final generatedService = TaskAgentService(
          domainLogger: MockDomainLogger(),
          agentService: generatedAgentService,
          repository: generatedRepository,
          orchestrator: generatedOrchestrator,
          syncService: generatedSyncService,
        );
        const taskId = 'generated-task';
        const agentId = 'generated-agent';
        final identity = makeIdentity(agentId: agentId);
        final initialState = makeState(
          id: 'state-$agentId',
          agentId: agentId,
          activeTaskId: 'previous-task',
        );
        final explicitTemplate = makeTestTemplate(
          modelId: 'generated-explicit-model',
        );
        final defaultTemplate = makeTestTemplate(
          id: 'generated-default-template',
          agentId: 'generated-default-template',
          modelId: 'generated-default-model',
        );
        final lauraTemplate = makeTestTemplate(
          id: lauraTemplateId,
          agentId: lauraTemplateId,
          modelId: 'generated-laura-model',
        );
        final deletedTemplate = makeTestTemplate(
          id: 'generated-deleted-template',
          agentId: 'generated-deleted-template',
        ).copyWith(deletedAt: kAgentTestDate);
        final duplicateLink = AgentLink.agentTask(
          id: 'generated-duplicate-link',
          fromId: 'duplicate-agent',
          toId: taskId,
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        when(
          () => generatedSyncService.upsertEntity(any()),
        ).thenAnswer((_) async {});
        when(
          () => generatedSyncService.upsertLink(any()),
        ).thenAnswer((_) async {});
        when(
          () => generatedOrchestrator.addSubscription(any()),
        ).thenReturn(null);
        when(
          () => generatedOrchestrator.setAwaitingContent(
            any(),
            awaiting: any(named: 'awaiting'),
          ),
        ).thenReturn(null);
        when(
          () => generatedOrchestrator.enqueueManualWake(
            agentId: any(named: 'agentId'),
            reason: any(named: 'reason'),
            triggerTokens: any(named: 'triggerTokens'),
          ),
        ).thenReturn('run-key-stub');
        when(
          () => generatedOrchestrator.disableAutomaticUpdatesRuntime(any()),
        ).thenReturn(null);
        when(
          () => generatedRepository.getEntity(kTestTemplateId),
        ).thenAnswer((_) async => explicitTemplate);
        when(
          () => generatedRepository.getEntity('generated-default-template'),
        ).thenAnswer((_) async => defaultTemplate);
        when(
          () => generatedRepository.getEntity(lauraTemplateId),
        ).thenAnswer((_) async => lauraTemplate);
        when(
          () => generatedRepository.getEntity('generated-deleted-template'),
        ).thenAnswer((_) async => deletedTemplate);
        when(
          () => generatedRepository.getEntity('generated-missing-template'),
        ).thenAnswer((_) async => null);
        when(
          () => generatedRepository.getEntity('generated-version-template'),
        ).thenAnswer(
          (_) async =>
              makeTestTemplateVersion(id: 'generated-version-template'),
        );
        when(generatedRepository.getAllTemplates).thenAnswer((_) async {
          return switch (scenario.templateSlot) {
            _GeneratedTaskTemplateSlot.defaultFirst => [defaultTemplate],
            _GeneratedTaskTemplateSlot.defaultLaura => [
              defaultTemplate,
              lauraTemplate,
            ],
            _GeneratedTaskTemplateSlot.defaultNone => <AgentTemplateEntity>[],
            _ => <AgentTemplateEntity>[],
          };
        });
        when(
          () => generatedRepository.getLinksTo(
            taskId,
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer(
          (_) async => scenario.duplicateExists ? [duplicateLink] : [],
        );
        when(
          () => generatedAgentService.createAgent(
            kind: any(named: 'kind'),
            displayName: any(named: 'displayName'),
            config: any(named: 'config'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
          ),
        ).thenAnswer((invocation) async {
          return identity.copyWith(
            config: invocation.namedArguments[#config]! as AgentConfig,
          );
        });
        when(
          () => generatedRepository.getAgentState(agentId),
        ).thenAnswer(
          (_) async => scenario.stateExists ? initialState : null,
        );

        Future<AgentIdentityEntity> create() {
          return generatedService.createTaskAgent(
            taskId: taskId,
            templateId: scenario.inputTemplateId,
            profileId: scenario.profileId,
            displayName: scenario.displayName,
            allowedCategoryIds: scenario.allowedCategoryIds,
            awaitContent: scenario.awaitContent,
          );
        }

        if (!scenario.shouldSucceed) {
          await expectLater(
            create,
            throwsA(isA<StateError>()),
            reason: '$scenario',
          );

          if (scenario.shouldCreateAgent) {
            verify(
              () => generatedAgentService.createAgent(
                kind: any(named: 'kind'),
                displayName: any(named: 'displayName'),
                config: any(named: 'config'),
                allowedCategoryIds: any(named: 'allowedCategoryIds'),
              ),
            ).called(1);
          } else {
            verifyNever(
              () => generatedAgentService.createAgent(
                kind: any(named: 'kind'),
                displayName: any(named: 'displayName'),
                config: any(named: 'config'),
                allowedCategoryIds: any(named: 'allowedCategoryIds'),
              ),
            );
          }
          if (scenario.shouldCreateAgent &&
              !scenario.stateExists &&
              scenario.profileId == null) {
            final writes = verify(
              () => generatedSyncService.upsertEntity(captureAny()),
            ).captured;
            expect(writes, hasLength(1), reason: '$scenario');
            expect(
              (writes.single as AgentIdentityEntity).lifecycle,
              AgentLifecycle.dormant,
              reason: '$scenario',
            );
          } else {
            verifyNever(() => generatedSyncService.upsertEntity(any()));
          }
          verifyNever(() => generatedSyncService.upsertLink(any()));
          verifyNever(() => generatedOrchestrator.addSubscription(any()));
          verifyNever(
            () => generatedOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          );
          verifyNever(
            () => generatedOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
            ),
          );
          return;
        }

        final result = await create();

        expect(
          result.lifecycle,
          scenario.profileId == null
              ? AgentLifecycle.dormant
              : AgentLifecycle.active,
          reason: '$scenario',
        );
        final createCall = verify(
          () => generatedAgentService.createAgent(
            kind: captureAny(named: 'kind'),
            displayName: captureAny(named: 'displayName'),
            config: captureAny(named: 'config'),
            allowedCategoryIds: captureAny(named: 'allowedCategoryIds'),
          ),
        ).captured;
        expect(createCall[0], AgentKinds.taskAgent, reason: '$scenario');
        expect(
          createCall[1],
          scenario.expectedDisplayName,
          reason: '$scenario',
        );
        final config = createCall[2] as AgentConfig;
        expect(config.profileId, scenario.profileId, reason: '$scenario');
        expect(config.automaticUpdatesEnabled, isFalse, reason: '$scenario');
        expect(
          config.inferenceSetup?.mode,
          scenario.profileId == null
              ? AgentInferenceSetupMode.disabled
              : AgentInferenceSetupMode.configured,
          reason: '$scenario',
        );
        expect(
          config.inferenceSetup?.baseProfileId,
          scenario.profileId,
          reason: '$scenario',
        );
        expect(
          config.modelId,
          switch (scenario.resolvedTemplateId) {
            kTestTemplateId => explicitTemplate.modelId,
            'generated-default-template' => defaultTemplate.modelId,
            lauraTemplateId => lauraTemplate.modelId,
            _ => null,
          },
          reason: '$scenario',
        );
        expect(
          createCall[3],
          scenario.allowedCategoryIds,
          reason: '$scenario',
        );

        final entityWrites = verify(
          () => generatedSyncService.upsertEntity(captureAny()),
        ).captured;
        expect(
          entityWrites,
          hasLength(scenario.profileId == null ? 2 : 1),
          reason: '$scenario',
        );
        if (scenario.profileId == null) {
          final persistedIdentity = entityWrites.first as AgentIdentityEntity;
          expect(persistedIdentity.lifecycle, AgentLifecycle.dormant);
          expect(
            persistedIdentity.config.inferenceSetup?.mode,
            AgentInferenceSetupMode.disabled,
          );
        }
        final updatedState = entityWrites.whereType<AgentStateEntity>().single;
        expect(updatedState.agentId, agentId, reason: '$scenario');
        expect(updatedState.slots.activeTaskId, taskId, reason: '$scenario');
        expect(
          updatedState.awaitingContent,
          scenario.awaitContent,
          reason: '$scenario',
        );

        final linkWrites = verify(
          () => generatedSyncService.upsertLink(captureAny()),
        ).captured;
        expect(linkWrites, hasLength(2), reason: '$scenario');
        final taskLink = linkWrites.whereType<AgentTaskLink>().single;
        expect(taskLink.fromId, agentId, reason: '$scenario');
        expect(taskLink.toId, taskId, reason: '$scenario');
        final templateLink = linkWrites
            .whereType<TemplateAssignmentLink>()
            .single;
        expect(
          templateLink.fromId,
          scenario.resolvedTemplateId,
          reason: '$scenario',
        );
        expect(templateLink.toId, agentId, reason: '$scenario');

        if (scenario.profileId == null) {
          verifyNever(() => generatedOrchestrator.addSubscription(any()));
          verifyNever(
            () => generatedOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          );
          verifyNever(
            () => generatedOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
            ),
          );
        } else {
          final subscriptions = verify(
            () => generatedOrchestrator.addSubscription(captureAny()),
          ).captured.cast<AgentSubscription>();
          expect(subscriptions, hasLength(1), reason: '$scenario');
          expect(subscriptions.single.agentId, agentId, reason: '$scenario');
          expect(subscriptions.single.matchEntityIds, {taskId});
          expect(
            subscriptions.single.deferPropagatedMatches,
            isFalse,
            reason: '$scenario',
          );
          verify(
            () => generatedOrchestrator.setAwaitingContent(
              agentId,
              awaiting: scenario.awaitContent,
            ),
          ).called(1);
          verify(
            () => generatedOrchestrator.enqueueManualWake(
              agentId: agentId,
              reason: WakeReason.creation.name,
              triggerTokens: {taskId},
            ),
          ).called(1);
          verify(
            () => generatedOrchestrator.disableAutomaticUpdatesRuntime(agentId),
          ).called(1);
        }
      }, tags: 'glados');

      test('creates agent via service, updates state, creates link, '
          'and registers subscription', () async {
        final identity = makeIdentity();

        // No existing agent for this task
        when(
          () => mockRepository.getLinksTo('task-1', type: 'agent_task'),
        ).thenAnswer((_) async => []);

        // Agent creation
        when(
          () => mockAgentService.createAgent(
            kind: 'task_agent',
            displayName: 'My Task Agent',
            config: any(named: 'config'),
            allowedCategoryIds: {'cat-1'},
          ),
        ).thenAnswer((invocation) async {
          return identity.copyWith(
            config: invocation.namedArguments[#config]! as AgentConfig,
          );
        });

        // State fetch
        final state = makeState();
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => state);

        // syncService stubs set up in setUp
        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
        when(
          () => mockOrchestrator.enqueueManualWake(
            agentId: any(named: 'agentId'),
            reason: any(named: 'reason'),
            triggerTokens: any(named: 'triggerTokens'),
          ),
        ).thenReturn('run-key-stub');

        final result = await service.createTaskAgent(
          taskId: 'task-1',
          templateId: kTestTemplateId,
          allowedCategoryIds: {'cat-1'},
          displayName: 'My Task Agent',
          profileId: 'profile-1',
        );

        expect(result, isA<AgentIdentityEntity>());
        expect(result.agentId, 'agent-1');
        expect(result.config.automaticUpdatesEnabled, isFalse);

        // Verify state was updated with activeTaskId
        final stateCalls = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final updatedState = stateCalls.first as AgentStateEntity;
        expect(updatedState.slots.activeTaskId, 'task-1');

        // Verify agent_task and template_assignment links were created
        final linkCalls = verify(
          () => mockSyncService.upsertLink(captureAny()),
        ).captured;
        expect(linkCalls, hasLength(2));
        final taskLink = linkCalls.whereType<AgentTaskLink>().single;
        expect(taskLink.fromId, 'agent-1');
        expect(taskLink.toId, 'task-1');
        final templateLink = linkCalls
            .whereType<TemplateAssignmentLink>()
            .single;
        expect(templateLink.fromId, kTestTemplateId);
        expect(templateLink.toId, 'agent-1');

        // Verify subscription was registered
        final subCalls = verify(
          () => mockOrchestrator.addSubscription(captureAny()),
        ).captured;
        final sub = subCalls.first as AgentSubscription;
        expect(sub.agentId, 'agent-1');
        expect(sub.matchEntityIds, contains('task-1'));
        expect(sub.id, 'agent-1_task_task-1');
        expect(sub.deferPropagatedMatches, isFalse);
        verify(
          () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
        ).called(1);

        // Verify initial wake was enqueued
        verify(
          () => mockOrchestrator.enqueueManualWake(
            agentId: 'agent-1',
            reason: 'creation',
            triggerTokens: {'task-1'},
          ),
        ).called(1);
      });

      test('uses default display name when none provided', () async {
        final identity = makeIdentity();

        when(
          () => mockRepository.getLinksTo('task-2', type: 'agent_task'),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentService.createAgent(
            kind: any(named: 'kind'),
            displayName: any(named: 'displayName'),
            config: any(named: 'config'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
          ),
        ).thenAnswer((_) async => identity);
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => makeState());
        // syncService stubs set up in setUp
        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
        when(
          () => mockOrchestrator.enqueueManualWake(
            agentId: any(named: 'agentId'),
            reason: any(named: 'reason'),
            triggerTokens: any(named: 'triggerTokens'),
          ),
        ).thenReturn('run-key-stub');

        await service.createTaskAgent(
          taskId: 'task-2',
          templateId: kTestTemplateId,
          allowedCategoryIds: const {},
        );

        verify(
          () => mockAgentService.createAgent(
            kind: 'task_agent',
            displayName: 'Task Agent',
            config: any(named: 'config'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
          ),
        ).called(1);
      });

      test(
        'a category default without a profile follows the category, running '
        "— never switched off, never on the template's profile",
        () async {
          final template = makeTestTemplate().copyWith(
            profileId: 'template-profile',
          );
          final identity = makeIdentity();
          when(
            () => mockRepository.getEntity(kTestTemplateId),
          ).thenAnswer((_) async => template);
          when(
            () => mockRepository.getLinksTo(
              'task-no-default',
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer((invocation) async {
            return identity.copyWith(
              config: invocation.namedArguments[#config]! as AgentConfig,
            );
          });
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());

          final result = await service.createTaskAgent(
            taskId: 'task-no-default',
            templateId: kTestTemplateId,
            allowedCategoryIds: {'category-1'},
            setupOrigin: AgentInferenceSetupOrigin.categorySnapshot,
            setupOriginEntityId: 'category-1',
          );

          expect(result.lifecycle, isNot(AgentLifecycle.dormant));
          expect(
            result.config.inferenceSetup,
            const AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.categorySnapshot,
              originEntityId: 'category-1',
            ),
          );
          expect(result.config.inferenceSetup!.followsCategory, isTrue);
          expect(result.config.profileId, isNull);
          verify(() => mockOrchestrator.addSubscription(any())).called(1);
        },
      );

      test('throws StateError if agent already exists for task', () async {
        final existingLink = AgentLink.agentTask(
          id: 'link-1',
          fromId: 'existing-agent',
          toId: 'task-1',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        // The in-transaction duplicate check finds an existing link.
        when(
          () => mockRepository.getLinksTo('task-1', type: 'agent_task'),
        ).thenAnswer((_) async => [existingLink]);

        expect(
          () => service.createTaskAgent(
            taskId: 'task-1',
            templateId: kTestTemplateId,
            allowedCategoryIds: const {},
          ),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('task-1'),
            ),
          ),
        );
      });

      test(
        'throws StateError from in-transaction check when duplicate exists',
        () async {
          final concurrentLink = AgentLink.agentTask(
            id: 'link-race',
            fromId: 'racing-agent',
            toId: 'task-race',
            createdAt: kAgentTestDate,
            updatedAt: kAgentTestDate,
            vectorClock: null,
          );

          // The in-transaction check finds a duplicate link.
          when(
            () => mockRepository.getLinksTo('task-race', type: 'agent_task'),
          ).thenAnswer((_) async => [concurrentLink]);

          expect(
            () => service.createTaskAgent(
              taskId: 'task-race',
              templateId: kTestTemplateId,
              allowedCategoryIds: const {},
            ),
            throwsA(
              isA<StateError>().having(
                (e) => e.message,
                'message',
                allOf(contains('task-race'), contains('racing-agent')),
              ),
            ),
          );
        },
      );

      test('throws StateError when agent state is null', () async {
        final identity = makeIdentity();

        when(
          () => mockRepository.getLinksTo('task-3', type: 'agent_task'),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentService.createAgent(
            kind: any(named: 'kind'),
            displayName: any(named: 'displayName'),
            config: any(named: 'config'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
          ),
        ).thenAnswer((_) async => identity);
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => null);

        expect(
          () => service.createTaskAgent(
            taskId: 'task-3',
            templateId: kTestTemplateId,
            allowedCategoryIds: const {},
          ),
          throwsStateError,
        );
      });

      test(
        'mirrors awaitContent flag onto orchestrator awaiting-content cache',
        () async {
          final identity = makeIdentity();
          when(
            () => mockRepository.getLinksTo('task-blank', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer((_) async => identity);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
            ),
          ).thenReturn('run-key-stub');
          when(
            () => mockOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          ).thenReturn(null);

          await service.createTaskAgent(
            taskId: 'task-blank',
            templateId: kTestTemplateId,
            profileId: 'profile-1',
            allowedCategoryIds: const {},
            awaitContent: true,
          );

          verify(
            () => mockOrchestrator.setAwaitingContent(
              'agent-1',
              awaiting: true,
            ),
          ).called(1);
        },
      );

      test(
        'clears awaiting-content cache when task already has content',
        () async {
          final identity = makeIdentity();
          when(
            () => mockRepository.getLinksTo('task-warm', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer((_) async => identity);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
            ),
          ).thenReturn('run-key-stub');
          when(
            () => mockOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          ).thenReturn(null);

          await service.createTaskAgent(
            taskId: 'task-warm',
            templateId: kTestTemplateId,
            profileId: 'profile-1',
            allowedCategoryIds: const {},
          );

          verify(
            () => mockOrchestrator.setAwaitingContent(
              'agent-1',
              awaiting: false,
            ),
          ).called(1);
        },
      );

      // `taskAgentProvider` refreshes on the *task* id, and nothing in the
      // agent write path emits it — the identity, state and agent↔task link
      // all go through AgentSyncService, which does not notify. Without this
      // announcement the card sits empty until the creation wake completes a
      // full inference round-trip later, which reads as "no agent was
      // assigned" and pushes users to assign one by hand.
      group('assignment announcement', () {
        Future<void> createAgentForTask(
          String taskId, {
          UpdateNotifications? notifications,
        }) async {
          final identity = makeIdentity();
          when(
            () => mockRepository.getLinksTo(taskId, type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer((_) async => identity);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          ).thenReturn(null);

          final target = notifications == null
              ? service
              : TaskAgentService(
                  domainLogger: MockDomainLogger(),
                  agentService: mockAgentService,
                  repository: mockRepository,
                  orchestrator: mockOrchestrator,
                  syncService: mockSyncService,
                  updateNotifications: notifications,
                );

          await target.createTaskAgent(
            taskId: taskId,
            templateId: kTestTemplateId,
            profileId: 'profile-1',
            allowedCategoryIds: const {},
          );
        }

        test('announces the new agent against its task id', () async {
          await createAgentForTask('task-announce');

          final captured =
              verify(
                    () => mockUpdateNotifications.notifyUiOnly(captureAny()),
                  ).captured.single
                  as Set<String>;
          expect(captured, contains('task-announce'));
          expect(captured, contains('agent-1'));
          expect(captured, contains(agentNotification));
        });

        // `notifyUiOnly` keeps the announcement off `localUpdateStream`, so
        // the wake orchestrator does not read the agent system's own write as
        // task content changing and stack a second wake on the creation wake.
        test('never announces on the wake-triggering stream', () async {
          await createAgentForTask('task-quiet');

          verifyNever(() => mockUpdateNotifications.notify(any()));
        });

        test('announces before the creation wake is enqueued', () async {
          final order = <String>[];
          final orderedNotifications = MockUpdateNotifications();
          when(() => orderedNotifications.notifyUiOnly(any())).thenAnswer((_) {
            order.add('notify');
          });
          when(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
            ),
          ).thenAnswer((_) {
            order.add('wake');
            return 'run-key-stub';
          });

          await createAgentForTask(
            'task-order',
            notifications: orderedNotifications,
          );

          expect(order, ['notify', 'wake']);
        });

        test('creation still succeeds without a notification bus', () async {
          final unwired = TaskAgentService(
            domainLogger: MockDomainLogger(),
            agentService: mockAgentService,
            repository: mockRepository,
            orchestrator: mockOrchestrator,
            syncService: mockSyncService,
          );
          when(
            () => mockRepository.getLinksTo('task-unwired', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer((_) async => makeIdentity());
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          ).thenReturn(null);

          final identity = await unwired.createTaskAgent(
            taskId: 'task-unwired',
            templateId: kTestTemplateId,
            allowedCategoryIds: const {},
          );

          expect(identity.agentId, 'agent-1');
        });
      });

      // The category's `automaticAgentWakesEnabled` seeds this. Before it
      // existed the value was hardcoded `false`, so every new task agent
      // started with wakes off no matter what the category wanted.
      group('automatic updates seed', () {
        setUp(() {
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());
        });

        Future<AgentConfig> createWith({bool? automaticUpdatesEnabled}) async {
          when(
            () => mockRepository.getLinksTo('task-seed', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer(
            (invocation) async => makeIdentity(
              config: invocation.namedArguments[#config]! as AgentConfig,
            ),
          );
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          ).thenReturn(null);

          await service.createTaskAgent(
            taskId: 'task-seed',
            templateId: kTestTemplateId,
            profileId: 'profile-1',
            allowedCategoryIds: const {},
            automaticUpdatesEnabled: automaticUpdatesEnabled ?? false,
          );

          return verify(
                () => mockAgentService.createAgent(
                  kind: any(named: 'kind'),
                  displayName: any(named: 'displayName'),
                  config: captureAny(named: 'config'),
                  allowedCategoryIds: any(named: 'allowedCategoryIds'),
                ),
              ).captured.single
              as AgentConfig;
        }

        test(
          'recovery respects a preference changed during the state read',
          () async {
            mockSyncService.transactionDelegate = commitThenThrowTransaction;
            var recovering = false;
            var saved = makeIdentity(
              config: const AgentConfig(automaticUpdatesEnabled: false),
            );
            when(() => mockAgentService.getAgent('agent-1'))
                .thenAnswer((_) async => saved);
            when(() => mockRepository.getLinkById(any()))
                .thenAnswer((call) async {
                  recovering = true;
                  return makeTestAgentTaskLink(
                    id: call.positionalArguments.single as String,
                    fromId: 'agent-1',
                    toId: 'task-seed',
                  );
                });
            when(() => mockRepository.getAgentState('agent-1')).thenAnswer((
              _,
            ) async {
              if (!recovering) return makeState();
              // A concurrent toggle commits while recovery is awaiting state.
              saved = saved.copyWith(
                config: saved.config.copyWith(automaticUpdatesEnabled: true),
              );
              return makeState(activeTaskId: 'task-seed');
            });

            await expectLater(createWith(), throwsStateError);
            verify(
              () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
            ).called(1);
            verifyNever(
              () => mockOrchestrator.disableAutomaticUpdatesRuntime(any()),
            );
          },
        );

        for (final failure in ['missing link', 'changed task', 'read error']) {
          test('skips unconfirmed setup after a $failure', () async {
            mockSyncService.transactionDelegate = commitThenThrowTransaction;
            when(() => mockRepository.getLinkById(any()))
                .thenAnswer((call) async {
                  if (failure == 'read error') throw StateError('read failed');
                  if (failure == 'missing link') return null;
                  // The state no longer points at the assigned task.
                  return makeTestAgentTaskLink(
                    id: call.positionalArguments.single as String,
                    fromId: 'agent-1',
                    toId: 'task-seed',
                  );
                });

            await expectLater(
              createWith(automaticUpdatesEnabled: true),
              throwsA(
                isA<StateError>().having(
                  (e) => e.message,
                  'message',
                  'outbox flush failed',
                ),
              ),
            );
            final written = verify(
              () => mockSyncService.upsertLink(captureAny()),
            ).captured.whereType<AgentTaskLink>().single;
            verify(() => mockRepository.getLinkById(written.id)).called(1);
            verifyNever(() => mockUpdateNotifications.notifyUiOnly(any()));
            verifyZeroInteractions(mockOrchestrator);
          });
        }

        test('persists the seeded preference on the new agent', () async {
          final config = await createWith(automaticUpdatesEnabled: true);

          expect(config.automaticUpdatesEnabled, isTrue);
          expect(config.automaticUpdatesEnabledEffective, isTrue);
        });

        test(
          'defaults to off when the caller expresses no preference',
          () async {
            final config = await createWith();

            expect(config.automaticUpdatesEnabled, isFalse);
          },
        );

        // Persisting the opt-in is not enough. The orchestrator keeps its own
        // disabled set, and an agent parked there only leaves it via an
        // explicit per-task toggle or the next app start's
        // `restoreSubscriptions`. Without mirroring the seed into the runtime
        // the category switch looks dead until a restart.
        test('seeding on frees the agent from the disabled set', () async {
          await createWith(automaticUpdatesEnabled: true);

          verify(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
          verifyNever(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime(any()),
          );
        });

        test('seeding off keeps the runtime disabled', () async {
          await createWith();

          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
          verifyNever(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime(any()),
          );
        });
      });
    });

    group('getTaskAgentForTask', () {
      test('returns identity via link lookup', () async {
        final link = AgentLink.agentTask(
          id: 'link-1',
          fromId: 'agent-1',
          toId: 'task-1',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );
        final identity = makeIdentity();

        when(
          () => mockRepository.getLinksTo('task-1', type: 'agent_task'),
        ).thenAnswer((_) async => [link]);
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        final result = await service.getTaskAgentForTask('task-1');

        expect(result, isNotNull);
        expect(result!.agentId, 'agent-1');
        verify(
          () => mockRepository.getLinksTo('task-1', type: 'agent_task'),
        ).called(1);
        verify(() => mockAgentService.getAgent('agent-1')).called(1);
      });

      test('returns null when no link exists', () async {
        when(
          () => mockRepository.getLinksTo('task-99', type: 'agent_task'),
        ).thenAnswer((_) async => []);

        final result = await service.getTaskAgentForTask('task-99');

        expect(result, isNull);
        verifyNever(() => mockAgentService.getAgent(any()));
      });

      test('returns null when link exists but agent is not found', () async {
        final link = AgentLink.agentTask(
          id: 'link-1',
          fromId: 'ghost-agent',
          toId: 'task-1',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        when(
          () => mockRepository.getLinksTo('task-1', type: 'agent_task'),
        ).thenAnswer((_) async => [link]);
        when(
          () => mockAgentService.getAgent('ghost-agent'),
        ).thenAnswer((_) async => null);

        final result = await service.getTaskAgentForTask('task-1');

        expect(result, isNull);
      });
    });

    group('triggerReanalysis', () {
      test('enqueues a manual wake with reason reanalysis', () {
        when(
          () => mockOrchestrator.enqueueManualWake(
            agentId: any(named: 'agentId'),
            reason: any(named: 'reason'),
            triggerTokens: any(named: 'triggerTokens'),
            initiator: any(named: 'initiator'),
          ),
        ).thenReturn('run-key-stub');

        service.triggerReanalysis('agent-1');

        verify(
          () => mockOrchestrator.enqueueManualWake(
            agentId: 'agent-1',
            reason: 'reanalysis',
            initiator: WakeInitiator.user,
          ),
        ).called(1);
      });
    });

    group('cancelScheduledWake', () {
      final now = DateTime(2026, 5, 4, 12);
      final countdown = now.add(const Duration(seconds: 90));

      setUp(() {
        when(() => mockAgentService.cancelPendingWake('agent-1')).thenReturn(
          null,
        );
        when(
          () => mockAgentService.markReportStale('agent-1'),
        ).thenAnswer((_) async {});
      });

      Future<void> skipWith(AgentStateEntity? state) {
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => state);
        return withClock(
          Clock.fixed(now),
          () => service.cancelScheduledWake('agent-1'),
        );
      }

      test('marks a fresh report stale before its countdown goes', () async {
        // The countdown is the queued change's only trace: cancelling it
        // without the mark read "Up to date" over a report that is behind.
        await skipWith(
          makeState().copyWith(
            nextWakeAt: countdown,
            reportFreshAt: now.subtract(const Duration(minutes: 5)),
          ),
        );

        verifyInOrder([
          () => mockAgentService.markReportStale('agent-1'),
          () => mockAgentService.cancelPendingWake('agent-1'),
        ]);
      });

      test('leaves an already stale report as it is', () async {
        await skipWith(
          makeState().copyWith(
            nextWakeAt: countdown,
            reportStaleAt: now.subtract(const Duration(minutes: 1)),
            reportFreshAt: now.subtract(const Duration(minutes: 5)),
          ),
        );

        verifyNever(() => mockAgentService.markReportStale(any()));
        verify(() => mockAgentService.cancelPendingWake('agent-1')).called(1);
      });

      test('marks nothing when no countdown is pending', () async {
        for (final deadline in [
          null,
          now,
          now.subtract(const Duration(seconds: 1)),
        ]) {
          clearInteractions(mockAgentService);
          await skipWith(makeState().copyWith(nextWakeAt: deadline));

          verifyNever(() => mockAgentService.markReportStale(any()));
          verify(
            () => mockAgentService.cancelPendingWake('agent-1'),
          ).called(1);
        }
      });

      test('marks nothing for an agent without a state row', () async {
        await skipWith(null);

        verifyNever(() => mockAgentService.markReportStale(any()));
        verify(() => mockAgentService.cancelPendingWake('agent-1')).called(1);
      });

      test(
        'a state that cannot be read cancels nothing, so the caller can '
        'restore the countdown',
        () async {
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenThrow(StateError('db closed'));

          final logger = MockDomainLogger();
          final loggedService = TaskAgentService(
            agentService: mockAgentService,
            repository: mockRepository,
            orchestrator: mockOrchestrator,
            syncService: mockSyncService,
            domainLogger: logger,
          );

          await expectLater(
            loggedService.cancelScheduledWake('agent-1'),
            throwsStateError,
          );
          verifyNever(() => mockAgentService.cancelPendingWake(any()));
          // Nothing was cancelled, so nothing may say it was.
          verifyNever(
            () => logger.log(
              LogDomain.agentRuntime,
              any(that: contains('scheduled wake cancelled')),
              subDomain: any(named: 'subDomain'),
            ),
          );
        },
      );

      test('logs the cancellation once the wake is gone', () async {
        final logger = MockDomainLogger();
        final loggedService = TaskAgentService(
          agentService: mockAgentService,
          repository: mockRepository,
          orchestrator: mockOrchestrator,
          syncService: mockSyncService,
          domainLogger: logger,
        );
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => null);

        await loggedService.cancelScheduledWake('agent-1');

        verifyInOrder([
          () => mockAgentService.cancelPendingWake('agent-1'),
          () => logger.log(
            LogDomain.agentRuntime,
            any(that: contains('scheduled wake cancelled')),
            subDomain: 'lifecycle',
          ),
        ]);
      });
    });

    group('restoreSubscriptionsForAgent', () {
      test(
        'routes a resumed project agent through project restoration',
        () async {
          final now = DateTime(2026, 8, 14, 12);
          final pendingState = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: DateTime(2026, 8, 14, 11),
            ),
            updatedAt: DateTime(2026, 8, 14, 10),
            vectorClock: const VectorClock({'peer-a': 3}),
          );
          final projectLink = AgentLink.agentProject(
            id: 'project-link-1',
            fromId: 'agent-1',
            toId: 'project-1',
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          );
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
            (_) async => makeIdentity(
              kind: AgentKinds.projectAgent,
              config: const AgentConfig(
                automaticUpdatesEnabled: true,
                inferenceSetup: AgentInferenceSetup(
                  mode: AgentInferenceSetupMode.configured,
                  origin: AgentInferenceSetupOrigin.user,
                  baseProfileId: 'profile-1',
                ),
              ),
            ),
          );
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer((_) async => []);
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentProject,
            ),
          ).thenAnswer((_) async => [projectLink]);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => pendingState);

          await withClock(Clock.fixed(now), () {
            return service.restoreSubscriptionsForAgent('agent-1');
          });

          final subscription =
              verify(
                    () => mockOrchestrator.addSubscription(captureAny()),
                  ).captured.single
                  as AgentSubscription;
          expect(subscription.id, 'agent-1_project_direct_project-1');
          // Project activity only marks the report stale.
          expect(subscription.reportStaleOnly, isTrue);
          // Restoring writes no state: the cadence arms the next update slot.
          verifyNever(() => mockRepository.upsertEntity(any()));
          verifyNever(() => mockSyncService.upsertEntity(any()));
          expect(armedAgentIds, ['agent-1']);
          expect(consumedAgentIds, isEmpty);
          verify(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
        },
      );

      test(
        'a resumed opted-out project agent consumes its update slots',
        () async {
          final state = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: DateTime(2026, 8, 14, 11),
            ),
            updatedAt: DateTime(2026, 8, 14, 10),
            vectorClock: const VectorClock({'peer-a': 4}),
          );
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
            (_) async => makeIdentity(
              kind: AgentKinds.projectAgent,
              config: const AgentConfig(
                automaticUpdatesEnabled: false,
                inferenceSetup: AgentInferenceSetup(
                  mode: AgentInferenceSetupMode.configured,
                  origin: AgentInferenceSetupOrigin.user,
                  baseProfileId: 'profile-1',
                ),
              ),
            ),
          );
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentProject,
            ),
          ).thenAnswer((_) async => []);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => state);

          await service.restoreSubscriptionsForAgent('agent-1');

          // Opted out: pending update slots are consumed, none is armed, and
          // the stale mark stays for the card to show.
          verifyNever(() => mockRepository.upsertEntity(any()));
          verifyNever(() => mockSyncService.upsertEntity(any()));
          expect(armedAgentIds, isEmpty);
          expect(consumedAgentIds, ['agent-1']);
          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
          verifyNever(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime(any()),
          );
          verifyNever(() => mockOrchestrator.addSubscription(any()));
        },
      );

      test('registers subscriptions for a single agent', () async {
        final link1 = AgentLink.agentTask(
          id: 'link-1',
          fromId: 'agent-1',
          toId: 'task-10',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );
        final link2 = AgentLink.agentTask(
          id: 'link-2',
          fromId: 'agent-1',
          toId: 'task-20',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        when(
          () => mockRepository.getLinksFrom('agent-1', type: 'agent_task'),
        ).thenAnswer((_) async => [link1, link2]);
        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => null);

        await service.restoreSubscriptionsForAgent('agent-1');

        final captured = verify(
          () => mockOrchestrator.addSubscription(captureAny()),
        ).captured.cast<AgentSubscription>();

        expect(captured, hasLength(2));
        expect(captured[0].matchEntityIds, contains('task-10'));
        expect(captured[1].matchEntityIds, contains('task-20'));
      });

      test('handles no links gracefully', () async {
        when(
          () => mockRepository.getLinksFrom('agent-1', type: 'agent_task'),
        ).thenAnswer((_) async => []);
        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => null);

        await service.restoreSubscriptionsForAgent('agent-1');

        verifyNever(() => mockOrchestrator.addSubscription(any()));
      });

      test('restores pending wake from persisted deadline', () async {
        final futureDeadline = DateTime(2026, 3, 15, 12, 5);
        final stateWithDeadline = makeState().copyWith(
          nextWakeAt: futureDeadline,
        );

        when(
          () => mockRepository.getLinksFrom('agent-1', type: 'agent_task'),
        ).thenAnswer((_) async => []);
        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => stateWithDeadline);

        await service.restoreSubscriptionsForAgent('agent-1');

        verify(
          () => mockOrchestrator.restorePendingWake(
            agentId: 'agent-1',
            dueAt: futureDeadline,
          ),
        ).called(1);
      });

      test('skips throttle hydration when nextWakeAt is null', () async {
        when(
          () => mockRepository.getLinksFrom('agent-1', type: 'agent_task'),
        ).thenAnswer((_) async => []);
        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => makeState());

        await service.restoreSubscriptionsForAgent('agent-1');

        verifyNever(
          () => mockOrchestrator.restorePendingWake(
            agentId: any(named: 'agentId'),
            dueAt: any(named: 'dueAt'),
          ),
        );
      });

      test(
        'hydrates awaiting-content cache from persisted state',
        () async {
          final stateAwaiting = makeState().copyWith(awaitingContent: true);
          when(
            () => mockRepository.getLinksFrom('agent-1', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => stateAwaiting);
          when(
            () => mockOrchestrator.setAwaitingContent(
              any(),
              awaiting: any(named: 'awaiting'),
            ),
          ).thenReturn(null);

          await service.restoreSubscriptionsForAgent('agent-1');

          verify(
            () => mockOrchestrator.setAwaitingContent(
              'agent-1',
              awaiting: true,
            ),
          ).called(1);
        },
      );
    });

    group('restoreSubscriptions', () {
      test('first runs the retirement pass over every task with several '
          'agents, so a superseded agent is not subscribed again', () async {
        when(
          mockRepository.getTaskIdsWithSeveralAgentLinks,
        ).thenAnswer((_) async => {'task-dup'});
        when(
          () => mockRepository.getLinksTo(
            'task-dup',
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer((_) async => const []);
        when(
          () => mockAgentService.listAgents(
            lifecycle: AgentLifecycle.active,
          ),
        ).thenAnswer((_) async => const []);
        await service.restoreSubscriptions();

        verifyInOrder([
          mockRepository.getTaskIdsWithSeveralAgentLinks,
          () => mockRepository.getLinksTo(
            'task-dup',
            type: AgentLinkTypes.agentTask,
          ),
          () => mockAgentService.listAgents(lifecycle: AgentLifecycle.active),
        ]);
        expect(service.retirement.repository, same(mockRepository));
        expect(service.retirement.orchestrator, same(mockOrchestrator));
      });

      test('registers subscriptions for active task agents', () async {
        final taskAgent = makeIdentity(agentId: 'ta-1');
        final otherAgent = makeIdentity(
          agentId: 'other-1',
          kind: 'summary_agent',
        );

        when(
          () => mockAgentService.listAgents(
            lifecycle: AgentLifecycle.active,
          ),
        ).thenAnswer((_) async => [taskAgent, otherAgent]);

        final link1 = AgentLink.agentTask(
          id: 'link-1',
          fromId: 'ta-1',
          toId: 'task-10',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );
        final link2 = AgentLink.agentTask(
          id: 'link-2',
          fromId: 'ta-1',
          toId: 'task-20',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        when(
          () => mockRepository.getLinksFromMultiple(
            ['ta-1'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer(
          (_) async => {
            'ta-1': [link1, link2],
          },
        );

        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);

        await service.restoreSubscriptions();

        // Its cadence inputs follow it into the runtime; the other kind has
        // no cadence and is never restored here.
        verify(
          () => mockOrchestrator.mirrorTaskWakeCadence(taskAgent),
        ).called(1);
        verifyNever(() => mockOrchestrator.mirrorTaskWakeCadence(otherAgent));

        // Verify addSubscription called twice (once per link)
        final captured = verify(
          () => mockOrchestrator.addSubscription(captureAny()),
        ).captured;

        expect(captured, hasLength(2));

        final sub1 = captured[0] as AgentSubscription;
        expect(sub1.agentId, 'ta-1');
        expect(sub1.matchEntityIds, contains('task-10'));
        expect(sub1.id, 'ta-1_task_task-10');

        final sub2 = captured[1] as AgentSubscription;
        expect(sub2.agentId, 'ta-1');
        expect(sub2.matchEntityIds, contains('task-20'));
        expect(sub2.id, 'ta-1_task_task-20');

        verify(
          () => mockRepository.getLinksFromMultiple(
            ['ta-1'],
            type: AgentLinkTypes.agentTask,
          ),
        ).called(1);
        // No per-agent link or state reads remain in startup restoration.
        verifyNever(
          () => mockRepository.getLinksFrom(any(), type: any(named: 'type')),
        );
        verifyNever(() => mockRepository.getAgentState(any()));
        verify(
          () => mockOrchestrator.disableAutomaticUpdatesRuntime('ta-1'),
        ).called(1);
      });

      test(
        'a manual-only agent restores its persisted awaiting-content flag',
        () async {
          final taskAgent = makeIdentity(agentId: 'ta-1');
          when(
            () => mockAgentService.listAgents(
              lifecycle: AgentLifecycle.active,
            ),
          ).thenAnswer((_) async => [taskAgent]);
          when(
            () => mockRepository.getAgentStatesByAgentIds(['ta-1']),
          ).thenAnswer(
            (_) async => {
              'ta-1': makeState(agentId: 'ta-1').copyWith(
                awaitingContent: true,
              ),
            },
          );
          when(
            () => mockRepository.getLinksFromMultiple(
              ['ta-1'],
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer((_) async => const {});

          await service.restoreSubscriptions();

          verify(
            () => mockOrchestrator.setAwaitingContent('ta-1', awaiting: true),
          ).called(1);
          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('ta-1'),
          ).called(1);
          verifyNever(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime(any()),
          );
        },
      );

      test(
        'enables scheduling for an explicitly opted-in task agent',
        () async {
          final taskAgent = makeIdentity(
            agentId: 'ta-auto',
            config: const AgentConfig(automaticUpdatesEnabled: true),
          );
          when(
            () => mockAgentService.listAgents(
              lifecycle: AgentLifecycle.active,
            ),
          ).thenAnswer((_) async => [taskAgent]);
          when(
            () => mockRepository.getLinksFromMultiple(
              ['ta-auto'],
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer((_) async => const {});

          await service.restoreSubscriptions();

          verify(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('ta-auto'),
          ).called(1);
          verifyNever(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('ta-auto'),
          );
        },
      );

      test('skips non-task_agent agents', () async {
        final summaryAgent = makeIdentity(
          agentId: 'summary-1',
          kind: 'summary_agent',
        );
        final reviewAgent = makeIdentity(
          agentId: 'review-1',
          kind: 'review_agent',
        );

        when(
          () => mockAgentService.listAgents(
            lifecycle: AgentLifecycle.active,
          ),
        ).thenAnswer((_) async => [summaryAgent, reviewAgent]);

        await service.restoreSubscriptions();

        // No links should be fetched for non-task agents
        verifyNever(
          () => mockRepository.getLinksFrom(any(), type: any(named: 'type')),
        );
        verifyNever(
          () => mockRepository.getLinksFromMultiple(
            any(),
            type: any(named: 'type'),
          ),
        );
        // No subscriptions should be registered
        verifyNever(() => mockOrchestrator.addSubscription(any()));
      });

      test('catches a runtime registration error and continues', () async {
        final failingAgent = makeIdentity(agentId: 'ta-fail');
        final okAgent = makeIdentity(agentId: 'ta-ok');

        when(
          () => mockAgentService.listAgents(
            lifecycle: AgentLifecycle.active,
          ),
        ).thenAnswer((_) async => [failingAgent, okAgent]);

        final failingLink = AgentLink.agentTask(
          id: 'link-fail',
          fromId: 'ta-fail',
          toId: 'task-fail',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );
        final link = AgentLink.agentTask(
          id: 'link-ok',
          fromId: 'ta-ok',
          toId: 'task-ok',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );
        when(
          () => mockRepository.getLinksFromMultiple(
            ['ta-fail', 'ta-ok'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer(
          (_) async => {
            'ta-fail': [failingLink],
            'ta-ok': [link],
          },
        );
        when(() => mockOrchestrator.addSubscription(any())).thenAnswer((call) {
          final subscription =
              call.positionalArguments.single as AgentSubscription;
          if (subscription.agentId == 'ta-fail') {
            throw StateError('runtime registration failed');
          }
        });

        // Should not throw — error is caught internally.
        await service.restoreSubscriptions();

        // The second agent's subscription should still be registered.
        verify(
          () => mockOrchestrator.addSubscription(
            any(
              that: isA<AgentSubscription>()
                  .having((sub) => sub.agentId, 'agentId', 'ta-ok')
                  .having(
                    (sub) => sub.matchEntityIds,
                    'matchEntityIds',
                    contains('task-ok'),
                  ),
            ),
          ),
        ).called(1);
      });

      test('aborts before per-agent work when state preload fails', () async {
        final first = makeIdentity(agentId: 'ta-1');
        final second = makeIdentity(agentId: 'ta-2');
        when(
          () => mockAgentService.listAgents(
            lifecycle: AgentLifecycle.active,
          ),
        ).thenAnswer((_) async => [first, second]);
        when(
          () => mockRepository.getAgentStatesByAgentIds(['ta-1', 'ta-2']),
        ).thenThrow(StateError('database connection closed'));

        await expectLater(
          service.restoreSubscriptions(),
          throwsA(isA<StateError>()),
        );

        verifyNever(
          () => mockRepository.getLinksFromMultiple(
            any(),
            type: any(named: 'type'),
          ),
        );
        verifyNever(() => mockRepository.getLinksFrom(any()));
        verifyNever(() => mockRepository.getAgentState(any()));
        verifyNever(() => mockOrchestrator.addSubscription(any()));
      });

      test('handles empty agent list gracefully', () async {
        when(
          () => mockAgentService.listAgents(
            lifecycle: AgentLifecycle.active,
          ),
        ).thenAnswer((_) async => []);

        await service.restoreSubscriptions();

        verifyNever(
          () => mockRepository.getLinksFrom(any(), type: any(named: 'type')),
        );
        verifyNever(() => mockOrchestrator.addSubscription(any()));
      });
    });

    group('restoreSubscriptions failure logging', () {
      test(
        'reports a per-agent registration failure to the domain logger',
        () async {
          final logger = MockDomainLogger();
          final loggedService = TaskAgentService(
            agentService: mockAgentService,
            repository: mockRepository,
            orchestrator: mockOrchestrator,
            syncService: mockSyncService,
            domainLogger: logger,
          );

          final failingAgent = makeIdentity(agentId: 'ta-fail');
          when(
            () => mockAgentService.listAgents(
              lifecycle: AgentLifecycle.active,
            ),
          ).thenAnswer((_) async => [failingAgent]);
          final failingLink = AgentLink.agentTask(
            id: 'link-fail',
            fromId: 'ta-fail',
            toId: 'task-fail',
            createdAt: kAgentTestDate,
            updatedAt: kAgentTestDate,
            vectorClock: null,
          );
          when(
            () => mockRepository.getLinksFromMultiple(
              ['ta-fail'],
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer(
            (_) async => {
              'ta-fail': [failingLink],
            },
          );
          when(
            () => mockOrchestrator.addSubscription(any()),
          ).thenThrow(StateError('runtime registration failed'));

          // Should not throw — the error is caught and reported.
          await loggedService.restoreSubscriptions();

          // Registration was attempted once and its failure was contained.
          verify(() => mockOrchestrator.addSubscription(any())).called(1);
          verify(
            () => logger.error(
              LogDomain.agentRuntime,
              any<Object>(that: isA<StateError>()),
              message:
                  'failed to restore subscriptions '
                  'for ${DomainLogger.sanitizeId('ta-fail')}',
              stackTrace: any(named: 'stackTrace'),
            ),
          ).called(1);
        },
      );
    });

    group('syncService routing', () {
      test('routes entity and link writes through syncService', () async {
        final identity = makeIdentity();

        when(
          () => mockRepository.getLinksTo('task-sync', type: 'agent_task'),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentService.createAgent(
            kind: any(named: 'kind'),
            displayName: any(named: 'displayName'),
            config: any(named: 'config'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
          ),
        ).thenAnswer((_) async => identity);
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => makeState());
        when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
        when(
          () => mockOrchestrator.enqueueManualWake(
            agentId: any(named: 'agentId'),
            reason: any(named: 'reason'),
            triggerTokens: any(named: 'triggerTokens'),
          ),
        ).thenReturn('run-key-stub');

        await service.createTaskAgent(
          taskId: 'task-sync',
          templateId: kTestTemplateId,
          profileId: 'profile-1',
          allowedCategoryIds: {'cat-1'},
        );

        // Entity and link writes go through syncService, not repository.
        // 1 entity (state update) + 2 links (agent_task + template_assignment).
        verify(() => mockSyncService.upsertEntity(any())).called(1);
        verify(() => mockSyncService.upsertLink(any())).called(2);
        verifyNever(() => mockRepository.upsertEntity(any()));
        verifyNever(() => mockRepository.upsertLink(any()));
      });
    });

    group('default template resolution', () {
      test(
        'resolves first available template when templateId is null',
        () async {
          final identity = makeIdentity();
          final template = makeTestTemplate();

          when(
            () => mockRepository.getLinksTo('task-dt', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockRepository.getAllTemplates(),
          ).thenAnswer((_) async => [template]);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer((_) async => identity);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
            ),
          ).thenReturn('run-key-stub');

          final result = await service.createTaskAgent(
            taskId: 'task-dt',
            allowedCategoryIds: const {},
          );

          expect(result, isA<AgentIdentityEntity>());

          // Verify the template_assignment link uses the resolved template ID.
          final linkCalls = verify(
            () => mockSyncService.upsertLink(captureAny()),
          ).captured;
          final templateLink = linkCalls
              .whereType<TemplateAssignmentLink>()
              .single;
          expect(templateLink.fromId, kTestTemplateId);
        },
      );

      test(
        'prefers Laura template over other templates when templateId is null',
        () async {
          final identity = makeIdentity();
          final otherTemplate = makeTestTemplate(
            id: 'other-template',
            agentId: 'other-template',
            displayName: 'Other',
          );
          final lauraTemplate = makeTestTemplate(
            id: lauraTemplateId,
            agentId: lauraTemplateId,
            displayName: 'Laura',
          );

          // Return other template first — Laura should still be preferred.
          when(
            () => mockRepository.getLinksTo('task-laura', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockRepository.getAllTemplates(),
          ).thenAnswer((_) async => [otherTemplate, lauraTemplate]);
          // Stub getEntity for Laura template (used in transaction validation).
          when(
            () => mockRepository.getEntity(lauraTemplateId),
          ).thenAnswer((_) async => lauraTemplate);
          when(
            () => mockAgentService.createAgent(
              kind: any(named: 'kind'),
              displayName: any(named: 'displayName'),
              config: any(named: 'config'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
            ),
          ).thenAnswer((_) async => identity);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => makeState());
          when(() => mockOrchestrator.addSubscription(any())).thenReturn(null);
          when(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
            ),
          ).thenReturn('run-key-stub');

          final result = await service.createTaskAgent(
            taskId: 'task-laura',
            allowedCategoryIds: const {},
          );

          expect(result, isA<AgentIdentityEntity>());

          // Verify the template_assignment link uses the Laura template ID.
          final linkCalls = verify(
            () => mockSyncService.upsertLink(captureAny()),
          ).captured;
          final templateLink = linkCalls
              .whereType<TemplateAssignmentLink>()
              .single;
          expect(templateLink.fromId, lauraTemplateId);
        },
      );

      test(
        'throws StateError when provided templateId does not exist',
        () async {
          when(
            () => mockRepository.getEntity('nonexistent-template'),
          ).thenAnswer((_) async => null);

          expect(
            () => service.createTaskAgent(
              taskId: 'task-bad-tpl',
              templateId: 'nonexistent-template',
              allowedCategoryIds: const {},
            ),
            throwsA(
              isA<StateError>().having(
                (e) => e.message,
                'message',
                contains('nonexistent-template'),
              ),
            ),
          );
        },
      );

      test(
        'throws StateError when templateId points to non-template entity',
        () async {
          // Return a version entity instead of a template entity.
          when(() => mockRepository.getEntity('version-entity')).thenAnswer(
            (_) async => makeTestTemplateVersion(id: 'version-entity'),
          );

          expect(
            () => service.createTaskAgent(
              taskId: 'task-wrong-type',
              templateId: 'version-entity',
              allowedCategoryIds: const {},
            ),
            throwsA(
              isA<StateError>().having(
                (e) => e.message,
                'message',
                contains('version-entity'),
              ),
            ),
          );
        },
      );

      test(
        'throws StateError when no templates available and none provided',
        () async {
          when(
            () => mockRepository.getLinksTo('task-nt', type: 'agent_task'),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentService.getAgent(any()),
          ).thenAnswer((_) async => null);
          when(
            () => mockRepository.getAllTemplates(),
          ).thenAnswer((_) async => []);

          expect(
            () => service.createTaskAgent(
              taskId: 'task-nt',
              allowedCategoryIds: const {},
            ),
            throwsA(
              isA<StateError>().having(
                (e) => e.message,
                'message',
                contains('No template available'),
              ),
            ),
          );
        },
      );
    });

    group('updateAgentProfile', () {
      test('updates agent config with new profileId', () async {
        final identity = makeIdentity();
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        await service.updateAgentProfile(
          agentId: 'agent-1',
          profileId: 'new-profile-id',
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final updated = captured.first as AgentIdentityEntity;
        expect(updated.config.profileId, 'new-profile-id');
        verify(
          () => mockUpdateNotifications.notifyUiOnly({
            'agent-1',
            agentNotification,
            AgentNotificationScopes.inferenceSetup,
          }),
        ).called(1);
        expect(
          updated.config.inferenceSetup,
          const AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.user,
            baseProfileId: 'new-profile-id',
          ),
        );
      });

      test('clears profileId when null is provided', () async {
        final identity = makeIdentity().copyWith(
          config: const AgentConfig(profileId: 'old-profile'),
        );
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        await service.updateAgentProfile(
          agentId: 'agent-1',
          profileId: null,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final updated = captured.first as AgentIdentityEntity;
        expect(updated.config.profileId, isNull);
        expect(updated.lifecycle, AgentLifecycle.dormant);
        expect(
          updated.config.inferenceSetup?.mode,
          AgentInferenceSetupMode.disabled,
        );
        verify(
          () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
        ).called(1);
      });

      test('throws StateError when agent not found', () async {
        when(
          () => mockAgentService.getAgent('ghost'),
        ).thenAnswer((_) async => null);

        expect(
          () => service.updateAgentProfile(
            agentId: 'ghost',
            profileId: 'prof-1',
          ),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('ghost'),
            ),
          ),
        );
      });
    });

    group('persistent inference setup', () {
      test('an unchanged setup does not request another route scan', () async {
        const setup = AgentInferenceSetup(
          mode: AgentInferenceSetupMode.configured,
          origin: AgentInferenceSetupOrigin.user,
          baseProfileId: 'profile-1',
        );
        when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
          (_) async => makeIdentity(
            config: const AgentConfig(
              profileId: 'profile-1',
              inferenceSetup: setup,
            ),
          ),
        );

        await service.updateAgentInferenceSetup(
          agentId: 'agent-1',
          setup: setup,
        );

        verifyNever(() => mockUpdateNotifications.notifyUiOnly(any()));
      });

      test('rejects configured setup without a profile or model', () async {
        await expectLater(
          () => service.updateAgentInferenceSetup(
            agentId: 'agent-1',
            setup: const AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.user,
            ),
          ),
          throwsArgumentError,
        );
        verifyNever(() => mockAgentService.getAgent(any()));
      });

      for (final automatic in [true, false]) {
        test('reconfiguring a setup-disabled agent reactivates it and restores '
            'its automation runtime (automatic=$automatic)', () async {
          final identity = makeIdentity(
            lifecycle: AgentLifecycle.dormant,
            config: AgentConfig(
              automaticUpdatesEnabled: automatic,
              inferenceSetup: const AgentInferenceSetup(
                mode: AgentInferenceSetupMode.disabled,
                origin: AgentInferenceSetupOrigin.user,
              ),
            ),
          );
          when(
            () => mockAgentService.getAgent('agent-1'),
          ).thenAnswer((_) async => identity);
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer((_) async => []);

          await service.updateAgentInferenceSetup(
            agentId: 'agent-1',
            setup: const AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.categorySnapshot,
              baseProfileId: 'profile-1',
              originEntityId: 'category-1',
            ),
          );

          final updated =
              verify(
                    () => mockSyncService.upsertEntity(captureAny()),
                  ).captured.single
                  as AgentIdentityEntity;
          expect(updated.lifecycle, AgentLifecycle.active);
          expect(updated.config.profileId, 'profile-1');
          expect(updated.config.automaticUpdatesEnabled, automatic);
          if (automatic) {
            verify(
              () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
            ).called(1);
            verifyNever(
              () => mockOrchestrator.disableAutomaticUpdatesRuntime(any()),
            );
          } else {
            verify(
              () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
            ).called(1);
            verifyNever(
              () => mockOrchestrator.enableAutomaticUpdatesRuntime(any()),
            );
          }
          verifyNever(
            () => mockOrchestrator.restorePendingWake(
              agentId: any(named: 'agentId'),
              dueAt: any(named: 'dueAt'),
            ),
          );
        });
      }

      test('a setup that follows its category is accepted without a profile, '
          'and turns a category-switched-off agent back on', () async {
        final identity = makeIdentity(
          lifecycle: AgentLifecycle.dormant,
          config: const AgentConfig(
            automaticUpdatesEnabled: true,
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.disabled,
              origin: AgentInferenceSetupOrigin.categorySnapshot,
              originEntityId: 'category-1',
            ),
          ),
        );
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);
        when(
          () => mockRepository.getLinksFrom(
            'agent-1',
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer((_) async => []);

        // The exact setup the startup repair and *Copy category default*
        // write for a category that names no profile.
        await service.updateAgentInferenceSetup(
          agentId: 'agent-1',
          setup: categoryFollowingSetup(categoryId: 'category-1'),
        );

        final updated =
            verify(
                  () => mockSyncService.upsertEntity(captureAny()),
                ).captured.single
                as AgentIdentityEntity;
        expect(updated.lifecycle, AgentLifecycle.active);
        expect(updated.config.inferenceSetup!.followsCategory, isTrue);
        expect(
          updated.config.inferenceSetup!.mode,
          AgentInferenceSetupMode.configured,
        );
        verify(
          () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
        ).called(1);
      });

      test('clearing the model on a category setup without a profile hands '
          'the agent back to its category, never switches it off', () async {
        final identity = makeIdentity(
          config: const AgentConfig(
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.categorySnapshot,
              thinkingModelOverrideId: 'model-1',
              originEntityId: 'category-1',
            ),
          ),
        );
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        await service.updateAgentThinkingModelOverride(
          agentId: 'agent-1',
          modelConfigId: null,
        );

        final updated =
            verify(
                  () => mockSyncService.upsertEntity(captureAny()),
                ).captured.single
                as AgentIdentityEntity;
        expect(
          updated.config.inferenceSetup,
          categoryFollowingSetup(categoryId: 'category-1'),
        );
        expect(updated.lifecycle, isNot(AgentLifecycle.dormant));
      });

      test(
        'disabling project inference consumes its update slots',
        () async {
          final now = DateTime(2026, 8, 14, 12);
          final identity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: true,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          const disabledSetup = AgentInferenceSetup(
            mode: AgentInferenceSetupMode.disabled,
            origin: AgentInferenceSetupOrigin.user,
          );
          final disabledIdentity = identity.copyWith(
            lifecycle: AgentLifecycle.dormant,
            config: identity.config.copyWith(
              profileId: null,
              inferenceSetup: disabledSetup,
            ),
            updatedAt: now,
          );
          var identityReads = 0;
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer((
            _,
          ) async {
            identityReads += 1;
            return identityReads == 1 ? identity : disabledIdentity;
          });
          final pendingAt = DateTime(2026, 8, 14, 11);
          final state = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: pendingAt,
            ),
          );
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => state);

          await withClock(Clock.fixed(now), () {
            return service.updateAgentInferenceSetup(
              agentId: 'agent-1',
              setup: disabledSetup,
            );
          });

          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(armedAgentIds, isEmpty);
          expect(consumedAgentIds, ['agent-1']);
          verify(
            () => mockOrchestrator.removeSubscriptions('agent-1'),
          ).called(1);
          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
        },
      );

      test(
        'post-commit inference disable failure still consumes project '
        'update slots',
        () async {
          final now = DateTime(2026, 8, 14, 12);
          final identity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: true,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          const disabledSetup = AgentInferenceSetup(
            mode: AgentInferenceSetupMode.disabled,
            origin: AgentInferenceSetupOrigin.user,
          );
          final disabledIdentity = identity.copyWith(
            lifecycle: AgentLifecycle.dormant,
            config: identity.config.copyWith(
              profileId: null,
              inferenceSetup: disabledSetup,
            ),
            updatedAt: now,
          );
          var identityReads = 0;
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
            (_) async => identityReads++ == 0 ? identity : disabledIdentity,
          );
          final pendingAt = DateTime(2026, 8, 14, 11);
          final state = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: pendingAt,
            ),
          );
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => state);
          final failingSync = _PostCommitFailingAgentSyncService();
          when(() => failingSync.upsertEntity(any())).thenAnswer((_) async {});
          final failingService = TaskAgentService(
            domainLogger: MockDomainLogger(),
            agentService: mockAgentService,
            repository: mockRepository,
            orchestrator: mockOrchestrator,
            syncService: failingSync,
            updateNotifications: mockUpdateNotifications,
            armProjectUpdate: recordArm,
            cancelProjectUpdates: recordConsume,
          );

          await expectLater(
            withClock(Clock.fixed(now), () {
              return failingService.updateAgentInferenceSetup(
                agentId: 'agent-1',
                setup: disabledSetup,
              );
            }),
            throwsA(isA<StateError>()),
          );

          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(armedAgentIds, isEmpty);
          expect(consumedAgentIds, ['agent-1']);
          verify(
            () => mockOrchestrator.removeSubscriptions('agent-1'),
          ).called(1);
          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
        },
      );

      test('direct model override preserves the base profile origin', () async {
        final identity = makeIdentity(
          config: const AgentConfig(
            profileId: 'profile-1',
            automaticUpdatesEnabled: false,
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.categorySnapshot,
              baseProfileId: 'profile-1',
              originEntityId: 'category-1',
            ),
          ),
        );
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        await service.updateAgentThinkingModelOverride(
          agentId: 'agent-1',
          modelConfigId: 'model-config-1',
        );

        final updated =
            verify(
                  () => mockSyncService.upsertEntity(captureAny()),
                ).captured.single
                as AgentIdentityEntity;
        expect(
          updated.config.inferenceSetup,
          const AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.categorySnapshot,
            baseProfileId: 'profile-1',
            thinkingModelOverrideId: 'model-config-1',
            originEntityId: 'category-1',
          ),
        );
        expect(updated.config.automaticUpdatesEnabled, isFalse);
      });

      test('direct model override migrates a legacy profile setup', () async {
        final identity = makeIdentity(
          config: const AgentConfig(profileId: 'legacy-profile'),
        );
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        await service.updateAgentThinkingModelOverride(
          agentId: 'agent-1',
          modelConfigId: 'model-config-1',
        );

        final updated =
            verify(
                  () => mockSyncService.upsertEntity(captureAny()),
                ).captured.single
                as AgentIdentityEntity;
        expect(
          updated.config.inferenceSetup,
          const AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.user,
            baseProfileId: 'legacy-profile',
            thinkingModelOverrideId: 'model-config-1',
          ),
        );
      });

      test(
        'clearing the only direct model produces explicit no setup',
        () async {
          final identity = makeIdentity(
            config: const AgentConfig(
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                thinkingModelOverrideId: 'model-config-1',
              ),
            ),
          );
          when(
            () => mockAgentService.getAgent('agent-1'),
          ).thenAnswer((_) async => identity);

          await service.updateAgentThinkingModelOverride(
            agentId: 'agent-1',
            modelConfigId: null,
          );

          final updated =
              verify(
                    () => mockSyncService.upsertEntity(captureAny()),
                  ).captured.single
                  as AgentIdentityEntity;
          expect(updated.lifecycle, AgentLifecycle.dormant);
          expect(
            updated.config.inferenceSetup?.mode,
            AgentInferenceSetupMode.disabled,
          );
        },
      );

      test('model override throws when the agent is missing', () async {
        when(
          () => mockAgentService.getAgent('missing'),
        ).thenAnswer((_) async => null);

        await expectLater(
          () => service.updateAgentThinkingModelOverride(
            agentId: 'missing',
            modelConfigId: 'model-1',
          ),
          throwsStateError,
        );
      });
    });

    group('automatic updates', () {
      test(
        'turning off persists the preference, preserves pending freshness, '
        'and clears automation',
        () async {
          final now = DateTime(2026, 7, 20, 12);
          final identity = makeIdentity(
            config: const AgentConfig(
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          when(
            () => mockAgentService.getAgent('agent-1'),
          ).thenAnswer((_) async => identity);
          final pendingState = makeState().copyWith(
            nextWakeAt: now.add(const Duration(minutes: 2)),
            reportFreshAt: now.subtract(const Duration(minutes: 1)),
          );
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => pendingState);

          await withClock(Clock.fixed(now), () async {
            await service.updateAutomaticUpdates(
              agentId: 'agent-1',
              enabled: false,
            );
          });

          final updatedEntities = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final updatedIdentity = updatedEntities
              .whereType<AgentIdentityEntity>()
              .single;
          final updatedState = updatedEntities
              .whereType<AgentStateEntity>()
              .single;
          expect(updatedIdentity.config.automaticUpdatesEnabled, isFalse);
          expect(
            updatedIdentity.config.inferenceSetup,
            identity.config.inferenceSetup,
          );
          expect(updatedState.reportStaleAt, now);
          expect(updatedState.isReportStale, isTrue);
          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
        },
      );

      /// Wires the mocks an enable-path call reads: the agent, its (optional)
      /// state row, and the empty task-link list `restoreSubscriptionsForAgent`
      /// walks.
      void stubEnablePath({
        required AgentStateEntity? state,
        AgentLifecycle lifecycle = AgentLifecycle.active,
      }) {
        when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
          (_) async => makeIdentity(
            lifecycle: lifecycle,
            config: const AgentConfig(
              automaticUpdatesEnabled: false,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          ),
        );
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => state);
        when(
          () => mockRepository.getLinksFrom(
            'agent-1',
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer((_) async => []);
      }

      /// Asserts how many catch-up wakes the enable path enqueued. `verify`
      /// fails outright on zero matching calls, so the none case routes
      /// through `verifyNever`.
      void expectCatchUpWakes(int expected) {
        void call() => mockOrchestrator.enqueueManualWake(
          agentId: 'agent-1',
          reason: any(named: 'reason'),
          initiator: any(named: 'initiator'),
        );
        if (expected == 0) {
          verifyNever(call);
          return;
        }
        verify(call).called(expected);
      }

      test(
        'turning on restores subscriptions without an old countdown',
        () async {
          final identity = makeIdentity(
            config: const AgentConfig(
              automaticUpdatesEnabled: false,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          when(
            () => mockAgentService.getAgent('agent-1'),
          ).thenAnswer((_) async => identity);
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => null);
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer((_) async => []);

          await service.updateAutomaticUpdates(
            agentId: 'agent-1',
            enabled: true,
          );

          final updated =
              verify(
                    () => mockSyncService.upsertEntity(captureAny()),
                  ).captured.single
                  as AgentIdentityEntity;
          expect(updated.config.automaticUpdatesEnabled, isTrue);
          verify(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
          verifyNever(
            () => mockOrchestrator.restorePendingWake(
              agentId: any(named: 'agentId'),
              dueAt: any(named: 'dueAt'),
            ),
          );
        },
      );

      // Enabling the switch is the whole gesture: the user should not have to
      // follow it with a manual "wake agent" tap. One catch-up wake, never one
      // per change missed while automation was off.
      test(
        'turning on enqueues exactly one catch-up wake when stale',
        () async {
          final now = DateTime(2026, 7, 20, 12);
          stubEnablePath(
            state: makeState().copyWith(
              reportFreshAt: now.subtract(const Duration(minutes: 5)),
              reportStaleAt: now.subtract(const Duration(minutes: 1)),
            ),
          );

          await service.updateAutomaticUpdates(
            agentId: 'agent-1',
            enabled: true,
          );

          expectCatchUpWakes(1);
        },
      );

      // The token-saving half of the contract: a report nothing has
      // invalidated needs no refresh, so toggling right after a manual wake
      // costs nothing.
      test('turning on does not wake when the report is fresh', () async {
        final now = DateTime(2026, 7, 20, 12);
        stubEnablePath(
          state: makeState().copyWith(
            reportFreshAt: now,
            reportStaleAt: now.subtract(const Duration(minutes: 5)),
          ),
        );

        await service.updateAutomaticUpdates(agentId: 'agent-1', enabled: true);

        expectCatchUpWakes(0);
      });

      // An agent that has never reported has nothing to show; without this
      // wake its card stays empty until the next task edit.
      test('turning on wakes when no report has ever been produced', () async {
        stubEnablePath(state: makeState());

        await service.updateAutomaticUpdates(agentId: 'agent-1', enabled: true);

        expectCatchUpWakes(1);
      });

      // Regression: `reportFreshAt` is only written by a wake that cleared a
      // stale mark, so a report nothing ever invalidated has none. Reading
      // that as "never reported" bought a paid wake on every switch-on.
      test('turning on does not wake for a current report that was never '
          'marked stale', () async {
        stubEnablePath(state: makeState());
        when(
          () => mockRepository.getLatestReport('agent-1', any()),
        ).thenAnswer((_) async => makeTestReport(agentId: 'agent-1'));

        await service.updateAutomaticUpdates(agentId: 'agent-1', enabled: true);

        expectCatchUpWakes(0);
      });

      // A report written while automation was off armed no due-date wake,
      // and a fresh report owes no catch-up: switching on arms it directly.
      test('turning on arms the due-date wake without waking', () async {
        final now = DateTime(2026, 7, 20, 12);
        stubEnablePath(
          state: makeState().copyWith(
            reportFreshAt: now,
            reportStaleAt: now.subtract(const Duration(minutes: 5)),
          ),
        );

        await service.updateAutomaticUpdates(agentId: 'agent-1', enabled: true);

        expect(dueDateArmedAgentIds, ['agent-1']);
        expectCatchUpWakes(0);

        await service.updateAutomaticUpdates(
          agentId: 'agent-1',
          enabled: false,
        );
        expect(dueDateArmedAgentIds, ['agent-1']);
      });

      test('turning on an inactive agent neither enables runtime nor '
          'wakes', () async {
        stubEnablePath(state: null, lifecycle: AgentLifecycle.dormant);

        await service.updateAutomaticUpdates(agentId: 'agent-1', enabled: true);

        expectCatchUpWakes(0);
        expect(dueDateArmedAgentIds, isEmpty);
        verifyNever(
          () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
        );
      });

      test(
        'turning on a dormant project agent does not arm a fallback',
        () async {
          final state = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: DateTime(2026, 8, 14, 11),
            ),
          );
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
            (_) async => makeIdentity(
              kind: AgentKinds.projectAgent,
              lifecycle: AgentLifecycle.dormant,
              config: const AgentConfig(
                automaticUpdatesEnabled: false,
                inferenceSetup: AgentInferenceSetup(
                  mode: AgentInferenceSetupMode.configured,
                  origin: AgentInferenceSetupOrigin.user,
                  baseProfileId: 'profile-1',
                ),
              ),
            ),
          );
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => state);

          await service.updateAutomaticUpdates(
            agentId: 'agent-1',
            enabled: true,
          );

          final persistedStates = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<AgentStateEntity>();
          expect(persistedStates, isEmpty);
          verifyNever(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
          );
        },
      );

      test(
        'turning on a project agent arms its next update slot and wakes '
        'nothing now',
        () async {
          final now = DateTime(2026, 8, 14, 12);
          final state = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: DateTime(2026, 8, 14, 11),
            ),
            updatedAt: DateTime(2026, 8, 14, 10),
            vectorClock: const VectorClock({'peer-a': 7}),
          );
          final initialIdentity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: false,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          var identityReads = 0;
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer((
            _,
          ) async {
            identityReads += 1;
            return identityReads == 1
                ? initialIdentity
                : initialIdentity.copyWith(
                    config: initialIdentity.config.copyWith(
                      automaticUpdatesEnabled: true,
                    ),
                    updatedAt: now,
                  );
          });
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => state);
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentProject,
            ),
          ).thenAnswer(
            (_) async => [
              AgentLink.agentProject(
                id: 'project-link-1',
                fromId: 'agent-1',
                toId: 'project-1',
                createdAt: now,
                updatedAt: now,
                vectorClock: null,
              ),
            ],
          );

          await withClock(Clock.fixed(now), () {
            return service.updateAutomaticUpdates(
              agentId: 'agent-1',
              enabled: true,
            );
          });

          final syncedEntities = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          expect(syncedEntities.whereType<AgentStateEntity>(), isEmpty);
          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(armedAgentIds, ['agent-1']);
          expect(consumedAgentIds, isEmpty);
          final subscription =
              verify(
                    () => mockOrchestrator.addSubscription(captureAny()),
                  ).captured.single
                  as AgentSubscription;
          expect(subscription.id, 'agent-1_project_direct_project-1');
          expect(subscription.agentId, 'agent-1');
          expect(
            subscription.matchEntityIds,
            {projectEntityUpdateNotification('project-1')},
          );
          // It catches up in the armed slot, never with an immediate wake —
          // in any call shape.
          verifyNever(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              triggerTokens: any(named: 'triggerTokens'),
              workspaceKey: any(named: 'workspaceKey'),
              supersede: any(named: 'supersede'),
              initiator: any(named: 'initiator'),
            ),
          );
          verifyNever(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
            ),
          );
          // The shape the catch-up wake for other kinds uses.
          verifyNever(
            () => mockOrchestrator.enqueueManualWake(
              agentId: any(named: 'agentId'),
              reason: any(named: 'reason'),
              initiator: any(named: 'initiator'),
            ),
          );
        },
      );

      test(
        'project slot arming rechecks a concurrent opt-out',
        () async {
          final pendingState = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: DateTime(2026, 8, 14, 11),
            ),
          );
          final initialIdentity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: false,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          var identityReads = 0;
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer((
            _,
          ) async {
            identityReads += 1;
            return identityReads == 1
                ? initialIdentity
                : initialIdentity.copyWith(
                    config: initialIdentity.config.copyWith(
                      automaticUpdatesEnabled: false,
                    ),
                    updatedAt: DateTime(2026, 8, 14, 12, 1),
                  );
          });
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => pendingState);
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentProject,
            ),
          ).thenAnswer((_) async => []);

          await service.updateAutomaticUpdates(
            agentId: 'agent-1',
            enabled: true,
          );

          expect(identityReads, 2);
          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(armedAgentIds, isEmpty);
          expect(consumedAgentIds, ['agent-1']);
          verifyNever(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
          );
          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
        },
      );

      test(
        'project slot consuming rechecks a concurrent opt-in',
        () async {
          final currentIdentity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: true,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          when(
            () => mockAgentService.getAgent('agent-1'),
          ).thenAnswer((_) async => currentIdentity);
          final pendingState = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: DateTime(2026, 8, 14, 11),
            ),
          );
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => pendingState);
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentProject,
            ),
          ).thenAnswer((_) async => []);

          await service.updateAutomaticUpdates(
            agentId: 'agent-1',
            enabled: false,
          );

          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(armedAgentIds, ['agent-1']);
          expect(consumedAgentIds, isEmpty);
          verify(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
          verifyNever(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          );
        },
      );

      test(
        'turning off a project agent consumes its update slots and keeps '
        'its stale mark',
        () async {
          final now = DateTime(2026, 8, 14, 12);
          final pendingAt = DateTime(2026, 8, 14, 11);
          final state = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: pendingAt,
            ),
            reportStaleAt: pendingAt,
            updatedAt: DateTime(2026, 8, 14, 10),
            vectorClock: const VectorClock({'peer-a': 8}),
          );
          final existingReport = AgentDomainEntity.agentReport(
            id: 'project-report-1',
            agentId: 'agent-1',
            scope: AgentReportScopes.current,
            createdAt: DateTime(2026, 8, 14, 10, 30),
            vectorClock: null,
            content: 'Existing project report',
            confidence: 0.9,
          ) as AgentReportEntity;
          final identity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: true,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          var identityReads = 0;
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer((
            _,
          ) async {
            identityReads += 1;
            return identityReads == 1
                ? identity
                : identity.copyWith(
                    config: identity.config.copyWith(
                      automaticUpdatesEnabled: false,
                    ),
                    updatedAt: now,
                  );
          });
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => state);
          when(
            () => mockRepository.getLatestReport(
              'agent-1',
              AgentReportScopes.current,
            ),
          ).thenAnswer((_) async => existingReport);

          await withClock(Clock.fixed(now), () {
            return service.updateAutomaticUpdates(
              agentId: 'agent-1',
              enabled: false,
            );
          });

          // A pending slot exists only over a stale report, so there is no
          // stale mark to add and no freshness to claim.
          final syncedStates = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<AgentStateEntity>();
          expect(syncedStates, isEmpty);
          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(armedAgentIds, isEmpty);
          expect(consumedAgentIds, ['agent-1']);
        },
      );

      test(
        'post-commit enable failure still restores project runtime',
        () async {
          final now = DateTime(2026, 8, 14, 12);
          final pendingState = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: DateTime(2026, 8, 14, 11),
            ),
          );
          final disabledIdentity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: false,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          final enabledIdentity = disabledIdentity.copyWith(
            config: disabledIdentity.config.copyWith(
              automaticUpdatesEnabled: true,
            ),
            updatedAt: now,
          );
          var identityReads = 0;
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
            (_) async =>
                identityReads++ == 0 ? disabledIdentity : enabledIdentity,
          );
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => pendingState);
          when(
            () => mockRepository.getLinksFrom(
              'agent-1',
              type: AgentLinkTypes.agentProject,
            ),
          ).thenAnswer(
            (_) async => [
              AgentLink.agentProject(
                id: 'project-link-1',
                fromId: 'agent-1',
                toId: 'project-1',
                createdAt: now,
                updatedAt: now,
                vectorClock: null,
              ),
            ],
          );
          final failingSync = _PostCommitFailingAgentSyncService();
          when(() => failingSync.upsertEntity(any())).thenAnswer((_) async {});
          final failingService = TaskAgentService(
            domainLogger: MockDomainLogger(),
            agentService: mockAgentService,
            repository: mockRepository,
            orchestrator: mockOrchestrator,
            syncService: failingSync,
            updateNotifications: mockUpdateNotifications,
            armProjectUpdate: recordArm,
            cancelProjectUpdates: recordConsume,
          );

          await expectLater(
            withClock(Clock.fixed(now), () {
              return failingService.updateAutomaticUpdates(
                agentId: 'agent-1',
                enabled: true,
              );
            }),
            throwsA(isA<StateError>()),
          );

          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(armedAgentIds, ['agent-1']);
          verify(
            () => mockOrchestrator.enableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
          verify(() => mockOrchestrator.addSubscription(any())).called(1);
        },
      );

      test(
        'post-commit disable failure still clears project runtime',
        () async {
          final now = DateTime(2026, 8, 14, 12);
          final pendingAt = DateTime(2026, 8, 14, 11);
          final pendingState = makeState().copyWith(
            slots: makeState().slots.copyWith(
              activeProjectId: 'project-1',
              pendingProjectActivityAt: pendingAt,
            ),
          );
          final enabledIdentity = makeIdentity(
            kind: AgentKinds.projectAgent,
            config: const AgentConfig(
              automaticUpdatesEnabled: true,
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-1',
              ),
            ),
          );
          final disabledIdentity = enabledIdentity.copyWith(
            config: enabledIdentity.config.copyWith(
              automaticUpdatesEnabled: false,
            ),
            updatedAt: now,
          );
          var identityReads = 0;
          when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
            (_) async =>
                identityReads++ == 0 ? enabledIdentity : disabledIdentity,
          );
          when(
            () => mockRepository.getAgentState('agent-1'),
          ).thenAnswer((_) async => pendingState);
          final failingSync = _PostCommitFailingAgentSyncService();
          when(() => failingSync.upsertEntity(any())).thenAnswer((_) async {});
          final failingService = TaskAgentService(
            domainLogger: MockDomainLogger(),
            agentService: mockAgentService,
            repository: mockRepository,
            orchestrator: mockOrchestrator,
            syncService: failingSync,
            updateNotifications: mockUpdateNotifications,
            armProjectUpdate: recordArm,
            cancelProjectUpdates: recordConsume,
          );

          await expectLater(
            withClock(Clock.fixed(now), () {
              return failingService.updateAutomaticUpdates(
                agentId: 'agent-1',
                enabled: false,
              );
            }),
            throwsA(isA<StateError>()),
          );

          verifyNever(() => mockRepository.upsertEntity(any()));
          expect(consumedAgentIds, ['agent-1']);
          verify(
            () => mockOrchestrator.disableAutomaticUpdatesRuntime('agent-1'),
          ).called(1);
        },
      );

      test('turning off never wakes', () async {
        stubEnablePath(state: makeState());

        await service.updateAutomaticUpdates(
          agentId: 'agent-1',
          enabled: false,
        );

        expectCatchUpWakes(0);
      });

      test('cannot turn automation on without an inference setup', () async {
        final identity = makeIdentity(
          config: const AgentConfig(
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.disabled,
              origin: AgentInferenceSetupOrigin.user,
            ),
          ),
        );
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        await expectLater(
          () => service.updateAutomaticUpdates(
            agentId: 'agent-1',
            enabled: true,
          ),
          throwsStateError,
        );
        verifyNever(() => mockSyncService.upsertEntity(any()));
      });

      test('throws when the agent is missing', () async {
        when(
          () => mockAgentService.getAgent('missing'),
        ).thenAnswer((_) async => null);

        await expectLater(
          () => service.updateAutomaticUpdates(
            agentId: 'missing',
            enabled: false,
          ),
          throwsStateError,
        );
      });
    });

    group('updateWakeCadence', () {
      late List<AgentDomainEntity> written;

      setUp(() {
        written = [];
        when(() => mockSyncService.upsertEntity(any())).thenAnswer((inv) async {
          written.add(inv.positionalArguments.single as AgentDomainEntity);
        });
      });

      test('persists the choice, stamps the identity and mirrors it', () async {
        final at = DateTime(2026, 10, 4, 9);

        final found = await withClock(
          Clock.fixed(at),
          () => service.updateWakeCadence(
            agentId: 'agent-1',
            cadence: AgentWakeCadence.live,
          ),
        );

        expect(found, isTrue);
        final updated = written.single as AgentIdentityEntity;
        expect(updated.config.wakeCadence, AgentWakeCadence.live);
        expect(updated.updatedAt, at);
        verify(() => mockOrchestrator.mirrorTaskWakeCadence(updated)).called(1);
      });

      test('null makes the task follow its category again', () async {
        when(() => mockAgentService.getAgent('agent-1')).thenAnswer(
          (_) async => makeIdentity(
            config: const AgentConfig(wakeCadence: AgentWakeCadence.live),
          ),
        );

        await service.updateWakeCadence(agentId: 'agent-1', cadence: null);

        final updated = written.single as AgentIdentityEntity;
        expect(updated.config.wakeCadence, isNull);
      });

      test('an unchanged choice writes nothing but still mirrors', () async {
        final identity = makeIdentity(
          config: const AgentConfig(wakeCadence: AgentWakeCadence.hourly),
        );
        when(
          () => mockAgentService.getAgent('agent-1'),
        ).thenAnswer((_) async => identity);

        final found = await service.updateWakeCadence(
          agentId: 'agent-1',
          cadence: AgentWakeCadence.hourly,
        );

        expect(found, isTrue);
        expect(written, isEmpty);
        verify(
          () => mockOrchestrator.mirrorTaskWakeCadence(identity),
        ).called(1);
      });

      test('reports a missing agent and touches nothing', () async {
        when(
          () => mockAgentService.getAgent('gone'),
        ).thenAnswer((_) async => null);

        final found = await service.updateWakeCadence(
          agentId: 'gone',
          cadence: AgentWakeCadence.live,
        );

        expect(found, isFalse);
        expect(written, isEmpty);
        verifyNever(() => mockOrchestrator.mirrorTaskWakeCadence(any()));
      });
    });
  });
}
