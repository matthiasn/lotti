import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart' as drift;
import 'package:http/http.dart' as http;
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart' as agent_model;
import 'package:lotti/classes/agents/agent_link_slot.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_enums.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/notification_entity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/onboarding_event.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/saved_task_filter.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/database/outbox_status.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/agents/model/template_performance_metrics.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/wake/wake_audit.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/database/embedding_register.dart';
import 'package:lotti/features/ai/database/objectbox_embedding_entity.dart';
import 'package:lotti/features/ai/embedding_sync/synced_embedding_sink.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/services/profile_automation_service.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/history/domain/history_entry.dart';
import 'package:lotti/features/recent_searches/domain/recent_search.dart';
import 'package:lotti/features/sync/deep_backfill/deep_backfill_store.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_protocol.dart';
import 'package:lotti/features/sync/subscription/sync_subscription_api.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/services/logging_domains.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';
import 'package:research_package/model.dart';

import '../classes/task_document_fixtures.dart';
import '../mocks/mocks.dart';
import '../test_data/test_data.dart';

// Real fallback values for sealed unions used with mocktail

final JournalEntity fallbackJournalEntity = testTextEntry;

final AiConsumptionEvent fallbackAiConsumptionEvent = AiConsumptionEvent(
  id: 'fallback-consumption-event',
  createdAt: DateTime.fromMillisecondsSinceEpoch(0),
  providerType: InferenceProviderType.melious,
  responseType: AiConsumptionResponseType.agentTurn,
  vectorClock: null,
);

const AiAttributionStart fallbackAiAttributionStart = AiAttributionStart(
  workType: AiWorkType.textGeneration,
  initiator: AiActorSnapshot(
    type: AiActorType.human,
    id: 'fallback-human',
    displayName: 'Fallback Human',
    humanPrincipalId: 'fallback-human',
  ),
  trigger: AiTriggerSnapshot(type: AiTriggerType.manual),
);

final AiWorkAttribution fallbackAiWorkAttribution = AiWorkAttribution(
  id: 'fallback-attribution',
  workType: AiWorkType.textGeneration,
  status: AiWorkStatus.succeeded,
  initiator: fallbackAiAttributionStart.initiator,
  trigger: fallbackAiAttributionStart.trigger,
  startedAt: DateTime(2024),
  completedAt: DateTime(2024),
  vectorClock: const VectorClock({}),
);

final ProjectEntry fallbackProjectEntry = JournalEntity.project(
  meta: Metadata(
    id: 'fallback-project-id',
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
    dateFrom: DateTime.fromMillisecondsSinceEpoch(0),
    dateTo: DateTime.fromMillisecondsSinceEpoch(0),
  ),
  data: ProjectData(
    title: 'Fallback Project',
    status: ProjectStatus.open(
      id: 'fallback-status-id',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      utcOffset: 0,
    ),
    dateFrom: DateTime.fromMillisecondsSinceEpoch(0),
    dateTo: DateTime.fromMillisecondsSinceEpoch(0),
  ),
) as ProjectEntry;

const CheckInData fallbackCheckInData = CheckInData(
  relationshipId: 'fallback-relationship-id',
  interactionType: CheckInInteractionType.other,
);

final CheckInEntry fallbackCheckInEntry = JournalEntity.checkIn(
  meta: Metadata(
    id: 'fallback-check-in-id',
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
    dateFrom: DateTime.fromMillisecondsSinceEpoch(0),
    dateTo: DateTime.fromMillisecondsSinceEpoch(0),
  ),
  data: fallbackCheckInData,
) as CheckInEntry;

final RelationshipEntry fallbackRelationshipEntry = JournalEntity.relationship(
  meta: Metadata(
    id: 'fallback-relationship-id',
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
    dateFrom: DateTime.fromMillisecondsSinceEpoch(0),
    dateTo: DateTime.fromMillisecondsSinceEpoch(0),
  ),
  data: RelationshipData(
    title: 'Fallback Person',
    status: RelationshipStatus.active(
      id: 'fallback-status-id',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      utcOffset: 0,
    ),
  ),
) as RelationshipEntry;

