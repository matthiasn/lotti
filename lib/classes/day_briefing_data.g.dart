// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_briefing_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DayBriefingData _$DayBriefingDataFromJson(Map<String, dynamic> json) =>
    _DayBriefingData(
      lead: json['lead'] as String,
      mayNamePrivate: json['mayNamePrivate'] as bool,
      taskLines:
          (json['taskLines'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const {},
      goalLines:
          (json['goalLines'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const {},
      goalsFrom:
          (json['goalsFrom'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const {},
    );

Map<String, dynamic> _$DayBriefingDataToJson(_DayBriefingData instance) =>
    <String, dynamic>{
      'lead': instance.lead,
      'mayNamePrivate': instance.mayNamePrivate,
      'taskLines': instance.taskLines,
      'goalLines': instance.goalLines,
      'goalsFrom': instance.goalsFrom,
    };
