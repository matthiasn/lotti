// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_domain_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
AgentDomainEntity _$AgentDomainEntityFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'queryChatEvent':
          return AgentQueryChatEventEntity.fromJson(
            json
          );
                case 'agent':
          return AgentIdentityEntity.fromJson(
            json
          );
                case 'agentState':
          return AgentStateEntity.fromJson(
            json
          );
                case 'agentMessage':
          return AgentMessageEntity.fromJson(
            json
          );
                case 'agentMessagePayload':
          return AgentMessagePayloadEntity.fromJson(
            json
          );
                case 'agentReport':
          return AgentReportEntity.fromJson(
            json
          );
                case 'agentReportHead':
          return AgentReportHeadEntity.fromJson(
            json
          );
                case 'scheduledWake':
          return ScheduledWakeEntity.fromJson(
            json
          );
                case 'capture':
          return CaptureEntity.fromJson(
            json
          );
                case 'plannerKnowledge':
          return PlannerKnowledgeEntity.fromJson(
            json
          );
                case 'parsedItem':
          return ParsedItemEntity.fromJson(
            json
          );
                case 'dayPlan':
          return DayPlanEntity.fromJson(
            json
          );
                case 'daySummary':
          return DaySummaryEntity.fromJson(
            json
          );
                case 'eveningPlan':
          return EveningPlanEntity.fromJson(
            json
          );
                case 'dayTaskNotes':
          return DayTaskNotesEntity.fromJson(
            json
          );
                case 'dayBriefing':
          return DayBriefingEntity.fromJson(
            json
          );
                case 'dayDirective':
          return DayDirectiveEntity.fromJson(
            json
          );
                case 'dayStatusEvent':
          return DayStatusEventEntity.fromJson(
            json
          );
                case 'weekRollup':
          return WeekRollupEntity.fromJson(
            json
          );
                case 'attentionRequest':
          return AttentionRequestEntity.fromJson(
            json
          );
                case 'attentionClaimDisposition':
          return AttentionClaimDispositionEntity.fromJson(
            json
          );
                case 'attentionAward':
          return AttentionAwardEntity.fromJson(
            json
          );
                case 'standingAgreement':
          return StandingAgreementEntity.fromJson(
            json
          );
                case 'agentTemplate':
          return AgentTemplateEntity.fromJson(
            json
          );
                case 'agentTemplateVersion':
          return AgentTemplateVersionEntity.fromJson(
            json
          );
                case 'agentTemplateHead':
          return AgentTemplateHeadEntity.fromJson(
            json
          );
                case 'evolutionSession':
          return EvolutionSessionEntity.fromJson(
            json
          );
                case 'evolutionSessionRecap':
          return EvolutionSessionRecapEntity.fromJson(
            json
          );
                case 'evolutionNote':
          return EvolutionNoteEntity.fromJson(
            json
          );
                case 'changeSet':
          return ChangeSetEntity.fromJson(
            json
          );
                case 'changeDecision':
          return ChangeDecisionEntity.fromJson(
            json
          );
                case 'projectRecommendationRun':
          return ProjectRecommendationRunEntity.fromJson(
            json
          );
                case 'projectRecommendation':
          return ProjectRecommendationEntity.fromJson(
            json
          );
                case 'wakeTokenUsage':
          return WakeTokenUsageEntity.fromJson(
            json
          );
                case 'soulDocument':
          return SoulDocumentEntity.fromJson(
            json
          );
                case 'soulDocumentVersion':
          return SoulDocumentVersionEntity.fromJson(
            json
          );
                case 'soulDocumentHead':
          return SoulDocumentHeadEntity.fromJson(
            json
          );
                case 'goalSpecVersion':
          return GoalSpecVersionEntity.fromJson(
            json
          );
                case 'goalSpecHead':
          return GoalSpecHeadEntity.fromJson(
            json
          );
                case 'goalProgress':
          return GoalProgressEntity.fromJson(
            json
          );
                case 'goalNudge':
          return GoalNudgeEntity.fromJson(
            json
          );
                case 'relationshipNudge':
          return RelationshipNudgeEntity.fromJson(
            json
          );
                case 'relationshipHealth':
          return RelationshipHealthEntity.fromJson(
            json
          );
        
          default:
            return AgentUnknownEntity.fromJson(
  json
);
        }
      
}

/// @nodoc
mixin _$AgentDomainEntity {

 String get id; String get agentId; VectorClock? get vectorClock; DateTime? get deletedAt;
/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentDomainEntityCopyWith<AgentDomainEntity> get copyWith => _$AgentDomainEntityCopyWithImpl<AgentDomainEntity>(this as AgentDomainEntity, _$identity);

  /// Serializes this AgentDomainEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentDomainEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentDomainEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.agentId, _this.agentId) || other.agentId == _this.agentId)&&(identical(other.vectorClock, _this.vectorClock) || other.vectorClock == _this.vectorClock)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentDomainEntity;
  return Object.hash(runtimeType,_this.id,_this.agentId,_this.vectorClock,_this.deletedAt);
}

