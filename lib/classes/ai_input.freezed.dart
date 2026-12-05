// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_input.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiInputTaskObject {

 String get title; String get status; String get priority; String get estimatedDuration; String get timeSpent; DateTime get creationDate; List<AiActionItem> get actionItems; List<AiInputLogEntryObject> get logEntries; DateTime? get dueDate; String? get languageCode;
/// Create a copy of AiInputTaskObject
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiInputTaskObjectCopyWith<AiInputTaskObject> get copyWith => _$AiInputTaskObjectCopyWithImpl<AiInputTaskObject>(this as AiInputTaskObject, _$identity);

  /// Serializes this AiInputTaskObject to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiInputTaskObject;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiInputTaskObject&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.estimatedDuration, _this.estimatedDuration) || other.estimatedDuration == _this.estimatedDuration)&&(identical(other.timeSpent, _this.timeSpent) || other.timeSpent == _this.timeSpent)&&(identical(other.creationDate, _this.creationDate) || other.creationDate == _this.creationDate)&&const DeepCollectionEquality().equals(other.actionItems, _this.actionItems)&&const DeepCollectionEquality().equals(other.logEntries, _this.logEntries)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiInputTaskObject;
  return Object.hash(runtimeType,_this.title,_this.status,_this.priority,_this.estimatedDuration,_this.timeSpent,_this.creationDate,const DeepCollectionEquality().hash(_this.actionItems),const DeepCollectionEquality().hash(_this.logEntries),_this.dueDate,_this.languageCode);
}

@override
String toString() {
  final _this = this as AiInputTaskObject;
  return 'AiInputTaskObject(title: ${_this.title}, status: ${_this.status}, priority: ${_this.priority}, estimatedDuration: ${_this.estimatedDuration}, timeSpent: ${_this.timeSpent}, creationDate: ${_this.creationDate}, actionItems: ${_this.actionItems}, logEntries: ${_this.logEntries}, dueDate: ${_this.dueDate}, languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $AiInputTaskObjectCopyWith<$Res>  {
  factory $AiInputTaskObjectCopyWith(AiInputTaskObject value, $Res Function(AiInputTaskObject) _then) = _$AiInputTaskObjectCopyWithImpl;
@useResult
$Res call({
 String title, String status, String priority, String estimatedDuration, String timeSpent, DateTime creationDate, List<AiActionItem> actionItems, List<AiInputLogEntryObject> logEntries, DateTime? dueDate, String? languageCode
});




}
/// @nodoc
class _$AiInputTaskObjectCopyWithImpl<$Res>
    implements $AiInputTaskObjectCopyWith<$Res> {
  _$AiInputTaskObjectCopyWithImpl(this._self, this._then);

  final AiInputTaskObject _self;
  final $Res Function(AiInputTaskObject) _then;

/// Create a copy of AiInputTaskObject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? status = null,Object? priority = null,Object? estimatedDuration = null,Object? timeSpent = null,Object? creationDate = null,Object? actionItems = null,Object? logEntries = null,Object? dueDate = freezed,Object? languageCode = freezed,}) {
  return _then(AiInputTaskObject(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as String,estimatedDuration: null == estimatedDuration ? _self.estimatedDuration : estimatedDuration // ignore: cast_nullable_to_non_nullable
as String,timeSpent: null == timeSpent ? _self.timeSpent : timeSpent // ignore: cast_nullable_to_non_nullable
as String,creationDate: null == creationDate ? _self.creationDate : creationDate // ignore: cast_nullable_to_non_nullable
as DateTime,actionItems: null == actionItems ? _self.actionItems : actionItems // ignore: cast_nullable_to_non_nullable
as List<AiActionItem>,logEntries: null == logEntries ? _self.logEntries : logEntries // ignore: cast_nullable_to_non_nullable
as List<AiInputLogEntryObject>,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiInputTaskObject].
extension AiInputTaskObjectPatterns on AiInputTaskObject {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiInputTaskObject value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiInputTaskObject() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiInputTaskObject value)  $default,){
final _that = this;
switch (_that) {
case _AiInputTaskObject():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiInputTaskObject value)?  $default,){
final _that = this;
switch (_that) {
case _AiInputTaskObject() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String status,  String priority,  String estimatedDuration,  String timeSpent,  DateTime creationDate,  List<AiActionItem> actionItems,  List<AiInputLogEntryObject> logEntries,  DateTime? dueDate,  String? languageCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiInputTaskObject() when $default != null:
return $default(_that.title,_that.status,_that.priority,_that.estimatedDuration,_that.timeSpent,_that.creationDate,_that.actionItems,_that.logEntries,_that.dueDate,_that.languageCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String status,  String priority,  String estimatedDuration,  String timeSpent,  DateTime creationDate,  List<AiActionItem> actionItems,  List<AiInputLogEntryObject> logEntries,  DateTime? dueDate,  String? languageCode)  $default,) {final _that = this;
switch (_that) {
case _AiInputTaskObject():
return $default(_that.title,_that.status,_that.priority,_that.estimatedDuration,_that.timeSpent,_that.creationDate,_that.actionItems,_that.logEntries,_that.dueDate,_that.languageCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String status,  String priority,  String estimatedDuration,  String timeSpent,  DateTime creationDate,  List<AiActionItem> actionItems,  List<AiInputLogEntryObject> logEntries,  DateTime? dueDate,  String? languageCode)?  $default,) {final _that = this;
switch (_that) {
case _AiInputTaskObject() when $default != null:
return $default(_that.title,_that.status,_that.priority,_that.estimatedDuration,_that.timeSpent,_that.creationDate,_that.actionItems,_that.logEntries,_that.dueDate,_that.languageCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _AiInputTaskObject implements AiInputTaskObject {
  const _AiInputTaskObject({required this.title, required this.status, required this.priority, required this.estimatedDuration, required this.timeSpent, required this.creationDate, required  List<AiActionItem> actionItems, required  List<AiInputLogEntryObject> logEntries, this.dueDate, this.languageCode}): _actionItems = actionItems,_logEntries = logEntries;
  

@override final  String title;
@override final  String status;
@override final  String priority;
@override final  String estimatedDuration;
@override final  String timeSpent;
@override final  DateTime creationDate;
 final  List<AiActionItem> _actionItems;
@override List<AiActionItem> get actionItems {
  if (_actionItems is EqualUnmodifiableListView) return _actionItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_actionItems);
}

 final  List<AiInputLogEntryObject> _logEntries;
@override List<AiInputLogEntryObject> get logEntries {
  if (_logEntries is EqualUnmodifiableListView) return _logEntries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_logEntries);
}

@override final  DateTime? dueDate;
@override final  String? languageCode;

/// Create a copy of AiInputTaskObject
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiInputTaskObjectCopyWith<_AiInputTaskObject> get copyWith => __$AiInputTaskObjectCopyWithImpl<_AiInputTaskObject>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiInputTaskObjectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiInputTaskObject&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.estimatedDuration, estimatedDuration) || other.estimatedDuration == estimatedDuration)&&(identical(other.timeSpent, timeSpent) || other.timeSpent == timeSpent)&&(identical(other.creationDate, creationDate) || other.creationDate == creationDate)&&const DeepCollectionEquality().equals(other.actionItems, _actionItems)&&const DeepCollectionEquality().equals(other.logEntries, _logEntries)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,status,priority,estimatedDuration,timeSpent,creationDate,const DeepCollectionEquality().hash(_actionItems),const DeepCollectionEquality().hash(_logEntries),dueDate,languageCode);
}

@override
String toString() {
    return 'AiInputTaskObject(title: $title, status: $status, priority: $priority, estimatedDuration: $estimatedDuration, timeSpent: $timeSpent, creationDate: $creationDate, actionItems: $actionItems, logEntries: $logEntries, dueDate: $dueDate, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$AiInputTaskObjectCopyWith<$Res> implements $AiInputTaskObjectCopyWith<$Res> {
  factory _$AiInputTaskObjectCopyWith(_AiInputTaskObject value, $Res Function(_AiInputTaskObject) _then) = __$AiInputTaskObjectCopyWithImpl;
@override @useResult
$Res call({
 String title, String status, String priority, String estimatedDuration, String timeSpent, DateTime creationDate, List<AiActionItem> actionItems, List<AiInputLogEntryObject> logEntries, DateTime? dueDate, String? languageCode
});




}
/// @nodoc
class __$AiInputTaskObjectCopyWithImpl<$Res>
    implements _$AiInputTaskObjectCopyWith<$Res> {
  __$AiInputTaskObjectCopyWithImpl(this._self, this._then);

  final _AiInputTaskObject _self;
  final $Res Function(_AiInputTaskObject) _then;

/// Create a copy of AiInputTaskObject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? status = null,Object? priority = null,Object? estimatedDuration = null,Object? timeSpent = null,Object? creationDate = null,Object? actionItems = null,Object? logEntries = null,Object? dueDate = freezed,Object? languageCode = freezed,}) {
  return _then(_AiInputTaskObject(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as String,estimatedDuration: null == estimatedDuration ? _self.estimatedDuration : estimatedDuration // ignore: cast_nullable_to_non_nullable
as String,timeSpent: null == timeSpent ? _self.timeSpent : timeSpent // ignore: cast_nullable_to_non_nullable
as String,creationDate: null == creationDate ? _self.creationDate : creationDate // ignore: cast_nullable_to_non_nullable
as DateTime,actionItems: null == actionItems ? _self._actionItems : actionItems // ignore: cast_nullable_to_non_nullable
as List<AiActionItem>,logEntries: null == logEntries ? _self._logEntries : logEntries // ignore: cast_nullable_to_non_nullable
as List<AiInputLogEntryObject>,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AiActionItem {

 String get title; bool get completed; bool get isArchived; String? get id; DateTime? get deadline; DateTime? get completionDate; String? get checkedBy; DateTime? get checkedAt; AiChecklistApproval? get checkedStateApproval; AiChecklistApproval? get titleApproval; AiChecklistApproval? get archivedStateApproval;
/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiActionItemCopyWith<AiActionItem> get copyWith => _$AiActionItemCopyWithImpl<AiActionItem>(this as AiActionItem, _$identity);

  /// Serializes this AiActionItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiActionItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiActionItem&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.isArchived, _this.isArchived) || other.isArchived == _this.isArchived)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.deadline, _this.deadline) || other.deadline == _this.deadline)&&(identical(other.completionDate, _this.completionDate) || other.completionDate == _this.completionDate)&&(identical(other.checkedBy, _this.checkedBy) || other.checkedBy == _this.checkedBy)&&(identical(other.checkedAt, _this.checkedAt) || other.checkedAt == _this.checkedAt)&&(identical(other.checkedStateApproval, _this.checkedStateApproval) || other.checkedStateApproval == _this.checkedStateApproval)&&(identical(other.titleApproval, _this.titleApproval) || other.titleApproval == _this.titleApproval)&&(identical(other.archivedStateApproval, _this.archivedStateApproval) || other.archivedStateApproval == _this.archivedStateApproval));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiActionItem;
  return Object.hash(runtimeType,_this.title,_this.completed,_this.isArchived,_this.id,_this.deadline,_this.completionDate,_this.checkedBy,_this.checkedAt,_this.checkedStateApproval,_this.titleApproval,_this.archivedStateApproval);
}

@override
String toString() {
  final _this = this as AiActionItem;
  return 'AiActionItem(title: ${_this.title}, completed: ${_this.completed}, isArchived: ${_this.isArchived}, id: ${_this.id}, deadline: ${_this.deadline}, completionDate: ${_this.completionDate}, checkedBy: ${_this.checkedBy}, checkedAt: ${_this.checkedAt}, checkedStateApproval: ${_this.checkedStateApproval}, titleApproval: ${_this.titleApproval}, archivedStateApproval: ${_this.archivedStateApproval})';
}


}

/// @nodoc
abstract mixin class $AiActionItemCopyWith<$Res>  {
  factory $AiActionItemCopyWith(AiActionItem value, $Res Function(AiActionItem) _then) = _$AiActionItemCopyWithImpl;
@useResult
$Res call({
 String title, bool completed, bool isArchived, String? id, DateTime? deadline, DateTime? completionDate, String? checkedBy, DateTime? checkedAt, AiChecklistApproval? checkedStateApproval, AiChecklistApproval? titleApproval, AiChecklistApproval? archivedStateApproval
});


$AiChecklistApprovalCopyWith<$Res>? get checkedStateApproval;$AiChecklistApprovalCopyWith<$Res>? get titleApproval;$AiChecklistApprovalCopyWith<$Res>? get archivedStateApproval;

}
/// @nodoc
class _$AiActionItemCopyWithImpl<$Res>
    implements $AiActionItemCopyWith<$Res> {
  _$AiActionItemCopyWithImpl(this._self, this._then);

  final AiActionItem _self;
  final $Res Function(AiActionItem) _then;

/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? completed = null,Object? isArchived = null,Object? id = freezed,Object? deadline = freezed,Object? completionDate = freezed,Object? checkedBy = freezed,Object? checkedAt = freezed,Object? checkedStateApproval = freezed,Object? titleApproval = freezed,Object? archivedStateApproval = freezed,}) {
  return _then(AiActionItem(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,completionDate: freezed == completionDate ? _self.completionDate : completionDate // ignore: cast_nullable_to_non_nullable
as DateTime?,checkedBy: freezed == checkedBy ? _self.checkedBy : checkedBy // ignore: cast_nullable_to_non_nullable
as String?,checkedAt: freezed == checkedAt ? _self.checkedAt : checkedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,checkedStateApproval: freezed == checkedStateApproval ? _self.checkedStateApproval : checkedStateApproval // ignore: cast_nullable_to_non_nullable
as AiChecklistApproval?,titleApproval: freezed == titleApproval ? _self.titleApproval : titleApproval // ignore: cast_nullable_to_non_nullable
as AiChecklistApproval?,archivedStateApproval: freezed == archivedStateApproval ? _self.archivedStateApproval : archivedStateApproval // ignore: cast_nullable_to_non_nullable
as AiChecklistApproval?,
  ));
}
/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiChecklistApprovalCopyWith<$Res>? get checkedStateApproval {
    if (_self.checkedStateApproval == null) {
    return null;
  }

  return $AiChecklistApprovalCopyWith<$Res>(_self.checkedStateApproval!, (value) {
    return _then(_self.copyWith(checkedStateApproval: value));
  });
}/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiChecklistApprovalCopyWith<$Res>? get titleApproval {
    if (_self.titleApproval == null) {
    return null;
  }

  return $AiChecklistApprovalCopyWith<$Res>(_self.titleApproval!, (value) {
    return _then(_self.copyWith(titleApproval: value));
  });
}/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiChecklistApprovalCopyWith<$Res>? get archivedStateApproval {
    if (_self.archivedStateApproval == null) {
    return null;
  }

  return $AiChecklistApprovalCopyWith<$Res>(_self.archivedStateApproval!, (value) {
    return _then(_self.copyWith(archivedStateApproval: value));
  });
}
}


/// Adds pattern-matching-related methods to [AiActionItem].
extension AiActionItemPatterns on AiActionItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiActionItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiActionItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiActionItem value)  $default,){
final _that = this;
switch (_that) {
case _AiActionItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiActionItem value)?  $default,){
final _that = this;
switch (_that) {
case _AiActionItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  bool completed,  bool isArchived,  String? id,  DateTime? deadline,  DateTime? completionDate,  String? checkedBy,  DateTime? checkedAt,  AiChecklistApproval? checkedStateApproval,  AiChecklistApproval? titleApproval,  AiChecklistApproval? archivedStateApproval)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiActionItem() when $default != null:
return $default(_that.title,_that.completed,_that.isArchived,_that.id,_that.deadline,_that.completionDate,_that.checkedBy,_that.checkedAt,_that.checkedStateApproval,_that.titleApproval,_that.archivedStateApproval);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  bool completed,  bool isArchived,  String? id,  DateTime? deadline,  DateTime? completionDate,  String? checkedBy,  DateTime? checkedAt,  AiChecklistApproval? checkedStateApproval,  AiChecklistApproval? titleApproval,  AiChecklistApproval? archivedStateApproval)  $default,) {final _that = this;
switch (_that) {
case _AiActionItem():
return $default(_that.title,_that.completed,_that.isArchived,_that.id,_that.deadline,_that.completionDate,_that.checkedBy,_that.checkedAt,_that.checkedStateApproval,_that.titleApproval,_that.archivedStateApproval);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  bool completed,  bool isArchived,  String? id,  DateTime? deadline,  DateTime? completionDate,  String? checkedBy,  DateTime? checkedAt,  AiChecklistApproval? checkedStateApproval,  AiChecklistApproval? titleApproval,  AiChecklistApproval? archivedStateApproval)?  $default,) {final _that = this;
switch (_that) {
case _AiActionItem() when $default != null:
return $default(_that.title,_that.completed,_that.isArchived,_that.id,_that.deadline,_that.completionDate,_that.checkedBy,_that.checkedAt,_that.checkedStateApproval,_that.titleApproval,_that.archivedStateApproval);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiActionItem implements AiActionItem {
  const _AiActionItem({required this.title, required this.completed, this.isArchived = false, this.id, this.deadline, this.completionDate, this.checkedBy, this.checkedAt, this.checkedStateApproval, this.titleApproval, this.archivedStateApproval});
  factory _AiActionItem.fromJson(Map<String, dynamic> json) => _$AiActionItemFromJson(json);

@override final  String title;
@override final  bool completed;
@override@JsonKey() final  bool isArchived;
@override final  String? id;
@override final  DateTime? deadline;
@override final  DateTime? completionDate;
@override final  String? checkedBy;
@override final  DateTime? checkedAt;
@override final  AiChecklistApproval? checkedStateApproval;
@override final  AiChecklistApproval? titleApproval;
@override final  AiChecklistApproval? archivedStateApproval;

/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiActionItemCopyWith<_AiActionItem> get copyWith => __$AiActionItemCopyWithImpl<_AiActionItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiActionItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiActionItem&&(identical(other.title, title) || other.title == title)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.id, id) || other.id == id)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.completionDate, completionDate) || other.completionDate == completionDate)&&(identical(other.checkedBy, checkedBy) || other.checkedBy == checkedBy)&&(identical(other.checkedAt, checkedAt) || other.checkedAt == checkedAt)&&(identical(other.checkedStateApproval, checkedStateApproval) || other.checkedStateApproval == checkedStateApproval)&&(identical(other.titleApproval, titleApproval) || other.titleApproval == titleApproval)&&(identical(other.archivedStateApproval, archivedStateApproval) || other.archivedStateApproval == archivedStateApproval));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,completed,isArchived,id,deadline,completionDate,checkedBy,checkedAt,checkedStateApproval,titleApproval,archivedStateApproval);
}

@override
String toString() {
    return 'AiActionItem(title: $title, completed: $completed, isArchived: $isArchived, id: $id, deadline: $deadline, completionDate: $completionDate, checkedBy: $checkedBy, checkedAt: $checkedAt, checkedStateApproval: $checkedStateApproval, titleApproval: $titleApproval, archivedStateApproval: $archivedStateApproval)';
}


}

/// @nodoc
abstract mixin class _$AiActionItemCopyWith<$Res> implements $AiActionItemCopyWith<$Res> {
  factory _$AiActionItemCopyWith(_AiActionItem value, $Res Function(_AiActionItem) _then) = __$AiActionItemCopyWithImpl;
@override @useResult
$Res call({
 String title, bool completed, bool isArchived, String? id, DateTime? deadline, DateTime? completionDate, String? checkedBy, DateTime? checkedAt, AiChecklistApproval? checkedStateApproval, AiChecklistApproval? titleApproval, AiChecklistApproval? archivedStateApproval
});


@override $AiChecklistApprovalCopyWith<$Res>? get checkedStateApproval;@override $AiChecklistApprovalCopyWith<$Res>? get titleApproval;@override $AiChecklistApprovalCopyWith<$Res>? get archivedStateApproval;

}
/// @nodoc
class __$AiActionItemCopyWithImpl<$Res>
    implements _$AiActionItemCopyWith<$Res> {
  __$AiActionItemCopyWithImpl(this._self, this._then);

  final _AiActionItem _self;
  final $Res Function(_AiActionItem) _then;

/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? completed = null,Object? isArchived = null,Object? id = freezed,Object? deadline = freezed,Object? completionDate = freezed,Object? checkedBy = freezed,Object? checkedAt = freezed,Object? checkedStateApproval = freezed,Object? titleApproval = freezed,Object? archivedStateApproval = freezed,}) {
  return _then(_AiActionItem(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,completionDate: freezed == completionDate ? _self.completionDate : completionDate // ignore: cast_nullable_to_non_nullable
as DateTime?,checkedBy: freezed == checkedBy ? _self.checkedBy : checkedBy // ignore: cast_nullable_to_non_nullable
as String?,checkedAt: freezed == checkedAt ? _self.checkedAt : checkedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,checkedStateApproval: freezed == checkedStateApproval ? _self.checkedStateApproval : checkedStateApproval // ignore: cast_nullable_to_non_nullable
as AiChecklistApproval?,titleApproval: freezed == titleApproval ? _self.titleApproval : titleApproval // ignore: cast_nullable_to_non_nullable
as AiChecklistApproval?,archivedStateApproval: freezed == archivedStateApproval ? _self.archivedStateApproval : archivedStateApproval // ignore: cast_nullable_to_non_nullable
as AiChecklistApproval?,
  ));
}

/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiChecklistApprovalCopyWith<$Res>? get checkedStateApproval {
    if (_self.checkedStateApproval == null) {
    return null;
  }

  return $AiChecklistApprovalCopyWith<$Res>(_self.checkedStateApproval!, (value) {
    return _then(_self.copyWith(checkedStateApproval: value));
  });
}/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiChecklistApprovalCopyWith<$Res>? get titleApproval {
    if (_self.titleApproval == null) {
    return null;
  }

  return $AiChecklistApprovalCopyWith<$Res>(_self.titleApproval!, (value) {
    return _then(_self.copyWith(titleApproval: value));
  });
}/// Create a copy of AiActionItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiChecklistApprovalCopyWith<$Res>? get archivedStateApproval {
    if (_self.archivedStateApproval == null) {
    return null;
  }

  return $AiChecklistApprovalCopyWith<$Res>(_self.archivedStateApproval!, (value) {
    return _then(_self.copyWith(archivedStateApproval: value));
  });
}
}


/// @nodoc
mixin _$AiChecklistApproval {

 DateTime get approvedAt; ChecklistApprovalMode get approvalMode;@JsonKey(includeIfNull: false) bool? get isChecked;
/// Create a copy of AiChecklistApproval
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiChecklistApprovalCopyWith<AiChecklistApproval> get copyWith => _$AiChecklistApprovalCopyWithImpl<AiChecklistApproval>(this as AiChecklistApproval, _$identity);

  /// Serializes this AiChecklistApproval to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiChecklistApproval;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiChecklistApproval&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt)&&(identical(other.approvalMode, _this.approvalMode) || other.approvalMode == _this.approvalMode)&&(identical(other.isChecked, _this.isChecked) || other.isChecked == _this.isChecked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiChecklistApproval;
  return Object.hash(runtimeType,_this.approvedAt,_this.approvalMode,_this.isChecked);
}

@override
String toString() {
  final _this = this as AiChecklistApproval;
  return 'AiChecklistApproval(approvedAt: ${_this.approvedAt}, approvalMode: ${_this.approvalMode}, isChecked: ${_this.isChecked})';
}


}

/// @nodoc
abstract mixin class $AiChecklistApprovalCopyWith<$Res>  {
  factory $AiChecklistApprovalCopyWith(AiChecklistApproval value, $Res Function(AiChecklistApproval) _then) = _$AiChecklistApprovalCopyWithImpl;
@useResult
$Res call({
 DateTime approvedAt, ChecklistApprovalMode approvalMode,@JsonKey(includeIfNull: false) bool? isChecked
});




}
/// @nodoc
class _$AiChecklistApprovalCopyWithImpl<$Res>
    implements $AiChecklistApprovalCopyWith<$Res> {
  _$AiChecklistApprovalCopyWithImpl(this._self, this._then);

  final AiChecklistApproval _self;
  final $Res Function(AiChecklistApproval) _then;

/// Create a copy of AiChecklistApproval
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? approvedAt = null,Object? approvalMode = null,Object? isChecked = freezed,}) {
  return _then(AiChecklistApproval(
approvedAt: null == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,approvalMode: null == approvalMode ? _self.approvalMode : approvalMode // ignore: cast_nullable_to_non_nullable
as ChecklistApprovalMode,isChecked: freezed == isChecked ? _self.isChecked : isChecked // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiChecklistApproval].
extension AiChecklistApprovalPatterns on AiChecklistApproval {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiChecklistApproval value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiChecklistApproval() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiChecklistApproval value)  $default,){
final _that = this;
switch (_that) {
case _AiChecklistApproval():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiChecklistApproval value)?  $default,){
final _that = this;
switch (_that) {
case _AiChecklistApproval() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime approvedAt,  ChecklistApprovalMode approvalMode, @JsonKey(includeIfNull: false)  bool? isChecked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiChecklistApproval() when $default != null:
return $default(_that.approvedAt,_that.approvalMode,_that.isChecked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime approvedAt,  ChecklistApprovalMode approvalMode, @JsonKey(includeIfNull: false)  bool? isChecked)  $default,) {final _that = this;
switch (_that) {
case _AiChecklistApproval():
return $default(_that.approvedAt,_that.approvalMode,_that.isChecked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime approvedAt,  ChecklistApprovalMode approvalMode, @JsonKey(includeIfNull: false)  bool? isChecked)?  $default,) {final _that = this;
switch (_that) {
case _AiChecklistApproval() when $default != null:
return $default(_that.approvedAt,_that.approvalMode,_that.isChecked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiChecklistApproval implements AiChecklistApproval {
  const _AiChecklistApproval({required this.approvedAt, required this.approvalMode, @JsonKey(includeIfNull: false) this.isChecked});
  factory _AiChecklistApproval.fromJson(Map<String, dynamic> json) => _$AiChecklistApprovalFromJson(json);

@override final  DateTime approvedAt;
@override final  ChecklistApprovalMode approvalMode;
@override@JsonKey(includeIfNull: false) final  bool? isChecked;

/// Create a copy of AiChecklistApproval
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiChecklistApprovalCopyWith<_AiChecklistApproval> get copyWith => __$AiChecklistApprovalCopyWithImpl<_AiChecklistApproval>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiChecklistApprovalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiChecklistApproval&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.approvalMode, approvalMode) || other.approvalMode == approvalMode)&&(identical(other.isChecked, isChecked) || other.isChecked == isChecked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,approvedAt,approvalMode,isChecked);
}

@override
String toString() {
    return 'AiChecklistApproval(approvedAt: $approvedAt, approvalMode: $approvalMode, isChecked: $isChecked)';
}


}

/// @nodoc
abstract mixin class _$AiChecklistApprovalCopyWith<$Res> implements $AiChecklistApprovalCopyWith<$Res> {
  factory _$AiChecklistApprovalCopyWith(_AiChecklistApproval value, $Res Function(_AiChecklistApproval) _then) = __$AiChecklistApprovalCopyWithImpl;
@override @useResult
$Res call({
 DateTime approvedAt, ChecklistApprovalMode approvalMode,@JsonKey(includeIfNull: false) bool? isChecked
});




}
/// @nodoc
class __$AiChecklistApprovalCopyWithImpl<$Res>
    implements _$AiChecklistApprovalCopyWith<$Res> {
  __$AiChecklistApprovalCopyWithImpl(this._self, this._then);

  final _AiChecklistApproval _self;
  final $Res Function(_AiChecklistApproval) _then;

/// Create a copy of AiChecklistApproval
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? approvedAt = null,Object? approvalMode = null,Object? isChecked = freezed,}) {
  return _then(_AiChecklistApproval(
approvedAt: null == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,approvalMode: null == approvalMode ? _self.approvalMode : approvalMode // ignore: cast_nullable_to_non_nullable
as ChecklistApprovalMode,isChecked: freezed == isChecked ? _self.isChecked : isChecked // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

/// @nodoc
mixin _$AiInputLogEntryObject {

 DateTime get creationTimestamp; String get loggedDuration; String get text; String? get audioTranscript; String? get transcriptLanguage; String? get entryType;@JsonKey(includeIfNull: false) List<AiInputAiResponseObject>? get aiResponses;
/// Create a copy of AiInputLogEntryObject
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiInputLogEntryObjectCopyWith<AiInputLogEntryObject> get copyWith => _$AiInputLogEntryObjectCopyWithImpl<AiInputLogEntryObject>(this as AiInputLogEntryObject, _$identity);

  /// Serializes this AiInputLogEntryObject to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiInputLogEntryObject;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiInputLogEntryObject&&(identical(other.creationTimestamp, _this.creationTimestamp) || other.creationTimestamp == _this.creationTimestamp)&&(identical(other.loggedDuration, _this.loggedDuration) || other.loggedDuration == _this.loggedDuration)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.audioTranscript, _this.audioTranscript) || other.audioTranscript == _this.audioTranscript)&&(identical(other.transcriptLanguage, _this.transcriptLanguage) || other.transcriptLanguage == _this.transcriptLanguage)&&(identical(other.entryType, _this.entryType) || other.entryType == _this.entryType)&&const DeepCollectionEquality().equals(other.aiResponses, _this.aiResponses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiInputLogEntryObject;
  return Object.hash(runtimeType,_this.creationTimestamp,_this.loggedDuration,_this.text,_this.audioTranscript,_this.transcriptLanguage,_this.entryType,const DeepCollectionEquality().hash(_this.aiResponses));
}

@override
String toString() {
  final _this = this as AiInputLogEntryObject;
  return 'AiInputLogEntryObject(creationTimestamp: ${_this.creationTimestamp}, loggedDuration: ${_this.loggedDuration}, text: ${_this.text}, audioTranscript: ${_this.audioTranscript}, transcriptLanguage: ${_this.transcriptLanguage}, entryType: ${_this.entryType}, aiResponses: ${_this.aiResponses})';
}


}

/// @nodoc
abstract mixin class $AiInputLogEntryObjectCopyWith<$Res>  {
  factory $AiInputLogEntryObjectCopyWith(AiInputLogEntryObject value, $Res Function(AiInputLogEntryObject) _then) = _$AiInputLogEntryObjectCopyWithImpl;
@useResult
$Res call({
 DateTime creationTimestamp, String loggedDuration, String text, String? audioTranscript, String? transcriptLanguage, String? entryType,@JsonKey(includeIfNull: false) List<AiInputAiResponseObject>? aiResponses
});




}
/// @nodoc
class _$AiInputLogEntryObjectCopyWithImpl<$Res>
    implements $AiInputLogEntryObjectCopyWith<$Res> {
  _$AiInputLogEntryObjectCopyWithImpl(this._self, this._then);

  final AiInputLogEntryObject _self;
  final $Res Function(AiInputLogEntryObject) _then;

/// Create a copy of AiInputLogEntryObject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? creationTimestamp = null,Object? loggedDuration = null,Object? text = null,Object? audioTranscript = freezed,Object? transcriptLanguage = freezed,Object? entryType = freezed,Object? aiResponses = freezed,}) {
  return _then(AiInputLogEntryObject(
creationTimestamp: null == creationTimestamp ? _self.creationTimestamp : creationTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,loggedDuration: null == loggedDuration ? _self.loggedDuration : loggedDuration // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,audioTranscript: freezed == audioTranscript ? _self.audioTranscript : audioTranscript // ignore: cast_nullable_to_non_nullable
as String?,transcriptLanguage: freezed == transcriptLanguage ? _self.transcriptLanguage : transcriptLanguage // ignore: cast_nullable_to_non_nullable
as String?,entryType: freezed == entryType ? _self.entryType : entryType // ignore: cast_nullable_to_non_nullable
as String?,aiResponses: freezed == aiResponses ? _self.aiResponses : aiResponses // ignore: cast_nullable_to_non_nullable
as List<AiInputAiResponseObject>?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiInputLogEntryObject].
extension AiInputLogEntryObjectPatterns on AiInputLogEntryObject {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiInputLogEntryObject value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiInputLogEntryObject() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiInputLogEntryObject value)  $default,){
final _that = this;
switch (_that) {
case _AiInputLogEntryObject():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiInputLogEntryObject value)?  $default,){
final _that = this;
switch (_that) {
case _AiInputLogEntryObject() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime creationTimestamp,  String loggedDuration,  String text,  String? audioTranscript,  String? transcriptLanguage,  String? entryType, @JsonKey(includeIfNull: false)  List<AiInputAiResponseObject>? aiResponses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiInputLogEntryObject() when $default != null:
return $default(_that.creationTimestamp,_that.loggedDuration,_that.text,_that.audioTranscript,_that.transcriptLanguage,_that.entryType,_that.aiResponses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime creationTimestamp,  String loggedDuration,  String text,  String? audioTranscript,  String? transcriptLanguage,  String? entryType, @JsonKey(includeIfNull: false)  List<AiInputAiResponseObject>? aiResponses)  $default,) {final _that = this;
switch (_that) {
case _AiInputLogEntryObject():
return $default(_that.creationTimestamp,_that.loggedDuration,_that.text,_that.audioTranscript,_that.transcriptLanguage,_that.entryType,_that.aiResponses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime creationTimestamp,  String loggedDuration,  String text,  String? audioTranscript,  String? transcriptLanguage,  String? entryType, @JsonKey(includeIfNull: false)  List<AiInputAiResponseObject>? aiResponses)?  $default,) {final _that = this;
switch (_that) {
case _AiInputLogEntryObject() when $default != null:
return $default(_that.creationTimestamp,_that.loggedDuration,_that.text,_that.audioTranscript,_that.transcriptLanguage,_that.entryType,_that.aiResponses);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _AiInputLogEntryObject implements AiInputLogEntryObject {
  const _AiInputLogEntryObject({required this.creationTimestamp, required this.loggedDuration, required this.text, this.audioTranscript, this.transcriptLanguage, this.entryType, @JsonKey(includeIfNull: false)  List<AiInputAiResponseObject>? aiResponses}): _aiResponses = aiResponses;
  

@override final  DateTime creationTimestamp;
@override final  String loggedDuration;
@override final  String text;
@override final  String? audioTranscript;
@override final  String? transcriptLanguage;
@override final  String? entryType;
 final  List<AiInputAiResponseObject>? _aiResponses;
@override@JsonKey(includeIfNull: false) List<AiInputAiResponseObject>? get aiResponses {
  final value = _aiResponses;
  if (value == null) return null;
  if (_aiResponses is EqualUnmodifiableListView) return _aiResponses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of AiInputLogEntryObject
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiInputLogEntryObjectCopyWith<_AiInputLogEntryObject> get copyWith => __$AiInputLogEntryObjectCopyWithImpl<_AiInputLogEntryObject>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiInputLogEntryObjectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiInputLogEntryObject&&(identical(other.creationTimestamp, creationTimestamp) || other.creationTimestamp == creationTimestamp)&&(identical(other.loggedDuration, loggedDuration) || other.loggedDuration == loggedDuration)&&(identical(other.text, text) || other.text == text)&&(identical(other.audioTranscript, audioTranscript) || other.audioTranscript == audioTranscript)&&(identical(other.transcriptLanguage, transcriptLanguage) || other.transcriptLanguage == transcriptLanguage)&&(identical(other.entryType, entryType) || other.entryType == entryType)&&const DeepCollectionEquality().equals(other.aiResponses, _aiResponses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,creationTimestamp,loggedDuration,text,audioTranscript,transcriptLanguage,entryType,const DeepCollectionEquality().hash(_aiResponses));
}

@override
String toString() {
    return 'AiInputLogEntryObject(creationTimestamp: $creationTimestamp, loggedDuration: $loggedDuration, text: $text, audioTranscript: $audioTranscript, transcriptLanguage: $transcriptLanguage, entryType: $entryType, aiResponses: $aiResponses)';
}


}

/// @nodoc
abstract mixin class _$AiInputLogEntryObjectCopyWith<$Res> implements $AiInputLogEntryObjectCopyWith<$Res> {
  factory _$AiInputLogEntryObjectCopyWith(_AiInputLogEntryObject value, $Res Function(_AiInputLogEntryObject) _then) = __$AiInputLogEntryObjectCopyWithImpl;
@override @useResult
$Res call({
 DateTime creationTimestamp, String loggedDuration, String text, String? audioTranscript, String? transcriptLanguage, String? entryType,@JsonKey(includeIfNull: false) List<AiInputAiResponseObject>? aiResponses
});




}
/// @nodoc
class __$AiInputLogEntryObjectCopyWithImpl<$Res>
    implements _$AiInputLogEntryObjectCopyWith<$Res> {
  __$AiInputLogEntryObjectCopyWithImpl(this._self, this._then);

  final _AiInputLogEntryObject _self;
  final $Res Function(_AiInputLogEntryObject) _then;

/// Create a copy of AiInputLogEntryObject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? creationTimestamp = null,Object? loggedDuration = null,Object? text = null,Object? audioTranscript = freezed,Object? transcriptLanguage = freezed,Object? entryType = freezed,Object? aiResponses = freezed,}) {
  return _then(_AiInputLogEntryObject(
creationTimestamp: null == creationTimestamp ? _self.creationTimestamp : creationTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,loggedDuration: null == loggedDuration ? _self.loggedDuration : loggedDuration // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,audioTranscript: freezed == audioTranscript ? _self.audioTranscript : audioTranscript // ignore: cast_nullable_to_non_nullable
as String?,transcriptLanguage: freezed == transcriptLanguage ? _self.transcriptLanguage : transcriptLanguage // ignore: cast_nullable_to_non_nullable
as String?,entryType: freezed == entryType ? _self.entryType : entryType // ignore: cast_nullable_to_non_nullable
as String?,aiResponses: freezed == aiResponses ? _self._aiResponses : aiResponses // ignore: cast_nullable_to_non_nullable
as List<AiInputAiResponseObject>?,
  ));
}


}


/// @nodoc
mixin _$AiInputAiResponseObject {

 String get model; DateTime get generatedAt; String get text;
/// Create a copy of AiInputAiResponseObject
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiInputAiResponseObjectCopyWith<AiInputAiResponseObject> get copyWith => _$AiInputAiResponseObjectCopyWithImpl<AiInputAiResponseObject>(this as AiInputAiResponseObject, _$identity);

  /// Serializes this AiInputAiResponseObject to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiInputAiResponseObject;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiInputAiResponseObject&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.generatedAt, _this.generatedAt) || other.generatedAt == _this.generatedAt)&&(identical(other.text, _this.text) || other.text == _this.text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiInputAiResponseObject;
  return Object.hash(runtimeType,_this.model,_this.generatedAt,_this.text);
}

@override
String toString() {
  final _this = this as AiInputAiResponseObject;
  return 'AiInputAiResponseObject(model: ${_this.model}, generatedAt: ${_this.generatedAt}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $AiInputAiResponseObjectCopyWith<$Res>  {
  factory $AiInputAiResponseObjectCopyWith(AiInputAiResponseObject value, $Res Function(AiInputAiResponseObject) _then) = _$AiInputAiResponseObjectCopyWithImpl;
@useResult
$Res call({
 String model, DateTime generatedAt, String text
});




}
/// @nodoc
class _$AiInputAiResponseObjectCopyWithImpl<$Res>
    implements $AiInputAiResponseObjectCopyWith<$Res> {
  _$AiInputAiResponseObjectCopyWithImpl(this._self, this._then);

  final AiInputAiResponseObject _self;
  final $Res Function(AiInputAiResponseObject) _then;

/// Create a copy of AiInputAiResponseObject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? model = null,Object? generatedAt = null,Object? text = null,}) {
  return _then(AiInputAiResponseObject(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AiInputAiResponseObject].
extension AiInputAiResponseObjectPatterns on AiInputAiResponseObject {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiInputAiResponseObject value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiInputAiResponseObject() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiInputAiResponseObject value)  $default,){
final _that = this;
switch (_that) {
case _AiInputAiResponseObject():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiInputAiResponseObject value)?  $default,){
final _that = this;
switch (_that) {
case _AiInputAiResponseObject() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String model,  DateTime generatedAt,  String text)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiInputAiResponseObject() when $default != null:
return $default(_that.model,_that.generatedAt,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String model,  DateTime generatedAt,  String text)  $default,) {final _that = this;
switch (_that) {
case _AiInputAiResponseObject():
return $default(_that.model,_that.generatedAt,_that.text);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String model,  DateTime generatedAt,  String text)?  $default,) {final _that = this;
switch (_that) {
case _AiInputAiResponseObject() when $default != null:
return $default(_that.model,_that.generatedAt,_that.text);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiInputAiResponseObject implements AiInputAiResponseObject {
  const _AiInputAiResponseObject({required this.model, required this.generatedAt, required this.text});
  factory _AiInputAiResponseObject.fromJson(Map<String, dynamic> json) => _$AiInputAiResponseObjectFromJson(json);

@override final  String model;
@override final  DateTime generatedAt;
@override final  String text;

/// Create a copy of AiInputAiResponseObject
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiInputAiResponseObjectCopyWith<_AiInputAiResponseObject> get copyWith => __$AiInputAiResponseObjectCopyWithImpl<_AiInputAiResponseObject>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiInputAiResponseObjectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiInputAiResponseObject&&(identical(other.model, model) || other.model == model)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,model,generatedAt,text);
}

@override
String toString() {
    return 'AiInputAiResponseObject(model: $model, generatedAt: $generatedAt, text: $text)';
}


}

/// @nodoc
abstract mixin class _$AiInputAiResponseObjectCopyWith<$Res> implements $AiInputAiResponseObjectCopyWith<$Res> {
  factory _$AiInputAiResponseObjectCopyWith(_AiInputAiResponseObject value, $Res Function(_AiInputAiResponseObject) _then) = __$AiInputAiResponseObjectCopyWithImpl;
@override @useResult
$Res call({
 String model, DateTime generatedAt, String text
});




}
/// @nodoc
class __$AiInputAiResponseObjectCopyWithImpl<$Res>
    implements _$AiInputAiResponseObjectCopyWith<$Res> {
  __$AiInputAiResponseObjectCopyWithImpl(this._self, this._then);

  final _AiInputAiResponseObject _self;
  final $Res Function(_AiInputAiResponseObject) _then;

/// Create a copy of AiInputAiResponseObject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? model = null,Object? generatedAt = null,Object? text = null,}) {
  return _then(_AiInputAiResponseObject(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AiLinkedTaskContext {

 String get id; String get title; String get status; DateTime get statusSince; String get priority; String get estimate; String get timeSpent; DateTime get createdAt; List<Map<String, String>> get labels; String? get languageCode; String? get latestSummary;
/// Create a copy of AiLinkedTaskContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiLinkedTaskContextCopyWith<AiLinkedTaskContext> get copyWith => _$AiLinkedTaskContextCopyWithImpl<AiLinkedTaskContext>(this as AiLinkedTaskContext, _$identity);

  /// Serializes this AiLinkedTaskContext to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiLinkedTaskContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiLinkedTaskContext&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusSince, _this.statusSince) || other.statusSince == _this.statusSince)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.estimate, _this.estimate) || other.estimate == _this.estimate)&&(identical(other.timeSpent, _this.timeSpent) || other.timeSpent == _this.timeSpent)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.labels, _this.labels)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.latestSummary, _this.latestSummary) || other.latestSummary == _this.latestSummary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiLinkedTaskContext;
  return Object.hash(runtimeType,_this.id,_this.title,_this.status,_this.statusSince,_this.priority,_this.estimate,_this.timeSpent,_this.createdAt,const DeepCollectionEquality().hash(_this.labels),_this.languageCode,_this.latestSummary);
}

@override
String toString() {
  final _this = this as AiLinkedTaskContext;
  return 'AiLinkedTaskContext(id: ${_this.id}, title: ${_this.title}, status: ${_this.status}, statusSince: ${_this.statusSince}, priority: ${_this.priority}, estimate: ${_this.estimate}, timeSpent: ${_this.timeSpent}, createdAt: ${_this.createdAt}, labels: ${_this.labels}, languageCode: ${_this.languageCode}, latestSummary: ${_this.latestSummary})';
}


}

/// @nodoc
abstract mixin class $AiLinkedTaskContextCopyWith<$Res>  {
  factory $AiLinkedTaskContextCopyWith(AiLinkedTaskContext value, $Res Function(AiLinkedTaskContext) _then) = _$AiLinkedTaskContextCopyWithImpl;
@useResult
$Res call({
 String id, String title, String status, DateTime statusSince, String priority, String estimate, String timeSpent, DateTime createdAt, List<Map<String, String>> labels, String? languageCode, String? latestSummary
});




}
/// @nodoc
class _$AiLinkedTaskContextCopyWithImpl<$Res>
    implements $AiLinkedTaskContextCopyWith<$Res> {
  _$AiLinkedTaskContextCopyWithImpl(this._self, this._then);

  final AiLinkedTaskContext _self;
  final $Res Function(AiLinkedTaskContext) _then;

/// Create a copy of AiLinkedTaskContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? status = null,Object? statusSince = null,Object? priority = null,Object? estimate = null,Object? timeSpent = null,Object? createdAt = null,Object? labels = null,Object? languageCode = freezed,Object? latestSummary = freezed,}) {
  return _then(AiLinkedTaskContext(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusSince: null == statusSince ? _self.statusSince : statusSince // ignore: cast_nullable_to_non_nullable
as DateTime,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as String,estimate: null == estimate ? _self.estimate : estimate // ignore: cast_nullable_to_non_nullable
as String,timeSpent: null == timeSpent ? _self.timeSpent : timeSpent // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<Map<String, String>>,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,latestSummary: freezed == latestSummary ? _self.latestSummary : latestSummary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiLinkedTaskContext].
extension AiLinkedTaskContextPatterns on AiLinkedTaskContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiLinkedTaskContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiLinkedTaskContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiLinkedTaskContext value)  $default,){
final _that = this;
switch (_that) {
case _AiLinkedTaskContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiLinkedTaskContext value)?  $default,){
final _that = this;
switch (_that) {
case _AiLinkedTaskContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String status,  DateTime statusSince,  String priority,  String estimate,  String timeSpent,  DateTime createdAt,  List<Map<String, String>> labels,  String? languageCode,  String? latestSummary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiLinkedTaskContext() when $default != null:
return $default(_that.id,_that.title,_that.status,_that.statusSince,_that.priority,_that.estimate,_that.timeSpent,_that.createdAt,_that.labels,_that.languageCode,_that.latestSummary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String status,  DateTime statusSince,  String priority,  String estimate,  String timeSpent,  DateTime createdAt,  List<Map<String, String>> labels,  String? languageCode,  String? latestSummary)  $default,) {final _that = this;
switch (_that) {
case _AiLinkedTaskContext():
return $default(_that.id,_that.title,_that.status,_that.statusSince,_that.priority,_that.estimate,_that.timeSpent,_that.createdAt,_that.labels,_that.languageCode,_that.latestSummary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String status,  DateTime statusSince,  String priority,  String estimate,  String timeSpent,  DateTime createdAt,  List<Map<String, String>> labels,  String? languageCode,  String? latestSummary)?  $default,) {final _that = this;
switch (_that) {
case _AiLinkedTaskContext() when $default != null:
return $default(_that.id,_that.title,_that.status,_that.statusSince,_that.priority,_that.estimate,_that.timeSpent,_that.createdAt,_that.labels,_that.languageCode,_that.latestSummary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _AiLinkedTaskContext implements AiLinkedTaskContext {
  const _AiLinkedTaskContext({required this.id, required this.title, required this.status, required this.statusSince, required this.priority, required this.estimate, required this.timeSpent, required this.createdAt, required  List<Map<String, String>> labels, this.languageCode, this.latestSummary}): _labels = labels;
  

@override final  String id;
@override final  String title;
@override final  String status;
@override final  DateTime statusSince;
@override final  String priority;
@override final  String estimate;
@override final  String timeSpent;
@override final  DateTime createdAt;
 final  List<Map<String, String>> _labels;
@override List<Map<String, String>> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}

@override final  String? languageCode;
@override final  String? latestSummary;

/// Create a copy of AiLinkedTaskContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiLinkedTaskContextCopyWith<_AiLinkedTaskContext> get copyWith => __$AiLinkedTaskContextCopyWithImpl<_AiLinkedTaskContext>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiLinkedTaskContextToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiLinkedTaskContext&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusSince, statusSince) || other.statusSince == statusSince)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.estimate, estimate) || other.estimate == estimate)&&(identical(other.timeSpent, timeSpent) || other.timeSpent == timeSpent)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.labels, _labels)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.latestSummary, latestSummary) || other.latestSummary == latestSummary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,status,statusSince,priority,estimate,timeSpent,createdAt,const DeepCollectionEquality().hash(_labels),languageCode,latestSummary);
}

@override
String toString() {
    return 'AiLinkedTaskContext(id: $id, title: $title, status: $status, statusSince: $statusSince, priority: $priority, estimate: $estimate, timeSpent: $timeSpent, createdAt: $createdAt, labels: $labels, languageCode: $languageCode, latestSummary: $latestSummary)';
}


}

/// @nodoc
abstract mixin class _$AiLinkedTaskContextCopyWith<$Res> implements $AiLinkedTaskContextCopyWith<$Res> {
  factory _$AiLinkedTaskContextCopyWith(_AiLinkedTaskContext value, $Res Function(_AiLinkedTaskContext) _then) = __$AiLinkedTaskContextCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String status, DateTime statusSince, String priority, String estimate, String timeSpent, DateTime createdAt, List<Map<String, String>> labels, String? languageCode, String? latestSummary
});




}
/// @nodoc
class __$AiLinkedTaskContextCopyWithImpl<$Res>
    implements _$AiLinkedTaskContextCopyWith<$Res> {
  __$AiLinkedTaskContextCopyWithImpl(this._self, this._then);

  final _AiLinkedTaskContext _self;
  final $Res Function(_AiLinkedTaskContext) _then;

/// Create a copy of AiLinkedTaskContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? status = null,Object? statusSince = null,Object? priority = null,Object? estimate = null,Object? timeSpent = null,Object? createdAt = null,Object? labels = null,Object? languageCode = freezed,Object? latestSummary = freezed,}) {
  return _then(_AiLinkedTaskContext(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusSince: null == statusSince ? _self.statusSince : statusSince // ignore: cast_nullable_to_non_nullable
as DateTime,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as String,estimate: null == estimate ? _self.estimate : estimate // ignore: cast_nullable_to_non_nullable
as String,timeSpent: null == timeSpent ? _self.timeSpent : timeSpent // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<Map<String, String>>,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,latestSummary: freezed == latestSummary ? _self.latestSummary : latestSummary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
