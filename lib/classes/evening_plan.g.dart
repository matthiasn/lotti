// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EveningPlanItem _$EveningPlanItemFromJson(Map<String, dynamic> json) =>
    _EveningPlanItem(
      id: json['id'] as String,
      title: json['title'] as String,
      taskId: json['taskId'] as String?,
      goalId: json['goalId'] as String?,
      estimateMinutes: (json['estimateMinutes'] as num?)?.toInt(),
      startCue: json['startCue'] as String?,
      firstStep: json['firstStep'] as String?,
      outcome:
          $enumDecodeNullable(
            _$EveningPlanItemOutcomeEnumMap,
            json['outcome'],
            unknownValue: EveningPlanItemOutcome.open,
          ) ??
          EveningPlanItemOutcome.open,
    );

Map<String, dynamic> _$EveningPlanItemToJson(_EveningPlanItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'taskId': instance.taskId,
      'goalId': instance.goalId,
      'estimateMinutes': instance.estimateMinutes,
      'startCue': instance.startCue,
      'firstStep': instance.firstStep,
      'outcome': _$EveningPlanItemOutcomeEnumMap[instance.outcome]!,
    };

const _$EveningPlanItemOutcomeEnumMap = {
  EveningPlanItemOutcome.open: 'open',
  EveningPlanItemOutcome.done: 'done',
  EveningPlanItemOutcome.moved: 'moved',
  EveningPlanItemOutcome.dropped: 'dropped',
};

_EveningCarryOver _$EveningCarryOverFromJson(Map<String, dynamic> json) =>
    _EveningCarryOver(
      id: json['id'] as String,
      title: json['title'] as String,
      taskId: json['taskId'] as String?,
      decision: $enumDecodeNullable(
        _$EveningCarryOverDecisionEnumMap,
        json['decision'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      movedTo: json['movedTo'] == null
          ? null
          : DateTime.parse(json['movedTo'] as String),
    );

Map<String, dynamic> _$EveningCarryOverToJson(_EveningCarryOver instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'taskId': instance.taskId,
      'decision': _$EveningCarryOverDecisionEnumMap[instance.decision],
      'movedTo': instance.movedTo?.toIso8601String(),
    };

const _$EveningCarryOverDecisionEnumMap = {
  EveningCarryOverDecision.tomorrow: 'tomorrow',
  EveningCarryOverDecision.move: 'move',
  EveningCarryOverDecision.drop: 'drop',
};

_EveningPlanTurn _$EveningPlanTurnFromJson(Map<String, dynamic> json) =>
    _EveningPlanTurn(
      step: json['step'] as String,
      text: json['text'] as String,
      fromUser: json['fromUser'] as bool,
      fromApp: json['fromApp'] as bool? ?? false,
      surface: json['surface'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$EveningPlanTurnToJson(_EveningPlanTurn instance) =>
    <String, dynamic>{
      'step': instance.step,
      'text': instance.text,
      'fromUser': instance.fromUser,
      'fromApp': instance.fromApp,
      'surface': instance.surface,
    };

_EveningPlanData _$EveningPlanDataFromJson(Map<String, dynamic> json) =>
    _EveningPlanData(
      planDate: DateTime.parse(json['planDate'] as String),
      confirmedAt: json['confirmedAt'] == null
          ? null
          : DateTime.parse(json['confirmedAt'] as String),
      freeMinutes: (json['freeMinutes'] as num?)?.toInt(),
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => EveningPlanItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      candidates:
          (json['candidates'] as List<dynamic>?)
              ?.map((e) => EveningPlanItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      carryOvers:
          (json['carryOvers'] as List<dynamic>?)
              ?.map((e) => EveningCarryOver.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      sessionId: json['sessionId'] as String?,
      turns:
          (json['turns'] as List<dynamic>?)
              ?.map((e) => EveningPlanTurn.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      openerDone: json['openerDone'] as bool? ?? false,
      furtherItemsDone: json['furtherItemsDone'] as bool? ?? false,
    );

Map<String, dynamic> _$EveningPlanDataToJson(_EveningPlanData instance) =>
    <String, dynamic>{
      'planDate': instance.planDate.toIso8601String(),
      'confirmedAt': instance.confirmedAt?.toIso8601String(),
      'freeMinutes': instance.freeMinutes,
      'items': instance.items,
      'candidates': instance.candidates,
      'carryOvers': instance.carryOvers,
      'sessionId': instance.sessionId,
      'turns': instance.turns,
      'openerDone': instance.openerDone,
      'furtherItemsDone': instance.furtherItemsDone,
    };
