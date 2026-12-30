// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_briefing_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayBriefingData {

/// One to three sentences: where the day stands and what matters next.
 String get lead;/// Whether private entries were shown when this was written, so it may
/// name them.
 bool get mayNamePrivate;/// A sentence on where a task stands, by task id.
 Map<String, String> get taskLines;/// A sentence on a goal for this day, by the goal's agent id.
 Map<String, String> get goalLines;/// The minute of the day from which a goal is worth raising, by the
/// goal's agent id; a goal without one is worth raising at any hour.
 Map<String, int> get goalsFrom;
/// Create a copy of DayBriefingData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayBriefingDataCopyWith<DayBriefingData> get copyWith => _$DayBriefingDataCopyWithImpl<DayBriefingData>(this as DayBriefingData, _$identity);

  /// Serializes this DayBriefingData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayBriefingData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayBriefingData&&(identical(other.lead, _this.lead) || other.lead == _this.lead)&&(identical(other.mayNamePrivate, _this.mayNamePrivate) || other.mayNamePrivate == _this.mayNamePrivate)&&const DeepCollectionEquality().equals(other.taskLines, _this.taskLines)&&const DeepCollectionEquality().equals(other.goalLines, _this.goalLines)&&const DeepCollectionEquality().equals(other.goalsFrom, _this.goalsFrom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayBriefingData;
  return Object.hash(runtimeType,_this.lead,_this.mayNamePrivate,const DeepCollectionEquality().hash(_this.taskLines),const DeepCollectionEquality().hash(_this.goalLines),const DeepCollectionEquality().hash(_this.goalsFrom));
}

@override
String toString() {
  final _this = this as DayBriefingData;
  return 'DayBriefingData(lead: ${_this.lead}, mayNamePrivate: ${_this.mayNamePrivate}, taskLines: ${_this.taskLines}, goalLines: ${_this.goalLines}, goalsFrom: ${_this.goalsFrom})';
}


}

