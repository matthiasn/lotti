// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'social_post_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SocialPostData {

 SocialPlatform get platform; SocialPostKind get kind;/// The album's name or the platform's line about the activity.
 String? get title; List<String> get links; List<SocialComment> get comments;/// Null when the export does not say, which is not the same as none.
 int? get likes;/// Where it was posted from, as a name to show: "Café Aurora, Nuuk".
 String? get place;/// The names of the people tagged in it.
 List<String> get people;/// The photos and videos that came with it, in its order. What the user
/// links later is not among them.
 List<String> get mediaIds;
/// Create a copy of SocialPostData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialPostDataCopyWith<SocialPostData> get copyWith => _$SocialPostDataCopyWithImpl<SocialPostData>(this as SocialPostData, _$identity);

  /// Serializes this SocialPostData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SocialPostData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialPostData&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.links, _this.links)&&const DeepCollectionEquality().equals(other.comments, _this.comments)&&(identical(other.likes, _this.likes) || other.likes == _this.likes)&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.people, _this.people)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SocialPostData;
  return Object.hash(runtimeType,_this.platform,_this.kind,_this.title,const DeepCollectionEquality().hash(_this.links),const DeepCollectionEquality().hash(_this.comments),_this.likes,_this.place,const DeepCollectionEquality().hash(_this.people),const DeepCollectionEquality().hash(_this.mediaIds));
}

