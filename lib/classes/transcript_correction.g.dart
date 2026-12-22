// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcript_correction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TranscriptCorrection _$TranscriptCorrectionFromJson(
  Map<String, dynamic> json,
) => _TranscriptCorrection(
  id: json['id'] as String,
  heard: json['heard'] as String,
  term: json['term'] as String,
  offsets: (json['offsets'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  status:
      $enumDecodeNullable(
        _$TranscriptCorrectionStatusEnumMap,
        json['status'],
        unknownValue: TranscriptCorrectionStatus.pending,
      ) ??
      TranscriptCorrectionStatus.pending,
  decidedAt: json['decidedAt'] == null
      ? null
      : DateTime.parse(json['decidedAt'] as String),
);

Map<String, dynamic> _$TranscriptCorrectionToJson(
  _TranscriptCorrection instance,
) => <String, dynamic>{
  'id': instance.id,
  'heard': instance.heard,
  'term': instance.term,
  'offsets': instance.offsets,
  'status': _$TranscriptCorrectionStatusEnumMap[instance.status]!,
  'decidedAt': instance.decidedAt?.toIso8601String(),
};

const _$TranscriptCorrectionStatusEnumMap = {
  TranscriptCorrectionStatus.pending: 'pending',
  TranscriptCorrectionStatus.accepted: 'accepted',
  TranscriptCorrectionStatus.rejected: 'rejected',
};