final RelationshipData fallbackRelationshipData =
    fallbackRelationshipEntry.data;

const SyncMessage fallbackSyncMessage = SyncJournalEntity(
  id: 'fallback-id',
  jsonPath: '/tmp/fallback.json',
  vectorClock: null,
  status: SyncEntryStatus.initial,
);

const SavedTaskFilter fallbackSavedTaskFilter = SavedTaskFilter(
  id: 'fallback-saved-filter',
  name: 'Fallback',
  filter: TasksFilter(),
);

final AiConfig fallbackAiConfig = AiConfig.inferenceProvider(
  id: 'config-id',
  baseUrl: 'http://example.com',
  apiKey: 'key',
  name: 'name',
  createdAt: DateTime.fromMillisecondsSinceEpoch(0),
  inferenceProviderType: InferenceProviderType.openAi,
);

/// A writing skill from the library, for `any()` on `DocumentSkillLibrary`.
final DocumentSkill fallbackDocumentSkill = DocumentSkill(
  skill: findDocumentSkillDefault(documentSkillGeneralId)!,
  defaultSkill: findDocumentSkillDefault(documentSkillGeneralId),
);

/// An inference route — a provider and one of its models — for
/// `any(named: 'target')` on `AudioTranscriptionService.proposeCorrections`
/// and the like.
final ({AiConfigInferenceProvider provider, AiConfigModel model})
fallbackInferenceRoute = (
  provider: fallbackAiConfig as AiConfigInferenceProvider,
  model: AiConfig.model(
    id: 'fallback-model',
    name: 'Fallback model',
    providerModelId: 'fallback-model',
    inferenceProviderId: 'config-id',
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: false,
  ) as AiConfigModel,
);

/// A row builder, for `any(named: 'build')` on `NotificationRepository.armEpisode`.
NotificationEntity fallbackNotificationBuild(NotificationMeta meta) =>
    fallbackNotificationEntity;

final NotificationEntity fallbackNotificationEntity =
    NotificationEntity.taskSuggestion(
      meta: NotificationMeta(
        id: 'fallback-notification-id',
        createdAt: DateTime.fromMillisecondsSinceEpoch(0),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
        scheduledFor: DateTime.fromMillisecondsSinceEpoch(0),
        vectorClock: const VectorClock({'fallback-host': 0}),
        originatingHostId: 'fallback-host',
      ),
      linkedTaskId: 'fallback-task-id',
      suggestionCount: 1,
      title: 'Fallback',
      body: 'Fallback notification',
    );

const ConfigFlag fallbackConfigFlag = ConfigFlag(
  name: 'fallback-flag',
  description: 'fallback',
  status: false,
);

final SurveyData fallbackSurveyData = SurveyData(
  taskResult: RPTaskResult(identifier: 'fallback-survey'),
  scoreDefinitions: const {},
  calculatedScores: const {},
);

/// Stand-in for a health sample, for `any()` matchers on the quantitative
/// create/update paths.
final QuantitativeData fallbackQuantitativeData =
    QuantitativeData.discreteQuantityData(
      dateFrom: DateTime(2024),
      dateTo: DateTime(2024),
      value: 0,
      dataType: 'HealthDataType.STEPS',
      unit: 'COUNT',
    );

final Checklist fallbackChecklist = Checklist(
  meta: Metadata(
    id: 'fallback-checklist',
    createdAt: DateTime(2024, 3, 15),
    updatedAt: DateTime(2024, 3, 15),
    dateFrom: DateTime(2024, 3, 15),
    dateTo: DateTime(2024, 3, 15),
  ),
  data: const ChecklistData(
    title: 'Fallback Checklist',
    linkedChecklistItems: [],
    linkedTasks: [],
  ),
);

final ChecklistItem fallbackChecklistItem = ChecklistItem(
  meta: Metadata(
    id: 'fallback-checklist-item',
    createdAt: DateTime(2024, 3, 15),
    updatedAt: DateTime(2024, 3, 15),
    dateFrom: DateTime(2024, 3, 15),
    dateTo: DateTime(2024, 3, 15),
  ),
  data: const ChecklistItemData(
    title: 'Fallback Item',
    isChecked: false,
    linkedChecklists: [],
  ),
);

