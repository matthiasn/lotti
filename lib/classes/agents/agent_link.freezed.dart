// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
AgentLink _$AgentLinkFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'agentState':
          return AgentStateLink.fromJson(
            json
          );
                case 'messagePrev':
          return MessagePrevLink.fromJson(
            json
          );
                case 'messagePayload':
          return MessagePayloadLink.fromJson(
            json
          );
                case 'toolEffect':
          return ToolEffectLink.fromJson(
            json
          );
                case 'agentTask':
          return AgentTaskLink.fromJson(
            json
          );
                case 'captureToParsedItem':
          return CaptureToParsedItemLink.fromJson(
            json
          );
                case 'parsedItemToTask':
          return ParsedItemToTaskLink.fromJson(
            json
          );
                case 'captureToPlan':
          return CaptureToPlanLink.fromJson(
            json
          );
                case 'attentionRequestEvidence':
          return AttentionRequestEvidenceLink.fromJson(
            json
          );
                case 'attentionAwardRequest':
          return AttentionAwardRequestLink.fromJson(
            json
          );
                case 'attentionAwardPlan':
          return AttentionAwardPlanLink.fromJson(
            json
          );
                case 'templateAssignment':
          return TemplateAssignmentLink.fromJson(
            json
          );
                case 'improverTarget':
          return ImproverTargetLink.fromJson(
            json
          );
                case 'agentProject':
          return AgentProjectLink.fromJson(
            json
          );
                case 'agentEvent':
          return AgentEventLink.fromJson(
            json
          );
                case 'agentGoal':
          return AgentGoalLink.fromJson(
            json
          );
                case 'agentDay':
          return AgentDayLink.fromJson(
            json
          );
                case 'agentRelationship':
          return AgentRelationshipLink.fromJson(
            json
          );
                case 'goalFollows':
          return GoalFollowsLink.fromJson(
            json
          );
                case 'soulAssignment':
          return SoulAssignmentLink.fromJson(
            json
          );
        
          default:
            return BasicAgentLink.fromJson(
  json
);
        }
      
}

/// @nodoc
mixin _$AgentLink {

 String get id; String get fromId; String get toId; DateTime get createdAt; DateTime get updatedAt; VectorClock? get vectorClock; DateTime? get deletedAt;
/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentLinkCopyWith<AgentLink> get copyWith => _$AgentLinkCopyWithImpl<AgentLink>(this as AgentLink, _$identity);

  /// Serializes this AgentLink to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentLink&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromId, _this.fromId) || other.fromId == _this.fromId)&&(identical(other.toId, _this.toId) || other.toId == _this.toId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.vectorClock, _this.vectorClock) || other.vectorClock == _this.vectorClock)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentLink;
  return Object.hash(runtimeType,_this.id,_this.fromId,_this.toId,_this.createdAt,_this.updatedAt,_this.vectorClock,_this.deletedAt);
}

