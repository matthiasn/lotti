// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Metadata {

 String get id; DateTime get createdAt; DateTime get updatedAt; DateTime get dateFrom; DateTime get dateTo; String? get categoryId; List<String>? get labelIds; int? get utcOffset; String? get timezone; VectorClock? get vectorClock; DateTime? get deletedAt; EntryFlag? get flag; bool? get starred; bool? get private;/// When `JournalDb.purgeDeleted` compacted this deleted entry to a
/// tombstone ([JournalEntityTombstone]). Null on every entry that holds
/// its own fields. Left out of the JSON while null, so every other
/// entry serializes as it did before the field existed.
@JsonKey(includeIfNull: false) DateTime? get purgedAt;/// The owner's mark on this entry as a memory, set from an opened card
/// in the time tunnel. Left out of the JSON while null, like
/// [purgedAt]; a value a newer build wrote and this one does not know
/// reads as unset.
@JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) MemoryMark? get memoryMark;
/// Create a copy of Metadata
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetadataCopyWith<Metadata> get copyWith => _$MetadataCopyWithImpl<Metadata>(this as Metadata, _$identity);

  /// Serializes this Metadata to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Metadata;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Metadata&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.dateFrom, _this.dateFrom) || other.dateFrom == _this.dateFrom)&&(identical(other.dateTo, _this.dateTo) || other.dateTo == _this.dateTo)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&const DeepCollectionEquality().equals(other.labelIds, _this.labelIds)&&(identical(other.utcOffset, _this.utcOffset) || other.utcOffset == _this.utcOffset)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.vectorClock, _this.vectorClock) || other.vectorClock == _this.vectorClock)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.flag, _this.flag) || other.flag == _this.flag)&&(identical(other.starred, _this.starred) || other.starred == _this.starred)&&(identical(other.private, _this.private) || other.private == _this.private)&&(identical(other.purgedAt, _this.purgedAt) || other.purgedAt == _this.purgedAt)&&(identical(other.memoryMark, _this.memoryMark) || other.memoryMark == _this.memoryMark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Metadata;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.updatedAt,_this.dateFrom,_this.dateTo,_this.categoryId,const DeepCollectionEquality().hash(_this.labelIds),_this.utcOffset,_this.timezone,_this.vectorClock,_this.deletedAt,_this.flag,_this.starred,_this.private,_this.purgedAt,_this.memoryMark);
}

@override
String toString() {
  final _this = this as Metadata;
  return 'Metadata(id: ${_this.id}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, dateFrom: ${_this.dateFrom}, dateTo: ${_this.dateTo}, categoryId: ${_this.categoryId}, labelIds: ${_this.labelIds}, utcOffset: ${_this.utcOffset}, timezone: ${_this.timezone}, vectorClock: ${_this.vectorClock}, deletedAt: ${_this.deletedAt}, flag: ${_this.flag}, starred: ${_this.starred}, private: ${_this.private}, purgedAt: ${_this.purgedAt}, memoryMark: ${_this.memoryMark})';
}


}

/// @nodoc
abstract mixin class $MetadataCopyWith<$Res>  {
  factory $MetadataCopyWith(Metadata value, $Res Function(Metadata) _then) = _$MetadataCopyWithImpl;
@useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, DateTime dateFrom, DateTime dateTo, String? categoryId, List<String>? labelIds, int? utcOffset, String? timezone, VectorClock? vectorClock, DateTime? deletedAt, EntryFlag? flag, bool? starred, bool? private,@JsonKey(includeIfNull: false) DateTime? purgedAt,@JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) MemoryMark? memoryMark
});




}
/// @nodoc
class _$MetadataCopyWithImpl<$Res>
    implements $MetadataCopyWith<$Res> {
  _$MetadataCopyWithImpl(this._self, this._then);

  final Metadata _self;
  final $Res Function(Metadata) _then;

/// Create a copy of Metadata
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? dateFrom = null,Object? dateTo = null,Object? categoryId = freezed,Object? labelIds = freezed,Object? utcOffset = freezed,Object? timezone = freezed,Object? vectorClock = freezed,Object? deletedAt = freezed,Object? flag = freezed,Object? starred = freezed,Object? private = freezed,Object? purgedAt = freezed,Object? memoryMark = freezed,}) {
  return _then(Metadata(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dateFrom: null == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime,dateTo: null == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,labelIds: freezed == labelIds ? _self.labelIds : labelIds // ignore: cast_nullable_to_non_nullable
as List<String>?,utcOffset: freezed == utcOffset ? _self.utcOffset : utcOffset // ignore: cast_nullable_to_non_nullable
as int?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,flag: freezed == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as EntryFlag?,starred: freezed == starred ? _self.starred : starred // ignore: cast_nullable_to_non_nullable
as bool?,private: freezed == private ? _self.private : private // ignore: cast_nullable_to_non_nullable
as bool?,purgedAt: freezed == purgedAt ? _self.purgedAt : purgedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,memoryMark: freezed == memoryMark ? _self.memoryMark : memoryMark // ignore: cast_nullable_to_non_nullable
as MemoryMark?,
  ));
}

}


/// Adds pattern-matching-related methods to [Metadata].
extension MetadataPatterns on Metadata {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Metadata value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Metadata() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Metadata value)  $default,){
final _that = this;
switch (_that) {
case _Metadata():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Metadata value)?  $default,){
final _that = this;
switch (_that) {
case _Metadata() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  DateTime dateFrom,  DateTime dateTo,  String? categoryId,  List<String>? labelIds,  int? utcOffset,  String? timezone,  VectorClock? vectorClock,  DateTime? deletedAt,  EntryFlag? flag,  bool? starred,  bool? private, @JsonKey(includeIfNull: false)  DateTime? purgedAt, @JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  MemoryMark? memoryMark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Metadata() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.dateFrom,_that.dateTo,_that.categoryId,_that.labelIds,_that.utcOffset,_that.timezone,_that.vectorClock,_that.deletedAt,_that.flag,_that.starred,_that.private,_that.purgedAt,_that.memoryMark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  DateTime dateFrom,  DateTime dateTo,  String? categoryId,  List<String>? labelIds,  int? utcOffset,  String? timezone,  VectorClock? vectorClock,  DateTime? deletedAt,  EntryFlag? flag,  bool? starred,  bool? private, @JsonKey(includeIfNull: false)  DateTime? purgedAt, @JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  MemoryMark? memoryMark)  $default,) {final _that = this;
switch (_that) {
case _Metadata():
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.dateFrom,_that.dateTo,_that.categoryId,_that.labelIds,_that.utcOffset,_that.timezone,_that.vectorClock,_that.deletedAt,_that.flag,_that.starred,_that.private,_that.purgedAt,_that.memoryMark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime createdAt,  DateTime updatedAt,  DateTime dateFrom,  DateTime dateTo,  String? categoryId,  List<String>? labelIds,  int? utcOffset,  String? timezone,  VectorClock? vectorClock,  DateTime? deletedAt,  EntryFlag? flag,  bool? starred,  bool? private, @JsonKey(includeIfNull: false)  DateTime? purgedAt, @JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  MemoryMark? memoryMark)?  $default,) {final _that = this;
switch (_that) {
case _Metadata() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.dateFrom,_that.dateTo,_that.categoryId,_that.labelIds,_that.utcOffset,_that.timezone,_that.vectorClock,_that.deletedAt,_that.flag,_that.starred,_that.private,_that.purgedAt,_that.memoryMark);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Metadata implements Metadata {
  const _Metadata({required this.id, required this.createdAt, required this.updatedAt, required this.dateFrom, required this.dateTo, this.categoryId,  List<String>? labelIds, this.utcOffset, this.timezone, this.vectorClock, this.deletedAt, this.flag, this.starred, this.private, @JsonKey(includeIfNull: false) this.purgedAt, @JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.memoryMark}): _labelIds = labelIds;
  factory _Metadata.fromJson(Map<String, dynamic> json) => _$MetadataFromJson(json);

@override final  String id;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime dateFrom;
@override final  DateTime dateTo;
@override final  String? categoryId;
 final  List<String>? _labelIds;
@override List<String>? get labelIds {
  final value = _labelIds;
  if (value == null) return null;
  if (_labelIds is EqualUnmodifiableListView) return _labelIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? utcOffset;
@override final  String? timezone;
@override final  VectorClock? vectorClock;
@override final  DateTime? deletedAt;
@override final  EntryFlag? flag;
@override final  bool? starred;
@override final  bool? private;
/// When `JournalDb.purgeDeleted` compacted this deleted entry to a
/// tombstone ([JournalEntityTombstone]). Null on every entry that holds
/// its own fields. Left out of the JSON while null, so every other
/// entry serializes as it did before the field existed.
@override@JsonKey(includeIfNull: false) final  DateTime? purgedAt;
/// The owner's mark on this entry as a memory, set from an opened card
/// in the time tunnel. Left out of the JSON while null, like
/// [purgedAt]; a value a newer build wrote and this one does not know
/// reads as unset.
@override@JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  MemoryMark? memoryMark;

/// Create a copy of Metadata
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MetadataCopyWith<_Metadata> get copyWith => __$MetadataCopyWithImpl<_Metadata>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MetadataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Metadata&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.dateFrom, dateFrom) || other.dateFrom == dateFrom)&&(identical(other.dateTo, dateTo) || other.dateTo == dateTo)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&const DeepCollectionEquality().equals(other.labelIds, _labelIds)&&(identical(other.utcOffset, utcOffset) || other.utcOffset == utcOffset)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.flag, flag) || other.flag == flag)&&(identical(other.starred, starred) || other.starred == starred)&&(identical(other.private, private) || other.private == private)&&(identical(other.purgedAt, purgedAt) || other.purgedAt == purgedAt)&&(identical(other.memoryMark, memoryMark) || other.memoryMark == memoryMark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,updatedAt,dateFrom,dateTo,categoryId,const DeepCollectionEquality().hash(_labelIds),utcOffset,timezone,vectorClock,deletedAt,flag,starred,private,purgedAt,memoryMark);
}

@override
String toString() {
    return 'Metadata(id: $id, createdAt: $createdAt, updatedAt: $updatedAt, dateFrom: $dateFrom, dateTo: $dateTo, categoryId: $categoryId, labelIds: $labelIds, utcOffset: $utcOffset, timezone: $timezone, vectorClock: $vectorClock, deletedAt: $deletedAt, flag: $flag, starred: $starred, private: $private, purgedAt: $purgedAt, memoryMark: $memoryMark)';
}


}

/// @nodoc
abstract mixin class _$MetadataCopyWith<$Res> implements $MetadataCopyWith<$Res> {
  factory _$MetadataCopyWith(_Metadata value, $Res Function(_Metadata) _then) = __$MetadataCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, DateTime dateFrom, DateTime dateTo, String? categoryId, List<String>? labelIds, int? utcOffset, String? timezone, VectorClock? vectorClock, DateTime? deletedAt, EntryFlag? flag, bool? starred, bool? private,@JsonKey(includeIfNull: false) DateTime? purgedAt,@JsonKey(includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) MemoryMark? memoryMark
});




}
/// @nodoc
class __$MetadataCopyWithImpl<$Res>
    implements _$MetadataCopyWith<$Res> {
  __$MetadataCopyWithImpl(this._self, this._then);

  final _Metadata _self;
  final $Res Function(_Metadata) _then;

/// Create a copy of Metadata
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? dateFrom = null,Object? dateTo = null,Object? categoryId = freezed,Object? labelIds = freezed,Object? utcOffset = freezed,Object? timezone = freezed,Object? vectorClock = freezed,Object? deletedAt = freezed,Object? flag = freezed,Object? starred = freezed,Object? private = freezed,Object? purgedAt = freezed,Object? memoryMark = freezed,}) {
  return _then(_Metadata(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dateFrom: null == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime,dateTo: null == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,labelIds: freezed == labelIds ? _self._labelIds : labelIds // ignore: cast_nullable_to_non_nullable
as List<String>?,utcOffset: freezed == utcOffset ? _self.utcOffset : utcOffset // ignore: cast_nullable_to_non_nullable
as int?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,flag: freezed == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as EntryFlag?,starred: freezed == starred ? _self.starred : starred // ignore: cast_nullable_to_non_nullable
as bool?,private: freezed == private ? _self.private : private // ignore: cast_nullable_to_non_nullable
as bool?,purgedAt: freezed == purgedAt ? _self.purgedAt : purgedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,memoryMark: freezed == memoryMark ? _self.memoryMark : memoryMark // ignore: cast_nullable_to_non_nullable
as MemoryMark?,
  ));
}


}


/// @nodoc
mixin _$ImageData {

 DateTime get capturedAt; String get imageId; String get imageFile; String get imageDirectory; Geolocation? get geolocation; AiWorkAttribution? get aiAttribution;/// Base64 ThumbHash of the picture: a few dozen bytes that decode into a
/// blurred stand-in, drawn until the file itself is on disk. A rendering
/// hint only — absent for everything but the demo catalog today, and
/// never required.
 String? get thumbHash;/// When the photo was taken by the satellite clock in its own EXIF (UTC),
/// read at import. Null when the file carried none — a screenshot, a
/// picture a messenger stripped — and for every photo imported before
/// this was read. Never derived from [geolocation], and it says nothing
/// about where; [capturedAt] can be when the file was saved.
@JsonKey(includeIfNull: false) DateTime? get gpsTimestamp;
/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageDataCopyWith<ImageData> get copyWith => _$ImageDataCopyWithImpl<ImageData>(this as ImageData, _$identity);

  /// Serializes this ImageData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ImageData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageData&&(identical(other.capturedAt, _this.capturedAt) || other.capturedAt == _this.capturedAt)&&(identical(other.imageId, _this.imageId) || other.imageId == _this.imageId)&&(identical(other.imageFile, _this.imageFile) || other.imageFile == _this.imageFile)&&(identical(other.imageDirectory, _this.imageDirectory) || other.imageDirectory == _this.imageDirectory)&&(identical(other.geolocation, _this.geolocation) || other.geolocation == _this.geolocation)&&(identical(other.aiAttribution, _this.aiAttribution) || other.aiAttribution == _this.aiAttribution)&&(identical(other.thumbHash, _this.thumbHash) || other.thumbHash == _this.thumbHash)&&(identical(other.gpsTimestamp, _this.gpsTimestamp) || other.gpsTimestamp == _this.gpsTimestamp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImageData;
  return Object.hash(runtimeType,_this.capturedAt,_this.imageId,_this.imageFile,_this.imageDirectory,_this.geolocation,_this.aiAttribution,_this.thumbHash,_this.gpsTimestamp);
}

@override
String toString() {
  final _this = this as ImageData;
  return 'ImageData(capturedAt: ${_this.capturedAt}, imageId: ${_this.imageId}, imageFile: ${_this.imageFile}, imageDirectory: ${_this.imageDirectory}, geolocation: ${_this.geolocation}, aiAttribution: ${_this.aiAttribution}, thumbHash: ${_this.thumbHash}, gpsTimestamp: ${_this.gpsTimestamp})';
}


}

/// @nodoc
abstract mixin class $ImageDataCopyWith<$Res>  {
  factory $ImageDataCopyWith(ImageData value, $Res Function(ImageData) _then) = _$ImageDataCopyWithImpl;
@useResult
$Res call({
 DateTime capturedAt, String imageId, String imageFile, String imageDirectory, Geolocation? geolocation, AiWorkAttribution? aiAttribution, String? thumbHash,@JsonKey(includeIfNull: false) DateTime? gpsTimestamp
});


$GeolocationCopyWith<$Res>? get geolocation;$AiWorkAttributionCopyWith<$Res>? get aiAttribution;

}
/// @nodoc
class _$ImageDataCopyWithImpl<$Res>
    implements $ImageDataCopyWith<$Res> {
  _$ImageDataCopyWithImpl(this._self, this._then);

  final ImageData _self;
  final $Res Function(ImageData) _then;

/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? capturedAt = null,Object? imageId = null,Object? imageFile = null,Object? imageDirectory = null,Object? geolocation = freezed,Object? aiAttribution = freezed,Object? thumbHash = freezed,Object? gpsTimestamp = freezed,}) {
  return _then(ImageData(
capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,imageId: null == imageId ? _self.imageId : imageId // ignore: cast_nullable_to_non_nullable
as String,imageFile: null == imageFile ? _self.imageFile : imageFile // ignore: cast_nullable_to_non_nullable
as String,imageDirectory: null == imageDirectory ? _self.imageDirectory : imageDirectory // ignore: cast_nullable_to_non_nullable
as String,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,aiAttribution: freezed == aiAttribution ? _self.aiAttribution : aiAttribution // ignore: cast_nullable_to_non_nullable
as AiWorkAttribution?,thumbHash: freezed == thumbHash ? _self.thumbHash : thumbHash // ignore: cast_nullable_to_non_nullable
as String?,gpsTimestamp: freezed == gpsTimestamp ? _self.gpsTimestamp : gpsTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiWorkAttributionCopyWith<$Res>? get aiAttribution {
    if (_self.aiAttribution == null) {
    return null;
  }

  return $AiWorkAttributionCopyWith<$Res>(_self.aiAttribution!, (value) {
    return _then(_self.copyWith(aiAttribution: value));
  });
}
}


/// Adds pattern-matching-related methods to [ImageData].
extension ImageDataPatterns on ImageData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageData value)  $default,){
final _that = this;
switch (_that) {
case _ImageData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageData value)?  $default,){
final _that = this;
switch (_that) {
case _ImageData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime capturedAt,  String imageId,  String imageFile,  String imageDirectory,  Geolocation? geolocation,  AiWorkAttribution? aiAttribution,  String? thumbHash, @JsonKey(includeIfNull: false)  DateTime? gpsTimestamp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageData() when $default != null:
return $default(_that.capturedAt,_that.imageId,_that.imageFile,_that.imageDirectory,_that.geolocation,_that.aiAttribution,_that.thumbHash,_that.gpsTimestamp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime capturedAt,  String imageId,  String imageFile,  String imageDirectory,  Geolocation? geolocation,  AiWorkAttribution? aiAttribution,  String? thumbHash, @JsonKey(includeIfNull: false)  DateTime? gpsTimestamp)  $default,) {final _that = this;
switch (_that) {
case _ImageData():
return $default(_that.capturedAt,_that.imageId,_that.imageFile,_that.imageDirectory,_that.geolocation,_that.aiAttribution,_that.thumbHash,_that.gpsTimestamp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime capturedAt,  String imageId,  String imageFile,  String imageDirectory,  Geolocation? geolocation,  AiWorkAttribution? aiAttribution,  String? thumbHash, @JsonKey(includeIfNull: false)  DateTime? gpsTimestamp)?  $default,) {final _that = this;
switch (_that) {
case _ImageData() when $default != null:
return $default(_that.capturedAt,_that.imageId,_that.imageFile,_that.imageDirectory,_that.geolocation,_that.aiAttribution,_that.thumbHash,_that.gpsTimestamp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImageData implements ImageData {
  const _ImageData({required this.capturedAt, required this.imageId, required this.imageFile, required this.imageDirectory, this.geolocation, this.aiAttribution, this.thumbHash, @JsonKey(includeIfNull: false) this.gpsTimestamp});
  factory _ImageData.fromJson(Map<String, dynamic> json) => _$ImageDataFromJson(json);

@override final  DateTime capturedAt;
@override final  String imageId;
@override final  String imageFile;
@override final  String imageDirectory;
@override final  Geolocation? geolocation;
@override final  AiWorkAttribution? aiAttribution;
/// Base64 ThumbHash of the picture: a few dozen bytes that decode into a
/// blurred stand-in, drawn until the file itself is on disk. A rendering
/// hint only — absent for everything but the demo catalog today, and
/// never required.
@override final  String? thumbHash;
/// When the photo was taken by the satellite clock in its own EXIF (UTC),
/// read at import. Null when the file carried none — a screenshot, a
/// picture a messenger stripped — and for every photo imported before
/// this was read. Never derived from [geolocation], and it says nothing
/// about where; [capturedAt] can be when the file was saved.
@override@JsonKey(includeIfNull: false) final  DateTime? gpsTimestamp;

/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageDataCopyWith<_ImageData> get copyWith => __$ImageDataCopyWithImpl<_ImageData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImageDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageData&&(identical(other.capturedAt, capturedAt) || other.capturedAt == capturedAt)&&(identical(other.imageId, imageId) || other.imageId == imageId)&&(identical(other.imageFile, imageFile) || other.imageFile == imageFile)&&(identical(other.imageDirectory, imageDirectory) || other.imageDirectory == imageDirectory)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation)&&(identical(other.aiAttribution, aiAttribution) || other.aiAttribution == aiAttribution)&&(identical(other.thumbHash, thumbHash) || other.thumbHash == thumbHash)&&(identical(other.gpsTimestamp, gpsTimestamp) || other.gpsTimestamp == gpsTimestamp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,capturedAt,imageId,imageFile,imageDirectory,geolocation,aiAttribution,thumbHash,gpsTimestamp);
}

@override
String toString() {
    return 'ImageData(capturedAt: $capturedAt, imageId: $imageId, imageFile: $imageFile, imageDirectory: $imageDirectory, geolocation: $geolocation, aiAttribution: $aiAttribution, thumbHash: $thumbHash, gpsTimestamp: $gpsTimestamp)';
}


}

/// @nodoc
abstract mixin class _$ImageDataCopyWith<$Res> implements $ImageDataCopyWith<$Res> {
  factory _$ImageDataCopyWith(_ImageData value, $Res Function(_ImageData) _then) = __$ImageDataCopyWithImpl;
@override @useResult
$Res call({
 DateTime capturedAt, String imageId, String imageFile, String imageDirectory, Geolocation? geolocation, AiWorkAttribution? aiAttribution, String? thumbHash,@JsonKey(includeIfNull: false) DateTime? gpsTimestamp
});


@override $GeolocationCopyWith<$Res>? get geolocation;@override $AiWorkAttributionCopyWith<$Res>? get aiAttribution;

}
/// @nodoc
class __$ImageDataCopyWithImpl<$Res>
    implements _$ImageDataCopyWith<$Res> {
  __$ImageDataCopyWithImpl(this._self, this._then);

  final _ImageData _self;
  final $Res Function(_ImageData) _then;

/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? capturedAt = null,Object? imageId = null,Object? imageFile = null,Object? imageDirectory = null,Object? geolocation = freezed,Object? aiAttribution = freezed,Object? thumbHash = freezed,Object? gpsTimestamp = freezed,}) {
  return _then(_ImageData(
capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,imageId: null == imageId ? _self.imageId : imageId // ignore: cast_nullable_to_non_nullable
as String,imageFile: null == imageFile ? _self.imageFile : imageFile // ignore: cast_nullable_to_non_nullable
as String,imageDirectory: null == imageDirectory ? _self.imageDirectory : imageDirectory // ignore: cast_nullable_to_non_nullable
as String,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,aiAttribution: freezed == aiAttribution ? _self.aiAttribution : aiAttribution // ignore: cast_nullable_to_non_nullable
as AiWorkAttribution?,thumbHash: freezed == thumbHash ? _self.thumbHash : thumbHash // ignore: cast_nullable_to_non_nullable
as String?,gpsTimestamp: freezed == gpsTimestamp ? _self.gpsTimestamp : gpsTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}/// Create a copy of ImageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiWorkAttributionCopyWith<$Res>? get aiAttribution {
    if (_self.aiAttribution == null) {
    return null;
  }

  return $AiWorkAttributionCopyWith<$Res>(_self.aiAttribution!, (value) {
    return _then(_self.copyWith(aiAttribution: value));
  });
}
}


/// @nodoc
mixin _$VideoData {

 DateTime get capturedAt; String get videoFile;/// Documents-relative, with a leading and a trailing slash, like
/// [ImageData.imageDirectory].
 String get videoDirectory;/// Null when the file does not say, or no player has opened it yet.
 Duration? get duration;
/// Create a copy of VideoData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VideoDataCopyWith<VideoData> get copyWith => _$VideoDataCopyWithImpl<VideoData>(this as VideoData, _$identity);

  /// Serializes this VideoData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VideoData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VideoData&&(identical(other.capturedAt, _this.capturedAt) || other.capturedAt == _this.capturedAt)&&(identical(other.videoFile, _this.videoFile) || other.videoFile == _this.videoFile)&&(identical(other.videoDirectory, _this.videoDirectory) || other.videoDirectory == _this.videoDirectory)&&(identical(other.duration, _this.duration) || other.duration == _this.duration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VideoData;
  return Object.hash(runtimeType,_this.capturedAt,_this.videoFile,_this.videoDirectory,_this.duration);
}

@override
String toString() {
  final _this = this as VideoData;
  return 'VideoData(capturedAt: ${_this.capturedAt}, videoFile: ${_this.videoFile}, videoDirectory: ${_this.videoDirectory}, duration: ${_this.duration})';
}


}

/// @nodoc
abstract mixin class $VideoDataCopyWith<$Res>  {
  factory $VideoDataCopyWith(VideoData value, $Res Function(VideoData) _then) = _$VideoDataCopyWithImpl;
@useResult
$Res call({
 DateTime capturedAt, String videoFile, String videoDirectory, Duration? duration
});




}
/// @nodoc
class _$VideoDataCopyWithImpl<$Res>
    implements $VideoDataCopyWith<$Res> {
  _$VideoDataCopyWithImpl(this._self, this._then);

  final VideoData _self;
  final $Res Function(VideoData) _then;

/// Create a copy of VideoData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? capturedAt = null,Object? videoFile = null,Object? videoDirectory = null,Object? duration = freezed,}) {
  return _then(VideoData(
capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,videoFile: null == videoFile ? _self.videoFile : videoFile // ignore: cast_nullable_to_non_nullable
as String,videoDirectory: null == videoDirectory ? _self.videoDirectory : videoDirectory // ignore: cast_nullable_to_non_nullable
as String,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}

}


/// Adds pattern-matching-related methods to [VideoData].
extension VideoDataPatterns on VideoData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VideoData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VideoData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VideoData value)  $default,){
final _that = this;
switch (_that) {
case _VideoData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VideoData value)?  $default,){
final _that = this;
switch (_that) {
case _VideoData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime capturedAt,  String videoFile,  String videoDirectory,  Duration? duration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VideoData() when $default != null:
return $default(_that.capturedAt,_that.videoFile,_that.videoDirectory,_that.duration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime capturedAt,  String videoFile,  String videoDirectory,  Duration? duration)  $default,) {final _that = this;
switch (_that) {
case _VideoData():
return $default(_that.capturedAt,_that.videoFile,_that.videoDirectory,_that.duration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime capturedAt,  String videoFile,  String videoDirectory,  Duration? duration)?  $default,) {final _that = this;
switch (_that) {
case _VideoData() when $default != null:
return $default(_that.capturedAt,_that.videoFile,_that.videoDirectory,_that.duration);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VideoData implements VideoData {
  const _VideoData({required this.capturedAt, required this.videoFile, required this.videoDirectory, this.duration});
  factory _VideoData.fromJson(Map<String, dynamic> json) => _$VideoDataFromJson(json);

@override final  DateTime capturedAt;
@override final  String videoFile;
/// Documents-relative, with a leading and a trailing slash, like
/// [ImageData.imageDirectory].
@override final  String videoDirectory;
/// Null when the file does not say, or no player has opened it yet.
@override final  Duration? duration;

/// Create a copy of VideoData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VideoDataCopyWith<_VideoData> get copyWith => __$VideoDataCopyWithImpl<_VideoData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VideoDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VideoData&&(identical(other.capturedAt, capturedAt) || other.capturedAt == capturedAt)&&(identical(other.videoFile, videoFile) || other.videoFile == videoFile)&&(identical(other.videoDirectory, videoDirectory) || other.videoDirectory == videoDirectory)&&(identical(other.duration, duration) || other.duration == duration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,capturedAt,videoFile,videoDirectory,duration);
}

@override
String toString() {
    return 'VideoData(capturedAt: $capturedAt, videoFile: $videoFile, videoDirectory: $videoDirectory, duration: $duration)';
}


}

/// @nodoc
abstract mixin class _$VideoDataCopyWith<$Res> implements $VideoDataCopyWith<$Res> {
  factory _$VideoDataCopyWith(_VideoData value, $Res Function(_VideoData) _then) = __$VideoDataCopyWithImpl;
@override @useResult
$Res call({
 DateTime capturedAt, String videoFile, String videoDirectory, Duration? duration
});




}
/// @nodoc
class __$VideoDataCopyWithImpl<$Res>
    implements _$VideoDataCopyWith<$Res> {
  __$VideoDataCopyWithImpl(this._self, this._then);

  final _VideoData _self;
  final $Res Function(_VideoData) _then;

/// Create a copy of VideoData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? capturedAt = null,Object? videoFile = null,Object? videoDirectory = null,Object? duration = freezed,}) {
  return _then(_VideoData(
capturedAt: null == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime,videoFile: null == videoFile ? _self.videoFile : videoFile // ignore: cast_nullable_to_non_nullable
as String,videoDirectory: null == videoDirectory ? _self.videoDirectory : videoDirectory // ignore: cast_nullable_to_non_nullable
as String,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}


/// @nodoc
mixin _$AudioData {

 DateTime get dateFrom; DateTime get dateTo; String get audioFile; String get audioDirectory; Duration get duration; bool get autoTranscribeWasActive; String? get language; List<AudioTranscript>? get transcripts; Map<String, AudioTranscriptTiming> get transcriptTimings; DayAudioContext? get dayContext;/// The calendar day the recording is about, as that day's UTC midnight
/// (`GoalWindow.dayUtc`), when someone said so: the user on the
/// recording's row, or a goal's coach from a recording that names one
/// earlier day. Never derived from when it was made, which `dateFrom`
/// keeps. Null for a recording nobody filed, which reads as its own day.
@JsonKey(includeIfNull: false) DateTime? get referencedDay;/// True while a goal check-in recorded for [referencedDay] waits for the
/// user to confirm it (ADR 0251): it is kept, synced and transcribed, and
/// counts for nothing. Null for every other recording.
@JsonKey(includeIfNull: false) bool? get unconfirmed;/// The passage worth hearing again, chosen by an agent or the user. Null
/// while nobody has looked for one.
@JsonKey(includeIfNull: false) AudioHighlight? get highlight;
/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioDataCopyWith<AudioData> get copyWith => _$AudioDataCopyWithImpl<AudioData>(this as AudioData, _$identity);

  /// Serializes this AudioData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AudioData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioData&&(identical(other.dateFrom, _this.dateFrom) || other.dateFrom == _this.dateFrom)&&(identical(other.dateTo, _this.dateTo) || other.dateTo == _this.dateTo)&&(identical(other.audioFile, _this.audioFile) || other.audioFile == _this.audioFile)&&(identical(other.audioDirectory, _this.audioDirectory) || other.audioDirectory == _this.audioDirectory)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.autoTranscribeWasActive, _this.autoTranscribeWasActive) || other.autoTranscribeWasActive == _this.autoTranscribeWasActive)&&(identical(other.language, _this.language) || other.language == _this.language)&&const DeepCollectionEquality().equals(other.transcripts, _this.transcripts)&&const DeepCollectionEquality().equals(other.transcriptTimings, _this.transcriptTimings)&&(identical(other.dayContext, _this.dayContext) || other.dayContext == _this.dayContext)&&(identical(other.referencedDay, _this.referencedDay) || other.referencedDay == _this.referencedDay)&&(identical(other.unconfirmed, _this.unconfirmed) || other.unconfirmed == _this.unconfirmed)&&(identical(other.highlight, _this.highlight) || other.highlight == _this.highlight));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AudioData;
  return Object.hash(runtimeType,_this.dateFrom,_this.dateTo,_this.audioFile,_this.audioDirectory,_this.duration,_this.autoTranscribeWasActive,_this.language,const DeepCollectionEquality().hash(_this.transcripts),const DeepCollectionEquality().hash(_this.transcriptTimings),_this.dayContext,_this.referencedDay,_this.unconfirmed,_this.highlight);
}

@override
String toString() {
  final _this = this as AudioData;
  return 'AudioData(dateFrom: ${_this.dateFrom}, dateTo: ${_this.dateTo}, audioFile: ${_this.audioFile}, audioDirectory: ${_this.audioDirectory}, duration: ${_this.duration}, autoTranscribeWasActive: ${_this.autoTranscribeWasActive}, language: ${_this.language}, transcripts: ${_this.transcripts}, transcriptTimings: ${_this.transcriptTimings}, dayContext: ${_this.dayContext}, referencedDay: ${_this.referencedDay}, unconfirmed: ${_this.unconfirmed}, highlight: ${_this.highlight})';
}


}

/// @nodoc
abstract mixin class $AudioDataCopyWith<$Res>  {
  factory $AudioDataCopyWith(AudioData value, $Res Function(AudioData) _then) = _$AudioDataCopyWithImpl;
@useResult
$Res call({
 DateTime dateFrom, DateTime dateTo, String audioFile, String audioDirectory, Duration duration, bool autoTranscribeWasActive, String? language, List<AudioTranscript>? transcripts, Map<String, AudioTranscriptTiming> transcriptTimings, DayAudioContext? dayContext,@JsonKey(includeIfNull: false) DateTime? referencedDay,@JsonKey(includeIfNull: false) bool? unconfirmed,@JsonKey(includeIfNull: false) AudioHighlight? highlight
});


$DayAudioContextCopyWith<$Res>? get dayContext;$AudioHighlightCopyWith<$Res>? get highlight;

}
/// @nodoc
class _$AudioDataCopyWithImpl<$Res>
    implements $AudioDataCopyWith<$Res> {
  _$AudioDataCopyWithImpl(this._self, this._then);

  final AudioData _self;
  final $Res Function(AudioData) _then;

/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dateFrom = null,Object? dateTo = null,Object? audioFile = null,Object? audioDirectory = null,Object? duration = null,Object? autoTranscribeWasActive = null,Object? language = freezed,Object? transcripts = freezed,Object? transcriptTimings = null,Object? dayContext = freezed,Object? referencedDay = freezed,Object? unconfirmed = freezed,Object? highlight = freezed,}) {
  return _then(AudioData(
dateFrom: null == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime,dateTo: null == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime,audioFile: null == audioFile ? _self.audioFile : audioFile // ignore: cast_nullable_to_non_nullable
as String,audioDirectory: null == audioDirectory ? _self.audioDirectory : audioDirectory // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,autoTranscribeWasActive: null == autoTranscribeWasActive ? _self.autoTranscribeWasActive : autoTranscribeWasActive // ignore: cast_nullable_to_non_nullable
as bool,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,transcripts: freezed == transcripts ? _self.transcripts : transcripts // ignore: cast_nullable_to_non_nullable
as List<AudioTranscript>?,transcriptTimings: null == transcriptTimings ? _self.transcriptTimings : transcriptTimings // ignore: cast_nullable_to_non_nullable
as Map<String, AudioTranscriptTiming>,dayContext: freezed == dayContext ? _self.dayContext : dayContext // ignore: cast_nullable_to_non_nullable
as DayAudioContext?,referencedDay: freezed == referencedDay ? _self.referencedDay : referencedDay // ignore: cast_nullable_to_non_nullable
as DateTime?,unconfirmed: freezed == unconfirmed ? _self.unconfirmed : unconfirmed // ignore: cast_nullable_to_non_nullable
as bool?,highlight: freezed == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as AudioHighlight?,
  ));
}
/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayAudioContextCopyWith<$Res>? get dayContext {
    if (_self.dayContext == null) {
    return null;
  }

  return $DayAudioContextCopyWith<$Res>(_self.dayContext!, (value) {
    return _then(_self.copyWith(dayContext: value));
  });
}/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AudioHighlightCopyWith<$Res>? get highlight {
    if (_self.highlight == null) {
    return null;
  }

  return $AudioHighlightCopyWith<$Res>(_self.highlight!, (value) {
    return _then(_self.copyWith(highlight: value));
  });
}
}


/// Adds pattern-matching-related methods to [AudioData].
extension AudioDataPatterns on AudioData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioData value)  $default,){
final _that = this;
switch (_that) {
case _AudioData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioData value)?  $default,){
final _that = this;
switch (_that) {
case _AudioData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime dateFrom,  DateTime dateTo,  String audioFile,  String audioDirectory,  Duration duration,  bool autoTranscribeWasActive,  String? language,  List<AudioTranscript>? transcripts,  Map<String, AudioTranscriptTiming> transcriptTimings,  DayAudioContext? dayContext, @JsonKey(includeIfNull: false)  DateTime? referencedDay, @JsonKey(includeIfNull: false)  bool? unconfirmed, @JsonKey(includeIfNull: false)  AudioHighlight? highlight)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioData() when $default != null:
return $default(_that.dateFrom,_that.dateTo,_that.audioFile,_that.audioDirectory,_that.duration,_that.autoTranscribeWasActive,_that.language,_that.transcripts,_that.transcriptTimings,_that.dayContext,_that.referencedDay,_that.unconfirmed,_that.highlight);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime dateFrom,  DateTime dateTo,  String audioFile,  String audioDirectory,  Duration duration,  bool autoTranscribeWasActive,  String? language,  List<AudioTranscript>? transcripts,  Map<String, AudioTranscriptTiming> transcriptTimings,  DayAudioContext? dayContext, @JsonKey(includeIfNull: false)  DateTime? referencedDay, @JsonKey(includeIfNull: false)  bool? unconfirmed, @JsonKey(includeIfNull: false)  AudioHighlight? highlight)  $default,) {final _that = this;
switch (_that) {
case _AudioData():
return $default(_that.dateFrom,_that.dateTo,_that.audioFile,_that.audioDirectory,_that.duration,_that.autoTranscribeWasActive,_that.language,_that.transcripts,_that.transcriptTimings,_that.dayContext,_that.referencedDay,_that.unconfirmed,_that.highlight);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime dateFrom,  DateTime dateTo,  String audioFile,  String audioDirectory,  Duration duration,  bool autoTranscribeWasActive,  String? language,  List<AudioTranscript>? transcripts,  Map<String, AudioTranscriptTiming> transcriptTimings,  DayAudioContext? dayContext, @JsonKey(includeIfNull: false)  DateTime? referencedDay, @JsonKey(includeIfNull: false)  bool? unconfirmed, @JsonKey(includeIfNull: false)  AudioHighlight? highlight)?  $default,) {final _that = this;
switch (_that) {
case _AudioData() when $default != null:
return $default(_that.dateFrom,_that.dateTo,_that.audioFile,_that.audioDirectory,_that.duration,_that.autoTranscribeWasActive,_that.language,_that.transcripts,_that.transcriptTimings,_that.dayContext,_that.referencedDay,_that.unconfirmed,_that.highlight);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AudioData implements AudioData {
  const _AudioData({required this.dateFrom, required this.dateTo, required this.audioFile, required this.audioDirectory, required this.duration, this.autoTranscribeWasActive = false, this.language,  List<AudioTranscript>? transcripts,  Map<String, AudioTranscriptTiming> transcriptTimings = const <String, AudioTranscriptTiming>{}, this.dayContext, @JsonKey(includeIfNull: false) this.referencedDay, @JsonKey(includeIfNull: false) this.unconfirmed, @JsonKey(includeIfNull: false) this.highlight}): _transcripts = transcripts,_transcriptTimings = transcriptTimings;
  factory _AudioData.fromJson(Map<String, dynamic> json) => _$AudioDataFromJson(json);

@override final  DateTime dateFrom;
@override final  DateTime dateTo;
@override final  String audioFile;
@override final  String audioDirectory;
@override final  Duration duration;
@override@JsonKey() final  bool autoTranscribeWasActive;
@override final  String? language;
 final  List<AudioTranscript>? _transcripts;
@override List<AudioTranscript>? get transcripts {
  final value = _transcripts;
  if (value == null) return null;
  if (_transcripts is EqualUnmodifiableListView) return _transcripts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  Map<String, AudioTranscriptTiming> _transcriptTimings;
@override@JsonKey() Map<String, AudioTranscriptTiming> get transcriptTimings {
  if (_transcriptTimings is EqualUnmodifiableMapView) return _transcriptTimings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_transcriptTimings);
}

@override final  DayAudioContext? dayContext;
/// The calendar day the recording is about, as that day's UTC midnight
/// (`GoalWindow.dayUtc`), when someone said so: the user on the
/// recording's row, or a goal's coach from a recording that names one
/// earlier day. Never derived from when it was made, which `dateFrom`
/// keeps. Null for a recording nobody filed, which reads as its own day.
@override@JsonKey(includeIfNull: false) final  DateTime? referencedDay;
/// True while a goal check-in recorded for [referencedDay] waits for the
/// user to confirm it (ADR 0251): it is kept, synced and transcribed, and
/// counts for nothing. Null for every other recording.
@override@JsonKey(includeIfNull: false) final  bool? unconfirmed;
/// The passage worth hearing again, chosen by an agent or the user. Null
/// while nobody has looked for one.
@override@JsonKey(includeIfNull: false) final  AudioHighlight? highlight;

/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioDataCopyWith<_AudioData> get copyWith => __$AudioDataCopyWithImpl<_AudioData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioData&&(identical(other.dateFrom, dateFrom) || other.dateFrom == dateFrom)&&(identical(other.dateTo, dateTo) || other.dateTo == dateTo)&&(identical(other.audioFile, audioFile) || other.audioFile == audioFile)&&(identical(other.audioDirectory, audioDirectory) || other.audioDirectory == audioDirectory)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.autoTranscribeWasActive, autoTranscribeWasActive) || other.autoTranscribeWasActive == autoTranscribeWasActive)&&(identical(other.language, language) || other.language == language)&&const DeepCollectionEquality().equals(other.transcripts, _transcripts)&&const DeepCollectionEquality().equals(other.transcriptTimings, _transcriptTimings)&&(identical(other.dayContext, dayContext) || other.dayContext == dayContext)&&(identical(other.referencedDay, referencedDay) || other.referencedDay == referencedDay)&&(identical(other.unconfirmed, unconfirmed) || other.unconfirmed == unconfirmed)&&(identical(other.highlight, highlight) || other.highlight == highlight));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dateFrom,dateTo,audioFile,audioDirectory,duration,autoTranscribeWasActive,language,const DeepCollectionEquality().hash(_transcripts),const DeepCollectionEquality().hash(_transcriptTimings),dayContext,referencedDay,unconfirmed,highlight);
}

@override
String toString() {
    return 'AudioData(dateFrom: $dateFrom, dateTo: $dateTo, audioFile: $audioFile, audioDirectory: $audioDirectory, duration: $duration, autoTranscribeWasActive: $autoTranscribeWasActive, language: $language, transcripts: $transcripts, transcriptTimings: $transcriptTimings, dayContext: $dayContext, referencedDay: $referencedDay, unconfirmed: $unconfirmed, highlight: $highlight)';
}


}

/// @nodoc
abstract mixin class _$AudioDataCopyWith<$Res> implements $AudioDataCopyWith<$Res> {
  factory _$AudioDataCopyWith(_AudioData value, $Res Function(_AudioData) _then) = __$AudioDataCopyWithImpl;
@override @useResult
$Res call({
 DateTime dateFrom, DateTime dateTo, String audioFile, String audioDirectory, Duration duration, bool autoTranscribeWasActive, String? language, List<AudioTranscript>? transcripts, Map<String, AudioTranscriptTiming> transcriptTimings, DayAudioContext? dayContext,@JsonKey(includeIfNull: false) DateTime? referencedDay,@JsonKey(includeIfNull: false) bool? unconfirmed,@JsonKey(includeIfNull: false) AudioHighlight? highlight
});


@override $DayAudioContextCopyWith<$Res>? get dayContext;@override $AudioHighlightCopyWith<$Res>? get highlight;

}
/// @nodoc
class __$AudioDataCopyWithImpl<$Res>
    implements _$AudioDataCopyWith<$Res> {
  __$AudioDataCopyWithImpl(this._self, this._then);

  final _AudioData _self;
  final $Res Function(_AudioData) _then;

/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dateFrom = null,Object? dateTo = null,Object? audioFile = null,Object? audioDirectory = null,Object? duration = null,Object? autoTranscribeWasActive = null,Object? language = freezed,Object? transcripts = freezed,Object? transcriptTimings = null,Object? dayContext = freezed,Object? referencedDay = freezed,Object? unconfirmed = freezed,Object? highlight = freezed,}) {
  return _then(_AudioData(
dateFrom: null == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime,dateTo: null == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime,audioFile: null == audioFile ? _self.audioFile : audioFile // ignore: cast_nullable_to_non_nullable
as String,audioDirectory: null == audioDirectory ? _self.audioDirectory : audioDirectory // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,autoTranscribeWasActive: null == autoTranscribeWasActive ? _self.autoTranscribeWasActive : autoTranscribeWasActive // ignore: cast_nullable_to_non_nullable
as bool,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,transcripts: freezed == transcripts ? _self._transcripts : transcripts // ignore: cast_nullable_to_non_nullable
as List<AudioTranscript>?,transcriptTimings: null == transcriptTimings ? _self._transcriptTimings : transcriptTimings // ignore: cast_nullable_to_non_nullable
as Map<String, AudioTranscriptTiming>,dayContext: freezed == dayContext ? _self.dayContext : dayContext // ignore: cast_nullable_to_non_nullable
as DayAudioContext?,referencedDay: freezed == referencedDay ? _self.referencedDay : referencedDay // ignore: cast_nullable_to_non_nullable
as DateTime?,unconfirmed: freezed == unconfirmed ? _self.unconfirmed : unconfirmed // ignore: cast_nullable_to_non_nullable
as bool?,highlight: freezed == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as AudioHighlight?,
  ));
}

/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayAudioContextCopyWith<$Res>? get dayContext {
    if (_self.dayContext == null) {
    return null;
  }

  return $DayAudioContextCopyWith<$Res>(_self.dayContext!, (value) {
    return _then(_self.copyWith(dayContext: value));
  });
}/// Create a copy of AudioData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AudioHighlightCopyWith<$Res>? get highlight {
    if (_self.highlight == null) {
    return null;
  }

  return $AudioHighlightCopyWith<$Res>(_self.highlight!, (value) {
    return _then(_self.copyWith(highlight: value));
  });
}
}


/// @nodoc
mixin _$AudioTranscript {

 DateTime get created; String get library; String get model; String get detectedLanguage; String get transcript; Duration? get processingTime; String? get id; AiWorkAttribution? get aiAttribution; String? get processingJobId;/// Proposed replacements for words of [transcript], which itself stays
/// as heard. Left out of the JSON while there are none.
@JsonKey(includeIfNull: false) List<TranscriptCorrection>? get corrections;/// Set while the recording's summary is held back for the pending
/// [corrections]: deciding the last one writes it.
@JsonKey(includeIfNull: false) bool? get summaryAwaitsReview;
/// Create a copy of AudioTranscript
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioTranscriptCopyWith<AudioTranscript> get copyWith => _$AudioTranscriptCopyWithImpl<AudioTranscript>(this as AudioTranscript, _$identity);

  /// Serializes this AudioTranscript to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AudioTranscript;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioTranscript&&(identical(other.created, _this.created) || other.created == _this.created)&&(identical(other.library, _this.library) || other.library == _this.library)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.detectedLanguage, _this.detectedLanguage) || other.detectedLanguage == _this.detectedLanguage)&&(identical(other.transcript, _this.transcript) || other.transcript == _this.transcript)&&(identical(other.processingTime, _this.processingTime) || other.processingTime == _this.processingTime)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.aiAttribution, _this.aiAttribution) || other.aiAttribution == _this.aiAttribution)&&(identical(other.processingJobId, _this.processingJobId) || other.processingJobId == _this.processingJobId)&&const DeepCollectionEquality().equals(other.corrections, _this.corrections)&&(identical(other.summaryAwaitsReview, _this.summaryAwaitsReview) || other.summaryAwaitsReview == _this.summaryAwaitsReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AudioTranscript;
  return Object.hash(runtimeType,_this.created,_this.library,_this.model,_this.detectedLanguage,_this.transcript,_this.processingTime,_this.id,_this.aiAttribution,_this.processingJobId,const DeepCollectionEquality().hash(_this.corrections),_this.summaryAwaitsReview);
}

@override
String toString() {
  final _this = this as AudioTranscript;
  return 'AudioTranscript(created: ${_this.created}, library: ${_this.library}, model: ${_this.model}, detectedLanguage: ${_this.detectedLanguage}, transcript: ${_this.transcript}, processingTime: ${_this.processingTime}, id: ${_this.id}, aiAttribution: ${_this.aiAttribution}, processingJobId: ${_this.processingJobId}, corrections: ${_this.corrections}, summaryAwaitsReview: ${_this.summaryAwaitsReview})';
}


}