@override
String toString() {
  final _this = this as SocialPostData;
  return 'SocialPostData(platform: ${_this.platform}, kind: ${_this.kind}, title: ${_this.title}, links: ${_this.links}, comments: ${_this.comments}, likes: ${_this.likes}, place: ${_this.place}, people: ${_this.people}, mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $SocialPostDataCopyWith<$Res>  {
  factory $SocialPostDataCopyWith(SocialPostData value, $Res Function(SocialPostData) _then) = _$SocialPostDataCopyWithImpl;
@useResult
$Res call({
 SocialPlatform platform, SocialPostKind kind, String? title, List<String> links, List<SocialComment> comments, int? likes, String? place, List<String> people, List<String> mediaIds
});




}
/// @nodoc
class _$SocialPostDataCopyWithImpl<$Res>
    implements $SocialPostDataCopyWith<$Res> {
  _$SocialPostDataCopyWithImpl(this._self, this._then);

  final SocialPostData _self;
  final $Res Function(SocialPostData) _then;

/// Create a copy of SocialPostData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? platform = null,Object? kind = null,Object? title = freezed,Object? links = null,Object? comments = null,Object? likes = freezed,Object? place = freezed,Object? people = null,Object? mediaIds = null,}) {
  return _then(SocialPostData(
platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as SocialPlatform,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SocialPostKind,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,links: null == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as List<String>,comments: null == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as List<SocialComment>,likes: freezed == likes ? _self.likes : likes // ignore: cast_nullable_to_non_nullable
as int?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String?,people: null == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as List<String>,mediaIds: null == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SocialPostData].
extension SocialPostDataPatterns on SocialPostData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SocialPostData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SocialPostData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SocialPostData value)  $default,){
final _that = this;
switch (_that) {
case _SocialPostData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SocialPostData value)?  $default,){
final _that = this;
switch (_that) {
case _SocialPostData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SocialPlatform platform,  SocialPostKind kind,  String? title,  List<String> links,  List<SocialComment> comments,  int? likes,  String? place,  List<String> people,  List<String> mediaIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SocialPostData() when $default != null:
return $default(_that.platform,_that.kind,_that.title,_that.links,_that.comments,_that.likes,_that.place,_that.people,_that.mediaIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SocialPlatform platform,  SocialPostKind kind,  String? title,  List<String> links,  List<SocialComment> comments,  int? likes,  String? place,  List<String> people,  List<String> mediaIds)  $default,) {final _that = this;
switch (_that) {
case _SocialPostData():
return $default(_that.platform,_that.kind,_that.title,_that.links,_that.comments,_that.likes,_that.place,_that.people,_that.mediaIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SocialPlatform platform,  SocialPostKind kind,  String? title,  List<String> links,  List<SocialComment> comments,  int? likes,  String? place,  List<String> people,  List<String> mediaIds)?  $default,) {final _that = this;
switch (_that) {
case _SocialPostData() when $default != null:
return $default(_that.platform,_that.kind,_that.title,_that.links,_that.comments,_that.likes,_that.place,_that.people,_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SocialPostData implements SocialPostData {
  const _SocialPostData({required this.platform, this.kind = SocialPostKind.post, this.title,  List<String> links = const <String>[],  List<SocialComment> comments = const <SocialComment>[], this.likes, this.place,  List<String> people = const <String>[],  List<String> mediaIds = const <String>[]}): _links = links,_comments = comments,_people = people,_mediaIds = mediaIds;
  factory _SocialPostData.fromJson(Map<String, dynamic> json) => _$SocialPostDataFromJson(json);

@override final  SocialPlatform platform;
@override@JsonKey() final  SocialPostKind kind;
/// The album's name or the platform's line about the activity.
@override final  String? title;
 final  List<String> _links;
@override@JsonKey() List<String> get links {
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_links);
}

 final  List<SocialComment> _comments;
@override@JsonKey() List<SocialComment> get comments {
  if (_comments is EqualUnmodifiableListView) return _comments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_comments);
}

/// Null when the export does not say, which is not the same as none.
@override final  int? likes;
/// Where it was posted from, as a name to show: "Café Aurora, Nuuk".
@override final  String? place;
/// The names of the people tagged in it.
 final  List<String> _people;
/// The names of the people tagged in it.
@override@JsonKey() List<String> get people {
  if (_people is EqualUnmodifiableListView) return _people;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_people);
}

/// The photos and videos that came with it, in its order. What the user
/// links later is not among them.
 final  List<String> _mediaIds;
/// The photos and videos that came with it, in its order. What the user
/// links later is not among them.
@override@JsonKey() List<String> get mediaIds {
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mediaIds);
}


/// Create a copy of SocialPostData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SocialPostDataCopyWith<_SocialPostData> get copyWith => __$SocialPostDataCopyWithImpl<_SocialPostData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SocialPostDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SocialPostData&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.links, _links)&&const DeepCollectionEquality().equals(other.comments, _comments)&&(identical(other.likes, likes) || other.likes == likes)&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.people, _people)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,platform,kind,title,const DeepCollectionEquality().hash(_links),const DeepCollectionEquality().hash(_comments),likes,place,const DeepCollectionEquality().hash(_people),const DeepCollectionEquality().hash(_mediaIds));
}

@override
String toString() {
    return 'SocialPostData(platform: $platform, kind: $kind, title: $title, links: $links, comments: $comments, likes: $likes, place: $place, people: $people, mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$SocialPostDataCopyWith<$Res> implements $SocialPostDataCopyWith<$Res> {
  factory _$SocialPostDataCopyWith(_SocialPostData value, $Res Function(_SocialPostData) _then) = __$SocialPostDataCopyWithImpl;
@override @useResult
$Res call({
 SocialPlatform platform, SocialPostKind kind, String? title, List<String> links, List<SocialComment> comments, int? likes, String? place, List<String> people, List<String> mediaIds
});




}
/// @nodoc
class __$SocialPostDataCopyWithImpl<$Res>
    implements _$SocialPostDataCopyWith<$Res> {
  __$SocialPostDataCopyWithImpl(this._self, this._then);

  final _SocialPostData _self;
  final $Res Function(_SocialPostData) _then;

/// Create a copy of SocialPostData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? platform = null,Object? kind = null,Object? title = freezed,Object? links = null,Object? comments = null,Object? likes = freezed,Object? place = freezed,Object? people = null,Object? mediaIds = null,}) {
  return _then(_SocialPostData(
platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as SocialPlatform,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SocialPostKind,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,links: null == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<String>,comments: null == comments ? _self._comments : comments // ignore: cast_nullable_to_non_nullable
as List<SocialComment>,likes: freezed == likes ? _self.likes : likes // ignore: cast_nullable_to_non_nullable
as int?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String?,people: null == people ? _self._people : people // ignore: cast_nullable_to_non_nullable
as List<String>,mediaIds: null == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$SocialComment {

 String get text; String? get author; DateTime? get at;
/// Create a copy of SocialComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialCommentCopyWith<SocialComment> get copyWith => _$SocialCommentCopyWithImpl<SocialComment>(this as SocialComment, _$identity);

  /// Serializes this SocialComment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SocialComment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialComment&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.at, _this.at) || other.at == _this.at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SocialComment;
  return Object.hash(runtimeType,_this.text,_this.author,_this.at);
}

@override
String toString() {
  final _this = this as SocialComment;
  return 'SocialComment(text: ${_this.text}, author: ${_this.author}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $SocialCommentCopyWith<$Res>  {
  factory $SocialCommentCopyWith(SocialComment value, $Res Function(SocialComment) _then) = _$SocialCommentCopyWithImpl;
@useResult
$Res call({
 String text, String? author, DateTime? at
});




}
/// @nodoc
class _$SocialCommentCopyWithImpl<$Res>
    implements $SocialCommentCopyWith<$Res> {
  _$SocialCommentCopyWithImpl(this._self, this._then);

  final SocialComment _self;
  final $Res Function(SocialComment) _then;

/// Create a copy of SocialComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? author = freezed,Object? at = freezed,}) {
  return _then(SocialComment(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SocialComment].
extension SocialCommentPatterns on SocialComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SocialComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SocialComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SocialComment value)  $default,){
final _that = this;
switch (_that) {
case _SocialComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SocialComment value)?  $default,){
final _that = this;
switch (_that) {
case _SocialComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  String? author,  DateTime? at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SocialComment() when $default != null:
return $default(_that.text,_that.author,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  String? author,  DateTime? at)  $default,) {final _that = this;
switch (_that) {
case _SocialComment():
return $default(_that.text,_that.author,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  String? author,  DateTime? at)?  $default,) {final _that = this;
switch (_that) {
case _SocialComment() when $default != null:
return $default(_that.text,_that.author,_that.at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SocialComment implements SocialComment {
  const _SocialComment({required this.text, this.author, this.at});
  factory _SocialComment.fromJson(Map<String, dynamic> json) => _$SocialCommentFromJson(json);

@override final  String text;
@override final  String? author;
@override final  DateTime? at;

/// Create a copy of SocialComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SocialCommentCopyWith<_SocialComment> get copyWith => __$SocialCommentCopyWithImpl<_SocialComment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SocialCommentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SocialComment&&(identical(other.text, text) || other.text == text)&&(identical(other.author, author) || other.author == author)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text,author,at);
}

@override
String toString() {
    return 'SocialComment(text: $text, author: $author, at: $at)';
}


}

/// @nodoc
abstract mixin class _$SocialCommentCopyWith<$Res> implements $SocialCommentCopyWith<$Res> {
  factory _$SocialCommentCopyWith(_SocialComment value, $Res Function(_SocialComment) _then) = __$SocialCommentCopyWithImpl;
@override @useResult
$Res call({
 String text, String? author, DateTime? at
});




}
/// @nodoc
class __$SocialCommentCopyWithImpl<$Res>
    implements _$SocialCommentCopyWith<$Res> {
  __$SocialCommentCopyWithImpl(this._self, this._then);

  final _SocialComment _self;
  final $Res Function(_SocialComment) _then;

/// Create a copy of SocialComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? author = freezed,Object? at = freezed,}) {
  return _then(_SocialComment(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