@override
String toString() {
  final _this = this as AgentDomainEntity;
  return 'AgentDomainEntity(id: ${_this.id}, agentId: ${_this.agentId}, vectorClock: ${_this.vectorClock}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $AgentDomainEntityCopyWith<$Res>  {
  factory $AgentDomainEntityCopyWith(AgentDomainEntity value, $Res Function(AgentDomainEntity) _then) = _$AgentDomainEntityCopyWithImpl;
@useResult
$Res call({
 String id, String agentId, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentDomainEntityCopyWithImpl<$Res>
    implements $AgentDomainEntityCopyWith<$Res> {
  _$AgentDomainEntityCopyWithImpl(this._self, this._then);

  final AgentDomainEntity _self;
  final $Res Function(AgentDomainEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? agentId = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentDomainEntity].
extension AgentDomainEntityPatterns on AgentDomainEntity {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AgentQueryChatEventEntity value)?  queryChatEvent,TResult Function( AgentIdentityEntity value)?  agent,TResult Function( AgentStateEntity value)?  agentState,TResult Function( AgentMessageEntity value)?  agentMessage,TResult Function( AgentMessagePayloadEntity value)?  agentMessagePayload,TResult Function( AgentReportEntity value)?  agentReport,TResult Function( AgentReportHeadEntity value)?  agentReportHead,TResult Function( ScheduledWakeEntity value)?  scheduledWake,TResult Function( CaptureEntity value)?  capture,TResult Function( PlannerKnowledgeEntity value)?  plannerKnowledge,TResult Function( ParsedItemEntity value)?  parsedItem,TResult Function( DayPlanEntity value)?  dayPlan,TResult Function( DaySummaryEntity value)?  daySummary,TResult Function( EveningPlanEntity value)?  eveningPlan,TResult Function( DayTaskNotesEntity value)?  dayTaskNotes,TResult Function( DayBriefingEntity value)?  dayBriefing,TResult Function( DayDirectiveEntity value)?  dayDirective,TResult Function( DayStatusEventEntity value)?  dayStatusEvent,TResult Function( WeekRollupEntity value)?  weekRollup,TResult Function( AttentionRequestEntity value)?  attentionRequest,TResult Function( AttentionClaimDispositionEntity value)?  attentionClaimDisposition,TResult Function( AttentionAwardEntity value)?  attentionAward,TResult Function( StandingAgreementEntity value)?  standingAgreement,TResult Function( AgentTemplateEntity value)?  agentTemplate,TResult Function( AgentTemplateVersionEntity value)?  agentTemplateVersion,TResult Function( AgentTemplateHeadEntity value)?  agentTemplateHead,TResult Function( EvolutionSessionEntity value)?  evolutionSession,TResult Function( EvolutionSessionRecapEntity value)?  evolutionSessionRecap,TResult Function( EvolutionNoteEntity value)?  evolutionNote,TResult Function( ChangeSetEntity value)?  changeSet,TResult Function( ChangeDecisionEntity value)?  changeDecision,TResult Function( ProjectRecommendationRunEntity value)?  projectRecommendationRun,TResult Function( ProjectRecommendationEntity value)?  projectRecommendation,TResult Function( WakeTokenUsageEntity value)?  wakeTokenUsage,TResult Function( SoulDocumentEntity value)?  soulDocument,TResult Function( SoulDocumentVersionEntity value)?  soulDocumentVersion,TResult Function( SoulDocumentHeadEntity value)?  soulDocumentHead,TResult Function( GoalSpecVersionEntity value)?  goalSpecVersion,TResult Function( GoalSpecHeadEntity value)?  goalSpecHead,TResult Function( GoalProgressEntity value)?  goalProgress,TResult Function( GoalNudgeEntity value)?  goalNudge,TResult Function( RelationshipNudgeEntity value)?  relationshipNudge,TResult Function( RelationshipHealthEntity value)?  relationshipHealth,TResult Function( AgentUnknownEntity value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AgentQueryChatEventEntity() when queryChatEvent != null:
return queryChatEvent(_that);case AgentIdentityEntity() when agent != null:
return agent(_that);case AgentStateEntity() when agentState != null:
return agentState(_that);case AgentMessageEntity() when agentMessage != null:
return agentMessage(_that);case AgentMessagePayloadEntity() when agentMessagePayload != null:
return agentMessagePayload(_that);case AgentReportEntity() when agentReport != null:
return agentReport(_that);case AgentReportHeadEntity() when agentReportHead != null:
return agentReportHead(_that);case ScheduledWakeEntity() when scheduledWake != null:
return scheduledWake(_that);case CaptureEntity() when capture != null:
return capture(_that);case PlannerKnowledgeEntity() when plannerKnowledge != null:
return plannerKnowledge(_that);case ParsedItemEntity() when parsedItem != null:
return parsedItem(_that);case DayPlanEntity() when dayPlan != null:
return dayPlan(_that);case DaySummaryEntity() when daySummary != null:
return daySummary(_that);case EveningPlanEntity() when eveningPlan != null:
return eveningPlan(_that);case DayTaskNotesEntity() when dayTaskNotes != null:
return dayTaskNotes(_that);case DayBriefingEntity() when dayBriefing != null:
return dayBriefing(_that);case DayDirectiveEntity() when dayDirective != null:
return dayDirective(_that);case DayStatusEventEntity() when dayStatusEvent != null:
return dayStatusEvent(_that);case WeekRollupEntity() when weekRollup != null:
return weekRollup(_that);case AttentionRequestEntity() when attentionRequest != null:
return attentionRequest(_that);case AttentionClaimDispositionEntity() when attentionClaimDisposition != null:
return attentionClaimDisposition(_that);case AttentionAwardEntity() when attentionAward != null:
return attentionAward(_that);case StandingAgreementEntity() when standingAgreement != null:
return standingAgreement(_that);case AgentTemplateEntity() when agentTemplate != null:
return agentTemplate(_that);case AgentTemplateVersionEntity() when agentTemplateVersion != null:
return agentTemplateVersion(_that);case AgentTemplateHeadEntity() when agentTemplateHead != null:
return agentTemplateHead(_that);case EvolutionSessionEntity() when evolutionSession != null:
return evolutionSession(_that);case EvolutionSessionRecapEntity() when evolutionSessionRecap != null:
return evolutionSessionRecap(_that);case EvolutionNoteEntity() when evolutionNote != null:
return evolutionNote(_that);case ChangeSetEntity() when changeSet != null:
return changeSet(_that);case ChangeDecisionEntity() when changeDecision != null:
return changeDecision(_that);case ProjectRecommendationRunEntity() when projectRecommendationRun != null:
return projectRecommendationRun(_that);case ProjectRecommendationEntity() when projectRecommendation != null:
return projectRecommendation(_that);case WakeTokenUsageEntity() when wakeTokenUsage != null:
return wakeTokenUsage(_that);case SoulDocumentEntity() when soulDocument != null:
return soulDocument(_that);case SoulDocumentVersionEntity() when soulDocumentVersion != null:
return soulDocumentVersion(_that);case SoulDocumentHeadEntity() when soulDocumentHead != null:
return soulDocumentHead(_that);case GoalSpecVersionEntity() when goalSpecVersion != null:
return goalSpecVersion(_that);case GoalSpecHeadEntity() when goalSpecHead != null:
return goalSpecHead(_that);case GoalProgressEntity() when goalProgress != null:
return goalProgress(_that);case GoalNudgeEntity() when goalNudge != null:
return goalNudge(_that);case RelationshipNudgeEntity() when relationshipNudge != null:
return relationshipNudge(_that);case RelationshipHealthEntity() when relationshipHealth != null:
return relationshipHealth(_that);case AgentUnknownEntity() when unknown != null:
return unknown(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AgentQueryChatEventEntity value)  queryChatEvent,required TResult Function( AgentIdentityEntity value)  agent,required TResult Function( AgentStateEntity value)  agentState,required TResult Function( AgentMessageEntity value)  agentMessage,required TResult Function( AgentMessagePayloadEntity value)  agentMessagePayload,required TResult Function( AgentReportEntity value)  agentReport,required TResult Function( AgentReportHeadEntity value)  agentReportHead,required TResult Function( ScheduledWakeEntity value)  scheduledWake,required TResult Function( CaptureEntity value)  capture,required TResult Function( PlannerKnowledgeEntity value)  plannerKnowledge,required TResult Function( ParsedItemEntity value)  parsedItem,required TResult Function( DayPlanEntity value)  dayPlan,required TResult Function( DaySummaryEntity value)  daySummary,required TResult Function( EveningPlanEntity value)  eveningPlan,required TResult Function( DayTaskNotesEntity value)  dayTaskNotes,required TResult Function( DayBriefingEntity value)  dayBriefing,required TResult Function( DayDirectiveEntity value)  dayDirective,required TResult Function( DayStatusEventEntity value)  dayStatusEvent,required TResult Function( WeekRollupEntity value)  weekRollup,required TResult Function( AttentionRequestEntity value)  attentionRequest,required TResult Function( AttentionClaimDispositionEntity value)  attentionClaimDisposition,required TResult Function( AttentionAwardEntity value)  attentionAward,required TResult Function( StandingAgreementEntity value)  standingAgreement,required TResult Function( AgentTemplateEntity value)  agentTemplate,required TResult Function( AgentTemplateVersionEntity value)  agentTemplateVersion,required TResult Function( AgentTemplateHeadEntity value)  agentTemplateHead,required TResult Function( EvolutionSessionEntity value)  evolutionSession,required TResult Function( EvolutionSessionRecapEntity value)  evolutionSessionRecap,required TResult Function( EvolutionNoteEntity value)  evolutionNote,required TResult Function( ChangeSetEntity value)  changeSet,required TResult Function( ChangeDecisionEntity value)  changeDecision,required TResult Function( ProjectRecommendationRunEntity value)  projectRecommendationRun,required TResult Function( ProjectRecommendationEntity value)  projectRecommendation,required TResult Function( WakeTokenUsageEntity value)  wakeTokenUsage,required TResult Function( SoulDocumentEntity value)  soulDocument,required TResult Function( SoulDocumentVersionEntity value)  soulDocumentVersion,required TResult Function( SoulDocumentHeadEntity value)  soulDocumentHead,required TResult Function( GoalSpecVersionEntity value)  goalSpecVersion,required TResult Function( GoalSpecHeadEntity value)  goalSpecHead,required TResult Function( GoalProgressEntity value)  goalProgress,required TResult Function( GoalNudgeEntity value)  goalNudge,required TResult Function( RelationshipNudgeEntity value)  relationshipNudge,required TResult Function( RelationshipHealthEntity value)  relationshipHealth,required TResult Function( AgentUnknownEntity value)  unknown,}){
final _that = this;
switch (_that) {
case AgentQueryChatEventEntity():
return queryChatEvent(_that);case AgentIdentityEntity():
return agent(_that);case AgentStateEntity():
return agentState(_that);case AgentMessageEntity():
return agentMessage(_that);case AgentMessagePayloadEntity():
return agentMessagePayload(_that);case AgentReportEntity():
return agentReport(_that);case AgentReportHeadEntity():
return agentReportHead(_that);case ScheduledWakeEntity():
return scheduledWake(_that);case CaptureEntity():
return capture(_that);case PlannerKnowledgeEntity():
return plannerKnowledge(_that);case ParsedItemEntity():
return parsedItem(_that);case DayPlanEntity():
return dayPlan(_that);case DaySummaryEntity():
return daySummary(_that);case EveningPlanEntity():
return eveningPlan(_that);case DayTaskNotesEntity():
return dayTaskNotes(_that);case DayBriefingEntity():
return dayBriefing(_that);case DayDirectiveEntity():
return dayDirective(_that);case DayStatusEventEntity():
return dayStatusEvent(_that);case WeekRollupEntity():
return weekRollup(_that);case AttentionRequestEntity():
return attentionRequest(_that);case AttentionClaimDispositionEntity():
return attentionClaimDisposition(_that);case AttentionAwardEntity():
return attentionAward(_that);case StandingAgreementEntity():
return standingAgreement(_that);case AgentTemplateEntity():
return agentTemplate(_that);case AgentTemplateVersionEntity():
return agentTemplateVersion(_that);case AgentTemplateHeadEntity():
return agentTemplateHead(_that);case EvolutionSessionEntity():
return evolutionSession(_that);case EvolutionSessionRecapEntity():
return evolutionSessionRecap(_that);case EvolutionNoteEntity():
return evolutionNote(_that);case ChangeSetEntity():
return changeSet(_that);case ChangeDecisionEntity():
return changeDecision(_that);case ProjectRecommendationRunEntity():
return projectRecommendationRun(_that);case ProjectRecommendationEntity():
return projectRecommendation(_that);case WakeTokenUsageEntity():
return wakeTokenUsage(_that);case SoulDocumentEntity():
return soulDocument(_that);case SoulDocumentVersionEntity():
return soulDocumentVersion(_that);case SoulDocumentHeadEntity():
return soulDocumentHead(_that);case GoalSpecVersionEntity():
return goalSpecVersion(_that);case GoalSpecHeadEntity():
return goalSpecHead(_that);case GoalProgressEntity():
return goalProgress(_that);case GoalNudgeEntity():
return goalNudge(_that);case RelationshipNudgeEntity():
return relationshipNudge(_that);case RelationshipHealthEntity():
return relationshipHealth(_that);case AgentUnknownEntity():
return unknown(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AgentQueryChatEventEntity value)?  queryChatEvent,TResult? Function( AgentIdentityEntity value)?  agent,TResult? Function( AgentStateEntity value)?  agentState,TResult? Function( AgentMessageEntity value)?  agentMessage,TResult? Function( AgentMessagePayloadEntity value)?  agentMessagePayload,TResult? Function( AgentReportEntity value)?  agentReport,TResult? Function( AgentReportHeadEntity value)?  agentReportHead,TResult? Function( ScheduledWakeEntity value)?  scheduledWake,TResult? Function( CaptureEntity value)?  capture,TResult? Function( PlannerKnowledgeEntity value)?  plannerKnowledge,TResult? Function( ParsedItemEntity value)?  parsedItem,TResult? Function( DayPlanEntity value)?  dayPlan,TResult? Function( DaySummaryEntity value)?  daySummary,TResult? Function( EveningPlanEntity value)?  eveningPlan,TResult? Function( DayTaskNotesEntity value)?  dayTaskNotes,TResult? Function( DayBriefingEntity value)?  dayBriefing,TResult? Function( DayDirectiveEntity value)?  dayDirective,TResult? Function( DayStatusEventEntity value)?  dayStatusEvent,TResult? Function( WeekRollupEntity value)?  weekRollup,TResult? Function( AttentionRequestEntity value)?  attentionRequest,TResult? Function( AttentionClaimDispositionEntity value)?  attentionClaimDisposition,TResult? Function( AttentionAwardEntity value)?  attentionAward,TResult? Function( StandingAgreementEntity value)?  standingAgreement,TResult? Function( AgentTemplateEntity value)?  agentTemplate,TResult? Function( AgentTemplateVersionEntity value)?  agentTemplateVersion,TResult? Function( AgentTemplateHeadEntity value)?  agentTemplateHead,TResult? Function( EvolutionSessionEntity value)?  evolutionSession,TResult? Function( EvolutionSessionRecapEntity value)?  evolutionSessionRecap,TResult? Function( EvolutionNoteEntity value)?  evolutionNote,TResult? Function( ChangeSetEntity value)?  changeSet,TResult? Function( ChangeDecisionEntity value)?  changeDecision,TResult? Function( ProjectRecommendationRunEntity value)?  projectRecommendationRun,TResult? Function( ProjectRecommendationEntity value)?  projectRecommendation,TResult? Function( WakeTokenUsageEntity value)?  wakeTokenUsage,TResult? Function( SoulDocumentEntity value)?  soulDocument,TResult? Function( SoulDocumentVersionEntity value)?  soulDocumentVersion,TResult? Function( SoulDocumentHeadEntity value)?  soulDocumentHead,TResult? Function( GoalSpecVersionEntity value)?  goalSpecVersion,TResult? Function( GoalSpecHeadEntity value)?  goalSpecHead,TResult? Function( GoalProgressEntity value)?  goalProgress,TResult? Function( GoalNudgeEntity value)?  goalNudge,TResult? Function( RelationshipNudgeEntity value)?  relationshipNudge,TResult? Function( RelationshipHealthEntity value)?  relationshipHealth,TResult? Function( AgentUnknownEntity value)?  unknown,}){
final _that = this;
switch (_that) {
case AgentQueryChatEventEntity() when queryChatEvent != null:
return queryChatEvent(_that);case AgentIdentityEntity() when agent != null:
return agent(_that);case AgentStateEntity() when agentState != null:
return agentState(_that);case AgentMessageEntity() when agentMessage != null:
return agentMessage(_that);case AgentMessagePayloadEntity() when agentMessagePayload != null:
return agentMessagePayload(_that);case AgentReportEntity() when agentReport != null:
return agentReport(_that);case AgentReportHeadEntity() when agentReportHead != null:
return agentReportHead(_that);case ScheduledWakeEntity() when scheduledWake != null:
return scheduledWake(_that);case CaptureEntity() when capture != null:
return capture(_that);case PlannerKnowledgeEntity() when plannerKnowledge != null:
return plannerKnowledge(_that);case ParsedItemEntity() when parsedItem != null:
return parsedItem(_that);case DayPlanEntity() when dayPlan != null:
return dayPlan(_that);case DaySummaryEntity() when daySummary != null:
return daySummary(_that);case EveningPlanEntity() when eveningPlan != null:
return eveningPlan(_that);case DayTaskNotesEntity() when dayTaskNotes != null:
return dayTaskNotes(_that);case DayBriefingEntity() when dayBriefing != null:
return dayBriefing(_that);case DayDirectiveEntity() when dayDirective != null:
return dayDirective(_that);case DayStatusEventEntity() when dayStatusEvent != null:
return dayStatusEvent(_that);case WeekRollupEntity() when weekRollup != null:
return weekRollup(_that);case AttentionRequestEntity() when attentionRequest != null:
return attentionRequest(_that);case AttentionClaimDispositionEntity() when attentionClaimDisposition != null:
return attentionClaimDisposition(_that);case AttentionAwardEntity() when attentionAward != null:
return attentionAward(_that);case StandingAgreementEntity() when standingAgreement != null:
return standingAgreement(_that);case AgentTemplateEntity() when agentTemplate != null:
return agentTemplate(_that);case AgentTemplateVersionEntity() when agentTemplateVersion != null:
return agentTemplateVersion(_that);case AgentTemplateHeadEntity() when agentTemplateHead != null:
return agentTemplateHead(_that);case EvolutionSessionEntity() when evolutionSession != null:
return evolutionSession(_that);case EvolutionSessionRecapEntity() when evolutionSessionRecap != null:
return evolutionSessionRecap(_that);case EvolutionNoteEntity() when evolutionNote != null:
return evolutionNote(_that);case ChangeSetEntity() when changeSet != null:
return changeSet(_that);case ChangeDecisionEntity() when changeDecision != null:
return changeDecision(_that);case ProjectRecommendationRunEntity() when projectRecommendationRun != null:
return projectRecommendationRun(_that);case ProjectRecommendationEntity() when projectRecommendation != null:
return projectRecommendation(_that);case WakeTokenUsageEntity() when wakeTokenUsage != null:
return wakeTokenUsage(_that);case SoulDocumentEntity() when soulDocument != null:
return soulDocument(_that);case SoulDocumentVersionEntity() when soulDocumentVersion != null:
return soulDocumentVersion(_that);case SoulDocumentHeadEntity() when soulDocumentHead != null:
return soulDocumentHead(_that);case GoalSpecVersionEntity() when goalSpecVersion != null:
return goalSpecVersion(_that);case GoalSpecHeadEntity() when goalSpecHead != null:
return goalSpecHead(_that);case GoalProgressEntity() when goalProgress != null:
return goalProgress(_that);case GoalNudgeEntity() when goalNudge != null:
return goalNudge(_that);case RelationshipNudgeEntity() when relationshipNudge != null:
return relationshipNudge(_that);case RelationshipHealthEntity() when relationshipHealth != null:
return relationshipHealth(_that);case AgentUnknownEntity() when unknown != null:
return unknown(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String agentId,  String chatId,  QueryChatEventData data,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  queryChatEvent,TResult Function( String id,  String agentId,  String kind,  String displayName,  AgentLifecycle lifecycle,  AgentInteractionMode mode,  Set<String> allowedCategoryIds,  String currentStateId,  AgentConfig config,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt,  DateTime? destroyedAt,  DateTime? lifecycleUpdatedAt,  DateTime? userStoppedAt,  AgentLifecycle? userStopLifecycle,  DateTime? userResumedAt)?  agent,TResult Function( String id,  String agentId,  AgentSlots slots,  DateTime updatedAt,  VectorClock? vectorClock,  int revision,  DateTime? lastWakeAt,  DateTime? nextWakeAt,  DateTime? sleepUntil,  DateTime? scheduledWakeAt,  String? recentHeadMessageId,  String? latestSummaryMessageId,  int consecutiveFailureCount, @JsonKey(name: 'wakeCounterByHost')  GCounter wakeCounter,  Map<String, int> processedCounterByHost,  Map<String, int> toolCounterByKey, @JsonKey(name: 'dailyWakesByDayHost')  GCounter dailyWakes,  DateTime? reportStaleAt,  DateTime? reportFreshAt,  DateTime? lastWakeFailedAt,  bool awaitingContent,  DateTime? deletedAt)?  agentState,TResult Function( String id,  String agentId,  String threadId,  AgentMessageKind kind,  DateTime createdAt,  VectorClock? vectorClock,  AgentMessageMetadata metadata,  String? prevMessageId,  String? contentEntryId,  String? triggerSourceId,  String? summaryStartMessageId,  String? summaryEndMessageId,  int summaryDepth,  int tokensApprox,  DateTime? deletedAt)?  agentMessage,TResult Function( String id,  String agentId,  DateTime createdAt,  VectorClock? vectorClock,  Map<String, Object?> content,  String contentType,  DateTime? deletedAt)?  agentMessagePayload,TResult Function( String id,  String agentId,  String scope,  DateTime createdAt,  VectorClock? vectorClock,  String content,  String? tldr,  String? oneLiner,  String? episode,  List<AgentReportSection> sections,  double? confidence,  Map<String, Object?> provenance,  DateTime? deletedAt,  String? threadId)?  agentReport,TResult Function( String id,  String agentId,  String scope,  String reportId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentReportHead,TResult Function( String id,  String agentId,  DateTime scheduledAt,  ScheduledWakeStatus status,  String reason,  DateTime updatedAt,  VectorClock? vectorClock,  List<String> triggerTokens,  String? workspaceKey,  DateTime? consumedAt,  String? leaseHostId,  DateTime? leaseUntil,  DateTime? deletedAt)?  scheduledWake,TResult Function( String id,  String agentId,  String transcript,  DateTime capturedAt,  DateTime createdAt,  VectorClock? vectorClock,  String dayId,  String? audioRef,  DateTime? parseCompletedAt,  DateTime? deletedAt)?  capture,TResult Function( String id,  String agentId,  String key,  String hook,  String statementText,  KnowledgeSource source,  KnowledgeStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String value,  String scope,  List<String> tags,  String? supersedesId,  DateTime? confirmedAt,  DateTime? retractedAt,  DateTime? reviewAfter,  DateTime? deletedAt)?  plannerKnowledge,TResult Function( String id,  String agentId,  String captureId,  ParsedItemKind kind,  String title,  String categoryId,  ParsedItemConfidence confidence,  double confidenceScore,  DateTime createdAt,  VectorClock? vectorClock,  bool lowConfidence,  String? spokenPhrase,  String? matchedTaskId,  int? estimateMinutes,  String? timeAnchor,  String? proposedUpdate,  DateTime? deletedAt)?  parsedItem,TResult Function( String id,  String agentId,  String dayId,  DateTime planDate,  DayPlanData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? captureId,  String? runKey,  List<DayAgentEnergyBand> energyBands,  int capacityMinutes,  int scheduledMinutes,  DateTime? deletedAt)?  dayPlan,TResult Function( String id,  String agentId,  String dayId,  String text,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  daySummary,TResult Function( String id,  String agentId,  String dayId,  EveningPlanData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  eveningPlan,TResult Function( String id,  String agentId,  String dayId,  Map<String, String> lines,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  dayTaskNotes,TResult Function( String id,  String agentId,  String dayId,  DayBriefingData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  dayBriefing,TResult Function( String id,  String agentId,  String dayId,  DateTime planDate,  String directiveRevisionId,  DateTime issuedAt,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  List<DayDirectiveCommitment> commitments,  DayCapacityBudget? capacityBudget,  List<DayCarryOverItem> carryOver,  List<String> constraints,  List<String> attentionNotes,  DateTime? deletedAt)?  dayDirective,TResult Function( String id,  String agentId,  String dayId,  DayStatusKind status,  DateTime raisedAt,  DateTime createdAt,  VectorClock? vectorClock,  List<DayStatusReason> reasons,  String note,  DateTime? deletedAt)?  dayStatusEvent,TResult Function( String id,  String agentId,  DateTime weekStart,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  Map<String, int> plannedMinutesByCategory,  Map<String, int> recordedMinutesByCategory,  int daysWithPlans,  String? bucketingRule,  DateTime? deletedAt)?  weekRollup,TResult Function( String id,  String agentId,  AttentionRequestKind kind,  String title,  String categoryId,  int requestedMinutes,  int impact,  int urgency,  AttentionEnergyFit energyFit,  List<AttentionEvidenceRef> evidenceRefs,  DateTime createdAt,  VectorClock? vectorClock,  AttentionClaimScopeKind scopeKind,  AttentionRequestStatus status,  DateTime? rangeStart,  DateTime? rangeEnd,  DateTime? earliestStart,  DateTime? latestEnd,  DateTime? deadline,  DateTime? nextReviewAt,  String? targetId,  String? targetKind,  String? cadence,  String? rationale,  DateTime? deletedAt)?  attentionRequest,TResult Function( String id,  String agentId,  String requestId,  AttentionClaimStatus status,  DateTime createdAt,  VectorClock? vectorClock,  String? awardId,  String? planId,  String? changeSetId,  String? reason,  DateTime? nextReviewAt,  DateTime? deletedAt)?  attentionClaimDisposition,TResult Function( String id,  String agentId,  String requestId,  String dayId,  String planId,  String blockId,  String categoryId,  String title,  DateTime startTime,  DateTime endTime,  int rank,  int utilityScore,  DateTime createdAt,  VectorClock? vectorClock,  AttentionAwardStatus status,  String? taskId,  String? rationale,  DateTime? deletedAt)?  attentionAward,TResult Function( String id,  String agentId,  String title,  StandingAgreementScope scope,  StandingAgreementCadence cadence,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  StandingAgreementStatus status,  StandingAgreementEnforcement enforcement,  StandingAgreementApprovalMode approvalMode,  String? categoryId,  String? targetId,  String? targetKind,  String? customScope,  String? customCadence,  int? minCount,  int? maxCount,  int? minMinutes,  int? maxMinutes,  int? preferredSessionMinutes,  bool canPreempt,  int priority,  List<String> preemptibleCategoryIds,  List<String> protectedCategoryIds,  List<AttentionEvidenceRef> evidenceRefs,  DateTime? activeFrom,  DateTime? activeUntil,  String? rationale,  DateTime? deletedAt)?  standingAgreement,TResult Function( String id,  String agentId,  String displayName,  AgentTemplateKind kind,  String modelId,  Set<String> categoryIds,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? profileId,  DateTime? deletedAt)?  agentTemplate,TResult Function( String id,  String agentId,  int version,  AgentTemplateVersionStatus status,  String directives,  String authoredBy,  DateTime createdAt,  VectorClock? vectorClock,  String generalDirective,  String reportDirective,  String? modelId,  String? profileId,  DateTime? deletedAt)?  agentTemplateVersion,TResult Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentTemplateHead,TResult Function( String id,  String agentId,  String templateId,  int sessionNumber,  EvolutionSessionStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? proposedVersionId,  String? proposedSoulVersionId,  String? feedbackSummary,  double? userRating,  DateTime? completedAt,  DateTime? deletedAt)?  evolutionSession,TResult Function( String id,  String agentId,  String sessionId,  DateTime createdAt,  VectorClock? vectorClock,  String tldr,  String recapMarkdown,  Map<String, int> categoryRatings,  List<Map<String, String>> transcript,  String? approvedChangeSummary,  DateTime? deletedAt)?  evolutionSessionRecap,TResult Function( String id,  String agentId,  String sessionId,  EvolutionNoteKind kind,  DateTime createdAt,  VectorClock? vectorClock,  String content,  DateTime? deletedAt)?  evolutionNote,TResult Function( String id,  String agentId,  String taskId,  String threadId,  String runKey,  ChangeSetStatus status,  List<ChangeItem> items,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? resolvedAt,  DateTime? deletedAt)?  changeSet,TResult Function( String id,  String agentId,  String changeSetId,  int itemIndex,  String toolName,  ChangeDecisionVerdict verdict,  DateTime createdAt,  VectorClock? vectorClock,  DecisionActor actor,  String? taskId,  String? rejectionReason,  String? retractionReason,  String? humanSummary,  Map<String, dynamic>? args,  DateTime? deletedAt)?  changeDecision,TResult Function( String id,  String agentId,  String projectId,  List<String> recommendationIds,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  projectRecommendationRun,TResult Function( String id,  String agentId,  String projectId,  String title,  int position,  ProjectRecommendationStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? sourceRunId,  String? sourceChangeSetId,  String? sourceDecisionId,  String? rationale,  String? priority,  String? createdTaskId,  DateTime? resolvedAt,  DateTime? dismissedAt,  DateTime? supersededAt,  DateTime? deletedAt)?  projectRecommendation,TResult Function( String id,  String agentId,  String runKey,  String threadId,  String modelId,  DateTime createdAt,  VectorClock? vectorClock,  String? templateId,  String? templateVersionId,  String? soulDocumentId,  String? soulDocumentVersionId,  int? inputTokens,  int? outputTokens,  int? thoughtsTokens,  int? cachedInputTokens,  DateTime? deletedAt)?  wakeTokenUsage,TResult Function( String id,  String agentId,  String displayName,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  soulDocument,TResult Function( String id,  String agentId,  int version,  SoulDocumentVersionStatus status,  String authoredBy,  DateTime createdAt,  VectorClock? vectorClock,  String voiceDirective,  String toneBounds,  String coachingStyle,  String antiSycophancyPolicy,  String? sourceSessionId,  String? diffFromVersionId,  DateTime? deletedAt)?  soulDocumentVersion,TResult Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  soulDocumentHead,TResult Function( String id,  String agentId,  int version,  GoalSpecVersionStatus status,  String authoredBy,  String title,  String statement,  GoalCriterion criteria,  DateTime createdAt,  VectorClock? vectorClock,  String? sourceSessionId,  String? diffFromVersionId,  DateTime? startDate,  DateTime? targetDate,  String? rationale,  bool? checkInsAreSubstance,  DateTime? deletedAt)?  goalSpecVersion,TResult Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  goalSpecHead,TResult Function( String id,  String agentId,  String periodKey,  GoalTrackStatus trackStatus,  double attainment,  double dataCoverage,  bool satisfied,  String specVersionId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  List<GoalCriterionProgress> criterionResults,  bool? paceFeasible,  double? shortTermAttainment,  int? deficit,  int? buffer,  DateTime? deletedAt)?  goalProgress,TResult Function( String id,  String agentId,  NudgeStatus status,  NudgeBrief brief,  String briefDigest,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? runKey,  String? threadId,  String? triggerProgressId,  String? reasonSummary,  DateTime? staleAt,  DateTime? activatedAt,  DateTime? dismissedAt,  DateTime? retiredAt,  DateTime? expiredAt,  DateTime? supersededAt,  DateTime? snoozedUntil,  NudgeBannerSnoozeDuration? lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory,  DateTime? dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory,  int activationCount,  List<NudgeRating> ratings, @JsonKey(name: 'totalVisibleMsByHost')  GCounter totalVisibleMs, @JsonKey(name: 'impressionCountByHost')  GCounter impressionCount,  DateTime? firstShownAt,  DateTime? lastShownAt,  Map<String, String> provenance,  DateTime? deletedAt)?  goalNudge,TResult Function( String id,  String agentId,  NudgeStatus status,  NudgeBrief brief,  String briefDigest,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? runKey,  String? threadId,  String? triggerRegisterId,  String? reasonSummary,  DateTime? staleAt,  DateTime? activatedAt,  DateTime? dismissedAt,  DateTime? retiredAt,  DateTime? expiredAt,  DateTime? supersededAt,  DateTime? snoozedUntil,  NudgeBannerSnoozeDuration? lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory,  DateTime? dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory,  int activationCount,  List<NudgeRating> ratings, @JsonKey(name: 'totalVisibleMsByHost')  GCounter totalVisibleMs, @JsonKey(name: 'impressionCountByHost')  GCounter impressionCount,  DateTime? firstShownAt,  DateTime? lastShownAt,  Map<String, String> provenance,  DateTime? deletedAt)?  relationshipNudge,TResult Function( String id,  String agentId,  String relationshipId,  RelationshipCadenceStatus status,  int cadenceDays,  DateTime referenceAt,  DateTime dueAt,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? lastCheckInAt,  DateTime? deletedAt)?  relationshipHealth,TResult Function( String id,  String agentId,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AgentQueryChatEventEntity() when queryChatEvent != null:
return queryChatEvent(_that.id,_that.agentId,_that.chatId,_that.data,_that.createdAt,_that.vectorClock,_that.deletedAt);case AgentIdentityEntity() when agent != null:
return agent(_that.id,_that.agentId,_that.kind,_that.displayName,_that.lifecycle,_that.mode,_that.allowedCategoryIds,_that.currentStateId,_that.config,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt,_that.destroyedAt,_that.lifecycleUpdatedAt,_that.userStoppedAt,_that.userStopLifecycle,_that.userResumedAt);case AgentStateEntity() when agentState != null:
return agentState(_that.id,_that.agentId,_that.slots,_that.updatedAt,_that.vectorClock,_that.revision,_that.lastWakeAt,_that.nextWakeAt,_that.sleepUntil,_that.scheduledWakeAt,_that.recentHeadMessageId,_that.latestSummaryMessageId,_that.consecutiveFailureCount,_that.wakeCounter,_that.processedCounterByHost,_that.toolCounterByKey,_that.dailyWakes,_that.reportStaleAt,_that.reportFreshAt,_that.lastWakeFailedAt,_that.awaitingContent,_that.deletedAt);case AgentMessageEntity() when agentMessage != null:
return agentMessage(_that.id,_that.agentId,_that.threadId,_that.kind,_that.createdAt,_that.vectorClock,_that.metadata,_that.prevMessageId,_that.contentEntryId,_that.triggerSourceId,_that.summaryStartMessageId,_that.summaryEndMessageId,_that.summaryDepth,_that.tokensApprox,_that.deletedAt);case AgentMessagePayloadEntity() when agentMessagePayload != null:
return agentMessagePayload(_that.id,_that.agentId,_that.createdAt,_that.vectorClock,_that.content,_that.contentType,_that.deletedAt);case AgentReportEntity() when agentReport != null:
return agentReport(_that.id,_that.agentId,_that.scope,_that.createdAt,_that.vectorClock,_that.content,_that.tldr,_that.oneLiner,_that.episode,_that.sections,_that.confidence,_that.provenance,_that.deletedAt,_that.threadId);case AgentReportHeadEntity() when agentReportHead != null:
return agentReportHead(_that.id,_that.agentId,_that.scope,_that.reportId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ScheduledWakeEntity() when scheduledWake != null:
return scheduledWake(_that.id,_that.agentId,_that.scheduledAt,_that.status,_that.reason,_that.updatedAt,_that.vectorClock,_that.triggerTokens,_that.workspaceKey,_that.consumedAt,_that.leaseHostId,_that.leaseUntil,_that.deletedAt);case CaptureEntity() when capture != null:
return capture(_that.id,_that.agentId,_that.transcript,_that.capturedAt,_that.createdAt,_that.vectorClock,_that.dayId,_that.audioRef,_that.parseCompletedAt,_that.deletedAt);case PlannerKnowledgeEntity() when plannerKnowledge != null:
return plannerKnowledge(_that.id,_that.agentId,_that.key,_that.hook,_that.statementText,_that.source,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.value,_that.scope,_that.tags,_that.supersedesId,_that.confirmedAt,_that.retractedAt,_that.reviewAfter,_that.deletedAt);case ParsedItemEntity() when parsedItem != null:
return parsedItem(_that.id,_that.agentId,_that.captureId,_that.kind,_that.title,_that.categoryId,_that.confidence,_that.confidenceScore,_that.createdAt,_that.vectorClock,_that.lowConfidence,_that.spokenPhrase,_that.matchedTaskId,_that.estimateMinutes,_that.timeAnchor,_that.proposedUpdate,_that.deletedAt);case DayPlanEntity() when dayPlan != null:
return dayPlan(_that.id,_that.agentId,_that.dayId,_that.planDate,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.captureId,_that.runKey,_that.energyBands,_that.capacityMinutes,_that.scheduledMinutes,_that.deletedAt);case DaySummaryEntity() when daySummary != null:
return daySummary(_that.id,_that.agentId,_that.dayId,_that.text,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case EveningPlanEntity() when eveningPlan != null:
return eveningPlan(_that.id,_that.agentId,_that.dayId,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayTaskNotesEntity() when dayTaskNotes != null:
return dayTaskNotes(_that.id,_that.agentId,_that.dayId,_that.lines,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayBriefingEntity() when dayBriefing != null:
return dayBriefing(_that.id,_that.agentId,_that.dayId,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayDirectiveEntity() when dayDirective != null:
return dayDirective(_that.id,_that.agentId,_that.dayId,_that.planDate,_that.directiveRevisionId,_that.issuedAt,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.commitments,_that.capacityBudget,_that.carryOver,_that.constraints,_that.attentionNotes,_that.deletedAt);case DayStatusEventEntity() when dayStatusEvent != null:
return dayStatusEvent(_that.id,_that.agentId,_that.dayId,_that.status,_that.raisedAt,_that.createdAt,_that.vectorClock,_that.reasons,_that.note,_that.deletedAt);case WeekRollupEntity() when weekRollup != null:
return weekRollup(_that.id,_that.agentId,_that.weekStart,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.plannedMinutesByCategory,_that.recordedMinutesByCategory,_that.daysWithPlans,_that.bucketingRule,_that.deletedAt);case AttentionRequestEntity() when attentionRequest != null:
return attentionRequest(_that.id,_that.agentId,_that.kind,_that.title,_that.categoryId,_that.requestedMinutes,_that.impact,_that.urgency,_that.energyFit,_that.evidenceRefs,_that.createdAt,_that.vectorClock,_that.scopeKind,_that.status,_that.rangeStart,_that.rangeEnd,_that.earliestStart,_that.latestEnd,_that.deadline,_that.nextReviewAt,_that.targetId,_that.targetKind,_that.cadence,_that.rationale,_that.deletedAt);case AttentionClaimDispositionEntity() when attentionClaimDisposition != null:
return attentionClaimDisposition(_that.id,_that.agentId,_that.requestId,_that.status,_that.createdAt,_that.vectorClock,_that.awardId,_that.planId,_that.changeSetId,_that.reason,_that.nextReviewAt,_that.deletedAt);case AttentionAwardEntity() when attentionAward != null:
return attentionAward(_that.id,_that.agentId,_that.requestId,_that.dayId,_that.planId,_that.blockId,_that.categoryId,_that.title,_that.startTime,_that.endTime,_that.rank,_that.utilityScore,_that.createdAt,_that.vectorClock,_that.status,_that.taskId,_that.rationale,_that.deletedAt);case StandingAgreementEntity() when standingAgreement != null:
return standingAgreement(_that.id,_that.agentId,_that.title,_that.scope,_that.cadence,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.status,_that.enforcement,_that.approvalMode,_that.categoryId,_that.targetId,_that.targetKind,_that.customScope,_that.customCadence,_that.minCount,_that.maxCount,_that.minMinutes,_that.maxMinutes,_that.preferredSessionMinutes,_that.canPreempt,_that.priority,_that.preemptibleCategoryIds,_that.protectedCategoryIds,_that.evidenceRefs,_that.activeFrom,_that.activeUntil,_that.rationale,_that.deletedAt);case AgentTemplateEntity() when agentTemplate != null:
return agentTemplate(_that.id,_that.agentId,_that.displayName,_that.kind,_that.modelId,_that.categoryIds,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.profileId,_that.deletedAt);case AgentTemplateVersionEntity() when agentTemplateVersion != null:
return agentTemplateVersion(_that.id,_that.agentId,_that.version,_that.status,_that.directives,_that.authoredBy,_that.createdAt,_that.vectorClock,_that.generalDirective,_that.reportDirective,_that.modelId,_that.profileId,_that.deletedAt);case AgentTemplateHeadEntity() when agentTemplateHead != null:
return agentTemplateHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case EvolutionSessionEntity() when evolutionSession != null:
return evolutionSession(_that.id,_that.agentId,_that.templateId,_that.sessionNumber,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.proposedVersionId,_that.proposedSoulVersionId,_that.feedbackSummary,_that.userRating,_that.completedAt,_that.deletedAt);case EvolutionSessionRecapEntity() when evolutionSessionRecap != null:
return evolutionSessionRecap(_that.id,_that.agentId,_that.sessionId,_that.createdAt,_that.vectorClock,_that.tldr,_that.recapMarkdown,_that.categoryRatings,_that.transcript,_that.approvedChangeSummary,_that.deletedAt);case EvolutionNoteEntity() when evolutionNote != null:
return evolutionNote(_that.id,_that.agentId,_that.sessionId,_that.kind,_that.createdAt,_that.vectorClock,_that.content,_that.deletedAt);case ChangeSetEntity() when changeSet != null:
return changeSet(_that.id,_that.agentId,_that.taskId,_that.threadId,_that.runKey,_that.status,_that.items,_that.createdAt,_that.vectorClock,_that.resolvedAt,_that.deletedAt);case ChangeDecisionEntity() when changeDecision != null:
return changeDecision(_that.id,_that.agentId,_that.changeSetId,_that.itemIndex,_that.toolName,_that.verdict,_that.createdAt,_that.vectorClock,_that.actor,_that.taskId,_that.rejectionReason,_that.retractionReason,_that.humanSummary,_that.args,_that.deletedAt);case ProjectRecommendationRunEntity() when projectRecommendationRun != null:
return projectRecommendationRun(_that.id,_that.agentId,_that.projectId,_that.recommendationIds,_that.createdAt,_that.vectorClock,_that.deletedAt);case ProjectRecommendationEntity() when projectRecommendation != null:
return projectRecommendation(_that.id,_that.agentId,_that.projectId,_that.title,_that.position,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.sourceRunId,_that.sourceChangeSetId,_that.sourceDecisionId,_that.rationale,_that.priority,_that.createdTaskId,_that.resolvedAt,_that.dismissedAt,_that.supersededAt,_that.deletedAt);case WakeTokenUsageEntity() when wakeTokenUsage != null:
return wakeTokenUsage(_that.id,_that.agentId,_that.runKey,_that.threadId,_that.modelId,_that.createdAt,_that.vectorClock,_that.templateId,_that.templateVersionId,_that.soulDocumentId,_that.soulDocumentVersionId,_that.inputTokens,_that.outputTokens,_that.thoughtsTokens,_that.cachedInputTokens,_that.deletedAt);case SoulDocumentEntity() when soulDocument != null:
return soulDocument(_that.id,_that.agentId,_that.displayName,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case SoulDocumentVersionEntity() when soulDocumentVersion != null:
return soulDocumentVersion(_that.id,_that.agentId,_that.version,_that.status,_that.authoredBy,_that.createdAt,_that.vectorClock,_that.voiceDirective,_that.toneBounds,_that.coachingStyle,_that.antiSycophancyPolicy,_that.sourceSessionId,_that.diffFromVersionId,_that.deletedAt);case SoulDocumentHeadEntity() when soulDocumentHead != null:
return soulDocumentHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalSpecVersionEntity() when goalSpecVersion != null:
return goalSpecVersion(_that.id,_that.agentId,_that.version,_that.status,_that.authoredBy,_that.title,_that.statement,_that.criteria,_that.createdAt,_that.vectorClock,_that.sourceSessionId,_that.diffFromVersionId,_that.startDate,_that.targetDate,_that.rationale,_that.checkInsAreSubstance,_that.deletedAt);case GoalSpecHeadEntity() when goalSpecHead != null:
return goalSpecHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalProgressEntity() when goalProgress != null:
return goalProgress(_that.id,_that.agentId,_that.periodKey,_that.trackStatus,_that.attainment,_that.dataCoverage,_that.satisfied,_that.specVersionId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.criterionResults,_that.paceFeasible,_that.shortTermAttainment,_that.deficit,_that.buffer,_that.deletedAt);case GoalNudgeEntity() when goalNudge != null:
return goalNudge(_that.id,_that.agentId,_that.status,_that.brief,_that.briefDigest,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.runKey,_that.threadId,_that.triggerProgressId,_that.reasonSummary,_that.staleAt,_that.activatedAt,_that.dismissedAt,_that.retiredAt,_that.expiredAt,_that.supersededAt,_that.snoozedUntil,_that.lastSnoozeDuration,_that.snoozeHistory,_that.dismissedForDayAt,_that.dismissalHistory,_that.activationCount,_that.ratings,_that.totalVisibleMs,_that.impressionCount,_that.firstShownAt,_that.lastShownAt,_that.provenance,_that.deletedAt);case RelationshipNudgeEntity() when relationshipNudge != null:
return relationshipNudge(_that.id,_that.agentId,_that.status,_that.brief,_that.briefDigest,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.runKey,_that.threadId,_that.triggerRegisterId,_that.reasonSummary,_that.staleAt,_that.activatedAt,_that.dismissedAt,_that.retiredAt,_that.expiredAt,_that.supersededAt,_that.snoozedUntil,_that.lastSnoozeDuration,_that.snoozeHistory,_that.dismissedForDayAt,_that.dismissalHistory,_that.activationCount,_that.ratings,_that.totalVisibleMs,_that.impressionCount,_that.firstShownAt,_that.lastShownAt,_that.provenance,_that.deletedAt);case RelationshipHealthEntity() when relationshipHealth != null:
return relationshipHealth(_that.id,_that.agentId,_that.relationshipId,_that.status,_that.cadenceDays,_that.referenceAt,_that.dueAt,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.lastCheckInAt,_that.deletedAt);case AgentUnknownEntity() when unknown != null:
return unknown(_that.id,_that.agentId,_that.createdAt,_that.vectorClock,_that.deletedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String agentId,  String chatId,  QueryChatEventData data,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)  queryChatEvent,required TResult Function( String id,  String agentId,  String kind,  String displayName,  AgentLifecycle lifecycle,  AgentInteractionMode mode,  Set<String> allowedCategoryIds,  String currentStateId,  AgentConfig config,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt,  DateTime? destroyedAt,  DateTime? lifecycleUpdatedAt,  DateTime? userStoppedAt,  AgentLifecycle? userStopLifecycle,  DateTime? userResumedAt)  agent,required TResult Function( String id,  String agentId,  AgentSlots slots,  DateTime updatedAt,  VectorClock? vectorClock,  int revision,  DateTime? lastWakeAt,  DateTime? nextWakeAt,  DateTime? sleepUntil,  DateTime? scheduledWakeAt,  String? recentHeadMessageId,  String? latestSummaryMessageId,  int consecutiveFailureCount, @JsonKey(name: 'wakeCounterByHost')  GCounter wakeCounter,  Map<String, int> processedCounterByHost,  Map<String, int> toolCounterByKey, @JsonKey(name: 'dailyWakesByDayHost')  GCounter dailyWakes,  DateTime? reportStaleAt,  DateTime? reportFreshAt,  DateTime? lastWakeFailedAt,  bool awaitingContent,  DateTime? deletedAt)  agentState,required TResult Function( String id,  String agentId,  String threadId,  AgentMessageKind kind,  DateTime createdAt,  VectorClock? vectorClock,  AgentMessageMetadata metadata,  String? prevMessageId,  String? contentEntryId,  String? triggerSourceId,  String? summaryStartMessageId,  String? summaryEndMessageId,  int summaryDepth,  int tokensApprox,  DateTime? deletedAt)  agentMessage,required TResult Function( String id,  String agentId,  DateTime createdAt,  VectorClock? vectorClock,  Map<String, Object?> content,  String contentType,  DateTime? deletedAt)  agentMessagePayload,required TResult Function( String id,  String agentId,  String scope,  DateTime createdAt,  VectorClock? vectorClock,  String content,  String? tldr,  String? oneLiner,  String? episode,  List<AgentReportSection> sections,  double? confidence,  Map<String, Object?> provenance,  DateTime? deletedAt,  String? threadId)  agentReport,required TResult Function( String id,  String agentId,  String scope,  String reportId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentReportHead,required TResult Function( String id,  String agentId,  DateTime scheduledAt,  ScheduledWakeStatus status,  String reason,  DateTime updatedAt,  VectorClock? vectorClock,  List<String> triggerTokens,  String? workspaceKey,  DateTime? consumedAt,  String? leaseHostId,  DateTime? leaseUntil,  DateTime? deletedAt)  scheduledWake,required TResult Function( String id,  String agentId,  String transcript,  DateTime capturedAt,  DateTime createdAt,  VectorClock? vectorClock,  String dayId,  String? audioRef,  DateTime? parseCompletedAt,  DateTime? deletedAt)  capture,required TResult Function( String id,  String agentId,  String key,  String hook,  String statementText,  KnowledgeSource source,  KnowledgeStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String value,  String scope,  List<String> tags,  String? supersedesId,  DateTime? confirmedAt,  DateTime? retractedAt,  DateTime? reviewAfter,  DateTime? deletedAt)  plannerKnowledge,required TResult Function( String id,  String agentId,  String captureId,  ParsedItemKind kind,  String title,  String categoryId,  ParsedItemConfidence confidence,  double confidenceScore,  DateTime createdAt,  VectorClock? vectorClock,  bool lowConfidence,  String? spokenPhrase,  String? matchedTaskId,  int? estimateMinutes,  String? timeAnchor,  String? proposedUpdate,  DateTime? deletedAt)  parsedItem,required TResult Function( String id,  String agentId,  String dayId,  DateTime planDate,  DayPlanData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? captureId,  String? runKey,  List<DayAgentEnergyBand> energyBands,  int capacityMinutes,  int scheduledMinutes,  DateTime? deletedAt)  dayPlan,required TResult Function( String id,  String agentId,  String dayId,  String text,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  daySummary,required TResult Function( String id,  String agentId,  String dayId,  EveningPlanData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  eveningPlan,required TResult Function( String id,  String agentId,  String dayId,  Map<String, String> lines,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  dayTaskNotes,required TResult Function( String id,  String agentId,  String dayId,  DayBriefingData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  dayBriefing,required TResult Function( String id,  String agentId,  String dayId,  DateTime planDate,  String directiveRevisionId,  DateTime issuedAt,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  List<DayDirectiveCommitment> commitments,  DayCapacityBudget? capacityBudget,  List<DayCarryOverItem> carryOver,  List<String> constraints,  List<String> attentionNotes,  DateTime? deletedAt)  dayDirective,required TResult Function( String id,  String agentId,  String dayId,  DayStatusKind status,  DateTime raisedAt,  DateTime createdAt,  VectorClock? vectorClock,  List<DayStatusReason> reasons,  String note,  DateTime? deletedAt)  dayStatusEvent,required TResult Function( String id,  String agentId,  DateTime weekStart,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  Map<String, int> plannedMinutesByCategory,  Map<String, int> recordedMinutesByCategory,  int daysWithPlans,  String? bucketingRule,  DateTime? deletedAt)  weekRollup,required TResult Function( String id,  String agentId,  AttentionRequestKind kind,  String title,  String categoryId,  int requestedMinutes,  int impact,  int urgency,  AttentionEnergyFit energyFit,  List<AttentionEvidenceRef> evidenceRefs,  DateTime createdAt,  VectorClock? vectorClock,  AttentionClaimScopeKind scopeKind,  AttentionRequestStatus status,  DateTime? rangeStart,  DateTime? rangeEnd,  DateTime? earliestStart,  DateTime? latestEnd,  DateTime? deadline,  DateTime? nextReviewAt,  String? targetId,  String? targetKind,  String? cadence,  String? rationale,  DateTime? deletedAt)  attentionRequest,required TResult Function( String id,  String agentId,  String requestId,  AttentionClaimStatus status,  DateTime createdAt,  VectorClock? vectorClock,  String? awardId,  String? planId,  String? changeSetId,  String? reason,  DateTime? nextReviewAt,  DateTime? deletedAt)  attentionClaimDisposition,required TResult Function( String id,  String agentId,  String requestId,  String dayId,  String planId,  String blockId,  String categoryId,  String title,  DateTime startTime,  DateTime endTime,  int rank,  int utilityScore,  DateTime createdAt,  VectorClock? vectorClock,  AttentionAwardStatus status,  String? taskId,  String? rationale,  DateTime? deletedAt)  attentionAward,required TResult Function( String id,  String agentId,  String title,  StandingAgreementScope scope,  StandingAgreementCadence cadence,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  StandingAgreementStatus status,  StandingAgreementEnforcement enforcement,  StandingAgreementApprovalMode approvalMode,  String? categoryId,  String? targetId,  String? targetKind,  String? customScope,  String? customCadence,  int? minCount,  int? maxCount,  int? minMinutes,  int? maxMinutes,  int? preferredSessionMinutes,  bool canPreempt,  int priority,  List<String> preemptibleCategoryIds,  List<String> protectedCategoryIds,  List<AttentionEvidenceRef> evidenceRefs,  DateTime? activeFrom,  DateTime? activeUntil,  String? rationale,  DateTime? deletedAt)  standingAgreement,required TResult Function( String id,  String agentId,  String displayName,  AgentTemplateKind kind,  String modelId,  Set<String> categoryIds,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? profileId,  DateTime? deletedAt)  agentTemplate,required TResult Function( String id,  String agentId,  int version,  AgentTemplateVersionStatus status,  String directives,  String authoredBy,  DateTime createdAt,  VectorClock? vectorClock,  String generalDirective,  String reportDirective,  String? modelId,  String? profileId,  DateTime? deletedAt)  agentTemplateVersion,required TResult Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentTemplateHead,required TResult Function( String id,  String agentId,  String templateId,  int sessionNumber,  EvolutionSessionStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? proposedVersionId,  String? proposedSoulVersionId,  String? feedbackSummary,  double? userRating,  DateTime? completedAt,  DateTime? deletedAt)  evolutionSession,required TResult Function( String id,  String agentId,  String sessionId,  DateTime createdAt,  VectorClock? vectorClock,  String tldr,  String recapMarkdown,  Map<String, int> categoryRatings,  List<Map<String, String>> transcript,  String? approvedChangeSummary,  DateTime? deletedAt)  evolutionSessionRecap,required TResult Function( String id,  String agentId,  String sessionId,  EvolutionNoteKind kind,  DateTime createdAt,  VectorClock? vectorClock,  String content,  DateTime? deletedAt)  evolutionNote,required TResult Function( String id,  String agentId,  String taskId,  String threadId,  String runKey,  ChangeSetStatus status,  List<ChangeItem> items,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? resolvedAt,  DateTime? deletedAt)  changeSet,required TResult Function( String id,  String agentId,  String changeSetId,  int itemIndex,  String toolName,  ChangeDecisionVerdict verdict,  DateTime createdAt,  VectorClock? vectorClock,  DecisionActor actor,  String? taskId,  String? rejectionReason,  String? retractionReason,  String? humanSummary,  Map<String, dynamic>? args,  DateTime? deletedAt)  changeDecision,required TResult Function( String id,  String agentId,  String projectId,  List<String> recommendationIds,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)  projectRecommendationRun,required TResult Function( String id,  String agentId,  String projectId,  String title,  int position,  ProjectRecommendationStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? sourceRunId,  String? sourceChangeSetId,  String? sourceDecisionId,  String? rationale,  String? priority,  String? createdTaskId,  DateTime? resolvedAt,  DateTime? dismissedAt,  DateTime? supersededAt,  DateTime? deletedAt)  projectRecommendation,required TResult Function( String id,  String agentId,  String runKey,  String threadId,  String modelId,  DateTime createdAt,  VectorClock? vectorClock,  String? templateId,  String? templateVersionId,  String? soulDocumentId,  String? soulDocumentVersionId,  int? inputTokens,  int? outputTokens,  int? thoughtsTokens,  int? cachedInputTokens,  DateTime? deletedAt)  wakeTokenUsage,required TResult Function( String id,  String agentId,  String displayName,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  soulDocument,required TResult Function( String id,  String agentId,  int version,  SoulDocumentVersionStatus status,  String authoredBy,  DateTime createdAt,  VectorClock? vectorClock,  String voiceDirective,  String toneBounds,  String coachingStyle,  String antiSycophancyPolicy,  String? sourceSessionId,  String? diffFromVersionId,  DateTime? deletedAt)  soulDocumentVersion,required TResult Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  soulDocumentHead,required TResult Function( String id,  String agentId,  int version,  GoalSpecVersionStatus status,  String authoredBy,  String title,  String statement,  GoalCriterion criteria,  DateTime createdAt,  VectorClock? vectorClock,  String? sourceSessionId,  String? diffFromVersionId,  DateTime? startDate,  DateTime? targetDate,  String? rationale,  bool? checkInsAreSubstance,  DateTime? deletedAt)  goalSpecVersion,required TResult Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  goalSpecHead,required TResult Function( String id,  String agentId,  String periodKey,  GoalTrackStatus trackStatus,  double attainment,  double dataCoverage,  bool satisfied,  String specVersionId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  List<GoalCriterionProgress> criterionResults,  bool? paceFeasible,  double? shortTermAttainment,  int? deficit,  int? buffer,  DateTime? deletedAt)  goalProgress,required TResult Function( String id,  String agentId,  NudgeStatus status,  NudgeBrief brief,  String briefDigest,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? runKey,  String? threadId,  String? triggerProgressId,  String? reasonSummary,  DateTime? staleAt,  DateTime? activatedAt,  DateTime? dismissedAt,  DateTime? retiredAt,  DateTime? expiredAt,  DateTime? supersededAt,  DateTime? snoozedUntil,  NudgeBannerSnoozeDuration? lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory,  DateTime? dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory,  int activationCount,  List<NudgeRating> ratings, @JsonKey(name: 'totalVisibleMsByHost')  GCounter totalVisibleMs, @JsonKey(name: 'impressionCountByHost')  GCounter impressionCount,  DateTime? firstShownAt,  DateTime? lastShownAt,  Map<String, String> provenance,  DateTime? deletedAt)  goalNudge,required TResult Function( String id,  String agentId,  NudgeStatus status,  NudgeBrief brief,  String briefDigest,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? runKey,  String? threadId,  String? triggerRegisterId,  String? reasonSummary,  DateTime? staleAt,  DateTime? activatedAt,  DateTime? dismissedAt,  DateTime? retiredAt,  DateTime? expiredAt,  DateTime? supersededAt,  DateTime? snoozedUntil,  NudgeBannerSnoozeDuration? lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory,  DateTime? dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory,  int activationCount,  List<NudgeRating> ratings, @JsonKey(name: 'totalVisibleMsByHost')  GCounter totalVisibleMs, @JsonKey(name: 'impressionCountByHost')  GCounter impressionCount,  DateTime? firstShownAt,  DateTime? lastShownAt,  Map<String, String> provenance,  DateTime? deletedAt)  relationshipNudge,required TResult Function( String id,  String agentId,  String relationshipId,  RelationshipCadenceStatus status,  int cadenceDays,  DateTime referenceAt,  DateTime dueAt,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? lastCheckInAt,  DateTime? deletedAt)  relationshipHealth,required TResult Function( String id,  String agentId,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)  unknown,}) {final _that = this;
switch (_that) {
case AgentQueryChatEventEntity():
return queryChatEvent(_that.id,_that.agentId,_that.chatId,_that.data,_that.createdAt,_that.vectorClock,_that.deletedAt);case AgentIdentityEntity():
return agent(_that.id,_that.agentId,_that.kind,_that.displayName,_that.lifecycle,_that.mode,_that.allowedCategoryIds,_that.currentStateId,_that.config,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt,_that.destroyedAt,_that.lifecycleUpdatedAt,_that.userStoppedAt,_that.userStopLifecycle,_that.userResumedAt);case AgentStateEntity():
return agentState(_that.id,_that.agentId,_that.slots,_that.updatedAt,_that.vectorClock,_that.revision,_that.lastWakeAt,_that.nextWakeAt,_that.sleepUntil,_that.scheduledWakeAt,_that.recentHeadMessageId,_that.latestSummaryMessageId,_that.consecutiveFailureCount,_that.wakeCounter,_that.processedCounterByHost,_that.toolCounterByKey,_that.dailyWakes,_that.reportStaleAt,_that.reportFreshAt,_that.lastWakeFailedAt,_that.awaitingContent,_that.deletedAt);case AgentMessageEntity():
return agentMessage(_that.id,_that.agentId,_that.threadId,_that.kind,_that.createdAt,_that.vectorClock,_that.metadata,_that.prevMessageId,_that.contentEntryId,_that.triggerSourceId,_that.summaryStartMessageId,_that.summaryEndMessageId,_that.summaryDepth,_that.tokensApprox,_that.deletedAt);case AgentMessagePayloadEntity():
return agentMessagePayload(_that.id,_that.agentId,_that.createdAt,_that.vectorClock,_that.content,_that.contentType,_that.deletedAt);case AgentReportEntity():
return agentReport(_that.id,_that.agentId,_that.scope,_that.createdAt,_that.vectorClock,_that.content,_that.tldr,_that.oneLiner,_that.episode,_that.sections,_that.confidence,_that.provenance,_that.deletedAt,_that.threadId);case AgentReportHeadEntity():
return agentReportHead(_that.id,_that.agentId,_that.scope,_that.reportId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ScheduledWakeEntity():
return scheduledWake(_that.id,_that.agentId,_that.scheduledAt,_that.status,_that.reason,_that.updatedAt,_that.vectorClock,_that.triggerTokens,_that.workspaceKey,_that.consumedAt,_that.leaseHostId,_that.leaseUntil,_that.deletedAt);case CaptureEntity():
return capture(_that.id,_that.agentId,_that.transcript,_that.capturedAt,_that.createdAt,_that.vectorClock,_that.dayId,_that.audioRef,_that.parseCompletedAt,_that.deletedAt);case PlannerKnowledgeEntity():
return plannerKnowledge(_that.id,_that.agentId,_that.key,_that.hook,_that.statementText,_that.source,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.value,_that.scope,_that.tags,_that.supersedesId,_that.confirmedAt,_that.retractedAt,_that.reviewAfter,_that.deletedAt);case ParsedItemEntity():
return parsedItem(_that.id,_that.agentId,_that.captureId,_that.kind,_that.title,_that.categoryId,_that.confidence,_that.confidenceScore,_that.createdAt,_that.vectorClock,_that.lowConfidence,_that.spokenPhrase,_that.matchedTaskId,_that.estimateMinutes,_that.timeAnchor,_that.proposedUpdate,_that.deletedAt);case DayPlanEntity():
return dayPlan(_that.id,_that.agentId,_that.dayId,_that.planDate,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.captureId,_that.runKey,_that.energyBands,_that.capacityMinutes,_that.scheduledMinutes,_that.deletedAt);case DaySummaryEntity():
return daySummary(_that.id,_that.agentId,_that.dayId,_that.text,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case EveningPlanEntity():
return eveningPlan(_that.id,_that.agentId,_that.dayId,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayTaskNotesEntity():
return dayTaskNotes(_that.id,_that.agentId,_that.dayId,_that.lines,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayBriefingEntity():
return dayBriefing(_that.id,_that.agentId,_that.dayId,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayDirectiveEntity():
return dayDirective(_that.id,_that.agentId,_that.dayId,_that.planDate,_that.directiveRevisionId,_that.issuedAt,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.commitments,_that.capacityBudget,_that.carryOver,_that.constraints,_that.attentionNotes,_that.deletedAt);case DayStatusEventEntity():
return dayStatusEvent(_that.id,_that.agentId,_that.dayId,_that.status,_that.raisedAt,_that.createdAt,_that.vectorClock,_that.reasons,_that.note,_that.deletedAt);case WeekRollupEntity():
return weekRollup(_that.id,_that.agentId,_that.weekStart,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.plannedMinutesByCategory,_that.recordedMinutesByCategory,_that.daysWithPlans,_that.bucketingRule,_that.deletedAt);case AttentionRequestEntity():
return attentionRequest(_that.id,_that.agentId,_that.kind,_that.title,_that.categoryId,_that.requestedMinutes,_that.impact,_that.urgency,_that.energyFit,_that.evidenceRefs,_that.createdAt,_that.vectorClock,_that.scopeKind,_that.status,_that.rangeStart,_that.rangeEnd,_that.earliestStart,_that.latestEnd,_that.deadline,_that.nextReviewAt,_that.targetId,_that.targetKind,_that.cadence,_that.rationale,_that.deletedAt);case AttentionClaimDispositionEntity():
return attentionClaimDisposition(_that.id,_that.agentId,_that.requestId,_that.status,_that.createdAt,_that.vectorClock,_that.awardId,_that.planId,_that.changeSetId,_that.reason,_that.nextReviewAt,_that.deletedAt);case AttentionAwardEntity():
return attentionAward(_that.id,_that.agentId,_that.requestId,_that.dayId,_that.planId,_that.blockId,_that.categoryId,_that.title,_that.startTime,_that.endTime,_that.rank,_that.utilityScore,_that.createdAt,_that.vectorClock,_that.status,_that.taskId,_that.rationale,_that.deletedAt);case StandingAgreementEntity():
return standingAgreement(_that.id,_that.agentId,_that.title,_that.scope,_that.cadence,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.status,_that.enforcement,_that.approvalMode,_that.categoryId,_that.targetId,_that.targetKind,_that.customScope,_that.customCadence,_that.minCount,_that.maxCount,_that.minMinutes,_that.maxMinutes,_that.preferredSessionMinutes,_that.canPreempt,_that.priority,_that.preemptibleCategoryIds,_that.protectedCategoryIds,_that.evidenceRefs,_that.activeFrom,_that.activeUntil,_that.rationale,_that.deletedAt);case AgentTemplateEntity():
return agentTemplate(_that.id,_that.agentId,_that.displayName,_that.kind,_that.modelId,_that.categoryIds,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.profileId,_that.deletedAt);case AgentTemplateVersionEntity():
return agentTemplateVersion(_that.id,_that.agentId,_that.version,_that.status,_that.directives,_that.authoredBy,_that.createdAt,_that.vectorClock,_that.generalDirective,_that.reportDirective,_that.modelId,_that.profileId,_that.deletedAt);case AgentTemplateHeadEntity():
return agentTemplateHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case EvolutionSessionEntity():
return evolutionSession(_that.id,_that.agentId,_that.templateId,_that.sessionNumber,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.proposedVersionId,_that.proposedSoulVersionId,_that.feedbackSummary,_that.userRating,_that.completedAt,_that.deletedAt);case EvolutionSessionRecapEntity():
return evolutionSessionRecap(_that.id,_that.agentId,_that.sessionId,_that.createdAt,_that.vectorClock,_that.tldr,_that.recapMarkdown,_that.categoryRatings,_that.transcript,_that.approvedChangeSummary,_that.deletedAt);case EvolutionNoteEntity():
return evolutionNote(_that.id,_that.agentId,_that.sessionId,_that.kind,_that.createdAt,_that.vectorClock,_that.content,_that.deletedAt);case ChangeSetEntity():
return changeSet(_that.id,_that.agentId,_that.taskId,_that.threadId,_that.runKey,_that.status,_that.items,_that.createdAt,_that.vectorClock,_that.resolvedAt,_that.deletedAt);case ChangeDecisionEntity():
return changeDecision(_that.id,_that.agentId,_that.changeSetId,_that.itemIndex,_that.toolName,_that.verdict,_that.createdAt,_that.vectorClock,_that.actor,_that.taskId,_that.rejectionReason,_that.retractionReason,_that.humanSummary,_that.args,_that.deletedAt);case ProjectRecommendationRunEntity():
return projectRecommendationRun(_that.id,_that.agentId,_that.projectId,_that.recommendationIds,_that.createdAt,_that.vectorClock,_that.deletedAt);case ProjectRecommendationEntity():
return projectRecommendation(_that.id,_that.agentId,_that.projectId,_that.title,_that.position,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.sourceRunId,_that.sourceChangeSetId,_that.sourceDecisionId,_that.rationale,_that.priority,_that.createdTaskId,_that.resolvedAt,_that.dismissedAt,_that.supersededAt,_that.deletedAt);case WakeTokenUsageEntity():
return wakeTokenUsage(_that.id,_that.agentId,_that.runKey,_that.threadId,_that.modelId,_that.createdAt,_that.vectorClock,_that.templateId,_that.templateVersionId,_that.soulDocumentId,_that.soulDocumentVersionId,_that.inputTokens,_that.outputTokens,_that.thoughtsTokens,_that.cachedInputTokens,_that.deletedAt);case SoulDocumentEntity():
return soulDocument(_that.id,_that.agentId,_that.displayName,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case SoulDocumentVersionEntity():
return soulDocumentVersion(_that.id,_that.agentId,_that.version,_that.status,_that.authoredBy,_that.createdAt,_that.vectorClock,_that.voiceDirective,_that.toneBounds,_that.coachingStyle,_that.antiSycophancyPolicy,_that.sourceSessionId,_that.diffFromVersionId,_that.deletedAt);case SoulDocumentHeadEntity():
return soulDocumentHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalSpecVersionEntity():
return goalSpecVersion(_that.id,_that.agentId,_that.version,_that.status,_that.authoredBy,_that.title,_that.statement,_that.criteria,_that.createdAt,_that.vectorClock,_that.sourceSessionId,_that.diffFromVersionId,_that.startDate,_that.targetDate,_that.rationale,_that.checkInsAreSubstance,_that.deletedAt);case GoalSpecHeadEntity():
return goalSpecHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalProgressEntity():
return goalProgress(_that.id,_that.agentId,_that.periodKey,_that.trackStatus,_that.attainment,_that.dataCoverage,_that.satisfied,_that.specVersionId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.criterionResults,_that.paceFeasible,_that.shortTermAttainment,_that.deficit,_that.buffer,_that.deletedAt);case GoalNudgeEntity():
return goalNudge(_that.id,_that.agentId,_that.status,_that.brief,_that.briefDigest,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.runKey,_that.threadId,_that.triggerProgressId,_that.reasonSummary,_that.staleAt,_that.activatedAt,_that.dismissedAt,_that.retiredAt,_that.expiredAt,_that.supersededAt,_that.snoozedUntil,_that.lastSnoozeDuration,_that.snoozeHistory,_that.dismissedForDayAt,_that.dismissalHistory,_that.activationCount,_that.ratings,_that.totalVisibleMs,_that.impressionCount,_that.firstShownAt,_that.lastShownAt,_that.provenance,_that.deletedAt);case RelationshipNudgeEntity():
return relationshipNudge(_that.id,_that.agentId,_that.status,_that.brief,_that.briefDigest,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.runKey,_that.threadId,_that.triggerRegisterId,_that.reasonSummary,_that.staleAt,_that.activatedAt,_that.dismissedAt,_that.retiredAt,_that.expiredAt,_that.supersededAt,_that.snoozedUntil,_that.lastSnoozeDuration,_that.snoozeHistory,_that.dismissedForDayAt,_that.dismissalHistory,_that.activationCount,_that.ratings,_that.totalVisibleMs,_that.impressionCount,_that.firstShownAt,_that.lastShownAt,_that.provenance,_that.deletedAt);case RelationshipHealthEntity():
return relationshipHealth(_that.id,_that.agentId,_that.relationshipId,_that.status,_that.cadenceDays,_that.referenceAt,_that.dueAt,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.lastCheckInAt,_that.deletedAt);case AgentUnknownEntity():
return unknown(_that.id,_that.agentId,_that.createdAt,_that.vectorClock,_that.deletedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String agentId,  String chatId,  QueryChatEventData data,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  queryChatEvent,TResult? Function( String id,  String agentId,  String kind,  String displayName,  AgentLifecycle lifecycle,  AgentInteractionMode mode,  Set<String> allowedCategoryIds,  String currentStateId,  AgentConfig config,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt,  DateTime? destroyedAt,  DateTime? lifecycleUpdatedAt,  DateTime? userStoppedAt,  AgentLifecycle? userStopLifecycle,  DateTime? userResumedAt)?  agent,TResult? Function( String id,  String agentId,  AgentSlots slots,  DateTime updatedAt,  VectorClock? vectorClock,  int revision,  DateTime? lastWakeAt,  DateTime? nextWakeAt,  DateTime? sleepUntil,  DateTime? scheduledWakeAt,  String? recentHeadMessageId,  String? latestSummaryMessageId,  int consecutiveFailureCount, @JsonKey(name: 'wakeCounterByHost')  GCounter wakeCounter,  Map<String, int> processedCounterByHost,  Map<String, int> toolCounterByKey, @JsonKey(name: 'dailyWakesByDayHost')  GCounter dailyWakes,  DateTime? reportStaleAt,  DateTime? reportFreshAt,  DateTime? lastWakeFailedAt,  bool awaitingContent,  DateTime? deletedAt)?  agentState,TResult? Function( String id,  String agentId,  String threadId,  AgentMessageKind kind,  DateTime createdAt,  VectorClock? vectorClock,  AgentMessageMetadata metadata,  String? prevMessageId,  String? contentEntryId,  String? triggerSourceId,  String? summaryStartMessageId,  String? summaryEndMessageId,  int summaryDepth,  int tokensApprox,  DateTime? deletedAt)?  agentMessage,TResult? Function( String id,  String agentId,  DateTime createdAt,  VectorClock? vectorClock,  Map<String, Object?> content,  String contentType,  DateTime? deletedAt)?  agentMessagePayload,TResult? Function( String id,  String agentId,  String scope,  DateTime createdAt,  VectorClock? vectorClock,  String content,  String? tldr,  String? oneLiner,  String? episode,  List<AgentReportSection> sections,  double? confidence,  Map<String, Object?> provenance,  DateTime? deletedAt,  String? threadId)?  agentReport,TResult? Function( String id,  String agentId,  String scope,  String reportId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentReportHead,TResult? Function( String id,  String agentId,  DateTime scheduledAt,  ScheduledWakeStatus status,  String reason,  DateTime updatedAt,  VectorClock? vectorClock,  List<String> triggerTokens,  String? workspaceKey,  DateTime? consumedAt,  String? leaseHostId,  DateTime? leaseUntil,  DateTime? deletedAt)?  scheduledWake,TResult? Function( String id,  String agentId,  String transcript,  DateTime capturedAt,  DateTime createdAt,  VectorClock? vectorClock,  String dayId,  String? audioRef,  DateTime? parseCompletedAt,  DateTime? deletedAt)?  capture,TResult? Function( String id,  String agentId,  String key,  String hook,  String statementText,  KnowledgeSource source,  KnowledgeStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String value,  String scope,  List<String> tags,  String? supersedesId,  DateTime? confirmedAt,  DateTime? retractedAt,  DateTime? reviewAfter,  DateTime? deletedAt)?  plannerKnowledge,TResult? Function( String id,  String agentId,  String captureId,  ParsedItemKind kind,  String title,  String categoryId,  ParsedItemConfidence confidence,  double confidenceScore,  DateTime createdAt,  VectorClock? vectorClock,  bool lowConfidence,  String? spokenPhrase,  String? matchedTaskId,  int? estimateMinutes,  String? timeAnchor,  String? proposedUpdate,  DateTime? deletedAt)?  parsedItem,TResult? Function( String id,  String agentId,  String dayId,  DateTime planDate,  DayPlanData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? captureId,  String? runKey,  List<DayAgentEnergyBand> energyBands,  int capacityMinutes,  int scheduledMinutes,  DateTime? deletedAt)?  dayPlan,TResult? Function( String id,  String agentId,  String dayId,  String text,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  daySummary,TResult? Function( String id,  String agentId,  String dayId,  EveningPlanData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  eveningPlan,TResult? Function( String id,  String agentId,  String dayId,  Map<String, String> lines,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  dayTaskNotes,TResult? Function( String id,  String agentId,  String dayId,  DayBriefingData data,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  dayBriefing,TResult? Function( String id,  String agentId,  String dayId,  DateTime planDate,  String directiveRevisionId,  DateTime issuedAt,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  List<DayDirectiveCommitment> commitments,  DayCapacityBudget? capacityBudget,  List<DayCarryOverItem> carryOver,  List<String> constraints,  List<String> attentionNotes,  DateTime? deletedAt)?  dayDirective,TResult? Function( String id,  String agentId,  String dayId,  DayStatusKind status,  DateTime raisedAt,  DateTime createdAt,  VectorClock? vectorClock,  List<DayStatusReason> reasons,  String note,  DateTime? deletedAt)?  dayStatusEvent,TResult? Function( String id,  String agentId,  DateTime weekStart,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  Map<String, int> plannedMinutesByCategory,  Map<String, int> recordedMinutesByCategory,  int daysWithPlans,  String? bucketingRule,  DateTime? deletedAt)?  weekRollup,TResult? Function( String id,  String agentId,  AttentionRequestKind kind,  String title,  String categoryId,  int requestedMinutes,  int impact,  int urgency,  AttentionEnergyFit energyFit,  List<AttentionEvidenceRef> evidenceRefs,  DateTime createdAt,  VectorClock? vectorClock,  AttentionClaimScopeKind scopeKind,  AttentionRequestStatus status,  DateTime? rangeStart,  DateTime? rangeEnd,  DateTime? earliestStart,  DateTime? latestEnd,  DateTime? deadline,  DateTime? nextReviewAt,  String? targetId,  String? targetKind,  String? cadence,  String? rationale,  DateTime? deletedAt)?  attentionRequest,TResult? Function( String id,  String agentId,  String requestId,  AttentionClaimStatus status,  DateTime createdAt,  VectorClock? vectorClock,  String? awardId,  String? planId,  String? changeSetId,  String? reason,  DateTime? nextReviewAt,  DateTime? deletedAt)?  attentionClaimDisposition,TResult? Function( String id,  String agentId,  String requestId,  String dayId,  String planId,  String blockId,  String categoryId,  String title,  DateTime startTime,  DateTime endTime,  int rank,  int utilityScore,  DateTime createdAt,  VectorClock? vectorClock,  AttentionAwardStatus status,  String? taskId,  String? rationale,  DateTime? deletedAt)?  attentionAward,TResult? Function( String id,  String agentId,  String title,  StandingAgreementScope scope,  StandingAgreementCadence cadence,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  StandingAgreementStatus status,  StandingAgreementEnforcement enforcement,  StandingAgreementApprovalMode approvalMode,  String? categoryId,  String? targetId,  String? targetKind,  String? customScope,  String? customCadence,  int? minCount,  int? maxCount,  int? minMinutes,  int? maxMinutes,  int? preferredSessionMinutes,  bool canPreempt,  int priority,  List<String> preemptibleCategoryIds,  List<String> protectedCategoryIds,  List<AttentionEvidenceRef> evidenceRefs,  DateTime? activeFrom,  DateTime? activeUntil,  String? rationale,  DateTime? deletedAt)?  standingAgreement,TResult? Function( String id,  String agentId,  String displayName,  AgentTemplateKind kind,  String modelId,  Set<String> categoryIds,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? profileId,  DateTime? deletedAt)?  agentTemplate,TResult? Function( String id,  String agentId,  int version,  AgentTemplateVersionStatus status,  String directives,  String authoredBy,  DateTime createdAt,  VectorClock? vectorClock,  String generalDirective,  String reportDirective,  String? modelId,  String? profileId,  DateTime? deletedAt)?  agentTemplateVersion,TResult? Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentTemplateHead,TResult? Function( String id,  String agentId,  String templateId,  int sessionNumber,  EvolutionSessionStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? proposedVersionId,  String? proposedSoulVersionId,  String? feedbackSummary,  double? userRating,  DateTime? completedAt,  DateTime? deletedAt)?  evolutionSession,TResult? Function( String id,  String agentId,  String sessionId,  DateTime createdAt,  VectorClock? vectorClock,  String tldr,  String recapMarkdown,  Map<String, int> categoryRatings,  List<Map<String, String>> transcript,  String? approvedChangeSummary,  DateTime? deletedAt)?  evolutionSessionRecap,TResult? Function( String id,  String agentId,  String sessionId,  EvolutionNoteKind kind,  DateTime createdAt,  VectorClock? vectorClock,  String content,  DateTime? deletedAt)?  evolutionNote,TResult? Function( String id,  String agentId,  String taskId,  String threadId,  String runKey,  ChangeSetStatus status,  List<ChangeItem> items,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? resolvedAt,  DateTime? deletedAt)?  changeSet,TResult? Function( String id,  String agentId,  String changeSetId,  int itemIndex,  String toolName,  ChangeDecisionVerdict verdict,  DateTime createdAt,  VectorClock? vectorClock,  DecisionActor actor,  String? taskId,  String? rejectionReason,  String? retractionReason,  String? humanSummary,  Map<String, dynamic>? args,  DateTime? deletedAt)?  changeDecision,TResult? Function( String id,  String agentId,  String projectId,  List<String> recommendationIds,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  projectRecommendationRun,TResult? Function( String id,  String agentId,  String projectId,  String title,  int position,  ProjectRecommendationStatus status,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? sourceRunId,  String? sourceChangeSetId,  String? sourceDecisionId,  String? rationale,  String? priority,  String? createdTaskId,  DateTime? resolvedAt,  DateTime? dismissedAt,  DateTime? supersededAt,  DateTime? deletedAt)?  projectRecommendation,TResult? Function( String id,  String agentId,  String runKey,  String threadId,  String modelId,  DateTime createdAt,  VectorClock? vectorClock,  String? templateId,  String? templateVersionId,  String? soulDocumentId,  String? soulDocumentVersionId,  int? inputTokens,  int? outputTokens,  int? thoughtsTokens,  int? cachedInputTokens,  DateTime? deletedAt)?  wakeTokenUsage,TResult? Function( String id,  String agentId,  String displayName,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  soulDocument,TResult? Function( String id,  String agentId,  int version,  SoulDocumentVersionStatus status,  String authoredBy,  DateTime createdAt,  VectorClock? vectorClock,  String voiceDirective,  String toneBounds,  String coachingStyle,  String antiSycophancyPolicy,  String? sourceSessionId,  String? diffFromVersionId,  DateTime? deletedAt)?  soulDocumentVersion,TResult? Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  soulDocumentHead,TResult? Function( String id,  String agentId,  int version,  GoalSpecVersionStatus status,  String authoredBy,  String title,  String statement,  GoalCriterion criteria,  DateTime createdAt,  VectorClock? vectorClock,  String? sourceSessionId,  String? diffFromVersionId,  DateTime? startDate,  DateTime? targetDate,  String? rationale,  bool? checkInsAreSubstance,  DateTime? deletedAt)?  goalSpecVersion,TResult? Function( String id,  String agentId,  String versionId,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  goalSpecHead,TResult? Function( String id,  String agentId,  String periodKey,  GoalTrackStatus trackStatus,  double attainment,  double dataCoverage,  bool satisfied,  String specVersionId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  List<GoalCriterionProgress> criterionResults,  bool? paceFeasible,  double? shortTermAttainment,  int? deficit,  int? buffer,  DateTime? deletedAt)?  goalProgress,TResult? Function( String id,  String agentId,  NudgeStatus status,  NudgeBrief brief,  String briefDigest,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? runKey,  String? threadId,  String? triggerProgressId,  String? reasonSummary,  DateTime? staleAt,  DateTime? activatedAt,  DateTime? dismissedAt,  DateTime? retiredAt,  DateTime? expiredAt,  DateTime? supersededAt,  DateTime? snoozedUntil,  NudgeBannerSnoozeDuration? lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory,  DateTime? dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory,  int activationCount,  List<NudgeRating> ratings, @JsonKey(name: 'totalVisibleMsByHost')  GCounter totalVisibleMs, @JsonKey(name: 'impressionCountByHost')  GCounter impressionCount,  DateTime? firstShownAt,  DateTime? lastShownAt,  Map<String, String> provenance,  DateTime? deletedAt)?  goalNudge,TResult? Function( String id,  String agentId,  NudgeStatus status,  NudgeBrief brief,  String briefDigest,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? runKey,  String? threadId,  String? triggerRegisterId,  String? reasonSummary,  DateTime? staleAt,  DateTime? activatedAt,  DateTime? dismissedAt,  DateTime? retiredAt,  DateTime? expiredAt,  DateTime? supersededAt,  DateTime? snoozedUntil,  NudgeBannerSnoozeDuration? lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory,  DateTime? dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory,  int activationCount,  List<NudgeRating> ratings, @JsonKey(name: 'totalVisibleMsByHost')  GCounter totalVisibleMs, @JsonKey(name: 'impressionCountByHost')  GCounter impressionCount,  DateTime? firstShownAt,  DateTime? lastShownAt,  Map<String, String> provenance,  DateTime? deletedAt)?  relationshipNudge,TResult? Function( String id,  String agentId,  String relationshipId,  RelationshipCadenceStatus status,  int cadenceDays,  DateTime referenceAt,  DateTime dueAt,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? lastCheckInAt,  DateTime? deletedAt)?  relationshipHealth,TResult? Function( String id,  String agentId,  DateTime createdAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  unknown,}) {final _that = this;
switch (_that) {
case AgentQueryChatEventEntity() when queryChatEvent != null:
return queryChatEvent(_that.id,_that.agentId,_that.chatId,_that.data,_that.createdAt,_that.vectorClock,_that.deletedAt);case AgentIdentityEntity() when agent != null:
return agent(_that.id,_that.agentId,_that.kind,_that.displayName,_that.lifecycle,_that.mode,_that.allowedCategoryIds,_that.currentStateId,_that.config,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt,_that.destroyedAt,_that.lifecycleUpdatedAt,_that.userStoppedAt,_that.userStopLifecycle,_that.userResumedAt);case AgentStateEntity() when agentState != null:
return agentState(_that.id,_that.agentId,_that.slots,_that.updatedAt,_that.vectorClock,_that.revision,_that.lastWakeAt,_that.nextWakeAt,_that.sleepUntil,_that.scheduledWakeAt,_that.recentHeadMessageId,_that.latestSummaryMessageId,_that.consecutiveFailureCount,_that.wakeCounter,_that.processedCounterByHost,_that.toolCounterByKey,_that.dailyWakes,_that.reportStaleAt,_that.reportFreshAt,_that.lastWakeFailedAt,_that.awaitingContent,_that.deletedAt);case AgentMessageEntity() when agentMessage != null:
return agentMessage(_that.id,_that.agentId,_that.threadId,_that.kind,_that.createdAt,_that.vectorClock,_that.metadata,_that.prevMessageId,_that.contentEntryId,_that.triggerSourceId,_that.summaryStartMessageId,_that.summaryEndMessageId,_that.summaryDepth,_that.tokensApprox,_that.deletedAt);case AgentMessagePayloadEntity() when agentMessagePayload != null:
return agentMessagePayload(_that.id,_that.agentId,_that.createdAt,_that.vectorClock,_that.content,_that.contentType,_that.deletedAt);case AgentReportEntity() when agentReport != null:
return agentReport(_that.id,_that.agentId,_that.scope,_that.createdAt,_that.vectorClock,_that.content,_that.tldr,_that.oneLiner,_that.episode,_that.sections,_that.confidence,_that.provenance,_that.deletedAt,_that.threadId);case AgentReportHeadEntity() when agentReportHead != null:
return agentReportHead(_that.id,_that.agentId,_that.scope,_that.reportId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ScheduledWakeEntity() when scheduledWake != null:
return scheduledWake(_that.id,_that.agentId,_that.scheduledAt,_that.status,_that.reason,_that.updatedAt,_that.vectorClock,_that.triggerTokens,_that.workspaceKey,_that.consumedAt,_that.leaseHostId,_that.leaseUntil,_that.deletedAt);case CaptureEntity() when capture != null:
return capture(_that.id,_that.agentId,_that.transcript,_that.capturedAt,_that.createdAt,_that.vectorClock,_that.dayId,_that.audioRef,_that.parseCompletedAt,_that.deletedAt);case PlannerKnowledgeEntity() when plannerKnowledge != null:
return plannerKnowledge(_that.id,_that.agentId,_that.key,_that.hook,_that.statementText,_that.source,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.value,_that.scope,_that.tags,_that.supersedesId,_that.confirmedAt,_that.retractedAt,_that.reviewAfter,_that.deletedAt);case ParsedItemEntity() when parsedItem != null:
return parsedItem(_that.id,_that.agentId,_that.captureId,_that.kind,_that.title,_that.categoryId,_that.confidence,_that.confidenceScore,_that.createdAt,_that.vectorClock,_that.lowConfidence,_that.spokenPhrase,_that.matchedTaskId,_that.estimateMinutes,_that.timeAnchor,_that.proposedUpdate,_that.deletedAt);case DayPlanEntity() when dayPlan != null:
return dayPlan(_that.id,_that.agentId,_that.dayId,_that.planDate,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.captureId,_that.runKey,_that.energyBands,_that.capacityMinutes,_that.scheduledMinutes,_that.deletedAt);case DaySummaryEntity() when daySummary != null:
return daySummary(_that.id,_that.agentId,_that.dayId,_that.text,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case EveningPlanEntity() when eveningPlan != null:
return eveningPlan(_that.id,_that.agentId,_that.dayId,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayTaskNotesEntity() when dayTaskNotes != null:
return dayTaskNotes(_that.id,_that.agentId,_that.dayId,_that.lines,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayBriefingEntity() when dayBriefing != null:
return dayBriefing(_that.id,_that.agentId,_that.dayId,_that.data,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case DayDirectiveEntity() when dayDirective != null:
return dayDirective(_that.id,_that.agentId,_that.dayId,_that.planDate,_that.directiveRevisionId,_that.issuedAt,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.commitments,_that.capacityBudget,_that.carryOver,_that.constraints,_that.attentionNotes,_that.deletedAt);case DayStatusEventEntity() when dayStatusEvent != null:
return dayStatusEvent(_that.id,_that.agentId,_that.dayId,_that.status,_that.raisedAt,_that.createdAt,_that.vectorClock,_that.reasons,_that.note,_that.deletedAt);case WeekRollupEntity() when weekRollup != null:
return weekRollup(_that.id,_that.agentId,_that.weekStart,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.plannedMinutesByCategory,_that.recordedMinutesByCategory,_that.daysWithPlans,_that.bucketingRule,_that.deletedAt);case AttentionRequestEntity() when attentionRequest != null:
return attentionRequest(_that.id,_that.agentId,_that.kind,_that.title,_that.categoryId,_that.requestedMinutes,_that.impact,_that.urgency,_that.energyFit,_that.evidenceRefs,_that.createdAt,_that.vectorClock,_that.scopeKind,_that.status,_that.rangeStart,_that.rangeEnd,_that.earliestStart,_that.latestEnd,_that.deadline,_that.nextReviewAt,_that.targetId,_that.targetKind,_that.cadence,_that.rationale,_that.deletedAt);case AttentionClaimDispositionEntity() when attentionClaimDisposition != null:
return attentionClaimDisposition(_that.id,_that.agentId,_that.requestId,_that.status,_that.createdAt,_that.vectorClock,_that.awardId,_that.planId,_that.changeSetId,_that.reason,_that.nextReviewAt,_that.deletedAt);case AttentionAwardEntity() when attentionAward != null:
return attentionAward(_that.id,_that.agentId,_that.requestId,_that.dayId,_that.planId,_that.blockId,_that.categoryId,_that.title,_that.startTime,_that.endTime,_that.rank,_that.utilityScore,_that.createdAt,_that.vectorClock,_that.status,_that.taskId,_that.rationale,_that.deletedAt);case StandingAgreementEntity() when standingAgreement != null:
return standingAgreement(_that.id,_that.agentId,_that.title,_that.scope,_that.cadence,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.status,_that.enforcement,_that.approvalMode,_that.categoryId,_that.targetId,_that.targetKind,_that.customScope,_that.customCadence,_that.minCount,_that.maxCount,_that.minMinutes,_that.maxMinutes,_that.preferredSessionMinutes,_that.canPreempt,_that.priority,_that.preemptibleCategoryIds,_that.protectedCategoryIds,_that.evidenceRefs,_that.activeFrom,_that.activeUntil,_that.rationale,_that.deletedAt);case AgentTemplateEntity() when agentTemplate != null:
return agentTemplate(_that.id,_that.agentId,_that.displayName,_that.kind,_that.modelId,_that.categoryIds,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.profileId,_that.deletedAt);case AgentTemplateVersionEntity() when agentTemplateVersion != null:
return agentTemplateVersion(_that.id,_that.agentId,_that.version,_that.status,_that.directives,_that.authoredBy,_that.createdAt,_that.vectorClock,_that.generalDirective,_that.reportDirective,_that.modelId,_that.profileId,_that.deletedAt);case AgentTemplateHeadEntity() when agentTemplateHead != null:
return agentTemplateHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case EvolutionSessionEntity() when evolutionSession != null:
return evolutionSession(_that.id,_that.agentId,_that.templateId,_that.sessionNumber,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.proposedVersionId,_that.proposedSoulVersionId,_that.feedbackSummary,_that.userRating,_that.completedAt,_that.deletedAt);case EvolutionSessionRecapEntity() when evolutionSessionRecap != null:
return evolutionSessionRecap(_that.id,_that.agentId,_that.sessionId,_that.createdAt,_that.vectorClock,_that.tldr,_that.recapMarkdown,_that.categoryRatings,_that.transcript,_that.approvedChangeSummary,_that.deletedAt);case EvolutionNoteEntity() when evolutionNote != null:
return evolutionNote(_that.id,_that.agentId,_that.sessionId,_that.kind,_that.createdAt,_that.vectorClock,_that.content,_that.deletedAt);case ChangeSetEntity() when changeSet != null:
return changeSet(_that.id,_that.agentId,_that.taskId,_that.threadId,_that.runKey,_that.status,_that.items,_that.createdAt,_that.vectorClock,_that.resolvedAt,_that.deletedAt);case ChangeDecisionEntity() when changeDecision != null:
return changeDecision(_that.id,_that.agentId,_that.changeSetId,_that.itemIndex,_that.toolName,_that.verdict,_that.createdAt,_that.vectorClock,_that.actor,_that.taskId,_that.rejectionReason,_that.retractionReason,_that.humanSummary,_that.args,_that.deletedAt);case ProjectRecommendationRunEntity() when projectRecommendationRun != null:
return projectRecommendationRun(_that.id,_that.agentId,_that.projectId,_that.recommendationIds,_that.createdAt,_that.vectorClock,_that.deletedAt);case ProjectRecommendationEntity() when projectRecommendation != null:
return projectRecommendation(_that.id,_that.agentId,_that.projectId,_that.title,_that.position,_that.status,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.sourceRunId,_that.sourceChangeSetId,_that.sourceDecisionId,_that.rationale,_that.priority,_that.createdTaskId,_that.resolvedAt,_that.dismissedAt,_that.supersededAt,_that.deletedAt);case WakeTokenUsageEntity() when wakeTokenUsage != null:
return wakeTokenUsage(_that.id,_that.agentId,_that.runKey,_that.threadId,_that.modelId,_that.createdAt,_that.vectorClock,_that.templateId,_that.templateVersionId,_that.soulDocumentId,_that.soulDocumentVersionId,_that.inputTokens,_that.outputTokens,_that.thoughtsTokens,_that.cachedInputTokens,_that.deletedAt);case SoulDocumentEntity() when soulDocument != null:
return soulDocument(_that.id,_that.agentId,_that.displayName,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case SoulDocumentVersionEntity() when soulDocumentVersion != null:
return soulDocumentVersion(_that.id,_that.agentId,_that.version,_that.status,_that.authoredBy,_that.createdAt,_that.vectorClock,_that.voiceDirective,_that.toneBounds,_that.coachingStyle,_that.antiSycophancyPolicy,_that.sourceSessionId,_that.diffFromVersionId,_that.deletedAt);case SoulDocumentHeadEntity() when soulDocumentHead != null:
return soulDocumentHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalSpecVersionEntity() when goalSpecVersion != null:
return goalSpecVersion(_that.id,_that.agentId,_that.version,_that.status,_that.authoredBy,_that.title,_that.statement,_that.criteria,_that.createdAt,_that.vectorClock,_that.sourceSessionId,_that.diffFromVersionId,_that.startDate,_that.targetDate,_that.rationale,_that.checkInsAreSubstance,_that.deletedAt);case GoalSpecHeadEntity() when goalSpecHead != null:
return goalSpecHead(_that.id,_that.agentId,_that.versionId,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalProgressEntity() when goalProgress != null:
return goalProgress(_that.id,_that.agentId,_that.periodKey,_that.trackStatus,_that.attainment,_that.dataCoverage,_that.satisfied,_that.specVersionId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.criterionResults,_that.paceFeasible,_that.shortTermAttainment,_that.deficit,_that.buffer,_that.deletedAt);case GoalNudgeEntity() when goalNudge != null:
return goalNudge(_that.id,_that.agentId,_that.status,_that.brief,_that.briefDigest,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.runKey,_that.threadId,_that.triggerProgressId,_that.reasonSummary,_that.staleAt,_that.activatedAt,_that.dismissedAt,_that.retiredAt,_that.expiredAt,_that.supersededAt,_that.snoozedUntil,_that.lastSnoozeDuration,_that.snoozeHistory,_that.dismissedForDayAt,_that.dismissalHistory,_that.activationCount,_that.ratings,_that.totalVisibleMs,_that.impressionCount,_that.firstShownAt,_that.lastShownAt,_that.provenance,_that.deletedAt);case RelationshipNudgeEntity() when relationshipNudge != null:
return relationshipNudge(_that.id,_that.agentId,_that.status,_that.brief,_that.briefDigest,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.runKey,_that.threadId,_that.triggerRegisterId,_that.reasonSummary,_that.staleAt,_that.activatedAt,_that.dismissedAt,_that.retiredAt,_that.expiredAt,_that.supersededAt,_that.snoozedUntil,_that.lastSnoozeDuration,_that.snoozeHistory,_that.dismissedForDayAt,_that.dismissalHistory,_that.activationCount,_that.ratings,_that.totalVisibleMs,_that.impressionCount,_that.firstShownAt,_that.lastShownAt,_that.provenance,_that.deletedAt);case RelationshipHealthEntity() when relationshipHealth != null:
return relationshipHealth(_that.id,_that.agentId,_that.relationshipId,_that.status,_that.cadenceDays,_that.referenceAt,_that.dueAt,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.lastCheckInAt,_that.deletedAt);case AgentUnknownEntity() when unknown != null:
return unknown(_that.id,_that.agentId,_that.createdAt,_that.vectorClock,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class AgentQueryChatEventEntity implements AgentDomainEntity {
  const AgentQueryChatEventEntity({required this.id, required this.agentId, required this.chatId, required this.data, required this.createdAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'queryChatEvent';
  factory AgentQueryChatEventEntity.fromJson(Map<String, dynamic> json) => _$AgentQueryChatEventEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String chatId;
 final  QueryChatEventData data;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentQueryChatEventEntityCopyWith<AgentQueryChatEventEntity> get copyWith => _$AgentQueryChatEventEntityCopyWithImpl<AgentQueryChatEventEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentQueryChatEventEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentQueryChatEventEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.chatId, chatId) || other.chatId == chatId)&&(identical(other.data, data) || other.data == data)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,chatId,data,createdAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.queryChatEvent(id: $id, agentId: $agentId, chatId: $chatId, data: $data, createdAt: $createdAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentQueryChatEventEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentQueryChatEventEntityCopyWith(AgentQueryChatEventEntity value, $Res Function(AgentQueryChatEventEntity) _then) = _$AgentQueryChatEventEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String chatId, QueryChatEventData data, DateTime createdAt, VectorClock? vectorClock, DateTime? deletedAt
});


$QueryChatEventDataCopyWith<$Res> get data;

}
/// @nodoc
class _$AgentQueryChatEventEntityCopyWithImpl<$Res>
    implements $AgentQueryChatEventEntityCopyWith<$Res> {
  _$AgentQueryChatEventEntityCopyWithImpl(this._self, this._then);

  final AgentQueryChatEventEntity _self;
  final $Res Function(AgentQueryChatEventEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? chatId = null,Object? data = null,Object? createdAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentQueryChatEventEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,chatId: null == chatId ? _self.chatId : chatId // ignore: cast_nullable_to_non_nullable
as String,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as QueryChatEventData,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QueryChatEventDataCopyWith<$Res> get data {
  
  return $QueryChatEventDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class AgentIdentityEntity implements AgentDomainEntity {
  const AgentIdentityEntity({required this.id, required this.agentId, required this.kind, required this.displayName, required this.lifecycle, required this.mode, required  Set<String> allowedCategoryIds, required this.currentStateId, required this.config, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt, this.destroyedAt, this.lifecycleUpdatedAt, this.userStoppedAt, this.userStopLifecycle, this.userResumedAt,  String? $type}): _allowedCategoryIds = allowedCategoryIds,$type = $type ?? 'agent';
  factory AgentIdentityEntity.fromJson(Map<String, dynamic> json) => _$AgentIdentityEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String kind;
 final  String displayName;
 final  AgentLifecycle lifecycle;
 final  AgentInteractionMode mode;
 final  Set<String> _allowedCategoryIds;
 Set<String> get allowedCategoryIds {
  if (_allowedCategoryIds is EqualUnmodifiableSetView) return _allowedCategoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_allowedCategoryIds);
}

 final  String currentStateId;
 final  AgentConfig config;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;
 final  DateTime? destroyedAt;
/// When `lifecycle` last changed, or a user decided it (ADR 0111). A
/// rename or config edit leaves it alone. Two concurrent versions keep
/// the lifecycle of the one with the later stamp, so an edit that
/// carried a stale lifecycle can no longer overturn a destroy. A writer
/// that changes the lifecycle stamps it; the sync write path
/// (`stampAgentIdentityWrite`) covers every other write. Null on rows
/// written before it existed, which read `updatedAt`.
 final  DateTime? lifecycleUpdatedAt;
/// When the user last stopped this agent — destroy, pause or delete from
/// the agent controls — and the lifecycle that stop set. Merged by the
/// later stamp, so no device loses the user's stop to a concurrent write.
 final  DateTime? userStoppedAt;
 final  AgentLifecycle? userStopLifecycle;
/// When the user last resumed this agent. Merged by the later stamp.
 final  DateTime? userResumedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentIdentityEntityCopyWith<AgentIdentityEntity> get copyWith => _$AgentIdentityEntityCopyWithImpl<AgentIdentityEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentIdentityEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentIdentityEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.lifecycle, lifecycle) || other.lifecycle == lifecycle)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.allowedCategoryIds, _allowedCategoryIds)&&(identical(other.currentStateId, currentStateId) || other.currentStateId == currentStateId)&&(identical(other.config, config) || other.config == config)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.destroyedAt, destroyedAt) || other.destroyedAt == destroyedAt)&&(identical(other.lifecycleUpdatedAt, lifecycleUpdatedAt) || other.lifecycleUpdatedAt == lifecycleUpdatedAt)&&(identical(other.userStoppedAt, userStoppedAt) || other.userStoppedAt == userStoppedAt)&&(identical(other.userStopLifecycle, userStopLifecycle) || other.userStopLifecycle == userStopLifecycle)&&(identical(other.userResumedAt, userResumedAt) || other.userResumedAt == userResumedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,kind,displayName,lifecycle,mode,const DeepCollectionEquality().hash(_allowedCategoryIds),currentStateId,config,createdAt,updatedAt,vectorClock,deletedAt,destroyedAt,lifecycleUpdatedAt,userStoppedAt,userStopLifecycle,userResumedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.agent(id: $id, agentId: $agentId, kind: $kind, displayName: $displayName, lifecycle: $lifecycle, mode: $mode, allowedCategoryIds: $allowedCategoryIds, currentStateId: $currentStateId, config: $config, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt, destroyedAt: $destroyedAt, lifecycleUpdatedAt: $lifecycleUpdatedAt, userStoppedAt: $userStoppedAt, userStopLifecycle: $userStopLifecycle, userResumedAt: $userResumedAt)';
}


}

/// @nodoc
abstract mixin class $AgentIdentityEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentIdentityEntityCopyWith(AgentIdentityEntity value, $Res Function(AgentIdentityEntity) _then) = _$AgentIdentityEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String kind, String displayName, AgentLifecycle lifecycle, AgentInteractionMode mode, Set<String> allowedCategoryIds, String currentStateId, AgentConfig config, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt, DateTime? destroyedAt, DateTime? lifecycleUpdatedAt, DateTime? userStoppedAt, AgentLifecycle? userStopLifecycle, DateTime? userResumedAt
});


$AgentConfigCopyWith<$Res> get config;

}
/// @nodoc
class _$AgentIdentityEntityCopyWithImpl<$Res>
    implements $AgentIdentityEntityCopyWith<$Res> {
  _$AgentIdentityEntityCopyWithImpl(this._self, this._then);

  final AgentIdentityEntity _self;
  final $Res Function(AgentIdentityEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? kind = null,Object? displayName = null,Object? lifecycle = null,Object? mode = null,Object? allowedCategoryIds = null,Object? currentStateId = null,Object? config = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,Object? destroyedAt = freezed,Object? lifecycleUpdatedAt = freezed,Object? userStoppedAt = freezed,Object? userStopLifecycle = freezed,Object? userResumedAt = freezed,}) {
  return _then(AgentIdentityEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,lifecycle: null == lifecycle ? _self.lifecycle : lifecycle // ignore: cast_nullable_to_non_nullable
as AgentLifecycle,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AgentInteractionMode,allowedCategoryIds: null == allowedCategoryIds ? _self._allowedCategoryIds : allowedCategoryIds // ignore: cast_nullable_to_non_nullable
as Set<String>,currentStateId: null == currentStateId ? _self.currentStateId : currentStateId // ignore: cast_nullable_to_non_nullable
as String,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AgentConfig,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,destroyedAt: freezed == destroyedAt ? _self.destroyedAt : destroyedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lifecycleUpdatedAt: freezed == lifecycleUpdatedAt ? _self.lifecycleUpdatedAt : lifecycleUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,userStoppedAt: freezed == userStoppedAt ? _self.userStoppedAt : userStoppedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,userStopLifecycle: freezed == userStopLifecycle ? _self.userStopLifecycle : userStopLifecycle // ignore: cast_nullable_to_non_nullable
as AgentLifecycle?,userResumedAt: freezed == userResumedAt ? _self.userResumedAt : userResumedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentConfigCopyWith<$Res> get config {
  
  return $AgentConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class AgentStateEntity implements AgentDomainEntity {
  const AgentStateEntity({required this.id, required this.agentId, required this.slots, required this.updatedAt, required this.vectorClock, this.revision = 0, this.lastWakeAt, this.nextWakeAt, this.sleepUntil, this.scheduledWakeAt, this.recentHeadMessageId, this.latestSummaryMessageId, this.consecutiveFailureCount = 0, @JsonKey(name: 'wakeCounterByHost') this.wakeCounter = const GCounter.empty(),  Map<String, int> processedCounterByHost = const {},  Map<String, int> toolCounterByKey = const {}, @JsonKey(name: 'dailyWakesByDayHost') this.dailyWakes = const GCounter.empty(), this.reportStaleAt, this.reportFreshAt, this.lastWakeFailedAt, this.awaitingContent = false, this.deletedAt,  String? $type}): _processedCounterByHost = processedCounterByHost,_toolCounterByKey = toolCounterByKey,$type = $type ?? 'agentState';
  factory AgentStateEntity.fromJson(Map<String, dynamic> json) => _$AgentStateEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  AgentSlots slots;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
/// **Retired** (PR 4 B4). Was a display-only per-row counter; never read for
/// logic — concurrent resolution uses `updatedAt` + the vector clock, not
/// this. No longer incremented or shown. Kept as a defaulted (rather than
/// removed) field purely so a peer still on an older build can deserialize
/// state this build emits; drop it in a later breaking-change window.
@JsonKey() final  int revision;
 final  DateTime? lastWakeAt;
 final  DateTime? nextWakeAt;
 final  DateTime? sleepUntil;
 final  DateTime? scheduledWakeAt;
 final  String? recentHeadMessageId;
 final  String? latestSummaryMessageId;
@JsonKey() final  int consecutiveFailureCount;
@JsonKey(name: 'wakeCounterByHost') final  GCounter wakeCounter;
 final  Map<String, int> _processedCounterByHost;
@JsonKey() Map<String, int> get processedCounterByHost {
  if (_processedCounterByHost is EqualUnmodifiableMapView) return _processedCounterByHost;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_processedCounterByHost);
}

 final  Map<String, int> _toolCounterByKey;
@JsonKey() Map<String, int> get toolCounterByKey {
  if (_toolCounterByKey is EqualUnmodifiableMapView) return _toolCounterByKey;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_toolCounterByKey);
}

/// Wakes claimed per calendar day and host, keyed `<yyyy-MM-dd>|<host>`:
/// the ledger the daily wake budget is enforced against (see
/// `wake_budget.dart`). A G-counter, so concurrent claims on two devices
/// both survive the merge and neither can reset the other's count.
@JsonKey(name: 'dailyWakesByDayHost') final  GCounter dailyWakes;
/// Most recent relevant task change observed while automatic updates were
/// disabled. This is a monotonic watermark rather than a boolean so a wake
/// cannot accidentally clear a newer change that arrived during inference.
 final  DateTime? reportStaleAt;
/// Start time of the most recent successful wake that refreshed the task
/// report. A report is stale when `reportStaleAt` is not older than this
/// watermark.
 final  DateTime? reportFreshAt;
/// When the most recent failed wake ended: a watermark merged by latest
/// instant, like the report watermarks, so devices converge on it
/// whatever order their writes arrive in. With `lastWakeAt` — the last
/// completed wake — it says whether the last outcome was a failure
/// ([AgentStateWakeOutcome.lastWakeFailed]). Relationship wakes write it
/// (ADR 0115); other kinds bump `consecutiveFailureCount` only, which is
/// a last-writer-wins field and must not decide a face across devices.
 final  DateTime? lastWakeFailedAt;
/// When true, the agent was auto-created from a category default and is
/// waiting for the task to contain meaningful content before its first run.
@JsonKey() final  bool awaitingContent;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentStateEntityCopyWith<AgentStateEntity> get copyWith => _$AgentStateEntityCopyWithImpl<AgentStateEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentStateEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentStateEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.slots, slots) || other.slots == slots)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.lastWakeAt, lastWakeAt) || other.lastWakeAt == lastWakeAt)&&(identical(other.nextWakeAt, nextWakeAt) || other.nextWakeAt == nextWakeAt)&&(identical(other.sleepUntil, sleepUntil) || other.sleepUntil == sleepUntil)&&(identical(other.scheduledWakeAt, scheduledWakeAt) || other.scheduledWakeAt == scheduledWakeAt)&&(identical(other.recentHeadMessageId, recentHeadMessageId) || other.recentHeadMessageId == recentHeadMessageId)&&(identical(other.latestSummaryMessageId, latestSummaryMessageId) || other.latestSummaryMessageId == latestSummaryMessageId)&&(identical(other.consecutiveFailureCount, consecutiveFailureCount) || other.consecutiveFailureCount == consecutiveFailureCount)&&(identical(other.wakeCounter, wakeCounter) || other.wakeCounter == wakeCounter)&&const DeepCollectionEquality().equals(other.processedCounterByHost, _processedCounterByHost)&&const DeepCollectionEquality().equals(other.toolCounterByKey, _toolCounterByKey)&&(identical(other.dailyWakes, dailyWakes) || other.dailyWakes == dailyWakes)&&(identical(other.reportStaleAt, reportStaleAt) || other.reportStaleAt == reportStaleAt)&&(identical(other.reportFreshAt, reportFreshAt) || other.reportFreshAt == reportFreshAt)&&(identical(other.lastWakeFailedAt, lastWakeFailedAt) || other.lastWakeFailedAt == lastWakeFailedAt)&&(identical(other.awaitingContent, awaitingContent) || other.awaitingContent == awaitingContent)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,agentId,slots,updatedAt,vectorClock,revision,lastWakeAt,nextWakeAt,sleepUntil,scheduledWakeAt,recentHeadMessageId,latestSummaryMessageId,consecutiveFailureCount,wakeCounter,const DeepCollectionEquality().hash(_processedCounterByHost),const DeepCollectionEquality().hash(_toolCounterByKey),dailyWakes,reportStaleAt,reportFreshAt,lastWakeFailedAt,awaitingContent,deletedAt]);
}

@override
String toString() {
    return 'AgentDomainEntity.agentState(id: $id, agentId: $agentId, slots: $slots, updatedAt: $updatedAt, vectorClock: $vectorClock, revision: $revision, lastWakeAt: $lastWakeAt, nextWakeAt: $nextWakeAt, sleepUntil: $sleepUntil, scheduledWakeAt: $scheduledWakeAt, recentHeadMessageId: $recentHeadMessageId, latestSummaryMessageId: $latestSummaryMessageId, consecutiveFailureCount: $consecutiveFailureCount, wakeCounter: $wakeCounter, processedCounterByHost: $processedCounterByHost, toolCounterByKey: $toolCounterByKey, dailyWakes: $dailyWakes, reportStaleAt: $reportStaleAt, reportFreshAt: $reportFreshAt, lastWakeFailedAt: $lastWakeFailedAt, awaitingContent: $awaitingContent, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentStateEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentStateEntityCopyWith(AgentStateEntity value, $Res Function(AgentStateEntity) _then) = _$AgentStateEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, AgentSlots slots, DateTime updatedAt, VectorClock? vectorClock, int revision, DateTime? lastWakeAt, DateTime? nextWakeAt, DateTime? sleepUntil, DateTime? scheduledWakeAt, String? recentHeadMessageId, String? latestSummaryMessageId, int consecutiveFailureCount,@JsonKey(name: 'wakeCounterByHost') GCounter wakeCounter, Map<String, int> processedCounterByHost, Map<String, int> toolCounterByKey,@JsonKey(name: 'dailyWakesByDayHost') GCounter dailyWakes, DateTime? reportStaleAt, DateTime? reportFreshAt, DateTime? lastWakeFailedAt, bool awaitingContent, DateTime? deletedAt
});


$AgentSlotsCopyWith<$Res> get slots;

}
/// @nodoc
class _$AgentStateEntityCopyWithImpl<$Res>
    implements $AgentStateEntityCopyWith<$Res> {
  _$AgentStateEntityCopyWithImpl(this._self, this._then);

  final AgentStateEntity _self;
  final $Res Function(AgentStateEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? slots = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? revision = null,Object? lastWakeAt = freezed,Object? nextWakeAt = freezed,Object? sleepUntil = freezed,Object? scheduledWakeAt = freezed,Object? recentHeadMessageId = freezed,Object? latestSummaryMessageId = freezed,Object? consecutiveFailureCount = null,Object? wakeCounter = null,Object? processedCounterByHost = null,Object? toolCounterByKey = null,Object? dailyWakes = null,Object? reportStaleAt = freezed,Object? reportFreshAt = freezed,Object? lastWakeFailedAt = freezed,Object? awaitingContent = null,Object? deletedAt = freezed,}) {
  return _then(AgentStateEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,slots: null == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as AgentSlots,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,lastWakeAt: freezed == lastWakeAt ? _self.lastWakeAt : lastWakeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextWakeAt: freezed == nextWakeAt ? _self.nextWakeAt : nextWakeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sleepUntil: freezed == sleepUntil ? _self.sleepUntil : sleepUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,scheduledWakeAt: freezed == scheduledWakeAt ? _self.scheduledWakeAt : scheduledWakeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,recentHeadMessageId: freezed == recentHeadMessageId ? _self.recentHeadMessageId : recentHeadMessageId // ignore: cast_nullable_to_non_nullable
as String?,latestSummaryMessageId: freezed == latestSummaryMessageId ? _self.latestSummaryMessageId : latestSummaryMessageId // ignore: cast_nullable_to_non_nullable
as String?,consecutiveFailureCount: null == consecutiveFailureCount ? _self.consecutiveFailureCount : consecutiveFailureCount // ignore: cast_nullable_to_non_nullable
as int,wakeCounter: null == wakeCounter ? _self.wakeCounter : wakeCounter // ignore: cast_nullable_to_non_nullable
as GCounter,processedCounterByHost: null == processedCounterByHost ? _self._processedCounterByHost : processedCounterByHost // ignore: cast_nullable_to_non_nullable
as Map<String, int>,toolCounterByKey: null == toolCounterByKey ? _self._toolCounterByKey : toolCounterByKey // ignore: cast_nullable_to_non_nullable
as Map<String, int>,dailyWakes: null == dailyWakes ? _self.dailyWakes : dailyWakes // ignore: cast_nullable_to_non_nullable
as GCounter,reportStaleAt: freezed == reportStaleAt ? _self.reportStaleAt : reportStaleAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reportFreshAt: freezed == reportFreshAt ? _self.reportFreshAt : reportFreshAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastWakeFailedAt: freezed == lastWakeFailedAt ? _self.lastWakeFailedAt : lastWakeFailedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,awaitingContent: null == awaitingContent ? _self.awaitingContent : awaitingContent // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentSlotsCopyWith<$Res> get slots {
  
  return $AgentSlotsCopyWith<$Res>(_self.slots, (value) {
    return _then(_self.copyWith(slots: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class AgentMessageEntity implements AgentDomainEntity {
  const AgentMessageEntity({required this.id, required this.agentId, required this.threadId, required this.kind, required this.createdAt, required this.vectorClock, required this.metadata, this.prevMessageId, this.contentEntryId, this.triggerSourceId, this.summaryStartMessageId, this.summaryEndMessageId, this.summaryDepth = 0, this.tokensApprox = 0, this.deletedAt,  String? $type}): $type = $type ?? 'agentMessage';
  factory AgentMessageEntity.fromJson(Map<String, dynamic> json) => _$AgentMessageEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String threadId;
 final  AgentMessageKind kind;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  AgentMessageMetadata metadata;
 final  String? prevMessageId;
 final  String? contentEntryId;
 final  String? triggerSourceId;
 final  String? summaryStartMessageId;
 final  String? summaryEndMessageId;
@JsonKey() final  int summaryDepth;
@JsonKey() final  int tokensApprox;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentMessageEntityCopyWith<AgentMessageEntity> get copyWith => _$AgentMessageEntityCopyWithImpl<AgentMessageEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentMessageEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentMessageEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.metadata, metadata) || other.metadata == metadata)&&(identical(other.prevMessageId, prevMessageId) || other.prevMessageId == prevMessageId)&&(identical(other.contentEntryId, contentEntryId) || other.contentEntryId == contentEntryId)&&(identical(other.triggerSourceId, triggerSourceId) || other.triggerSourceId == triggerSourceId)&&(identical(other.summaryStartMessageId, summaryStartMessageId) || other.summaryStartMessageId == summaryStartMessageId)&&(identical(other.summaryEndMessageId, summaryEndMessageId) || other.summaryEndMessageId == summaryEndMessageId)&&(identical(other.summaryDepth, summaryDepth) || other.summaryDepth == summaryDepth)&&(identical(other.tokensApprox, tokensApprox) || other.tokensApprox == tokensApprox)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,threadId,kind,createdAt,vectorClock,metadata,prevMessageId,contentEntryId,triggerSourceId,summaryStartMessageId,summaryEndMessageId,summaryDepth,tokensApprox,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.agentMessage(id: $id, agentId: $agentId, threadId: $threadId, kind: $kind, createdAt: $createdAt, vectorClock: $vectorClock, metadata: $metadata, prevMessageId: $prevMessageId, contentEntryId: $contentEntryId, triggerSourceId: $triggerSourceId, summaryStartMessageId: $summaryStartMessageId, summaryEndMessageId: $summaryEndMessageId, summaryDepth: $summaryDepth, tokensApprox: $tokensApprox, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentMessageEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentMessageEntityCopyWith(AgentMessageEntity value, $Res Function(AgentMessageEntity) _then) = _$AgentMessageEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String threadId, AgentMessageKind kind, DateTime createdAt, VectorClock? vectorClock, AgentMessageMetadata metadata, String? prevMessageId, String? contentEntryId, String? triggerSourceId, String? summaryStartMessageId, String? summaryEndMessageId, int summaryDepth, int tokensApprox, DateTime? deletedAt
});


$AgentMessageMetadataCopyWith<$Res> get metadata;

}
/// @nodoc
class _$AgentMessageEntityCopyWithImpl<$Res>
    implements $AgentMessageEntityCopyWith<$Res> {
  _$AgentMessageEntityCopyWithImpl(this._self, this._then);

  final AgentMessageEntity _self;
  final $Res Function(AgentMessageEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? threadId = null,Object? kind = null,Object? createdAt = null,Object? vectorClock = freezed,Object? metadata = null,Object? prevMessageId = freezed,Object? contentEntryId = freezed,Object? triggerSourceId = freezed,Object? summaryStartMessageId = freezed,Object? summaryEndMessageId = freezed,Object? summaryDepth = null,Object? tokensApprox = null,Object? deletedAt = freezed,}) {
  return _then(AgentMessageEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,threadId: null == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AgentMessageKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,metadata: null == metadata ? _self.metadata : metadata // ignore: cast_nullable_to_non_nullable
as AgentMessageMetadata,prevMessageId: freezed == prevMessageId ? _self.prevMessageId : prevMessageId // ignore: cast_nullable_to_non_nullable
as String?,contentEntryId: freezed == contentEntryId ? _self.contentEntryId : contentEntryId // ignore: cast_nullable_to_non_nullable
as String?,triggerSourceId: freezed == triggerSourceId ? _self.triggerSourceId : triggerSourceId // ignore: cast_nullable_to_non_nullable
as String?,summaryStartMessageId: freezed == summaryStartMessageId ? _self.summaryStartMessageId : summaryStartMessageId // ignore: cast_nullable_to_non_nullable
as String?,summaryEndMessageId: freezed == summaryEndMessageId ? _self.summaryEndMessageId : summaryEndMessageId // ignore: cast_nullable_to_non_nullable
as String?,summaryDepth: null == summaryDepth ? _self.summaryDepth : summaryDepth // ignore: cast_nullable_to_non_nullable
as int,tokensApprox: null == tokensApprox ? _self.tokensApprox : tokensApprox // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentMessageMetadataCopyWith<$Res> get metadata {
  
  return $AgentMessageMetadataCopyWith<$Res>(_self.metadata, (value) {
    return _then(_self.copyWith(metadata: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class AgentMessagePayloadEntity implements AgentDomainEntity {
  const AgentMessagePayloadEntity({required this.id, required this.agentId, required this.createdAt, required this.vectorClock, required  Map<String, Object?> content, this.contentType = 'application/json', this.deletedAt,  String? $type}): _content = content,$type = $type ?? 'agentMessagePayload';
  factory AgentMessagePayloadEntity.fromJson(Map<String, dynamic> json) => _$AgentMessagePayloadEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  Map<String, Object?> _content;
 Map<String, Object?> get content {
  if (_content is EqualUnmodifiableMapView) return _content;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_content);
}

@JsonKey() final  String contentType;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentMessagePayloadEntityCopyWith<AgentMessagePayloadEntity> get copyWith => _$AgentMessagePayloadEntityCopyWithImpl<AgentMessagePayloadEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentMessagePayloadEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentMessagePayloadEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&const DeepCollectionEquality().equals(other.content, _content)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,createdAt,vectorClock,const DeepCollectionEquality().hash(_content),contentType,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.agentMessagePayload(id: $id, agentId: $agentId, createdAt: $createdAt, vectorClock: $vectorClock, content: $content, contentType: $contentType, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentMessagePayloadEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentMessagePayloadEntityCopyWith(AgentMessagePayloadEntity value, $Res Function(AgentMessagePayloadEntity) _then) = _$AgentMessagePayloadEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, DateTime createdAt, VectorClock? vectorClock, Map<String, Object?> content, String contentType, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentMessagePayloadEntityCopyWithImpl<$Res>
    implements $AgentMessagePayloadEntityCopyWith<$Res> {
  _$AgentMessagePayloadEntityCopyWithImpl(this._self, this._then);

  final AgentMessagePayloadEntity _self;
  final $Res Function(AgentMessagePayloadEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? createdAt = null,Object? vectorClock = freezed,Object? content = null,Object? contentType = null,Object? deletedAt = freezed,}) {
  return _then(AgentMessagePayloadEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,content: null == content ? _self._content : content // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AgentReportEntity implements AgentDomainEntity {
  const AgentReportEntity({required this.id, required this.agentId, required this.scope, required this.createdAt, required this.vectorClock, this.content = '', this.tldr, this.oneLiner, this.episode,  List<AgentReportSection> sections = const <AgentReportSection>[], this.confidence,  Map<String, Object?> provenance = const {}, this.deletedAt, this.threadId,  String? $type}): _sections = sections,_provenance = provenance,$type = $type ?? 'agentReport';
  factory AgentReportEntity.fromJson(Map<String, dynamic> json) => _$AgentReportEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String scope;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@JsonKey() final  String content;
 final  String? tldr;
 final  String? oneLiner;
 final  String? episode;
 final  List<AgentReportSection> _sections;
@JsonKey() List<AgentReportSection> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}

 final  double? confidence;
 final  Map<String, Object?> _provenance;
@JsonKey() Map<String, Object?> get provenance {
  if (_provenance is EqualUnmodifiableMapView) return _provenance;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_provenance);
}

@override final  DateTime? deletedAt;
 final  String? threadId;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentReportEntityCopyWith<AgentReportEntity> get copyWith => _$AgentReportEntityCopyWithImpl<AgentReportEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentReportEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentReportEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.content, content) || other.content == content)&&(identical(other.tldr, tldr) || other.tldr == tldr)&&(identical(other.oneLiner, oneLiner) || other.oneLiner == oneLiner)&&(identical(other.episode, episode) || other.episode == episode)&&const DeepCollectionEquality().equals(other.sections, _sections)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&const DeepCollectionEquality().equals(other.provenance, _provenance)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.threadId, threadId) || other.threadId == threadId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,scope,createdAt,vectorClock,content,tldr,oneLiner,episode,const DeepCollectionEquality().hash(_sections),confidence,const DeepCollectionEquality().hash(_provenance),deletedAt,threadId);
}

@override
String toString() {
    return 'AgentDomainEntity.agentReport(id: $id, agentId: $agentId, scope: $scope, createdAt: $createdAt, vectorClock: $vectorClock, content: $content, tldr: $tldr, oneLiner: $oneLiner, episode: $episode, sections: $sections, confidence: $confidence, provenance: $provenance, deletedAt: $deletedAt, threadId: $threadId)';
}


}

/// @nodoc
abstract mixin class $AgentReportEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentReportEntityCopyWith(AgentReportEntity value, $Res Function(AgentReportEntity) _then) = _$AgentReportEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String scope, DateTime createdAt, VectorClock? vectorClock, String content, String? tldr, String? oneLiner, String? episode, List<AgentReportSection> sections, double? confidence, Map<String, Object?> provenance, DateTime? deletedAt, String? threadId
});




}
/// @nodoc
class _$AgentReportEntityCopyWithImpl<$Res>
    implements $AgentReportEntityCopyWith<$Res> {
  _$AgentReportEntityCopyWithImpl(this._self, this._then);

  final AgentReportEntity _self;
  final $Res Function(AgentReportEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? scope = null,Object? createdAt = null,Object? vectorClock = freezed,Object? content = null,Object? tldr = freezed,Object? oneLiner = freezed,Object? episode = freezed,Object? sections = null,Object? confidence = freezed,Object? provenance = null,Object? deletedAt = freezed,Object? threadId = freezed,}) {
  return _then(AgentReportEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,tldr: freezed == tldr ? _self.tldr : tldr // ignore: cast_nullable_to_non_nullable
as String?,oneLiner: freezed == oneLiner ? _self.oneLiner : oneLiner // ignore: cast_nullable_to_non_nullable
as String?,episode: freezed == episode ? _self.episode : episode // ignore: cast_nullable_to_non_nullable
as String?,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<AgentReportSection>,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,provenance: null == provenance ? _self._provenance : provenance // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,threadId: freezed == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AgentReportHeadEntity implements AgentDomainEntity {
  const AgentReportHeadEntity({required this.id, required this.agentId, required this.scope, required this.reportId, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentReportHead';
  factory AgentReportHeadEntity.fromJson(Map<String, dynamic> json) => _$AgentReportHeadEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String scope;
 final  String reportId;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentReportHeadEntityCopyWith<AgentReportHeadEntity> get copyWith => _$AgentReportHeadEntityCopyWithImpl<AgentReportHeadEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentReportHeadEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentReportHeadEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.reportId, reportId) || other.reportId == reportId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,scope,reportId,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.agentReportHead(id: $id, agentId: $agentId, scope: $scope, reportId: $reportId, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentReportHeadEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentReportHeadEntityCopyWith(AgentReportHeadEntity value, $Res Function(AgentReportHeadEntity) _then) = _$AgentReportHeadEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String scope, String reportId, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentReportHeadEntityCopyWithImpl<$Res>
    implements $AgentReportHeadEntityCopyWith<$Res> {
  _$AgentReportHeadEntityCopyWithImpl(this._self, this._then);

  final AgentReportHeadEntity _self;
  final $Res Function(AgentReportHeadEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? scope = null,Object? reportId = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentReportHeadEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String,reportId: null == reportId ? _self.reportId : reportId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ScheduledWakeEntity implements AgentDomainEntity {
  const ScheduledWakeEntity({required this.id, required this.agentId, required this.scheduledAt, required this.status, required this.reason, required this.updatedAt, required this.vectorClock,  List<String> triggerTokens = const <String>[], this.workspaceKey, this.consumedAt, this.leaseHostId, this.leaseUntil, this.deletedAt,  String? $type}): _triggerTokens = triggerTokens,$type = $type ?? 'scheduledWake';
  factory ScheduledWakeEntity.fromJson(Map<String, dynamic> json) => _$ScheduledWakeEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  DateTime scheduledAt;
 final  ScheduledWakeStatus status;
 final  String reason;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  List<String> _triggerTokens;
@JsonKey() List<String> get triggerTokens {
  if (_triggerTokens is EqualUnmodifiableListView) return _triggerTokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_triggerTokens);
}

 final  String? workspaceKey;
 final  DateTime? consumedAt;
/// Host that most recently claimed this record, for records whose work
/// must run on exactly one device (the coordinator digest).
///
/// Concurrent claims converge to one surviving host (LWW). A claimant
/// re-reads after a settle period and proceeds only if it survived.
 final  String? leaseHostId;
/// When the `leaseHostId` claim lapses.
///
/// Past it any device may claim again, so one that claims and then goes
/// offline does not drop the window.
 final  DateTime? leaseUntil;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduledWakeEntityCopyWith<ScheduledWakeEntity> get copyWith => _$ScheduledWakeEntityCopyWithImpl<ScheduledWakeEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduledWakeEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduledWakeEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.scheduledAt, scheduledAt) || other.scheduledAt == scheduledAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&const DeepCollectionEquality().equals(other.triggerTokens, _triggerTokens)&&(identical(other.workspaceKey, workspaceKey) || other.workspaceKey == workspaceKey)&&(identical(other.consumedAt, consumedAt) || other.consumedAt == consumedAt)&&(identical(other.leaseHostId, leaseHostId) || other.leaseHostId == leaseHostId)&&(identical(other.leaseUntil, leaseUntil) || other.leaseUntil == leaseUntil)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,scheduledAt,status,reason,updatedAt,vectorClock,const DeepCollectionEquality().hash(_triggerTokens),workspaceKey,consumedAt,leaseHostId,leaseUntil,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.scheduledWake(id: $id, agentId: $agentId, scheduledAt: $scheduledAt, status: $status, reason: $reason, updatedAt: $updatedAt, vectorClock: $vectorClock, triggerTokens: $triggerTokens, workspaceKey: $workspaceKey, consumedAt: $consumedAt, leaseHostId: $leaseHostId, leaseUntil: $leaseUntil, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ScheduledWakeEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $ScheduledWakeEntityCopyWith(ScheduledWakeEntity value, $Res Function(ScheduledWakeEntity) _then) = _$ScheduledWakeEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, DateTime scheduledAt, ScheduledWakeStatus status, String reason, DateTime updatedAt, VectorClock? vectorClock, List<String> triggerTokens, String? workspaceKey, DateTime? consumedAt, String? leaseHostId, DateTime? leaseUntil, DateTime? deletedAt
});




}
/// @nodoc
class _$ScheduledWakeEntityCopyWithImpl<$Res>
    implements $ScheduledWakeEntityCopyWith<$Res> {
  _$ScheduledWakeEntityCopyWithImpl(this._self, this._then);

  final ScheduledWakeEntity _self;
  final $Res Function(ScheduledWakeEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? scheduledAt = null,Object? status = null,Object? reason = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? triggerTokens = null,Object? workspaceKey = freezed,Object? consumedAt = freezed,Object? leaseHostId = freezed,Object? leaseUntil = freezed,Object? deletedAt = freezed,}) {
  return _then(ScheduledWakeEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduledWakeStatus,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,triggerTokens: null == triggerTokens ? _self._triggerTokens : triggerTokens // ignore: cast_nullable_to_non_nullable
as List<String>,workspaceKey: freezed == workspaceKey ? _self.workspaceKey : workspaceKey // ignore: cast_nullable_to_non_nullable
as String?,consumedAt: freezed == consumedAt ? _self.consumedAt : consumedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,leaseHostId: freezed == leaseHostId ? _self.leaseHostId : leaseHostId // ignore: cast_nullable_to_non_nullable
as String?,leaseUntil: freezed == leaseUntil ? _self.leaseUntil : leaseUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class CaptureEntity implements AgentDomainEntity {
  const CaptureEntity({required this.id, required this.agentId, required this.transcript, required this.capturedAt, required this.createdAt, required this.vectorClock, this.dayId = '', this.audioRef, this.parseCompletedAt, this.deletedAt,  String? $type}): $type = $type ?? 'capture';
  factory CaptureEntity.fromJson(Map<String, dynamic> json) => _$CaptureEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String transcript;
 final  DateTime capturedAt;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@JsonKey() final  String dayId;
 final  String? audioRef;
 final  DateTime? parseCompletedAt;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureEntityCopyWith<CaptureEntity> get copyWith => _$CaptureEntityCopyWithImpl<CaptureEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaptureEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.transcript, transcript) || other.transcript == transcript)&&(identical(other.capturedAt, capturedAt) || other.capturedAt == capturedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.audioRef, audioRef) || other.audioRef == audioRef)&&(identical(other.parseCompletedAt, parseCompletedAt) || other.parseCompletedAt == parseCompletedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,transcript,capturedAt,createdAt,vectorClock,dayId,audioRef,parseCompletedAt,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.capture(id: $id, agentId: $agentId, transcript: $transcript, capturedAt: $capturedAt, createdAt: $createdAt, vectorClock: $vectorClock, dayId: $dayId, audioRef: $audioRef, parseCompletedAt: $parseCompletedAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $CaptureEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $CaptureEntityCopyWith(CaptureEntity value, $Res Function(CaptureEntity) _then) = _$CaptureEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String transcript, DateTime capturedAt, DateTime createdAt, VectorClock? vectorClock, String dayId, String? audioRef, DateTime? parseCompletedAt, DateTime? deletedAt
});




}
/// @nodoc
class _$CaptureEntityCopyWithImpl<$Res>
    implements $CaptureEntityCopyWith<$Res> {
  _$CaptureEntityCopyWithImpl(this._self, this._then);

  final CaptureEntity _self;
  final $Res Function(CaptureEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? transcript = null,Object? capturedAt = null,Object? createdAt = null,Object? vectorClock = freezed,Object? dayId = null,Object? audioRef = freezed,Object? parseCompletedAt = freezed,Object? deletedAt = freezed,}) {
  return _then(CaptureEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,transcript: null == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String,capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,audioRef: freezed == audioRef ? _self.audioRef : audioRef // ignore: cast_nullable_to_non_nullable
as String?,parseCompletedAt: freezed == parseCompletedAt ? _self.parseCompletedAt : parseCompletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class PlannerKnowledgeEntity implements AgentDomainEntity {
  const PlannerKnowledgeEntity({required this.id, required this.agentId, required this.key, required this.hook, required this.statementText, required this.source, required this.status, required this.createdAt, required this.updatedAt, required this.vectorClock, this.value = '', this.scope = 'global',  List<String> tags = const <String>[], this.supersedesId, this.confirmedAt, this.retractedAt, this.reviewAfter, this.deletedAt,  String? $type}): _tags = tags,$type = $type ?? 'plannerKnowledge';
  factory PlannerKnowledgeEntity.fromJson(Map<String, dynamic> json) => _$PlannerKnowledgeEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String key;
 final  String hook;
 final  String statementText;
 final  KnowledgeSource source;
 final  KnowledgeStatus status;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
/// Structured or short value, e.g. "10:00 local". Optional free-form.
@JsonKey() final  String value;
/// `global` (always surfaced), `category:<id>`, or `project:<id>`.
@JsonKey() final  String scope;
/// Author-time topic tags (A-MEM construction attributes), set once at
/// origin and carried forward immutably across confirm/edit. Surfaced as
/// chips in the "What I've learned" panel and reusable for later recall.
 final  List<String> _tags;
/// Author-time topic tags (A-MEM construction attributes), set once at
/// origin and carried forward immutably across confirm/edit. Surfaced as
/// chips in the "What I've learned" panel and reusable for later recall.
@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

/// The prior entry this supersedes (recency-wins), if any.
 final  String? supersedesId;
 final  DateTime? confirmedAt;
 final  DateTime? retractedAt;
/// When the entry should be re-surfaced for staleness re-confirmation.
 final  DateTime? reviewAfter;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannerKnowledgeEntityCopyWith<PlannerKnowledgeEntity> get copyWith => _$PlannerKnowledgeEntityCopyWithImpl<PlannerKnowledgeEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlannerKnowledgeEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannerKnowledgeEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.key, key) || other.key == key)&&(identical(other.hook, hook) || other.hook == hook)&&(identical(other.statementText, statementText) || other.statementText == statementText)&&(identical(other.source, source) || other.source == source)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.value, value) || other.value == value)&&(identical(other.scope, scope) || other.scope == scope)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.supersedesId, supersedesId) || other.supersedesId == supersedesId)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.retractedAt, retractedAt) || other.retractedAt == retractedAt)&&(identical(other.reviewAfter, reviewAfter) || other.reviewAfter == reviewAfter)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,key,hook,statementText,source,status,createdAt,updatedAt,vectorClock,value,scope,const DeepCollectionEquality().hash(_tags),supersedesId,confirmedAt,retractedAt,reviewAfter,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.plannerKnowledge(id: $id, agentId: $agentId, key: $key, hook: $hook, statementText: $statementText, source: $source, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, value: $value, scope: $scope, tags: $tags, supersedesId: $supersedesId, confirmedAt: $confirmedAt, retractedAt: $retractedAt, reviewAfter: $reviewAfter, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $PlannerKnowledgeEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $PlannerKnowledgeEntityCopyWith(PlannerKnowledgeEntity value, $Res Function(PlannerKnowledgeEntity) _then) = _$PlannerKnowledgeEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String key, String hook, String statementText, KnowledgeSource source, KnowledgeStatus status, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String value, String scope, List<String> tags, String? supersedesId, DateTime? confirmedAt, DateTime? retractedAt, DateTime? reviewAfter, DateTime? deletedAt
});




}
/// @nodoc
class _$PlannerKnowledgeEntityCopyWithImpl<$Res>
    implements $PlannerKnowledgeEntityCopyWith<$Res> {
  _$PlannerKnowledgeEntityCopyWithImpl(this._self, this._then);

  final PlannerKnowledgeEntity _self;
  final $Res Function(PlannerKnowledgeEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? key = null,Object? hook = null,Object? statementText = null,Object? source = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? value = null,Object? scope = null,Object? tags = null,Object? supersedesId = freezed,Object? confirmedAt = freezed,Object? retractedAt = freezed,Object? reviewAfter = freezed,Object? deletedAt = freezed,}) {
  return _then(PlannerKnowledgeEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,hook: null == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as String,statementText: null == statementText ? _self.statementText : statementText // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as KnowledgeSource,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as KnowledgeStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,supersedesId: freezed == supersedesId ? _self.supersedesId : supersedesId // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,retractedAt: freezed == retractedAt ? _self.retractedAt : retractedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewAfter: freezed == reviewAfter ? _self.reviewAfter : reviewAfter // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ParsedItemEntity implements AgentDomainEntity {
  const ParsedItemEntity({required this.id, required this.agentId, required this.captureId, required this.kind, required this.title, required this.categoryId, required this.confidence, required this.confidenceScore, required this.createdAt, required this.vectorClock, this.lowConfidence = false, this.spokenPhrase, this.matchedTaskId, this.estimateMinutes, this.timeAnchor, this.proposedUpdate, this.deletedAt,  String? $type}): $type = $type ?? 'parsedItem';
  factory ParsedItemEntity.fromJson(Map<String, dynamic> json) => _$ParsedItemEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String captureId;
 final  ParsedItemKind kind;
 final  String title;
 final  String categoryId;
 final  ParsedItemConfidence confidence;
 final  double confidenceScore;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@JsonKey() final  bool lowConfidence;
 final  String? spokenPhrase;
 final  String? matchedTaskId;
 final  int? estimateMinutes;
 final  String? timeAnchor;
 final  String? proposedUpdate;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedItemEntityCopyWith<ParsedItemEntity> get copyWith => _$ParsedItemEntityCopyWithImpl<ParsedItemEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParsedItemEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedItemEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.captureId, captureId) || other.captureId == captureId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.confidenceScore, confidenceScore) || other.confidenceScore == confidenceScore)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.lowConfidence, lowConfidence) || other.lowConfidence == lowConfidence)&&(identical(other.spokenPhrase, spokenPhrase) || other.spokenPhrase == spokenPhrase)&&(identical(other.matchedTaskId, matchedTaskId) || other.matchedTaskId == matchedTaskId)&&(identical(other.estimateMinutes, estimateMinutes) || other.estimateMinutes == estimateMinutes)&&(identical(other.timeAnchor, timeAnchor) || other.timeAnchor == timeAnchor)&&(identical(other.proposedUpdate, proposedUpdate) || other.proposedUpdate == proposedUpdate)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,captureId,kind,title,categoryId,confidence,confidenceScore,createdAt,vectorClock,lowConfidence,spokenPhrase,matchedTaskId,estimateMinutes,timeAnchor,proposedUpdate,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.parsedItem(id: $id, agentId: $agentId, captureId: $captureId, kind: $kind, title: $title, categoryId: $categoryId, confidence: $confidence, confidenceScore: $confidenceScore, createdAt: $createdAt, vectorClock: $vectorClock, lowConfidence: $lowConfidence, spokenPhrase: $spokenPhrase, matchedTaskId: $matchedTaskId, estimateMinutes: $estimateMinutes, timeAnchor: $timeAnchor, proposedUpdate: $proposedUpdate, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ParsedItemEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $ParsedItemEntityCopyWith(ParsedItemEntity value, $Res Function(ParsedItemEntity) _then) = _$ParsedItemEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String captureId, ParsedItemKind kind, String title, String categoryId, ParsedItemConfidence confidence, double confidenceScore, DateTime createdAt, VectorClock? vectorClock, bool lowConfidence, String? spokenPhrase, String? matchedTaskId, int? estimateMinutes, String? timeAnchor, String? proposedUpdate, DateTime? deletedAt
});




}
/// @nodoc
class _$ParsedItemEntityCopyWithImpl<$Res>
    implements $ParsedItemEntityCopyWith<$Res> {
  _$ParsedItemEntityCopyWithImpl(this._self, this._then);

  final ParsedItemEntity _self;
  final $Res Function(ParsedItemEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? captureId = null,Object? kind = null,Object? title = null,Object? categoryId = null,Object? confidence = null,Object? confidenceScore = null,Object? createdAt = null,Object? vectorClock = freezed,Object? lowConfidence = null,Object? spokenPhrase = freezed,Object? matchedTaskId = freezed,Object? estimateMinutes = freezed,Object? timeAnchor = freezed,Object? proposedUpdate = freezed,Object? deletedAt = freezed,}) {
  return _then(ParsedItemEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,captureId: null == captureId ? _self.captureId : captureId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ParsedItemKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as ParsedItemConfidence,confidenceScore: null == confidenceScore ? _self.confidenceScore : confidenceScore // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,lowConfidence: null == lowConfidence ? _self.lowConfidence : lowConfidence // ignore: cast_nullable_to_non_nullable
as bool,spokenPhrase: freezed == spokenPhrase ? _self.spokenPhrase : spokenPhrase // ignore: cast_nullable_to_non_nullable
as String?,matchedTaskId: freezed == matchedTaskId ? _self.matchedTaskId : matchedTaskId // ignore: cast_nullable_to_non_nullable
as String?,estimateMinutes: freezed == estimateMinutes ? _self.estimateMinutes : estimateMinutes // ignore: cast_nullable_to_non_nullable
as int?,timeAnchor: freezed == timeAnchor ? _self.timeAnchor : timeAnchor // ignore: cast_nullable_to_non_nullable
as String?,proposedUpdate: freezed == proposedUpdate ? _self.proposedUpdate : proposedUpdate // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DayPlanEntity implements AgentDomainEntity {
  const DayPlanEntity({required this.id, required this.agentId, required this.dayId, required this.planDate, required this.data, required this.createdAt, required this.updatedAt, required this.vectorClock, this.captureId, this.runKey,  List<DayAgentEnergyBand> energyBands = const [], this.capacityMinutes = 480, this.scheduledMinutes = 0, this.deletedAt,  String? $type}): _energyBands = energyBands,$type = $type ?? 'dayPlan';
  factory DayPlanEntity.fromJson(Map<String, dynamic> json) => _$DayPlanEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String dayId;
 final  DateTime planDate;
 final  DayPlanData data;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  String? captureId;
/// Run key of the wake that wrote this plan.
///
/// Lets a durable draft job prove an artifact is *its* — matching by
/// timestamp alone cannot distinguish this job's plan from one a
/// concurrent wake happened to write inside the same window. Null for
/// plans written before the field existed, and for writes with no wake
/// behind them (a user edit).
 final  String? runKey;
 final  List<DayAgentEnergyBand> _energyBands;
@JsonKey() List<DayAgentEnergyBand> get energyBands {
  if (_energyBands is EqualUnmodifiableListView) return _energyBands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_energyBands);
}

@JsonKey() final  int capacityMinutes;
@JsonKey() final  int scheduledMinutes;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayPlanEntityCopyWith<DayPlanEntity> get copyWith => _$DayPlanEntityCopyWithImpl<DayPlanEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayPlanEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.planDate, planDate) || other.planDate == planDate)&&(identical(other.data, data) || other.data == data)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.captureId, captureId) || other.captureId == captureId)&&(identical(other.runKey, runKey) || other.runKey == runKey)&&const DeepCollectionEquality().equals(other.energyBands, _energyBands)&&(identical(other.capacityMinutes, capacityMinutes) || other.capacityMinutes == capacityMinutes)&&(identical(other.scheduledMinutes, scheduledMinutes) || other.scheduledMinutes == scheduledMinutes)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,dayId,planDate,data,createdAt,updatedAt,vectorClock,captureId,runKey,const DeepCollectionEquality().hash(_energyBands),capacityMinutes,scheduledMinutes,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.dayPlan(id: $id, agentId: $agentId, dayId: $dayId, planDate: $planDate, data: $data, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, captureId: $captureId, runKey: $runKey, energyBands: $energyBands, capacityMinutes: $capacityMinutes, scheduledMinutes: $scheduledMinutes, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DayPlanEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $DayPlanEntityCopyWith(DayPlanEntity value, $Res Function(DayPlanEntity) _then) = _$DayPlanEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String dayId, DateTime planDate, DayPlanData data, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String? captureId, String? runKey, List<DayAgentEnergyBand> energyBands, int capacityMinutes, int scheduledMinutes, DateTime? deletedAt
});


$DayPlanDataCopyWith<$Res> get data;

}
/// @nodoc
class _$DayPlanEntityCopyWithImpl<$Res>
    implements $DayPlanEntityCopyWith<$Res> {
  _$DayPlanEntityCopyWithImpl(this._self, this._then);

  final DayPlanEntity _self;
  final $Res Function(DayPlanEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? dayId = null,Object? planDate = null,Object? data = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? captureId = freezed,Object? runKey = freezed,Object? energyBands = null,Object? capacityMinutes = null,Object? scheduledMinutes = null,Object? deletedAt = freezed,}) {
  return _then(DayPlanEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,planDate: null == planDate ? _self.planDate : planDate // ignore: cast_nullable_to_non_nullable
as DateTime,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DayPlanData,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,captureId: freezed == captureId ? _self.captureId : captureId // ignore: cast_nullable_to_non_nullable
as String?,runKey: freezed == runKey ? _self.runKey : runKey // ignore: cast_nullable_to_non_nullable
as String?,energyBands: null == energyBands ? _self._energyBands : energyBands // ignore: cast_nullable_to_non_nullable
as List<DayAgentEnergyBand>,capacityMinutes: null == capacityMinutes ? _self.capacityMinutes : capacityMinutes // ignore: cast_nullable_to_non_nullable
as int,scheduledMinutes: null == scheduledMinutes ? _self.scheduledMinutes : scheduledMinutes // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayPlanDataCopyWith<$Res> get data {
  
  return $DayPlanDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class DaySummaryEntity implements AgentDomainEntity {
  const DaySummaryEntity({required this.id, required this.agentId, required this.dayId, required this.text, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'daySummary';
  factory DaySummaryEntity.fromJson(Map<String, dynamic> json) => _$DaySummaryEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String dayId;
 final  String text;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DaySummaryEntityCopyWith<DaySummaryEntity> get copyWith => _$DaySummaryEntityCopyWithImpl<DaySummaryEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DaySummaryEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DaySummaryEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,dayId,text,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.daySummary(id: $id, agentId: $agentId, dayId: $dayId, text: $text, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DaySummaryEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $DaySummaryEntityCopyWith(DaySummaryEntity value, $Res Function(DaySummaryEntity) _then) = _$DaySummaryEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String dayId, String text, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$DaySummaryEntityCopyWithImpl<$Res>
    implements $DaySummaryEntityCopyWith<$Res> {
  _$DaySummaryEntityCopyWithImpl(this._self, this._then);

  final DaySummaryEntity _self;
  final $Res Function(DaySummaryEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? dayId = null,Object? text = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(DaySummaryEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class EveningPlanEntity implements AgentDomainEntity {
  const EveningPlanEntity({required this.id, required this.agentId, required this.dayId, required this.data, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'eveningPlan';
  factory EveningPlanEntity.fromJson(Map<String, dynamic> json) => _$EveningPlanEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String dayId;
 final  EveningPlanData data;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EveningPlanEntityCopyWith<EveningPlanEntity> get copyWith => _$EveningPlanEntityCopyWithImpl<EveningPlanEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EveningPlanEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EveningPlanEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.data, data) || other.data == data)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,dayId,data,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.eveningPlan(id: $id, agentId: $agentId, dayId: $dayId, data: $data, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $EveningPlanEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $EveningPlanEntityCopyWith(EveningPlanEntity value, $Res Function(EveningPlanEntity) _then) = _$EveningPlanEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String dayId, EveningPlanData data, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});


$EveningPlanDataCopyWith<$Res> get data;

}
/// @nodoc
class _$EveningPlanEntityCopyWithImpl<$Res>
    implements $EveningPlanEntityCopyWith<$Res> {
  _$EveningPlanEntityCopyWithImpl(this._self, this._then);

  final EveningPlanEntity _self;
  final $Res Function(EveningPlanEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? dayId = null,Object? data = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(EveningPlanEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as EveningPlanData,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EveningPlanDataCopyWith<$Res> get data {
  
  return $EveningPlanDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class DayTaskNotesEntity implements AgentDomainEntity {
  const DayTaskNotesEntity({required this.id, required this.agentId, required this.dayId, required  Map<String, String> lines, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): _lines = lines,$type = $type ?? 'dayTaskNotes';
  factory DayTaskNotesEntity.fromJson(Map<String, dynamic> json) => _$DayTaskNotesEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String dayId;
 final  Map<String, String> _lines;
 Map<String, String> get lines {
  if (_lines is EqualUnmodifiableMapView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_lines);
}

 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayTaskNotesEntityCopyWith<DayTaskNotesEntity> get copyWith => _$DayTaskNotesEntityCopyWithImpl<DayTaskNotesEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayTaskNotesEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayTaskNotesEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,dayId,const DeepCollectionEquality().hash(_lines),createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.dayTaskNotes(id: $id, agentId: $agentId, dayId: $dayId, lines: $lines, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DayTaskNotesEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $DayTaskNotesEntityCopyWith(DayTaskNotesEntity value, $Res Function(DayTaskNotesEntity) _then) = _$DayTaskNotesEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String dayId, Map<String, String> lines, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$DayTaskNotesEntityCopyWithImpl<$Res>
    implements $DayTaskNotesEntityCopyWith<$Res> {
  _$DayTaskNotesEntityCopyWithImpl(this._self, this._then);

  final DayTaskNotesEntity _self;
  final $Res Function(DayTaskNotesEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? dayId = null,Object? lines = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(DayTaskNotesEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as Map<String, String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DayBriefingEntity implements AgentDomainEntity {
  const DayBriefingEntity({required this.id, required this.agentId, required this.dayId, required this.data, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'dayBriefing';
  factory DayBriefingEntity.fromJson(Map<String, dynamic> json) => _$DayBriefingEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String dayId;
 final  DayBriefingData data;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayBriefingEntityCopyWith<DayBriefingEntity> get copyWith => _$DayBriefingEntityCopyWithImpl<DayBriefingEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayBriefingEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayBriefingEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.data, data) || other.data == data)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,dayId,data,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.dayBriefing(id: $id, agentId: $agentId, dayId: $dayId, data: $data, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DayBriefingEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $DayBriefingEntityCopyWith(DayBriefingEntity value, $Res Function(DayBriefingEntity) _then) = _$DayBriefingEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String dayId, DayBriefingData data, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});


$DayBriefingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$DayBriefingEntityCopyWithImpl<$Res>
    implements $DayBriefingEntityCopyWith<$Res> {
  _$DayBriefingEntityCopyWithImpl(this._self, this._then);

  final DayBriefingEntity _self;
  final $Res Function(DayBriefingEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? dayId = null,Object? data = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(DayBriefingEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DayBriefingData,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayBriefingDataCopyWith<$Res> get data {
  
  return $DayBriefingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class DayDirectiveEntity implements AgentDomainEntity {
  const DayDirectiveEntity({required this.id, required this.agentId, required this.dayId, required this.planDate, required this.directiveRevisionId, required this.issuedAt, required this.createdAt, required this.updatedAt, required this.vectorClock,  List<DayDirectiveCommitment> commitments = const <DayDirectiveCommitment>[], this.capacityBudget,  List<DayCarryOverItem> carryOver = const <DayCarryOverItem>[],  List<String> constraints = const <String>[],  List<String> attentionNotes = const <String>[], this.deletedAt,  String? $type}): _commitments = commitments,_carryOver = carryOver,_constraints = constraints,_attentionNotes = attentionNotes,$type = $type ?? 'dayDirective';
  factory DayDirectiveEntity.fromJson(Map<String, dynamic> json) => _$DayDirectiveEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String dayId;
 final  DateTime planDate;
 final  String directiveRevisionId;
 final  DateTime issuedAt;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  List<DayDirectiveCommitment> _commitments;
@JsonKey() List<DayDirectiveCommitment> get commitments {
  if (_commitments is EqualUnmodifiableListView) return _commitments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_commitments);
}

 final  DayCapacityBudget? capacityBudget;
 final  List<DayCarryOverItem> _carryOver;
@JsonKey() List<DayCarryOverItem> get carryOver {
  if (_carryOver is EqualUnmodifiableListView) return _carryOver;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_carryOver);
}

 final  List<String> _constraints;
@JsonKey() List<String> get constraints {
  if (_constraints is EqualUnmodifiableListView) return _constraints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_constraints);
}

 final  List<String> _attentionNotes;
@JsonKey() List<String> get attentionNotes {
  if (_attentionNotes is EqualUnmodifiableListView) return _attentionNotes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attentionNotes);
}

@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayDirectiveEntityCopyWith<DayDirectiveEntity> get copyWith => _$DayDirectiveEntityCopyWithImpl<DayDirectiveEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayDirectiveEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayDirectiveEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.planDate, planDate) || other.planDate == planDate)&&(identical(other.directiveRevisionId, directiveRevisionId) || other.directiveRevisionId == directiveRevisionId)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&const DeepCollectionEquality().equals(other.commitments, _commitments)&&(identical(other.capacityBudget, capacityBudget) || other.capacityBudget == capacityBudget)&&const DeepCollectionEquality().equals(other.carryOver, _carryOver)&&const DeepCollectionEquality().equals(other.constraints, _constraints)&&const DeepCollectionEquality().equals(other.attentionNotes, _attentionNotes)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,dayId,planDate,directiveRevisionId,issuedAt,createdAt,updatedAt,vectorClock,const DeepCollectionEquality().hash(_commitments),capacityBudget,const DeepCollectionEquality().hash(_carryOver),const DeepCollectionEquality().hash(_constraints),const DeepCollectionEquality().hash(_attentionNotes),deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.dayDirective(id: $id, agentId: $agentId, dayId: $dayId, planDate: $planDate, directiveRevisionId: $directiveRevisionId, issuedAt: $issuedAt, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, commitments: $commitments, capacityBudget: $capacityBudget, carryOver: $carryOver, constraints: $constraints, attentionNotes: $attentionNotes, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DayDirectiveEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $DayDirectiveEntityCopyWith(DayDirectiveEntity value, $Res Function(DayDirectiveEntity) _then) = _$DayDirectiveEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String dayId, DateTime planDate, String directiveRevisionId, DateTime issuedAt, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, List<DayDirectiveCommitment> commitments, DayCapacityBudget? capacityBudget, List<DayCarryOverItem> carryOver, List<String> constraints, List<String> attentionNotes, DateTime? deletedAt
});




}
/// @nodoc
class _$DayDirectiveEntityCopyWithImpl<$Res>
    implements $DayDirectiveEntityCopyWith<$Res> {
  _$DayDirectiveEntityCopyWithImpl(this._self, this._then);

  final DayDirectiveEntity _self;
  final $Res Function(DayDirectiveEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? dayId = null,Object? planDate = null,Object? directiveRevisionId = null,Object? issuedAt = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? commitments = null,Object? capacityBudget = freezed,Object? carryOver = null,Object? constraints = null,Object? attentionNotes = null,Object? deletedAt = freezed,}) {
  return _then(DayDirectiveEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,planDate: null == planDate ? _self.planDate : planDate // ignore: cast_nullable_to_non_nullable
as DateTime,directiveRevisionId: null == directiveRevisionId ? _self.directiveRevisionId : directiveRevisionId // ignore: cast_nullable_to_non_nullable
as String,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,commitments: null == commitments ? _self._commitments : commitments // ignore: cast_nullable_to_non_nullable
as List<DayDirectiveCommitment>,capacityBudget: freezed == capacityBudget ? _self.capacityBudget : capacityBudget // ignore: cast_nullable_to_non_nullable
as DayCapacityBudget?,carryOver: null == carryOver ? _self._carryOver : carryOver // ignore: cast_nullable_to_non_nullable
as List<DayCarryOverItem>,constraints: null == constraints ? _self._constraints : constraints // ignore: cast_nullable_to_non_nullable
as List<String>,attentionNotes: null == attentionNotes ? _self._attentionNotes : attentionNotes // ignore: cast_nullable_to_non_nullable
as List<String>,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DayStatusEventEntity implements AgentDomainEntity {
  const DayStatusEventEntity({required this.id, required this.agentId, required this.dayId, required this.status, required this.raisedAt, required this.createdAt, required this.vectorClock,  List<DayStatusReason> reasons = const <DayStatusReason>[], this.note = '', this.deletedAt,  String? $type}): _reasons = reasons,$type = $type ?? 'dayStatusEvent';
  factory DayStatusEventEntity.fromJson(Map<String, dynamic> json) => _$DayStatusEventEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String dayId;
 final  DayStatusKind status;
 final  DateTime raisedAt;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  List<DayStatusReason> _reasons;
@JsonKey() List<DayStatusReason> get reasons {
  if (_reasons is EqualUnmodifiableListView) return _reasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reasons);
}

@JsonKey() final  String note;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayStatusEventEntityCopyWith<DayStatusEventEntity> get copyWith => _$DayStatusEventEntityCopyWithImpl<DayStatusEventEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayStatusEventEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayStatusEventEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.status, status) || other.status == status)&&(identical(other.raisedAt, raisedAt) || other.raisedAt == raisedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&const DeepCollectionEquality().equals(other.reasons, _reasons)&&(identical(other.note, note) || other.note == note)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,dayId,status,raisedAt,createdAt,vectorClock,const DeepCollectionEquality().hash(_reasons),note,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.dayStatusEvent(id: $id, agentId: $agentId, dayId: $dayId, status: $status, raisedAt: $raisedAt, createdAt: $createdAt, vectorClock: $vectorClock, reasons: $reasons, note: $note, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DayStatusEventEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $DayStatusEventEntityCopyWith(DayStatusEventEntity value, $Res Function(DayStatusEventEntity) _then) = _$DayStatusEventEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String dayId, DayStatusKind status, DateTime raisedAt, DateTime createdAt, VectorClock? vectorClock, List<DayStatusReason> reasons, String note, DateTime? deletedAt
});




}
/// @nodoc
class _$DayStatusEventEntityCopyWithImpl<$Res>
    implements $DayStatusEventEntityCopyWith<$Res> {
  _$DayStatusEventEntityCopyWithImpl(this._self, this._then);

  final DayStatusEventEntity _self;
  final $Res Function(DayStatusEventEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? dayId = null,Object? status = null,Object? raisedAt = null,Object? createdAt = null,Object? vectorClock = freezed,Object? reasons = null,Object? note = null,Object? deletedAt = freezed,}) {
  return _then(DayStatusEventEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DayStatusKind,raisedAt: null == raisedAt ? _self.raisedAt : raisedAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,reasons: null == reasons ? _self._reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<DayStatusReason>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class WeekRollupEntity implements AgentDomainEntity {
  const WeekRollupEntity({required this.id, required this.agentId, required this.weekStart, required this.createdAt, required this.updatedAt, required this.vectorClock,  Map<String, int> plannedMinutesByCategory = const <String, int>{},  Map<String, int> recordedMinutesByCategory = const <String, int>{}, this.daysWithPlans = 0, this.bucketingRule, this.deletedAt,  String? $type}): _plannedMinutesByCategory = plannedMinutesByCategory,_recordedMinutesByCategory = recordedMinutesByCategory,$type = $type ?? 'weekRollup';
  factory WeekRollupEntity.fromJson(Map<String, dynamic> json) => _$WeekRollupEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  DateTime weekStart;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  Map<String, int> _plannedMinutesByCategory;
@JsonKey() Map<String, int> get plannedMinutesByCategory {
  if (_plannedMinutesByCategory is EqualUnmodifiableMapView) return _plannedMinutesByCategory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_plannedMinutesByCategory);
}

 final  Map<String, int> _recordedMinutesByCategory;
@JsonKey() Map<String, int> get recordedMinutesByCategory {
  if (_recordedMinutesByCategory is EqualUnmodifiableMapView) return _recordedMinutesByCategory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_recordedMinutesByCategory);
}

@JsonKey() final  int daysWithPlans;
/// Which rule bucketed `recordedMinutesByCategory` into this week.
///
/// `recordedLocal` means each span was bucketed by the wall clock of the
/// device that recorded it, which every device derives identically. Null
/// marks a **legacy** register bucketed in the reading device's own zone,
/// where two devices in different zones computed different totals for the
/// same week and flapped this register between them. Legacy registers are
/// rewritten the next time their week falls inside the recompute window;
/// older ones keep their legacy values and stay flagged by this null.
 final  String? bucketingRule;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeekRollupEntityCopyWith<WeekRollupEntity> get copyWith => _$WeekRollupEntityCopyWithImpl<WeekRollupEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeekRollupEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeekRollupEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&const DeepCollectionEquality().equals(other.plannedMinutesByCategory, _plannedMinutesByCategory)&&const DeepCollectionEquality().equals(other.recordedMinutesByCategory, _recordedMinutesByCategory)&&(identical(other.daysWithPlans, daysWithPlans) || other.daysWithPlans == daysWithPlans)&&(identical(other.bucketingRule, bucketingRule) || other.bucketingRule == bucketingRule)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,weekStart,createdAt,updatedAt,vectorClock,const DeepCollectionEquality().hash(_plannedMinutesByCategory),const DeepCollectionEquality().hash(_recordedMinutesByCategory),daysWithPlans,bucketingRule,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.weekRollup(id: $id, agentId: $agentId, weekStart: $weekStart, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, plannedMinutesByCategory: $plannedMinutesByCategory, recordedMinutesByCategory: $recordedMinutesByCategory, daysWithPlans: $daysWithPlans, bucketingRule: $bucketingRule, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $WeekRollupEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $WeekRollupEntityCopyWith(WeekRollupEntity value, $Res Function(WeekRollupEntity) _then) = _$WeekRollupEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, DateTime weekStart, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, Map<String, int> plannedMinutesByCategory, Map<String, int> recordedMinutesByCategory, int daysWithPlans, String? bucketingRule, DateTime? deletedAt
});




}
/// @nodoc
class _$WeekRollupEntityCopyWithImpl<$Res>
    implements $WeekRollupEntityCopyWith<$Res> {
  _$WeekRollupEntityCopyWithImpl(this._self, this._then);

  final WeekRollupEntity _self;
  final $Res Function(WeekRollupEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? weekStart = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? plannedMinutesByCategory = null,Object? recordedMinutesByCategory = null,Object? daysWithPlans = null,Object? bucketingRule = freezed,Object? deletedAt = freezed,}) {
  return _then(WeekRollupEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,plannedMinutesByCategory: null == plannedMinutesByCategory ? _self._plannedMinutesByCategory : plannedMinutesByCategory // ignore: cast_nullable_to_non_nullable
as Map<String, int>,recordedMinutesByCategory: null == recordedMinutesByCategory ? _self._recordedMinutesByCategory : recordedMinutesByCategory // ignore: cast_nullable_to_non_nullable
as Map<String, int>,daysWithPlans: null == daysWithPlans ? _self.daysWithPlans : daysWithPlans // ignore: cast_nullable_to_non_nullable
as int,bucketingRule: freezed == bucketingRule ? _self.bucketingRule : bucketingRule // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AttentionRequestEntity implements AgentDomainEntity {
  const AttentionRequestEntity({required this.id, required this.agentId, required this.kind, required this.title, required this.categoryId, required this.requestedMinutes, required this.impact, required this.urgency, required this.energyFit, required  List<AttentionEvidenceRef> evidenceRefs, required this.createdAt, required this.vectorClock, this.scopeKind = AttentionClaimScopeKind.day, this.status = AttentionRequestStatus.pending, this.rangeStart, this.rangeEnd, this.earliestStart, this.latestEnd, this.deadline, this.nextReviewAt, this.targetId, this.targetKind, this.cadence, this.rationale, this.deletedAt,  String? $type}): _evidenceRefs = evidenceRefs,$type = $type ?? 'attentionRequest';
  factory AttentionRequestEntity.fromJson(Map<String, dynamic> json) => _$AttentionRequestEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  AttentionRequestKind kind;
 final  String title;
 final  String categoryId;
 final  int requestedMinutes;
 final  int impact;
 final  int urgency;
 final  AttentionEnergyFit energyFit;
 final  List<AttentionEvidenceRef> _evidenceRefs;
 List<AttentionEvidenceRef> get evidenceRefs {
  if (_evidenceRefs is EqualUnmodifiableListView) return _evidenceRefs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_evidenceRefs);
}

 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@JsonKey() final  AttentionClaimScopeKind scopeKind;
@JsonKey() final  AttentionRequestStatus status;
 final  DateTime? rangeStart;
 final  DateTime? rangeEnd;
 final  DateTime? earliestStart;
 final  DateTime? latestEnd;
 final  DateTime? deadline;
 final  DateTime? nextReviewAt;
 final  String? targetId;
 final  String? targetKind;
 final  String? cadence;
 final  String? rationale;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionRequestEntityCopyWith<AttentionRequestEntity> get copyWith => _$AttentionRequestEntityCopyWithImpl<AttentionRequestEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttentionRequestEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionRequestEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.requestedMinutes, requestedMinutes) || other.requestedMinutes == requestedMinutes)&&(identical(other.impact, impact) || other.impact == impact)&&(identical(other.urgency, urgency) || other.urgency == urgency)&&(identical(other.energyFit, energyFit) || other.energyFit == energyFit)&&const DeepCollectionEquality().equals(other.evidenceRefs, _evidenceRefs)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.scopeKind, scopeKind) || other.scopeKind == scopeKind)&&(identical(other.status, status) || other.status == status)&&(identical(other.rangeStart, rangeStart) || other.rangeStart == rangeStart)&&(identical(other.rangeEnd, rangeEnd) || other.rangeEnd == rangeEnd)&&(identical(other.earliestStart, earliestStart) || other.earliestStart == earliestStart)&&(identical(other.latestEnd, latestEnd) || other.latestEnd == latestEnd)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.nextReviewAt, nextReviewAt) || other.nextReviewAt == nextReviewAt)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.targetKind, targetKind) || other.targetKind == targetKind)&&(identical(other.cadence, cadence) || other.cadence == cadence)&&(identical(other.rationale, rationale) || other.rationale == rationale)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,agentId,kind,title,categoryId,requestedMinutes,impact,urgency,energyFit,const DeepCollectionEquality().hash(_evidenceRefs),createdAt,vectorClock,scopeKind,status,rangeStart,rangeEnd,earliestStart,latestEnd,deadline,nextReviewAt,targetId,targetKind,cadence,rationale,deletedAt]);
}

@override
String toString() {
    return 'AgentDomainEntity.attentionRequest(id: $id, agentId: $agentId, kind: $kind, title: $title, categoryId: $categoryId, requestedMinutes: $requestedMinutes, impact: $impact, urgency: $urgency, energyFit: $energyFit, evidenceRefs: $evidenceRefs, createdAt: $createdAt, vectorClock: $vectorClock, scopeKind: $scopeKind, status: $status, rangeStart: $rangeStart, rangeEnd: $rangeEnd, earliestStart: $earliestStart, latestEnd: $latestEnd, deadline: $deadline, nextReviewAt: $nextReviewAt, targetId: $targetId, targetKind: $targetKind, cadence: $cadence, rationale: $rationale, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AttentionRequestEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AttentionRequestEntityCopyWith(AttentionRequestEntity value, $Res Function(AttentionRequestEntity) _then) = _$AttentionRequestEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, AttentionRequestKind kind, String title, String categoryId, int requestedMinutes, int impact, int urgency, AttentionEnergyFit energyFit, List<AttentionEvidenceRef> evidenceRefs, DateTime createdAt, VectorClock? vectorClock, AttentionClaimScopeKind scopeKind, AttentionRequestStatus status, DateTime? rangeStart, DateTime? rangeEnd, DateTime? earliestStart, DateTime? latestEnd, DateTime? deadline, DateTime? nextReviewAt, String? targetId, String? targetKind, String? cadence, String? rationale, DateTime? deletedAt
});




}
/// @nodoc
class _$AttentionRequestEntityCopyWithImpl<$Res>
    implements $AttentionRequestEntityCopyWith<$Res> {
  _$AttentionRequestEntityCopyWithImpl(this._self, this._then);

  final AttentionRequestEntity _self;
  final $Res Function(AttentionRequestEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? kind = null,Object? title = null,Object? categoryId = null,Object? requestedMinutes = null,Object? impact = null,Object? urgency = null,Object? energyFit = null,Object? evidenceRefs = null,Object? createdAt = null,Object? vectorClock = freezed,Object? scopeKind = null,Object? status = null,Object? rangeStart = freezed,Object? rangeEnd = freezed,Object? earliestStart = freezed,Object? latestEnd = freezed,Object? deadline = freezed,Object? nextReviewAt = freezed,Object? targetId = freezed,Object? targetKind = freezed,Object? cadence = freezed,Object? rationale = freezed,Object? deletedAt = freezed,}) {
  return _then(AttentionRequestEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AttentionRequestKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,requestedMinutes: null == requestedMinutes ? _self.requestedMinutes : requestedMinutes // ignore: cast_nullable_to_non_nullable
as int,impact: null == impact ? _self.impact : impact // ignore: cast_nullable_to_non_nullable
as int,urgency: null == urgency ? _self.urgency : urgency // ignore: cast_nullable_to_non_nullable
as int,energyFit: null == energyFit ? _self.energyFit : energyFit // ignore: cast_nullable_to_non_nullable
as AttentionEnergyFit,evidenceRefs: null == evidenceRefs ? _self._evidenceRefs : evidenceRefs // ignore: cast_nullable_to_non_nullable
as List<AttentionEvidenceRef>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,scopeKind: null == scopeKind ? _self.scopeKind : scopeKind // ignore: cast_nullable_to_non_nullable
as AttentionClaimScopeKind,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttentionRequestStatus,rangeStart: freezed == rangeStart ? _self.rangeStart : rangeStart // ignore: cast_nullable_to_non_nullable
as DateTime?,rangeEnd: freezed == rangeEnd ? _self.rangeEnd : rangeEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,earliestStart: freezed == earliestStart ? _self.earliestStart : earliestStart // ignore: cast_nullable_to_non_nullable
as DateTime?,latestEnd: freezed == latestEnd ? _self.latestEnd : latestEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,nextReviewAt: freezed == nextReviewAt ? _self.nextReviewAt : nextReviewAt // ignore: cast_nullable_to_non_nullable
as DateTime?,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,targetKind: freezed == targetKind ? _self.targetKind : targetKind // ignore: cast_nullable_to_non_nullable
as String?,cadence: freezed == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as String?,rationale: freezed == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AttentionClaimDispositionEntity implements AgentDomainEntity {
  const AttentionClaimDispositionEntity({required this.id, required this.agentId, required this.requestId, required this.status, required this.createdAt, required this.vectorClock, this.awardId, this.planId, this.changeSetId, this.reason, this.nextReviewAt, this.deletedAt,  String? $type}): $type = $type ?? 'attentionClaimDisposition';
  factory AttentionClaimDispositionEntity.fromJson(Map<String, dynamic> json) => _$AttentionClaimDispositionEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String requestId;
 final  AttentionClaimStatus status;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  String? awardId;
 final  String? planId;
 final  String? changeSetId;
 final  String? reason;
 final  DateTime? nextReviewAt;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionClaimDispositionEntityCopyWith<AttentionClaimDispositionEntity> get copyWith => _$AttentionClaimDispositionEntityCopyWithImpl<AttentionClaimDispositionEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttentionClaimDispositionEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionClaimDispositionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.awardId, awardId) || other.awardId == awardId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.changeSetId, changeSetId) || other.changeSetId == changeSetId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.nextReviewAt, nextReviewAt) || other.nextReviewAt == nextReviewAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,requestId,status,createdAt,vectorClock,awardId,planId,changeSetId,reason,nextReviewAt,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.attentionClaimDisposition(id: $id, agentId: $agentId, requestId: $requestId, status: $status, createdAt: $createdAt, vectorClock: $vectorClock, awardId: $awardId, planId: $planId, changeSetId: $changeSetId, reason: $reason, nextReviewAt: $nextReviewAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AttentionClaimDispositionEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AttentionClaimDispositionEntityCopyWith(AttentionClaimDispositionEntity value, $Res Function(AttentionClaimDispositionEntity) _then) = _$AttentionClaimDispositionEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String requestId, AttentionClaimStatus status, DateTime createdAt, VectorClock? vectorClock, String? awardId, String? planId, String? changeSetId, String? reason, DateTime? nextReviewAt, DateTime? deletedAt
});




}
/// @nodoc
class _$AttentionClaimDispositionEntityCopyWithImpl<$Res>
    implements $AttentionClaimDispositionEntityCopyWith<$Res> {
  _$AttentionClaimDispositionEntityCopyWithImpl(this._self, this._then);

  final AttentionClaimDispositionEntity _self;
  final $Res Function(AttentionClaimDispositionEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? requestId = null,Object? status = null,Object? createdAt = null,Object? vectorClock = freezed,Object? awardId = freezed,Object? planId = freezed,Object? changeSetId = freezed,Object? reason = freezed,Object? nextReviewAt = freezed,Object? deletedAt = freezed,}) {
  return _then(AttentionClaimDispositionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttentionClaimStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,awardId: freezed == awardId ? _self.awardId : awardId // ignore: cast_nullable_to_non_nullable
as String?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,changeSetId: freezed == changeSetId ? _self.changeSetId : changeSetId // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,nextReviewAt: freezed == nextReviewAt ? _self.nextReviewAt : nextReviewAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AttentionAwardEntity implements AgentDomainEntity {
  const AttentionAwardEntity({required this.id, required this.agentId, required this.requestId, required this.dayId, required this.planId, required this.blockId, required this.categoryId, required this.title, required this.startTime, required this.endTime, required this.rank, required this.utilityScore, required this.createdAt, required this.vectorClock, this.status = AttentionAwardStatus.proposed, this.taskId, this.rationale, this.deletedAt,  String? $type}): $type = $type ?? 'attentionAward';
  factory AttentionAwardEntity.fromJson(Map<String, dynamic> json) => _$AttentionAwardEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String requestId;
 final  String dayId;
 final  String planId;
 final  String blockId;
 final  String categoryId;
 final  String title;
 final  DateTime startTime;
 final  DateTime endTime;
 final  int rank;
 final  int utilityScore;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@JsonKey() final  AttentionAwardStatus status;
 final  String? taskId;
 final  String? rationale;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionAwardEntityCopyWith<AttentionAwardEntity> get copyWith => _$AttentionAwardEntityCopyWithImpl<AttentionAwardEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttentionAwardEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionAwardEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.blockId, blockId) || other.blockId == blockId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.title, title) || other.title == title)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.utilityScore, utilityScore) || other.utilityScore == utilityScore)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.status, status) || other.status == status)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.rationale, rationale) || other.rationale == rationale)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,requestId,dayId,planId,blockId,categoryId,title,startTime,endTime,rank,utilityScore,createdAt,vectorClock,status,taskId,rationale,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.attentionAward(id: $id, agentId: $agentId, requestId: $requestId, dayId: $dayId, planId: $planId, blockId: $blockId, categoryId: $categoryId, title: $title, startTime: $startTime, endTime: $endTime, rank: $rank, utilityScore: $utilityScore, createdAt: $createdAt, vectorClock: $vectorClock, status: $status, taskId: $taskId, rationale: $rationale, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AttentionAwardEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AttentionAwardEntityCopyWith(AttentionAwardEntity value, $Res Function(AttentionAwardEntity) _then) = _$AttentionAwardEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String requestId, String dayId, String planId, String blockId, String categoryId, String title, DateTime startTime, DateTime endTime, int rank, int utilityScore, DateTime createdAt, VectorClock? vectorClock, AttentionAwardStatus status, String? taskId, String? rationale, DateTime? deletedAt
});




}
/// @nodoc
class _$AttentionAwardEntityCopyWithImpl<$Res>
    implements $AttentionAwardEntityCopyWith<$Res> {
  _$AttentionAwardEntityCopyWithImpl(this._self, this._then);

  final AttentionAwardEntity _self;
  final $Res Function(AttentionAwardEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? requestId = null,Object? dayId = null,Object? planId = null,Object? blockId = null,Object? categoryId = null,Object? title = null,Object? startTime = null,Object? endTime = null,Object? rank = null,Object? utilityScore = null,Object? createdAt = null,Object? vectorClock = freezed,Object? status = null,Object? taskId = freezed,Object? rationale = freezed,Object? deletedAt = freezed,}) {
  return _then(AttentionAwardEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,dayId: null == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,blockId: null == blockId ? _self.blockId : blockId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,utilityScore: null == utilityScore ? _self.utilityScore : utilityScore // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttentionAwardStatus,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,rationale: freezed == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class StandingAgreementEntity implements AgentDomainEntity {
  const StandingAgreementEntity({required this.id, required this.agentId, required this.title, required this.scope, required this.cadence, required this.createdAt, required this.updatedAt, required this.vectorClock, this.status = StandingAgreementStatus.active, this.enforcement = StandingAgreementEnforcement.target, this.approvalMode = StandingAgreementApprovalMode.ask, this.categoryId, this.targetId, this.targetKind, this.customScope, this.customCadence, this.minCount, this.maxCount, this.minMinutes, this.maxMinutes, this.preferredSessionMinutes, this.canPreempt = false, this.priority = 0,  List<String> preemptibleCategoryIds = const [],  List<String> protectedCategoryIds = const [],  List<AttentionEvidenceRef> evidenceRefs = const [], this.activeFrom, this.activeUntil, this.rationale, this.deletedAt,  String? $type}): _preemptibleCategoryIds = preemptibleCategoryIds,_protectedCategoryIds = protectedCategoryIds,_evidenceRefs = evidenceRefs,$type = $type ?? 'standingAgreement';
  factory StandingAgreementEntity.fromJson(Map<String, dynamic> json) => _$StandingAgreementEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String title;
 final  StandingAgreementScope scope;
 final  StandingAgreementCadence cadence;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@JsonKey() final  StandingAgreementStatus status;
@JsonKey() final  StandingAgreementEnforcement enforcement;
@JsonKey() final  StandingAgreementApprovalMode approvalMode;
 final  String? categoryId;
 final  String? targetId;
 final  String? targetKind;
 final  String? customScope;
 final  String? customCadence;
 final  int? minCount;
 final  int? maxCount;
 final  int? minMinutes;
 final  int? maxMinutes;
 final  int? preferredSessionMinutes;
@JsonKey() final  bool canPreempt;
@JsonKey() final  int priority;
 final  List<String> _preemptibleCategoryIds;
@JsonKey() List<String> get preemptibleCategoryIds {
  if (_preemptibleCategoryIds is EqualUnmodifiableListView) return _preemptibleCategoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_preemptibleCategoryIds);
}

 final  List<String> _protectedCategoryIds;
@JsonKey() List<String> get protectedCategoryIds {
  if (_protectedCategoryIds is EqualUnmodifiableListView) return _protectedCategoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_protectedCategoryIds);
}

 final  List<AttentionEvidenceRef> _evidenceRefs;
@JsonKey() List<AttentionEvidenceRef> get evidenceRefs {
  if (_evidenceRefs is EqualUnmodifiableListView) return _evidenceRefs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_evidenceRefs);
}

 final  DateTime? activeFrom;
 final  DateTime? activeUntil;
 final  String? rationale;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StandingAgreementEntityCopyWith<StandingAgreementEntity> get copyWith => _$StandingAgreementEntityCopyWithImpl<StandingAgreementEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StandingAgreementEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StandingAgreementEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.title, title) || other.title == title)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.cadence, cadence) || other.cadence == cadence)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.status, status) || other.status == status)&&(identical(other.enforcement, enforcement) || other.enforcement == enforcement)&&(identical(other.approvalMode, approvalMode) || other.approvalMode == approvalMode)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.targetKind, targetKind) || other.targetKind == targetKind)&&(identical(other.customScope, customScope) || other.customScope == customScope)&&(identical(other.customCadence, customCadence) || other.customCadence == customCadence)&&(identical(other.minCount, minCount) || other.minCount == minCount)&&(identical(other.maxCount, maxCount) || other.maxCount == maxCount)&&(identical(other.minMinutes, minMinutes) || other.minMinutes == minMinutes)&&(identical(other.maxMinutes, maxMinutes) || other.maxMinutes == maxMinutes)&&(identical(other.preferredSessionMinutes, preferredSessionMinutes) || other.preferredSessionMinutes == preferredSessionMinutes)&&(identical(other.canPreempt, canPreempt) || other.canPreempt == canPreempt)&&(identical(other.priority, priority) || other.priority == priority)&&const DeepCollectionEquality().equals(other.preemptibleCategoryIds, _preemptibleCategoryIds)&&const DeepCollectionEquality().equals(other.protectedCategoryIds, _protectedCategoryIds)&&const DeepCollectionEquality().equals(other.evidenceRefs, _evidenceRefs)&&(identical(other.activeFrom, activeFrom) || other.activeFrom == activeFrom)&&(identical(other.activeUntil, activeUntil) || other.activeUntil == activeUntil)&&(identical(other.rationale, rationale) || other.rationale == rationale)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,agentId,title,scope,cadence,createdAt,updatedAt,vectorClock,status,enforcement,approvalMode,categoryId,targetId,targetKind,customScope,customCadence,minCount,maxCount,minMinutes,maxMinutes,preferredSessionMinutes,canPreempt,priority,const DeepCollectionEquality().hash(_preemptibleCategoryIds),const DeepCollectionEquality().hash(_protectedCategoryIds),const DeepCollectionEquality().hash(_evidenceRefs),activeFrom,activeUntil,rationale,deletedAt]);
}

