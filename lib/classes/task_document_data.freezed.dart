// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_document_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskDocumentData {

/// What the document is called on the task, e.g. "Client one-pager".
 String get title;/// The version the document shows; null until its first version is
/// written.
 TaskDocumentVersionRef? get current;/// What a hand-written version's text is, said after it was written —
/// the version row itself never changes. It counts only while [current]
/// is the version it names.
 TaskDocumentDescription? get description;/// An event's report: every version the user confirmed, in the order they
/// did. The report is closed while it shows one of them.
@JsonKey(includeIfNull: false) List<TaskDocumentClosing>? get closings;
/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDocumentDataCopyWith<TaskDocumentData> get copyWith => _$TaskDocumentDataCopyWithImpl<TaskDocumentData>(this as TaskDocumentData, _$identity);

  /// Serializes this TaskDocumentData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskDocumentData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDocumentData&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.closings, _this.closings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskDocumentData;
  return Object.hash(runtimeType,_this.title,_this.current,_this.description,const DeepCollectionEquality().hash(_this.closings));
}

@override
String toString() {
  final _this = this as TaskDocumentData;
  return 'TaskDocumentData(title: ${_this.title}, current: ${_this.current}, description: ${_this.description}, closings: ${_this.closings})';
}


}

/// @nodoc
abstract mixin class $TaskDocumentDataCopyWith<$Res>  {
  factory $TaskDocumentDataCopyWith(TaskDocumentData value, $Res Function(TaskDocumentData) _then) = _$TaskDocumentDataCopyWithImpl;
@useResult
$Res call({
 String title, TaskDocumentVersionRef? current, TaskDocumentDescription? description,@JsonKey(includeIfNull: false) List<TaskDocumentClosing>? closings
});


$TaskDocumentVersionRefCopyWith<$Res>? get current;$TaskDocumentDescriptionCopyWith<$Res>? get description;

}
/// @nodoc
class _$TaskDocumentDataCopyWithImpl<$Res>
    implements $TaskDocumentDataCopyWith<$Res> {
  _$TaskDocumentDataCopyWithImpl(this._self, this._then);

  final TaskDocumentData _self;
  final $Res Function(TaskDocumentData) _then;

/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? current = freezed,Object? description = freezed,Object? closings = freezed,}) {
  return _then(TaskDocumentData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as TaskDocumentVersionRef?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as TaskDocumentDescription?,closings: freezed == closings ? _self.closings : closings // ignore: cast_nullable_to_non_nullable
as List<TaskDocumentClosing>?,
  ));
}
/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskDocumentVersionRefCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $TaskDocumentVersionRefCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskDocumentDescriptionCopyWith<$Res>? get description {
    if (_self.description == null) {
    return null;
  }

  return $TaskDocumentDescriptionCopyWith<$Res>(_self.description!, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// Adds pattern-matching-related methods to [TaskDocumentData].
extension TaskDocumentDataPatterns on TaskDocumentData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskDocumentData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskDocumentData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskDocumentData value)  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskDocumentData value)?  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  TaskDocumentVersionRef? current,  TaskDocumentDescription? description, @JsonKey(includeIfNull: false)  List<TaskDocumentClosing>? closings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskDocumentData() when $default != null:
return $default(_that.title,_that.current,_that.description,_that.closings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  TaskDocumentVersionRef? current,  TaskDocumentDescription? description, @JsonKey(includeIfNull: false)  List<TaskDocumentClosing>? closings)  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentData():
return $default(_that.title,_that.current,_that.description,_that.closings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  TaskDocumentVersionRef? current,  TaskDocumentDescription? description, @JsonKey(includeIfNull: false)  List<TaskDocumentClosing>? closings)?  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentData() when $default != null:
return $default(_that.title,_that.current,_that.description,_that.closings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskDocumentData implements TaskDocumentData {
  const _TaskDocumentData({required this.title, this.current, this.description, @JsonKey(includeIfNull: false)  List<TaskDocumentClosing>? closings}): _closings = closings;
  factory _TaskDocumentData.fromJson(Map<String, dynamic> json) => _$TaskDocumentDataFromJson(json);

/// What the document is called on the task, e.g. "Client one-pager".
@override final  String title;
/// The version the document shows; null until its first version is
/// written.
@override final  TaskDocumentVersionRef? current;
/// What a hand-written version's text is, said after it was written —
/// the version row itself never changes. It counts only while [current]
/// is the version it names.
@override final  TaskDocumentDescription? description;
/// An event's report: every version the user confirmed, in the order they
/// did. The report is closed while it shows one of them.
 final  List<TaskDocumentClosing>? _closings;
/// An event's report: every version the user confirmed, in the order they
/// did. The report is closed while it shows one of them.
@override@JsonKey(includeIfNull: false) List<TaskDocumentClosing>? get closings {
  final value = _closings;
  if (value == null) return null;
  if (_closings is EqualUnmodifiableListView) return _closings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskDocumentDataCopyWith<_TaskDocumentData> get copyWith => __$TaskDocumentDataCopyWithImpl<_TaskDocumentData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDocumentDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskDocumentData&&(identical(other.title, title) || other.title == title)&&(identical(other.current, current) || other.current == current)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.closings, _closings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,current,description,const DeepCollectionEquality().hash(_closings));
}

@override
String toString() {
    return 'TaskDocumentData(title: $title, current: $current, description: $description, closings: $closings)';
}


}

