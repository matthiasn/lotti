// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_post_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SocialPostData _$SocialPostDataFromJson(
  Map<String, dynamic> json,
) => _SocialPostData(
  platform: $enumDecode(_$SocialPlatformEnumMap, json['platform']),
  kind:
      $enumDecodeNullable(_$SocialPostKindEnumMap, json['kind']) ??
      SocialPostKind.post,
  title: json['title'] as String?,
  links:
      (json['links'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  comments:
      (json['comments'] as List<dynamic>?)
          ?.map((e) => SocialComment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SocialComment>[],
  likes: (json['likes'] as num?)?.toInt(),
  place: json['place'] as String?,
  people:
      (json['people'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  mediaIds:
      (json['mediaIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$SocialPostDataToJson(_SocialPostData instance) =>
    <String, dynamic>{
      'platform': _$SocialPlatformEnumMap[instance.platform]!,
      'kind': _$SocialPostKindEnumMap[instance.kind]!,
      'title': instance.title,
      'links': instance.links,
      'comments': instance.comments,
      'likes': instance.likes,
      'place': instance.place,
      'people': instance.people,
      'mediaIds': instance.mediaIds,
    };

const _$SocialPlatformEnumMap = {
  SocialPlatform.facebook: 'facebook',
  SocialPlatform.instagram: 'instagram',
  SocialPlatform.tiktok: 'tiktok',
  SocialPlatform.x: 'x',
};

const _$SocialPostKindEnumMap = {
  SocialPostKind.post: 'post',
  SocialPostKind.story: 'story',
  SocialPostKind.joined: 'joined',
};

_SocialComment _$SocialCommentFromJson(Map<String, dynamic> json) =>
    _SocialComment(
      text: json['text'] as String,
      author: json['author'] as String?,
      at: json['at'] == null ? null : DateTime.parse(json['at'] as String),
    );

Map<String, dynamic> _$SocialCommentToJson(_SocialComment instance) =>
    <String, dynamic>{
      'text': instance.text,
      'author': instance.author,
      'at': instance.at?.toIso8601String(),
    };
