// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_document_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskDocumentData _$TaskDocumentDataFromJson(Map<String, dynamic> json) =>
    _TaskDocumentData(
      title: json['title'] as String,
      current: json['current'] == null
          ? null
          : TaskDocumentVersionRef.fromJson(
              json['current'] as Map<String, dynamic>,
            ),
      description: json['description'] == null
          ? null
          : TaskDocumentDescription.fromJson(
              json['description'] as Map<String, dynamic>,
            ),
      closings: (json['closings'] as List<dynamic>?)
          ?.map((e) => TaskDocumentClosing.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TaskDocumentDataToJson(_TaskDocumentData instance) =>
    <String, dynamic>{
      'title': instance.title,
      'current': instance.current,
      'description': instance.description,
      'closings': ?instance.closings,
    };

_TaskDocumentClosing _$TaskDocumentClosingFromJson(Map<String, dynamic> json) =>
    _TaskDocumentClosing(
      versionId: json['versionId'] as String,
      title: json['title'] as String,
      closedAt: DateTime.parse(json['closedAt'] as String),
    );

Map<String, dynamic> _$TaskDocumentClosingToJson(
  _TaskDocumentClosing instance,
) => <String, dynamic>{
  'versionId': instance.versionId,
  'title': instance.title,
  'closedAt': instance.closedAt.toIso8601String(),
};

_DocumentPassage _$DocumentPassageFromJson(Map<String, dynamic> json) =>
    _DocumentPassage(
      text: json['text'] as String,
      sourceIds:
          (json['sourceIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      confirmed: json['confirmed'] as bool? ?? false,
    );

Map<String, dynamic> _$DocumentPassageToJson(_DocumentPassage instance) =>
    <String, dynamic>{
      'text': instance.text,
      'sourceIds': instance.sourceIds,
      'confirmed': instance.confirmed,
    };

_TaskDocumentDescription _$TaskDocumentDescriptionFromJson(
  Map<String, dynamic> json,
) => _TaskDocumentDescription(
  versionId: json['versionId'] as String,
  oneLiner: json['oneLiner'] as String?,
  summary: json['summary'] as String?,
);

Map<String, dynamic> _$TaskDocumentDescriptionToJson(
  _TaskDocumentDescription instance,
) => <String, dynamic>{
  'versionId': instance.versionId,
  'oneLiner': instance.oneLiner,
  'summary': instance.summary,
};

_TaskDocumentVersionRef _$TaskDocumentVersionRefFromJson(
  Map<String, dynamic> json,
) => _TaskDocumentVersionRef(
  id: json['id'] as String,
  number: (json['number'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$TaskDocumentVersionRefToJson(
  _TaskDocumentVersionRef instance,
) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'createdAt': instance.createdAt.toIso8601String(),
};

_TaskDocumentVersionData _$TaskDocumentVersionDataFromJson(
  Map<String, dynamic> json,
) => _TaskDocumentVersionData(
  documentId: json['documentId'] as String,
  number: (json['number'] as num).toInt(),
  markdown: json['markdown'] as String,
  author: $enumDecode(
    _$TaskDocumentAuthorEnumMap,
    json['author'],
    unknownValue: TaskDocumentAuthor.user,
  ),
  baseVersionId: json['baseVersionId'] as String?,
  changeSummary: json['changeSummary'] as String?,
  changeEffectKey: json['changeEffectKey'] as String?,
  restoredFromVersionId: json['restoredFromVersionId'] as String?,
  summary: json['summary'] as String?,
  skillId: json['skillId'] as String?,
  oneLiner: json['oneLiner'] as String?,
  skillRevision: json['skillRevision'] as String?,
  sources: (json['sources'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  modelId: json['modelId'] as String?,
  title: json['title'] as String?,
  passages: (json['passages'] as List<dynamic>?)
      ?.map((e) => DocumentPassage.fromJson(e as Map<String, dynamic>))
      .toList(),
  sourceIds: (json['sourceIds'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$TaskDocumentVersionDataToJson(
  _TaskDocumentVersionData instance,
) => <String, dynamic>{
  'documentId': instance.documentId,
  'number': instance.number,
  'markdown': instance.markdown,
  'author': _$TaskDocumentAuthorEnumMap[instance.author]!,
  'baseVersionId': instance.baseVersionId,
  'changeSummary': instance.changeSummary,
  'changeEffectKey': instance.changeEffectKey,
  'restoredFromVersionId': instance.restoredFromVersionId,
  'summary': instance.summary,
  'skillId': instance.skillId,
  'oneLiner': instance.oneLiner,
  'skillRevision': instance.skillRevision,
  'sources': instance.sources,
  'modelId': ?instance.modelId,
  'title': ?instance.title,
  'passages': ?instance.passages,
  'sourceIds': ?instance.sourceIds,
};

const _$TaskDocumentAuthorEnumMap = {
  TaskDocumentAuthor.user: 'user',
  TaskDocumentAuthor.agent: 'agent',
};