@override
String toString() {
    return 'AgentDomainEntity.standingAgreement(id: $id, agentId: $agentId, title: $title, scope: $scope, cadence: $cadence, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, status: $status, enforcement: $enforcement, approvalMode: $approvalMode, categoryId: $categoryId, targetId: $targetId, targetKind: $targetKind, customScope: $customScope, customCadence: $customCadence, minCount: $minCount, maxCount: $maxCount, minMinutes: $minMinutes, maxMinutes: $maxMinutes, preferredSessionMinutes: $preferredSessionMinutes, canPreempt: $canPreempt, priority: $priority, preemptibleCategoryIds: $preemptibleCategoryIds, protectedCategoryIds: $protectedCategoryIds, evidenceRefs: $evidenceRefs, activeFrom: $activeFrom, activeUntil: $activeUntil, rationale: $rationale, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $StandingAgreementEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $StandingAgreementEntityCopyWith(StandingAgreementEntity value, $Res Function(StandingAgreementEntity) _then) = _$StandingAgreementEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String title, StandingAgreementScope scope, StandingAgreementCadence cadence, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, StandingAgreementStatus status, StandingAgreementEnforcement enforcement, StandingAgreementApprovalMode approvalMode, String? categoryId, String? targetId, String? targetKind, String? customScope, String? customCadence, int? minCount, int? maxCount, int? minMinutes, int? maxMinutes, int? preferredSessionMinutes, bool canPreempt, int priority, List<String> preemptibleCategoryIds, List<String> protectedCategoryIds, List<AttentionEvidenceRef> evidenceRefs, DateTime? activeFrom, DateTime? activeUntil, String? rationale, DateTime? deletedAt
});




}
/// @nodoc
class _$StandingAgreementEntityCopyWithImpl<$Res>
    implements $StandingAgreementEntityCopyWith<$Res> {
  _$StandingAgreementEntityCopyWithImpl(this._self, this._then);

  final StandingAgreementEntity _self;
  final $Res Function(StandingAgreementEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? title = null,Object? scope = null,Object? cadence = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? status = null,Object? enforcement = null,Object? approvalMode = null,Object? categoryId = freezed,Object? targetId = freezed,Object? targetKind = freezed,Object? customScope = freezed,Object? customCadence = freezed,Object? minCount = freezed,Object? maxCount = freezed,Object? minMinutes = freezed,Object? maxMinutes = freezed,Object? preferredSessionMinutes = freezed,Object? canPreempt = null,Object? priority = null,Object? preemptibleCategoryIds = null,Object? protectedCategoryIds = null,Object? evidenceRefs = null,Object? activeFrom = freezed,Object? activeUntil = freezed,Object? rationale = freezed,Object? deletedAt = freezed,}) {
  return _then(StandingAgreementEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as StandingAgreementScope,cadence: null == cadence ? _self.cadence : cadence // ignore: cast_nullable_to_non_nullable
as StandingAgreementCadence,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StandingAgreementStatus,enforcement: null == enforcement ? _self.enforcement : enforcement // ignore: cast_nullable_to_non_nullable
as StandingAgreementEnforcement,approvalMode: null == approvalMode ? _self.approvalMode : approvalMode // ignore: cast_nullable_to_non_nullable
as StandingAgreementApprovalMode,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,targetKind: freezed == targetKind ? _self.targetKind : targetKind // ignore: cast_nullable_to_non_nullable
as String?,customScope: freezed == customScope ? _self.customScope : customScope // ignore: cast_nullable_to_non_nullable
as String?,customCadence: freezed == customCadence ? _self.customCadence : customCadence // ignore: cast_nullable_to_non_nullable
as String?,minCount: freezed == minCount ? _self.minCount : minCount // ignore: cast_nullable_to_non_nullable
as int?,maxCount: freezed == maxCount ? _self.maxCount : maxCount // ignore: cast_nullable_to_non_nullable
as int?,minMinutes: freezed == minMinutes ? _self.minMinutes : minMinutes // ignore: cast_nullable_to_non_nullable
as int?,maxMinutes: freezed == maxMinutes ? _self.maxMinutes : maxMinutes // ignore: cast_nullable_to_non_nullable
as int?,preferredSessionMinutes: freezed == preferredSessionMinutes ? _self.preferredSessionMinutes : preferredSessionMinutes // ignore: cast_nullable_to_non_nullable
as int?,canPreempt: null == canPreempt ? _self.canPreempt : canPreempt // ignore: cast_nullable_to_non_nullable
as bool,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,preemptibleCategoryIds: null == preemptibleCategoryIds ? _self._preemptibleCategoryIds : preemptibleCategoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,protectedCategoryIds: null == protectedCategoryIds ? _self._protectedCategoryIds : protectedCategoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,evidenceRefs: null == evidenceRefs ? _self._evidenceRefs : evidenceRefs // ignore: cast_nullable_to_non_nullable
as List<AttentionEvidenceRef>,activeFrom: freezed == activeFrom ? _self.activeFrom : activeFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,activeUntil: freezed == activeUntil ? _self.activeUntil : activeUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,rationale: freezed == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AgentTemplateEntity implements AgentDomainEntity {
  const AgentTemplateEntity({required this.id, required this.agentId, required this.displayName, required this.kind, required this.modelId, required  Set<String> categoryIds, required this.createdAt, required this.updatedAt, required this.vectorClock, this.profileId, this.deletedAt,  String? $type}): _categoryIds = categoryIds,$type = $type ?? 'agentTemplate';
  factory AgentTemplateEntity.fromJson(Map<String, dynamic> json) => _$AgentTemplateEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String displayName;
 final  AgentTemplateKind kind;
 final  String modelId;
 final  Set<String> _categoryIds;
 Set<String> get categoryIds {
  if (_categoryIds is EqualUnmodifiableSetView) return _categoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_categoryIds);
}

 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  String? profileId;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentTemplateEntityCopyWith<AgentTemplateEntity> get copyWith => _$AgentTemplateEntityCopyWithImpl<AgentTemplateEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentTemplateEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentTemplateEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&const DeepCollectionEquality().equals(other.categoryIds, _categoryIds)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,displayName,kind,modelId,const DeepCollectionEquality().hash(_categoryIds),createdAt,updatedAt,vectorClock,profileId,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.agentTemplate(id: $id, agentId: $agentId, displayName: $displayName, kind: $kind, modelId: $modelId, categoryIds: $categoryIds, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, profileId: $profileId, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentTemplateEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentTemplateEntityCopyWith(AgentTemplateEntity value, $Res Function(AgentTemplateEntity) _then) = _$AgentTemplateEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String displayName, AgentTemplateKind kind, String modelId, Set<String> categoryIds, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String? profileId, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentTemplateEntityCopyWithImpl<$Res>
    implements $AgentTemplateEntityCopyWith<$Res> {
  _$AgentTemplateEntityCopyWithImpl(this._self, this._then);

  final AgentTemplateEntity _self;
  final $Res Function(AgentTemplateEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? displayName = null,Object? kind = null,Object? modelId = null,Object? categoryIds = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? profileId = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentTemplateEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AgentTemplateKind,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String,categoryIds: null == categoryIds ? _self._categoryIds : categoryIds // ignore: cast_nullable_to_non_nullable
as Set<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AgentTemplateVersionEntity implements AgentDomainEntity {
  const AgentTemplateVersionEntity({required this.id, required this.agentId, required this.version, required this.status, required this.directives, required this.authoredBy, required this.createdAt, required this.vectorClock, this.generalDirective = '', this.reportDirective = '', this.modelId, this.profileId, this.deletedAt,  String? $type}): $type = $type ?? 'agentTemplateVersion';
  factory AgentTemplateVersionEntity.fromJson(Map<String, dynamic> json) => _$AgentTemplateVersionEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  int version;
 final  AgentTemplateVersionStatus status;
 final  String directives;
 final  String authoredBy;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
/// The agent's mission: persona, available tools, and overall objective.
@JsonKey() final  String generalDirective;
/// How the agent should structure its output report.
@JsonKey() final  String reportDirective;
/// The model ID configured on the template when this version was created.
 final  String? modelId;
/// The profile ID configured on the template when this version was created.
 final  String? profileId;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentTemplateVersionEntityCopyWith<AgentTemplateVersionEntity> get copyWith => _$AgentTemplateVersionEntityCopyWithImpl<AgentTemplateVersionEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentTemplateVersionEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentTemplateVersionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.directives, directives) || other.directives == directives)&&(identical(other.authoredBy, authoredBy) || other.authoredBy == authoredBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.generalDirective, generalDirective) || other.generalDirective == generalDirective)&&(identical(other.reportDirective, reportDirective) || other.reportDirective == reportDirective)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,version,status,directives,authoredBy,createdAt,vectorClock,generalDirective,reportDirective,modelId,profileId,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.agentTemplateVersion(id: $id, agentId: $agentId, version: $version, status: $status, directives: $directives, authoredBy: $authoredBy, createdAt: $createdAt, vectorClock: $vectorClock, generalDirective: $generalDirective, reportDirective: $reportDirective, modelId: $modelId, profileId: $profileId, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentTemplateVersionEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentTemplateVersionEntityCopyWith(AgentTemplateVersionEntity value, $Res Function(AgentTemplateVersionEntity) _then) = _$AgentTemplateVersionEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, int version, AgentTemplateVersionStatus status, String directives, String authoredBy, DateTime createdAt, VectorClock? vectorClock, String generalDirective, String reportDirective, String? modelId, String? profileId, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentTemplateVersionEntityCopyWithImpl<$Res>
    implements $AgentTemplateVersionEntityCopyWith<$Res> {
  _$AgentTemplateVersionEntityCopyWithImpl(this._self, this._then);

  final AgentTemplateVersionEntity _self;
  final $Res Function(AgentTemplateVersionEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? version = null,Object? status = null,Object? directives = null,Object? authoredBy = null,Object? createdAt = null,Object? vectorClock = freezed,Object? generalDirective = null,Object? reportDirective = null,Object? modelId = freezed,Object? profileId = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentTemplateVersionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentTemplateVersionStatus,directives: null == directives ? _self.directives : directives // ignore: cast_nullable_to_non_nullable
as String,authoredBy: null == authoredBy ? _self.authoredBy : authoredBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,generalDirective: null == generalDirective ? _self.generalDirective : generalDirective // ignore: cast_nullable_to_non_nullable
as String,reportDirective: null == reportDirective ? _self.reportDirective : reportDirective // ignore: cast_nullable_to_non_nullable
as String,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String?,profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AgentTemplateHeadEntity implements AgentDomainEntity {
  const AgentTemplateHeadEntity({required this.id, required this.agentId, required this.versionId, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentTemplateHead';
  factory AgentTemplateHeadEntity.fromJson(Map<String, dynamic> json) => _$AgentTemplateHeadEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String versionId;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentTemplateHeadEntityCopyWith<AgentTemplateHeadEntity> get copyWith => _$AgentTemplateHeadEntityCopyWithImpl<AgentTemplateHeadEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentTemplateHeadEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentTemplateHeadEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,versionId,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.agentTemplateHead(id: $id, agentId: $agentId, versionId: $versionId, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentTemplateHeadEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentTemplateHeadEntityCopyWith(AgentTemplateHeadEntity value, $Res Function(AgentTemplateHeadEntity) _then) = _$AgentTemplateHeadEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String versionId, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentTemplateHeadEntityCopyWithImpl<$Res>
    implements $AgentTemplateHeadEntityCopyWith<$Res> {
  _$AgentTemplateHeadEntityCopyWithImpl(this._self, this._then);

  final AgentTemplateHeadEntity _self;
  final $Res Function(AgentTemplateHeadEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? versionId = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentTemplateHeadEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class EvolutionSessionEntity implements AgentDomainEntity {
  const EvolutionSessionEntity({required this.id, required this.agentId, required this.templateId, required this.sessionNumber, required this.status, required this.createdAt, required this.updatedAt, required this.vectorClock, this.proposedVersionId, this.proposedSoulVersionId, this.feedbackSummary, this.userRating, this.completedAt, this.deletedAt,  String? $type}): $type = $type ?? 'evolutionSession';
  factory EvolutionSessionEntity.fromJson(Map<String, dynamic> json) => _$EvolutionSessionEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String templateId;
 final  int sessionNumber;
 final  EvolutionSessionStatus status;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  String? proposedVersionId;
 final  String? proposedSoulVersionId;
 final  String? feedbackSummary;
 final  double? userRating;
 final  DateTime? completedAt;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EvolutionSessionEntityCopyWith<EvolutionSessionEntity> get copyWith => _$EvolutionSessionEntityCopyWithImpl<EvolutionSessionEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EvolutionSessionEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EvolutionSessionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.sessionNumber, sessionNumber) || other.sessionNumber == sessionNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.proposedVersionId, proposedVersionId) || other.proposedVersionId == proposedVersionId)&&(identical(other.proposedSoulVersionId, proposedSoulVersionId) || other.proposedSoulVersionId == proposedSoulVersionId)&&(identical(other.feedbackSummary, feedbackSummary) || other.feedbackSummary == feedbackSummary)&&(identical(other.userRating, userRating) || other.userRating == userRating)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,templateId,sessionNumber,status,createdAt,updatedAt,vectorClock,proposedVersionId,proposedSoulVersionId,feedbackSummary,userRating,completedAt,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.evolutionSession(id: $id, agentId: $agentId, templateId: $templateId, sessionNumber: $sessionNumber, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, proposedVersionId: $proposedVersionId, proposedSoulVersionId: $proposedSoulVersionId, feedbackSummary: $feedbackSummary, userRating: $userRating, completedAt: $completedAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $EvolutionSessionEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $EvolutionSessionEntityCopyWith(EvolutionSessionEntity value, $Res Function(EvolutionSessionEntity) _then) = _$EvolutionSessionEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String templateId, int sessionNumber, EvolutionSessionStatus status, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String? proposedVersionId, String? proposedSoulVersionId, String? feedbackSummary, double? userRating, DateTime? completedAt, DateTime? deletedAt
});




}
/// @nodoc
class _$EvolutionSessionEntityCopyWithImpl<$Res>
    implements $EvolutionSessionEntityCopyWith<$Res> {
  _$EvolutionSessionEntityCopyWithImpl(this._self, this._then);

  final EvolutionSessionEntity _self;
  final $Res Function(EvolutionSessionEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? templateId = null,Object? sessionNumber = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? proposedVersionId = freezed,Object? proposedSoulVersionId = freezed,Object? feedbackSummary = freezed,Object? userRating = freezed,Object? completedAt = freezed,Object? deletedAt = freezed,}) {
  return _then(EvolutionSessionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,sessionNumber: null == sessionNumber ? _self.sessionNumber : sessionNumber // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EvolutionSessionStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,proposedVersionId: freezed == proposedVersionId ? _self.proposedVersionId : proposedVersionId // ignore: cast_nullable_to_non_nullable
as String?,proposedSoulVersionId: freezed == proposedSoulVersionId ? _self.proposedSoulVersionId : proposedSoulVersionId // ignore: cast_nullable_to_non_nullable
as String?,feedbackSummary: freezed == feedbackSummary ? _self.feedbackSummary : feedbackSummary // ignore: cast_nullable_to_non_nullable
as String?,userRating: freezed == userRating ? _self.userRating : userRating // ignore: cast_nullable_to_non_nullable
as double?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class EvolutionSessionRecapEntity implements AgentDomainEntity {
  const EvolutionSessionRecapEntity({required this.id, required this.agentId, required this.sessionId, required this.createdAt, required this.vectorClock, required this.tldr, required this.recapMarkdown,  Map<String, int> categoryRatings = const {},  List<Map<String, String>> transcript = const <Map<String, String>>[], this.approvedChangeSummary, this.deletedAt,  String? $type}): _categoryRatings = categoryRatings,_transcript = transcript,$type = $type ?? 'evolutionSessionRecap';
  factory EvolutionSessionRecapEntity.fromJson(Map<String, dynamic> json) => _$EvolutionSessionRecapEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String sessionId;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  String tldr;
 final  String recapMarkdown;
 final  Map<String, int> _categoryRatings;
@JsonKey() Map<String, int> get categoryRatings {
  if (_categoryRatings is EqualUnmodifiableMapView) return _categoryRatings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_categoryRatings);
}

 final  List<Map<String, String>> _transcript;
@JsonKey() List<Map<String, String>> get transcript {
  if (_transcript is EqualUnmodifiableListView) return _transcript;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transcript);
}

 final  String? approvedChangeSummary;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EvolutionSessionRecapEntityCopyWith<EvolutionSessionRecapEntity> get copyWith => _$EvolutionSessionRecapEntityCopyWithImpl<EvolutionSessionRecapEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EvolutionSessionRecapEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EvolutionSessionRecapEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.tldr, tldr) || other.tldr == tldr)&&(identical(other.recapMarkdown, recapMarkdown) || other.recapMarkdown == recapMarkdown)&&const DeepCollectionEquality().equals(other.categoryRatings, _categoryRatings)&&const DeepCollectionEquality().equals(other.transcript, _transcript)&&(identical(other.approvedChangeSummary, approvedChangeSummary) || other.approvedChangeSummary == approvedChangeSummary)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,sessionId,createdAt,vectorClock,tldr,recapMarkdown,const DeepCollectionEquality().hash(_categoryRatings),const DeepCollectionEquality().hash(_transcript),approvedChangeSummary,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.evolutionSessionRecap(id: $id, agentId: $agentId, sessionId: $sessionId, createdAt: $createdAt, vectorClock: $vectorClock, tldr: $tldr, recapMarkdown: $recapMarkdown, categoryRatings: $categoryRatings, transcript: $transcript, approvedChangeSummary: $approvedChangeSummary, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $EvolutionSessionRecapEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $EvolutionSessionRecapEntityCopyWith(EvolutionSessionRecapEntity value, $Res Function(EvolutionSessionRecapEntity) _then) = _$EvolutionSessionRecapEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String sessionId, DateTime createdAt, VectorClock? vectorClock, String tldr, String recapMarkdown, Map<String, int> categoryRatings, List<Map<String, String>> transcript, String? approvedChangeSummary, DateTime? deletedAt
});




}
/// @nodoc
class _$EvolutionSessionRecapEntityCopyWithImpl<$Res>
    implements $EvolutionSessionRecapEntityCopyWith<$Res> {
  _$EvolutionSessionRecapEntityCopyWithImpl(this._self, this._then);

  final EvolutionSessionRecapEntity _self;
  final $Res Function(EvolutionSessionRecapEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? sessionId = null,Object? createdAt = null,Object? vectorClock = freezed,Object? tldr = null,Object? recapMarkdown = null,Object? categoryRatings = null,Object? transcript = null,Object? approvedChangeSummary = freezed,Object? deletedAt = freezed,}) {
  return _then(EvolutionSessionRecapEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,tldr: null == tldr ? _self.tldr : tldr // ignore: cast_nullable_to_non_nullable
as String,recapMarkdown: null == recapMarkdown ? _self.recapMarkdown : recapMarkdown // ignore: cast_nullable_to_non_nullable
as String,categoryRatings: null == categoryRatings ? _self._categoryRatings : categoryRatings // ignore: cast_nullable_to_non_nullable
as Map<String, int>,transcript: null == transcript ? _self._transcript : transcript // ignore: cast_nullable_to_non_nullable
as List<Map<String, String>>,approvedChangeSummary: freezed == approvedChangeSummary ? _self.approvedChangeSummary : approvedChangeSummary // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class EvolutionNoteEntity implements AgentDomainEntity {
  const EvolutionNoteEntity({required this.id, required this.agentId, required this.sessionId, required this.kind, required this.createdAt, required this.vectorClock, required this.content, this.deletedAt,  String? $type}): $type = $type ?? 'evolutionNote';
  factory EvolutionNoteEntity.fromJson(Map<String, dynamic> json) => _$EvolutionNoteEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String sessionId;
 final  EvolutionNoteKind kind;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  String content;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EvolutionNoteEntityCopyWith<EvolutionNoteEntity> get copyWith => _$EvolutionNoteEntityCopyWithImpl<EvolutionNoteEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EvolutionNoteEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EvolutionNoteEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.content, content) || other.content == content)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,sessionId,kind,createdAt,vectorClock,content,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.evolutionNote(id: $id, agentId: $agentId, sessionId: $sessionId, kind: $kind, createdAt: $createdAt, vectorClock: $vectorClock, content: $content, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $EvolutionNoteEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $EvolutionNoteEntityCopyWith(EvolutionNoteEntity value, $Res Function(EvolutionNoteEntity) _then) = _$EvolutionNoteEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String sessionId, EvolutionNoteKind kind, DateTime createdAt, VectorClock? vectorClock, String content, DateTime? deletedAt
});




}
/// @nodoc
class _$EvolutionNoteEntityCopyWithImpl<$Res>
    implements $EvolutionNoteEntityCopyWith<$Res> {
  _$EvolutionNoteEntityCopyWithImpl(this._self, this._then);

  final EvolutionNoteEntity _self;
  final $Res Function(EvolutionNoteEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? sessionId = null,Object? kind = null,Object? createdAt = null,Object? vectorClock = freezed,Object? content = null,Object? deletedAt = freezed,}) {
  return _then(EvolutionNoteEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EvolutionNoteKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ChangeSetEntity implements AgentDomainEntity {
  const ChangeSetEntity({required this.id, required this.agentId, required this.taskId, required this.threadId, required this.runKey, required this.status, required  List<ChangeItem> items, required this.createdAt, required this.vectorClock, this.resolvedAt, this.deletedAt,  String? $type}): _items = items,$type = $type ?? 'changeSet';
  factory ChangeSetEntity.fromJson(Map<String, dynamic> json) => _$ChangeSetEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String taskId;
 final  String threadId;
 final  String runKey;
 final  ChangeSetStatus status;
 final  List<ChangeItem> _items;
 List<ChangeItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  DateTime? resolvedAt;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeSetEntityCopyWith<ChangeSetEntity> get copyWith => _$ChangeSetEntityCopyWithImpl<ChangeSetEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChangeSetEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeSetEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.runKey, runKey) || other.runKey == runKey)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,taskId,threadId,runKey,status,const DeepCollectionEquality().hash(_items),createdAt,vectorClock,resolvedAt,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.changeSet(id: $id, agentId: $agentId, taskId: $taskId, threadId: $threadId, runKey: $runKey, status: $status, items: $items, createdAt: $createdAt, vectorClock: $vectorClock, resolvedAt: $resolvedAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ChangeSetEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $ChangeSetEntityCopyWith(ChangeSetEntity value, $Res Function(ChangeSetEntity) _then) = _$ChangeSetEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String taskId, String threadId, String runKey, ChangeSetStatus status, List<ChangeItem> items, DateTime createdAt, VectorClock? vectorClock, DateTime? resolvedAt, DateTime? deletedAt
});




}
/// @nodoc
class _$ChangeSetEntityCopyWithImpl<$Res>
    implements $ChangeSetEntityCopyWith<$Res> {
  _$ChangeSetEntityCopyWithImpl(this._self, this._then);

  final ChangeSetEntity _self;
  final $Res Function(ChangeSetEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? taskId = null,Object? threadId = null,Object? runKey = null,Object? status = null,Object? items = null,Object? createdAt = null,Object? vectorClock = freezed,Object? resolvedAt = freezed,Object? deletedAt = freezed,}) {
  return _then(ChangeSetEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,threadId: null == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String,runKey: null == runKey ? _self.runKey : runKey // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChangeSetStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ChangeItem>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ChangeDecisionEntity implements AgentDomainEntity {
  const ChangeDecisionEntity({required this.id, required this.agentId, required this.changeSetId, required this.itemIndex, required this.toolName, required this.verdict, required this.createdAt, required this.vectorClock, this.actor = DecisionActor.user, this.taskId, this.rejectionReason, this.retractionReason, this.humanSummary,  Map<String, dynamic>? args, this.deletedAt,  String? $type}): _args = args,$type = $type ?? 'changeDecision';
  factory ChangeDecisionEntity.fromJson(Map<String, dynamic> json) => _$ChangeDecisionEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String changeSetId;
 final  int itemIndex;
 final  String toolName;
 final  ChangeDecisionVerdict verdict;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
/// Who recorded this decision. Defaults to [DecisionActor.user] so
/// pre-existing rows (which did not store this field) deserialize as
/// user decisions — which is what they all were before the agent
/// gained the ability to retract its own proposals.
@JsonKey() final  DecisionActor actor;
 final  String? taskId;
/// Free-text reason a *user* supplied when rejecting a proposal.
/// Only populated when `verdict` is `ChangeDecisionVerdict.rejected`
/// and `actor` is `DecisionActor.user`. Kept separate from
/// `retractionReason` so feedback-extraction heuristics that treat
/// this text as a user signal are not polluted by agent self-talk.
 final  String? rejectionReason;
/// Free-text reason the *agent* supplied when retracting its own
/// proposal. Only populated when `verdict` is
/// `ChangeDecisionVerdict.retracted` and `actor` is
/// `DecisionActor.agent`.
 final  String? retractionReason;
/// Human-readable summary of the change item (e.g., 'Check off: "Buy
/// milk"'). Stored at decision time so the agent can see *what* was
/// confirmed or rejected, not just the tool name.
 final  String? humanSummary;
/// The original tool-call arguments, stored so that rejection fingerprints
/// can be reconstructed even after the parent change set is resolved.
 final  Map<String, dynamic>? _args;
/// The original tool-call arguments, stored so that rejection fingerprints
/// can be reconstructed even after the parent change set is resolved.
 Map<String, dynamic>? get args {
  final value = _args;
  if (value == null) return null;
  if (_args is EqualUnmodifiableMapView) return _args;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeDecisionEntityCopyWith<ChangeDecisionEntity> get copyWith => _$ChangeDecisionEntityCopyWithImpl<ChangeDecisionEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChangeDecisionEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeDecisionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.changeSetId, changeSetId) || other.changeSetId == changeSetId)&&(identical(other.itemIndex, itemIndex) || other.itemIndex == itemIndex)&&(identical(other.toolName, toolName) || other.toolName == toolName)&&(identical(other.verdict, verdict) || other.verdict == verdict)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.actor, actor) || other.actor == actor)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.retractionReason, retractionReason) || other.retractionReason == retractionReason)&&(identical(other.humanSummary, humanSummary) || other.humanSummary == humanSummary)&&const DeepCollectionEquality().equals(other.args, _args)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,changeSetId,itemIndex,toolName,verdict,createdAt,vectorClock,actor,taskId,rejectionReason,retractionReason,humanSummary,const DeepCollectionEquality().hash(_args),deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.changeDecision(id: $id, agentId: $agentId, changeSetId: $changeSetId, itemIndex: $itemIndex, toolName: $toolName, verdict: $verdict, createdAt: $createdAt, vectorClock: $vectorClock, actor: $actor, taskId: $taskId, rejectionReason: $rejectionReason, retractionReason: $retractionReason, humanSummary: $humanSummary, args: $args, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ChangeDecisionEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $ChangeDecisionEntityCopyWith(ChangeDecisionEntity value, $Res Function(ChangeDecisionEntity) _then) = _$ChangeDecisionEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String changeSetId, int itemIndex, String toolName, ChangeDecisionVerdict verdict, DateTime createdAt, VectorClock? vectorClock, DecisionActor actor, String? taskId, String? rejectionReason, String? retractionReason, String? humanSummary, Map<String, dynamic>? args, DateTime? deletedAt
});




}
/// @nodoc
class _$ChangeDecisionEntityCopyWithImpl<$Res>
    implements $ChangeDecisionEntityCopyWith<$Res> {
  _$ChangeDecisionEntityCopyWithImpl(this._self, this._then);

  final ChangeDecisionEntity _self;
  final $Res Function(ChangeDecisionEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? changeSetId = null,Object? itemIndex = null,Object? toolName = null,Object? verdict = null,Object? createdAt = null,Object? vectorClock = freezed,Object? actor = null,Object? taskId = freezed,Object? rejectionReason = freezed,Object? retractionReason = freezed,Object? humanSummary = freezed,Object? args = freezed,Object? deletedAt = freezed,}) {
  return _then(ChangeDecisionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,changeSetId: null == changeSetId ? _self.changeSetId : changeSetId // ignore: cast_nullable_to_non_nullable
as String,itemIndex: null == itemIndex ? _self.itemIndex : itemIndex // ignore: cast_nullable_to_non_nullable
as int,toolName: null == toolName ? _self.toolName : toolName // ignore: cast_nullable_to_non_nullable
as String,verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as ChangeDecisionVerdict,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,actor: null == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as DecisionActor,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,retractionReason: freezed == retractionReason ? _self.retractionReason : retractionReason // ignore: cast_nullable_to_non_nullable
as String?,humanSummary: freezed == humanSummary ? _self.humanSummary : humanSummary // ignore: cast_nullable_to_non_nullable
as String?,args: freezed == args ? _self._args : args // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ProjectRecommendationRunEntity implements AgentDomainEntity {
  const ProjectRecommendationRunEntity({required this.id, required this.agentId, required this.projectId, required  List<String> recommendationIds, required this.createdAt, required this.vectorClock, this.deletedAt,  String? $type}): _recommendationIds = recommendationIds,$type = $type ?? 'projectRecommendationRun';
  factory ProjectRecommendationRunEntity.fromJson(Map<String, dynamic> json) => _$ProjectRecommendationRunEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String projectId;
 final  List<String> _recommendationIds;
 List<String> get recommendationIds {
  if (_recommendationIds is EqualUnmodifiableListView) return _recommendationIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recommendationIds);
}

 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectRecommendationRunEntityCopyWith<ProjectRecommendationRunEntity> get copyWith => _$ProjectRecommendationRunEntityCopyWithImpl<ProjectRecommendationRunEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectRecommendationRunEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectRecommendationRunEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&const DeepCollectionEquality().equals(other.recommendationIds, _recommendationIds)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,projectId,const DeepCollectionEquality().hash(_recommendationIds),createdAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.projectRecommendationRun(id: $id, agentId: $agentId, projectId: $projectId, recommendationIds: $recommendationIds, createdAt: $createdAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ProjectRecommendationRunEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $ProjectRecommendationRunEntityCopyWith(ProjectRecommendationRunEntity value, $Res Function(ProjectRecommendationRunEntity) _then) = _$ProjectRecommendationRunEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String projectId, List<String> recommendationIds, DateTime createdAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$ProjectRecommendationRunEntityCopyWithImpl<$Res>
    implements $ProjectRecommendationRunEntityCopyWith<$Res> {
  _$ProjectRecommendationRunEntityCopyWithImpl(this._self, this._then);

  final ProjectRecommendationRunEntity _self;
  final $Res Function(ProjectRecommendationRunEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? projectId = null,Object? recommendationIds = null,Object? createdAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(ProjectRecommendationRunEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,recommendationIds: null == recommendationIds ? _self._recommendationIds : recommendationIds // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ProjectRecommendationEntity implements AgentDomainEntity {
  const ProjectRecommendationEntity({required this.id, required this.agentId, required this.projectId, required this.title, required this.position, required this.status, required this.createdAt, required this.updatedAt, required this.vectorClock, this.sourceRunId, this.sourceChangeSetId, this.sourceDecisionId, this.rationale, this.priority, this.createdTaskId, this.resolvedAt, this.dismissedAt, this.supersededAt, this.deletedAt,  String? $type}): $type = $type ?? 'projectRecommendation';
  factory ProjectRecommendationEntity.fromJson(Map<String, dynamic> json) => _$ProjectRecommendationEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String projectId;
 final  String title;
 final  int position;
 final  ProjectRecommendationStatus status;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  String? sourceRunId;
 final  String? sourceChangeSetId;
 final  String? sourceDecisionId;
 final  String? rationale;
 final  String? priority;
/// The project-linked task created from this step, once "Add task"
/// succeeded. Lets the detail surface link a resolved step to its task
/// and undo the creation while the step is still current.
 final  String? createdTaskId;
 final  DateTime? resolvedAt;
 final  DateTime? dismissedAt;
 final  DateTime? supersededAt;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectRecommendationEntityCopyWith<ProjectRecommendationEntity> get copyWith => _$ProjectRecommendationEntityCopyWithImpl<ProjectRecommendationEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectRecommendationEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectRecommendationEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.title, title) || other.title == title)&&(identical(other.position, position) || other.position == position)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.sourceRunId, sourceRunId) || other.sourceRunId == sourceRunId)&&(identical(other.sourceChangeSetId, sourceChangeSetId) || other.sourceChangeSetId == sourceChangeSetId)&&(identical(other.sourceDecisionId, sourceDecisionId) || other.sourceDecisionId == sourceDecisionId)&&(identical(other.rationale, rationale) || other.rationale == rationale)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.createdTaskId, createdTaskId) || other.createdTaskId == createdTaskId)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.dismissedAt, dismissedAt) || other.dismissedAt == dismissedAt)&&(identical(other.supersededAt, supersededAt) || other.supersededAt == supersededAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,agentId,projectId,title,position,status,createdAt,updatedAt,vectorClock,sourceRunId,sourceChangeSetId,sourceDecisionId,rationale,priority,createdTaskId,resolvedAt,dismissedAt,supersededAt,deletedAt]);
}

