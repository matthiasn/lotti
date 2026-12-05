// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_settings_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitSettingsState {

 HabitDefinition get habitDefinition; bool get dirty; GlobalKey<FormBuilderState> get formKey;
/// Create a copy of HabitSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitSettingsStateCopyWith<HabitSettingsState> get copyWith => _$HabitSettingsStateCopyWithImpl<HabitSettingsState>(this as HabitSettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HabitSettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitSettingsState&&const DeepCollectionEquality().equals(other.habitDefinition, _this.habitDefinition)&&(identical(other.dirty, _this.dirty) || other.dirty == _this.dirty)&&(identical(other.formKey, _this.formKey) || other.formKey == _this.formKey));
}


@override
int get hashCode {
  final _this = this as HabitSettingsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.habitDefinition),_this.dirty,_this.formKey);
}

@override
String toString() {
  final _this = this as HabitSettingsState;
  return 'HabitSettingsState(habitDefinition: ${_this.habitDefinition}, dirty: ${_this.dirty}, formKey: ${_this.formKey})';
}


}

/// @nodoc
abstract mixin class $HabitSettingsStateCopyWith<$Res>  {
  factory $HabitSettingsStateCopyWith(HabitSettingsState value, $Res Function(HabitSettingsState) _then) = _$HabitSettingsStateCopyWithImpl;
@useResult
$Res call({
 HabitDefinition habitDefinition, bool dirty, GlobalKey<FormBuilderState> formKey
});




}
/// @nodoc
class _$HabitSettingsStateCopyWithImpl<$Res>
    implements $HabitSettingsStateCopyWith<$Res> {
  _$HabitSettingsStateCopyWithImpl(this._self, this._then);

  final HabitSettingsState _self;
  final $Res Function(HabitSettingsState) _then;

/// Create a copy of HabitSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? habitDefinition = freezed,Object? dirty = null,Object? formKey = null,}) {
  return _then(HabitSettingsState(
habitDefinition: freezed == habitDefinition ? _self.habitDefinition : habitDefinition // ignore: cast_nullable_to_non_nullable
as HabitDefinition,dirty: null == dirty ? _self.dirty : dirty // ignore: cast_nullable_to_non_nullable
as bool,formKey: null == formKey ? _self.formKey : formKey // ignore: cast_nullable_to_non_nullable
as GlobalKey<FormBuilderState>,
  ));
}

}


/// Adds pattern-matching-related methods to [HabitSettingsState].
extension HabitSettingsStatePatterns on HabitSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitSettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _HabitSettingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _HabitSettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HabitDefinition habitDefinition,  bool dirty,  GlobalKey<FormBuilderState> formKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitSettingsState() when $default != null:
return $default(_that.habitDefinition,_that.dirty,_that.formKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HabitDefinition habitDefinition,  bool dirty,  GlobalKey<FormBuilderState> formKey)  $default,) {final _that = this;
switch (_that) {
case _HabitSettingsState():
return $default(_that.habitDefinition,_that.dirty,_that.formKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HabitDefinition habitDefinition,  bool dirty,  GlobalKey<FormBuilderState> formKey)?  $default,) {final _that = this;
switch (_that) {
case _HabitSettingsState() when $default != null:
return $default(_that.habitDefinition,_that.dirty,_that.formKey);case _:
  return null;

}
}

}

/// @nodoc


class _HabitSettingsState implements HabitSettingsState {
  const _HabitSettingsState({required this.habitDefinition, required this.dirty, required this.formKey});
  

@override final  HabitDefinition habitDefinition;
@override final  bool dirty;
@override final  GlobalKey<FormBuilderState> formKey;

/// Create a copy of HabitSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitSettingsStateCopyWith<_HabitSettingsState> get copyWith => __$HabitSettingsStateCopyWithImpl<_HabitSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitSettingsState&&const DeepCollectionEquality().equals(other.habitDefinition, habitDefinition)&&(identical(other.dirty, dirty) || other.dirty == dirty)&&(identical(other.formKey, formKey) || other.formKey == formKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(habitDefinition),dirty,formKey);
}

@override
String toString() {
    return 'HabitSettingsState(habitDefinition: $habitDefinition, dirty: $dirty, formKey: $formKey)';
}


}

/// @nodoc
abstract mixin class _$HabitSettingsStateCopyWith<$Res> implements $HabitSettingsStateCopyWith<$Res> {
  factory _$HabitSettingsStateCopyWith(_HabitSettingsState value, $Res Function(_HabitSettingsState) _then) = __$HabitSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 HabitDefinition habitDefinition, bool dirty, GlobalKey<FormBuilderState> formKey
});




}
/// @nodoc
class __$HabitSettingsStateCopyWithImpl<$Res>
    implements _$HabitSettingsStateCopyWith<$Res> {
  __$HabitSettingsStateCopyWithImpl(this._self, this._then);

  final _HabitSettingsState _self;
  final $Res Function(_HabitSettingsState) _then;

/// Create a copy of HabitSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? habitDefinition = freezed,Object? dirty = null,Object? formKey = null,}) {
  return _then(_HabitSettingsState(
habitDefinition: freezed == habitDefinition ? _self.habitDefinition : habitDefinition // ignore: cast_nullable_to_non_nullable
as HabitDefinition,dirty: null == dirty ? _self.dirty : dirty // ignore: cast_nullable_to_non_nullable
as bool,formKey: null == formKey ? _self.formKey : formKey // ignore: cast_nullable_to_non_nullable
as GlobalKey<FormBuilderState>,
  ));
}


}

// dart format on