/// @nodoc
abstract mixin class _$TaskDocumentDataCopyWith<$Res> implements $TaskDocumentDataCopyWith<$Res> {
  factory _$TaskDocumentDataCopyWith(_TaskDocumentData value, $Res Function(_TaskDocumentData) _then) = __$TaskDocumentDataCopyWithImpl;
@override @useResult
$Res call({
 String title, TaskDocumentVersionRef? current, TaskDocumentDescription? description,@JsonKey(includeIfNull: false) List<TaskDocumentClosing>? closings
});


@override $TaskDocumentVersionRefCopyWith<$Res>? get current;@override $TaskDocumentDescriptionCopyWith<$Res>? get description;

}
/// @nodoc
class __$TaskDocumentDataCopyWithImpl<$Res>
    implements _$TaskDocumentDataCopyWith<$Res> {
  __$TaskDocumentDataCopyWithImpl(this._self, this._then);

  final _TaskDocumentData _self;
  final $Res Function(_TaskDocumentData) _then;

/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? current = freezed,Object? description = freezed,Object? closings = freezed,}) {
  return _then(_TaskDocumentData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as TaskDocumentVersionRef?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as TaskDocumentDescription?,closings: freezed == closings ? _self._closings : closings // ignore: cast_nullable_to_non_nullable
as List<TaskDocumentClosing>?,
  ));
}

/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskDocumentVersionRefCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $TaskDocumentVersionRefCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}/// Create a copy of TaskDocumentData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskDocumentDescriptionCopyWith<$Res>? get description {
    if (_self.description == null) {
    return null;
  }

  return $TaskDocumentDescriptionCopyWith<$Res>(_self.description!, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// @nodoc
mixin _$TaskDocumentClosing {

/// The version that was confirmed.
 String get versionId;/// What the report was called then. A version names a title only when it
/// brought it.
 String get title; DateTime get closedAt;
/// Create a copy of TaskDocumentClosing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDocumentClosingCopyWith<TaskDocumentClosing> get copyWith => _$TaskDocumentClosingCopyWithImpl<TaskDocumentClosing>(this as TaskDocumentClosing, _$identity);

  /// Serializes this TaskDocumentClosing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskDocumentClosing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDocumentClosing&&(identical(other.versionId, _this.versionId) || other.versionId == _this.versionId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskDocumentClosing;
  return Object.hash(runtimeType,_this.versionId,_this.title,_this.closedAt);
}

@override
String toString() {
  final _this = this as TaskDocumentClosing;
  return 'TaskDocumentClosing(versionId: ${_this.versionId}, title: ${_this.title}, closedAt: ${_this.closedAt})';
}


}

