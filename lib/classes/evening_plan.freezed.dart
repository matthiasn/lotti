// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'evening_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EveningPlanItem {

 String get id; String get title;/// The task this item stands for, where one exists.
 String? get taskId;/// The goal agent this item stands for, where one exists.
 String? get goalId; int? get estimateMinutes;/// The event the item follows ("after breakfast").
 String? get startCue;/// A first step of about two minutes.
 String? get firstStep;@JsonKey(unknownEnumValue: EveningPlanItemOutcome.open) EveningPlanItemOutcome get outcome;
/// Create a copy of EveningPlanItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EveningPlanItemCopyWith<EveningPlanItem> get copyWith => _$EveningPlanItemCopyWithImpl<EveningPlanItem>(this as EveningPlanItem, _$identity);

  /// Serializes this EveningPlanItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EveningPlanItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EveningPlanItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.goalId, _this.goalId) || other.goalId == _this.goalId)&&(identical(other.estimateMinutes, _this.estimateMinutes) || other.estimateMinutes == _this.estimateMinutes)&&(identical(other.startCue, _this.startCue) || other.startCue == _this.startCue)&&(identical(other.firstStep, _this.firstStep) || other.firstStep == _this.firstStep)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EveningPlanItem;
  return Object.hash(runtimeType,_this.id,_this.title,_this.taskId,_this.goalId,_this.estimateMinutes,_this.startCue,_this.firstStep,_this.outcome);
}

@override
String toString() {
  final _this = this as EveningPlanItem;
  return 'EveningPlanItem(id: ${_this.id}, title: ${_this.title}, taskId: ${_this.taskId}, goalId: ${_this.goalId}, estimateMinutes: ${_this.estimateMinutes}, startCue: ${_this.startCue}, firstStep: ${_this.firstStep}, outcome: ${_this.outcome})';
}


}

/// @nodoc
abstract mixin class $EveningPlanItemCopyWith<$Res>  {
  factory $EveningPlanItemCopyWith(EveningPlanItem value, $Res Function(EveningPlanItem) _then) = _$EveningPlanItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? taskId, String? goalId, int? estimateMinutes, String? startCue, String? firstStep,@JsonKey(unknownEnumValue: EveningPlanItemOutcome.open) EveningPlanItemOutcome outcome
});




}
/// @nodoc
class _$EveningPlanItemCopyWithImpl<$Res>
    implements $EveningPlanItemCopyWith<$Res> {
  _$EveningPlanItemCopyWithImpl(this._self, this._then);

  final EveningPlanItem _self;
  final $Res Function(EveningPlanItem) _then;

/// Create a copy of EveningPlanItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? taskId = freezed,Object? goalId = freezed,Object? estimateMinutes = freezed,Object? startCue = freezed,Object? firstStep = freezed,Object? outcome = null,}) {
  return _then(EveningPlanItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,goalId: freezed == goalId ? _self.goalId : goalId // ignore: cast_nullable_to_non_nullable
as String?,estimateMinutes: freezed == estimateMinutes ? _self.estimateMinutes : estimateMinutes // ignore: cast_nullable_to_non_nullable
as int?,startCue: freezed == startCue ? _self.startCue : startCue // ignore: cast_nullable_to_non_nullable
as String?,firstStep: freezed == firstStep ? _self.firstStep : firstStep // ignore: cast_nullable_to_non_nullable
as String?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as EveningPlanItemOutcome,
  ));
}

}