FutureOr<AgentStateEntity?> _fallbackAgentStateUpdate(
  AgentStateEntity state,
) => state;

/// A deep-backfill store for `any()` matchers; never read.
class FallbackDeepBackfillStore extends DeepBackfillStore {
  const new();

  @override
  SyncSequencePayloadType get payloadType =>
      SyncSequencePayloadType.journalEntity;

  @override
  Future<int> count() => throw UnimplementedError();

  @override
  Stream<void> get changes => throw UnimplementedError();

  @override
  Future<List<DeepBackfillRow>> page({
    required String? after,
    required int limit,
  }) => throw UnimplementedError();

  @override
  Future<Map<String, VectorClock?>> range({
    required String? start,
    required String? end,
  }) => throw UnimplementedError();

  @override
  Future<int> enqueueCurrent(
    Set<String> ids, {
    required Set<String> withMedia,
  }) => throw UnimplementedError();
}

/// Registers all commonly used fallback values for mocktail in one call.
///
/// Call this in `setUpAll()` or `setUp()` instead of scattering individual
/// `registerFallbackValue()` calls across test files. Safe to call multiple
/// times — mocktail deduplicates internally.
void registerAllFallbackValues() {
  registerFallbackValue((from: '', to: ''));
  registerFallbackValue(FakeDayProcessingJob());
  registerFallbackValue(const SyncIsolateGetSnapshot());
  registerFallbackValue(
    const HistoryTarget(
      kind: HistoryEntityKind.task,
      entityId: 'fallback',
      route: '/tasks/fallback',
    ),
  );
  registerFallbackValue(Future<void>.value());
  registerFallbackValue(TaskDocumentAuthor.user);
  final codingPromptSkill = findBuiltInSkill(skillPromptGenId)!;
  registerFallbackValue(codingPromptSkill);
  registerFallbackValue(
    ResolvedProfile(
      thinkingModelId: 'fallback',
      thinkingProvider: fallbackAiConfig as AiConfigInferenceProvider,
    ),
  );
  registerFallbackValue(
    const AiArtifactReference(type: AiArtifactType.journalEntry, id: 'x'),
  );
  const fallbackRegister = EmbeddingRegister(
    entityId: 'fallback',
    modelId: 'fallback',
    entityType: 'fallback',
    contentHash: '',
  );
  registerFallbackValue(fallbackRegister);
  registerFallbackValue(
    const IncomingEmbeddingVersion(register: fallbackRegister),
  );
  registerFallbackValue(
    EmbeddingRegisterEntity(
      registerId: 'fallback',
      entityId: 'fallback',
      modelId: 'fallback',
      entityType: 'fallback',
      vectorClock: '',
      sourceVectorClock: '',
      contentHash: '',
      deleted: false,
      taskId: '',
      subtype: '',
      originatingHostId: '',
      updatedAt: DateTime.utc(2026),
    ),
  );
  registerFallbackValue(Uint8List(0));
  registerFallbackValue(http.Request('GET', Uri.parse('https://example.test')));
  // Services taking a `BuildContext` (EntryCreationService's sheets) are
  // verified with `any()` for it.
  registerFallbackValue(MockBuildContext());
  // Sealed union / abstract class fallbacks (need real instances)
  registerFallbackValue(fallbackJournalEntity);
  registerFallbackValue(fallbackProjectEntry);
  registerFallbackValue(fallbackRelationshipEntry);
  registerFallbackValue(testRehearsalEvent);
  registerFallbackValue(
    const NudgeBrief(
      headline: '',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.steady,
    ),
  );
  registerFallbackValue(fallbackRelationshipData);
  registerFallbackValue(GoalCheckInWeight.context);
  registerFallbackValue(<RecalledObservation>[]);
  registerFallbackValue(fallbackCheckInEntry);
  registerFallbackValue(fallbackCheckInData);
  registerFallbackValue(fallbackSyncMessage);
  registerFallbackValue(const FallbackDeepBackfillStore());
  registerFallbackValue(MockEvent());
  registerFallbackValue(MockPreparedSyncEvent());
  registerFallbackValue(fallbackAiConfig);
  registerFallbackValue(fallbackDocumentSkill);
  registerFallbackValue(fallbackInferenceRoute);
  registerFallbackValue(fallbackSavedTaskFilter);
  registerFallbackValue(fallbackNotificationEntity);
  registerFallbackValue(fallbackNotificationBuild);
  registerFallbackValue(fallbackConfigFlag);
  registerFallbackValue(fallbackSurveyData);
  registerFallbackValue(fallbackQuantitativeData);
  registerFallbackValue(FakeLaunchOptions());
  registerFallbackValue(EntryLinkType.basic);
  registerFallbackValue(const Locale('en'));
  registerFallbackValue(NudgeBannerSnoozeDuration.oneHour);

  // Logging
  registerFallbackValue(LogDomain.general);
  registerFallbackValue(WakeDecisionCause.allowed);
  registerFallbackValue(InsightLevel.info);
  registerFallbackValue(StackTrace.empty);

  // AI skill types (for hasAutomatedSkillType stubs with `any()`)
  registerFallbackValue(SkillType.transcription);

  // Notification token sets (for UpdateNotifications.notify stubs with
  // `any()`)
  registerFallbackValue(<String>{});

  // Fake classes from mocks.dart
  registerFallbackValue(FakeMetadata());
  registerFallbackValue(FakeDashboardDefinition());
  registerFallbackValue(FakeHabitDefinition());
  registerFallbackValue(FakeCategoryDefinition());
  registerFallbackValue(FakeEntryText());
  registerFallbackValue(FakeEventData());
  registerFallbackValue(const AppleMoment(title: ''));
  registerFallbackValue((from: DateTime(2026), to: DateTime(2026)));
  registerFallbackValue(FakeTaskData());
  registerFallbackValue(FakeTask());
  registerFallbackValue(FakeImageData());
  registerFallbackValue(FakeAudioData());
  registerFallbackValue(FakeAiResponseData());
  registerFallbackValue(FakeJournalAudio());
  registerFallbackValue(FakePlayable());
  registerFallbackValue(FakeMeasurementData());
  registerFallbackValue(FakeHabitCompletionData());
  registerFallbackValue(FakeAiConfigPrompt());
  registerFallbackValue(FakeAiConfigModel());
  registerFallbackValue(FakeAiConfigInferenceProvider());
  registerFallbackValue(FakeChecklistData());
  registerFallbackValue(FakeChecklistItemData());
  registerFallbackValue(<ChecklistItemData>[]);
  // The change `ChecklistRepository.updateChecklist` applies to the stored
  // checklist data.
  registerFallbackValue((ChecklistData stored) => stored);
  // The change `ChecklistRepository.updateTaskChecklistIds` applies to the
  // stored checklist ids of a task.
  registerFallbackValue((List<String> stored) => stored);
  registerFallbackValue(
    const GoalCriterion.habit(
      criterionId: 'fallback',
      habitId: 'fallback',
      window: GoalWindow.day(),
      targetCount: 1,
    ),
  );
  registerFallbackValue(WakeInitiator.user);
  registerFallbackValue(EveningPlanData(planDate: DateTime(2024)));
  // The change `PersistenceLogic.updateTask` and
  // `JournalRepository.updateTask` apply to the stored task data.
  registerFallbackValue((TaskData stored) => stored);
  registerFallbackValue((Task stored) => true);
  // The change `PersistenceLogic.updateEntity` applies to the stored entry.
  registerFallbackValue((JournalEntity stored) => stored);
  // The change `JournalRepository.changeEventData` applies to the stored
  // event data.
  registerFallbackValue((EventData stored) => stored);
  // The change `ChecklistRepository.updateChecklistItem` applies to the
  // stored item data.
  registerFallbackValue((ChecklistItemData stored) => stored);
  registerFallbackValue(fallbackChecklist);
  registerFallbackValue(fallbackChecklistItem);
  registerFallbackValue(OnboardingEventName.appFirstSeen);

  // Agent domain entity fallbacks
  registerFallbackValue(
    AgentDomainEntity.agent(
      id: 'fallback-agent-id',
      agentId: 'fallback-agent-id',
      kind: 'task_agent',
      displayName: 'Fallback Agent',
      lifecycle: AgentLifecycle.active,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: 'fallback-state-id',
      config: const AgentConfig(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
    ),
  );
  registerFallbackValue(_fallbackAgentStateUpdate);
  registerFallbackValue(
    AgentDomainEntity.goalSpecVersion(
      id: 'fallback-goal-spec-id',
      agentId: 'fallback-agent-id',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Fallback goal',
      statement: 'Fallback goal',
      criteria: const GoalCriterion.allOf(
        criterionId: 'fallback',
        criteria: [],
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
    ) as GoalSpecVersionEntity,
  );
  registerFallbackValue(
    agent_model.AgentLink.basic(
      id: 'fallback-link-id',
      fromId: 'fallback-from-id',
      toId: 'fallback-to-id',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
    ),
  );

  registerFallbackValue(const AgentLinkSlot.soul('fallback-template-id'));

  // Agent repository fallback (for setter verification with `any()`)
  registerFallbackValue(MockAgentRepository());
  registerFallbackValue(MockAgentWakeCoordinator());

  // Captured input sources (compaction summarizer stubs with `any()`)
  registerFallbackValue(const <RenderedSource>[]);

  // Staged retractions list (wake-output writer stubs applyStaged with `any()`)
  registerFallbackValue(const <StagedRetraction>[]);

  // Agent database fallbacks
  registerFallbackValue(
    WakeRunLogData(
      runKey: 'fallback-run-key',
      agentId: 'fallback-agent-id',
      reason: 'subscription',
      threadId: 'fallback-thread-id',
      status: 'queued',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    ),
  );

  // Agent config fallback
  registerFallbackValue(const AgentConfig());
  registerFallbackValue(const DayAgentConfig());
  registerFallbackValue(
    const AgentInferenceSetup(
      mode: AgentInferenceSetupMode.disabled,
      origin: AgentInferenceSetupOrigin.user,
    ),
  );

  // Agent subscription fallback
  registerFallbackValue(
    AgentSubscription(
      id: 'fallback-sub',
      agentId: 'fallback-agent',
      matchEntityIds: const {},
    ),
  );

  // Agent domain entity variant fallbacks
  registerFallbackValue(
    AgentDomainEntity.unknown(
      id: 'fallback-unknown',
      agentId: 'fallback-unknown-agent',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    ),
  );

  // SyncMessage variant fallbacks
  registerFallbackValue(
    const SyncMessage.agentEntity(status: SyncEntryStatus.initial),
  );
  registerFallbackValue(
    const SyncMessage.agentLink(status: SyncEntryStatus.initial),
  );
  registerFallbackValue(
    SyncMessage.agentWakeCoordination(
      agentId: '',
      kind: AgentWakeCoordinationKind.claim,
      watermark: const {},
      readsPrivate: false,
      definitionsDigest: 'sha256-v1:definitions',
      runKey: '',
      hostId: '',
      sentAt: DateTime(2024, 3, 15),
    ),
  );

  // Sync-related fallbacks
  registerFallbackValue(const VectorClock({}));
  registerFallbackValue(SyncSequencePayloadType.journalEntity);

  // Enum fallbacks
  registerFallbackValue(ChangeSource.user);
  registerFallbackValue(AiConfigType.inferenceProvider);
  registerFallbackValue(
    taskDocumentEntry(clock: const {'a': 1}, id: 'fallback'),
  );
  registerFallbackValue(AgentMilestone.wakeCompleted);
  registerFallbackValue(AgentMessageKind.system);
  registerFallbackValue(AgentInferenceSetupOrigin.user);

  // Profile-automation result fallback (used by synced-audio-inference
  // dispatcher and skill-inference runner tests via `any()`).
  registerFallbackValue(AutomationResult.notHandled);

  registerFallbackValue(
    const TemplatePerformanceMetrics(
      templateId: 'fallback-template',
      totalWakes: 0,
      successCount: 0,
      failureCount: 0,
      successRate: 0,
      averageDuration: null,
      firstWakeAt: null,
      lastWakeAt: null,
      activeInstanceCount: 0,
    ),
  );
  registerFallbackValue(
    AgentDomainEntity.agentTemplate(
      id: 'fallback-tpl',
      agentId: 'fallback-tpl',
      displayName: 'Fallback',
      kind: AgentTemplateKind.taskAgent,
      modelId: 'models/fallback',
      categoryIds: const {},
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
    ) as AgentTemplateEntity,
  );
  registerFallbackValue(
    AgentDomainEntity.agentTemplateVersion(
      id: 'fallback-ver',
      agentId: 'fallback-tpl',
      version: 1,
      status: AgentTemplateVersionStatus.active,
      directives: 'fallback',
      authoredBy: 'system',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
    ) as AgentTemplateVersionEntity,
  );

  // Change set fallbacks
  registerFallbackValue(
    AgentDomainEntity.changeSet(
      id: 'fallback-cs',
      agentId: 'fallback-agent',
      taskId: 'fallback-task',
      threadId: 'fallback-thread',
      runKey: 'fallback-run',
      status: ChangeSetStatus.pending,
      items: const [
        ChangeItem(
          toolName: 'fallback_tool',
          args: {},
          humanSummary: 'Fallback',
        ),
      ],
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
    ) as ChangeSetEntity,
  );
  registerFallbackValue(
    AgentDomainEntity.changeDecision(
      id: 'fallback-cd',
      agentId: 'fallback-agent',
      changeSetId: 'fallback-cs',
      itemIndex: 0,
      toolName: 'fallback_tool',
      verdict: ChangeDecisionVerdict.confirmed,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
      taskId: 'fallback-task',
      humanSummary: 'Fallback decision',
      args: const {'title': 'Fallback recommendation'},
    ) as ChangeDecisionEntity,
  );

  // Logging enum fallbacks
  registerFallbackValue(InsightLevel.info);
  registerFallbackValue(InsightType.log);

  // The change `JournalRepository.changeLink` applies to the stored link.
  registerFallbackValue((EntryLink stored) => stored);

  // EntryLink fallback (for sealed union matching with any())
  registerFallbackValue(
    EntryLink.basic(
      id: 'fallback-link',
      fromId: 'fallback-from',
      toId: 'fallback-to',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      vectorClock: null,
    ),
  );

  // Drift companion fallbacks (for mocked DB operations).
  registerFallbackValue(
    OutboxCompanion(
      status: drift.Value(OutboxStatus.pending.index),
    ),
  );

  // Recording configuration fallback
  registerFallbackValue(const RecordConfig());

  // Common builtin fallbacks
  registerFallbackValue(StackTrace.empty);
  registerFallbackValue(Duration.zero);
  registerFallbackValue(Uri());
  registerFallbackValue(<String>{});
  registerFallbackValue(DateTime(2024));
  registerFallbackValue(EntryFlag.none);
  registerFallbackValue(Float32List(0));
  registerFallbackValue(<int>[]);
  registerFallbackValue(<String>[]);
  registerFallbackValue(<RecentSearch>[]);
  registerFts5Fallbacks();

  // AI response data fallback
  registerFallbackValue(
    const AiResponseData(
      model: 'fallback-model',
      systemMessage: '',
      prompt: '',
      thoughts: '',
      response: '',
    ),
  );

  // AI consumption event fallback (recorder/repository mocks).
  registerFallbackValue(fallbackAiConsumptionEvent);
  registerFallbackValue(fallbackAiAttributionStart);
  registerFallbackValue(fallbackAiWorkAttribution);
  registerFallbackValue(AiWorkStatus.succeeded);

  registerFallbackValue(HabitCompletionType.success);
  registerFallbackValue(SyncSubscriptionPlan.monthly);
  registerFallbackValue(
    const SyncEntitlement(id: 'fallback', authSecret: 'fallback'),
  );
}

/// The fallbacks `test/helpers/fts5_stubs.dart` matches `Fts5Db` calls with.
/// [registerAllFallbackValues] includes them; `stubFts5Db` registers them
/// itself, for a file that registers nothing else.
void registerFts5Fallbacks() {
  registerFallbackValue(<JournalEntity>[]);
  registerFallbackValue(MockJournalDb());
  registerFallbackValue(measurableWater);
}