/// @nodoc
abstract mixin class $TaskDocumentClosingCopyWith<$Res>  {
  factory $TaskDocumentClosingCopyWith(TaskDocumentClosing value, $Res Function(TaskDocumentClosing) _then) = _$TaskDocumentClosingCopyWithImpl;
@useResult
$Res call({
 String versionId, String title, DateTime closedAt
});




}
/// @nodoc
class _$TaskDocumentClosingCopyWithImpl<$Res>
    implements $TaskDocumentClosingCopyWith<$Res> {
  _$TaskDocumentClosingCopyWithImpl(this._self, this._then);

  final TaskDocumentClosing _self;
  final $Res Function(TaskDocumentClosing) _then;

/// Create a copy of TaskDocumentClosing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? versionId = null,Object? title = null,Object? closedAt = null,}) {
  return _then(TaskDocumentClosing(
versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskDocumentClosing].
extension TaskDocumentClosingPatterns on TaskDocumentClosing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskDocumentClosing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskDocumentClosing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskDocumentClosing value)  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentClosing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskDocumentClosing value)?  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentClosing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String versionId,  String title,  DateTime closedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskDocumentClosing() when $default != null:
return $default(_that.versionId,_that.title,_that.closedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String versionId,  String title,  DateTime closedAt)  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentClosing():
return $default(_that.versionId,_that.title,_that.closedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String versionId,  String title,  DateTime closedAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentClosing() when $default != null:
return $default(_that.versionId,_that.title,_that.closedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskDocumentClosing implements TaskDocumentClosing {
  const _TaskDocumentClosing({required this.versionId, required this.title, required this.closedAt});
  factory _TaskDocumentClosing.fromJson(Map<String, dynamic> json) => _$TaskDocumentClosingFromJson(json);

/// The version that was confirmed.
@override final  String versionId;
/// What the report was called then. A version names a title only when it
/// brought it.
@override final  String title;
@override final  DateTime closedAt;

/// Create a copy of TaskDocumentClosing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskDocumentClosingCopyWith<_TaskDocumentClosing> get copyWith => __$TaskDocumentClosingCopyWithImpl<_TaskDocumentClosing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDocumentClosingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskDocumentClosing&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.title, title) || other.title == title)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,versionId,title,closedAt);
}

@override
String toString() {
    return 'TaskDocumentClosing(versionId: $versionId, title: $title, closedAt: $closedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskDocumentClosingCopyWith<$Res> implements $TaskDocumentClosingCopyWith<$Res> {
  factory _$TaskDocumentClosingCopyWith(_TaskDocumentClosing value, $Res Function(_TaskDocumentClosing) _then) = __$TaskDocumentClosingCopyWithImpl;
@override @useResult
$Res call({
 String versionId, String title, DateTime closedAt
});




}
/// @nodoc
class __$TaskDocumentClosingCopyWithImpl<$Res>
    implements _$TaskDocumentClosingCopyWith<$Res> {
  __$TaskDocumentClosingCopyWithImpl(this._self, this._then);

  final _TaskDocumentClosing _self;
  final $Res Function(_TaskDocumentClosing) _then;

/// Create a copy of TaskDocumentClosing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? versionId = null,Object? title = null,Object? closedAt = null,}) {
  return _then(_TaskDocumentClosing(
versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$DocumentPassage {

/// The sentence, as it stands in the text.
 String get text; List<String> get sourceIds; bool get confirmed;
/// Create a copy of DocumentPassage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPassageCopyWith<DocumentPassage> get copyWith => _$DocumentPassageCopyWithImpl<DocumentPassage>(this as DocumentPassage, _$identity);

  /// Serializes this DocumentPassage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DocumentPassage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPassage&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.sourceIds, _this.sourceIds)&&(identical(other.confirmed, _this.confirmed) || other.confirmed == _this.confirmed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DocumentPassage;
  return Object.hash(runtimeType,_this.text,const DeepCollectionEquality().hash(_this.sourceIds),_this.confirmed);
}

@override
String toString() {
  final _this = this as DocumentPassage;
  return 'DocumentPassage(text: ${_this.text}, sourceIds: ${_this.sourceIds}, confirmed: ${_this.confirmed})';
}


}

/// @nodoc
abstract mixin class $DocumentPassageCopyWith<$Res>  {
  factory $DocumentPassageCopyWith(DocumentPassage value, $Res Function(DocumentPassage) _then) = _$DocumentPassageCopyWithImpl;
@useResult
$Res call({
 String text, List<String> sourceIds, bool confirmed
});




}
/// @nodoc
class _$DocumentPassageCopyWithImpl<$Res>
    implements $DocumentPassageCopyWith<$Res> {
  _$DocumentPassageCopyWithImpl(this._self, this._then);

  final DocumentPassage _self;
  final $Res Function(DocumentPassage) _then;

/// Create a copy of DocumentPassage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? sourceIds = null,Object? confirmed = null,}) {
  return _then(DocumentPassage(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,sourceIds: null == sourceIds ? _self.sourceIds : sourceIds // ignore: cast_nullable_to_non_nullable
as List<String>,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentPassage].
extension DocumentPassagePatterns on DocumentPassage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentPassage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentPassage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentPassage value)  $default,){
final _that = this;
switch (_that) {
case _DocumentPassage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentPassage value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentPassage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  List<String> sourceIds,  bool confirmed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentPassage() when $default != null:
return $default(_that.text,_that.sourceIds,_that.confirmed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  List<String> sourceIds,  bool confirmed)  $default,) {final _that = this;
switch (_that) {
case _DocumentPassage():
return $default(_that.text,_that.sourceIds,_that.confirmed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  List<String> sourceIds,  bool confirmed)?  $default,) {final _that = this;
switch (_that) {
case _DocumentPassage() when $default != null:
return $default(_that.text,_that.sourceIds,_that.confirmed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentPassage implements DocumentPassage {
  const _DocumentPassage({required this.text,  List<String> sourceIds = const <String>[], this.confirmed = false}): _sourceIds = sourceIds;
  factory _DocumentPassage.fromJson(Map<String, dynamic> json) => _$DocumentPassageFromJson(json);

/// The sentence, as it stands in the text.
@override final  String text;
 final  List<String> _sourceIds;
@override@JsonKey() List<String> get sourceIds {
  if (_sourceIds is EqualUnmodifiableListView) return _sourceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sourceIds);
}

@override@JsonKey() final  bool confirmed;

/// Create a copy of DocumentPassage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentPassageCopyWith<_DocumentPassage> get copyWith => __$DocumentPassageCopyWithImpl<_DocumentPassage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentPassageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentPassage&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.sourceIds, _sourceIds)&&(identical(other.confirmed, confirmed) || other.confirmed == confirmed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text,const DeepCollectionEquality().hash(_sourceIds),confirmed);
}

@override
String toString() {
    return 'DocumentPassage(text: $text, sourceIds: $sourceIds, confirmed: $confirmed)';
}


}

/// @nodoc
abstract mixin class _$DocumentPassageCopyWith<$Res> implements $DocumentPassageCopyWith<$Res> {
  factory _$DocumentPassageCopyWith(_DocumentPassage value, $Res Function(_DocumentPassage) _then) = __$DocumentPassageCopyWithImpl;
@override @useResult
$Res call({
 String text, List<String> sourceIds, bool confirmed
});




}
/// @nodoc
class __$DocumentPassageCopyWithImpl<$Res>
    implements _$DocumentPassageCopyWith<$Res> {
  __$DocumentPassageCopyWithImpl(this._self, this._then);

  final _DocumentPassage _self;
  final $Res Function(_DocumentPassage) _then;

/// Create a copy of DocumentPassage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? sourceIds = null,Object? confirmed = null,}) {
  return _then(_DocumentPassage(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,sourceIds: null == sourceIds ? _self._sourceIds : sourceIds // ignore: cast_nullable_to_non_nullable
as List<String>,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TaskDocumentDescription {

/// The version described.
 String get versionId;/// The text in a sentence or two, for the task's document row.
 String? get oneLiner;/// What the whole text says, in a sentence or two.
 String? get summary;
/// Create a copy of TaskDocumentDescription
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDocumentDescriptionCopyWith<TaskDocumentDescription> get copyWith => _$TaskDocumentDescriptionCopyWithImpl<TaskDocumentDescription>(this as TaskDocumentDescription, _$identity);

  /// Serializes this TaskDocumentDescription to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskDocumentDescription;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDocumentDescription&&(identical(other.versionId, _this.versionId) || other.versionId == _this.versionId)&&(identical(other.oneLiner, _this.oneLiner) || other.oneLiner == _this.oneLiner)&&(identical(other.summary, _this.summary) || other.summary == _this.summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskDocumentDescription;
  return Object.hash(runtimeType,_this.versionId,_this.oneLiner,_this.summary);
}

@override
String toString() {
  final _this = this as TaskDocumentDescription;
  return 'TaskDocumentDescription(versionId: ${_this.versionId}, oneLiner: ${_this.oneLiner}, summary: ${_this.summary})';
}


}

/// @nodoc
abstract mixin class $TaskDocumentDescriptionCopyWith<$Res>  {
  factory $TaskDocumentDescriptionCopyWith(TaskDocumentDescription value, $Res Function(TaskDocumentDescription) _then) = _$TaskDocumentDescriptionCopyWithImpl;
@useResult
$Res call({
 String versionId, String? oneLiner, String? summary
});




}
/// @nodoc
class _$TaskDocumentDescriptionCopyWithImpl<$Res>
    implements $TaskDocumentDescriptionCopyWith<$Res> {
  _$TaskDocumentDescriptionCopyWithImpl(this._self, this._then);

  final TaskDocumentDescription _self;
  final $Res Function(TaskDocumentDescription) _then;

/// Create a copy of TaskDocumentDescription
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? versionId = null,Object? oneLiner = freezed,Object? summary = freezed,}) {
  return _then(TaskDocumentDescription(
versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,oneLiner: freezed == oneLiner ? _self.oneLiner : oneLiner // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskDocumentDescription].
extension TaskDocumentDescriptionPatterns on TaskDocumentDescription {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskDocumentDescription value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskDocumentDescription() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskDocumentDescription value)  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentDescription():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskDocumentDescription value)?  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentDescription() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String versionId,  String? oneLiner,  String? summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskDocumentDescription() when $default != null:
return $default(_that.versionId,_that.oneLiner,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String versionId,  String? oneLiner,  String? summary)  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentDescription():
return $default(_that.versionId,_that.oneLiner,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String versionId,  String? oneLiner,  String? summary)?  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentDescription() when $default != null:
return $default(_that.versionId,_that.oneLiner,_that.summary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskDocumentDescription implements TaskDocumentDescription {
  const _TaskDocumentDescription({required this.versionId, this.oneLiner, this.summary});
  factory _TaskDocumentDescription.fromJson(Map<String, dynamic> json) => _$TaskDocumentDescriptionFromJson(json);

/// The version described.
@override final  String versionId;
/// The text in a sentence or two, for the task's document row.
@override final  String? oneLiner;
/// What the whole text says, in a sentence or two.
@override final  String? summary;

/// Create a copy of TaskDocumentDescription
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskDocumentDescriptionCopyWith<_TaskDocumentDescription> get copyWith => __$TaskDocumentDescriptionCopyWithImpl<_TaskDocumentDescription>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDocumentDescriptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskDocumentDescription&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.oneLiner, oneLiner) || other.oneLiner == oneLiner)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,versionId,oneLiner,summary);
}

@override
String toString() {
    return 'TaskDocumentDescription(versionId: $versionId, oneLiner: $oneLiner, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$TaskDocumentDescriptionCopyWith<$Res> implements $TaskDocumentDescriptionCopyWith<$Res> {
  factory _$TaskDocumentDescriptionCopyWith(_TaskDocumentDescription value, $Res Function(_TaskDocumentDescription) _then) = __$TaskDocumentDescriptionCopyWithImpl;
@override @useResult
$Res call({
 String versionId, String? oneLiner, String? summary
});




}
/// @nodoc
class __$TaskDocumentDescriptionCopyWithImpl<$Res>
    implements _$TaskDocumentDescriptionCopyWith<$Res> {
  __$TaskDocumentDescriptionCopyWithImpl(this._self, this._then);

  final _TaskDocumentDescription _self;
  final $Res Function(_TaskDocumentDescription) _then;

/// Create a copy of TaskDocumentDescription
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? versionId = null,Object? oneLiner = freezed,Object? summary = freezed,}) {
  return _then(_TaskDocumentDescription(
versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,oneLiner: freezed == oneLiner ? _self.oneLiner : oneLiner // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TaskDocumentVersionRef {

/// The id of the `JournalEntity.taskDocumentVersion` row.
 String get id;/// The version's number, as shown ("v3").
 int get number;/// When the version was written: its `meta.createdAt`.
 DateTime get createdAt;
/// Create a copy of TaskDocumentVersionRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDocumentVersionRefCopyWith<TaskDocumentVersionRef> get copyWith => _$TaskDocumentVersionRefCopyWithImpl<TaskDocumentVersionRef>(this as TaskDocumentVersionRef, _$identity);

  /// Serializes this TaskDocumentVersionRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskDocumentVersionRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDocumentVersionRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskDocumentVersionRef;
  return Object.hash(runtimeType,_this.id,_this.number,_this.createdAt);
}

@override
String toString() {
  final _this = this as TaskDocumentVersionRef;
  return 'TaskDocumentVersionRef(id: ${_this.id}, number: ${_this.number}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $TaskDocumentVersionRefCopyWith<$Res>  {
  factory $TaskDocumentVersionRefCopyWith(TaskDocumentVersionRef value, $Res Function(TaskDocumentVersionRef) _then) = _$TaskDocumentVersionRefCopyWithImpl;
@useResult
$Res call({
 String id, int number, DateTime createdAt
});




}
/// @nodoc
class _$TaskDocumentVersionRefCopyWithImpl<$Res>
    implements $TaskDocumentVersionRefCopyWith<$Res> {
  _$TaskDocumentVersionRefCopyWithImpl(this._self, this._then);

  final TaskDocumentVersionRef _self;
  final $Res Function(TaskDocumentVersionRef) _then;

/// Create a copy of TaskDocumentVersionRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? createdAt = null,}) {
  return _then(TaskDocumentVersionRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskDocumentVersionRef].
extension TaskDocumentVersionRefPatterns on TaskDocumentVersionRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskDocumentVersionRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskDocumentVersionRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskDocumentVersionRef value)  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentVersionRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskDocumentVersionRef value)?  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentVersionRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int number,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskDocumentVersionRef() when $default != null:
return $default(_that.id,_that.number,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int number,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentVersionRef():
return $default(_that.id,_that.number,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int number,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentVersionRef() when $default != null:
return $default(_that.id,_that.number,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskDocumentVersionRef implements TaskDocumentVersionRef {
  const _TaskDocumentVersionRef({required this.id, required this.number, required this.createdAt});
  factory _TaskDocumentVersionRef.fromJson(Map<String, dynamic> json) => _$TaskDocumentVersionRefFromJson(json);

/// The id of the `JournalEntity.taskDocumentVersion` row.
@override final  String id;
/// The version's number, as shown ("v3").
@override final  int number;
/// When the version was written: its `meta.createdAt`.
@override final  DateTime createdAt;

/// Create a copy of TaskDocumentVersionRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskDocumentVersionRefCopyWith<_TaskDocumentVersionRef> get copyWith => __$TaskDocumentVersionRefCopyWithImpl<_TaskDocumentVersionRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDocumentVersionRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskDocumentVersionRef&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,createdAt);
}

@override
String toString() {
    return 'TaskDocumentVersionRef(id: $id, number: $number, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TaskDocumentVersionRefCopyWith<$Res> implements $TaskDocumentVersionRefCopyWith<$Res> {
  factory _$TaskDocumentVersionRefCopyWith(_TaskDocumentVersionRef value, $Res Function(_TaskDocumentVersionRef) _then) = __$TaskDocumentVersionRefCopyWithImpl;
@override @useResult
$Res call({
 String id, int number, DateTime createdAt
});




}
/// @nodoc
class __$TaskDocumentVersionRefCopyWithImpl<$Res>
    implements _$TaskDocumentVersionRefCopyWith<$Res> {
  __$TaskDocumentVersionRefCopyWithImpl(this._self, this._then);

  final _TaskDocumentVersionRef _self;
  final $Res Function(_TaskDocumentVersionRef) _then;

/// Create a copy of TaskDocumentVersionRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? createdAt = null,}) {
  return _then(_TaskDocumentVersionRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$TaskDocumentVersionData {

/// The `JournalEntity.taskDocument` this is a version of. Stored as the
/// row's subtype, so a document's versions are an indexed lookup.
 String get documentId;/// One more than the version it was written over. Two devices writing
/// over the same version at once both get the same number; the merge
/// still orders them (see [TaskDocumentVersionRef]).
 int get number;/// The document's full text, as markdown.
 String get markdown;@JsonKey(unknownEnumValue: TaskDocumentAuthor.user) TaskDocumentAuthor get author;/// The version this one was written over; null for a first version.
 String? get baseVersionId;/// What changed, in a sentence: the agent's summary of its version, or
/// empty for a hand edit.
 String? get changeSummary;/// For an agent version written from task chat, the effect key of the
/// change item it was applied from (`ChangeItem.effectKeyIn`,
/// `<changeSetId>:<index>` unless reopened): its provenance, the same on
/// every device that applied it. Null for one a task agent wake wrote.
 String? get changeEffectKey;/// For a restore, the older version whose text this repeats.
 String? get restoredFromVersionId;/// What the whole text is, in a sentence or two, unlike
/// [changeSummary], which says what changed. Set when a skill wrote the
/// version; null otherwise.
 String? get summary;/// The writing skill whose instructions the text follows
/// (`AiConfigSkill.id`): set on the version a skill wrote and carried to
/// the agent's revisions of it, so they keep to the same instructions.
 String? get skillId;/// The text in one sentence, for the task's document row. Set when a
/// skill wrote the version; null otherwise, like [summary].
 String? get oneLiner;/// Which text of the skill [skillId] wrote this version: a digest of its
/// instructions as they were then, so a version written before the user
/// changed the skill can be told from one written after. Set only on the
/// version a skill wrote.
 String? get skillRevision;/// What the writing call read besides the task itself (`DocumentSource`
/// names: linked tasks, category knowledge, pull requests). Set only on
/// the version a skill wrote; an unknown name is one a newer client
/// stored.
 List<String>? get sources;/// The model that wrote the text, by its provider's id for it. Set only on
/// a version the agent wrote while it ran or answered; one with a writing
/// call of its own has that call's usage record, which names the model.
@JsonKey(includeIfNull: false) String? get modelId;/// The document's title from this version on, on one that changed it.
@JsonKey(includeIfNull: false) String? get title;/// An event's report: the sentences the agent wrote that are still in the text,
/// with what each rests on. Everything else is the user's own.
@JsonKey(includeIfNull: false) List<DocumentPassage>? get passages;/// An event's report: every entry the agent read for the text, used or not.
@JsonKey(includeIfNull: false) List<String>? get sourceIds;
/// Create a copy of TaskDocumentVersionData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDocumentVersionDataCopyWith<TaskDocumentVersionData> get copyWith => _$TaskDocumentVersionDataCopyWithImpl<TaskDocumentVersionData>(this as TaskDocumentVersionData, _$identity);

  /// Serializes this TaskDocumentVersionData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskDocumentVersionData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDocumentVersionData&&(identical(other.documentId, _this.documentId) || other.documentId == _this.documentId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.markdown, _this.markdown) || other.markdown == _this.markdown)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.baseVersionId, _this.baseVersionId) || other.baseVersionId == _this.baseVersionId)&&(identical(other.changeSummary, _this.changeSummary) || other.changeSummary == _this.changeSummary)&&(identical(other.changeEffectKey, _this.changeEffectKey) || other.changeEffectKey == _this.changeEffectKey)&&(identical(other.restoredFromVersionId, _this.restoredFromVersionId) || other.restoredFromVersionId == _this.restoredFromVersionId)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.skillId, _this.skillId) || other.skillId == _this.skillId)&&(identical(other.oneLiner, _this.oneLiner) || other.oneLiner == _this.oneLiner)&&(identical(other.skillRevision, _this.skillRevision) || other.skillRevision == _this.skillRevision)&&const DeepCollectionEquality().equals(other.sources, _this.sources)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.passages, _this.passages)&&const DeepCollectionEquality().equals(other.sourceIds, _this.sourceIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskDocumentVersionData;
  return Object.hash(runtimeType,_this.documentId,_this.number,_this.markdown,_this.author,_this.baseVersionId,_this.changeSummary,_this.changeEffectKey,_this.restoredFromVersionId,_this.summary,_this.skillId,_this.oneLiner,_this.skillRevision,const DeepCollectionEquality().hash(_this.sources),_this.modelId,_this.title,const DeepCollectionEquality().hash(_this.passages),const DeepCollectionEquality().hash(_this.sourceIds));
}

@override
String toString() {
  final _this = this as TaskDocumentVersionData;
  return 'TaskDocumentVersionData(documentId: ${_this.documentId}, number: ${_this.number}, markdown: ${_this.markdown}, author: ${_this.author}, baseVersionId: ${_this.baseVersionId}, changeSummary: ${_this.changeSummary}, changeEffectKey: ${_this.changeEffectKey}, restoredFromVersionId: ${_this.restoredFromVersionId}, summary: ${_this.summary}, skillId: ${_this.skillId}, oneLiner: ${_this.oneLiner}, skillRevision: ${_this.skillRevision}, sources: ${_this.sources}, modelId: ${_this.modelId}, title: ${_this.title}, passages: ${_this.passages}, sourceIds: ${_this.sourceIds})';
}


}

/// @nodoc
abstract mixin class $TaskDocumentVersionDataCopyWith<$Res>  {
  factory $TaskDocumentVersionDataCopyWith(TaskDocumentVersionData value, $Res Function(TaskDocumentVersionData) _then) = _$TaskDocumentVersionDataCopyWithImpl;
@useResult
$Res call({
 String documentId, int number, String markdown,@JsonKey(unknownEnumValue: TaskDocumentAuthor.user) TaskDocumentAuthor author, String? baseVersionId, String? changeSummary, String? changeEffectKey, String? restoredFromVersionId, String? summary, String? skillId, String? oneLiner, String? skillRevision, List<String>? sources,@JsonKey(includeIfNull: false) String? modelId,@JsonKey(includeIfNull: false) String? title,@JsonKey(includeIfNull: false) List<DocumentPassage>? passages,@JsonKey(includeIfNull: false) List<String>? sourceIds
});




}
/// @nodoc
class _$TaskDocumentVersionDataCopyWithImpl<$Res>
    implements $TaskDocumentVersionDataCopyWith<$Res> {
  _$TaskDocumentVersionDataCopyWithImpl(this._self, this._then);

  final TaskDocumentVersionData _self;
  final $Res Function(TaskDocumentVersionData) _then;

/// Create a copy of TaskDocumentVersionData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documentId = null,Object? number = null,Object? markdown = null,Object? author = null,Object? baseVersionId = freezed,Object? changeSummary = freezed,Object? changeEffectKey = freezed,Object? restoredFromVersionId = freezed,Object? summary = freezed,Object? skillId = freezed,Object? oneLiner = freezed,Object? skillRevision = freezed,Object? sources = freezed,Object? modelId = freezed,Object? title = freezed,Object? passages = freezed,Object? sourceIds = freezed,}) {
  return _then(TaskDocumentVersionData(
documentId: null == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,markdown: null == markdown ? _self.markdown : markdown // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as TaskDocumentAuthor,baseVersionId: freezed == baseVersionId ? _self.baseVersionId : baseVersionId // ignore: cast_nullable_to_non_nullable
as String?,changeSummary: freezed == changeSummary ? _self.changeSummary : changeSummary // ignore: cast_nullable_to_non_nullable
as String?,changeEffectKey: freezed == changeEffectKey ? _self.changeEffectKey : changeEffectKey // ignore: cast_nullable_to_non_nullable
as String?,restoredFromVersionId: freezed == restoredFromVersionId ? _self.restoredFromVersionId : restoredFromVersionId // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,skillId: freezed == skillId ? _self.skillId : skillId // ignore: cast_nullable_to_non_nullable
as String?,oneLiner: freezed == oneLiner ? _self.oneLiner : oneLiner // ignore: cast_nullable_to_non_nullable
as String?,skillRevision: freezed == skillRevision ? _self.skillRevision : skillRevision // ignore: cast_nullable_to_non_nullable
as String?,sources: freezed == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>?,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,passages: freezed == passages ? _self.passages : passages // ignore: cast_nullable_to_non_nullable
as List<DocumentPassage>?,sourceIds: freezed == sourceIds ? _self.sourceIds : sourceIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskDocumentVersionData].
extension TaskDocumentVersionDataPatterns on TaskDocumentVersionData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskDocumentVersionData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskDocumentVersionData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskDocumentVersionData value)  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentVersionData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskDocumentVersionData value)?  $default,){
final _that = this;
switch (_that) {
case _TaskDocumentVersionData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String documentId,  int number,  String markdown, @JsonKey(unknownEnumValue: TaskDocumentAuthor.user)  TaskDocumentAuthor author,  String? baseVersionId,  String? changeSummary,  String? changeEffectKey,  String? restoredFromVersionId,  String? summary,  String? skillId,  String? oneLiner,  String? skillRevision,  List<String>? sources, @JsonKey(includeIfNull: false)  String? modelId, @JsonKey(includeIfNull: false)  String? title, @JsonKey(includeIfNull: false)  List<DocumentPassage>? passages, @JsonKey(includeIfNull: false)  List<String>? sourceIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskDocumentVersionData() when $default != null:
return $default(_that.documentId,_that.number,_that.markdown,_that.author,_that.baseVersionId,_that.changeSummary,_that.changeEffectKey,_that.restoredFromVersionId,_that.summary,_that.skillId,_that.oneLiner,_that.skillRevision,_that.sources,_that.modelId,_that.title,_that.passages,_that.sourceIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String documentId,  int number,  String markdown, @JsonKey(unknownEnumValue: TaskDocumentAuthor.user)  TaskDocumentAuthor author,  String? baseVersionId,  String? changeSummary,  String? changeEffectKey,  String? restoredFromVersionId,  String? summary,  String? skillId,  String? oneLiner,  String? skillRevision,  List<String>? sources, @JsonKey(includeIfNull: false)  String? modelId, @JsonKey(includeIfNull: false)  String? title, @JsonKey(includeIfNull: false)  List<DocumentPassage>? passages, @JsonKey(includeIfNull: false)  List<String>? sourceIds)  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentVersionData():
return $default(_that.documentId,_that.number,_that.markdown,_that.author,_that.baseVersionId,_that.changeSummary,_that.changeEffectKey,_that.restoredFromVersionId,_that.summary,_that.skillId,_that.oneLiner,_that.skillRevision,_that.sources,_that.modelId,_that.title,_that.passages,_that.sourceIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String documentId,  int number,  String markdown, @JsonKey(unknownEnumValue: TaskDocumentAuthor.user)  TaskDocumentAuthor author,  String? baseVersionId,  String? changeSummary,  String? changeEffectKey,  String? restoredFromVersionId,  String? summary,  String? skillId,  String? oneLiner,  String? skillRevision,  List<String>? sources, @JsonKey(includeIfNull: false)  String? modelId, @JsonKey(includeIfNull: false)  String? title, @JsonKey(includeIfNull: false)  List<DocumentPassage>? passages, @JsonKey(includeIfNull: false)  List<String>? sourceIds)?  $default,) {final _that = this;
switch (_that) {
case _TaskDocumentVersionData() when $default != null:
return $default(_that.documentId,_that.number,_that.markdown,_that.author,_that.baseVersionId,_that.changeSummary,_that.changeEffectKey,_that.restoredFromVersionId,_that.summary,_that.skillId,_that.oneLiner,_that.skillRevision,_that.sources,_that.modelId,_that.title,_that.passages,_that.sourceIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskDocumentVersionData implements TaskDocumentVersionData {
  const _TaskDocumentVersionData({required this.documentId, required this.number, required this.markdown, @JsonKey(unknownEnumValue: TaskDocumentAuthor.user) required this.author, this.baseVersionId, this.changeSummary, this.changeEffectKey, this.restoredFromVersionId, this.summary, this.skillId, this.oneLiner, this.skillRevision,  List<String>? sources, @JsonKey(includeIfNull: false) this.modelId, @JsonKey(includeIfNull: false) this.title, @JsonKey(includeIfNull: false)  List<DocumentPassage>? passages, @JsonKey(includeIfNull: false)  List<String>? sourceIds}): _sources = sources,_passages = passages,_sourceIds = sourceIds;
  factory _TaskDocumentVersionData.fromJson(Map<String, dynamic> json) => _$TaskDocumentVersionDataFromJson(json);

/// The `JournalEntity.taskDocument` this is a version of. Stored as the
/// row's subtype, so a document's versions are an indexed lookup.
@override final  String documentId;
/// One more than the version it was written over. Two devices writing
/// over the same version at once both get the same number; the merge
/// still orders them (see [TaskDocumentVersionRef]).
@override final  int number;
/// The document's full text, as markdown.
@override final  String markdown;
@override@JsonKey(unknownEnumValue: TaskDocumentAuthor.user) final  TaskDocumentAuthor author;
/// The version this one was written over; null for a first version.
@override final  String? baseVersionId;
/// What changed, in a sentence: the agent's summary of its version, or
/// empty for a hand edit.
@override final  String? changeSummary;
/// For an agent version written from task chat, the effect key of the
/// change item it was applied from (`ChangeItem.effectKeyIn`,
/// `<changeSetId>:<index>` unless reopened): its provenance, the same on
/// every device that applied it. Null for one a task agent wake wrote.
@override final  String? changeEffectKey;
/// For a restore, the older version whose text this repeats.
@override final  String? restoredFromVersionId;
/// What the whole text is, in a sentence or two, unlike
/// [changeSummary], which says what changed. Set when a skill wrote the
/// version; null otherwise.
@override final  String? summary;
/// The writing skill whose instructions the text follows
/// (`AiConfigSkill.id`): set on the version a skill wrote and carried to
/// the agent's revisions of it, so they keep to the same instructions.
@override final  String? skillId;
/// The text in one sentence, for the task's document row. Set when a
/// skill wrote the version; null otherwise, like [summary].
@override final  String? oneLiner;
/// Which text of the skill [skillId] wrote this version: a digest of its
/// instructions as they were then, so a version written before the user
/// changed the skill can be told from one written after. Set only on the
/// version a skill wrote.
@override final  String? skillRevision;
/// What the writing call read besides the task itself (`DocumentSource`
/// names: linked tasks, category knowledge, pull requests). Set only on
/// the version a skill wrote; an unknown name is one a newer client
/// stored.
 final  List<String>? _sources;
/// What the writing call read besides the task itself (`DocumentSource`
/// names: linked tasks, category knowledge, pull requests). Set only on
/// the version a skill wrote; an unknown name is one a newer client
/// stored.
@override List<String>? get sources {
  final value = _sources;
  if (value == null) return null;
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The model that wrote the text, by its provider's id for it. Set only on
/// a version the agent wrote while it ran or answered; one with a writing
/// call of its own has that call's usage record, which names the model.
@override@JsonKey(includeIfNull: false) final  String? modelId;
/// The document's title from this version on, on one that changed it.
@override@JsonKey(includeIfNull: false) final  String? title;
/// An event's report: the sentences the agent wrote that are still in the text,
/// with what each rests on. Everything else is the user's own.
 final  List<DocumentPassage>? _passages;
/// An event's report: the sentences the agent wrote that are still in the text,
/// with what each rests on. Everything else is the user's own.
@override@JsonKey(includeIfNull: false) List<DocumentPassage>? get passages {
  final value = _passages;
  if (value == null) return null;
  if (_passages is EqualUnmodifiableListView) return _passages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// An event's report: every entry the agent read for the text, used or not.
 final  List<String>? _sourceIds;
/// An event's report: every entry the agent read for the text, used or not.
@override@JsonKey(includeIfNull: false) List<String>? get sourceIds {
  final value = _sourceIds;
  if (value == null) return null;
  if (_sourceIds is EqualUnmodifiableListView) return _sourceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of TaskDocumentVersionData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskDocumentVersionDataCopyWith<_TaskDocumentVersionData> get copyWith => __$TaskDocumentVersionDataCopyWithImpl<_TaskDocumentVersionData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDocumentVersionDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskDocumentVersionData&&(identical(other.documentId, documentId) || other.documentId == documentId)&&(identical(other.number, number) || other.number == number)&&(identical(other.markdown, markdown) || other.markdown == markdown)&&(identical(other.author, author) || other.author == author)&&(identical(other.baseVersionId, baseVersionId) || other.baseVersionId == baseVersionId)&&(identical(other.changeSummary, changeSummary) || other.changeSummary == changeSummary)&&(identical(other.changeEffectKey, changeEffectKey) || other.changeEffectKey == changeEffectKey)&&(identical(other.restoredFromVersionId, restoredFromVersionId) || other.restoredFromVersionId == restoredFromVersionId)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.skillId, skillId) || other.skillId == skillId)&&(identical(other.oneLiner, oneLiner) || other.oneLiner == oneLiner)&&(identical(other.skillRevision, skillRevision) || other.skillRevision == skillRevision)&&const DeepCollectionEquality().equals(other.sources, _sources)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.passages, _passages)&&const DeepCollectionEquality().equals(other.sourceIds, _sourceIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,documentId,number,markdown,author,baseVersionId,changeSummary,changeEffectKey,restoredFromVersionId,summary,skillId,oneLiner,skillRevision,const DeepCollectionEquality().hash(_sources),modelId,title,const DeepCollectionEquality().hash(_passages),const DeepCollectionEquality().hash(_sourceIds));
}

@override
String toString() {
    return 'TaskDocumentVersionData(documentId: $documentId, number: $number, markdown: $markdown, author: $author, baseVersionId: $baseVersionId, changeSummary: $changeSummary, changeEffectKey: $changeEffectKey, restoredFromVersionId: $restoredFromVersionId, summary: $summary, skillId: $skillId, oneLiner: $oneLiner, skillRevision: $skillRevision, sources: $sources, modelId: $modelId, title: $title, passages: $passages, sourceIds: $sourceIds)';
}


}

/// @nodoc
abstract mixin class _$TaskDocumentVersionDataCopyWith<$Res> implements $TaskDocumentVersionDataCopyWith<$Res> {
  factory _$TaskDocumentVersionDataCopyWith(_TaskDocumentVersionData value, $Res Function(_TaskDocumentVersionData) _then) = __$TaskDocumentVersionDataCopyWithImpl;
@override @useResult
$Res call({
 String documentId, int number, String markdown,@JsonKey(unknownEnumValue: TaskDocumentAuthor.user) TaskDocumentAuthor author, String? baseVersionId, String? changeSummary, String? changeEffectKey, String? restoredFromVersionId, String? summary, String? skillId, String? oneLiner, String? skillRevision, List<String>? sources,@JsonKey(includeIfNull: false) String? modelId,@JsonKey(includeIfNull: false) String? title,@JsonKey(includeIfNull: false) List<DocumentPassage>? passages,@JsonKey(includeIfNull: false) List<String>? sourceIds
});




}
/// @nodoc
class __$TaskDocumentVersionDataCopyWithImpl<$Res>
    implements _$TaskDocumentVersionDataCopyWith<$Res> {
  __$TaskDocumentVersionDataCopyWithImpl(this._self, this._then);

  final _TaskDocumentVersionData _self;
  final $Res Function(_TaskDocumentVersionData) _then;

/// Create a copy of TaskDocumentVersionData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documentId = null,Object? number = null,Object? markdown = null,Object? author = null,Object? baseVersionId = freezed,Object? changeSummary = freezed,Object? changeEffectKey = freezed,Object? restoredFromVersionId = freezed,Object? summary = freezed,Object? skillId = freezed,Object? oneLiner = freezed,Object? skillRevision = freezed,Object? sources = freezed,Object? modelId = freezed,Object? title = freezed,Object? passages = freezed,Object? sourceIds = freezed,}) {
  return _then(_TaskDocumentVersionData(
documentId: null == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,markdown: null == markdown ? _self.markdown : markdown // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as TaskDocumentAuthor,baseVersionId: freezed == baseVersionId ? _self.baseVersionId : baseVersionId // ignore: cast_nullable_to_non_nullable
as String?,changeSummary: freezed == changeSummary ? _self.changeSummary : changeSummary // ignore: cast_nullable_to_non_nullable
as String?,changeEffectKey: freezed == changeEffectKey ? _self.changeEffectKey : changeEffectKey // ignore: cast_nullable_to_non_nullable
as String?,restoredFromVersionId: freezed == restoredFromVersionId ? _self.restoredFromVersionId : restoredFromVersionId // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,skillId: freezed == skillId ? _self.skillId : skillId // ignore: cast_nullable_to_non_nullable
as String?,oneLiner: freezed == oneLiner ? _self.oneLiner : oneLiner // ignore: cast_nullable_to_non_nullable
as String?,skillRevision: freezed == skillRevision ? _self.skillRevision : skillRevision // ignore: cast_nullable_to_non_nullable
as String?,sources: freezed == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>?,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,passages: freezed == passages ? _self._passages : passages // ignore: cast_nullable_to_non_nullable
as List<DocumentPassage>?,sourceIds: freezed == sourceIds ? _self._sourceIds : sourceIds // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

// dart format on
