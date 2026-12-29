// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'listen_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ListenData _$ListenDataFromJson(Map<String, dynamic> json) => _ListenData(
  title: json['title'] as String,
  uri: json['uri'] as String,
  artist: json['artist'] as String?,
  album: json['album'] as String?,
);

Map<String, dynamic> _$ListenDataToJson(_ListenData instance) =>
    <String, dynamic>{
      'title': instance.title,
      'uri': instance.uri,
      'artist': instance.artist,
      'album': instance.album,
    };
