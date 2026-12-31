// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_domain_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AgentQueryChatEventEntity _$AgentQueryChatEventEntityFromJson(
  Map<String, dynamic> json,
) => AgentQueryChatEventEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  chatId: json['chatId'] as String,
  data: QueryChatEventData.fromJson(json['data'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AgentQueryChatEventEntityToJson(
  AgentQueryChatEventEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'chatId': instance.chatId,
  'data': instance.data,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

AgentIdentityEntity _$AgentIdentityEntityFromJson(Map<String, dynamic> json) =>
    AgentIdentityEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      kind: json['kind'] as String,
      displayName: json['displayName'] as String,
      lifecycle: $enumDecode(_$AgentLifecycleEnumMap, json['lifecycle']),
      mode: $enumDecode(_$AgentInteractionModeEnumMap, json['mode']),
      allowedCategoryIds: (json['allowedCategoryIds'] as List<dynamic>)
          .map((e) => e as String)
          .toSet(),
      currentStateId: json['currentStateId'] as String,
      config: AgentConfig.fromJson(json['config'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      destroyedAt: json['destroyedAt'] == null
          ? null
          : DateTime.parse(json['destroyedAt'] as String),
      lifecycleUpdatedAt: json['lifecycleUpdatedAt'] == null
          ? null
          : DateTime.parse(json['lifecycleUpdatedAt'] as String),
      userStoppedAt: json['userStoppedAt'] == null
          ? null
          : DateTime.parse(json['userStoppedAt'] as String),
      userStopLifecycle: $enumDecodeNullable(
        _$AgentLifecycleEnumMap,
        json['userStopLifecycle'],
      ),
      userResumedAt: json['userResumedAt'] == null
          ? null
          : DateTime.parse(json['userResumedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AgentIdentityEntityToJson(
  AgentIdentityEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'kind': instance.kind,
  'displayName': instance.displayName,
  'lifecycle': _$AgentLifecycleEnumMap[instance.lifecycle]!,
  'mode': _$AgentInteractionModeEnumMap[instance.mode]!,
  'allowedCategoryIds': instance.allowedCategoryIds.toList(),
  'currentStateId': instance.currentStateId,
  'config': instance.config,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'destroyedAt': instance.destroyedAt?.toIso8601String(),
  'lifecycleUpdatedAt': instance.lifecycleUpdatedAt?.toIso8601String(),
  'userStoppedAt': instance.userStoppedAt?.toIso8601String(),
  'userStopLifecycle': _$AgentLifecycleEnumMap[instance.userStopLifecycle],
  'userResumedAt': instance.userResumedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$AgentLifecycleEnumMap = {
  AgentLifecycle.created: 'created',
  AgentLifecycle.active: 'active',
  AgentLifecycle.dormant: 'dormant',
  AgentLifecycle.destroyed: 'destroyed',
};

const _$AgentInteractionModeEnumMap = {
  AgentInteractionMode.autonomous: 'autonomous',
  AgentInteractionMode.interactive: 'interactive',
  AgentInteractionMode.hybrid: 'hybrid',
};

AgentStateEntity _$AgentStateEntityFromJson(
  Map<String, dynamic> json,
) => AgentStateEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  slots: AgentSlots.fromJson(json['slots'] as Map<String, dynamic>),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  revision: (json['revision'] as num?)?.toInt() ?? 0,
  lastWakeAt: json['lastWakeAt'] == null
      ? null
      : DateTime.parse(json['lastWakeAt'] as String),
  nextWakeAt: json['nextWakeAt'] == null
      ? null
      : DateTime.parse(json['nextWakeAt'] as String),
  sleepUntil: json['sleepUntil'] == null
      ? null
      : DateTime.parse(json['sleepUntil'] as String),
  scheduledWakeAt: json['scheduledWakeAt'] == null
      ? null
      : DateTime.parse(json['scheduledWakeAt'] as String),
  recentHeadMessageId: json['recentHeadMessageId'] as String?,
  latestSummaryMessageId: json['latestSummaryMessageId'] as String?,
  consecutiveFailureCount:
      (json['consecutiveFailureCount'] as num?)?.toInt() ?? 0,
  wakeCounter: json['wakeCounterByHost'] == null
      ? const GCounter.empty()
      : GCounter.fromJson(json['wakeCounterByHost'] as Map<String, dynamic>),
  processedCounterByHost:
      (json['processedCounterByHost'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {},
  toolCounterByKey:
      (json['toolCounterByKey'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {},
  dailyWakes: json['dailyWakesByDayHost'] == null
      ? const GCounter.empty()
      : GCounter.fromJson(json['dailyWakesByDayHost'] as Map<String, dynamic>),
  reportStaleAt: json['reportStaleAt'] == null
      ? null
      : DateTime.parse(json['reportStaleAt'] as String),
  reportFreshAt: json['reportFreshAt'] == null
      ? null
      : DateTime.parse(json['reportFreshAt'] as String),
  lastWakeFailedAt: json['lastWakeFailedAt'] == null
      ? null
      : DateTime.parse(json['lastWakeFailedAt'] as String),
  awaitingContent: json['awaitingContent'] as bool? ?? false,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AgentStateEntityToJson(AgentStateEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'slots': instance.slots,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'revision': instance.revision,
      'lastWakeAt': instance.lastWakeAt?.toIso8601String(),
      'nextWakeAt': instance.nextWakeAt?.toIso8601String(),
      'sleepUntil': instance.sleepUntil?.toIso8601String(),
      'scheduledWakeAt': instance.scheduledWakeAt?.toIso8601String(),
      'recentHeadMessageId': instance.recentHeadMessageId,
      'latestSummaryMessageId': instance.latestSummaryMessageId,
      'consecutiveFailureCount': instance.consecutiveFailureCount,
      'wakeCounterByHost': instance.wakeCounter,
      'processedCounterByHost': instance.processedCounterByHost,
      'toolCounterByKey': instance.toolCounterByKey,
      'dailyWakesByDayHost': instance.dailyWakes,
      'reportStaleAt': instance.reportStaleAt?.toIso8601String(),
      'reportFreshAt': instance.reportFreshAt?.toIso8601String(),
      'lastWakeFailedAt': instance.lastWakeFailedAt?.toIso8601String(),
      'awaitingContent': instance.awaitingContent,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

AgentMessageEntity _$AgentMessageEntityFromJson(Map<String, dynamic> json) =>
    AgentMessageEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      threadId: json['threadId'] as String,
      kind: $enumDecode(_$AgentMessageKindEnumMap, json['kind']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      metadata: AgentMessageMetadata.fromJson(
        json['metadata'] as Map<String, dynamic>,
      ),
      prevMessageId: json['prevMessageId'] as String?,
      contentEntryId: json['contentEntryId'] as String?,
      triggerSourceId: json['triggerSourceId'] as String?,
      summaryStartMessageId: json['summaryStartMessageId'] as String?,
      summaryEndMessageId: json['summaryEndMessageId'] as String?,
      summaryDepth: (json['summaryDepth'] as num?)?.toInt() ?? 0,
      tokensApprox: (json['tokensApprox'] as num?)?.toInt() ?? 0,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AgentMessageEntityToJson(AgentMessageEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'threadId': instance.threadId,
      'kind': _$AgentMessageKindEnumMap[instance.kind]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'metadata': instance.metadata,
      'prevMessageId': instance.prevMessageId,
      'contentEntryId': instance.contentEntryId,
      'triggerSourceId': instance.triggerSourceId,
      'summaryStartMessageId': instance.summaryStartMessageId,
      'summaryEndMessageId': instance.summaryEndMessageId,
      'summaryDepth': instance.summaryDepth,
      'tokensApprox': instance.tokensApprox,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$AgentMessageKindEnumMap = {
  AgentMessageKind.observation: 'observation',
  AgentMessageKind.user: 'user',
  AgentMessageKind.thought: 'thought',
  AgentMessageKind.action: 'action',
  AgentMessageKind.toolResult: 'toolResult',
  AgentMessageKind.summary: 'summary',
  AgentMessageKind.system: 'system',
};

AgentMessagePayloadEntity _$AgentMessagePayloadEntityFromJson(
  Map<String, dynamic> json,
) => AgentMessagePayloadEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  content: json['content'] as Map<String, dynamic>,
  contentType: json['contentType'] as String? ?? 'application/json',
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AgentMessagePayloadEntityToJson(
  AgentMessagePayloadEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'content': instance.content,
  'contentType': instance.contentType,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

AgentReportEntity _$AgentReportEntityFromJson(Map<String, dynamic> json) =>
    AgentReportEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      scope: json['scope'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      content: json['content'] as String? ?? '',
      tldr: json['tldr'] as String?,
      oneLiner: json['oneLiner'] as String?,
      episode: json['episode'] as String?,
      sections:
          (json['sections'] as List<dynamic>?)
              ?.map(
                (e) => AgentReportSection.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <AgentReportSection>[],
      confidence: (json['confidence'] as num?)?.toDouble(),
      provenance: json['provenance'] as Map<String, dynamic>? ?? const {},
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      threadId: json['threadId'] as String?,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AgentReportEntityToJson(AgentReportEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'scope': instance.scope,
      'createdAt': instance.createdAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'content': instance.content,
      'tldr': instance.tldr,
      'oneLiner': instance.oneLiner,
      'episode': instance.episode,
      'sections': instance.sections,
      'confidence': instance.confidence,
      'provenance': instance.provenance,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'threadId': instance.threadId,
      'runtimeType': instance.$type,
    };

AgentReportHeadEntity _$AgentReportHeadEntityFromJson(
  Map<String, dynamic> json,
) => AgentReportHeadEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  scope: json['scope'] as String,
  reportId: json['reportId'] as String,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AgentReportHeadEntityToJson(
  AgentReportHeadEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'scope': instance.scope,
  'reportId': instance.reportId,
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

ScheduledWakeEntity _$ScheduledWakeEntityFromJson(Map<String, dynamic> json) =>
    ScheduledWakeEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      status: $enumDecode(_$ScheduledWakeStatusEnumMap, json['status']),
      reason: json['reason'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      triggerTokens:
          (json['triggerTokens'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      workspaceKey: json['workspaceKey'] as String?,
      consumedAt: json['consumedAt'] == null
          ? null
          : DateTime.parse(json['consumedAt'] as String),
      leaseHostId: json['leaseHostId'] as String?,
      leaseUntil: json['leaseUntil'] == null
          ? null
          : DateTime.parse(json['leaseUntil'] as String),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$ScheduledWakeEntityToJson(
  ScheduledWakeEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'scheduledAt': instance.scheduledAt.toIso8601String(),
  'status': _$ScheduledWakeStatusEnumMap[instance.status]!,
  'reason': instance.reason,
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'triggerTokens': instance.triggerTokens,
  'workspaceKey': instance.workspaceKey,
  'consumedAt': instance.consumedAt?.toIso8601String(),
  'leaseHostId': instance.leaseHostId,
  'leaseUntil': instance.leaseUntil?.toIso8601String(),
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$ScheduledWakeStatusEnumMap = {
  ScheduledWakeStatus.pending: 'pending',
  ScheduledWakeStatus.consumed: 'consumed',
};

CaptureEntity _$CaptureEntityFromJson(Map<String, dynamic> json) =>
    CaptureEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      transcript: json['transcript'] as String,
      capturedAt: DateTime.parse(json['capturedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      dayId: json['dayId'] as String? ?? '',
      audioRef: json['audioRef'] as String?,
      parseCompletedAt: json['parseCompletedAt'] == null
          ? null
          : DateTime.parse(json['parseCompletedAt'] as String),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$CaptureEntityToJson(CaptureEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'transcript': instance.transcript,
      'capturedAt': instance.capturedAt.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'dayId': instance.dayId,
      'audioRef': instance.audioRef,
      'parseCompletedAt': instance.parseCompletedAt?.toIso8601String(),
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

PlannerKnowledgeEntity _$PlannerKnowledgeEntityFromJson(
  Map<String, dynamic> json,
) => PlannerKnowledgeEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  key: json['key'] as String,
  hook: json['hook'] as String,
  statementText: json['statementText'] as String,
  source: $enumDecode(_$KnowledgeSourceEnumMap, json['source']),
  status: $enumDecode(_$KnowledgeStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  value: json['value'] as String? ?? '',
  scope: json['scope'] as String? ?? 'global',
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  supersedesId: json['supersedesId'] as String?,
  confirmedAt: json['confirmedAt'] == null
      ? null
      : DateTime.parse(json['confirmedAt'] as String),
  retractedAt: json['retractedAt'] == null
      ? null
      : DateTime.parse(json['retractedAt'] as String),
  reviewAfter: json['reviewAfter'] == null
      ? null
      : DateTime.parse(json['reviewAfter'] as String),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$PlannerKnowledgeEntityToJson(
  PlannerKnowledgeEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'key': instance.key,
  'hook': instance.hook,
  'statementText': instance.statementText,
  'source': _$KnowledgeSourceEnumMap[instance.source]!,
  'status': _$KnowledgeStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'value': instance.value,
  'scope': instance.scope,
  'tags': instance.tags,
  'supersedesId': instance.supersedesId,
  'confirmedAt': instance.confirmedAt?.toIso8601String(),
  'retractedAt': instance.retractedAt?.toIso8601String(),
  'reviewAfter': instance.reviewAfter?.toIso8601String(),
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$KnowledgeSourceEnumMap = {
  KnowledgeSource.userStated: 'userStated',
  KnowledgeSource.agentInferred: 'agentInferred',
};

const _$KnowledgeStatusEnumMap = {
  KnowledgeStatus.proposed: 'proposed',
  KnowledgeStatus.confirmed: 'confirmed',
  KnowledgeStatus.retracted: 'retracted',
};

ParsedItemEntity _$ParsedItemEntityFromJson(Map<String, dynamic> json) =>
    ParsedItemEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      captureId: json['captureId'] as String,
      kind: $enumDecode(_$ParsedItemKindEnumMap, json['kind']),
      title: json['title'] as String,
      categoryId: json['categoryId'] as String,
      confidence: $enumDecode(
        _$ParsedItemConfidenceEnumMap,
        json['confidence'],
      ),
      confidenceScore: (json['confidenceScore'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      lowConfidence: json['lowConfidence'] as bool? ?? false,
      spokenPhrase: json['spokenPhrase'] as String?,
      matchedTaskId: json['matchedTaskId'] as String?,
      estimateMinutes: (json['estimateMinutes'] as num?)?.toInt(),
      timeAnchor: json['timeAnchor'] as String?,
      proposedUpdate: json['proposedUpdate'] as String?,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$ParsedItemEntityToJson(ParsedItemEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'captureId': instance.captureId,
      'kind': _$ParsedItemKindEnumMap[instance.kind]!,
      'title': instance.title,
      'categoryId': instance.categoryId,
      'confidence': _$ParsedItemConfidenceEnumMap[instance.confidence]!,
      'confidenceScore': instance.confidenceScore,
      'createdAt': instance.createdAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'lowConfidence': instance.lowConfidence,
      'spokenPhrase': instance.spokenPhrase,
      'matchedTaskId': instance.matchedTaskId,
      'estimateMinutes': instance.estimateMinutes,
      'timeAnchor': instance.timeAnchor,
      'proposedUpdate': instance.proposedUpdate,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$ParsedItemKindEnumMap = {
  ParsedItemKind.newTask: 'newTask',
  ParsedItemKind.matched: 'matched',
  ParsedItemKind.update: 'update',
};

const _$ParsedItemConfidenceEnumMap = {
  ParsedItemConfidence.low: 'low',
  ParsedItemConfidence.medium: 'medium',
  ParsedItemConfidence.high: 'high',
};

DayPlanEntity _$DayPlanEntityFromJson(Map<String, dynamic> json) =>
    DayPlanEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      dayId: json['dayId'] as String,
      planDate: DateTime.parse(json['planDate'] as String),
      data: DayPlanData.fromJson(json['data'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      captureId: json['captureId'] as String?,
      runKey: json['runKey'] as String?,
      energyBands:
          (json['energyBands'] as List<dynamic>?)
              ?.map(
                (e) => DayAgentEnergyBand.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      capacityMinutes: (json['capacityMinutes'] as num?)?.toInt() ?? 480,
      scheduledMinutes: (json['scheduledMinutes'] as num?)?.toInt() ?? 0,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$DayPlanEntityToJson(DayPlanEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'dayId': instance.dayId,
      'planDate': instance.planDate.toIso8601String(),
      'data': instance.data,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'captureId': instance.captureId,
      'runKey': instance.runKey,
      'energyBands': instance.energyBands,
      'capacityMinutes': instance.capacityMinutes,
      'scheduledMinutes': instance.scheduledMinutes,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

DaySummaryEntity _$DaySummaryEntityFromJson(Map<String, dynamic> json) =>
    DaySummaryEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      dayId: json['dayId'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$DaySummaryEntityToJson(DaySummaryEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'dayId': instance.dayId,
      'text': instance.text,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

EveningPlanEntity _$EveningPlanEntityFromJson(Map<String, dynamic> json) =>
    EveningPlanEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      dayId: json['dayId'] as String,
      data: EveningPlanData.fromJson(json['data'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$EveningPlanEntityToJson(EveningPlanEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'dayId': instance.dayId,
      'data': instance.data,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

DayTaskNotesEntity _$DayTaskNotesEntityFromJson(Map<String, dynamic> json) =>
    DayTaskNotesEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      dayId: json['dayId'] as String,
      lines: Map<String, String>.from(json['lines'] as Map),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$DayTaskNotesEntityToJson(DayTaskNotesEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'dayId': instance.dayId,
      'lines': instance.lines,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

DayBriefingEntity _$DayBriefingEntityFromJson(Map<String, dynamic> json) =>
    DayBriefingEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      dayId: json['dayId'] as String,
      data: DayBriefingData.fromJson(json['data'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$DayBriefingEntityToJson(DayBriefingEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'dayId': instance.dayId,
      'data': instance.data,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

DayDirectiveEntity _$DayDirectiveEntityFromJson(Map<String, dynamic> json) =>
    DayDirectiveEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      dayId: json['dayId'] as String,
      planDate: DateTime.parse(json['planDate'] as String),
      directiveRevisionId: json['directiveRevisionId'] as String,
      issuedAt: DateTime.parse(json['issuedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      commitments:
          (json['commitments'] as List<dynamic>?)
              ?.map(
                (e) =>
                    DayDirectiveCommitment.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <DayDirectiveCommitment>[],
      capacityBudget: json['capacityBudget'] == null
          ? null
          : DayCapacityBudget.fromJson(
              json['capacityBudget'] as Map<String, dynamic>,
            ),
      carryOver:
          (json['carryOver'] as List<dynamic>?)
              ?.map((e) => DayCarryOverItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DayCarryOverItem>[],
      constraints:
          (json['constraints'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      attentionNotes:
          (json['attentionNotes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$DayDirectiveEntityToJson(DayDirectiveEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'dayId': instance.dayId,
      'planDate': instance.planDate.toIso8601String(),
      'directiveRevisionId': instance.directiveRevisionId,
      'issuedAt': instance.issuedAt.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'commitments': instance.commitments,
      'capacityBudget': instance.capacityBudget,
      'carryOver': instance.carryOver,
      'constraints': instance.constraints,
      'attentionNotes': instance.attentionNotes,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

DayStatusEventEntity _$DayStatusEventEntityFromJson(
  Map<String, dynamic> json,
) => DayStatusEventEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  dayId: json['dayId'] as String,
  status: $enumDecode(_$DayStatusKindEnumMap, json['status']),
  raisedAt: DateTime.parse(json['raisedAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  reasons:
      (json['reasons'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$DayStatusReasonEnumMap, e))
          .toList() ??
      const <DayStatusReason>[],
  note: json['note'] as String? ?? '',
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$DayStatusEventEntityToJson(
  DayStatusEventEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'dayId': instance.dayId,
  'status': _$DayStatusKindEnumMap[instance.status]!,
  'raisedAt': instance.raisedAt.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'reasons': instance.reasons.map((e) => _$DayStatusReasonEnumMap[e]!).toList(),
  'note': instance.note,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$DayStatusKindEnumMap = {
  DayStatusKind.onTrack: 'onTrack',
  DayStatusKind.attentionNeeded: 'attentionNeeded',
  DayStatusKind.dayClosed: 'dayClosed',
};

const _$DayStatusReasonEnumMap = {
  DayStatusReason.overCommitted: 'overCommitted',
  DayStatusReason.directiveUnsatisfiable: 'directiveUnsatisfiable',
  DayStatusReason.userDivergence: 'userDivergence',
  DayStatusReason.processingBlocked: 'processingBlocked',
};

WeekRollupEntity _$WeekRollupEntityFromJson(Map<String, dynamic> json) =>
    WeekRollupEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      weekStart: DateTime.parse(json['weekStart'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      plannedMinutesByCategory:
          (json['plannedMinutesByCategory'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      recordedMinutesByCategory:
          (json['recordedMinutesByCategory'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      daysWithPlans: (json['daysWithPlans'] as num?)?.toInt() ?? 0,
      bucketingRule: json['bucketingRule'] as String?,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$WeekRollupEntityToJson(WeekRollupEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'weekStart': instance.weekStart.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'plannedMinutesByCategory': instance.plannedMinutesByCategory,
      'recordedMinutesByCategory': instance.recordedMinutesByCategory,
      'daysWithPlans': instance.daysWithPlans,
      'bucketingRule': instance.bucketingRule,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

AttentionRequestEntity _$AttentionRequestEntityFromJson(
  Map<String, dynamic> json,
) => AttentionRequestEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  kind: $enumDecode(_$AttentionRequestKindEnumMap, json['kind']),
  title: json['title'] as String,
  categoryId: json['categoryId'] as String,
  requestedMinutes: (json['requestedMinutes'] as num).toInt(),
  impact: (json['impact'] as num).toInt(),
  urgency: (json['urgency'] as num).toInt(),
  energyFit: $enumDecode(_$AttentionEnergyFitEnumMap, json['energyFit']),
  evidenceRefs: (json['evidenceRefs'] as List<dynamic>)
      .map((e) => AttentionEvidenceRef.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  scopeKind:
      $enumDecodeNullable(
        _$AttentionClaimScopeKindEnumMap,
        json['scopeKind'],
      ) ??
      AttentionClaimScopeKind.day,
  status:
      $enumDecodeNullable(_$AttentionRequestStatusEnumMap, json['status']) ??
      AttentionRequestStatus.pending,
  rangeStart: json['rangeStart'] == null
      ? null
      : DateTime.parse(json['rangeStart'] as String),
  rangeEnd: json['rangeEnd'] == null
      ? null
      : DateTime.parse(json['rangeEnd'] as String),
  earliestStart: json['earliestStart'] == null
      ? null
      : DateTime.parse(json['earliestStart'] as String),
  latestEnd: json['latestEnd'] == null
      ? null
      : DateTime.parse(json['latestEnd'] as String),
  deadline: json['deadline'] == null
      ? null
      : DateTime.parse(json['deadline'] as String),
  nextReviewAt: json['nextReviewAt'] == null
      ? null
      : DateTime.parse(json['nextReviewAt'] as String),
  targetId: json['targetId'] as String?,
  targetKind: json['targetKind'] as String?,
  cadence: json['cadence'] as String?,
  rationale: json['rationale'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AttentionRequestEntityToJson(
  AttentionRequestEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'kind': _$AttentionRequestKindEnumMap[instance.kind]!,
  'title': instance.title,
  'categoryId': instance.categoryId,
  'requestedMinutes': instance.requestedMinutes,
  'impact': instance.impact,
  'urgency': instance.urgency,
  'energyFit': _$AttentionEnergyFitEnumMap[instance.energyFit]!,
  'evidenceRefs': instance.evidenceRefs,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'scopeKind': _$AttentionClaimScopeKindEnumMap[instance.scopeKind]!,
  'status': _$AttentionRequestStatusEnumMap[instance.status]!,
  'rangeStart': instance.rangeStart?.toIso8601String(),
  'rangeEnd': instance.rangeEnd?.toIso8601String(),
  'earliestStart': instance.earliestStart?.toIso8601String(),
  'latestEnd': instance.latestEnd?.toIso8601String(),
  'deadline': instance.deadline?.toIso8601String(),
  'nextReviewAt': instance.nextReviewAt?.toIso8601String(),
  'targetId': instance.targetId,
  'targetKind': instance.targetKind,
  'cadence': instance.cadence,
  'rationale': instance.rationale,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$AttentionRequestKindEnumMap = {
  AttentionRequestKind.task: 'task',
  AttentionRequestKind.project: 'project',
  AttentionRequestKind.projectPhase: 'projectPhase',
  AttentionRequestKind.outcome: 'outcome',
  AttentionRequestKind.maintenance: 'maintenance',
};

const _$AttentionEnergyFitEnumMap = {
  AttentionEnergyFit.low: 'low',
  AttentionEnergyFit.neutral: 'neutral',
  AttentionEnergyFit.high: 'high',
};

const _$AttentionClaimScopeKindEnumMap = {
  AttentionClaimScopeKind.day: 'day',
  AttentionClaimScopeKind.dateRange: 'dateRange',
  AttentionClaimScopeKind.deadline: 'deadline',
  AttentionClaimScopeKind.recurrence: 'recurrence',
};

const _$AttentionRequestStatusEnumMap = {
  AttentionRequestStatus.pending: 'pending',
  AttentionRequestStatus.withdrawn: 'withdrawn',
  AttentionRequestStatus.awarded: 'awarded',
  AttentionRequestStatus.rejected: 'rejected',
};

AttentionClaimDispositionEntity _$AttentionClaimDispositionEntityFromJson(
  Map<String, dynamic> json,
) => AttentionClaimDispositionEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  requestId: json['requestId'] as String,
  status: $enumDecode(_$AttentionClaimStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  awardId: json['awardId'] as String?,
  planId: json['planId'] as String?,
  changeSetId: json['changeSetId'] as String?,
  reason: json['reason'] as String?,
  nextReviewAt: json['nextReviewAt'] == null
      ? null
      : DateTime.parse(json['nextReviewAt'] as String),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AttentionClaimDispositionEntityToJson(
  AttentionClaimDispositionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'requestId': instance.requestId,
  'status': _$AttentionClaimStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'awardId': instance.awardId,
  'planId': instance.planId,
  'changeSetId': instance.changeSetId,
  'reason': instance.reason,
  'nextReviewAt': instance.nextReviewAt?.toIso8601String(),
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$AttentionClaimStatusEnumMap = {
  AttentionClaimStatus.open: 'open',
  AttentionClaimStatus.proposed: 'proposed',
  AttentionClaimStatus.satisfied: 'satisfied',
  AttentionClaimStatus.partiallySatisfied: 'partiallySatisfied',
  AttentionClaimStatus.declined: 'declined',
  AttentionClaimStatus.deferred: 'deferred',
  AttentionClaimStatus.superseded: 'superseded',
  AttentionClaimStatus.expired: 'expired',
  AttentionClaimStatus.withdrawn: 'withdrawn',
};

AttentionAwardEntity _$AttentionAwardEntityFromJson(
  Map<String, dynamic> json,
) => AttentionAwardEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  requestId: json['requestId'] as String,
  dayId: json['dayId'] as String,
  planId: json['planId'] as String,
  blockId: json['blockId'] as String,
  categoryId: json['categoryId'] as String,
  title: json['title'] as String,
  startTime: DateTime.parse(json['startTime'] as String),
  endTime: DateTime.parse(json['endTime'] as String),
  rank: (json['rank'] as num).toInt(),
  utilityScore: (json['utilityScore'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  status:
      $enumDecodeNullable(_$AttentionAwardStatusEnumMap, json['status']) ??
      AttentionAwardStatus.proposed,
  taskId: json['taskId'] as String?,
  rationale: json['rationale'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AttentionAwardEntityToJson(
  AttentionAwardEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'requestId': instance.requestId,
  'dayId': instance.dayId,
  'planId': instance.planId,
  'blockId': instance.blockId,
  'categoryId': instance.categoryId,
  'title': instance.title,
  'startTime': instance.startTime.toIso8601String(),
  'endTime': instance.endTime.toIso8601String(),
  'rank': instance.rank,
  'utilityScore': instance.utilityScore,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'status': _$AttentionAwardStatusEnumMap[instance.status]!,
  'taskId': instance.taskId,
  'rationale': instance.rationale,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$AttentionAwardStatusEnumMap = {
  AttentionAwardStatus.proposed: 'proposed',
  AttentionAwardStatus.accepted: 'accepted',
  AttentionAwardStatus.rejected: 'rejected',
  AttentionAwardStatus.superseded: 'superseded',
};

StandingAgreementEntity _$StandingAgreementEntityFromJson(
  Map<String, dynamic> json,
) => StandingAgreementEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  title: json['title'] as String,
  scope: $enumDecode(_$StandingAgreementScopeEnumMap, json['scope']),
  cadence: $enumDecode(_$StandingAgreementCadenceEnumMap, json['cadence']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  status:
      $enumDecodeNullable(_$StandingAgreementStatusEnumMap, json['status']) ??
      StandingAgreementStatus.active,
  enforcement:
      $enumDecodeNullable(
        _$StandingAgreementEnforcementEnumMap,
        json['enforcement'],
      ) ??
      StandingAgreementEnforcement.target,
  approvalMode:
      $enumDecodeNullable(
        _$StandingAgreementApprovalModeEnumMap,
        json['approvalMode'],
      ) ??
      StandingAgreementApprovalMode.ask,
  categoryId: json['categoryId'] as String?,
  targetId: json['targetId'] as String?,
  targetKind: json['targetKind'] as String?,
  customScope: json['customScope'] as String?,
  customCadence: json['customCadence'] as String?,
  minCount: (json['minCount'] as num?)?.toInt(),
  maxCount: (json['maxCount'] as num?)?.toInt(),
  minMinutes: (json['minMinutes'] as num?)?.toInt(),
  maxMinutes: (json['maxMinutes'] as num?)?.toInt(),
  preferredSessionMinutes: (json['preferredSessionMinutes'] as num?)?.toInt(),
  canPreempt: json['canPreempt'] as bool? ?? false,
  priority: (json['priority'] as num?)?.toInt() ?? 0,
  preemptibleCategoryIds:
      (json['preemptibleCategoryIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  protectedCategoryIds:
      (json['protectedCategoryIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  evidenceRefs:
      (json['evidenceRefs'] as List<dynamic>?)
          ?.map((e) => AttentionEvidenceRef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  activeFrom: json['activeFrom'] == null
      ? null
      : DateTime.parse(json['activeFrom'] as String),
  activeUntil: json['activeUntil'] == null
      ? null
      : DateTime.parse(json['activeUntil'] as String),
  rationale: json['rationale'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$StandingAgreementEntityToJson(
  StandingAgreementEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'title': instance.title,
  'scope': _$StandingAgreementScopeEnumMap[instance.scope]!,
  'cadence': _$StandingAgreementCadenceEnumMap[instance.cadence]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'status': _$StandingAgreementStatusEnumMap[instance.status]!,
  'enforcement': _$StandingAgreementEnforcementEnumMap[instance.enforcement]!,
  'approvalMode':
      _$StandingAgreementApprovalModeEnumMap[instance.approvalMode]!,
  'categoryId': instance.categoryId,
  'targetId': instance.targetId,
  'targetKind': instance.targetKind,
  'customScope': instance.customScope,
  'customCadence': instance.customCadence,
  'minCount': instance.minCount,
  'maxCount': instance.maxCount,
  'minMinutes': instance.minMinutes,
  'maxMinutes': instance.maxMinutes,
  'preferredSessionMinutes': instance.preferredSessionMinutes,
  'canPreempt': instance.canPreempt,
  'priority': instance.priority,
  'preemptibleCategoryIds': instance.preemptibleCategoryIds,
  'protectedCategoryIds': instance.protectedCategoryIds,
  'evidenceRefs': instance.evidenceRefs,
  'activeFrom': instance.activeFrom?.toIso8601String(),
  'activeUntil': instance.activeUntil?.toIso8601String(),
  'rationale': instance.rationale,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$StandingAgreementScopeEnumMap = {
  StandingAgreementScope.fitness: 'fitness',
  StandingAgreementScope.sleep: 'sleep',
  StandingAgreementScope.paperwork: 'paperwork',
  StandingAgreementScope.taskWork: 'taskWork',
  StandingAgreementScope.projectWork: 'projectWork',
  StandingAgreementScope.maintenance: 'maintenance',
  StandingAgreementScope.finances: 'finances',
  StandingAgreementScope.custom: 'custom',
};

const _$StandingAgreementCadenceEnumMap = {
  StandingAgreementCadence.daily: 'daily',
  StandingAgreementCadence.weekly: 'weekly',
  StandingAgreementCadence.monthly: 'monthly',
  StandingAgreementCadence.quarterly: 'quarterly',
  StandingAgreementCadence.yearly: 'yearly',
  StandingAgreementCadence.custom: 'custom',
};

const _$StandingAgreementStatusEnumMap = {
  StandingAgreementStatus.active: 'active',
  StandingAgreementStatus.paused: 'paused',
  StandingAgreementStatus.retired: 'retired',
};

const _$StandingAgreementEnforcementEnumMap = {
  StandingAgreementEnforcement.preference: 'preference',
  StandingAgreementEnforcement.target: 'target',
  StandingAgreementEnforcement.nonNegotiable: 'nonNegotiable',
};

const _$StandingAgreementApprovalModeEnumMap = {
  StandingAgreementApprovalMode.autoAccept: 'autoAccept',
  StandingAgreementApprovalMode.ask: 'ask',
  StandingAgreementApprovalMode.reject: 'reject',
};

AgentTemplateEntity _$AgentTemplateEntityFromJson(Map<String, dynamic> json) =>
    AgentTemplateEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      displayName: json['displayName'] as String,
      kind: $enumDecode(_$AgentTemplateKindEnumMap, json['kind']),
      modelId: json['modelId'] as String,
      categoryIds: (json['categoryIds'] as List<dynamic>)
          .map((e) => e as String)
          .toSet(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      profileId: json['profileId'] as String?,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AgentTemplateEntityToJson(
  AgentTemplateEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'displayName': instance.displayName,
  'kind': _$AgentTemplateKindEnumMap[instance.kind]!,
  'modelId': instance.modelId,
  'categoryIds': instance.categoryIds.toList(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'profileId': instance.profileId,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$AgentTemplateKindEnumMap = {
  AgentTemplateKind.taskAgent: 'taskAgent',
  AgentTemplateKind.dayAgent: 'dayAgent',
  AgentTemplateKind.templateImprover: 'templateImprover',
  AgentTemplateKind.projectAgent: 'projectAgent',
  AgentTemplateKind.eventAgent: 'eventAgent',
};

AgentTemplateVersionEntity _$AgentTemplateVersionEntityFromJson(
  Map<String, dynamic> json,
) => AgentTemplateVersionEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  version: (json['version'] as num).toInt(),
  status: $enumDecode(_$AgentTemplateVersionStatusEnumMap, json['status']),
  directives: json['directives'] as String,
  authoredBy: json['authoredBy'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  generalDirective: json['generalDirective'] as String? ?? '',
  reportDirective: json['reportDirective'] as String? ?? '',
  modelId: json['modelId'] as String?,
  profileId: json['profileId'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AgentTemplateVersionEntityToJson(
  AgentTemplateVersionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'version': instance.version,
  'status': _$AgentTemplateVersionStatusEnumMap[instance.status]!,
  'directives': instance.directives,
  'authoredBy': instance.authoredBy,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'generalDirective': instance.generalDirective,
  'reportDirective': instance.reportDirective,
  'modelId': instance.modelId,
  'profileId': instance.profileId,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$AgentTemplateVersionStatusEnumMap = {
  AgentTemplateVersionStatus.active: 'active',
  AgentTemplateVersionStatus.archived: 'archived',
};

AgentTemplateHeadEntity _$AgentTemplateHeadEntityFromJson(
  Map<String, dynamic> json,
) => AgentTemplateHeadEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  versionId: json['versionId'] as String,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AgentTemplateHeadEntityToJson(
  AgentTemplateHeadEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'versionId': instance.versionId,
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

EvolutionSessionEntity _$EvolutionSessionEntityFromJson(
  Map<String, dynamic> json,
) => EvolutionSessionEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  templateId: json['templateId'] as String,
  sessionNumber: (json['sessionNumber'] as num).toInt(),
  status: $enumDecode(_$EvolutionSessionStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  proposedVersionId: json['proposedVersionId'] as String?,
  proposedSoulVersionId: json['proposedSoulVersionId'] as String?,
  feedbackSummary: json['feedbackSummary'] as String?,
  userRating: (json['userRating'] as num?)?.toDouble(),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$EvolutionSessionEntityToJson(
  EvolutionSessionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'templateId': instance.templateId,
  'sessionNumber': instance.sessionNumber,
  'status': _$EvolutionSessionStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'proposedVersionId': instance.proposedVersionId,
  'proposedSoulVersionId': instance.proposedSoulVersionId,
  'feedbackSummary': instance.feedbackSummary,
  'userRating': instance.userRating,
  'completedAt': instance.completedAt?.toIso8601String(),
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$EvolutionSessionStatusEnumMap = {
  EvolutionSessionStatus.active: 'active',
  EvolutionSessionStatus.completed: 'completed',
  EvolutionSessionStatus.abandoned: 'abandoned',
};

EvolutionSessionRecapEntity _$EvolutionSessionRecapEntityFromJson(
  Map<String, dynamic> json,
) => EvolutionSessionRecapEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  sessionId: json['sessionId'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  tldr: json['tldr'] as String,
  recapMarkdown: json['recapMarkdown'] as String,
  categoryRatings:
      (json['categoryRatings'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {},
  transcript:
      (json['transcript'] as List<dynamic>?)
          ?.map((e) => Map<String, String>.from(e as Map))
          .toList() ??
      const <Map<String, String>>[],
  approvedChangeSummary: json['approvedChangeSummary'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$EvolutionSessionRecapEntityToJson(
  EvolutionSessionRecapEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'sessionId': instance.sessionId,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'tldr': instance.tldr,
  'recapMarkdown': instance.recapMarkdown,
  'categoryRatings': instance.categoryRatings,
  'transcript': instance.transcript,
  'approvedChangeSummary': instance.approvedChangeSummary,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

EvolutionNoteEntity _$EvolutionNoteEntityFromJson(Map<String, dynamic> json) =>
    EvolutionNoteEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      sessionId: json['sessionId'] as String,
      kind: $enumDecode(_$EvolutionNoteKindEnumMap, json['kind']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      content: json['content'] as String,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$EvolutionNoteEntityToJson(
  EvolutionNoteEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'sessionId': instance.sessionId,
  'kind': _$EvolutionNoteKindEnumMap[instance.kind]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'content': instance.content,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$EvolutionNoteKindEnumMap = {
  EvolutionNoteKind.reflection: 'reflection',
  EvolutionNoteKind.hypothesis: 'hypothesis',
  EvolutionNoteKind.decision: 'decision',
  EvolutionNoteKind.pattern: 'pattern',
};

ChangeSetEntity _$ChangeSetEntityFromJson(Map<String, dynamic> json) =>
    ChangeSetEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      taskId: json['taskId'] as String,
      threadId: json['threadId'] as String,
      runKey: json['runKey'] as String,
      status: $enumDecode(_$ChangeSetStatusEnumMap, json['status']),
      items: (json['items'] as List<dynamic>)
          .map((e) => ChangeItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      resolvedAt: json['resolvedAt'] == null
          ? null
          : DateTime.parse(json['resolvedAt'] as String),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$ChangeSetEntityToJson(ChangeSetEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'taskId': instance.taskId,
      'threadId': instance.threadId,
      'runKey': instance.runKey,
      'status': _$ChangeSetStatusEnumMap[instance.status]!,
      'items': instance.items,
      'createdAt': instance.createdAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'resolvedAt': instance.resolvedAt?.toIso8601String(),
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$ChangeSetStatusEnumMap = {
  ChangeSetStatus.pending: 'pending',
  ChangeSetStatus.partiallyResolved: 'partiallyResolved',
  ChangeSetStatus.resolved: 'resolved',
  ChangeSetStatus.expired: 'expired',
};

ChangeDecisionEntity _$ChangeDecisionEntityFromJson(
  Map<String, dynamic> json,
) => ChangeDecisionEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  changeSetId: json['changeSetId'] as String,
  itemIndex: (json['itemIndex'] as num).toInt(),
  toolName: json['toolName'] as String,
  verdict: $enumDecode(_$ChangeDecisionVerdictEnumMap, json['verdict']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  actor:
      $enumDecodeNullable(_$DecisionActorEnumMap, json['actor']) ??
      DecisionActor.user,
  taskId: json['taskId'] as String?,
  rejectionReason: json['rejectionReason'] as String?,
  retractionReason: json['retractionReason'] as String?,
  humanSummary: json['humanSummary'] as String?,
  args: json['args'] as Map<String, dynamic>?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$ChangeDecisionEntityToJson(
  ChangeDecisionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'changeSetId': instance.changeSetId,
  'itemIndex': instance.itemIndex,
  'toolName': instance.toolName,
  'verdict': _$ChangeDecisionVerdictEnumMap[instance.verdict]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'actor': _$DecisionActorEnumMap[instance.actor]!,
  'taskId': instance.taskId,
  'rejectionReason': instance.rejectionReason,
  'retractionReason': instance.retractionReason,
  'humanSummary': instance.humanSummary,
  'args': instance.args,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$ChangeDecisionVerdictEnumMap = {
  ChangeDecisionVerdict.confirmed: 'confirmed',
  ChangeDecisionVerdict.rejected: 'rejected',
  ChangeDecisionVerdict.deferred: 'deferred',
  ChangeDecisionVerdict.retracted: 'retracted',
};

const _$DecisionActorEnumMap = {
  DecisionActor.user: 'user',
  DecisionActor.agent: 'agent',
};

ProjectRecommendationRunEntity _$ProjectRecommendationRunEntityFromJson(
  Map<String, dynamic> json,
) => ProjectRecommendationRunEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  projectId: json['projectId'] as String,
  recommendationIds: (json['recommendationIds'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$ProjectRecommendationRunEntityToJson(
  ProjectRecommendationRunEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'projectId': instance.projectId,
  'recommendationIds': instance.recommendationIds,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

ProjectRecommendationEntity _$ProjectRecommendationEntityFromJson(
  Map<String, dynamic> json,
) => ProjectRecommendationEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  projectId: json['projectId'] as String,
  title: json['title'] as String,
  position: (json['position'] as num).toInt(),
  status: $enumDecode(_$ProjectRecommendationStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  sourceRunId: json['sourceRunId'] as String?,
  sourceChangeSetId: json['sourceChangeSetId'] as String?,
  sourceDecisionId: json['sourceDecisionId'] as String?,
  rationale: json['rationale'] as String?,
  priority: json['priority'] as String?,
  createdTaskId: json['createdTaskId'] as String?,
  resolvedAt: json['resolvedAt'] == null
      ? null
      : DateTime.parse(json['resolvedAt'] as String),
  dismissedAt: json['dismissedAt'] == null
      ? null
      : DateTime.parse(json['dismissedAt'] as String),
  supersededAt: json['supersededAt'] == null
      ? null
      : DateTime.parse(json['supersededAt'] as String),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$ProjectRecommendationEntityToJson(
  ProjectRecommendationEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'projectId': instance.projectId,
  'title': instance.title,
  'position': instance.position,
  'status': _$ProjectRecommendationStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'sourceRunId': instance.sourceRunId,
  'sourceChangeSetId': instance.sourceChangeSetId,
  'sourceDecisionId': instance.sourceDecisionId,
  'rationale': instance.rationale,
  'priority': instance.priority,
  'createdTaskId': instance.createdTaskId,
  'resolvedAt': instance.resolvedAt?.toIso8601String(),
  'dismissedAt': instance.dismissedAt?.toIso8601String(),
  'supersededAt': instance.supersededAt?.toIso8601String(),
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$ProjectRecommendationStatusEnumMap = {
  ProjectRecommendationStatus.active: 'active',
  ProjectRecommendationStatus.resolved: 'resolved',
  ProjectRecommendationStatus.dismissed: 'dismissed',
  ProjectRecommendationStatus.superseded: 'superseded',
};

WakeTokenUsageEntity _$WakeTokenUsageEntityFromJson(
  Map<String, dynamic> json,
) => WakeTokenUsageEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  runKey: json['runKey'] as String,
  threadId: json['threadId'] as String,
  modelId: json['modelId'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  templateId: json['templateId'] as String?,
  templateVersionId: json['templateVersionId'] as String?,
  soulDocumentId: json['soulDocumentId'] as String?,
  soulDocumentVersionId: json['soulDocumentVersionId'] as String?,
  inputTokens: (json['inputTokens'] as num?)?.toInt(),
  outputTokens: (json['outputTokens'] as num?)?.toInt(),
  thoughtsTokens: (json['thoughtsTokens'] as num?)?.toInt(),
  cachedInputTokens: (json['cachedInputTokens'] as num?)?.toInt(),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$WakeTokenUsageEntityToJson(
  WakeTokenUsageEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'runKey': instance.runKey,
  'threadId': instance.threadId,
  'modelId': instance.modelId,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'templateId': instance.templateId,
  'templateVersionId': instance.templateVersionId,
  'soulDocumentId': instance.soulDocumentId,
  'soulDocumentVersionId': instance.soulDocumentVersionId,
  'inputTokens': instance.inputTokens,
  'outputTokens': instance.outputTokens,
  'thoughtsTokens': instance.thoughtsTokens,
  'cachedInputTokens': instance.cachedInputTokens,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

SoulDocumentEntity _$SoulDocumentEntityFromJson(Map<String, dynamic> json) =>
    SoulDocumentEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      displayName: json['displayName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$SoulDocumentEntityToJson(SoulDocumentEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'displayName': instance.displayName,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

SoulDocumentVersionEntity _$SoulDocumentVersionEntityFromJson(
  Map<String, dynamic> json,
) => SoulDocumentVersionEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  version: (json['version'] as num).toInt(),
  status: $enumDecode(_$SoulDocumentVersionStatusEnumMap, json['status']),
  authoredBy: json['authoredBy'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  voiceDirective: json['voiceDirective'] as String,
  toneBounds: json['toneBounds'] as String? ?? '',
  coachingStyle: json['coachingStyle'] as String? ?? '',
  antiSycophancyPolicy: json['antiSycophancyPolicy'] as String? ?? '',
  sourceSessionId: json['sourceSessionId'] as String?,
  diffFromVersionId: json['diffFromVersionId'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$SoulDocumentVersionEntityToJson(
  SoulDocumentVersionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'version': instance.version,
  'status': _$SoulDocumentVersionStatusEnumMap[instance.status]!,
  'authoredBy': instance.authoredBy,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'voiceDirective': instance.voiceDirective,
  'toneBounds': instance.toneBounds,
  'coachingStyle': instance.coachingStyle,
  'antiSycophancyPolicy': instance.antiSycophancyPolicy,
  'sourceSessionId': instance.sourceSessionId,
  'diffFromVersionId': instance.diffFromVersionId,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$SoulDocumentVersionStatusEnumMap = {
  SoulDocumentVersionStatus.active: 'active',
  SoulDocumentVersionStatus.archived: 'archived',
};

SoulDocumentHeadEntity _$SoulDocumentHeadEntityFromJson(
  Map<String, dynamic> json,
) => SoulDocumentHeadEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  versionId: json['versionId'] as String,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$SoulDocumentHeadEntityToJson(
  SoulDocumentHeadEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'versionId': instance.versionId,
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

GoalSpecVersionEntity _$GoalSpecVersionEntityFromJson(
  Map<String, dynamic> json,
) => GoalSpecVersionEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  version: (json['version'] as num).toInt(),
  status: $enumDecode(_$GoalSpecVersionStatusEnumMap, json['status']),
  authoredBy: json['authoredBy'] as String,
  title: json['title'] as String,
  statement: json['statement'] as String,
  criteria: GoalCriterion.fromJson(json['criteria'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  sourceSessionId: json['sourceSessionId'] as String?,
  diffFromVersionId: json['diffFromVersionId'] as String?,
  startDate: json['startDate'] == null
      ? null
      : DateTime.parse(json['startDate'] as String),
  targetDate: json['targetDate'] == null
      ? null
      : DateTime.parse(json['targetDate'] as String),
  rationale: json['rationale'] as String?,
  checkInsAreSubstance: json['checkInsAreSubstance'] as bool?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$GoalSpecVersionEntityToJson(
  GoalSpecVersionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'version': instance.version,
  'status': _$GoalSpecVersionStatusEnumMap[instance.status]!,
  'authoredBy': instance.authoredBy,
  'title': instance.title,
  'statement': instance.statement,
  'criteria': instance.criteria,
  'createdAt': instance.createdAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'sourceSessionId': instance.sourceSessionId,
  'diffFromVersionId': instance.diffFromVersionId,
  'startDate': instance.startDate?.toIso8601String(),
  'targetDate': instance.targetDate?.toIso8601String(),
  'rationale': instance.rationale,
  'checkInsAreSubstance': instance.checkInsAreSubstance,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$GoalSpecVersionStatusEnumMap = {
  GoalSpecVersionStatus.active: 'active',
  GoalSpecVersionStatus.superseded: 'superseded',
};

GoalSpecHeadEntity _$GoalSpecHeadEntityFromJson(Map<String, dynamic> json) =>
    GoalSpecHeadEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      versionId: json['versionId'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$GoalSpecHeadEntityToJson(GoalSpecHeadEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'versionId': instance.versionId,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

GoalProgressEntity _$GoalProgressEntityFromJson(Map<String, dynamic> json) =>
    GoalProgressEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      periodKey: json['periodKey'] as String,
      trackStatus: $enumDecode(_$GoalTrackStatusEnumMap, json['trackStatus']),
      attainment: (json['attainment'] as num).toDouble(),
      dataCoverage: (json['dataCoverage'] as num).toDouble(),
      satisfied: json['satisfied'] as bool,
      specVersionId: json['specVersionId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      criterionResults:
          (json['criterionResults'] as List<dynamic>?)
              ?.map(
                (e) =>
                    GoalCriterionProgress.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <GoalCriterionProgress>[],
      paceFeasible: json['paceFeasible'] as bool?,
      shortTermAttainment: (json['shortTermAttainment'] as num?)?.toDouble(),
      deficit: (json['deficit'] as num?)?.toInt(),
      buffer: (json['buffer'] as num?)?.toInt(),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$GoalProgressEntityToJson(GoalProgressEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'periodKey': instance.periodKey,
      'trackStatus': _$GoalTrackStatusEnumMap[instance.trackStatus]!,
      'attainment': instance.attainment,
      'dataCoverage': instance.dataCoverage,
      'satisfied': instance.satisfied,
      'specVersionId': instance.specVersionId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'criterionResults': instance.criterionResults,
      'paceFeasible': instance.paceFeasible,
      'shortTermAttainment': instance.shortTermAttainment,
      'deficit': instance.deficit,
      'buffer': instance.buffer,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$GoalTrackStatusEnumMap = {
  GoalTrackStatus.onTrack: 'onTrack',
  GoalTrackStatus.atRisk: 'atRisk',
  GoalTrackStatus.offTrack: 'offTrack',
  GoalTrackStatus.recovering: 'recovering',
  GoalTrackStatus.achieved: 'achieved',
  GoalTrackStatus.insufficientData: 'insufficientData',
};

GoalNudgeEntity _$GoalNudgeEntityFromJson(
  Map<String, dynamic> json,
) => GoalNudgeEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  status: $enumDecode(_$NudgeStatusEnumMap, json['status']),
  brief: NudgeBrief.fromJson(json['brief'] as Map<String, dynamic>),
  briefDigest: json['briefDigest'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  runKey: json['runKey'] as String?,
  threadId: json['threadId'] as String?,
  triggerProgressId: json['triggerProgressId'] as String?,
  reasonSummary: json['reasonSummary'] as String?,
  staleAt: json['staleAt'] == null
      ? null
      : DateTime.parse(json['staleAt'] as String),
  activatedAt: json['activatedAt'] == null
      ? null
      : DateTime.parse(json['activatedAt'] as String),
  dismissedAt: json['dismissedAt'] == null
      ? null
      : DateTime.parse(json['dismissedAt'] as String),
  retiredAt: json['retiredAt'] == null
      ? null
      : DateTime.parse(json['retiredAt'] as String),
  expiredAt: json['expiredAt'] == null
      ? null
      : DateTime.parse(json['expiredAt'] as String),
  supersededAt: json['supersededAt'] == null
      ? null
      : DateTime.parse(json['supersededAt'] as String),
  snoozedUntil: json['snoozedUntil'] == null
      ? null
      : DateTime.parse(json['snoozedUntil'] as String),
  lastSnoozeDuration: $enumDecodeNullable(
    _$NudgeBannerSnoozeDurationEnumMap,
    json['lastSnoozeDuration'],
  ),
  snoozeHistory:
      (json['snoozeHistory'] as List<dynamic>?)
          ?.map((e) => NudgeSnooze.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NudgeSnooze>[],
  dismissedForDayAt: json['dismissedForDayAt'] == null
      ? null
      : DateTime.parse(json['dismissedForDayAt'] as String),
  dismissalHistory:
      (json['dismissalHistory'] as List<dynamic>?)
          ?.map((e) => NudgeDayDismissal.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NudgeDayDismissal>[],
  activationCount: (json['activationCount'] as num?)?.toInt() ?? 1,
  ratings:
      (json['ratings'] as List<dynamic>?)
          ?.map((e) => NudgeRating.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NudgeRating>[],
  totalVisibleMs: json['totalVisibleMsByHost'] == null
      ? const GCounter.empty()
      : GCounter.fromJson(json['totalVisibleMsByHost'] as Map<String, dynamic>),
  impressionCount: json['impressionCountByHost'] == null
      ? const GCounter.empty()
      : GCounter.fromJson(
          json['impressionCountByHost'] as Map<String, dynamic>,
        ),
  firstShownAt: json['firstShownAt'] == null
      ? null
      : DateTime.parse(json['firstShownAt'] as String),
  lastShownAt: json['lastShownAt'] == null
      ? null
      : DateTime.parse(json['lastShownAt'] as String),
  provenance:
      (json['provenance'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$GoalNudgeEntityToJson(GoalNudgeEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'status': _$NudgeStatusEnumMap[instance.status]!,
      'brief': instance.brief,
      'briefDigest': instance.briefDigest,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'runKey': instance.runKey,
      'threadId': instance.threadId,
      'triggerProgressId': instance.triggerProgressId,
      'reasonSummary': instance.reasonSummary,
      'staleAt': instance.staleAt?.toIso8601String(),
      'activatedAt': instance.activatedAt?.toIso8601String(),
      'dismissedAt': instance.dismissedAt?.toIso8601String(),
      'retiredAt': instance.retiredAt?.toIso8601String(),
      'expiredAt': instance.expiredAt?.toIso8601String(),
      'supersededAt': instance.supersededAt?.toIso8601String(),
      'snoozedUntil': instance.snoozedUntil?.toIso8601String(),
      'lastSnoozeDuration':
          _$NudgeBannerSnoozeDurationEnumMap[instance.lastSnoozeDuration],
      'snoozeHistory': instance.snoozeHistory,
      'dismissedForDayAt': instance.dismissedForDayAt?.toIso8601String(),
      'dismissalHistory': instance.dismissalHistory,
      'activationCount': instance.activationCount,
      'ratings': instance.ratings,
      'totalVisibleMsByHost': instance.totalVisibleMs,
      'impressionCountByHost': instance.impressionCount,
      'firstShownAt': instance.firstShownAt?.toIso8601String(),
      'lastShownAt': instance.lastShownAt?.toIso8601String(),
      'provenance': instance.provenance,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$NudgeStatusEnumMap = {
  NudgeStatus.draft: 'draft',
  NudgeStatus.ready: 'ready',
  NudgeStatus.active: 'active',
  NudgeStatus.dismissed: 'dismissed',
  NudgeStatus.retired: 'retired',
  NudgeStatus.expired: 'expired',
  NudgeStatus.superseded: 'superseded',
  NudgeStatus.failed: 'failed',
};

const _$NudgeBannerSnoozeDurationEnumMap = {
  NudgeBannerSnoozeDuration.oneHour: 'oneHour',
  NudgeBannerSnoozeDuration.threeHours: 'threeHours',
  NudgeBannerSnoozeDuration.sixHours: 'sixHours',
  NudgeBannerSnoozeDuration.eightHours: 'eightHours',
  NudgeBannerSnoozeDuration.custom: 'custom',
};

RelationshipNudgeEntity _$RelationshipNudgeEntityFromJson(
  Map<String, dynamic> json,
) => RelationshipNudgeEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  status: $enumDecode(_$NudgeStatusEnumMap, json['status']),
  brief: NudgeBrief.fromJson(json['brief'] as Map<String, dynamic>),
  briefDigest: json['briefDigest'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  runKey: json['runKey'] as String?,
  threadId: json['threadId'] as String?,
  triggerRegisterId: json['triggerRegisterId'] as String?,
  reasonSummary: json['reasonSummary'] as String?,
  staleAt: json['staleAt'] == null
      ? null
      : DateTime.parse(json['staleAt'] as String),
  activatedAt: json['activatedAt'] == null
      ? null
      : DateTime.parse(json['activatedAt'] as String),
  dismissedAt: json['dismissedAt'] == null
      ? null
      : DateTime.parse(json['dismissedAt'] as String),
  retiredAt: json['retiredAt'] == null
      ? null
      : DateTime.parse(json['retiredAt'] as String),
  expiredAt: json['expiredAt'] == null
      ? null
      : DateTime.parse(json['expiredAt'] as String),
  supersededAt: json['supersededAt'] == null
      ? null
      : DateTime.parse(json['supersededAt'] as String),
  snoozedUntil: json['snoozedUntil'] == null
      ? null
      : DateTime.parse(json['snoozedUntil'] as String),
  lastSnoozeDuration: $enumDecodeNullable(
    _$NudgeBannerSnoozeDurationEnumMap,
    json['lastSnoozeDuration'],
  ),
  snoozeHistory:
      (json['snoozeHistory'] as List<dynamic>?)
          ?.map((e) => NudgeSnooze.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NudgeSnooze>[],
  dismissedForDayAt: json['dismissedForDayAt'] == null
      ? null
      : DateTime.parse(json['dismissedForDayAt'] as String),
  dismissalHistory:
      (json['dismissalHistory'] as List<dynamic>?)
          ?.map((e) => NudgeDayDismissal.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NudgeDayDismissal>[],
  activationCount: (json['activationCount'] as num?)?.toInt() ?? 1,
  ratings:
      (json['ratings'] as List<dynamic>?)
          ?.map((e) => NudgeRating.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NudgeRating>[],
  totalVisibleMs: json['totalVisibleMsByHost'] == null
      ? const GCounter.empty()
      : GCounter.fromJson(json['totalVisibleMsByHost'] as Map<String, dynamic>),
  impressionCount: json['impressionCountByHost'] == null
      ? const GCounter.empty()
      : GCounter.fromJson(
          json['impressionCountByHost'] as Map<String, dynamic>,
        ),
  firstShownAt: json['firstShownAt'] == null
      ? null
      : DateTime.parse(json['firstShownAt'] as String),
  lastShownAt: json['lastShownAt'] == null
      ? null
      : DateTime.parse(json['lastShownAt'] as String),
  provenance:
      (json['provenance'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$RelationshipNudgeEntityToJson(
  RelationshipNudgeEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'status': _$NudgeStatusEnumMap[instance.status]!,
  'brief': instance.brief,
  'briefDigest': instance.briefDigest,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'runKey': instance.runKey,
  'threadId': instance.threadId,
  'triggerRegisterId': instance.triggerRegisterId,
  'reasonSummary': instance.reasonSummary,
  'staleAt': instance.staleAt?.toIso8601String(),
  'activatedAt': instance.activatedAt?.toIso8601String(),
  'dismissedAt': instance.dismissedAt?.toIso8601String(),
  'retiredAt': instance.retiredAt?.toIso8601String(),
  'expiredAt': instance.expiredAt?.toIso8601String(),
  'supersededAt': instance.supersededAt?.toIso8601String(),
  'snoozedUntil': instance.snoozedUntil?.toIso8601String(),
  'lastSnoozeDuration':
      _$NudgeBannerSnoozeDurationEnumMap[instance.lastSnoozeDuration],
  'snoozeHistory': instance.snoozeHistory,
  'dismissedForDayAt': instance.dismissedForDayAt?.toIso8601String(),
  'dismissalHistory': instance.dismissalHistory,
  'activationCount': instance.activationCount,
  'ratings': instance.ratings,
  'totalVisibleMsByHost': instance.totalVisibleMs,
  'impressionCountByHost': instance.impressionCount,
  'firstShownAt': instance.firstShownAt?.toIso8601String(),
  'lastShownAt': instance.lastShownAt?.toIso8601String(),
  'provenance': instance.provenance,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

RelationshipHealthEntity _$RelationshipHealthEntityFromJson(
  Map<String, dynamic> json,
) => RelationshipHealthEntity(
  id: json['id'] as String,
  agentId: json['agentId'] as String,
  relationshipId: json['relationshipId'] as String,
  status: $enumDecode(_$RelationshipCadenceStatusEnumMap, json['status']),
  cadenceDays: (json['cadenceDays'] as num).toInt(),
  referenceAt: DateTime.parse(json['referenceAt'] as String),
  dueAt: DateTime.parse(json['dueAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  vectorClock: json['vectorClock'] == null
      ? null
      : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
  lastCheckInAt: json['lastCheckInAt'] == null
      ? null
      : DateTime.parse(json['lastCheckInAt'] as String),
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$RelationshipHealthEntityToJson(
  RelationshipHealthEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'agentId': instance.agentId,
  'relationshipId': instance.relationshipId,
  'status': _$RelationshipCadenceStatusEnumMap[instance.status]!,
  'cadenceDays': instance.cadenceDays,
  'referenceAt': instance.referenceAt.toIso8601String(),
  'dueAt': instance.dueAt.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'vectorClock': instance.vectorClock,
  'lastCheckInAt': instance.lastCheckInAt?.toIso8601String(),
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$RelationshipCadenceStatusEnumMap = {
  RelationshipCadenceStatus.ok: 'ok',
  RelationshipCadenceStatus.due: 'due',
};

AgentUnknownEntity _$AgentUnknownEntityFromJson(Map<String, dynamic> json) =>
    AgentUnknownEntity(
      id: json['id'] as String,
      agentId: json['agentId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      vectorClock: json['vectorClock'] == null
          ? null
          : VectorClock.fromJson(json['vectorClock'] as Map<String, dynamic>),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AgentUnknownEntityToJson(AgentUnknownEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agentId': instance.agentId,
      'createdAt': instance.createdAt.toIso8601String(),
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };
