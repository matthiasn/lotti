// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_task_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SavedTaskFilter {

 String get id; String get name; TasksFilter get filter; DateTime? get createdAt; DateTime? get updatedAt; bool get pinned;
/// Create a copy of SavedTaskFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedTaskFilterCopyWith<SavedTaskFilter> get copyWith => _$SavedTaskFilterCopyWithImpl<SavedTaskFilter>(this as SavedTaskFilter, _$identity);

  /// Serializes this SavedTaskFilter to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedTaskFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedTaskFilter&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedTaskFilter;
  return Object.hash(runtimeType,_this.id,_this.name,_this.filter,_this.createdAt,_this.updatedAt,_this.pinned);
}

@override
String toString() {
  final _this = this as SavedTaskFilter;
  return 'SavedTaskFilter(id: ${_this.id}, name: ${_this.name}, filter: ${_this.filter}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, pinned: ${_this.pinned})';
}


}

/// @nodoc
abstract mixin class $SavedTaskFilterCopyWith<$Res>  {
  factory $SavedTaskFilterCopyWith(SavedTaskFilter value, $Res Function(SavedTaskFilter) _then) = _$SavedTaskFilterCopyWithImpl;
@useResult
$Res call({
 String id, String name, TasksFilter filter, DateTime? createdAt, DateTime? updatedAt, bool pinned
});


$TasksFilterCopyWith<$Res> get filter;

}
/// @nodoc
class _$SavedTaskFilterCopyWithImpl<$Res>
    implements $SavedTaskFilterCopyWith<$Res> {
  _$SavedTaskFilterCopyWithImpl(this._self, this._then);

  final SavedTaskFilter _self;
  final $Res Function(SavedTaskFilter) _then;

/// Create a copy of SavedTaskFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? filter = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? pinned = null,}) {
  return _then(SavedTaskFilter(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as TasksFilter,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SavedTaskFilter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TasksFilterCopyWith<$Res> get filter {
  
  return $TasksFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedTaskFilter].
extension SavedTaskFilterPatterns on SavedTaskFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedTaskFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedTaskFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedTaskFilter value)  $default,){
final _that = this;
switch (_that) {
case _SavedTaskFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedTaskFilter value)?  $default,){
final _that = this;
switch (_that) {
case _SavedTaskFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  TasksFilter filter,  DateTime? createdAt,  DateTime? updatedAt,  bool pinned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedTaskFilter() when $default != null:
return $default(_that.id,_that.name,_that.filter,_that.createdAt,_that.updatedAt,_that.pinned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  TasksFilter filter,  DateTime? createdAt,  DateTime? updatedAt,  bool pinned)  $default,) {final _that = this;
switch (_that) {
case _SavedTaskFilter():
return $default(_that.id,_that.name,_that.filter,_that.createdAt,_that.updatedAt,_that.pinned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  TasksFilter filter,  DateTime? createdAt,  DateTime? updatedAt,  bool pinned)?  $default,) {final _that = this;
switch (_that) {
case _SavedTaskFilter() when $default != null:
return $default(_that.id,_that.name,_that.filter,_that.createdAt,_that.updatedAt,_that.pinned);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SavedTaskFilter implements SavedTaskFilter {
  const _SavedTaskFilter({required this.id, required this.name, required this.filter, this.createdAt, this.updatedAt, this.pinned = false});
  factory _SavedTaskFilter.fromJson(Map<String, dynamic> json) => _$SavedTaskFilterFromJson(json);

@override final  String id;
@override final  String name;
@override final  TasksFilter filter;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;
@override@JsonKey() final  bool pinned;

/// Create a copy of SavedTaskFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedTaskFilterCopyWith<_SavedTaskFilter> get copyWith => __$SavedTaskFilterCopyWithImpl<_SavedTaskFilter>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedTaskFilterToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedTaskFilter&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.pinned, pinned) || other.pinned == pinned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,filter,createdAt,updatedAt,pinned);
}

@override
String toString() {
    return 'SavedTaskFilter(id: $id, name: $name, filter: $filter, createdAt: $createdAt, updatedAt: $updatedAt, pinned: $pinned)';
}


}

/// @nodoc
abstract mixin class _$SavedTaskFilterCopyWith<$Res> implements $SavedTaskFilterCopyWith<$Res> {
  factory _$SavedTaskFilterCopyWith(_SavedTaskFilter value, $Res Function(_SavedTaskFilter) _then) = __$SavedTaskFilterCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, TasksFilter filter, DateTime? createdAt, DateTime? updatedAt, bool pinned
});


@override $TasksFilterCopyWith<$Res> get filter;

}
/// @nodoc
class __$SavedTaskFilterCopyWithImpl<$Res>
    implements _$SavedTaskFilterCopyWith<$Res> {
  __$SavedTaskFilterCopyWithImpl(this._self, this._then);

  final _SavedTaskFilter _self;
  final $Res Function(_SavedTaskFilter) _then;

/// Create a copy of SavedTaskFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? filter = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? pinned = null,}) {
  return _then(_SavedTaskFilter(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as TasksFilter,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SavedTaskFilter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TasksFilterCopyWith<$Res> get filter {
  
  return $TasksFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}

// dart format on