/// @nodoc
abstract mixin class $AudioTranscriptCopyWith<$Res>  {
  factory $AudioTranscriptCopyWith(AudioTranscript value, $Res Function(AudioTranscript) _then) = _$AudioTranscriptCopyWithImpl;
@useResult
$Res call({
 DateTime created, String library, String model, String detectedLanguage, String transcript, Duration? processingTime, String? id, AiWorkAttribution? aiAttribution, String? processingJobId,@JsonKey(includeIfNull: false) List<TranscriptCorrection>? corrections,@JsonKey(includeIfNull: false) bool? summaryAwaitsReview
});


$AiWorkAttributionCopyWith<$Res>? get aiAttribution;

}
/// @nodoc
class _$AudioTranscriptCopyWithImpl<$Res>
    implements $AudioTranscriptCopyWith<$Res> {
  _$AudioTranscriptCopyWithImpl(this._self, this._then);

  final AudioTranscript _self;
  final $Res Function(AudioTranscript) _then;

/// Create a copy of AudioTranscript
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? created = null,Object? library = null,Object? model = null,Object? detectedLanguage = null,Object? transcript = null,Object? processingTime = freezed,Object? id = freezed,Object? aiAttribution = freezed,Object? processingJobId = freezed,Object? corrections = freezed,Object? summaryAwaitsReview = freezed,}) {
  return _then(AudioTranscript(
created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as DateTime,library: null == library ? _self.library : library // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,detectedLanguage: null == detectedLanguage ? _self.detectedLanguage : detectedLanguage // ignore: cast_nullable_to_non_nullable
as String,transcript: null == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String,processingTime: freezed == processingTime ? _self.processingTime : processingTime // ignore: cast_nullable_to_non_nullable
as Duration?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,aiAttribution: freezed == aiAttribution ? _self.aiAttribution : aiAttribution // ignore: cast_nullable_to_non_nullable
as AiWorkAttribution?,processingJobId: freezed == processingJobId ? _self.processingJobId : processingJobId // ignore: cast_nullable_to_non_nullable
as String?,corrections: freezed == corrections ? _self.corrections : corrections // ignore: cast_nullable_to_non_nullable
as List<TranscriptCorrection>?,summaryAwaitsReview: freezed == summaryAwaitsReview ? _self.summaryAwaitsReview : summaryAwaitsReview // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of AudioTranscript
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiWorkAttributionCopyWith<$Res>? get aiAttribution {
    if (_self.aiAttribution == null) {
    return null;
  }

  return $AiWorkAttributionCopyWith<$Res>(_self.aiAttribution!, (value) {
    return _then(_self.copyWith(aiAttribution: value));
  });
}
}


/// Adds pattern-matching-related methods to [AudioTranscript].
extension AudioTranscriptPatterns on AudioTranscript {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioTranscript value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioTranscript() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioTranscript value)  $default,){
final _that = this;
switch (_that) {
case _AudioTranscript():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioTranscript value)?  $default,){
final _that = this;
switch (_that) {
case _AudioTranscript() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime created,  String library,  String model,  String detectedLanguage,  String transcript,  Duration? processingTime,  String? id,  AiWorkAttribution? aiAttribution,  String? processingJobId, @JsonKey(includeIfNull: false)  List<TranscriptCorrection>? corrections, @JsonKey(includeIfNull: false)  bool? summaryAwaitsReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioTranscript() when $default != null:
return $default(_that.created,_that.library,_that.model,_that.detectedLanguage,_that.transcript,_that.processingTime,_that.id,_that.aiAttribution,_that.processingJobId,_that.corrections,_that.summaryAwaitsReview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime created,  String library,  String model,  String detectedLanguage,  String transcript,  Duration? processingTime,  String? id,  AiWorkAttribution? aiAttribution,  String? processingJobId, @JsonKey(includeIfNull: false)  List<TranscriptCorrection>? corrections, @JsonKey(includeIfNull: false)  bool? summaryAwaitsReview)  $default,) {final _that = this;
switch (_that) {
case _AudioTranscript():
return $default(_that.created,_that.library,_that.model,_that.detectedLanguage,_that.transcript,_that.processingTime,_that.id,_that.aiAttribution,_that.processingJobId,_that.corrections,_that.summaryAwaitsReview);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime created,  String library,  String model,  String detectedLanguage,  String transcript,  Duration? processingTime,  String? id,  AiWorkAttribution? aiAttribution,  String? processingJobId, @JsonKey(includeIfNull: false)  List<TranscriptCorrection>? corrections, @JsonKey(includeIfNull: false)  bool? summaryAwaitsReview)?  $default,) {final _that = this;
switch (_that) {
case _AudioTranscript() when $default != null:
return $default(_that.created,_that.library,_that.model,_that.detectedLanguage,_that.transcript,_that.processingTime,_that.id,_that.aiAttribution,_that.processingJobId,_that.corrections,_that.summaryAwaitsReview);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AudioTranscript implements AudioTranscript {
  const _AudioTranscript({required this.created, required this.library, required this.model, required this.detectedLanguage, required this.transcript, this.processingTime, this.id, this.aiAttribution, this.processingJobId, @JsonKey(includeIfNull: false)  List<TranscriptCorrection>? corrections, @JsonKey(includeIfNull: false) this.summaryAwaitsReview}): _corrections = corrections;
  factory _AudioTranscript.fromJson(Map<String, dynamic> json) => _$AudioTranscriptFromJson(json);

@override final  DateTime created;
@override final  String library;
@override final  String model;
@override final  String detectedLanguage;
@override final  String transcript;
@override final  Duration? processingTime;
@override final  String? id;
@override final  AiWorkAttribution? aiAttribution;
@override final  String? processingJobId;
/// Proposed replacements for words of [transcript], which itself stays
/// as heard. Left out of the JSON while there are none.
 final  List<TranscriptCorrection>? _corrections;
/// Proposed replacements for words of [transcript], which itself stays
/// as heard. Left out of the JSON while there are none.
@override@JsonKey(includeIfNull: false) List<TranscriptCorrection>? get corrections {
  final value = _corrections;
  if (value == null) return null;
  if (_corrections is EqualUnmodifiableListView) return _corrections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Set while the recording's summary is held back for the pending
/// [corrections]: deciding the last one writes it.
@override@JsonKey(includeIfNull: false) final  bool? summaryAwaitsReview;

/// Create a copy of AudioTranscript
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioTranscriptCopyWith<_AudioTranscript> get copyWith => __$AudioTranscriptCopyWithImpl<_AudioTranscript>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioTranscriptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioTranscript&&(identical(other.created, created) || other.created == created)&&(identical(other.library, library) || other.library == library)&&(identical(other.model, model) || other.model == model)&&(identical(other.detectedLanguage, detectedLanguage) || other.detectedLanguage == detectedLanguage)&&(identical(other.transcript, transcript) || other.transcript == transcript)&&(identical(other.processingTime, processingTime) || other.processingTime == processingTime)&&(identical(other.id, id) || other.id == id)&&(identical(other.aiAttribution, aiAttribution) || other.aiAttribution == aiAttribution)&&(identical(other.processingJobId, processingJobId) || other.processingJobId == processingJobId)&&const DeepCollectionEquality().equals(other.corrections, _corrections)&&(identical(other.summaryAwaitsReview, summaryAwaitsReview) || other.summaryAwaitsReview == summaryAwaitsReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,created,library,model,detectedLanguage,transcript,processingTime,id,aiAttribution,processingJobId,const DeepCollectionEquality().hash(_corrections),summaryAwaitsReview);
}

@override
String toString() {
    return 'AudioTranscript(created: $created, library: $library, model: $model, detectedLanguage: $detectedLanguage, transcript: $transcript, processingTime: $processingTime, id: $id, aiAttribution: $aiAttribution, processingJobId: $processingJobId, corrections: $corrections, summaryAwaitsReview: $summaryAwaitsReview)';
}


}

/// @nodoc
abstract mixin class _$AudioTranscriptCopyWith<$Res> implements $AudioTranscriptCopyWith<$Res> {
  factory _$AudioTranscriptCopyWith(_AudioTranscript value, $Res Function(_AudioTranscript) _then) = __$AudioTranscriptCopyWithImpl;
@override @useResult
$Res call({
 DateTime created, String library, String model, String detectedLanguage, String transcript, Duration? processingTime, String? id, AiWorkAttribution? aiAttribution, String? processingJobId,@JsonKey(includeIfNull: false) List<TranscriptCorrection>? corrections,@JsonKey(includeIfNull: false) bool? summaryAwaitsReview
});


@override $AiWorkAttributionCopyWith<$Res>? get aiAttribution;

}
/// @nodoc
class __$AudioTranscriptCopyWithImpl<$Res>
    implements _$AudioTranscriptCopyWith<$Res> {
  __$AudioTranscriptCopyWithImpl(this._self, this._then);

  final _AudioTranscript _self;
  final $Res Function(_AudioTranscript) _then;

/// Create a copy of AudioTranscript
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? created = null,Object? library = null,Object? model = null,Object? detectedLanguage = null,Object? transcript = null,Object? processingTime = freezed,Object? id = freezed,Object? aiAttribution = freezed,Object? processingJobId = freezed,Object? corrections = freezed,Object? summaryAwaitsReview = freezed,}) {
  return _then(_AudioTranscript(
created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as DateTime,library: null == library ? _self.library : library // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,detectedLanguage: null == detectedLanguage ? _self.detectedLanguage : detectedLanguage // ignore: cast_nullable_to_non_nullable
as String,transcript: null == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String,processingTime: freezed == processingTime ? _self.processingTime : processingTime // ignore: cast_nullable_to_non_nullable
as Duration?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,aiAttribution: freezed == aiAttribution ? _self.aiAttribution : aiAttribution // ignore: cast_nullable_to_non_nullable
as AiWorkAttribution?,processingJobId: freezed == processingJobId ? _self.processingJobId : processingJobId // ignore: cast_nullable_to_non_nullable
as String?,corrections: freezed == corrections ? _self._corrections : corrections // ignore: cast_nullable_to_non_nullable
as List<TranscriptCorrection>?,summaryAwaitsReview: freezed == summaryAwaitsReview ? _self.summaryAwaitsReview : summaryAwaitsReview // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of AudioTranscript
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiWorkAttributionCopyWith<$Res>? get aiAttribution {
    if (_self.aiAttribution == null) {
    return null;
  }

  return $AiWorkAttributionCopyWith<$Res>(_self.aiAttribution!, (value) {
    return _then(_self.copyWith(aiAttribution: value));
  });
}
}


/// @nodoc
mixin _$SurveyData {

 RPTaskResult get taskResult; Map<String, Set<String>> get scoreDefinitions; Map<String, int> get calculatedScores;
/// Create a copy of SurveyData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SurveyDataCopyWith<SurveyData> get copyWith => _$SurveyDataCopyWithImpl<SurveyData>(this as SurveyData, _$identity);

  /// Serializes this SurveyData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SurveyData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SurveyData&&(identical(other.taskResult, _this.taskResult) || other.taskResult == _this.taskResult)&&const DeepCollectionEquality().equals(other.scoreDefinitions, _this.scoreDefinitions)&&const DeepCollectionEquality().equals(other.calculatedScores, _this.calculatedScores));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SurveyData;
  return Object.hash(runtimeType,_this.taskResult,const DeepCollectionEquality().hash(_this.scoreDefinitions),const DeepCollectionEquality().hash(_this.calculatedScores));
}

@override
String toString() {
  final _this = this as SurveyData;
  return 'SurveyData(taskResult: ${_this.taskResult}, scoreDefinitions: ${_this.scoreDefinitions}, calculatedScores: ${_this.calculatedScores})';
}


}

/// @nodoc
abstract mixin class $SurveyDataCopyWith<$Res>  {
  factory $SurveyDataCopyWith(SurveyData value, $Res Function(SurveyData) _then) = _$SurveyDataCopyWithImpl;
@useResult
$Res call({
 RPTaskResult taskResult, Map<String, Set<String>> scoreDefinitions, Map<String, int> calculatedScores
});




}
/// @nodoc
class _$SurveyDataCopyWithImpl<$Res>
    implements $SurveyDataCopyWith<$Res> {
  _$SurveyDataCopyWithImpl(this._self, this._then);

  final SurveyData _self;
  final $Res Function(SurveyData) _then;

/// Create a copy of SurveyData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskResult = null,Object? scoreDefinitions = null,Object? calculatedScores = null,}) {
  return _then(SurveyData(
taskResult: null == taskResult ? _self.taskResult : taskResult // ignore: cast_nullable_to_non_nullable
as RPTaskResult,scoreDefinitions: null == scoreDefinitions ? _self.scoreDefinitions : scoreDefinitions // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,calculatedScores: null == calculatedScores ? _self.calculatedScores : calculatedScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [SurveyData].
extension SurveyDataPatterns on SurveyData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SurveyData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SurveyData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SurveyData value)  $default,){
final _that = this;
switch (_that) {
case _SurveyData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SurveyData value)?  $default,){
final _that = this;
switch (_that) {
case _SurveyData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RPTaskResult taskResult,  Map<String, Set<String>> scoreDefinitions,  Map<String, int> calculatedScores)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SurveyData() when $default != null:
return $default(_that.taskResult,_that.scoreDefinitions,_that.calculatedScores);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RPTaskResult taskResult,  Map<String, Set<String>> scoreDefinitions,  Map<String, int> calculatedScores)  $default,) {final _that = this;
switch (_that) {
case _SurveyData():
return $default(_that.taskResult,_that.scoreDefinitions,_that.calculatedScores);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RPTaskResult taskResult,  Map<String, Set<String>> scoreDefinitions,  Map<String, int> calculatedScores)?  $default,) {final _that = this;
switch (_that) {
case _SurveyData() when $default != null:
return $default(_that.taskResult,_that.scoreDefinitions,_that.calculatedScores);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SurveyData implements SurveyData {
  const _SurveyData({required this.taskResult, required  Map<String, Set<String>> scoreDefinitions, required  Map<String, int> calculatedScores}): _scoreDefinitions = scoreDefinitions,_calculatedScores = calculatedScores;
  factory _SurveyData.fromJson(Map<String, dynamic> json) => _$SurveyDataFromJson(json);

@override final  RPTaskResult taskResult;
 final  Map<String, Set<String>> _scoreDefinitions;
@override Map<String, Set<String>> get scoreDefinitions {
  if (_scoreDefinitions is EqualUnmodifiableMapView) return _scoreDefinitions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scoreDefinitions);
}

 final  Map<String, int> _calculatedScores;
@override Map<String, int> get calculatedScores {
  if (_calculatedScores is EqualUnmodifiableMapView) return _calculatedScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_calculatedScores);
}


/// Create a copy of SurveyData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SurveyDataCopyWith<_SurveyData> get copyWith => __$SurveyDataCopyWithImpl<_SurveyData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SurveyDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SurveyData&&(identical(other.taskResult, taskResult) || other.taskResult == taskResult)&&const DeepCollectionEquality().equals(other.scoreDefinitions, _scoreDefinitions)&&const DeepCollectionEquality().equals(other.calculatedScores, _calculatedScores));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,taskResult,const DeepCollectionEquality().hash(_scoreDefinitions),const DeepCollectionEquality().hash(_calculatedScores));
}

@override
String toString() {
    return 'SurveyData(taskResult: $taskResult, scoreDefinitions: $scoreDefinitions, calculatedScores: $calculatedScores)';
}


}

/// @nodoc
abstract mixin class _$SurveyDataCopyWith<$Res> implements $SurveyDataCopyWith<$Res> {
  factory _$SurveyDataCopyWith(_SurveyData value, $Res Function(_SurveyData) _then) = __$SurveyDataCopyWithImpl;
@override @useResult
$Res call({
 RPTaskResult taskResult, Map<String, Set<String>> scoreDefinitions, Map<String, int> calculatedScores
});




}
/// @nodoc
class __$SurveyDataCopyWithImpl<$Res>
    implements _$SurveyDataCopyWith<$Res> {
  __$SurveyDataCopyWithImpl(this._self, this._then);

  final _SurveyData _self;
  final $Res Function(_SurveyData) _then;

/// Create a copy of SurveyData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskResult = null,Object? scoreDefinitions = null,Object? calculatedScores = null,}) {
  return _then(_SurveyData(
taskResult: null == taskResult ? _self.taskResult : taskResult // ignore: cast_nullable_to_non_nullable
as RPTaskResult,scoreDefinitions: null == scoreDefinitions ? _self._scoreDefinitions : scoreDefinitions // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,calculatedScores: null == calculatedScores ? _self._calculatedScores : calculatedScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

JournalEntity _$JournalEntityFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'journalEntry':
          return JournalEntry.fromJson(
            json
          );
                case 'journalImage':
          return JournalImage.fromJson(
            json
          );
                case 'journalVideo':
          return JournalVideo.fromJson(
            json
          );
                case 'journalAudio':
          return JournalAudio.fromJson(
            json
          );
                case 'task':
          return Task.fromJson(
            json
          );
                case 'event':
          return JournalEvent.fromJson(
            json
          );
                case 'checklistItem':
          return ChecklistItem.fromJson(
            json
          );
                case 'checklist':
          return Checklist.fromJson(
            json
          );
                case 'quantitative':
          return QuantitativeEntry.fromJson(
            json
          );
                case 'measurement':
          return MeasurementEntry.fromJson(
            json
          );
                case 'aiResponse':
          return AiResponseEntry.fromJson(
            json
          );
                case 'workout':
          return WorkoutEntry.fromJson(
            json
          );
                case 'habitCompletion':
          return HabitCompletionEntry.fromJson(
            json
          );
                case 'survey':
          return SurveyEntry.fromJson(
            json
          );
                case 'dayPlan':
          return DayPlanEntry.fromJson(
            json
          );
                case 'rating':
          return RatingEntry.fromJson(
            json
          );
                case 'project':
          return ProjectEntry.fromJson(
            json
          );
                case 'relationship':
          return RelationshipEntry.fromJson(
            json
          );
                case 'checkIn':
          return CheckInEntry.fromJson(
            json
          );
                case 'goal':
          return GoalEntry.fromJson(
            json
          );
                case 'pullRequest':
          return PullRequestEntry.fromJson(
            json
          );
                case 'taskDocument':
          return TaskDocumentEntry.fromJson(
            json
          );
                case 'taskDocumentVersion':
          return TaskDocumentVersionEntry.fromJson(
            json
          );
                case 'socialPost':
          return SocialPostEntry.fromJson(
            json
          );
                case 'listen':
          return ListenEntry.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'JournalEntity',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$JournalEntity {

 Metadata get meta; EntryText? get entryText; Geolocation? get geolocation;
/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalEntityCopyWith<JournalEntity> get copyWith => _$JournalEntityCopyWithImpl<JournalEntity>(this as JournalEntity, _$identity);

  /// Serializes this JournalEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalEntity&&(identical(other.meta, _this.meta) || other.meta == _this.meta)&&(identical(other.entryText, _this.entryText) || other.entryText == _this.entryText)&&(identical(other.geolocation, _this.geolocation) || other.geolocation == _this.geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalEntity;
  return Object.hash(runtimeType,_this.meta,_this.entryText,_this.geolocation);
}

@override
String toString() {
  final _this = this as JournalEntity;
  return 'JournalEntity(meta: ${_this.meta}, entryText: ${_this.entryText}, geolocation: ${_this.geolocation})';
}


}

/// @nodoc
abstract mixin class $JournalEntityCopyWith<$Res>  {
  factory $JournalEntityCopyWith(JournalEntity value, $Res Function(JournalEntity) _then) = _$JournalEntityCopyWithImpl;
@useResult
$Res call({
 Metadata meta, EntryText? entryText, Geolocation? geolocation
});


$MetadataCopyWith<$Res> get meta;$EntryTextCopyWith<$Res>? get entryText;$GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$JournalEntityCopyWithImpl<$Res>
    implements $JournalEntityCopyWith<$Res> {
  _$JournalEntityCopyWithImpl(this._self, this._then);

  final JournalEntity _self;
  final $Res Function(JournalEntity) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meta = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(_self.copyWith(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}
/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}


/// Adds pattern-matching-related methods to [JournalEntity].
extension JournalEntityPatterns on JournalEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( JournalEntry value)?  journalEntry,TResult Function( JournalImage value)?  journalImage,TResult Function( JournalVideo value)?  journalVideo,TResult Function( JournalAudio value)?  journalAudio,TResult Function( Task value)?  task,TResult Function( JournalEvent value)?  event,TResult Function( ChecklistItem value)?  checklistItem,TResult Function( Checklist value)?  checklist,TResult Function( QuantitativeEntry value)?  quantitative,TResult Function( MeasurementEntry value)?  measurement,TResult Function( AiResponseEntry value)?  aiResponse,TResult Function( WorkoutEntry value)?  workout,TResult Function( HabitCompletionEntry value)?  habitCompletion,TResult Function( SurveyEntry value)?  survey,TResult Function( DayPlanEntry value)?  dayPlan,TResult Function( RatingEntry value)?  rating,TResult Function( ProjectEntry value)?  project,TResult Function( RelationshipEntry value)?  relationship,TResult Function( CheckInEntry value)?  checkIn,TResult Function( GoalEntry value)?  goal,TResult Function( PullRequestEntry value)?  pullRequest,TResult Function( TaskDocumentEntry value)?  taskDocument,TResult Function( TaskDocumentVersionEntry value)?  taskDocumentVersion,TResult Function( SocialPostEntry value)?  socialPost,TResult Function( ListenEntry value)?  listen,required TResult orElse(),}){
final _that = this;
switch (_that) {
case JournalEntry() when journalEntry != null:
return journalEntry(_that);case JournalImage() when journalImage != null:
return journalImage(_that);case JournalVideo() when journalVideo != null:
return journalVideo(_that);case JournalAudio() when journalAudio != null:
return journalAudio(_that);case Task() when task != null:
return task(_that);case JournalEvent() when event != null:
return event(_that);case ChecklistItem() when checklistItem != null:
return checklistItem(_that);case Checklist() when checklist != null:
return checklist(_that);case QuantitativeEntry() when quantitative != null:
return quantitative(_that);case MeasurementEntry() when measurement != null:
return measurement(_that);case AiResponseEntry() when aiResponse != null:
return aiResponse(_that);case WorkoutEntry() when workout != null:
return workout(_that);case HabitCompletionEntry() when habitCompletion != null:
return habitCompletion(_that);case SurveyEntry() when survey != null:
return survey(_that);case DayPlanEntry() when dayPlan != null:
return dayPlan(_that);case RatingEntry() when rating != null:
return rating(_that);case ProjectEntry() when project != null:
return project(_that);case RelationshipEntry() when relationship != null:
return relationship(_that);case CheckInEntry() when checkIn != null:
return checkIn(_that);case GoalEntry() when goal != null:
return goal(_that);case PullRequestEntry() when pullRequest != null:
return pullRequest(_that);case TaskDocumentEntry() when taskDocument != null:
return taskDocument(_that);case TaskDocumentVersionEntry() when taskDocumentVersion != null:
return taskDocumentVersion(_that);case SocialPostEntry() when socialPost != null:
return socialPost(_that);case ListenEntry() when listen != null:
return listen(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( JournalEntry value)  journalEntry,required TResult Function( JournalImage value)  journalImage,required TResult Function( JournalVideo value)  journalVideo,required TResult Function( JournalAudio value)  journalAudio,required TResult Function( Task value)  task,required TResult Function( JournalEvent value)  event,required TResult Function( ChecklistItem value)  checklistItem,required TResult Function( Checklist value)  checklist,required TResult Function( QuantitativeEntry value)  quantitative,required TResult Function( MeasurementEntry value)  measurement,required TResult Function( AiResponseEntry value)  aiResponse,required TResult Function( WorkoutEntry value)  workout,required TResult Function( HabitCompletionEntry value)  habitCompletion,required TResult Function( SurveyEntry value)  survey,required TResult Function( DayPlanEntry value)  dayPlan,required TResult Function( RatingEntry value)  rating,required TResult Function( ProjectEntry value)  project,required TResult Function( RelationshipEntry value)  relationship,required TResult Function( CheckInEntry value)  checkIn,required TResult Function( GoalEntry value)  goal,required TResult Function( PullRequestEntry value)  pullRequest,required TResult Function( TaskDocumentEntry value)  taskDocument,required TResult Function( TaskDocumentVersionEntry value)  taskDocumentVersion,required TResult Function( SocialPostEntry value)  socialPost,required TResult Function( ListenEntry value)  listen,}){
final _that = this;
switch (_that) {
case JournalEntry():
return journalEntry(_that);case JournalImage():
return journalImage(_that);case JournalVideo():
return journalVideo(_that);case JournalAudio():
return journalAudio(_that);case Task():
return task(_that);case JournalEvent():
return event(_that);case ChecklistItem():
return checklistItem(_that);case Checklist():
return checklist(_that);case QuantitativeEntry():
return quantitative(_that);case MeasurementEntry():
return measurement(_that);case AiResponseEntry():
return aiResponse(_that);case WorkoutEntry():
return workout(_that);case HabitCompletionEntry():
return habitCompletion(_that);case SurveyEntry():
return survey(_that);case DayPlanEntry():
return dayPlan(_that);case RatingEntry():
return rating(_that);case ProjectEntry():
return project(_that);case RelationshipEntry():
return relationship(_that);case CheckInEntry():
return checkIn(_that);case GoalEntry():
return goal(_that);case PullRequestEntry():
return pullRequest(_that);case TaskDocumentEntry():
return taskDocument(_that);case TaskDocumentVersionEntry():
return taskDocumentVersion(_that);case SocialPostEntry():
return socialPost(_that);case ListenEntry():
return listen(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( JournalEntry value)?  journalEntry,TResult? Function( JournalImage value)?  journalImage,TResult? Function( JournalVideo value)?  journalVideo,TResult? Function( JournalAudio value)?  journalAudio,TResult? Function( Task value)?  task,TResult? Function( JournalEvent value)?  event,TResult? Function( ChecklistItem value)?  checklistItem,TResult? Function( Checklist value)?  checklist,TResult? Function( QuantitativeEntry value)?  quantitative,TResult? Function( MeasurementEntry value)?  measurement,TResult? Function( AiResponseEntry value)?  aiResponse,TResult? Function( WorkoutEntry value)?  workout,TResult? Function( HabitCompletionEntry value)?  habitCompletion,TResult? Function( SurveyEntry value)?  survey,TResult? Function( DayPlanEntry value)?  dayPlan,TResult? Function( RatingEntry value)?  rating,TResult? Function( ProjectEntry value)?  project,TResult? Function( RelationshipEntry value)?  relationship,TResult? Function( CheckInEntry value)?  checkIn,TResult? Function( GoalEntry value)?  goal,TResult? Function( PullRequestEntry value)?  pullRequest,TResult? Function( TaskDocumentEntry value)?  taskDocument,TResult? Function( TaskDocumentVersionEntry value)?  taskDocumentVersion,TResult? Function( SocialPostEntry value)?  socialPost,TResult? Function( ListenEntry value)?  listen,}){
final _that = this;
switch (_that) {
case JournalEntry() when journalEntry != null:
return journalEntry(_that);case JournalImage() when journalImage != null:
return journalImage(_that);case JournalVideo() when journalVideo != null:
return journalVideo(_that);case JournalAudio() when journalAudio != null:
return journalAudio(_that);case Task() when task != null:
return task(_that);case JournalEvent() when event != null:
return event(_that);case ChecklistItem() when checklistItem != null:
return checklistItem(_that);case Checklist() when checklist != null:
return checklist(_that);case QuantitativeEntry() when quantitative != null:
return quantitative(_that);case MeasurementEntry() when measurement != null:
return measurement(_that);case AiResponseEntry() when aiResponse != null:
return aiResponse(_that);case WorkoutEntry() when workout != null:
return workout(_that);case HabitCompletionEntry() when habitCompletion != null:
return habitCompletion(_that);case SurveyEntry() when survey != null:
return survey(_that);case DayPlanEntry() when dayPlan != null:
return dayPlan(_that);case RatingEntry() when rating != null:
return rating(_that);case ProjectEntry() when project != null:
return project(_that);case RelationshipEntry() when relationship != null:
return relationship(_that);case CheckInEntry() when checkIn != null:
return checkIn(_that);case GoalEntry() when goal != null:
return goal(_that);case PullRequestEntry() when pullRequest != null:
return pullRequest(_that);case TaskDocumentEntry() when taskDocument != null:
return taskDocument(_that);case TaskDocumentVersionEntry() when taskDocumentVersion != null:
return taskDocumentVersion(_that);case SocialPostEntry() when socialPost != null:
return socialPost(_that);case ListenEntry() when listen != null:
return listen(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Metadata meta,  EntryText? entryText,  Geolocation? geolocation)?  journalEntry,TResult Function( Metadata meta,  ImageData data,  EntryText? entryText,  Geolocation? geolocation)?  journalImage,TResult Function( Metadata meta,  VideoData data,  EntryText? entryText,  Geolocation? geolocation)?  journalVideo,TResult Function( Metadata meta,  AudioData data,  EntryText? entryText,  Geolocation? geolocation)?  journalAudio,TResult Function( Metadata meta,  TaskData data,  EntryText? entryText,  Geolocation? geolocation)?  task,TResult Function( Metadata meta,  EventData data,  EntryText? entryText,  Geolocation? geolocation)?  event,TResult Function( Metadata meta,  ChecklistItemData data,  EntryText? entryText,  Geolocation? geolocation)?  checklistItem,TResult Function( Metadata meta,  ChecklistData data,  EntryText? entryText,  Geolocation? geolocation)?  checklist,TResult Function( Metadata meta,  QuantitativeData data,  EntryText? entryText,  Geolocation? geolocation)?  quantitative,TResult Function( Metadata meta,  MeasurementData data,  EntryText? entryText,  Geolocation? geolocation)?  measurement,TResult Function( Metadata meta,  AiResponseData data,  EntryText? entryText,  Geolocation? geolocation)?  aiResponse,TResult Function( Metadata meta,  WorkoutData data,  EntryText? entryText,  Geolocation? geolocation)?  workout,TResult Function( Metadata meta,  HabitCompletionData data,  EntryText? entryText,  Geolocation? geolocation)?  habitCompletion,TResult Function( Metadata meta,  SurveyData data,  EntryText? entryText,  Geolocation? geolocation)?  survey,TResult Function( Metadata meta,  DayPlanData data,  EntryText? entryText,  Geolocation? geolocation)?  dayPlan,TResult Function( Metadata meta,  RatingData data,  EntryText? entryText,  Geolocation? geolocation)?  rating,TResult Function( Metadata meta,  ProjectData data,  EntryText? entryText,  Geolocation? geolocation)?  project,TResult Function( Metadata meta,  RelationshipData data,  EntryText? entryText,  Geolocation? geolocation)?  relationship,TResult Function( Metadata meta,  CheckInData data,  EntryText? entryText,  Geolocation? geolocation)?  checkIn,TResult Function( Metadata meta,  GoalData data,  EntryText? entryText,  Geolocation? geolocation)?  goal,TResult Function( Metadata meta,  PullRequestData data,  EntryText? entryText,  Geolocation? geolocation)?  pullRequest,TResult Function( Metadata meta,  TaskDocumentData data,  EntryText? entryText,  Geolocation? geolocation)?  taskDocument,TResult Function( Metadata meta,  TaskDocumentVersionData data,  EntryText? entryText,  Geolocation? geolocation)?  taskDocumentVersion,TResult Function( Metadata meta,  SocialPostData data,  EntryText? entryText,  Geolocation? geolocation)?  socialPost,TResult Function( Metadata meta,  ListenData data,  EntryText? entryText,  Geolocation? geolocation)?  listen,required TResult orElse(),}) {final _that = this;
switch (_that) {
case JournalEntry() when journalEntry != null:
return journalEntry(_that.meta,_that.entryText,_that.geolocation);case JournalImage() when journalImage != null:
return journalImage(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalVideo() when journalVideo != null:
return journalVideo(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalAudio() when journalAudio != null:
return journalAudio(_that.meta,_that.data,_that.entryText,_that.geolocation);case Task() when task != null:
return task(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalEvent() when event != null:
return event(_that.meta,_that.data,_that.entryText,_that.geolocation);case ChecklistItem() when checklistItem != null:
return checklistItem(_that.meta,_that.data,_that.entryText,_that.geolocation);case Checklist() when checklist != null:
return checklist(_that.meta,_that.data,_that.entryText,_that.geolocation);case QuantitativeEntry() when quantitative != null:
return quantitative(_that.meta,_that.data,_that.entryText,_that.geolocation);case MeasurementEntry() when measurement != null:
return measurement(_that.meta,_that.data,_that.entryText,_that.geolocation);case AiResponseEntry() when aiResponse != null:
return aiResponse(_that.meta,_that.data,_that.entryText,_that.geolocation);case WorkoutEntry() when workout != null:
return workout(_that.meta,_that.data,_that.entryText,_that.geolocation);case HabitCompletionEntry() when habitCompletion != null:
return habitCompletion(_that.meta,_that.data,_that.entryText,_that.geolocation);case SurveyEntry() when survey != null:
return survey(_that.meta,_that.data,_that.entryText,_that.geolocation);case DayPlanEntry() when dayPlan != null:
return dayPlan(_that.meta,_that.data,_that.entryText,_that.geolocation);case RatingEntry() when rating != null:
return rating(_that.meta,_that.data,_that.entryText,_that.geolocation);case ProjectEntry() when project != null:
return project(_that.meta,_that.data,_that.entryText,_that.geolocation);case RelationshipEntry() when relationship != null:
return relationship(_that.meta,_that.data,_that.entryText,_that.geolocation);case CheckInEntry() when checkIn != null:
return checkIn(_that.meta,_that.data,_that.entryText,_that.geolocation);case GoalEntry() when goal != null:
return goal(_that.meta,_that.data,_that.entryText,_that.geolocation);case PullRequestEntry() when pullRequest != null:
return pullRequest(_that.meta,_that.data,_that.entryText,_that.geolocation);case TaskDocumentEntry() when taskDocument != null:
return taskDocument(_that.meta,_that.data,_that.entryText,_that.geolocation);case TaskDocumentVersionEntry() when taskDocumentVersion != null:
return taskDocumentVersion(_that.meta,_that.data,_that.entryText,_that.geolocation);case SocialPostEntry() when socialPost != null:
return socialPost(_that.meta,_that.data,_that.entryText,_that.geolocation);case ListenEntry() when listen != null:
return listen(_that.meta,_that.data,_that.entryText,_that.geolocation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Metadata meta,  EntryText? entryText,  Geolocation? geolocation)  journalEntry,required TResult Function( Metadata meta,  ImageData data,  EntryText? entryText,  Geolocation? geolocation)  journalImage,required TResult Function( Metadata meta,  VideoData data,  EntryText? entryText,  Geolocation? geolocation)  journalVideo,required TResult Function( Metadata meta,  AudioData data,  EntryText? entryText,  Geolocation? geolocation)  journalAudio,required TResult Function( Metadata meta,  TaskData data,  EntryText? entryText,  Geolocation? geolocation)  task,required TResult Function( Metadata meta,  EventData data,  EntryText? entryText,  Geolocation? geolocation)  event,required TResult Function( Metadata meta,  ChecklistItemData data,  EntryText? entryText,  Geolocation? geolocation)  checklistItem,required TResult Function( Metadata meta,  ChecklistData data,  EntryText? entryText,  Geolocation? geolocation)  checklist,required TResult Function( Metadata meta,  QuantitativeData data,  EntryText? entryText,  Geolocation? geolocation)  quantitative,required TResult Function( Metadata meta,  MeasurementData data,  EntryText? entryText,  Geolocation? geolocation)  measurement,required TResult Function( Metadata meta,  AiResponseData data,  EntryText? entryText,  Geolocation? geolocation)  aiResponse,required TResult Function( Metadata meta,  WorkoutData data,  EntryText? entryText,  Geolocation? geolocation)  workout,required TResult Function( Metadata meta,  HabitCompletionData data,  EntryText? entryText,  Geolocation? geolocation)  habitCompletion,required TResult Function( Metadata meta,  SurveyData data,  EntryText? entryText,  Geolocation? geolocation)  survey,required TResult Function( Metadata meta,  DayPlanData data,  EntryText? entryText,  Geolocation? geolocation)  dayPlan,required TResult Function( Metadata meta,  RatingData data,  EntryText? entryText,  Geolocation? geolocation)  rating,required TResult Function( Metadata meta,  ProjectData data,  EntryText? entryText,  Geolocation? geolocation)  project,required TResult Function( Metadata meta,  RelationshipData data,  EntryText? entryText,  Geolocation? geolocation)  relationship,required TResult Function( Metadata meta,  CheckInData data,  EntryText? entryText,  Geolocation? geolocation)  checkIn,required TResult Function( Metadata meta,  GoalData data,  EntryText? entryText,  Geolocation? geolocation)  goal,required TResult Function( Metadata meta,  PullRequestData data,  EntryText? entryText,  Geolocation? geolocation)  pullRequest,required TResult Function( Metadata meta,  TaskDocumentData data,  EntryText? entryText,  Geolocation? geolocation)  taskDocument,required TResult Function( Metadata meta,  TaskDocumentVersionData data,  EntryText? entryText,  Geolocation? geolocation)  taskDocumentVersion,required TResult Function( Metadata meta,  SocialPostData data,  EntryText? entryText,  Geolocation? geolocation)  socialPost,required TResult Function( Metadata meta,  ListenData data,  EntryText? entryText,  Geolocation? geolocation)  listen,}) {final _that = this;
switch (_that) {
case JournalEntry():
return journalEntry(_that.meta,_that.entryText,_that.geolocation);case JournalImage():
return journalImage(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalVideo():
return journalVideo(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalAudio():
return journalAudio(_that.meta,_that.data,_that.entryText,_that.geolocation);case Task():
return task(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalEvent():
return event(_that.meta,_that.data,_that.entryText,_that.geolocation);case ChecklistItem():
return checklistItem(_that.meta,_that.data,_that.entryText,_that.geolocation);case Checklist():
return checklist(_that.meta,_that.data,_that.entryText,_that.geolocation);case QuantitativeEntry():
return quantitative(_that.meta,_that.data,_that.entryText,_that.geolocation);case MeasurementEntry():
return measurement(_that.meta,_that.data,_that.entryText,_that.geolocation);case AiResponseEntry():
return aiResponse(_that.meta,_that.data,_that.entryText,_that.geolocation);case WorkoutEntry():
return workout(_that.meta,_that.data,_that.entryText,_that.geolocation);case HabitCompletionEntry():
return habitCompletion(_that.meta,_that.data,_that.entryText,_that.geolocation);case SurveyEntry():
return survey(_that.meta,_that.data,_that.entryText,_that.geolocation);case DayPlanEntry():
return dayPlan(_that.meta,_that.data,_that.entryText,_that.geolocation);case RatingEntry():
return rating(_that.meta,_that.data,_that.entryText,_that.geolocation);case ProjectEntry():
return project(_that.meta,_that.data,_that.entryText,_that.geolocation);case RelationshipEntry():
return relationship(_that.meta,_that.data,_that.entryText,_that.geolocation);case CheckInEntry():
return checkIn(_that.meta,_that.data,_that.entryText,_that.geolocation);case GoalEntry():
return goal(_that.meta,_that.data,_that.entryText,_that.geolocation);case PullRequestEntry():
return pullRequest(_that.meta,_that.data,_that.entryText,_that.geolocation);case TaskDocumentEntry():
return taskDocument(_that.meta,_that.data,_that.entryText,_that.geolocation);case TaskDocumentVersionEntry():
return taskDocumentVersion(_that.meta,_that.data,_that.entryText,_that.geolocation);case SocialPostEntry():
return socialPost(_that.meta,_that.data,_that.entryText,_that.geolocation);case ListenEntry():
return listen(_that.meta,_that.data,_that.entryText,_that.geolocation);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Metadata meta,  EntryText? entryText,  Geolocation? geolocation)?  journalEntry,TResult? Function( Metadata meta,  ImageData data,  EntryText? entryText,  Geolocation? geolocation)?  journalImage,TResult? Function( Metadata meta,  VideoData data,  EntryText? entryText,  Geolocation? geolocation)?  journalVideo,TResult? Function( Metadata meta,  AudioData data,  EntryText? entryText,  Geolocation? geolocation)?  journalAudio,TResult? Function( Metadata meta,  TaskData data,  EntryText? entryText,  Geolocation? geolocation)?  task,TResult? Function( Metadata meta,  EventData data,  EntryText? entryText,  Geolocation? geolocation)?  event,TResult? Function( Metadata meta,  ChecklistItemData data,  EntryText? entryText,  Geolocation? geolocation)?  checklistItem,TResult? Function( Metadata meta,  ChecklistData data,  EntryText? entryText,  Geolocation? geolocation)?  checklist,TResult? Function( Metadata meta,  QuantitativeData data,  EntryText? entryText,  Geolocation? geolocation)?  quantitative,TResult? Function( Metadata meta,  MeasurementData data,  EntryText? entryText,  Geolocation? geolocation)?  measurement,TResult? Function( Metadata meta,  AiResponseData data,  EntryText? entryText,  Geolocation? geolocation)?  aiResponse,TResult? Function( Metadata meta,  WorkoutData data,  EntryText? entryText,  Geolocation? geolocation)?  workout,TResult? Function( Metadata meta,  HabitCompletionData data,  EntryText? entryText,  Geolocation? geolocation)?  habitCompletion,TResult? Function( Metadata meta,  SurveyData data,  EntryText? entryText,  Geolocation? geolocation)?  survey,TResult? Function( Metadata meta,  DayPlanData data,  EntryText? entryText,  Geolocation? geolocation)?  dayPlan,TResult? Function( Metadata meta,  RatingData data,  EntryText? entryText,  Geolocation? geolocation)?  rating,TResult? Function( Metadata meta,  ProjectData data,  EntryText? entryText,  Geolocation? geolocation)?  project,TResult? Function( Metadata meta,  RelationshipData data,  EntryText? entryText,  Geolocation? geolocation)?  relationship,TResult? Function( Metadata meta,  CheckInData data,  EntryText? entryText,  Geolocation? geolocation)?  checkIn,TResult? Function( Metadata meta,  GoalData data,  EntryText? entryText,  Geolocation? geolocation)?  goal,TResult? Function( Metadata meta,  PullRequestData data,  EntryText? entryText,  Geolocation? geolocation)?  pullRequest,TResult? Function( Metadata meta,  TaskDocumentData data,  EntryText? entryText,  Geolocation? geolocation)?  taskDocument,TResult? Function( Metadata meta,  TaskDocumentVersionData data,  EntryText? entryText,  Geolocation? geolocation)?  taskDocumentVersion,TResult? Function( Metadata meta,  SocialPostData data,  EntryText? entryText,  Geolocation? geolocation)?  socialPost,TResult? Function( Metadata meta,  ListenData data,  EntryText? entryText,  Geolocation? geolocation)?  listen,}) {final _that = this;
switch (_that) {
case JournalEntry() when journalEntry != null:
return journalEntry(_that.meta,_that.entryText,_that.geolocation);case JournalImage() when journalImage != null:
return journalImage(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalVideo() when journalVideo != null:
return journalVideo(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalAudio() when journalAudio != null:
return journalAudio(_that.meta,_that.data,_that.entryText,_that.geolocation);case Task() when task != null:
return task(_that.meta,_that.data,_that.entryText,_that.geolocation);case JournalEvent() when event != null:
return event(_that.meta,_that.data,_that.entryText,_that.geolocation);case ChecklistItem() when checklistItem != null:
return checklistItem(_that.meta,_that.data,_that.entryText,_that.geolocation);case Checklist() when checklist != null:
return checklist(_that.meta,_that.data,_that.entryText,_that.geolocation);case QuantitativeEntry() when quantitative != null:
return quantitative(_that.meta,_that.data,_that.entryText,_that.geolocation);case MeasurementEntry() when measurement != null:
return measurement(_that.meta,_that.data,_that.entryText,_that.geolocation);case AiResponseEntry() when aiResponse != null:
return aiResponse(_that.meta,_that.data,_that.entryText,_that.geolocation);case WorkoutEntry() when workout != null:
return workout(_that.meta,_that.data,_that.entryText,_that.geolocation);case HabitCompletionEntry() when habitCompletion != null:
return habitCompletion(_that.meta,_that.data,_that.entryText,_that.geolocation);case SurveyEntry() when survey != null:
return survey(_that.meta,_that.data,_that.entryText,_that.geolocation);case DayPlanEntry() when dayPlan != null:
return dayPlan(_that.meta,_that.data,_that.entryText,_that.geolocation);case RatingEntry() when rating != null:
return rating(_that.meta,_that.data,_that.entryText,_that.geolocation);case ProjectEntry() when project != null:
return project(_that.meta,_that.data,_that.entryText,_that.geolocation);case RelationshipEntry() when relationship != null:
return relationship(_that.meta,_that.data,_that.entryText,_that.geolocation);case CheckInEntry() when checkIn != null:
return checkIn(_that.meta,_that.data,_that.entryText,_that.geolocation);case GoalEntry() when goal != null:
return goal(_that.meta,_that.data,_that.entryText,_that.geolocation);case PullRequestEntry() when pullRequest != null:
return pullRequest(_that.meta,_that.data,_that.entryText,_that.geolocation);case TaskDocumentEntry() when taskDocument != null:
return taskDocument(_that.meta,_that.data,_that.entryText,_that.geolocation);case TaskDocumentVersionEntry() when taskDocumentVersion != null:
return taskDocumentVersion(_that.meta,_that.data,_that.entryText,_that.geolocation);case SocialPostEntry() when socialPost != null:
return socialPost(_that.meta,_that.data,_that.entryText,_that.geolocation);case ListenEntry() when listen != null:
return listen(_that.meta,_that.data,_that.entryText,_that.geolocation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class JournalEntry implements JournalEntity {
  const JournalEntry({required this.meta, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'journalEntry';
  factory JournalEntry.fromJson(Map<String, dynamic> json) => _$JournalEntryFromJson(json);

@override final  Metadata meta;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalEntryCopyWith<JournalEntry> get copyWith => _$JournalEntryCopyWithImpl<JournalEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.journalEntry(meta: $meta, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $JournalEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $JournalEntryCopyWith(JournalEntry value, $Res Function(JournalEntry) _then) = _$JournalEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$JournalEntryCopyWithImpl<$Res>
    implements $JournalEntryCopyWith<$Res> {
  _$JournalEntryCopyWithImpl(this._self, this._then);

  final JournalEntry _self;
  final $Res Function(JournalEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(JournalEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class JournalImage implements JournalEntity {
  const JournalImage({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'journalImage';
  factory JournalImage.fromJson(Map<String, dynamic> json) => _$JournalImageFromJson(json);

@override final  Metadata meta;
 final  ImageData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalImageCopyWith<JournalImage> get copyWith => _$JournalImageCopyWithImpl<JournalImage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalImageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalImage&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.journalImage(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $JournalImageCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $JournalImageCopyWith(JournalImage value, $Res Function(JournalImage) _then) = _$JournalImageCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, ImageData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$ImageDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$JournalImageCopyWithImpl<$Res>
    implements $JournalImageCopyWith<$Res> {
  _$JournalImageCopyWithImpl(this._self, this._then);

  final JournalImage _self;
  final $Res Function(JournalImage) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(JournalImage(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ImageData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageDataCopyWith<$Res> get data {
  
  return $ImageDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class JournalVideo implements JournalEntity {
  const JournalVideo({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'journalVideo';
  factory JournalVideo.fromJson(Map<String, dynamic> json) => _$JournalVideoFromJson(json);

@override final  Metadata meta;
 final  VideoData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalVideoCopyWith<JournalVideo> get copyWith => _$JournalVideoCopyWithImpl<JournalVideo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalVideoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalVideo&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.journalVideo(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $JournalVideoCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $JournalVideoCopyWith(JournalVideo value, $Res Function(JournalVideo) _then) = _$JournalVideoCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, VideoData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$VideoDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$JournalVideoCopyWithImpl<$Res>
    implements $JournalVideoCopyWith<$Res> {
  _$JournalVideoCopyWithImpl(this._self, this._then);

  final JournalVideo _self;
  final $Res Function(JournalVideo) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(JournalVideo(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VideoData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VideoDataCopyWith<$Res> get data {
  
  return $VideoDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class JournalAudio implements JournalEntity {
  const JournalAudio({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'journalAudio';
  factory JournalAudio.fromJson(Map<String, dynamic> json) => _$JournalAudioFromJson(json);

@override final  Metadata meta;
 final  AudioData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalAudioCopyWith<JournalAudio> get copyWith => _$JournalAudioCopyWithImpl<JournalAudio>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalAudioToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalAudio&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.journalAudio(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $JournalAudioCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $JournalAudioCopyWith(JournalAudio value, $Res Function(JournalAudio) _then) = _$JournalAudioCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, AudioData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$AudioDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$JournalAudioCopyWithImpl<$Res>
    implements $JournalAudioCopyWith<$Res> {
  _$JournalAudioCopyWithImpl(this._self, this._then);

  final JournalAudio _self;
  final $Res Function(JournalAudio) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(JournalAudio(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AudioData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AudioDataCopyWith<$Res> get data {
  
  return $AudioDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class Task implements JournalEntity {
  const Task({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'task';
  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

@override final  Metadata meta;
 final  TaskData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCopyWith<Task> get copyWith => _$TaskCopyWithImpl<Task>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Task&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.task(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) = _$TaskCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, TaskData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$TaskDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$TaskCopyWithImpl<$Res>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(Task(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TaskData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskDataCopyWith<$Res> get data {
  
  return $TaskDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class JournalEvent implements JournalEntity {
  const JournalEvent({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'event';
  factory JournalEvent.fromJson(Map<String, dynamic> json) => _$JournalEventFromJson(json);

@override final  Metadata meta;
 final  EventData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalEventCopyWith<JournalEvent> get copyWith => _$JournalEventCopyWithImpl<JournalEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalEvent&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.event(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $JournalEventCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $JournalEventCopyWith(JournalEvent value, $Res Function(JournalEvent) _then) = _$JournalEventCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, EventData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$EventDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$JournalEventCopyWithImpl<$Res>
    implements $JournalEventCopyWith<$Res> {
  _$JournalEventCopyWithImpl(this._self, this._then);

  final JournalEvent _self;
  final $Res Function(JournalEvent) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(JournalEvent(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as EventData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDataCopyWith<$Res> get data {
  
  return $EventDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class ChecklistItem implements JournalEntity {
  const ChecklistItem({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'checklistItem';
  factory ChecklistItem.fromJson(Map<String, dynamic> json) => _$ChecklistItemFromJson(json);

@override final  Metadata meta;
 final  ChecklistItemData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChecklistItemCopyWith<ChecklistItem> get copyWith => _$ChecklistItemCopyWithImpl<ChecklistItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChecklistItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChecklistItem&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.checklistItem(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $ChecklistItemCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $ChecklistItemCopyWith(ChecklistItem value, $Res Function(ChecklistItem) _then) = _$ChecklistItemCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, ChecklistItemData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$ChecklistItemDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$ChecklistItemCopyWithImpl<$Res>
    implements $ChecklistItemCopyWith<$Res> {
  _$ChecklistItemCopyWithImpl(this._self, this._then);

  final ChecklistItem _self;
  final $Res Function(ChecklistItem) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(ChecklistItem(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChecklistItemData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChecklistItemDataCopyWith<$Res> get data {
  
  return $ChecklistItemDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class Checklist implements JournalEntity {
  const Checklist({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'checklist';
  factory Checklist.fromJson(Map<String, dynamic> json) => _$ChecklistFromJson(json);

@override final  Metadata meta;
 final  ChecklistData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChecklistCopyWith<Checklist> get copyWith => _$ChecklistCopyWithImpl<Checklist>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChecklistToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Checklist&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.checklist(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $ChecklistCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $ChecklistCopyWith(Checklist value, $Res Function(Checklist) _then) = _$ChecklistCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, ChecklistData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$ChecklistDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$ChecklistCopyWithImpl<$Res>
    implements $ChecklistCopyWith<$Res> {
  _$ChecklistCopyWithImpl(this._self, this._then);

  final Checklist _self;
  final $Res Function(Checklist) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(Checklist(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChecklistData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChecklistDataCopyWith<$Res> get data {
  
  return $ChecklistDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class QuantitativeEntry implements JournalEntity {
  const QuantitativeEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'quantitative';
  factory QuantitativeEntry.fromJson(Map<String, dynamic> json) => _$QuantitativeEntryFromJson(json);

@override final  Metadata meta;
 final  QuantitativeData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuantitativeEntryCopyWith<QuantitativeEntry> get copyWith => _$QuantitativeEntryCopyWithImpl<QuantitativeEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuantitativeEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuantitativeEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.quantitative(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $QuantitativeEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $QuantitativeEntryCopyWith(QuantitativeEntry value, $Res Function(QuantitativeEntry) _then) = _$QuantitativeEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, QuantitativeData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$QuantitativeDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$QuantitativeEntryCopyWithImpl<$Res>
    implements $QuantitativeEntryCopyWith<$Res> {
  _$QuantitativeEntryCopyWithImpl(this._self, this._then);

  final QuantitativeEntry _self;
  final $Res Function(QuantitativeEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(QuantitativeEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as QuantitativeData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuantitativeDataCopyWith<$Res> get data {
  
  return $QuantitativeDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class MeasurementEntry implements JournalEntity {
  const MeasurementEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'measurement';
  factory MeasurementEntry.fromJson(Map<String, dynamic> json) => _$MeasurementEntryFromJson(json);

@override final  Metadata meta;
 final  MeasurementData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeasurementEntryCopyWith<MeasurementEntry> get copyWith => _$MeasurementEntryCopyWithImpl<MeasurementEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeasurementEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MeasurementEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.measurement(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $MeasurementEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $MeasurementEntryCopyWith(MeasurementEntry value, $Res Function(MeasurementEntry) _then) = _$MeasurementEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, MeasurementData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$MeasurementDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$MeasurementEntryCopyWithImpl<$Res>
    implements $MeasurementEntryCopyWith<$Res> {
  _$MeasurementEntryCopyWithImpl(this._self, this._then);

  final MeasurementEntry _self;
  final $Res Function(MeasurementEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(MeasurementEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as MeasurementData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeasurementDataCopyWith<$Res> get data {
  
  return $MeasurementDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class AiResponseEntry implements JournalEntity {
  const AiResponseEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'aiResponse';
  factory AiResponseEntry.fromJson(Map<String, dynamic> json) => _$AiResponseEntryFromJson(json);

@override final  Metadata meta;
 final  AiResponseData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiResponseEntryCopyWith<AiResponseEntry> get copyWith => _$AiResponseEntryCopyWithImpl<AiResponseEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiResponseEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiResponseEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.aiResponse(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $AiResponseEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $AiResponseEntryCopyWith(AiResponseEntry value, $Res Function(AiResponseEntry) _then) = _$AiResponseEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, AiResponseData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$AiResponseDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$AiResponseEntryCopyWithImpl<$Res>
    implements $AiResponseEntryCopyWith<$Res> {
  _$AiResponseEntryCopyWithImpl(this._self, this._then);

  final AiResponseEntry _self;
  final $Res Function(AiResponseEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(AiResponseEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AiResponseData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiResponseDataCopyWith<$Res> get data {
  
  return $AiResponseDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class WorkoutEntry implements JournalEntity {
  const WorkoutEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'workout';
  factory WorkoutEntry.fromJson(Map<String, dynamic> json) => _$WorkoutEntryFromJson(json);

@override final  Metadata meta;
 final  WorkoutData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutEntryCopyWith<WorkoutEntry> get copyWith => _$WorkoutEntryCopyWithImpl<WorkoutEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.workout(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $WorkoutEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $WorkoutEntryCopyWith(WorkoutEntry value, $Res Function(WorkoutEntry) _then) = _$WorkoutEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, WorkoutData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$WorkoutDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$WorkoutEntryCopyWithImpl<$Res>
    implements $WorkoutEntryCopyWith<$Res> {
  _$WorkoutEntryCopyWithImpl(this._self, this._then);

  final WorkoutEntry _self;
  final $Res Function(WorkoutEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(WorkoutEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as WorkoutData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutDataCopyWith<$Res> get data {
  
  return $WorkoutDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class HabitCompletionEntry implements JournalEntity {
  const HabitCompletionEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'habitCompletion';
  factory HabitCompletionEntry.fromJson(Map<String, dynamic> json) => _$HabitCompletionEntryFromJson(json);

@override final  Metadata meta;
 final  HabitCompletionData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitCompletionEntryCopyWith<HabitCompletionEntry> get copyWith => _$HabitCompletionEntryCopyWithImpl<HabitCompletionEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HabitCompletionEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitCompletionEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.habitCompletion(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $HabitCompletionEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $HabitCompletionEntryCopyWith(HabitCompletionEntry value, $Res Function(HabitCompletionEntry) _then) = _$HabitCompletionEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, HabitCompletionData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$HabitCompletionDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$HabitCompletionEntryCopyWithImpl<$Res>
    implements $HabitCompletionEntryCopyWith<$Res> {
  _$HabitCompletionEntryCopyWithImpl(this._self, this._then);

  final HabitCompletionEntry _self;
  final $Res Function(HabitCompletionEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(HabitCompletionEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as HabitCompletionData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HabitCompletionDataCopyWith<$Res> get data {
  
  return $HabitCompletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class SurveyEntry implements JournalEntity {
  const SurveyEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'survey';
  factory SurveyEntry.fromJson(Map<String, dynamic> json) => _$SurveyEntryFromJson(json);

@override final  Metadata meta;
 final  SurveyData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SurveyEntryCopyWith<SurveyEntry> get copyWith => _$SurveyEntryCopyWithImpl<SurveyEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SurveyEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SurveyEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.survey(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $SurveyEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $SurveyEntryCopyWith(SurveyEntry value, $Res Function(SurveyEntry) _then) = _$SurveyEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, SurveyData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$SurveyDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$SurveyEntryCopyWithImpl<$Res>
    implements $SurveyEntryCopyWith<$Res> {
  _$SurveyEntryCopyWithImpl(this._self, this._then);

  final SurveyEntry _self;
  final $Res Function(SurveyEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(SurveyEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SurveyData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SurveyDataCopyWith<$Res> get data {
  
  return $SurveyDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class DayPlanEntry implements JournalEntity {
  const DayPlanEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'dayPlan';
  factory DayPlanEntry.fromJson(Map<String, dynamic> json) => _$DayPlanEntryFromJson(json);

@override final  Metadata meta;
 final  DayPlanData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayPlanEntryCopyWith<DayPlanEntry> get copyWith => _$DayPlanEntryCopyWithImpl<DayPlanEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayPlanEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.dayPlan(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $DayPlanEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $DayPlanEntryCopyWith(DayPlanEntry value, $Res Function(DayPlanEntry) _then) = _$DayPlanEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, DayPlanData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$DayPlanDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$DayPlanEntryCopyWithImpl<$Res>
    implements $DayPlanEntryCopyWith<$Res> {
  _$DayPlanEntryCopyWithImpl(this._self, this._then);

  final DayPlanEntry _self;
  final $Res Function(DayPlanEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(DayPlanEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DayPlanData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayPlanDataCopyWith<$Res> get data {
  
  return $DayPlanDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class RatingEntry implements JournalEntity {
  const RatingEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'rating';
  factory RatingEntry.fromJson(Map<String, dynamic> json) => _$RatingEntryFromJson(json);

@override final  Metadata meta;
 final  RatingData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingEntryCopyWith<RatingEntry> get copyWith => _$RatingEntryCopyWithImpl<RatingEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RatingEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.rating(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $RatingEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $RatingEntryCopyWith(RatingEntry value, $Res Function(RatingEntry) _then) = _$RatingEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, RatingData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$RatingDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$RatingEntryCopyWithImpl<$Res>
    implements $RatingEntryCopyWith<$Res> {
  _$RatingEntryCopyWithImpl(this._self, this._then);

  final RatingEntry _self;
  final $Res Function(RatingEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(RatingEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as RatingData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingDataCopyWith<$Res> get data {
  
  return $RatingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class ProjectEntry implements JournalEntity {
  const ProjectEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'project';
  factory ProjectEntry.fromJson(Map<String, dynamic> json) => _$ProjectEntryFromJson(json);

@override final  Metadata meta;
 final  ProjectData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectEntryCopyWith<ProjectEntry> get copyWith => _$ProjectEntryCopyWithImpl<ProjectEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.project(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $ProjectEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $ProjectEntryCopyWith(ProjectEntry value, $Res Function(ProjectEntry) _then) = _$ProjectEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, ProjectData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$ProjectDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$ProjectEntryCopyWithImpl<$Res>
    implements $ProjectEntryCopyWith<$Res> {
  _$ProjectEntryCopyWithImpl(this._self, this._then);

  final ProjectEntry _self;
  final $Res Function(ProjectEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(ProjectEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ProjectData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectDataCopyWith<$Res> get data {
  
  return $ProjectDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class RelationshipEntry implements JournalEntity {
  const RelationshipEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'relationship';
  factory RelationshipEntry.fromJson(Map<String, dynamic> json) => _$RelationshipEntryFromJson(json);

@override final  Metadata meta;
 final  RelationshipData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RelationshipEntryCopyWith<RelationshipEntry> get copyWith => _$RelationshipEntryCopyWithImpl<RelationshipEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RelationshipEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RelationshipEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.relationship(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $RelationshipEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $RelationshipEntryCopyWith(RelationshipEntry value, $Res Function(RelationshipEntry) _then) = _$RelationshipEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, RelationshipData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$RelationshipDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$RelationshipEntryCopyWithImpl<$Res>
    implements $RelationshipEntryCopyWith<$Res> {
  _$RelationshipEntryCopyWithImpl(this._self, this._then);

  final RelationshipEntry _self;
  final $Res Function(RelationshipEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(RelationshipEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as RelationshipData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RelationshipDataCopyWith<$Res> get data {
  
  return $RelationshipDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class CheckInEntry implements JournalEntity {
  const CheckInEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'checkIn';
  factory CheckInEntry.fromJson(Map<String, dynamic> json) => _$CheckInEntryFromJson(json);

@override final  Metadata meta;
 final  CheckInData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInEntryCopyWith<CheckInEntry> get copyWith => _$CheckInEntryCopyWithImpl<CheckInEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckInEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.checkIn(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $CheckInEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $CheckInEntryCopyWith(CheckInEntry value, $Res Function(CheckInEntry) _then) = _$CheckInEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, CheckInData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$CheckInDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$CheckInEntryCopyWithImpl<$Res>
    implements $CheckInEntryCopyWith<$Res> {
  _$CheckInEntryCopyWithImpl(this._self, this._then);

  final CheckInEntry _self;
  final $Res Function(CheckInEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(CheckInEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as CheckInData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckInDataCopyWith<$Res> get data {
  
  return $CheckInDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class GoalEntry implements JournalEntity {
  const GoalEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'goal';
  factory GoalEntry.fromJson(Map<String, dynamic> json) => _$GoalEntryFromJson(json);

@override final  Metadata meta;
 final  GoalData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalEntryCopyWith<GoalEntry> get copyWith => _$GoalEntryCopyWithImpl<GoalEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.goal(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $GoalEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $GoalEntryCopyWith(GoalEntry value, $Res Function(GoalEntry) _then) = _$GoalEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, GoalData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$GoalDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$GoalEntryCopyWithImpl<$Res>
    implements $GoalEntryCopyWith<$Res> {
  _$GoalEntryCopyWithImpl(this._self, this._then);

  final GoalEntry _self;
  final $Res Function(GoalEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(GoalEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GoalData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GoalDataCopyWith<$Res> get data {
  
  return $GoalDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class PullRequestEntry implements JournalEntity {
  const PullRequestEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'pullRequest';
  factory PullRequestEntry.fromJson(Map<String, dynamic> json) => _$PullRequestEntryFromJson(json);

@override final  Metadata meta;
 final  PullRequestData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PullRequestEntryCopyWith<PullRequestEntry> get copyWith => _$PullRequestEntryCopyWithImpl<PullRequestEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PullRequestEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PullRequestEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.pullRequest(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $PullRequestEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $PullRequestEntryCopyWith(PullRequestEntry value, $Res Function(PullRequestEntry) _then) = _$PullRequestEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, PullRequestData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$PullRequestDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$PullRequestEntryCopyWithImpl<$Res>
    implements $PullRequestEntryCopyWith<$Res> {
  _$PullRequestEntryCopyWithImpl(this._self, this._then);

  final PullRequestEntry _self;
  final $Res Function(PullRequestEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(PullRequestEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as PullRequestData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PullRequestDataCopyWith<$Res> get data {
  
  return $PullRequestDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class TaskDocumentEntry implements JournalEntity {
  const TaskDocumentEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'taskDocument';
  factory TaskDocumentEntry.fromJson(Map<String, dynamic> json) => _$TaskDocumentEntryFromJson(json);

@override final  Metadata meta;
 final  TaskDocumentData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDocumentEntryCopyWith<TaskDocumentEntry> get copyWith => _$TaskDocumentEntryCopyWithImpl<TaskDocumentEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDocumentEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDocumentEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.taskDocument(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $TaskDocumentEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $TaskDocumentEntryCopyWith(TaskDocumentEntry value, $Res Function(TaskDocumentEntry) _then) = _$TaskDocumentEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, TaskDocumentData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$TaskDocumentDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$TaskDocumentEntryCopyWithImpl<$Res>
    implements $TaskDocumentEntryCopyWith<$Res> {
  _$TaskDocumentEntryCopyWithImpl(this._self, this._then);

  final TaskDocumentEntry _self;
  final $Res Function(TaskDocumentEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(TaskDocumentEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TaskDocumentData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskDocumentDataCopyWith<$Res> get data {
  
  return $TaskDocumentDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class TaskDocumentVersionEntry implements JournalEntity {
  const TaskDocumentVersionEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'taskDocumentVersion';
  factory TaskDocumentVersionEntry.fromJson(Map<String, dynamic> json) => _$TaskDocumentVersionEntryFromJson(json);

@override final  Metadata meta;
 final  TaskDocumentVersionData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDocumentVersionEntryCopyWith<TaskDocumentVersionEntry> get copyWith => _$TaskDocumentVersionEntryCopyWithImpl<TaskDocumentVersionEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDocumentVersionEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDocumentVersionEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.taskDocumentVersion(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $TaskDocumentVersionEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $TaskDocumentVersionEntryCopyWith(TaskDocumentVersionEntry value, $Res Function(TaskDocumentVersionEntry) _then) = _$TaskDocumentVersionEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, TaskDocumentVersionData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$TaskDocumentVersionDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$TaskDocumentVersionEntryCopyWithImpl<$Res>
    implements $TaskDocumentVersionEntryCopyWith<$Res> {
  _$TaskDocumentVersionEntryCopyWithImpl(this._self, this._then);

  final TaskDocumentVersionEntry _self;
  final $Res Function(TaskDocumentVersionEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(TaskDocumentVersionEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TaskDocumentVersionData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskDocumentVersionDataCopyWith<$Res> get data {
  
  return $TaskDocumentVersionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class SocialPostEntry implements JournalEntity {
  const SocialPostEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'socialPost';
  factory SocialPostEntry.fromJson(Map<String, dynamic> json) => _$SocialPostEntryFromJson(json);

@override final  Metadata meta;
 final  SocialPostData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialPostEntryCopyWith<SocialPostEntry> get copyWith => _$SocialPostEntryCopyWithImpl<SocialPostEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SocialPostEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialPostEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.socialPost(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $SocialPostEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $SocialPostEntryCopyWith(SocialPostEntry value, $Res Function(SocialPostEntry) _then) = _$SocialPostEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, SocialPostData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$SocialPostDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$SocialPostEntryCopyWithImpl<$Res>
    implements $SocialPostEntryCopyWith<$Res> {
  _$SocialPostEntryCopyWithImpl(this._self, this._then);

  final SocialPostEntry _self;
  final $Res Function(SocialPostEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(SocialPostEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SocialPostData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SocialPostDataCopyWith<$Res> get data {
  
  return $SocialPostDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class ListenEntry implements JournalEntity {
  const ListenEntry({required this.meta, required this.data, this.entryText, this.geolocation,  String? $type}): $type = $type ?? 'listen';
  factory ListenEntry.fromJson(Map<String, dynamic> json) => _$ListenEntryFromJson(json);

@override final  Metadata meta;
 final  ListenData data;
@override final  EntryText? entryText;
@override final  Geolocation? geolocation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListenEntryCopyWith<ListenEntry> get copyWith => _$ListenEntryCopyWithImpl<ListenEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListenEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListenEntry&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.data, data) || other.data == data)&&(identical(other.entryText, entryText) || other.entryText == entryText)&&(identical(other.geolocation, geolocation) || other.geolocation == geolocation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,meta,data,entryText,geolocation);
}

@override
String toString() {
    return 'JournalEntity.listen(meta: $meta, data: $data, entryText: $entryText, geolocation: $geolocation)';
}


}

/// @nodoc
abstract mixin class $ListenEntryCopyWith<$Res> implements $JournalEntityCopyWith<$Res> {
  factory $ListenEntryCopyWith(ListenEntry value, $Res Function(ListenEntry) _then) = _$ListenEntryCopyWithImpl;
@override @useResult
$Res call({
 Metadata meta, ListenData data, EntryText? entryText, Geolocation? geolocation
});


@override $MetadataCopyWith<$Res> get meta;$ListenDataCopyWith<$Res> get data;@override $EntryTextCopyWith<$Res>? get entryText;@override $GeolocationCopyWith<$Res>? get geolocation;

}
/// @nodoc
class _$ListenEntryCopyWithImpl<$Res>
    implements $ListenEntryCopyWith<$Res> {
  _$ListenEntryCopyWithImpl(this._self, this._then);

  final ListenEntry _self;
  final $Res Function(ListenEntry) _then;

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meta = null,Object? data = null,Object? entryText = freezed,Object? geolocation = freezed,}) {
  return _then(ListenEntry(
meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Metadata,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ListenData,entryText: freezed == entryText ? _self.entryText : entryText // ignore: cast_nullable_to_non_nullable
as EntryText?,geolocation: freezed == geolocation ? _self.geolocation : geolocation // ignore: cast_nullable_to_non_nullable
as Geolocation?,
  ));
}

/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetadataCopyWith<$Res> get meta {
  
  return $MetadataCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListenDataCopyWith<$Res> get data {
  
  return $ListenDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryTextCopyWith<$Res>? get entryText {
    if (_self.entryText == null) {
    return null;
  }

  return $EntryTextCopyWith<$Res>(_self.entryText!, (value) {
    return _then(_self.copyWith(entryText: value));
  });
}/// Create a copy of JournalEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeolocationCopyWith<$Res>? get geolocation {
    if (_self.geolocation == null) {
    return null;
  }

  return $GeolocationCopyWith<$Res>(_self.geolocation!, (value) {
    return _then(_self.copyWith(geolocation: value));
  });
}
}

// dart format on