/// Adds pattern-matching-related methods to [EveningPlanItem].
extension EveningPlanItemPatterns on EveningPlanItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EveningPlanItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EveningPlanItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EveningPlanItem value)  $default,){
final _that = this;
switch (_that) {
case _EveningPlanItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EveningPlanItem value)?  $default,){
final _that = this;
switch (_that) {
case _EveningPlanItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? taskId,  String? goalId,  int? estimateMinutes,  String? startCue,  String? firstStep, @JsonKey(unknownEnumValue: EveningPlanItemOutcome.open)  EveningPlanItemOutcome outcome)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EveningPlanItem() when $default != null:
return $default(_that.id,_that.title,_that.taskId,_that.goalId,_that.estimateMinutes,_that.startCue,_that.firstStep,_that.outcome);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? taskId,  String? goalId,  int? estimateMinutes,  String? startCue,  String? firstStep, @JsonKey(unknownEnumValue: EveningPlanItemOutcome.open)  EveningPlanItemOutcome outcome)  $default,) {final _that = this;
switch (_that) {
case _EveningPlanItem():
return $default(_that.id,_that.title,_that.taskId,_that.goalId,_that.estimateMinutes,_that.startCue,_that.firstStep,_that.outcome);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? taskId,  String? goalId,  int? estimateMinutes,  String? startCue,  String? firstStep, @JsonKey(unknownEnumValue: EveningPlanItemOutcome.open)  EveningPlanItemOutcome outcome)?  $default,) {final _that = this;
switch (_that) {
case _EveningPlanItem() when $default != null:
return $default(_that.id,_that.title,_that.taskId,_that.goalId,_that.estimateMinutes,_that.startCue,_that.firstStep,_that.outcome);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EveningPlanItem implements EveningPlanItem {
  const _EveningPlanItem({required this.id, required this.title, this.taskId, this.goalId, this.estimateMinutes, this.startCue, this.firstStep, @JsonKey(unknownEnumValue: EveningPlanItemOutcome.open) this.outcome = EveningPlanItemOutcome.open});
  factory _EveningPlanItem.fromJson(Map<String, dynamic> json) => _$EveningPlanItemFromJson(json);

@override final  String id;
@override final  String title;
/// The task this item stands for, where one exists.
@override final  String? taskId;
/// The goal agent this item stands for, where one exists.
@override final  String? goalId;
@override final  int? estimateMinutes;
/// The event the item follows ("after breakfast").
@override final  String? startCue;
/// A first step of about two minutes.
@override final  String? firstStep;
@override@JsonKey(unknownEnumValue: EveningPlanItemOutcome.open) final  EveningPlanItemOutcome outcome;

/// Create a copy of EveningPlanItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EveningPlanItemCopyWith<_EveningPlanItem> get copyWith => __$EveningPlanItemCopyWithImpl<_EveningPlanItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EveningPlanItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EveningPlanItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.goalId, goalId) || other.goalId == goalId)&&(identical(other.estimateMinutes, estimateMinutes) || other.estimateMinutes == estimateMinutes)&&(identical(other.startCue, startCue) || other.startCue == startCue)&&(identical(other.firstStep, firstStep) || other.firstStep == firstStep)&&(identical(other.outcome, outcome) || other.outcome == outcome));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,taskId,goalId,estimateMinutes,startCue,firstStep,outcome);
}

@override
String toString() {
    return 'EveningPlanItem(id: $id, title: $title, taskId: $taskId, goalId: $goalId, estimateMinutes: $estimateMinutes, startCue: $startCue, firstStep: $firstStep, outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class _$EveningPlanItemCopyWith<$Res> implements $EveningPlanItemCopyWith<$Res> {
  factory _$EveningPlanItemCopyWith(_EveningPlanItem value, $Res Function(_EveningPlanItem) _then) = __$EveningPlanItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? taskId, String? goalId, int? estimateMinutes, String? startCue, String? firstStep,@JsonKey(unknownEnumValue: EveningPlanItemOutcome.open) EveningPlanItemOutcome outcome
});




}
/// @nodoc
class __$EveningPlanItemCopyWithImpl<$Res>
    implements _$EveningPlanItemCopyWith<$Res> {
  __$EveningPlanItemCopyWithImpl(this._self, this._then);

  final _EveningPlanItem _self;
  final $Res Function(_EveningPlanItem) _then;

/// Create a copy of EveningPlanItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? taskId = freezed,Object? goalId = freezed,Object? estimateMinutes = freezed,Object? startCue = freezed,Object? firstStep = freezed,Object? outcome = null,}) {
  return _then(_EveningPlanItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,goalId: freezed == goalId ? _self.goalId : goalId // ignore: cast_nullable_to_non_nullable
as String?,estimateMinutes: freezed == estimateMinutes ? _self.estimateMinutes : estimateMinutes // ignore: cast_nullable_to_non_nullable
as int?,startCue: freezed == startCue ? _self.startCue : startCue // ignore: cast_nullable_to_non_nullable
as String?,firstStep: freezed == firstStep ? _self.firstStep : firstStep // ignore: cast_nullable_to_non_nullable
as String?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as EveningPlanItemOutcome,
  ));
}


}