@override
String toString() {
    return 'AgentDomainEntity.projectRecommendation(id: $id, agentId: $agentId, projectId: $projectId, title: $title, position: $position, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, sourceRunId: $sourceRunId, sourceChangeSetId: $sourceChangeSetId, sourceDecisionId: $sourceDecisionId, rationale: $rationale, priority: $priority, createdTaskId: $createdTaskId, resolvedAt: $resolvedAt, dismissedAt: $dismissedAt, supersededAt: $supersededAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ProjectRecommendationEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $ProjectRecommendationEntityCopyWith(ProjectRecommendationEntity value, $Res Function(ProjectRecommendationEntity) _then) = _$ProjectRecommendationEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String projectId, String title, int position, ProjectRecommendationStatus status, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String? sourceRunId, String? sourceChangeSetId, String? sourceDecisionId, String? rationale, String? priority, String? createdTaskId, DateTime? resolvedAt, DateTime? dismissedAt, DateTime? supersededAt, DateTime? deletedAt
});




}
/// @nodoc
class _$ProjectRecommendationEntityCopyWithImpl<$Res>
    implements $ProjectRecommendationEntityCopyWith<$Res> {
  _$ProjectRecommendationEntityCopyWithImpl(this._self, this._then);

  final ProjectRecommendationEntity _self;
  final $Res Function(ProjectRecommendationEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? projectId = null,Object? title = null,Object? position = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? sourceRunId = freezed,Object? sourceChangeSetId = freezed,Object? sourceDecisionId = freezed,Object? rationale = freezed,Object? priority = freezed,Object? createdTaskId = freezed,Object? resolvedAt = freezed,Object? dismissedAt = freezed,Object? supersededAt = freezed,Object? deletedAt = freezed,}) {
  return _then(ProjectRecommendationEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectRecommendationStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,sourceRunId: freezed == sourceRunId ? _self.sourceRunId : sourceRunId // ignore: cast_nullable_to_non_nullable
as String?,sourceChangeSetId: freezed == sourceChangeSetId ? _self.sourceChangeSetId : sourceChangeSetId // ignore: cast_nullable_to_non_nullable
as String?,sourceDecisionId: freezed == sourceDecisionId ? _self.sourceDecisionId : sourceDecisionId // ignore: cast_nullable_to_non_nullable
as String?,rationale: freezed == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as String?,createdTaskId: freezed == createdTaskId ? _self.createdTaskId : createdTaskId // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dismissedAt: freezed == dismissedAt ? _self.dismissedAt : dismissedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,supersededAt: freezed == supersededAt ? _self.supersededAt : supersededAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class WakeTokenUsageEntity implements AgentDomainEntity {
  const WakeTokenUsageEntity({required this.id, required this.agentId, required this.runKey, required this.threadId, required this.modelId, required this.createdAt, required this.vectorClock, this.templateId, this.templateVersionId, this.soulDocumentId, this.soulDocumentVersionId, this.inputTokens, this.outputTokens, this.thoughtsTokens, this.cachedInputTokens, this.deletedAt,  String? $type}): $type = $type ?? 'wakeTokenUsage';
  factory WakeTokenUsageEntity.fromJson(Map<String, dynamic> json) => _$WakeTokenUsageEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String runKey;
 final  String threadId;
 final  String modelId;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
 final  String? templateId;
 final  String? templateVersionId;
 final  String? soulDocumentId;
 final  String? soulDocumentVersionId;
 final  int? inputTokens;
 final  int? outputTokens;
 final  int? thoughtsTokens;
 final  int? cachedInputTokens;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WakeTokenUsageEntityCopyWith<WakeTokenUsageEntity> get copyWith => _$WakeTokenUsageEntityCopyWithImpl<WakeTokenUsageEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WakeTokenUsageEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WakeTokenUsageEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.runKey, runKey) || other.runKey == runKey)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.templateVersionId, templateVersionId) || other.templateVersionId == templateVersionId)&&(identical(other.soulDocumentId, soulDocumentId) || other.soulDocumentId == soulDocumentId)&&(identical(other.soulDocumentVersionId, soulDocumentVersionId) || other.soulDocumentVersionId == soulDocumentVersionId)&&(identical(other.inputTokens, inputTokens) || other.inputTokens == inputTokens)&&(identical(other.outputTokens, outputTokens) || other.outputTokens == outputTokens)&&(identical(other.thoughtsTokens, thoughtsTokens) || other.thoughtsTokens == thoughtsTokens)&&(identical(other.cachedInputTokens, cachedInputTokens) || other.cachedInputTokens == cachedInputTokens)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,runKey,threadId,modelId,createdAt,vectorClock,templateId,templateVersionId,soulDocumentId,soulDocumentVersionId,inputTokens,outputTokens,thoughtsTokens,cachedInputTokens,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.wakeTokenUsage(id: $id, agentId: $agentId, runKey: $runKey, threadId: $threadId, modelId: $modelId, createdAt: $createdAt, vectorClock: $vectorClock, templateId: $templateId, templateVersionId: $templateVersionId, soulDocumentId: $soulDocumentId, soulDocumentVersionId: $soulDocumentVersionId, inputTokens: $inputTokens, outputTokens: $outputTokens, thoughtsTokens: $thoughtsTokens, cachedInputTokens: $cachedInputTokens, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $WakeTokenUsageEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $WakeTokenUsageEntityCopyWith(WakeTokenUsageEntity value, $Res Function(WakeTokenUsageEntity) _then) = _$WakeTokenUsageEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String runKey, String threadId, String modelId, DateTime createdAt, VectorClock? vectorClock, String? templateId, String? templateVersionId, String? soulDocumentId, String? soulDocumentVersionId, int? inputTokens, int? outputTokens, int? thoughtsTokens, int? cachedInputTokens, DateTime? deletedAt
});




}
/// @nodoc
class _$WakeTokenUsageEntityCopyWithImpl<$Res>
    implements $WakeTokenUsageEntityCopyWith<$Res> {
  _$WakeTokenUsageEntityCopyWithImpl(this._self, this._then);

  final WakeTokenUsageEntity _self;
  final $Res Function(WakeTokenUsageEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? runKey = null,Object? threadId = null,Object? modelId = null,Object? createdAt = null,Object? vectorClock = freezed,Object? templateId = freezed,Object? templateVersionId = freezed,Object? soulDocumentId = freezed,Object? soulDocumentVersionId = freezed,Object? inputTokens = freezed,Object? outputTokens = freezed,Object? thoughtsTokens = freezed,Object? cachedInputTokens = freezed,Object? deletedAt = freezed,}) {
  return _then(WakeTokenUsageEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,runKey: null == runKey ? _self.runKey : runKey // ignore: cast_nullable_to_non_nullable
as String,threadId: null == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,templateId: freezed == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String?,templateVersionId: freezed == templateVersionId ? _self.templateVersionId : templateVersionId // ignore: cast_nullable_to_non_nullable
as String?,soulDocumentId: freezed == soulDocumentId ? _self.soulDocumentId : soulDocumentId // ignore: cast_nullable_to_non_nullable
as String?,soulDocumentVersionId: freezed == soulDocumentVersionId ? _self.soulDocumentVersionId : soulDocumentVersionId // ignore: cast_nullable_to_non_nullable
as String?,inputTokens: freezed == inputTokens ? _self.inputTokens : inputTokens // ignore: cast_nullable_to_non_nullable
as int?,outputTokens: freezed == outputTokens ? _self.outputTokens : outputTokens // ignore: cast_nullable_to_non_nullable
as int?,thoughtsTokens: freezed == thoughtsTokens ? _self.thoughtsTokens : thoughtsTokens // ignore: cast_nullable_to_non_nullable
as int?,cachedInputTokens: freezed == cachedInputTokens ? _self.cachedInputTokens : cachedInputTokens // ignore: cast_nullable_to_non_nullable
as int?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SoulDocumentEntity implements AgentDomainEntity {
  const SoulDocumentEntity({required this.id, required this.agentId, required this.displayName, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'soulDocument';
  factory SoulDocumentEntity.fromJson(Map<String, dynamic> json) => _$SoulDocumentEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String displayName;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoulDocumentEntityCopyWith<SoulDocumentEntity> get copyWith => _$SoulDocumentEntityCopyWithImpl<SoulDocumentEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoulDocumentEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SoulDocumentEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,displayName,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.soulDocument(id: $id, agentId: $agentId, displayName: $displayName, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $SoulDocumentEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $SoulDocumentEntityCopyWith(SoulDocumentEntity value, $Res Function(SoulDocumentEntity) _then) = _$SoulDocumentEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String displayName, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$SoulDocumentEntityCopyWithImpl<$Res>
    implements $SoulDocumentEntityCopyWith<$Res> {
  _$SoulDocumentEntityCopyWithImpl(this._self, this._then);

  final SoulDocumentEntity _self;
  final $Res Function(SoulDocumentEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? displayName = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(SoulDocumentEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SoulDocumentVersionEntity implements AgentDomainEntity {
  const SoulDocumentVersionEntity({required this.id, required this.agentId, required this.version, required this.status, required this.authoredBy, required this.createdAt, required this.vectorClock, required this.voiceDirective, this.toneBounds = '', this.coachingStyle = '', this.antiSycophancyPolicy = '', this.sourceSessionId, this.diffFromVersionId, this.deletedAt,  String? $type}): $type = $type ?? 'soulDocumentVersion';
  factory SoulDocumentVersionEntity.fromJson(Map<String, dynamic> json) => _$SoulDocumentVersionEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  int version;
 final  SoulDocumentVersionStatus status;
 final  String authoredBy;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
/// Core personality: tone, warmth, humor, style, communication patterns.
 final  String voiceDirective;
/// Guardrails on voice — what the personality must never do.
@JsonKey() final  String toneBounds;
/// How the personality coaches, mentors, and motivates the user.
@JsonKey() final  String coachingStyle;
/// Directness contract — when to push back vs. comply.
@JsonKey() final  String antiSycophancyPolicy;
/// Evolution session that produced this version, if any.
 final  String? sourceSessionId;
/// Parent version for diff tracking.
 final  String? diffFromVersionId;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoulDocumentVersionEntityCopyWith<SoulDocumentVersionEntity> get copyWith => _$SoulDocumentVersionEntityCopyWithImpl<SoulDocumentVersionEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoulDocumentVersionEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SoulDocumentVersionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.authoredBy, authoredBy) || other.authoredBy == authoredBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.voiceDirective, voiceDirective) || other.voiceDirective == voiceDirective)&&(identical(other.toneBounds, toneBounds) || other.toneBounds == toneBounds)&&(identical(other.coachingStyle, coachingStyle) || other.coachingStyle == coachingStyle)&&(identical(other.antiSycophancyPolicy, antiSycophancyPolicy) || other.antiSycophancyPolicy == antiSycophancyPolicy)&&(identical(other.sourceSessionId, sourceSessionId) || other.sourceSessionId == sourceSessionId)&&(identical(other.diffFromVersionId, diffFromVersionId) || other.diffFromVersionId == diffFromVersionId)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,version,status,authoredBy,createdAt,vectorClock,voiceDirective,toneBounds,coachingStyle,antiSycophancyPolicy,sourceSessionId,diffFromVersionId,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.soulDocumentVersion(id: $id, agentId: $agentId, version: $version, status: $status, authoredBy: $authoredBy, createdAt: $createdAt, vectorClock: $vectorClock, voiceDirective: $voiceDirective, toneBounds: $toneBounds, coachingStyle: $coachingStyle, antiSycophancyPolicy: $antiSycophancyPolicy, sourceSessionId: $sourceSessionId, diffFromVersionId: $diffFromVersionId, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $SoulDocumentVersionEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $SoulDocumentVersionEntityCopyWith(SoulDocumentVersionEntity value, $Res Function(SoulDocumentVersionEntity) _then) = _$SoulDocumentVersionEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, int version, SoulDocumentVersionStatus status, String authoredBy, DateTime createdAt, VectorClock? vectorClock, String voiceDirective, String toneBounds, String coachingStyle, String antiSycophancyPolicy, String? sourceSessionId, String? diffFromVersionId, DateTime? deletedAt
});




}
/// @nodoc
class _$SoulDocumentVersionEntityCopyWithImpl<$Res>
    implements $SoulDocumentVersionEntityCopyWith<$Res> {
  _$SoulDocumentVersionEntityCopyWithImpl(this._self, this._then);

  final SoulDocumentVersionEntity _self;
  final $Res Function(SoulDocumentVersionEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? version = null,Object? status = null,Object? authoredBy = null,Object? createdAt = null,Object? vectorClock = freezed,Object? voiceDirective = null,Object? toneBounds = null,Object? coachingStyle = null,Object? antiSycophancyPolicy = null,Object? sourceSessionId = freezed,Object? diffFromVersionId = freezed,Object? deletedAt = freezed,}) {
  return _then(SoulDocumentVersionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SoulDocumentVersionStatus,authoredBy: null == authoredBy ? _self.authoredBy : authoredBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,voiceDirective: null == voiceDirective ? _self.voiceDirective : voiceDirective // ignore: cast_nullable_to_non_nullable
as String,toneBounds: null == toneBounds ? _self.toneBounds : toneBounds // ignore: cast_nullable_to_non_nullable
as String,coachingStyle: null == coachingStyle ? _self.coachingStyle : coachingStyle // ignore: cast_nullable_to_non_nullable
as String,antiSycophancyPolicy: null == antiSycophancyPolicy ? _self.antiSycophancyPolicy : antiSycophancyPolicy // ignore: cast_nullable_to_non_nullable
as String,sourceSessionId: freezed == sourceSessionId ? _self.sourceSessionId : sourceSessionId // ignore: cast_nullable_to_non_nullable
as String?,diffFromVersionId: freezed == diffFromVersionId ? _self.diffFromVersionId : diffFromVersionId // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SoulDocumentHeadEntity implements AgentDomainEntity {
  const SoulDocumentHeadEntity({required this.id, required this.agentId, required this.versionId, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'soulDocumentHead';
  factory SoulDocumentHeadEntity.fromJson(Map<String, dynamic> json) => _$SoulDocumentHeadEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String versionId;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoulDocumentHeadEntityCopyWith<SoulDocumentHeadEntity> get copyWith => _$SoulDocumentHeadEntityCopyWithImpl<SoulDocumentHeadEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoulDocumentHeadEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SoulDocumentHeadEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,versionId,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.soulDocumentHead(id: $id, agentId: $agentId, versionId: $versionId, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $SoulDocumentHeadEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $SoulDocumentHeadEntityCopyWith(SoulDocumentHeadEntity value, $Res Function(SoulDocumentHeadEntity) _then) = _$SoulDocumentHeadEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String versionId, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$SoulDocumentHeadEntityCopyWithImpl<$Res>
    implements $SoulDocumentHeadEntityCopyWith<$Res> {
  _$SoulDocumentHeadEntityCopyWithImpl(this._self, this._then);

  final SoulDocumentHeadEntity _self;
  final $Res Function(SoulDocumentHeadEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? versionId = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(SoulDocumentHeadEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class GoalSpecVersionEntity implements AgentDomainEntity {
  const GoalSpecVersionEntity({required this.id, required this.agentId, required this.version, required this.status, required this.authoredBy, required this.title, required this.statement, required this.criteria, required this.createdAt, required this.vectorClock, this.sourceSessionId, this.diffFromVersionId, this.startDate, this.targetDate, this.rationale, this.checkInsAreSubstance, this.deletedAt,  String? $type}): $type = $type ?? 'goalSpecVersion';
  factory GoalSpecVersionEntity.fromJson(Map<String, dynamic> json) => _$GoalSpecVersionEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  int version;
 final  GoalSpecVersionStatus status;
 final  String authoredBy;
 final  String title;
/// The speakable form: "Average 10,000 steps a day over a rolling week."
 final  String statement;
 final  GoalCriterion criteria;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
/// Conversation that produced an agent-proposed revision.
 final  String? sourceSessionId;
/// Parent version for diff rendering in the revision ChangeSet.
 final  String? diffFromVersionId;
 final  DateTime? startDate;
/// Optional deadline; once passed, track policy says achieved/offTrack.
 final  DateTime? targetDate;
 final  String? rationale;
 final  bool? checkInsAreSubstance;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalSpecVersionEntityCopyWith<GoalSpecVersionEntity> get copyWith => _$GoalSpecVersionEntityCopyWithImpl<GoalSpecVersionEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalSpecVersionEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalSpecVersionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.authoredBy, authoredBy) || other.authoredBy == authoredBy)&&(identical(other.title, title) || other.title == title)&&(identical(other.statement, statement) || other.statement == statement)&&(identical(other.criteria, criteria) || other.criteria == criteria)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.sourceSessionId, sourceSessionId) || other.sourceSessionId == sourceSessionId)&&(identical(other.diffFromVersionId, diffFromVersionId) || other.diffFromVersionId == diffFromVersionId)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.targetDate, targetDate) || other.targetDate == targetDate)&&(identical(other.rationale, rationale) || other.rationale == rationale)&&(identical(other.checkInsAreSubstance, checkInsAreSubstance) || other.checkInsAreSubstance == checkInsAreSubstance)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,version,status,authoredBy,title,statement,criteria,createdAt,vectorClock,sourceSessionId,diffFromVersionId,startDate,targetDate,rationale,checkInsAreSubstance,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.goalSpecVersion(id: $id, agentId: $agentId, version: $version, status: $status, authoredBy: $authoredBy, title: $title, statement: $statement, criteria: $criteria, createdAt: $createdAt, vectorClock: $vectorClock, sourceSessionId: $sourceSessionId, diffFromVersionId: $diffFromVersionId, startDate: $startDate, targetDate: $targetDate, rationale: $rationale, checkInsAreSubstance: $checkInsAreSubstance, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $GoalSpecVersionEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $GoalSpecVersionEntityCopyWith(GoalSpecVersionEntity value, $Res Function(GoalSpecVersionEntity) _then) = _$GoalSpecVersionEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, int version, GoalSpecVersionStatus status, String authoredBy, String title, String statement, GoalCriterion criteria, DateTime createdAt, VectorClock? vectorClock, String? sourceSessionId, String? diffFromVersionId, DateTime? startDate, DateTime? targetDate, String? rationale, bool? checkInsAreSubstance, DateTime? deletedAt
});


$GoalCriterionCopyWith<$Res> get criteria;

}
/// @nodoc
class _$GoalSpecVersionEntityCopyWithImpl<$Res>
    implements $GoalSpecVersionEntityCopyWith<$Res> {
  _$GoalSpecVersionEntityCopyWithImpl(this._self, this._then);

  final GoalSpecVersionEntity _self;
  final $Res Function(GoalSpecVersionEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? version = null,Object? status = null,Object? authoredBy = null,Object? title = null,Object? statement = null,Object? criteria = null,Object? createdAt = null,Object? vectorClock = freezed,Object? sourceSessionId = freezed,Object? diffFromVersionId = freezed,Object? startDate = freezed,Object? targetDate = freezed,Object? rationale = freezed,Object? checkInsAreSubstance = freezed,Object? deletedAt = freezed,}) {
  return _then(GoalSpecVersionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GoalSpecVersionStatus,authoredBy: null == authoredBy ? _self.authoredBy : authoredBy // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,statement: null == statement ? _self.statement : statement // ignore: cast_nullable_to_non_nullable
as String,criteria: null == criteria ? _self.criteria : criteria // ignore: cast_nullable_to_non_nullable
as GoalCriterion,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,sourceSessionId: freezed == sourceSessionId ? _self.sourceSessionId : sourceSessionId // ignore: cast_nullable_to_non_nullable
as String?,diffFromVersionId: freezed == diffFromVersionId ? _self.diffFromVersionId : diffFromVersionId // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,targetDate: freezed == targetDate ? _self.targetDate : targetDate // ignore: cast_nullable_to_non_nullable
as DateTime?,rationale: freezed == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String?,checkInsAreSubstance: freezed == checkInsAreSubstance ? _self.checkInsAreSubstance : checkInsAreSubstance // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GoalCriterionCopyWith<$Res> get criteria {
  
  return $GoalCriterionCopyWith<$Res>(_self.criteria, (value) {
    return _then(_self.copyWith(criteria: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class GoalSpecHeadEntity implements AgentDomainEntity {
  const GoalSpecHeadEntity({required this.id, required this.agentId, required this.versionId, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'goalSpecHead';
  factory GoalSpecHeadEntity.fromJson(Map<String, dynamic> json) => _$GoalSpecHeadEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String versionId;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalSpecHeadEntityCopyWith<GoalSpecHeadEntity> get copyWith => _$GoalSpecHeadEntityCopyWithImpl<GoalSpecHeadEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalSpecHeadEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalSpecHeadEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,versionId,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.goalSpecHead(id: $id, agentId: $agentId, versionId: $versionId, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $GoalSpecHeadEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $GoalSpecHeadEntityCopyWith(GoalSpecHeadEntity value, $Res Function(GoalSpecHeadEntity) _then) = _$GoalSpecHeadEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String versionId, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$GoalSpecHeadEntityCopyWithImpl<$Res>
    implements $GoalSpecHeadEntityCopyWith<$Res> {
  _$GoalSpecHeadEntityCopyWithImpl(this._self, this._then);

  final GoalSpecHeadEntity _self;
  final $Res Function(GoalSpecHeadEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? versionId = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(GoalSpecHeadEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class GoalProgressEntity implements AgentDomainEntity {
  const GoalProgressEntity({required this.id, required this.agentId, required this.periodKey, required this.trackStatus, required this.attainment, required this.dataCoverage, required this.satisfied, required this.specVersionId, required this.createdAt, required this.updatedAt, required this.vectorClock,  List<GoalCriterionProgress> criterionResults = const <GoalCriterionProgress>[], this.paceFeasible, this.shortTermAttainment, this.deficit, this.buffer, this.deletedAt,  String? $type}): _criterionResults = criterionResults,$type = $type ?? 'goalProgress';
  factory GoalProgressEntity.fromJson(Map<String, dynamic> json) => _$GoalProgressEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  String periodKey;
 final  GoalTrackStatus trackStatus;
 final  double attainment;
 final  double dataCoverage;
 final  bool satisfied;
 final  String specVersionId;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  List<GoalCriterionProgress> _criterionResults;
@JsonKey() List<GoalCriterionProgress> get criterionResults {
  if (_criterionResults is EqualUnmodifiableListView) return _criterionResults;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_criterionResults);
}

 final  bool? paceFeasible;
 final  double? shortTermAttainment;
 final  int? deficit;
 final  int? buffer;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalProgressEntityCopyWith<GoalProgressEntity> get copyWith => _$GoalProgressEntityCopyWithImpl<GoalProgressEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalProgressEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalProgressEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.periodKey, periodKey) || other.periodKey == periodKey)&&(identical(other.trackStatus, trackStatus) || other.trackStatus == trackStatus)&&(identical(other.attainment, attainment) || other.attainment == attainment)&&(identical(other.dataCoverage, dataCoverage) || other.dataCoverage == dataCoverage)&&(identical(other.satisfied, satisfied) || other.satisfied == satisfied)&&(identical(other.specVersionId, specVersionId) || other.specVersionId == specVersionId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&const DeepCollectionEquality().equals(other.criterionResults, _criterionResults)&&(identical(other.paceFeasible, paceFeasible) || other.paceFeasible == paceFeasible)&&(identical(other.shortTermAttainment, shortTermAttainment) || other.shortTermAttainment == shortTermAttainment)&&(identical(other.deficit, deficit) || other.deficit == deficit)&&(identical(other.buffer, buffer) || other.buffer == buffer)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,periodKey,trackStatus,attainment,dataCoverage,satisfied,specVersionId,createdAt,updatedAt,vectorClock,const DeepCollectionEquality().hash(_criterionResults),paceFeasible,shortTermAttainment,deficit,buffer,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.goalProgress(id: $id, agentId: $agentId, periodKey: $periodKey, trackStatus: $trackStatus, attainment: $attainment, dataCoverage: $dataCoverage, satisfied: $satisfied, specVersionId: $specVersionId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, criterionResults: $criterionResults, paceFeasible: $paceFeasible, shortTermAttainment: $shortTermAttainment, deficit: $deficit, buffer: $buffer, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $GoalProgressEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $GoalProgressEntityCopyWith(GoalProgressEntity value, $Res Function(GoalProgressEntity) _then) = _$GoalProgressEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String periodKey, GoalTrackStatus trackStatus, double attainment, double dataCoverage, bool satisfied, String specVersionId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, List<GoalCriterionProgress> criterionResults, bool? paceFeasible, double? shortTermAttainment, int? deficit, int? buffer, DateTime? deletedAt
});




}
/// @nodoc
class _$GoalProgressEntityCopyWithImpl<$Res>
    implements $GoalProgressEntityCopyWith<$Res> {
  _$GoalProgressEntityCopyWithImpl(this._self, this._then);

  final GoalProgressEntity _self;
  final $Res Function(GoalProgressEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? periodKey = null,Object? trackStatus = null,Object? attainment = null,Object? dataCoverage = null,Object? satisfied = null,Object? specVersionId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? criterionResults = null,Object? paceFeasible = freezed,Object? shortTermAttainment = freezed,Object? deficit = freezed,Object? buffer = freezed,Object? deletedAt = freezed,}) {
  return _then(GoalProgressEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,trackStatus: null == trackStatus ? _self.trackStatus : trackStatus // ignore: cast_nullable_to_non_nullable
as GoalTrackStatus,attainment: null == attainment ? _self.attainment : attainment // ignore: cast_nullable_to_non_nullable
as double,dataCoverage: null == dataCoverage ? _self.dataCoverage : dataCoverage // ignore: cast_nullable_to_non_nullable
as double,satisfied: null == satisfied ? _self.satisfied : satisfied // ignore: cast_nullable_to_non_nullable
as bool,specVersionId: null == specVersionId ? _self.specVersionId : specVersionId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,criterionResults: null == criterionResults ? _self._criterionResults : criterionResults // ignore: cast_nullable_to_non_nullable
as List<GoalCriterionProgress>,paceFeasible: freezed == paceFeasible ? _self.paceFeasible : paceFeasible // ignore: cast_nullable_to_non_nullable
as bool?,shortTermAttainment: freezed == shortTermAttainment ? _self.shortTermAttainment : shortTermAttainment // ignore: cast_nullable_to_non_nullable
as double?,deficit: freezed == deficit ? _self.deficit : deficit // ignore: cast_nullable_to_non_nullable
as int?,buffer: freezed == buffer ? _self.buffer : buffer // ignore: cast_nullable_to_non_nullable
as int?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class GoalNudgeEntity implements AgentDomainEntity {
  const GoalNudgeEntity({required this.id, required this.agentId, required this.status, required this.brief, required this.briefDigest, required this.createdAt, required this.updatedAt, required this.vectorClock, this.runKey, this.threadId, this.triggerProgressId, this.reasonSummary, this.staleAt, this.activatedAt, this.dismissedAt, this.retiredAt, this.expiredAt, this.supersededAt, this.snoozedUntil, this.lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory = const <NudgeSnooze>[], this.dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory = const <NudgeDayDismissal>[], this.activationCount = 1,  List<NudgeRating> ratings = const <NudgeRating>[], @JsonKey(name: 'totalVisibleMsByHost') this.totalVisibleMs = const GCounter.empty(), @JsonKey(name: 'impressionCountByHost') this.impressionCount = const GCounter.empty(), this.firstShownAt, this.lastShownAt,  Map<String, String> provenance = const <String, String>{}, this.deletedAt,  String? $type}): _snoozeHistory = snoozeHistory,_dismissalHistory = dismissalHistory,_ratings = ratings,_provenance = provenance,$type = $type ?? 'goalNudge';
  factory GoalNudgeEntity.fromJson(Map<String, dynamic> json) => _$GoalNudgeEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  NudgeStatus status;
 final  NudgeBrief brief;
 final  String briefDigest;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
/// Wake provenance (the DayPlanEntity precedent).
 final  String? runKey;
 final  String? threadId;
/// The `goalProgress` row that justified this ad.
 final  String? triggerProgressId;
 final  String? reasonSummary;
/// How long this ad may claim to be current; goal-relevant events pull
/// it forward (staleness is a contract, not a hope).
 final  DateTime? staleAt;
 final  DateTime? activatedAt;
 final  DateTime? dismissedAt;
 final  DateTime? retiredAt;
 final  DateTime? expiredAt;
 final  DateTime? supersededAt;
/// Temporary visibility state. Snoozes keep the activation active and
/// preserve their append-only interaction history so future agent wakes
/// can learn which local times users repeatedly defer and request.
 final  DateTime? snoozedUntil;
 final  NudgeBannerSnoozeDuration? lastSnoozeDuration;
 final  List<NudgeSnooze> _snoozeHistory;
@JsonKey() List<NudgeSnooze> get snoozeHistory {
  if (_snoozeHistory is EqualUnmodifiableListView) return _snoozeHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_snoozeHistory);
}

/// The latest "not today" choice. The banner remains active and becomes
/// visible again when this instant is no longer on the reading device's
/// local calendar day.
 final  DateTime? dismissedForDayAt;
/// Append-only day-dismissal evidence. Current visibility reads the latest
/// day-dismissal instant above; future timing analysis reads this history.
 final  List<NudgeDayDismissal> _dismissalHistory;
/// Append-only day-dismissal evidence. Current visibility reads the latest
/// day-dismissal instant above; future timing analysis reads this history.
@JsonKey() List<NudgeDayDismissal> get dismissalHistory {
  if (_dismissalHistory is EqualUnmodifiableListView) return _dismissalHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dismissalHistory);
}

/// How many times this ad has been activated (1-based; a reuse
/// re-entry increments it). Rating prompts key off this: one outcome
/// per activation in the ratings history.
@JsonKey() final  int activationCount;
/// Rating-prompt outcomes, one per rated-or-skipped activation
/// (append-only; never overwritten).
 final  List<NudgeRating> _ratings;
/// Rating-prompt outcomes, one per rated-or-skipped activation
/// (append-only; never overwritten).
@JsonKey() List<NudgeRating> get ratings {
  if (_ratings is EqualUnmodifiableListView) return _ratings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ratings);
}

/// Accumulated visible milliseconds, per host — grow-only counters so
/// concurrent exposure on two devices can merge by element-wise max
/// instead of losing one side to whole-row LWW (`.value` is the total).
/// The concurrent-merge rule itself lands with the first producer
/// (PR 5), before anything writes these rows.
@JsonKey(name: 'totalVisibleMsByHost') final  GCounter totalVisibleMs;
@JsonKey(name: 'impressionCountByHost') final  GCounter impressionCount;
 final  DateTime? firstShownAt;
 final  DateTime? lastShownAt;
/// Pipeline outcomes (verification verdict, generator model, …).
 final  Map<String, String> _provenance;
/// Pipeline outcomes (verification verdict, generator model, …).
@JsonKey() Map<String, String> get provenance {
  if (_provenance is EqualUnmodifiableMapView) return _provenance;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_provenance);
}

@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalNudgeEntityCopyWith<GoalNudgeEntity> get copyWith => _$GoalNudgeEntityCopyWithImpl<GoalNudgeEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalNudgeEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalNudgeEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.status, status) || other.status == status)&&(identical(other.brief, brief) || other.brief == brief)&&(identical(other.briefDigest, briefDigest) || other.briefDigest == briefDigest)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.runKey, runKey) || other.runKey == runKey)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.triggerProgressId, triggerProgressId) || other.triggerProgressId == triggerProgressId)&&(identical(other.reasonSummary, reasonSummary) || other.reasonSummary == reasonSummary)&&(identical(other.staleAt, staleAt) || other.staleAt == staleAt)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.dismissedAt, dismissedAt) || other.dismissedAt == dismissedAt)&&(identical(other.retiredAt, retiredAt) || other.retiredAt == retiredAt)&&(identical(other.expiredAt, expiredAt) || other.expiredAt == expiredAt)&&(identical(other.supersededAt, supersededAt) || other.supersededAt == supersededAt)&&(identical(other.snoozedUntil, snoozedUntil) || other.snoozedUntil == snoozedUntil)&&(identical(other.lastSnoozeDuration, lastSnoozeDuration) || other.lastSnoozeDuration == lastSnoozeDuration)&&const DeepCollectionEquality().equals(other.snoozeHistory, _snoozeHistory)&&(identical(other.dismissedForDayAt, dismissedForDayAt) || other.dismissedForDayAt == dismissedForDayAt)&&const DeepCollectionEquality().equals(other.dismissalHistory, _dismissalHistory)&&(identical(other.activationCount, activationCount) || other.activationCount == activationCount)&&const DeepCollectionEquality().equals(other.ratings, _ratings)&&(identical(other.totalVisibleMs, totalVisibleMs) || other.totalVisibleMs == totalVisibleMs)&&(identical(other.impressionCount, impressionCount) || other.impressionCount == impressionCount)&&(identical(other.firstShownAt, firstShownAt) || other.firstShownAt == firstShownAt)&&(identical(other.lastShownAt, lastShownAt) || other.lastShownAt == lastShownAt)&&const DeepCollectionEquality().equals(other.provenance, _provenance)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,agentId,status,brief,briefDigest,createdAt,updatedAt,vectorClock,runKey,threadId,triggerProgressId,reasonSummary,staleAt,activatedAt,dismissedAt,retiredAt,expiredAt,supersededAt,snoozedUntil,lastSnoozeDuration,const DeepCollectionEquality().hash(_snoozeHistory),dismissedForDayAt,const DeepCollectionEquality().hash(_dismissalHistory),activationCount,const DeepCollectionEquality().hash(_ratings),totalVisibleMs,impressionCount,firstShownAt,lastShownAt,const DeepCollectionEquality().hash(_provenance),deletedAt]);
}

@override
String toString() {
    return 'AgentDomainEntity.goalNudge(id: $id, agentId: $agentId, status: $status, brief: $brief, briefDigest: $briefDigest, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, runKey: $runKey, threadId: $threadId, triggerProgressId: $triggerProgressId, reasonSummary: $reasonSummary, staleAt: $staleAt, activatedAt: $activatedAt, dismissedAt: $dismissedAt, retiredAt: $retiredAt, expiredAt: $expiredAt, supersededAt: $supersededAt, snoozedUntil: $snoozedUntil, lastSnoozeDuration: $lastSnoozeDuration, snoozeHistory: $snoozeHistory, dismissedForDayAt: $dismissedForDayAt, dismissalHistory: $dismissalHistory, activationCount: $activationCount, ratings: $ratings, totalVisibleMs: $totalVisibleMs, impressionCount: $impressionCount, firstShownAt: $firstShownAt, lastShownAt: $lastShownAt, provenance: $provenance, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $GoalNudgeEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $GoalNudgeEntityCopyWith(GoalNudgeEntity value, $Res Function(GoalNudgeEntity) _then) = _$GoalNudgeEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, NudgeStatus status, NudgeBrief brief, String briefDigest, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String? runKey, String? threadId, String? triggerProgressId, String? reasonSummary, DateTime? staleAt, DateTime? activatedAt, DateTime? dismissedAt, DateTime? retiredAt, DateTime? expiredAt, DateTime? supersededAt, DateTime? snoozedUntil, NudgeBannerSnoozeDuration? lastSnoozeDuration, List<NudgeSnooze> snoozeHistory, DateTime? dismissedForDayAt, List<NudgeDayDismissal> dismissalHistory, int activationCount, List<NudgeRating> ratings,@JsonKey(name: 'totalVisibleMsByHost') GCounter totalVisibleMs,@JsonKey(name: 'impressionCountByHost') GCounter impressionCount, DateTime? firstShownAt, DateTime? lastShownAt, Map<String, String> provenance, DateTime? deletedAt
});


$NudgeBriefCopyWith<$Res> get brief;

}
/// @nodoc
class _$GoalNudgeEntityCopyWithImpl<$Res>
    implements $GoalNudgeEntityCopyWith<$Res> {
  _$GoalNudgeEntityCopyWithImpl(this._self, this._then);

  final GoalNudgeEntity _self;
  final $Res Function(GoalNudgeEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? status = null,Object? brief = null,Object? briefDigest = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? runKey = freezed,Object? threadId = freezed,Object? triggerProgressId = freezed,Object? reasonSummary = freezed,Object? staleAt = freezed,Object? activatedAt = freezed,Object? dismissedAt = freezed,Object? retiredAt = freezed,Object? expiredAt = freezed,Object? supersededAt = freezed,Object? snoozedUntil = freezed,Object? lastSnoozeDuration = freezed,Object? snoozeHistory = null,Object? dismissedForDayAt = freezed,Object? dismissalHistory = null,Object? activationCount = null,Object? ratings = null,Object? totalVisibleMs = null,Object? impressionCount = null,Object? firstShownAt = freezed,Object? lastShownAt = freezed,Object? provenance = null,Object? deletedAt = freezed,}) {
  return _then(GoalNudgeEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NudgeStatus,brief: null == brief ? _self.brief : brief // ignore: cast_nullable_to_non_nullable
as NudgeBrief,briefDigest: null == briefDigest ? _self.briefDigest : briefDigest // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,runKey: freezed == runKey ? _self.runKey : runKey // ignore: cast_nullable_to_non_nullable
as String?,threadId: freezed == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String?,triggerProgressId: freezed == triggerProgressId ? _self.triggerProgressId : triggerProgressId // ignore: cast_nullable_to_non_nullable
as String?,reasonSummary: freezed == reasonSummary ? _self.reasonSummary : reasonSummary // ignore: cast_nullable_to_non_nullable
as String?,staleAt: freezed == staleAt ? _self.staleAt : staleAt // ignore: cast_nullable_to_non_nullable
as DateTime?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dismissedAt: freezed == dismissedAt ? _self.dismissedAt : dismissedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,retiredAt: freezed == retiredAt ? _self.retiredAt : retiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiredAt: freezed == expiredAt ? _self.expiredAt : expiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,supersededAt: freezed == supersededAt ? _self.supersededAt : supersededAt // ignore: cast_nullable_to_non_nullable
as DateTime?,snoozedUntil: freezed == snoozedUntil ? _self.snoozedUntil : snoozedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSnoozeDuration: freezed == lastSnoozeDuration ? _self.lastSnoozeDuration : lastSnoozeDuration // ignore: cast_nullable_to_non_nullable
as NudgeBannerSnoozeDuration?,snoozeHistory: null == snoozeHistory ? _self._snoozeHistory : snoozeHistory // ignore: cast_nullable_to_non_nullable
as List<NudgeSnooze>,dismissedForDayAt: freezed == dismissedForDayAt ? _self.dismissedForDayAt : dismissedForDayAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dismissalHistory: null == dismissalHistory ? _self._dismissalHistory : dismissalHistory // ignore: cast_nullable_to_non_nullable
as List<NudgeDayDismissal>,activationCount: null == activationCount ? _self.activationCount : activationCount // ignore: cast_nullable_to_non_nullable
as int,ratings: null == ratings ? _self._ratings : ratings // ignore: cast_nullable_to_non_nullable
as List<NudgeRating>,totalVisibleMs: null == totalVisibleMs ? _self.totalVisibleMs : totalVisibleMs // ignore: cast_nullable_to_non_nullable
as GCounter,impressionCount: null == impressionCount ? _self.impressionCount : impressionCount // ignore: cast_nullable_to_non_nullable
as GCounter,firstShownAt: freezed == firstShownAt ? _self.firstShownAt : firstShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastShownAt: freezed == lastShownAt ? _self.lastShownAt : lastShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,provenance: null == provenance ? _self._provenance : provenance // ignore: cast_nullable_to_non_nullable
as Map<String, String>,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NudgeBriefCopyWith<$Res> get brief {
  
  return $NudgeBriefCopyWith<$Res>(_self.brief, (value) {
    return _then(_self.copyWith(brief: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class RelationshipNudgeEntity implements AgentDomainEntity {
  const RelationshipNudgeEntity({required this.id, required this.agentId, required this.status, required this.brief, required this.briefDigest, required this.createdAt, required this.updatedAt, required this.vectorClock, this.runKey, this.threadId, this.triggerRegisterId, this.reasonSummary, this.staleAt, this.activatedAt, this.dismissedAt, this.retiredAt, this.expiredAt, this.supersededAt, this.snoozedUntil, this.lastSnoozeDuration,  List<NudgeSnooze> snoozeHistory = const <NudgeSnooze>[], this.dismissedForDayAt,  List<NudgeDayDismissal> dismissalHistory = const <NudgeDayDismissal>[], this.activationCount = 1,  List<NudgeRating> ratings = const <NudgeRating>[], @JsonKey(name: 'totalVisibleMsByHost') this.totalVisibleMs = const GCounter.empty(), @JsonKey(name: 'impressionCountByHost') this.impressionCount = const GCounter.empty(), this.firstShownAt, this.lastShownAt,  Map<String, String> provenance = const <String, String>{}, this.deletedAt,  String? $type}): _snoozeHistory = snoozeHistory,_dismissalHistory = dismissalHistory,_ratings = ratings,_provenance = provenance,$type = $type ?? 'relationshipNudge';
  factory RelationshipNudgeEntity.fromJson(Map<String, dynamic> json) => _$RelationshipNudgeEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  NudgeStatus status;
 final  NudgeBrief brief;
 final  String briefDigest;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
/// Wake provenance (the DayPlanEntity precedent).
 final  String? runKey;
 final  String? threadId;
/// The cadence-health register row that justified this nudge
/// (the `goalNudge.triggerProgressId` analogue; ADR 0059 Decision 2).
 final  String? triggerRegisterId;
 final  String? reasonSummary;
/// How long this nudge may claim to be current; relationship-relevant
/// events pull it forward (staleness is a contract, not a hope).
 final  DateTime? staleAt;
 final  DateTime? activatedAt;
 final  DateTime? dismissedAt;
 final  DateTime? retiredAt;
 final  DateTime? expiredAt;
 final  DateTime? supersededAt;
/// Temporary visibility state. Snoozes keep the activation active and
/// preserve their append-only interaction history so future agent wakes
/// can learn which local times users repeatedly defer and request.
 final  DateTime? snoozedUntil;
 final  NudgeBannerSnoozeDuration? lastSnoozeDuration;
 final  List<NudgeSnooze> _snoozeHistory;
@JsonKey() List<NudgeSnooze> get snoozeHistory {
  if (_snoozeHistory is EqualUnmodifiableListView) return _snoozeHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_snoozeHistory);
}

/// The latest "not today" choice. The banner remains active and becomes
/// visible again when this instant is no longer on the reading device's
/// local calendar day.
 final  DateTime? dismissedForDayAt;
/// Append-only day-dismissal evidence. Current visibility reads the latest
/// day-dismissal instant above; future timing analysis reads this history.
 final  List<NudgeDayDismissal> _dismissalHistory;
/// Append-only day-dismissal evidence. Current visibility reads the latest
/// day-dismissal instant above; future timing analysis reads this history.
@JsonKey() List<NudgeDayDismissal> get dismissalHistory {
  if (_dismissalHistory is EqualUnmodifiableListView) return _dismissalHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dismissalHistory);
}

/// How many times this nudge has been activated (1-based; a reuse
/// re-entry increments it). Rating prompts key off this: one outcome
/// per activation in the ratings history.
@JsonKey() final  int activationCount;
/// Rating-prompt outcomes, one per rated-or-skipped activation
/// (append-only; never overwritten).
 final  List<NudgeRating> _ratings;
/// Rating-prompt outcomes, one per rated-or-skipped activation
/// (append-only; never overwritten).
@JsonKey() List<NudgeRating> get ratings {
  if (_ratings is EqualUnmodifiableListView) return _ratings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ratings);
}

/// Accumulated visible milliseconds, per host — grow-only counters so
/// concurrent exposure on two devices can merge by element-wise max
/// instead of losing one side to whole-row LWW (`.value` is the total).
@JsonKey(name: 'totalVisibleMsByHost') final  GCounter totalVisibleMs;
@JsonKey(name: 'impressionCountByHost') final  GCounter impressionCount;
 final  DateTime? firstShownAt;
 final  DateTime? lastShownAt;
/// Pipeline outcomes (verification verdict, generator model, …).
 final  Map<String, String> _provenance;
/// Pipeline outcomes (verification verdict, generator model, …).
@JsonKey() Map<String, String> get provenance {
  if (_provenance is EqualUnmodifiableMapView) return _provenance;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_provenance);
}

@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RelationshipNudgeEntityCopyWith<RelationshipNudgeEntity> get copyWith => _$RelationshipNudgeEntityCopyWithImpl<RelationshipNudgeEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RelationshipNudgeEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RelationshipNudgeEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.status, status) || other.status == status)&&(identical(other.brief, brief) || other.brief == brief)&&(identical(other.briefDigest, briefDigest) || other.briefDigest == briefDigest)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.runKey, runKey) || other.runKey == runKey)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.triggerRegisterId, triggerRegisterId) || other.triggerRegisterId == triggerRegisterId)&&(identical(other.reasonSummary, reasonSummary) || other.reasonSummary == reasonSummary)&&(identical(other.staleAt, staleAt) || other.staleAt == staleAt)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.dismissedAt, dismissedAt) || other.dismissedAt == dismissedAt)&&(identical(other.retiredAt, retiredAt) || other.retiredAt == retiredAt)&&(identical(other.expiredAt, expiredAt) || other.expiredAt == expiredAt)&&(identical(other.supersededAt, supersededAt) || other.supersededAt == supersededAt)&&(identical(other.snoozedUntil, snoozedUntil) || other.snoozedUntil == snoozedUntil)&&(identical(other.lastSnoozeDuration, lastSnoozeDuration) || other.lastSnoozeDuration == lastSnoozeDuration)&&const DeepCollectionEquality().equals(other.snoozeHistory, _snoozeHistory)&&(identical(other.dismissedForDayAt, dismissedForDayAt) || other.dismissedForDayAt == dismissedForDayAt)&&const DeepCollectionEquality().equals(other.dismissalHistory, _dismissalHistory)&&(identical(other.activationCount, activationCount) || other.activationCount == activationCount)&&const DeepCollectionEquality().equals(other.ratings, _ratings)&&(identical(other.totalVisibleMs, totalVisibleMs) || other.totalVisibleMs == totalVisibleMs)&&(identical(other.impressionCount, impressionCount) || other.impressionCount == impressionCount)&&(identical(other.firstShownAt, firstShownAt) || other.firstShownAt == firstShownAt)&&(identical(other.lastShownAt, lastShownAt) || other.lastShownAt == lastShownAt)&&const DeepCollectionEquality().equals(other.provenance, _provenance)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,agentId,status,brief,briefDigest,createdAt,updatedAt,vectorClock,runKey,threadId,triggerRegisterId,reasonSummary,staleAt,activatedAt,dismissedAt,retiredAt,expiredAt,supersededAt,snoozedUntil,lastSnoozeDuration,const DeepCollectionEquality().hash(_snoozeHistory),dismissedForDayAt,const DeepCollectionEquality().hash(_dismissalHistory),activationCount,const DeepCollectionEquality().hash(_ratings),totalVisibleMs,impressionCount,firstShownAt,lastShownAt,const DeepCollectionEquality().hash(_provenance),deletedAt]);
}