/// @nodoc
abstract mixin class $DayBriefingDataCopyWith<$Res>  {
  factory $DayBriefingDataCopyWith(DayBriefingData value, $Res Function(DayBriefingData) _then) = _$DayBriefingDataCopyWithImpl;
@useResult
$Res call({
 String lead, bool mayNamePrivate, Map<String, String> taskLines, Map<String, String> goalLines, Map<String, int> goalsFrom
});




}
/// @nodoc
class _$DayBriefingDataCopyWithImpl<$Res>
    implements $DayBriefingDataCopyWith<$Res> {
  _$DayBriefingDataCopyWithImpl(this._self, this._then);

  final DayBriefingData _self;
  final $Res Function(DayBriefingData) _then;

/// Create a copy of DayBriefingData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lead = null,Object? mayNamePrivate = null,Object? taskLines = null,Object? goalLines = null,Object? goalsFrom = null,}) {
  return _then(DayBriefingData(
lead: null == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as String,mayNamePrivate: null == mayNamePrivate ? _self.mayNamePrivate : mayNamePrivate // ignore: cast_nullable_to_non_nullable
as bool,taskLines: null == taskLines ? _self.taskLines : taskLines // ignore: cast_nullable_to_non_nullable
as Map<String, String>,goalLines: null == goalLines ? _self.goalLines : goalLines // ignore: cast_nullable_to_non_nullable
as Map<String, String>,goalsFrom: null == goalsFrom ? _self.goalsFrom : goalsFrom // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [DayBriefingData].
extension DayBriefingDataPatterns on DayBriefingData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayBriefingData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayBriefingData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayBriefingData value)  $default,){
final _that = this;
switch (_that) {
case _DayBriefingData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayBriefingData value)?  $default,){
final _that = this;
switch (_that) {
case _DayBriefingData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String lead,  bool mayNamePrivate,  Map<String, String> taskLines,  Map<String, String> goalLines,  Map<String, int> goalsFrom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayBriefingData() when $default != null:
return $default(_that.lead,_that.mayNamePrivate,_that.taskLines,_that.goalLines,_that.goalsFrom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String lead,  bool mayNamePrivate,  Map<String, String> taskLines,  Map<String, String> goalLines,  Map<String, int> goalsFrom)  $default,) {final _that = this;
switch (_that) {
case _DayBriefingData():
return $default(_that.lead,_that.mayNamePrivate,_that.taskLines,_that.goalLines,_that.goalsFrom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String lead,  bool mayNamePrivate,  Map<String, String> taskLines,  Map<String, String> goalLines,  Map<String, int> goalsFrom)?  $default,) {final _that = this;
switch (_that) {
case _DayBriefingData() when $default != null:
return $default(_that.lead,_that.mayNamePrivate,_that.taskLines,_that.goalLines,_that.goalsFrom);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DayBriefingData implements DayBriefingData {
  const _DayBriefingData({required this.lead, required this.mayNamePrivate,  Map<String, String> taskLines = const {},  Map<String, String> goalLines = const {},  Map<String, int> goalsFrom = const {}}): _taskLines = taskLines,_goalLines = goalLines,_goalsFrom = goalsFrom;
  factory _DayBriefingData.fromJson(Map<String, dynamic> json) => _$DayBriefingDataFromJson(json);

/// One to three sentences: where the day stands and what matters next.
@override final  String lead;
/// Whether private entries were shown when this was written, so it may
/// name them.
@override final  bool mayNamePrivate;
/// A sentence on where a task stands, by task id.
 final  Map<String, String> _taskLines;
/// A sentence on where a task stands, by task id.
@override@JsonKey() Map<String, String> get taskLines {
  if (_taskLines is EqualUnmodifiableMapView) return _taskLines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_taskLines);
}

/// A sentence on a goal for this day, by the goal's agent id.
 final  Map<String, String> _goalLines;
/// A sentence on a goal for this day, by the goal's agent id.
@override@JsonKey() Map<String, String> get goalLines {
  if (_goalLines is EqualUnmodifiableMapView) return _goalLines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_goalLines);
}

/// The minute of the day from which a goal is worth raising, by the
/// goal's agent id; a goal without one is worth raising at any hour.
 final  Map<String, int> _goalsFrom;
/// The minute of the day from which a goal is worth raising, by the
/// goal's agent id; a goal without one is worth raising at any hour.
@override@JsonKey() Map<String, int> get goalsFrom {
  if (_goalsFrom is EqualUnmodifiableMapView) return _goalsFrom;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_goalsFrom);
}


/// Create a copy of DayBriefingData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayBriefingDataCopyWith<_DayBriefingData> get copyWith => __$DayBriefingDataCopyWithImpl<_DayBriefingData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayBriefingDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayBriefingData&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.mayNamePrivate, mayNamePrivate) || other.mayNamePrivate == mayNamePrivate)&&const DeepCollectionEquality().equals(other.taskLines, _taskLines)&&const DeepCollectionEquality().equals(other.goalLines, _goalLines)&&const DeepCollectionEquality().equals(other.goalsFrom, _goalsFrom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lead,mayNamePrivate,const DeepCollectionEquality().hash(_taskLines),const DeepCollectionEquality().hash(_goalLines),const DeepCollectionEquality().hash(_goalsFrom));
}

@override
String toString() {
    return 'DayBriefingData(lead: $lead, mayNamePrivate: $mayNamePrivate, taskLines: $taskLines, goalLines: $goalLines, goalsFrom: $goalsFrom)';
}


}

/// @nodoc
abstract mixin class _$DayBriefingDataCopyWith<$Res> implements $DayBriefingDataCopyWith<$Res> {
  factory _$DayBriefingDataCopyWith(_DayBriefingData value, $Res Function(_DayBriefingData) _then) = __$DayBriefingDataCopyWithImpl;
@override @useResult
$Res call({
 String lead, bool mayNamePrivate, Map<String, String> taskLines, Map<String, String> goalLines, Map<String, int> goalsFrom
});




}
/// @nodoc
class __$DayBriefingDataCopyWithImpl<$Res>
    implements _$DayBriefingDataCopyWith<$Res> {
  __$DayBriefingDataCopyWithImpl(this._self, this._then);

  final _DayBriefingData _self;
  final $Res Function(_DayBriefingData) _then;

/// Create a copy of DayBriefingData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lead = null,Object? mayNamePrivate = null,Object? taskLines = null,Object? goalLines = null,Object? goalsFrom = null,}) {
  return _then(_DayBriefingData(
lead: null == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as String,mayNamePrivate: null == mayNamePrivate ? _self.mayNamePrivate : mayNamePrivate // ignore: cast_nullable_to_non_nullable
as bool,taskLines: null == taskLines ? _self._taskLines : taskLines // ignore: cast_nullable_to_non_nullable
as Map<String, String>,goalLines: null == goalLines ? _self._goalLines : goalLines // ignore: cast_nullable_to_non_nullable
as Map<String, String>,goalsFrom: null == goalsFrom ? _self._goalsFrom : goalsFrom // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

// dart format on
