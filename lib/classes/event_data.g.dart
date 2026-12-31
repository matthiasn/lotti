// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventData _$EventDataFromJson(Map<String, dynamic> json) => _EventData(
  title: json['title'] as String,
  stars: (json['stars'] as num).toDouble(),
  status: $enumDecode(_$EventStatusEnumMap, json['status']),
  coverArtId: json['coverArtId'] as String?,
  coverArtCropX: (json['coverArtCropX'] as num?)?.toDouble() ?? 0.5,
  languageCode: json['languageCode'] as String?,
  languageSource:
      $enumDecodeNullable(
        _$ChangeSourceEnumMap,
        json['languageSource'],
        unknownValue: ChangeSource.user,
      ) ??
      ChangeSource.user,
  novelty: $enumDecodeNullable(
    _$EventNoveltyEnumMap,
    json['novelty'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  intensity: $enumDecodeNullable(
    _$EventIntensityEnumMap,
    json['intensity'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  modelConsent: $enumDecodeNullable(
    _$EventModelConsentEnumMap,
    json['modelConsent'],
    unknownValue: EventModelConsent.declined,
  ),
);

Map<String, dynamic> _$EventDataToJson(_EventData instance) =>
    <String, dynamic>{
      'title': instance.title,
      'stars': instance.stars,
      'status': _$EventStatusEnumMap[instance.status]!,
      'coverArtId': instance.coverArtId,
      'coverArtCropX': instance.coverArtCropX,
      'languageCode': instance.languageCode,
      'languageSource': _$ChangeSourceEnumMap[instance.languageSource]!,
      'novelty': ?_$EventNoveltyEnumMap[instance.novelty],
      'intensity': ?_$EventIntensityEnumMap[instance.intensity],
      'modelConsent': ?_$EventModelConsentEnumMap[instance.modelConsent],
    };

const _$EventStatusEnumMap = {
  EventStatus.tentative: 'tentative',
  EventStatus.planned: 'planned',
  EventStatus.ongoing: 'ongoing',
  EventStatus.completed: 'completed',
  EventStatus.cancelled: 'cancelled',
  EventStatus.postponed: 'postponed',
  EventStatus.rescheduled: 'rescheduled',
  EventStatus.missed: 'missed',
};

const _$ChangeSourceEnumMap = {
  ChangeSource.user: 'user',
  ChangeSource.agent: 'agent',
};

const _$EventNoveltyEnumMap = {
  EventNovelty.routine: 'routine',
  EventNovelty.different: 'different',
  EventNovelty.firstTime: 'firstTime',
};

const _$EventIntensityEnumMap = {
  EventIntensity.light: 'light',
  EventIntensity.clear: 'clear',
  EventIntensity.deep: 'deep',
};

const _$EventModelConsentEnumMap = {
  EventModelConsent.asked: 'asked',
  EventModelConsent.declined: 'declined',
};