@override
String toString() {
    return 'AgentDomainEntity.relationshipNudge(id: $id, agentId: $agentId, status: $status, brief: $brief, briefDigest: $briefDigest, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, runKey: $runKey, threadId: $threadId, triggerRegisterId: $triggerRegisterId, reasonSummary: $reasonSummary, staleAt: $staleAt, activatedAt: $activatedAt, dismissedAt: $dismissedAt, retiredAt: $retiredAt, expiredAt: $expiredAt, supersededAt: $supersededAt, snoozedUntil: $snoozedUntil, lastSnoozeDuration: $lastSnoozeDuration, snoozeHistory: $snoozeHistory, dismissedForDayAt: $dismissedForDayAt, dismissalHistory: $dismissalHistory, activationCount: $activationCount, ratings: $ratings, totalVisibleMs: $totalVisibleMs, impressionCount: $impressionCount, firstShownAt: $firstShownAt, lastShownAt: $lastShownAt, provenance: $provenance, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $RelationshipNudgeEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $RelationshipNudgeEntityCopyWith(RelationshipNudgeEntity value, $Res Function(RelationshipNudgeEntity) _then) = _$RelationshipNudgeEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, NudgeStatus status, NudgeBrief brief, String briefDigest, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String? runKey, String? threadId, String? triggerRegisterId, String? reasonSummary, DateTime? staleAt, DateTime? activatedAt, DateTime? dismissedAt, DateTime? retiredAt, DateTime? expiredAt, DateTime? supersededAt, DateTime? snoozedUntil, NudgeBannerSnoozeDuration? lastSnoozeDuration, List<NudgeSnooze> snoozeHistory, DateTime? dismissedForDayAt, List<NudgeDayDismissal> dismissalHistory, int activationCount, List<NudgeRating> ratings,@JsonKey(name: 'totalVisibleMsByHost') GCounter totalVisibleMs,@JsonKey(name: 'impressionCountByHost') GCounter impressionCount, DateTime? firstShownAt, DateTime? lastShownAt, Map<String, String> provenance, DateTime? deletedAt
});


