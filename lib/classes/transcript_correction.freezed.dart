// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transcript_correction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TranscriptCorrection {

 String get id; String get heard; String get term;/// Where in the transcript each occurrence of [heard] it covers starts.
 List<int> get offsets;@JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending) TranscriptCorrectionStatus get status; DateTime? get decidedAt;
/// Create a copy of TranscriptCorrection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranscriptCorrectionCopyWith<TranscriptCorrection> get copyWith => _$TranscriptCorrectionCopyWithImpl<TranscriptCorrection>(this as TranscriptCorrection, _$identity);

  /// Serializes this TranscriptCorrection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TranscriptCorrection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranscriptCorrection&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.heard, _this.heard) || other.heard == _this.heard)&&(identical(other.term, _this.term) || other.term == _this.term)&&const DeepCollectionEquality().equals(other.offsets, _this.offsets)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TranscriptCorrection;
  return Object.hash(runtimeType,_this.id,_this.heard,_this.term,const DeepCollectionEquality().hash(_this.offsets),_this.status,_this.decidedAt);
}

@override
String toString() {
  final _this = this as TranscriptCorrection;
  return 'TranscriptCorrection(id: ${_this.id}, heard: ${_this.heard}, term: ${_this.term}, offsets: ${_this.offsets}, status: ${_this.status}, decidedAt: ${_this.decidedAt})';
}


}

/// @nodoc
abstract mixin class $TranscriptCorrectionCopyWith<$Res>  {
  factory $TranscriptCorrectionCopyWith(TranscriptCorrection value, $Res Function(TranscriptCorrection) _then) = _$TranscriptCorrectionCopyWithImpl;
@useResult
$Res call({
 String id, String heard, String term, List<int> offsets,@JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending) TranscriptCorrectionStatus status, DateTime? decidedAt
});




}
/// @nodoc
class _$TranscriptCorrectionCopyWithImpl<$Res>
    implements $TranscriptCorrectionCopyWith<$Res> {
  _$TranscriptCorrectionCopyWithImpl(this._self, this._then);

  final TranscriptCorrection _self;
  final $Res Function(TranscriptCorrection) _then;

/// Create a copy of TranscriptCorrection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? heard = null,Object? term = null,Object? offsets = null,Object? status = null,Object? decidedAt = freezed,}) {
  return _then(TranscriptCorrection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,heard: null == heard ? _self.heard : heard // ignore: cast_nullable_to_non_nullable
as String,term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,offsets: null == offsets ? _self.offsets : offsets // ignore: cast_nullable_to_non_nullable
as List<int>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TranscriptCorrectionStatus,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TranscriptCorrection].
extension TranscriptCorrectionPatterns on TranscriptCorrection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TranscriptCorrection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TranscriptCorrection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TranscriptCorrection value)  $default,){
final _that = this;
switch (_that) {
case _TranscriptCorrection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TranscriptCorrection value)?  $default,){
final _that = this;
switch (_that) {
case _TranscriptCorrection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String heard,  String term,  List<int> offsets, @JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending)  TranscriptCorrectionStatus status,  DateTime? decidedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TranscriptCorrection() when $default != null:
return $default(_that.id,_that.heard,_that.term,_that.offsets,_that.status,_that.decidedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String heard,  String term,  List<int> offsets, @JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending)  TranscriptCorrectionStatus status,  DateTime? decidedAt)  $default,) {final _that = this;
switch (_that) {
case _TranscriptCorrection():
return $default(_that.id,_that.heard,_that.term,_that.offsets,_that.status,_that.decidedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String heard,  String term,  List<int> offsets, @JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending)  TranscriptCorrectionStatus status,  DateTime? decidedAt)?  $default,) {final _that = this;
switch (_that) {
case _TranscriptCorrection() when $default != null:
return $default(_that.id,_that.heard,_that.term,_that.offsets,_that.status,_that.decidedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TranscriptCorrection extends TranscriptCorrection {
  const _TranscriptCorrection({required this.id, required this.heard, required this.term, required  List<int> offsets, @JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending) this.status = TranscriptCorrectionStatus.pending, this.decidedAt}): _offsets = offsets,super._();
  factory _TranscriptCorrection.fromJson(Map<String, dynamic> json) => _$TranscriptCorrectionFromJson(json);

@override final  String id;
@override final  String heard;
@override final  String term;
/// Where in the transcript each occurrence of [heard] it covers starts.
 final  List<int> _offsets;
/// Where in the transcript each occurrence of [heard] it covers starts.
@override List<int> get offsets {
  if (_offsets is EqualUnmodifiableListView) return _offsets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offsets);
}

@override@JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending) final  TranscriptCorrectionStatus status;
@override final  DateTime? decidedAt;

/// Create a copy of TranscriptCorrection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TranscriptCorrectionCopyWith<_TranscriptCorrection> get copyWith => __$TranscriptCorrectionCopyWithImpl<_TranscriptCorrection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TranscriptCorrectionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TranscriptCorrection&&(identical(other.id, id) || other.id == id)&&(identical(other.heard, heard) || other.heard == heard)&&(identical(other.term, term) || other.term == term)&&const DeepCollectionEquality().equals(other.offsets, _offsets)&&(identical(other.status, status) || other.status == status)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,heard,term,const DeepCollectionEquality().hash(_offsets),status,decidedAt);
}

@override
String toString() {
    return 'TranscriptCorrection(id: $id, heard: $heard, term: $term, offsets: $offsets, status: $status, decidedAt: $decidedAt)';
}


}

/// @nodoc
abstract mixin class _$TranscriptCorrectionCopyWith<$Res> implements $TranscriptCorrectionCopyWith<$Res> {
  factory _$TranscriptCorrectionCopyWith(_TranscriptCorrection value, $Res Function(_TranscriptCorrection) _then) = __$TranscriptCorrectionCopyWithImpl;
@override @useResult
$Res call({
 String id, String heard, String term, List<int> offsets,@JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending) TranscriptCorrectionStatus status, DateTime? decidedAt
});




}
/// @nodoc
class __$TranscriptCorrectionCopyWithImpl<$Res>
    implements _$TranscriptCorrectionCopyWith<$Res> {
  __$TranscriptCorrectionCopyWithImpl(this._self, this._then);

  final _TranscriptCorrection _self;
  final $Res Function(_TranscriptCorrection) _then;

/// Create a copy of TranscriptCorrection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? heard = null,Object? term = null,Object? offsets = null,Object? status = null,Object? decidedAt = freezed,}) {
  return _then(_TranscriptCorrection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,heard: null == heard ? _self.heard : heard // ignore: cast_nullable_to_non_nullable
as String,term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,offsets: null == offsets ? _self._offsets : offsets // ignore: cast_nullable_to_non_nullable
as List<int>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TranscriptCorrectionStatus,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
