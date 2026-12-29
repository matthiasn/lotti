// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'listen_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ListenData {

/// The song's or the episode's name.
 String get title;/// `spotify:track:…` or `spotify:episode:…`.
 String get uri;/// The album's artist, as the export names no other; the show of an episode.
 String? get artist; String? get album;
/// Create a copy of ListenData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListenDataCopyWith<ListenData> get copyWith => _$ListenDataCopyWithImpl<ListenData>(this as ListenData, _$identity);

  /// Serializes this ListenData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListenData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListenData&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.uri, _this.uri) || other.uri == _this.uri)&&(identical(other.artist, _this.artist) || other.artist == _this.artist)&&(identical(other.album, _this.album) || other.album == _this.album));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListenData;
  return Object.hash(runtimeType,_this.title,_this.uri,_this.artist,_this.album);
}

@override
String toString() {
  final _this = this as ListenData;
  return 'ListenData(title: ${_this.title}, uri: ${_this.uri}, artist: ${_this.artist}, album: ${_this.album})';
}


}

/// @nodoc
abstract mixin class $ListenDataCopyWith<$Res>  {
  factory $ListenDataCopyWith(ListenData value, $Res Function(ListenData) _then) = _$ListenDataCopyWithImpl;
@useResult
$Res call({
 String title, String uri, String? artist, String? album
});




}
/// @nodoc
class _$ListenDataCopyWithImpl<$Res>
    implements $ListenDataCopyWith<$Res> {
  _$ListenDataCopyWithImpl(this._self, this._then);

  final ListenData _self;
  final $Res Function(ListenData) _then;

/// Create a copy of ListenData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? uri = null,Object? artist = freezed,Object? album = freezed,}) {
  return _then(ListenData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,uri: null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,artist: freezed == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String?,album: freezed == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListenData].
extension ListenDataPatterns on ListenData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListenData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListenData() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListenData value)  $default,){
final _that = this;
switch (_that) {
case _ListenData():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListenData value)?  $default,){
final _that = this;
switch (_that) {
case _ListenData() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String uri,  String? artist,  String? album)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListenData() when $default != null:
return $default(_that.title,_that.uri,_that.artist,_that.album);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String uri,  String? artist,  String? album)  $default,) {final _that = this;
switch (_that) {
case _ListenData():
return $default(_that.title,_that.uri,_that.artist,_that.album);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String uri,  String? artist,  String? album)?  $default,) {final _that = this;
switch (_that) {
case _ListenData() when $default != null:
return $default(_that.title,_that.uri,_that.artist,_that.album);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListenData implements ListenData {
  const _ListenData({required this.title, required this.uri, this.artist, this.album});
  factory _ListenData.fromJson(Map<String, dynamic> json) => _$ListenDataFromJson(json);

/// The song's or the episode's name.
@override final  String title;
/// `spotify:track:…` or `spotify:episode:…`.
@override final  String uri;
/// The album's artist, as the export names no other; the show of an episode.
@override final  String? artist;
@override final  String? album;

/// Create a copy of ListenData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListenDataCopyWith<_ListenData> get copyWith => __$ListenDataCopyWithImpl<_ListenData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListenDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListenData&&(identical(other.title, title) || other.title == title)&&(identical(other.uri, uri) || other.uri == uri)&&(identical(other.artist, artist) || other.artist == artist)&&(identical(other.album, album) || other.album == album));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,uri,artist,album);
}

@override
String toString() {
    return 'ListenData(title: $title, uri: $uri, artist: $artist, album: $album)';
}


}

/// @nodoc
abstract mixin class _$ListenDataCopyWith<$Res> implements $ListenDataCopyWith<$Res> {
  factory _$ListenDataCopyWith(_ListenData value, $Res Function(_ListenData) _then) = __$ListenDataCopyWithImpl;
@override @useResult
$Res call({
 String title, String uri, String? artist, String? album
});




}
/// @nodoc
class __$ListenDataCopyWithImpl<$Res>
    implements _$ListenDataCopyWith<$Res> {
  __$ListenDataCopyWithImpl(this._self, this._then);

  final _ListenData _self;
  final $Res Function(_ListenData) _then;

/// Create a copy of ListenData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? uri = null,Object? artist = freezed,Object? album = freezed,}) {
  return _then(_ListenData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,uri: null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,artist: freezed == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String?,album: freezed == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