$NudgeBriefCopyWith<$Res> get brief;

}
/// @nodoc
class _$RelationshipNudgeEntityCopyWithImpl<$Res>
    implements $RelationshipNudgeEntityCopyWith<$Res> {
  _$RelationshipNudgeEntityCopyWithImpl(this._self, this._then);

  final RelationshipNudgeEntity _self;
  final $Res Function(RelationshipNudgeEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? status = null,Object? brief = null,Object? briefDigest = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? runKey = freezed,Object? threadId = freezed,Object? triggerRegisterId = freezed,Object? reasonSummary = freezed,Object? staleAt = freezed,Object? activatedAt = freezed,Object? dismissedAt = freezed,Object? retiredAt = freezed,Object? expiredAt = freezed,Object? supersededAt = freezed,Object? snoozedUntil = freezed,Object? lastSnoozeDuration = freezed,Object? snoozeHistory = null,Object? dismissedForDayAt = freezed,Object? dismissalHistory = null,Object? activationCount = null,Object? ratings = null,Object? totalVisibleMs = null,Object? impressionCount = null,Object? firstShownAt = freezed,Object? lastShownAt = freezed,Object? provenance = null,Object? deletedAt = freezed,}) {
  return _then(RelationshipNudgeEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NudgeStatus,brief: null == brief ? _self.brief : brief // ignore: cast_nullable_to_non_nullable
as NudgeBrief,briefDigest: null == briefDigest ? _self.briefDigest : briefDigest // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,runKey: freezed == runKey ? _self.runKey : runKey // ignore: cast_nullable_to_non_nullable
as String?,threadId: freezed == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String?,triggerRegisterId: freezed == triggerRegisterId ? _self.triggerRegisterId : triggerRegisterId // ignore: cast_nullable_to_non_nullable
as String?,reasonSummary: freezed == reasonSummary ? _self.reasonSummary : reasonSummary // ignore: cast_nullable_to_non_nullable
as String?,staleAt: freezed == staleAt ? _self.staleAt : staleAt // ignore: cast_nullable_to_non_nullable
as DateTime?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dismissedAt: freezed == dismissedAt ? _self.dismissedAt : dismissedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,retiredAt: freezed == retiredAt ? _self.retiredAt : retiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiredAt: freezed == expiredAt ? _self.expiredAt : expiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,supersededAt: freezed == supersededAt ? _self.supersededAt : supersededAt // ignore: cast_nullable_to_non_nullable
as DateTime?,snoozedUntil: freezed == snoozedUntil ? _self.snoozedUntil : snoozedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSnoozeDuration: freezed == lastSnoozeDuration ? _self.lastSnoozeDuration : lastSnoozeDuration // ignore: cast_nullable_to_non_nullable
as NudgeBannerSnoozeDuration?,snoozeHistory: null == snoozeHistory ? _self._snoozeHistory : snoozeHistory // ignore: cast_nullable_to_non_nullable
as List<NudgeSnooze>,dismissedForDayAt: freezed == dismissedForDayAt ? _self.dismissedForDayAt : dismissedForDayAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dismissalHistory: null == dismissalHistory ? _self._dismissalHistory : dismissalHistory // ignore: cast_nullable_to_non_nullable
as List<NudgeDayDismissal>,activationCount: null == activationCount ? _self.activationCount : activationCount // ignore: cast_nullable_to_non_nullable
as int,ratings: null == ratings ? _self._ratings : ratings // ignore: cast_nullable_to_non_nullable
as List<NudgeRating>,totalVisibleMs: null == totalVisibleMs ? _self.totalVisibleMs : totalVisibleMs // ignore: cast_nullable_to_non_nullable
as GCounter,impressionCount: null == impressionCount ? _self.impressionCount : impressionCount // ignore: cast_nullable_to_non_nullable
as GCounter,firstShownAt: freezed == firstShownAt ? _self.firstShownAt : firstShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastShownAt: freezed == lastShownAt ? _self.lastShownAt : lastShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,provenance: null == provenance ? _self._provenance : provenance // ignore: cast_nullable_to_non_nullable
as Map<String, String>,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NudgeBriefCopyWith<$Res> get brief {
  
  return $NudgeBriefCopyWith<$Res>(_self.brief, (value) {
    return _then(_self.copyWith(brief: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class RelationshipHealthEntity implements AgentDomainEntity {
  const RelationshipHealthEntity({required this.id, required this.agentId, required this.relationshipId, required this.status, required this.cadenceDays, required this.referenceAt, required this.dueAt, required this.createdAt, required this.updatedAt, required this.vectorClock, this.lastCheckInAt, this.deletedAt,  String? $type}): $type = $type ?? 'relationshipHealth';
  factory RelationshipHealthEntity.fromJson(Map<String, dynamic> json) => _$RelationshipHealthEntityFromJson(json);

@override final  String id;
@override final  String agentId;
/// The watched relationship (denormalized beside the agent link so a
/// register read never needs a link walk).
 final  String relationshipId;
 final  RelationshipCadenceStatus status;
/// The interval the verdict was computed against — the relationship's
/// `checkInCadenceDays`, defaulted at the evaluation site (ADR 0039).
 final  int cadenceDays;
/// The instant the cadence counts from: the newest check-in, or the
/// relationship's own start when none exists yet (ADR 0039 — marking
/// someone important is itself the request to be nudged).
 final  DateTime referenceAt;
/// The local calendar day the cadence lapses (component arithmetic:
/// `referenceAt`'s day + `cadenceDays`).
 final  DateTime dueAt;
 final  DateTime createdAt;
 final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
/// Null while the relationship has no check-ins (`referenceAt` then
/// carries the tracking-start baseline).
 final  DateTime? lastCheckInAt;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RelationshipHealthEntityCopyWith<RelationshipHealthEntity> get copyWith => _$RelationshipHealthEntityCopyWithImpl<RelationshipHealthEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RelationshipHealthEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RelationshipHealthEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.relationshipId, relationshipId) || other.relationshipId == relationshipId)&&(identical(other.status, status) || other.status == status)&&(identical(other.cadenceDays, cadenceDays) || other.cadenceDays == cadenceDays)&&(identical(other.referenceAt, referenceAt) || other.referenceAt == referenceAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.lastCheckInAt, lastCheckInAt) || other.lastCheckInAt == lastCheckInAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,relationshipId,status,cadenceDays,referenceAt,dueAt,createdAt,updatedAt,vectorClock,lastCheckInAt,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.relationshipHealth(id: $id, agentId: $agentId, relationshipId: $relationshipId, status: $status, cadenceDays: $cadenceDays, referenceAt: $referenceAt, dueAt: $dueAt, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, lastCheckInAt: $lastCheckInAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $RelationshipHealthEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $RelationshipHealthEntityCopyWith(RelationshipHealthEntity value, $Res Function(RelationshipHealthEntity) _then) = _$RelationshipHealthEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, String relationshipId, RelationshipCadenceStatus status, int cadenceDays, DateTime referenceAt, DateTime dueAt, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? lastCheckInAt, DateTime? deletedAt
});




}
/// @nodoc
class _$RelationshipHealthEntityCopyWithImpl<$Res>
    implements $RelationshipHealthEntityCopyWith<$Res> {
  _$RelationshipHealthEntityCopyWithImpl(this._self, this._then);

  final RelationshipHealthEntity _self;
  final $Res Function(RelationshipHealthEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? relationshipId = null,Object? status = null,Object? cadenceDays = null,Object? referenceAt = null,Object? dueAt = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? lastCheckInAt = freezed,Object? deletedAt = freezed,}) {
  return _then(RelationshipHealthEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,relationshipId: null == relationshipId ? _self.relationshipId : relationshipId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RelationshipCadenceStatus,cadenceDays: null == cadenceDays ? _self.cadenceDays : cadenceDays // ignore: cast_nullable_to_non_nullable
as int,referenceAt: null == referenceAt ? _self.referenceAt : referenceAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,lastCheckInAt: freezed == lastCheckInAt ? _self.lastCheckInAt : lastCheckInAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AgentUnknownEntity implements AgentDomainEntity {
  const AgentUnknownEntity({required this.id, required this.agentId, required this.createdAt, this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'unknown';
  factory AgentUnknownEntity.fromJson(Map<String, dynamic> json) => _$AgentUnknownEntityFromJson(json);

@override final  String id;
@override final  String agentId;
 final  DateTime createdAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentUnknownEntityCopyWith<AgentUnknownEntity> get copyWith => _$AgentUnknownEntityCopyWithImpl<AgentUnknownEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentUnknownEntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentUnknownEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,agentId,createdAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentDomainEntity.unknown(id: $id, agentId: $agentId, createdAt: $createdAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentUnknownEntityCopyWith<$Res> implements $AgentDomainEntityCopyWith<$Res> {
  factory $AgentUnknownEntityCopyWith(AgentUnknownEntity value, $Res Function(AgentUnknownEntity) _then) = _$AgentUnknownEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String agentId, DateTime createdAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentUnknownEntityCopyWithImpl<$Res>
    implements $AgentUnknownEntityCopyWith<$Res> {
  _$AgentUnknownEntityCopyWithImpl(this._self, this._then);

  final AgentUnknownEntity _self;
  final $Res Function(AgentUnknownEntity) _then;

/// Create a copy of AgentDomainEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? agentId = null,Object? createdAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentUnknownEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,agentId: null == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
