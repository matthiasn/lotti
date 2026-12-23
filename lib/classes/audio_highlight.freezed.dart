// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_highlight.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AudioHighlight {

 AudioHighlightSource get source;/// Verbatim from the recording's text.
 String? get quote;/// Where the passage starts and ends in the recording. Null when the
/// transcriber reported no times: the quote then plays the recording.
 int? get startMilliseconds; int? get endMilliseconds;
/// Create a copy of AudioHighlight
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioHighlightCopyWith<AudioHighlight> get copyWith => _$AudioHighlightCopyWithImpl<AudioHighlight>(this as AudioHighlight, _$identity);

  /// Serializes this AudioHighlight to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AudioHighlight;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioHighlight&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.quote, _this.quote) || other.quote == _this.quote)&&(identical(other.startMilliseconds, _this.startMilliseconds) || other.startMilliseconds == _this.startMilliseconds)&&(identical(other.endMilliseconds, _this.endMilliseconds) || other.endMilliseconds == _this.endMilliseconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AudioHighlight;
  return Object.hash(runtimeType,_this.source,_this.quote,_this.startMilliseconds,_this.endMilliseconds);
}

@override
String toString() {
  final _this = this as AudioHighlight;
  return 'AudioHighlight(source: ${_this.source}, quote: ${_this.quote}, startMilliseconds: ${_this.startMilliseconds}, endMilliseconds: ${_this.endMilliseconds})';
}


}

/// @nodoc
abstract mixin class $AudioHighlightCopyWith<$Res>  {
  factory $AudioHighlightCopyWith(AudioHighlight value, $Res Function(AudioHighlight) _then) = _$AudioHighlightCopyWithImpl;
@useResult
$Res call({
 AudioHighlightSource source, String? quote, int? startMilliseconds, int? endMilliseconds
});




}
/// @nodoc
class _$AudioHighlightCopyWithImpl<$Res>
    implements $AudioHighlightCopyWith<$Res> {
  _$AudioHighlightCopyWithImpl(this._self, this._then);

  final AudioHighlight _self;
  final $Res Function(AudioHighlight) _then;

/// Create a copy of AudioHighlight
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? quote = freezed,Object? startMilliseconds = freezed,Object? endMilliseconds = freezed,}) {
  return _then(AudioHighlight(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as AudioHighlightSource,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,startMilliseconds: freezed == startMilliseconds ? _self.startMilliseconds : startMilliseconds // ignore: cast_nullable_to_non_nullable
as int?,endMilliseconds: freezed == endMilliseconds ? _self.endMilliseconds : endMilliseconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [AudioHighlight].
extension AudioHighlightPatterns on AudioHighlight {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioHighlight value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioHighlight() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioHighlight value)  $default,){
final _that = this;
switch (_that) {
case _AudioHighlight():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioHighlight value)?  $default,){
final _that = this;
switch (_that) {
case _AudioHighlight() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AudioHighlightSource source,  String? quote,  int? startMilliseconds,  int? endMilliseconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioHighlight() when $default != null:
return $default(_that.source,_that.quote,_that.startMilliseconds,_that.endMilliseconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AudioHighlightSource source,  String? quote,  int? startMilliseconds,  int? endMilliseconds)  $default,) {final _that = this;
switch (_that) {
case _AudioHighlight():
return $default(_that.source,_that.quote,_that.startMilliseconds,_that.endMilliseconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AudioHighlightSource source,  String? quote,  int? startMilliseconds,  int? endMilliseconds)?  $default,) {final _that = this;
switch (_that) {
case _AudioHighlight() when $default != null:
return $default(_that.source,_that.quote,_that.startMilliseconds,_that.endMilliseconds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AudioHighlight implements AudioHighlight {
  const _AudioHighlight({required this.source, this.quote, this.startMilliseconds, this.endMilliseconds});
  factory _AudioHighlight.fromJson(Map<String, dynamic> json) => _$AudioHighlightFromJson(json);

@override final  AudioHighlightSource source;
/// Verbatim from the recording's text.
@override final  String? quote;
/// Where the passage starts and ends in the recording. Null when the
/// transcriber reported no times: the quote then plays the recording.
@override final  int? startMilliseconds;
@override final  int? endMilliseconds;

/// Create a copy of AudioHighlight
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioHighlightCopyWith<_AudioHighlight> get copyWith => __$AudioHighlightCopyWithImpl<_AudioHighlight>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioHighlightToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioHighlight&&(identical(other.source, source) || other.source == source)&&(identical(other.quote, quote) || other.quote == quote)&&(identical(other.startMilliseconds, startMilliseconds) || other.startMilliseconds == startMilliseconds)&&(identical(other.endMilliseconds, endMilliseconds) || other.endMilliseconds == endMilliseconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,source,quote,startMilliseconds,endMilliseconds);
}

@override
String toString() {
    return 'AudioHighlight(source: $source, quote: $quote, startMilliseconds: $startMilliseconds, endMilliseconds: $endMilliseconds)';
}


}

/// @nodoc
abstract mixin class _$AudioHighlightCopyWith<$Res> implements $AudioHighlightCopyWith<$Res> {
  factory _$AudioHighlightCopyWith(_AudioHighlight value, $Res Function(_AudioHighlight) _then) = __$AudioHighlightCopyWithImpl;
@override @useResult
$Res call({
 AudioHighlightSource source, String? quote, int? startMilliseconds, int? endMilliseconds
});




}
/// @nodoc
class __$AudioHighlightCopyWithImpl<$Res>
    implements _$AudioHighlightCopyWith<$Res> {
  __$AudioHighlightCopyWithImpl(this._self, this._then);

  final _AudioHighlight _self;
  final $Res Function(_AudioHighlight) _then;

/// Create a copy of AudioHighlight
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? quote = freezed,Object? startMilliseconds = freezed,Object? endMilliseconds = freezed,}) {
  return _then(_AudioHighlight(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as AudioHighlightSource,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,startMilliseconds: freezed == startMilliseconds ? _self.startMilliseconds : startMilliseconds // ignore: cast_nullable_to_non_nullable
as int?,endMilliseconds: freezed == endMilliseconds ? _self.endMilliseconds : endMilliseconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
