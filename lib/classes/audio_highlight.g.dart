// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_highlight.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AudioHighlight _$AudioHighlightFromJson(Map<String, dynamic> json) =>
    _AudioHighlight(
      source: $enumDecode(_$AudioHighlightSourceEnumMap, json['source']),
      quote: json['quote'] as String?,
      startMilliseconds: (json['startMilliseconds'] as num?)?.toInt(),
      endMilliseconds: (json['endMilliseconds'] as num?)?.toInt(),
    );

Map<String, dynamic> _$AudioHighlightToJson(_AudioHighlight instance) =>
    <String, dynamic>{
      'source': _$AudioHighlightSourceEnumMap[instance.source]!,
      'quote': instance.quote,
      'startMilliseconds': instance.startMilliseconds,
      'endMilliseconds': instance.endMilliseconds,
    };

const _$AudioHighlightSourceEnumMap = {
  AudioHighlightSource.agent: 'agent',
  AudioHighlightSource.user: 'user',
};