/// @nodoc
mixin _$EveningCarryOver {

 String get id; String get title; String? get taskId;@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) EveningCarryOverDecision? get decision;/// The day a moved item went to; null means not picked yet.
 DateTime? get movedTo;
/// Create a copy of EveningCarryOver
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EveningCarryOverCopyWith<EveningCarryOver> get copyWith => _$EveningCarryOverCopyWithImpl<EveningCarryOver>(this as EveningCarryOver, _$identity);

  /// Serializes this EveningCarryOver to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EveningCarryOver;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EveningCarryOver&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.movedTo, _this.movedTo) || other.movedTo == _this.movedTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EveningCarryOver;
  return Object.hash(runtimeType,_this.id,_this.title,_this.taskId,_this.decision,_this.movedTo);
}

@override
String toString() {
  final _this = this as EveningCarryOver;
  return 'EveningCarryOver(id: ${_this.id}, title: ${_this.title}, taskId: ${_this.taskId}, decision: ${_this.decision}, movedTo: ${_this.movedTo})';
}


}

/// @nodoc
abstract mixin class $EveningCarryOverCopyWith<$Res>  {
  factory $EveningCarryOverCopyWith(EveningCarryOver value, $Res Function(EveningCarryOver) _then) = _$EveningCarryOverCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? taskId,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) EveningCarryOverDecision? decision, DateTime? movedTo
});




}
/// @nodoc
class _$EveningCarryOverCopyWithImpl<$Res>
    implements $EveningCarryOverCopyWith<$Res> {
  _$EveningCarryOverCopyWithImpl(this._self, this._then);

  final EveningCarryOver _self;
  final $Res Function(EveningCarryOver) _then;

/// Create a copy of EveningCarryOver
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? taskId = freezed,Object? decision = freezed,Object? movedTo = freezed,}) {
  return _then(EveningCarryOver(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as EveningCarryOverDecision?,movedTo: freezed == movedTo ? _self.movedTo : movedTo // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [EveningCarryOver].
extension EveningCarryOverPatterns on EveningCarryOver {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EveningCarryOver value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EveningCarryOver() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EveningCarryOver value)  $default,){
final _that = this;
switch (_that) {
case _EveningCarryOver():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EveningCarryOver value)?  $default,){
final _that = this;
switch (_that) {
case _EveningCarryOver() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? taskId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  EveningCarryOverDecision? decision,  DateTime? movedTo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EveningCarryOver() when $default != null:
return $default(_that.id,_that.title,_that.taskId,_that.decision,_that.movedTo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? taskId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  EveningCarryOverDecision? decision,  DateTime? movedTo)  $default,) {final _that = this;
switch (_that) {
case _EveningCarryOver():
return $default(_that.id,_that.title,_that.taskId,_that.decision,_that.movedTo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? taskId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  EveningCarryOverDecision? decision,  DateTime? movedTo)?  $default,) {final _that = this;
switch (_that) {
case _EveningCarryOver() when $default != null:
return $default(_that.id,_that.title,_that.taskId,_that.decision,_that.movedTo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EveningCarryOver implements EveningCarryOver {
  const _EveningCarryOver({required this.id, required this.title, this.taskId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.decision, this.movedTo});
  factory _EveningCarryOver.fromJson(Map<String, dynamic> json) => _$EveningCarryOverFromJson(json);

@override final  String id;
@override final  String title;
@override final  String? taskId;
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  EveningCarryOverDecision? decision;
/// The day a moved item went to; null means not picked yet.
@override final  DateTime? movedTo;

/// Create a copy of EveningCarryOver
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EveningCarryOverCopyWith<_EveningCarryOver> get copyWith => __$EveningCarryOverCopyWithImpl<_EveningCarryOver>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EveningCarryOverToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EveningCarryOver&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.movedTo, movedTo) || other.movedTo == movedTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,taskId,decision,movedTo);
}

@override
String toString() {
    return 'EveningCarryOver(id: $id, title: $title, taskId: $taskId, decision: $decision, movedTo: $movedTo)';
}


}

/// @nodoc
abstract mixin class _$EveningCarryOverCopyWith<$Res> implements $EveningCarryOverCopyWith<$Res> {
  factory _$EveningCarryOverCopyWith(_EveningCarryOver value, $Res Function(_EveningCarryOver) _then) = __$EveningCarryOverCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? taskId,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) EveningCarryOverDecision? decision, DateTime? movedTo
});




}
/// @nodoc
class __$EveningCarryOverCopyWithImpl<$Res>
    implements _$EveningCarryOverCopyWith<$Res> {
  __$EveningCarryOverCopyWithImpl(this._self, this._then);

  final _EveningCarryOver _self;
  final $Res Function(_EveningCarryOver) _then;

/// Create a copy of EveningCarryOver
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? taskId = freezed,Object? decision = freezed,Object? movedTo = freezed,}) {
  return _then(_EveningCarryOver(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as EveningCarryOverDecision?,movedTo: freezed == movedTo ? _self.movedTo : movedTo // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$EveningPlanTurn {

 String get step; String get text; bool get fromUser;/// The app asked the open card's question itself, after a tap and
/// without a model: [text] is empty and the words are the step's own.
 bool get fromApp;/// The cards shown under the turn: an A2UI v1.0 `createSurface` message
/// of the planning catalog, or null for words alone.
 Map<String, dynamic>? get surface;
/// Create a copy of EveningPlanTurn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EveningPlanTurnCopyWith<EveningPlanTurn> get copyWith => _$EveningPlanTurnCopyWithImpl<EveningPlanTurn>(this as EveningPlanTurn, _$identity);

  /// Serializes this EveningPlanTurn to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EveningPlanTurn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EveningPlanTurn&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.fromUser, _this.fromUser) || other.fromUser == _this.fromUser)&&(identical(other.fromApp, _this.fromApp) || other.fromApp == _this.fromApp)&&const DeepCollectionEquality().equals(other.surface, _this.surface));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EveningPlanTurn;
  return Object.hash(runtimeType,_this.step,_this.text,_this.fromUser,_this.fromApp,const DeepCollectionEquality().hash(_this.surface));
}

@override
String toString() {
  final _this = this as EveningPlanTurn;
  return 'EveningPlanTurn(step: ${_this.step}, text: ${_this.text}, fromUser: ${_this.fromUser}, fromApp: ${_this.fromApp}, surface: ${_this.surface})';
}


}

/// @nodoc
abstract mixin class $EveningPlanTurnCopyWith<$Res>  {
  factory $EveningPlanTurnCopyWith(EveningPlanTurn value, $Res Function(EveningPlanTurn) _then) = _$EveningPlanTurnCopyWithImpl;
@useResult
$Res call({
 String step, String text, bool fromUser, bool fromApp, Map<String, dynamic>? surface
});




}
/// @nodoc
class _$EveningPlanTurnCopyWithImpl<$Res>
    implements $EveningPlanTurnCopyWith<$Res> {
  _$EveningPlanTurnCopyWithImpl(this._self, this._then);

  final EveningPlanTurn _self;
  final $Res Function(EveningPlanTurn) _then;

/// Create a copy of EveningPlanTurn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? text = null,Object? fromUser = null,Object? fromApp = null,Object? surface = freezed,}) {
  return _then(EveningPlanTurn(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,fromUser: null == fromUser ? _self.fromUser : fromUser // ignore: cast_nullable_to_non_nullable
as bool,fromApp: null == fromApp ? _self.fromApp : fromApp // ignore: cast_nullable_to_non_nullable
as bool,surface: freezed == surface ? _self.surface : surface // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [EveningPlanTurn].
extension EveningPlanTurnPatterns on EveningPlanTurn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EveningPlanTurn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EveningPlanTurn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EveningPlanTurn value)  $default,){
final _that = this;
switch (_that) {
case _EveningPlanTurn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EveningPlanTurn value)?  $default,){
final _that = this;
switch (_that) {
case _EveningPlanTurn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String step,  String text,  bool fromUser,  bool fromApp,  Map<String, dynamic>? surface)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EveningPlanTurn() when $default != null:
return $default(_that.step,_that.text,_that.fromUser,_that.fromApp,_that.surface);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String step,  String text,  bool fromUser,  bool fromApp,  Map<String, dynamic>? surface)  $default,) {final _that = this;
switch (_that) {
case _EveningPlanTurn():
return $default(_that.step,_that.text,_that.fromUser,_that.fromApp,_that.surface);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String step,  String text,  bool fromUser,  bool fromApp,  Map<String, dynamic>? surface)?  $default,) {final _that = this;
switch (_that) {
case _EveningPlanTurn() when $default != null:
return $default(_that.step,_that.text,_that.fromUser,_that.fromApp,_that.surface);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EveningPlanTurn implements EveningPlanTurn {
  const _EveningPlanTurn({required this.step, required this.text, required this.fromUser, this.fromApp = false,  Map<String, dynamic>? surface}): _surface = surface;
  factory _EveningPlanTurn.fromJson(Map<String, dynamic> json) => _$EveningPlanTurnFromJson(json);

@override final  String step;
@override final  String text;
@override final  bool fromUser;
/// The app asked the open card's question itself, after a tap and
/// without a model: [text] is empty and the words are the step's own.
@override@JsonKey() final  bool fromApp;
/// The cards shown under the turn: an A2UI v1.0 `createSurface` message
/// of the planning catalog, or null for words alone.
 final  Map<String, dynamic>? _surface;
/// The cards shown under the turn: an A2UI v1.0 `createSurface` message
/// of the planning catalog, or null for words alone.
@override Map<String, dynamic>? get surface {
  final value = _surface;
  if (value == null) return null;
  if (_surface is EqualUnmodifiableMapView) return _surface;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of EveningPlanTurn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EveningPlanTurnCopyWith<_EveningPlanTurn> get copyWith => __$EveningPlanTurnCopyWithImpl<_EveningPlanTurn>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EveningPlanTurnToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EveningPlanTurn&&(identical(other.step, step) || other.step == step)&&(identical(other.text, text) || other.text == text)&&(identical(other.fromUser, fromUser) || other.fromUser == fromUser)&&(identical(other.fromApp, fromApp) || other.fromApp == fromApp)&&const DeepCollectionEquality().equals(other.surface, _surface));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,step,text,fromUser,fromApp,const DeepCollectionEquality().hash(_surface));
}

@override
String toString() {
    return 'EveningPlanTurn(step: $step, text: $text, fromUser: $fromUser, fromApp: $fromApp, surface: $surface)';
}


}

/// @nodoc
abstract mixin class _$EveningPlanTurnCopyWith<$Res> implements $EveningPlanTurnCopyWith<$Res> {
  factory _$EveningPlanTurnCopyWith(_EveningPlanTurn value, $Res Function(_EveningPlanTurn) _then) = __$EveningPlanTurnCopyWithImpl;
@override @useResult
$Res call({
 String step, String text, bool fromUser, bool fromApp, Map<String, dynamic>? surface
});




}
/// @nodoc
class __$EveningPlanTurnCopyWithImpl<$Res>
    implements _$EveningPlanTurnCopyWith<$Res> {
  __$EveningPlanTurnCopyWithImpl(this._self, this._then);

  final _EveningPlanTurn _self;
  final $Res Function(_EveningPlanTurn) _then;

/// Create a copy of EveningPlanTurn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? text = null,Object? fromUser = null,Object? fromApp = null,Object? surface = freezed,}) {
  return _then(_EveningPlanTurn(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,fromUser: null == fromUser ? _self.fromUser : fromUser // ignore: cast_nullable_to_non_nullable
as bool,fromApp: null == fromApp ? _self.fromApp : fromApp // ignore: cast_nullable_to_non_nullable
as bool,surface: freezed == surface ? _self._surface : surface // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$EveningPlanData {

/// The day the plan is for.
 DateTime get planDate;/// When the user confirmed the plan, or its latest change; null on a
/// draft.
 DateTime? get confirmedAt;/// Free minutes of the day as shown to the user during planning.
 int? get freeMinutes; List<EveningPlanItem> get items;/// Items the user named that are not in the plan (yet).
 List<EveningPlanItem> get candidates; List<EveningCarryOver> get carryOvers;/// The chat session that produced the plan; its model calls are billed
/// under this run key.
 String? get sessionId; List<EveningPlanTurn> get turns;/// The opener was answered or skipped.
 bool get openerDone;/// The user is done adding further items.
 bool get furtherItemsDone;
/// Create a copy of EveningPlanData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EveningPlanDataCopyWith<EveningPlanData> get copyWith => _$EveningPlanDataCopyWithImpl<EveningPlanData>(this as EveningPlanData, _$identity);

  /// Serializes this EveningPlanData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EveningPlanData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EveningPlanData&&(identical(other.planDate, _this.planDate) || other.planDate == _this.planDate)&&(identical(other.confirmedAt, _this.confirmedAt) || other.confirmedAt == _this.confirmedAt)&&(identical(other.freeMinutes, _this.freeMinutes) || other.freeMinutes == _this.freeMinutes)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.candidates, _this.candidates)&&const DeepCollectionEquality().equals(other.carryOvers, _this.carryOvers)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&const DeepCollectionEquality().equals(other.turns, _this.turns)&&(identical(other.openerDone, _this.openerDone) || other.openerDone == _this.openerDone)&&(identical(other.furtherItemsDone, _this.furtherItemsDone) || other.furtherItemsDone == _this.furtherItemsDone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EveningPlanData;
  return Object.hash(runtimeType,_this.planDate,_this.confirmedAt,_this.freeMinutes,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.candidates),const DeepCollectionEquality().hash(_this.carryOvers),_this.sessionId,const DeepCollectionEquality().hash(_this.turns),_this.openerDone,_this.furtherItemsDone);
}

@override
String toString() {
  final _this = this as EveningPlanData;
  return 'EveningPlanData(planDate: ${_this.planDate}, confirmedAt: ${_this.confirmedAt}, freeMinutes: ${_this.freeMinutes}, items: ${_this.items}, candidates: ${_this.candidates}, carryOvers: ${_this.carryOvers}, sessionId: ${_this.sessionId}, turns: ${_this.turns}, openerDone: ${_this.openerDone}, furtherItemsDone: ${_this.furtherItemsDone})';
}


}

/// @nodoc
abstract mixin class $EveningPlanDataCopyWith<$Res>  {
  factory $EveningPlanDataCopyWith(EveningPlanData value, $Res Function(EveningPlanData) _then) = _$EveningPlanDataCopyWithImpl;
@useResult
$Res call({
 DateTime planDate, DateTime? confirmedAt, int? freeMinutes, List<EveningPlanItem> items, List<EveningPlanItem> candidates, List<EveningCarryOver> carryOvers, String? sessionId, List<EveningPlanTurn> turns, bool openerDone, bool furtherItemsDone
});




}
/// @nodoc
class _$EveningPlanDataCopyWithImpl<$Res>
    implements $EveningPlanDataCopyWith<$Res> {
  _$EveningPlanDataCopyWithImpl(this._self, this._then);

  final EveningPlanData _self;
  final $Res Function(EveningPlanData) _then;

/// Create a copy of EveningPlanData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planDate = null,Object? confirmedAt = freezed,Object? freeMinutes = freezed,Object? items = null,Object? candidates = null,Object? carryOvers = null,Object? sessionId = freezed,Object? turns = null,Object? openerDone = null,Object? furtherItemsDone = null,}) {
  return _then(EveningPlanData(
planDate: null == planDate ? _self.planDate : planDate // ignore: cast_nullable_to_non_nullable
as DateTime,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeMinutes: freezed == freeMinutes ? _self.freeMinutes : freeMinutes // ignore: cast_nullable_to_non_nullable
as int?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<EveningPlanItem>,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<EveningPlanItem>,carryOvers: null == carryOvers ? _self.carryOvers : carryOvers // ignore: cast_nullable_to_non_nullable
as List<EveningCarryOver>,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,turns: null == turns ? _self.turns : turns // ignore: cast_nullable_to_non_nullable
as List<EveningPlanTurn>,openerDone: null == openerDone ? _self.openerDone : openerDone // ignore: cast_nullable_to_non_nullable
as bool,furtherItemsDone: null == furtherItemsDone ? _self.furtherItemsDone : furtherItemsDone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EveningPlanData].
extension EveningPlanDataPatterns on EveningPlanData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EveningPlanData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EveningPlanData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EveningPlanData value)  $default,){
final _that = this;
switch (_that) {
case _EveningPlanData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EveningPlanData value)?  $default,){
final _that = this;
switch (_that) {
case _EveningPlanData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime planDate,  DateTime? confirmedAt,  int? freeMinutes,  List<EveningPlanItem> items,  List<EveningPlanItem> candidates,  List<EveningCarryOver> carryOvers,  String? sessionId,  List<EveningPlanTurn> turns,  bool openerDone,  bool furtherItemsDone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EveningPlanData() when $default != null:
return $default(_that.planDate,_that.confirmedAt,_that.freeMinutes,_that.items,_that.candidates,_that.carryOvers,_that.sessionId,_that.turns,_that.openerDone,_that.furtherItemsDone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime planDate,  DateTime? confirmedAt,  int? freeMinutes,  List<EveningPlanItem> items,  List<EveningPlanItem> candidates,  List<EveningCarryOver> carryOvers,  String? sessionId,  List<EveningPlanTurn> turns,  bool openerDone,  bool furtherItemsDone)  $default,) {final _that = this;
switch (_that) {
case _EveningPlanData():
return $default(_that.planDate,_that.confirmedAt,_that.freeMinutes,_that.items,_that.candidates,_that.carryOvers,_that.sessionId,_that.turns,_that.openerDone,_that.furtherItemsDone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime planDate,  DateTime? confirmedAt,  int? freeMinutes,  List<EveningPlanItem> items,  List<EveningPlanItem> candidates,  List<EveningCarryOver> carryOvers,  String? sessionId,  List<EveningPlanTurn> turns,  bool openerDone,  bool furtherItemsDone)?  $default,) {final _that = this;
switch (_that) {
case _EveningPlanData() when $default != null:
return $default(_that.planDate,_that.confirmedAt,_that.freeMinutes,_that.items,_that.candidates,_that.carryOvers,_that.sessionId,_that.turns,_that.openerDone,_that.furtherItemsDone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EveningPlanData extends EveningPlanData {
  const _EveningPlanData({required this.planDate, this.confirmedAt, this.freeMinutes,  List<EveningPlanItem> items = const [],  List<EveningPlanItem> candidates = const [],  List<EveningCarryOver> carryOvers = const [], this.sessionId,  List<EveningPlanTurn> turns = const [], this.openerDone = false, this.furtherItemsDone = false}): _items = items,_candidates = candidates,_carryOvers = carryOvers,_turns = turns,super._();
  factory _EveningPlanData.fromJson(Map<String, dynamic> json) => _$EveningPlanDataFromJson(json);

/// The day the plan is for.
@override final  DateTime planDate;
/// When the user confirmed the plan, or its latest change; null on a
/// draft.
@override final  DateTime? confirmedAt;
/// Free minutes of the day as shown to the user during planning.
@override final  int? freeMinutes;
 final  List<EveningPlanItem> _items;
@override@JsonKey() List<EveningPlanItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Items the user named that are not in the plan (yet).
 final  List<EveningPlanItem> _candidates;
/// Items the user named that are not in the plan (yet).
@override@JsonKey() List<EveningPlanItem> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

 final  List<EveningCarryOver> _carryOvers;
@override@JsonKey() List<EveningCarryOver> get carryOvers {
  if (_carryOvers is EqualUnmodifiableListView) return _carryOvers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_carryOvers);
}

/// The chat session that produced the plan; its model calls are billed
/// under this run key.
@override final  String? sessionId;
 final  List<EveningPlanTurn> _turns;
@override@JsonKey() List<EveningPlanTurn> get turns {
  if (_turns is EqualUnmodifiableListView) return _turns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_turns);
}

/// The opener was answered or skipped.
@override@JsonKey() final  bool openerDone;
/// The user is done adding further items.
@override@JsonKey() final  bool furtherItemsDone;

/// Create a copy of EveningPlanData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EveningPlanDataCopyWith<_EveningPlanData> get copyWith => __$EveningPlanDataCopyWithImpl<_EveningPlanData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EveningPlanDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EveningPlanData&&(identical(other.planDate, planDate) || other.planDate == planDate)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.freeMinutes, freeMinutes) || other.freeMinutes == freeMinutes)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&const DeepCollectionEquality().equals(other.carryOvers, _carryOvers)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&const DeepCollectionEquality().equals(other.turns, _turns)&&(identical(other.openerDone, openerDone) || other.openerDone == openerDone)&&(identical(other.furtherItemsDone, furtherItemsDone) || other.furtherItemsDone == furtherItemsDone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planDate,confirmedAt,freeMinutes,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_candidates),const DeepCollectionEquality().hash(_carryOvers),sessionId,const DeepCollectionEquality().hash(_turns),openerDone,furtherItemsDone);
}

@override
String toString() {
    return 'EveningPlanData(planDate: $planDate, confirmedAt: $confirmedAt, freeMinutes: $freeMinutes, items: $items, candidates: $candidates, carryOvers: $carryOvers, sessionId: $sessionId, turns: $turns, openerDone: $openerDone, furtherItemsDone: $furtherItemsDone)';
}


}

/// @nodoc
abstract mixin class _$EveningPlanDataCopyWith<$Res> implements $EveningPlanDataCopyWith<$Res> {
  factory _$EveningPlanDataCopyWith(_EveningPlanData value, $Res Function(_EveningPlanData) _then) = __$EveningPlanDataCopyWithImpl;
@override @useResult
$Res call({
 DateTime planDate, DateTime? confirmedAt, int? freeMinutes, List<EveningPlanItem> items, List<EveningPlanItem> candidates, List<EveningCarryOver> carryOvers, String? sessionId, List<EveningPlanTurn> turns, bool openerDone, bool furtherItemsDone
});




}
/// @nodoc
class __$EveningPlanDataCopyWithImpl<$Res>
    implements _$EveningPlanDataCopyWith<$Res> {
  __$EveningPlanDataCopyWithImpl(this._self, this._then);

  final _EveningPlanData _self;
  final $Res Function(_EveningPlanData) _then;

/// Create a copy of EveningPlanData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planDate = null,Object? confirmedAt = freezed,Object? freeMinutes = freezed,Object? items = null,Object? candidates = null,Object? carryOvers = null,Object? sessionId = freezed,Object? turns = null,Object? openerDone = null,Object? furtherItemsDone = null,}) {
  return _then(_EveningPlanData(
planDate: null == planDate ? _self.planDate : planDate // ignore: cast_nullable_to_non_nullable
as DateTime,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeMinutes: freezed == freeMinutes ? _self.freeMinutes : freeMinutes // ignore: cast_nullable_to_non_nullable
as int?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<EveningPlanItem>,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<EveningPlanItem>,carryOvers: null == carryOvers ? _self._carryOvers : carryOvers // ignore: cast_nullable_to_non_nullable
as List<EveningCarryOver>,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,turns: null == turns ? _self._turns : turns // ignore: cast_nullable_to_non_nullable
as List<EveningPlanTurn>,openerDone: null == openerDone ? _self.openerDone : openerDone // ignore: cast_nullable_to_non_nullable
as bool,furtherItemsDone: null == furtherItemsDone ? _self.furtherItemsDone : furtherItemsDone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