@override
String toString() {
  final _this = this as AgentLink;
  return 'AgentLink(id: ${_this.id}, fromId: ${_this.fromId}, toId: ${_this.toId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, vectorClock: ${_this.vectorClock}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $AgentLinkCopyWith<$Res>  {
  factory $AgentLinkCopyWith(AgentLink value, $Res Function(AgentLink) _then) = _$AgentLinkCopyWithImpl;
@useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentLinkCopyWithImpl<$Res>
    implements $AgentLinkCopyWith<$Res> {
  _$AgentLinkCopyWithImpl(this._self, this._then);

  final AgentLink _self;
  final $Res Function(AgentLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentLink].
extension AgentLinkPatterns on AgentLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BasicAgentLink value)?  basic,TResult Function( AgentStateLink value)?  agentState,TResult Function( MessagePrevLink value)?  messagePrev,TResult Function( MessagePayloadLink value)?  messagePayload,TResult Function( ToolEffectLink value)?  toolEffect,TResult Function( AgentTaskLink value)?  agentTask,TResult Function( CaptureToParsedItemLink value)?  captureToParsedItem,TResult Function( ParsedItemToTaskLink value)?  parsedItemToTask,TResult Function( CaptureToPlanLink value)?  captureToPlan,TResult Function( AttentionRequestEvidenceLink value)?  attentionRequestEvidence,TResult Function( AttentionAwardRequestLink value)?  attentionAwardRequest,TResult Function( AttentionAwardPlanLink value)?  attentionAwardPlan,TResult Function( TemplateAssignmentLink value)?  templateAssignment,TResult Function( ImproverTargetLink value)?  improverTarget,TResult Function( AgentProjectLink value)?  agentProject,TResult Function( AgentEventLink value)?  agentEvent,TResult Function( AgentGoalLink value)?  agentGoal,TResult Function( AgentDayLink value)?  agentDay,TResult Function( AgentRelationshipLink value)?  agentRelationship,TResult Function( GoalFollowsLink value)?  goalFollows,TResult Function( SoulAssignmentLink value)?  soulAssignment,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BasicAgentLink() when basic != null:
return basic(_that);case AgentStateLink() when agentState != null:
return agentState(_that);case MessagePrevLink() when messagePrev != null:
return messagePrev(_that);case MessagePayloadLink() when messagePayload != null:
return messagePayload(_that);case ToolEffectLink() when toolEffect != null:
return toolEffect(_that);case AgentTaskLink() when agentTask != null:
return agentTask(_that);case CaptureToParsedItemLink() when captureToParsedItem != null:
return captureToParsedItem(_that);case ParsedItemToTaskLink() when parsedItemToTask != null:
return parsedItemToTask(_that);case CaptureToPlanLink() when captureToPlan != null:
return captureToPlan(_that);case AttentionRequestEvidenceLink() when attentionRequestEvidence != null:
return attentionRequestEvidence(_that);case AttentionAwardRequestLink() when attentionAwardRequest != null:
return attentionAwardRequest(_that);case AttentionAwardPlanLink() when attentionAwardPlan != null:
return attentionAwardPlan(_that);case TemplateAssignmentLink() when templateAssignment != null:
return templateAssignment(_that);case ImproverTargetLink() when improverTarget != null:
return improverTarget(_that);case AgentProjectLink() when agentProject != null:
return agentProject(_that);case AgentEventLink() when agentEvent != null:
return agentEvent(_that);case AgentGoalLink() when agentGoal != null:
return agentGoal(_that);case AgentDayLink() when agentDay != null:
return agentDay(_that);case AgentRelationshipLink() when agentRelationship != null:
return agentRelationship(_that);case GoalFollowsLink() when goalFollows != null:
return goalFollows(_that);case SoulAssignmentLink() when soulAssignment != null:
return soulAssignment(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BasicAgentLink value)  basic,required TResult Function( AgentStateLink value)  agentState,required TResult Function( MessagePrevLink value)  messagePrev,required TResult Function( MessagePayloadLink value)  messagePayload,required TResult Function( ToolEffectLink value)  toolEffect,required TResult Function( AgentTaskLink value)  agentTask,required TResult Function( CaptureToParsedItemLink value)  captureToParsedItem,required TResult Function( ParsedItemToTaskLink value)  parsedItemToTask,required TResult Function( CaptureToPlanLink value)  captureToPlan,required TResult Function( AttentionRequestEvidenceLink value)  attentionRequestEvidence,required TResult Function( AttentionAwardRequestLink value)  attentionAwardRequest,required TResult Function( AttentionAwardPlanLink value)  attentionAwardPlan,required TResult Function( TemplateAssignmentLink value)  templateAssignment,required TResult Function( ImproverTargetLink value)  improverTarget,required TResult Function( AgentProjectLink value)  agentProject,required TResult Function( AgentEventLink value)  agentEvent,required TResult Function( AgentGoalLink value)  agentGoal,required TResult Function( AgentDayLink value)  agentDay,required TResult Function( AgentRelationshipLink value)  agentRelationship,required TResult Function( GoalFollowsLink value)  goalFollows,required TResult Function( SoulAssignmentLink value)  soulAssignment,}){
final _that = this;
switch (_that) {
case BasicAgentLink():
return basic(_that);case AgentStateLink():
return agentState(_that);case MessagePrevLink():
return messagePrev(_that);case MessagePayloadLink():
return messagePayload(_that);case ToolEffectLink():
return toolEffect(_that);case AgentTaskLink():
return agentTask(_that);case CaptureToParsedItemLink():
return captureToParsedItem(_that);case ParsedItemToTaskLink():
return parsedItemToTask(_that);case CaptureToPlanLink():
return captureToPlan(_that);case AttentionRequestEvidenceLink():
return attentionRequestEvidence(_that);case AttentionAwardRequestLink():
return attentionAwardRequest(_that);case AttentionAwardPlanLink():
return attentionAwardPlan(_that);case TemplateAssignmentLink():
return templateAssignment(_that);case ImproverTargetLink():
return improverTarget(_that);case AgentProjectLink():
return agentProject(_that);case AgentEventLink():
return agentEvent(_that);case AgentGoalLink():
return agentGoal(_that);case AgentDayLink():
return agentDay(_that);case AgentRelationshipLink():
return agentRelationship(_that);case GoalFollowsLink():
return goalFollows(_that);case SoulAssignmentLink():
return soulAssignment(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BasicAgentLink value)?  basic,TResult? Function( AgentStateLink value)?  agentState,TResult? Function( MessagePrevLink value)?  messagePrev,TResult? Function( MessagePayloadLink value)?  messagePayload,TResult? Function( ToolEffectLink value)?  toolEffect,TResult? Function( AgentTaskLink value)?  agentTask,TResult? Function( CaptureToParsedItemLink value)?  captureToParsedItem,TResult? Function( ParsedItemToTaskLink value)?  parsedItemToTask,TResult? Function( CaptureToPlanLink value)?  captureToPlan,TResult? Function( AttentionRequestEvidenceLink value)?  attentionRequestEvidence,TResult? Function( AttentionAwardRequestLink value)?  attentionAwardRequest,TResult? Function( AttentionAwardPlanLink value)?  attentionAwardPlan,TResult? Function( TemplateAssignmentLink value)?  templateAssignment,TResult? Function( ImproverTargetLink value)?  improverTarget,TResult? Function( AgentProjectLink value)?  agentProject,TResult? Function( AgentEventLink value)?  agentEvent,TResult? Function( AgentGoalLink value)?  agentGoal,TResult? Function( AgentDayLink value)?  agentDay,TResult? Function( AgentRelationshipLink value)?  agentRelationship,TResult? Function( GoalFollowsLink value)?  goalFollows,TResult? Function( SoulAssignmentLink value)?  soulAssignment,}){
final _that = this;
switch (_that) {
case BasicAgentLink() when basic != null:
return basic(_that);case AgentStateLink() when agentState != null:
return agentState(_that);case MessagePrevLink() when messagePrev != null:
return messagePrev(_that);case MessagePayloadLink() when messagePayload != null:
return messagePayload(_that);case ToolEffectLink() when toolEffect != null:
return toolEffect(_that);case AgentTaskLink() when agentTask != null:
return agentTask(_that);case CaptureToParsedItemLink() when captureToParsedItem != null:
return captureToParsedItem(_that);case ParsedItemToTaskLink() when parsedItemToTask != null:
return parsedItemToTask(_that);case CaptureToPlanLink() when captureToPlan != null:
return captureToPlan(_that);case AttentionRequestEvidenceLink() when attentionRequestEvidence != null:
return attentionRequestEvidence(_that);case AttentionAwardRequestLink() when attentionAwardRequest != null:
return attentionAwardRequest(_that);case AttentionAwardPlanLink() when attentionAwardPlan != null:
return attentionAwardPlan(_that);case TemplateAssignmentLink() when templateAssignment != null:
return templateAssignment(_that);case ImproverTargetLink() when improverTarget != null:
return improverTarget(_that);case AgentProjectLink() when agentProject != null:
return agentProject(_that);case AgentEventLink() when agentEvent != null:
return agentEvent(_that);case AgentGoalLink() when agentGoal != null:
return agentGoal(_that);case AgentDayLink() when agentDay != null:
return agentDay(_that);case AgentRelationshipLink() when agentRelationship != null:
return agentRelationship(_that);case GoalFollowsLink() when goalFollows != null:
return goalFollows(_that);case SoulAssignmentLink() when soulAssignment != null:
return soulAssignment(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  basic,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentState,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  messagePrev,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? contentEntryId,  DateTime? sourceCreatedAt,  DateTime? deletedAt)?  messagePayload,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  toolEffect,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentTask,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  captureToParsedItem,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  parsedItemToTask,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  captureToPlan,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  attentionRequestEvidence,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  attentionAwardRequest,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  attentionAwardPlan,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  templateAssignment,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  improverTarget,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentProject,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentEvent,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentGoal,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentDay,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentRelationship,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  goalFollows,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  soulAssignment,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BasicAgentLink() when basic != null:
return basic(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentStateLink() when agentState != null:
return agentState(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case MessagePrevLink() when messagePrev != null:
return messagePrev(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case MessagePayloadLink() when messagePayload != null:
return messagePayload(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.contentEntryId,_that.sourceCreatedAt,_that.deletedAt);case ToolEffectLink() when toolEffect != null:
return toolEffect(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentTaskLink() when agentTask != null:
return agentTask(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case CaptureToParsedItemLink() when captureToParsedItem != null:
return captureToParsedItem(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ParsedItemToTaskLink() when parsedItemToTask != null:
return parsedItemToTask(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case CaptureToPlanLink() when captureToPlan != null:
return captureToPlan(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionRequestEvidenceLink() when attentionRequestEvidence != null:
return attentionRequestEvidence(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionAwardRequestLink() when attentionAwardRequest != null:
return attentionAwardRequest(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionAwardPlanLink() when attentionAwardPlan != null:
return attentionAwardPlan(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case TemplateAssignmentLink() when templateAssignment != null:
return templateAssignment(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ImproverTargetLink() when improverTarget != null:
return improverTarget(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentProjectLink() when agentProject != null:
return agentProject(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentEventLink() when agentEvent != null:
return agentEvent(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentGoalLink() when agentGoal != null:
return agentGoal(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentDayLink() when agentDay != null:
return agentDay(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentRelationshipLink() when agentRelationship != null:
return agentRelationship(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalFollowsLink() when goalFollows != null:
return goalFollows(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case SoulAssignmentLink() when soulAssignment != null:
return soulAssignment(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  basic,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentState,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  messagePrev,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? contentEntryId,  DateTime? sourceCreatedAt,  DateTime? deletedAt)  messagePayload,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  toolEffect,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentTask,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  captureToParsedItem,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  parsedItemToTask,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  captureToPlan,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  attentionRequestEvidence,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  attentionAwardRequest,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  attentionAwardPlan,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  templateAssignment,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  improverTarget,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentProject,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentEvent,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentGoal,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentDay,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  agentRelationship,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  goalFollows,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)  soulAssignment,}) {final _that = this;
switch (_that) {
case BasicAgentLink():
return basic(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentStateLink():
return agentState(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case MessagePrevLink():
return messagePrev(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case MessagePayloadLink():
return messagePayload(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.contentEntryId,_that.sourceCreatedAt,_that.deletedAt);case ToolEffectLink():
return toolEffect(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentTaskLink():
return agentTask(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case CaptureToParsedItemLink():
return captureToParsedItem(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ParsedItemToTaskLink():
return parsedItemToTask(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case CaptureToPlanLink():
return captureToPlan(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionRequestEvidenceLink():
return attentionRequestEvidence(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionAwardRequestLink():
return attentionAwardRequest(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionAwardPlanLink():
return attentionAwardPlan(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case TemplateAssignmentLink():
return templateAssignment(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ImproverTargetLink():
return improverTarget(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentProjectLink():
return agentProject(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentEventLink():
return agentEvent(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentGoalLink():
return agentGoal(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentDayLink():
return agentDay(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentRelationshipLink():
return agentRelationship(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalFollowsLink():
return goalFollows(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case SoulAssignmentLink():
return soulAssignment(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  basic,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentState,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  messagePrev,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  String? contentEntryId,  DateTime? sourceCreatedAt,  DateTime? deletedAt)?  messagePayload,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  toolEffect,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentTask,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  captureToParsedItem,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  parsedItemToTask,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  captureToPlan,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  attentionRequestEvidence,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  attentionAwardRequest,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  attentionAwardPlan,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  templateAssignment,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  improverTarget,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentProject,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentEvent,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentGoal,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentDay,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  agentRelationship,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  goalFollows,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  DateTime? deletedAt)?  soulAssignment,}) {final _that = this;
switch (_that) {
case BasicAgentLink() when basic != null:
return basic(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentStateLink() when agentState != null:
return agentState(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case MessagePrevLink() when messagePrev != null:
return messagePrev(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case MessagePayloadLink() when messagePayload != null:
return messagePayload(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.contentEntryId,_that.sourceCreatedAt,_that.deletedAt);case ToolEffectLink() when toolEffect != null:
return toolEffect(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentTaskLink() when agentTask != null:
return agentTask(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case CaptureToParsedItemLink() when captureToParsedItem != null:
return captureToParsedItem(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ParsedItemToTaskLink() when parsedItemToTask != null:
return parsedItemToTask(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case CaptureToPlanLink() when captureToPlan != null:
return captureToPlan(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionRequestEvidenceLink() when attentionRequestEvidence != null:
return attentionRequestEvidence(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionAwardRequestLink() when attentionAwardRequest != null:
return attentionAwardRequest(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AttentionAwardPlanLink() when attentionAwardPlan != null:
return attentionAwardPlan(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case TemplateAssignmentLink() when templateAssignment != null:
return templateAssignment(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case ImproverTargetLink() when improverTarget != null:
return improverTarget(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentProjectLink() when agentProject != null:
return agentProject(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentEventLink() when agentEvent != null:
return agentEvent(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentGoalLink() when agentGoal != null:
return agentGoal(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentDayLink() when agentDay != null:
return agentDay(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case AgentRelationshipLink() when agentRelationship != null:
return agentRelationship(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case GoalFollowsLink() when goalFollows != null:
return goalFollows(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case SoulAssignmentLink() when soulAssignment != null:
return soulAssignment(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class BasicAgentLink implements AgentLink {
  const BasicAgentLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'basic';
  factory BasicAgentLink.fromJson(Map<String, dynamic> json) => _$BasicAgentLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BasicAgentLinkCopyWith<BasicAgentLink> get copyWith => _$BasicAgentLinkCopyWithImpl<BasicAgentLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BasicAgentLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BasicAgentLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.basic(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $BasicAgentLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $BasicAgentLinkCopyWith(BasicAgentLink value, $Res Function(BasicAgentLink) _then) = _$BasicAgentLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$BasicAgentLinkCopyWithImpl<$Res>
    implements $BasicAgentLinkCopyWith<$Res> {
  _$BasicAgentLinkCopyWithImpl(this._self, this._then);

  final BasicAgentLink _self;
  final $Res Function(BasicAgentLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(BasicAgentLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AgentStateLink implements AgentLink {
  const AgentStateLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentState';
  factory AgentStateLink.fromJson(Map<String, dynamic> json) => _$AgentStateLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentStateLinkCopyWith<AgentStateLink> get copyWith => _$AgentStateLinkCopyWithImpl<AgentStateLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentStateLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentStateLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.agentState(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentStateLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AgentStateLinkCopyWith(AgentStateLink value, $Res Function(AgentStateLink) _then) = _$AgentStateLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentStateLinkCopyWithImpl<$Res>
    implements $AgentStateLinkCopyWith<$Res> {
  _$AgentStateLinkCopyWithImpl(this._self, this._then);

  final AgentStateLink _self;
  final $Res Function(AgentStateLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentStateLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class MessagePrevLink implements AgentLink {
  const MessagePrevLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'messagePrev';
  factory MessagePrevLink.fromJson(Map<String, dynamic> json) => _$MessagePrevLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessagePrevLinkCopyWith<MessagePrevLink> get copyWith => _$MessagePrevLinkCopyWithImpl<MessagePrevLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessagePrevLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MessagePrevLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.messagePrev(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $MessagePrevLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $MessagePrevLinkCopyWith(MessagePrevLink value, $Res Function(MessagePrevLink) _then) = _$MessagePrevLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$MessagePrevLinkCopyWithImpl<$Res>
    implements $MessagePrevLinkCopyWith<$Res> {
  _$MessagePrevLinkCopyWithImpl(this._self, this._then);

  final MessagePrevLink _self;
  final $Res Function(MessagePrevLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(MessagePrevLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class MessagePayloadLink implements AgentLink {
  const MessagePayloadLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.contentEntryId, this.sourceCreatedAt, this.deletedAt,  String? $type}): $type = $type ?? 'messagePayload';
  factory MessagePayloadLink.fromJson(Map<String, dynamic> json) => _$MessagePayloadLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
 final  String? contentEntryId;
 final  DateTime? sourceCreatedAt;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessagePayloadLinkCopyWith<MessagePayloadLink> get copyWith => _$MessagePayloadLinkCopyWithImpl<MessagePayloadLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessagePayloadLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MessagePayloadLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.contentEntryId, contentEntryId) || other.contentEntryId == contentEntryId)&&(identical(other.sourceCreatedAt, sourceCreatedAt) || other.sourceCreatedAt == sourceCreatedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,contentEntryId,sourceCreatedAt,deletedAt);
}

@override
String toString() {
    return 'AgentLink.messagePayload(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, contentEntryId: $contentEntryId, sourceCreatedAt: $sourceCreatedAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $MessagePayloadLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $MessagePayloadLinkCopyWith(MessagePayloadLink value, $Res Function(MessagePayloadLink) _then) = _$MessagePayloadLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, String? contentEntryId, DateTime? sourceCreatedAt, DateTime? deletedAt
});




}
/// @nodoc
class _$MessagePayloadLinkCopyWithImpl<$Res>
    implements $MessagePayloadLinkCopyWith<$Res> {
  _$MessagePayloadLinkCopyWithImpl(this._self, this._then);

  final MessagePayloadLink _self;
  final $Res Function(MessagePayloadLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? contentEntryId = freezed,Object? sourceCreatedAt = freezed,Object? deletedAt = freezed,}) {
  return _then(MessagePayloadLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,contentEntryId: freezed == contentEntryId ? _self.contentEntryId : contentEntryId // ignore: cast_nullable_to_non_nullable
as String?,sourceCreatedAt: freezed == sourceCreatedAt ? _self.sourceCreatedAt : sourceCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ToolEffectLink implements AgentLink {
  const ToolEffectLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'toolEffect';
  factory ToolEffectLink.fromJson(Map<String, dynamic> json) => _$ToolEffectLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToolEffectLinkCopyWith<ToolEffectLink> get copyWith => _$ToolEffectLinkCopyWithImpl<ToolEffectLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ToolEffectLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ToolEffectLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.toolEffect(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ToolEffectLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $ToolEffectLinkCopyWith(ToolEffectLink value, $Res Function(ToolEffectLink) _then) = _$ToolEffectLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$ToolEffectLinkCopyWithImpl<$Res>
    implements $ToolEffectLinkCopyWith<$Res> {
  _$ToolEffectLinkCopyWithImpl(this._self, this._then);

  final ToolEffectLink _self;
  final $Res Function(ToolEffectLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(ToolEffectLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AgentTaskLink implements AgentLink {
  const AgentTaskLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentTask';
  factory AgentTaskLink.fromJson(Map<String, dynamic> json) => _$AgentTaskLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentTaskLinkCopyWith<AgentTaskLink> get copyWith => _$AgentTaskLinkCopyWithImpl<AgentTaskLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentTaskLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentTaskLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.agentTask(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentTaskLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AgentTaskLinkCopyWith(AgentTaskLink value, $Res Function(AgentTaskLink) _then) = _$AgentTaskLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentTaskLinkCopyWithImpl<$Res>
    implements $AgentTaskLinkCopyWith<$Res> {
  _$AgentTaskLinkCopyWithImpl(this._self, this._then);

  final AgentTaskLink _self;
  final $Res Function(AgentTaskLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentTaskLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class CaptureToParsedItemLink implements AgentLink {
  const CaptureToParsedItemLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'captureToParsedItem';
  factory CaptureToParsedItemLink.fromJson(Map<String, dynamic> json) => _$CaptureToParsedItemLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureToParsedItemLinkCopyWith<CaptureToParsedItemLink> get copyWith => _$CaptureToParsedItemLinkCopyWithImpl<CaptureToParsedItemLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaptureToParsedItemLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureToParsedItemLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.captureToParsedItem(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $CaptureToParsedItemLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $CaptureToParsedItemLinkCopyWith(CaptureToParsedItemLink value, $Res Function(CaptureToParsedItemLink) _then) = _$CaptureToParsedItemLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$CaptureToParsedItemLinkCopyWithImpl<$Res>
    implements $CaptureToParsedItemLinkCopyWith<$Res> {
  _$CaptureToParsedItemLinkCopyWithImpl(this._self, this._then);

  final CaptureToParsedItemLink _self;
  final $Res Function(CaptureToParsedItemLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(CaptureToParsedItemLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class ParsedItemToTaskLink implements AgentLink {
  const ParsedItemToTaskLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'parsedItemToTask';
  factory ParsedItemToTaskLink.fromJson(Map<String, dynamic> json) => _$ParsedItemToTaskLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedItemToTaskLinkCopyWith<ParsedItemToTaskLink> get copyWith => _$ParsedItemToTaskLinkCopyWithImpl<ParsedItemToTaskLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParsedItemToTaskLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedItemToTaskLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.parsedItemToTask(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ParsedItemToTaskLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $ParsedItemToTaskLinkCopyWith(ParsedItemToTaskLink value, $Res Function(ParsedItemToTaskLink) _then) = _$ParsedItemToTaskLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$ParsedItemToTaskLinkCopyWithImpl<$Res>
    implements $ParsedItemToTaskLinkCopyWith<$Res> {
  _$ParsedItemToTaskLinkCopyWithImpl(this._self, this._then);

  final ParsedItemToTaskLink _self;
  final $Res Function(ParsedItemToTaskLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(ParsedItemToTaskLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class CaptureToPlanLink implements AgentLink {
  const CaptureToPlanLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'captureToPlan';
  factory CaptureToPlanLink.fromJson(Map<String, dynamic> json) => _$CaptureToPlanLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptureToPlanLinkCopyWith<CaptureToPlanLink> get copyWith => _$CaptureToPlanLinkCopyWithImpl<CaptureToPlanLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaptureToPlanLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptureToPlanLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.captureToPlan(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $CaptureToPlanLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $CaptureToPlanLinkCopyWith(CaptureToPlanLink value, $Res Function(CaptureToPlanLink) _then) = _$CaptureToPlanLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$CaptureToPlanLinkCopyWithImpl<$Res>
    implements $CaptureToPlanLinkCopyWith<$Res> {
  _$CaptureToPlanLinkCopyWithImpl(this._self, this._then);

  final CaptureToPlanLink _self;
  final $Res Function(CaptureToPlanLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(CaptureToPlanLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AttentionRequestEvidenceLink implements AgentLink {
  const AttentionRequestEvidenceLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'attentionRequestEvidence';
  factory AttentionRequestEvidenceLink.fromJson(Map<String, dynamic> json) => _$AttentionRequestEvidenceLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionRequestEvidenceLinkCopyWith<AttentionRequestEvidenceLink> get copyWith => _$AttentionRequestEvidenceLinkCopyWithImpl<AttentionRequestEvidenceLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttentionRequestEvidenceLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionRequestEvidenceLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.attentionRequestEvidence(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AttentionRequestEvidenceLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AttentionRequestEvidenceLinkCopyWith(AttentionRequestEvidenceLink value, $Res Function(AttentionRequestEvidenceLink) _then) = _$AttentionRequestEvidenceLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AttentionRequestEvidenceLinkCopyWithImpl<$Res>
    implements $AttentionRequestEvidenceLinkCopyWith<$Res> {
  _$AttentionRequestEvidenceLinkCopyWithImpl(this._self, this._then);

  final AttentionRequestEvidenceLink _self;
  final $Res Function(AttentionRequestEvidenceLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AttentionRequestEvidenceLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AttentionAwardRequestLink implements AgentLink {
  const AttentionAwardRequestLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'attentionAwardRequest';
  factory AttentionAwardRequestLink.fromJson(Map<String, dynamic> json) => _$AttentionAwardRequestLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionAwardRequestLinkCopyWith<AttentionAwardRequestLink> get copyWith => _$AttentionAwardRequestLinkCopyWithImpl<AttentionAwardRequestLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttentionAwardRequestLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionAwardRequestLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.attentionAwardRequest(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AttentionAwardRequestLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AttentionAwardRequestLinkCopyWith(AttentionAwardRequestLink value, $Res Function(AttentionAwardRequestLink) _then) = _$AttentionAwardRequestLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AttentionAwardRequestLinkCopyWithImpl<$Res>
    implements $AttentionAwardRequestLinkCopyWith<$Res> {
  _$AttentionAwardRequestLinkCopyWithImpl(this._self, this._then);

  final AttentionAwardRequestLink _self;
  final $Res Function(AttentionAwardRequestLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AttentionAwardRequestLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AttentionAwardPlanLink implements AgentLink {
  const AttentionAwardPlanLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'attentionAwardPlan';
  factory AttentionAwardPlanLink.fromJson(Map<String, dynamic> json) => _$AttentionAwardPlanLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionAwardPlanLinkCopyWith<AttentionAwardPlanLink> get copyWith => _$AttentionAwardPlanLinkCopyWithImpl<AttentionAwardPlanLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttentionAwardPlanLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionAwardPlanLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.attentionAwardPlan(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AttentionAwardPlanLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AttentionAwardPlanLinkCopyWith(AttentionAwardPlanLink value, $Res Function(AttentionAwardPlanLink) _then) = _$AttentionAwardPlanLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AttentionAwardPlanLinkCopyWithImpl<$Res>
    implements $AttentionAwardPlanLinkCopyWith<$Res> {
  _$AttentionAwardPlanLinkCopyWithImpl(this._self, this._then);

  final AttentionAwardPlanLink _self;
  final $Res Function(AttentionAwardPlanLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AttentionAwardPlanLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class TemplateAssignmentLink implements AgentLink {
  const TemplateAssignmentLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'templateAssignment';
  factory TemplateAssignmentLink.fromJson(Map<String, dynamic> json) => _$TemplateAssignmentLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TemplateAssignmentLinkCopyWith<TemplateAssignmentLink> get copyWith => _$TemplateAssignmentLinkCopyWithImpl<TemplateAssignmentLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TemplateAssignmentLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TemplateAssignmentLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.templateAssignment(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $TemplateAssignmentLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $TemplateAssignmentLinkCopyWith(TemplateAssignmentLink value, $Res Function(TemplateAssignmentLink) _then) = _$TemplateAssignmentLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$TemplateAssignmentLinkCopyWithImpl<$Res>
    implements $TemplateAssignmentLinkCopyWith<$Res> {
  _$TemplateAssignmentLinkCopyWithImpl(this._self, this._then);

  final TemplateAssignmentLink _self;
  final $Res Function(TemplateAssignmentLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(TemplateAssignmentLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class ImproverTargetLink implements AgentLink {
  const ImproverTargetLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'improverTarget';
  factory ImproverTargetLink.fromJson(Map<String, dynamic> json) => _$ImproverTargetLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImproverTargetLinkCopyWith<ImproverTargetLink> get copyWith => _$ImproverTargetLinkCopyWithImpl<ImproverTargetLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImproverTargetLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImproverTargetLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.improverTarget(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ImproverTargetLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $ImproverTargetLinkCopyWith(ImproverTargetLink value, $Res Function(ImproverTargetLink) _then) = _$ImproverTargetLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$ImproverTargetLinkCopyWithImpl<$Res>
    implements $ImproverTargetLinkCopyWith<$Res> {
  _$ImproverTargetLinkCopyWithImpl(this._self, this._then);

  final ImproverTargetLink _self;
  final $Res Function(ImproverTargetLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(ImproverTargetLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AgentProjectLink implements AgentLink {
  const AgentProjectLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentProject';
  factory AgentProjectLink.fromJson(Map<String, dynamic> json) => _$AgentProjectLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentProjectLinkCopyWith<AgentProjectLink> get copyWith => _$AgentProjectLinkCopyWithImpl<AgentProjectLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentProjectLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentProjectLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.agentProject(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentProjectLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AgentProjectLinkCopyWith(AgentProjectLink value, $Res Function(AgentProjectLink) _then) = _$AgentProjectLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentProjectLinkCopyWithImpl<$Res>
    implements $AgentProjectLinkCopyWith<$Res> {
  _$AgentProjectLinkCopyWithImpl(this._self, this._then);

  final AgentProjectLink _self;
  final $Res Function(AgentProjectLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentProjectLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AgentEventLink implements AgentLink {
  const AgentEventLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentEvent';
  factory AgentEventLink.fromJson(Map<String, dynamic> json) => _$AgentEventLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentEventLinkCopyWith<AgentEventLink> get copyWith => _$AgentEventLinkCopyWithImpl<AgentEventLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentEventLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentEventLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.agentEvent(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentEventLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AgentEventLinkCopyWith(AgentEventLink value, $Res Function(AgentEventLink) _then) = _$AgentEventLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentEventLinkCopyWithImpl<$Res>
    implements $AgentEventLinkCopyWith<$Res> {
  _$AgentEventLinkCopyWithImpl(this._self, this._then);

  final AgentEventLink _self;
  final $Res Function(AgentEventLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentEventLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AgentGoalLink implements AgentLink {
  const AgentGoalLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentGoal';
  factory AgentGoalLink.fromJson(Map<String, dynamic> json) => _$AgentGoalLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentGoalLinkCopyWith<AgentGoalLink> get copyWith => _$AgentGoalLinkCopyWithImpl<AgentGoalLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentGoalLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentGoalLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.agentGoal(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentGoalLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AgentGoalLinkCopyWith(AgentGoalLink value, $Res Function(AgentGoalLink) _then) = _$AgentGoalLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentGoalLinkCopyWithImpl<$Res>
    implements $AgentGoalLinkCopyWith<$Res> {
  _$AgentGoalLinkCopyWithImpl(this._self, this._then);

  final AgentGoalLink _self;
  final $Res Function(AgentGoalLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentGoalLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AgentDayLink implements AgentLink {
  const AgentDayLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentDay';
  factory AgentDayLink.fromJson(Map<String, dynamic> json) => _$AgentDayLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentDayLinkCopyWith<AgentDayLink> get copyWith => _$AgentDayLinkCopyWithImpl<AgentDayLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentDayLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentDayLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.agentDay(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentDayLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AgentDayLinkCopyWith(AgentDayLink value, $Res Function(AgentDayLink) _then) = _$AgentDayLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentDayLinkCopyWithImpl<$Res>
    implements $AgentDayLinkCopyWith<$Res> {
  _$AgentDayLinkCopyWithImpl(this._self, this._then);

  final AgentDayLink _self;
  final $Res Function(AgentDayLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentDayLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class AgentRelationshipLink implements AgentLink {
  const AgentRelationshipLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'agentRelationship';
  factory AgentRelationshipLink.fromJson(Map<String, dynamic> json) => _$AgentRelationshipLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentRelationshipLinkCopyWith<AgentRelationshipLink> get copyWith => _$AgentRelationshipLinkCopyWithImpl<AgentRelationshipLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentRelationshipLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentRelationshipLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.agentRelationship(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $AgentRelationshipLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $AgentRelationshipLinkCopyWith(AgentRelationshipLink value, $Res Function(AgentRelationshipLink) _then) = _$AgentRelationshipLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$AgentRelationshipLinkCopyWithImpl<$Res>
    implements $AgentRelationshipLinkCopyWith<$Res> {
  _$AgentRelationshipLinkCopyWithImpl(this._self, this._then);

  final AgentRelationshipLink _self;
  final $Res Function(AgentRelationshipLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(AgentRelationshipLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class GoalFollowsLink implements AgentLink {
  const GoalFollowsLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'goalFollows';
  factory GoalFollowsLink.fromJson(Map<String, dynamic> json) => _$GoalFollowsLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalFollowsLinkCopyWith<GoalFollowsLink> get copyWith => _$GoalFollowsLinkCopyWithImpl<GoalFollowsLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalFollowsLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalFollowsLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.goalFollows(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $GoalFollowsLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $GoalFollowsLinkCopyWith(GoalFollowsLink value, $Res Function(GoalFollowsLink) _then) = _$GoalFollowsLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$GoalFollowsLinkCopyWithImpl<$Res>
    implements $GoalFollowsLinkCopyWith<$Res> {
  _$GoalFollowsLinkCopyWithImpl(this._self, this._then);

  final GoalFollowsLink _self;
  final $Res Function(GoalFollowsLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(GoalFollowsLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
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

class SoulAssignmentLink implements AgentLink {
  const SoulAssignmentLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.deletedAt,  String? $type}): $type = $type ?? 'soulAssignment';
  factory SoulAssignmentLink.fromJson(Map<String, dynamic> json) => _$SoulAssignmentLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoulAssignmentLinkCopyWith<SoulAssignmentLink> get copyWith => _$SoulAssignmentLinkCopyWithImpl<SoulAssignmentLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoulAssignmentLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SoulAssignmentLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,deletedAt);
}

@override
String toString() {
    return 'AgentLink.soulAssignment(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $SoulAssignmentLinkCopyWith<$Res> implements $AgentLinkCopyWith<$Res> {
  factory $SoulAssignmentLinkCopyWith(SoulAssignmentLink value, $Res Function(SoulAssignmentLink) _then) = _$SoulAssignmentLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, DateTime? deletedAt
});




}
/// @nodoc
class _$SoulAssignmentLinkCopyWithImpl<$Res>
    implements $SoulAssignmentLinkCopyWith<$Res> {
  _$SoulAssignmentLinkCopyWithImpl(this._self, this._then);

  final SoulAssignmentLink _self;
  final $Res Function(SoulAssignmentLink) _then;

/// Create a copy of AgentLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? deletedAt = freezed,}) {
  return _then(SoulAssignmentLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
