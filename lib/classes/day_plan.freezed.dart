// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
DayPlanStatus _$DayPlanStatusFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'draft':
          return DayPlanStatusDraft.fromJson(
            json
          );
                case 'agreed':
          return DayPlanStatusAgreed.fromJson(
            json
          );
                case 'needsReview':
          return DayPlanStatusNeedsReview.fromJson(
            json
          );
                case 'committed':
          return DayPlanStatusCommitted.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'DayPlanStatus',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$DayPlanStatus {



  /// Serializes this DayPlanStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanStatus);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DayPlanStatus()';
}


}

/// @nodoc
class $DayPlanStatusCopyWith<$Res>  {
$DayPlanStatusCopyWith(DayPlanStatus _, $Res Function(DayPlanStatus) __);
}


/// Adds pattern-matching-related methods to [DayPlanStatus].
extension DayPlanStatusPatterns on DayPlanStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DayPlanStatusDraft value)?  draft,TResult Function( DayPlanStatusAgreed value)?  agreed,TResult Function( DayPlanStatusNeedsReview value)?  needsReview,TResult Function( DayPlanStatusCommitted value)?  committed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DayPlanStatusDraft() when draft != null:
return draft(_that);case DayPlanStatusAgreed() when agreed != null:
return agreed(_that);case DayPlanStatusNeedsReview() when needsReview != null:
return needsReview(_that);case DayPlanStatusCommitted() when committed != null:
return committed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DayPlanStatusDraft value)  draft,required TResult Function( DayPlanStatusAgreed value)  agreed,required TResult Function( DayPlanStatusNeedsReview value)  needsReview,required TResult Function( DayPlanStatusCommitted value)  committed,}){
final _that = this;
switch (_that) {
case DayPlanStatusDraft():
return draft(_that);case DayPlanStatusAgreed():
return agreed(_that);case DayPlanStatusNeedsReview():
return needsReview(_that);case DayPlanStatusCommitted():
return committed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DayPlanStatusDraft value)?  draft,TResult? Function( DayPlanStatusAgreed value)?  agreed,TResult? Function( DayPlanStatusNeedsReview value)?  needsReview,TResult? Function( DayPlanStatusCommitted value)?  committed,}){
final _that = this;
switch (_that) {
case DayPlanStatusDraft() when draft != null:
return draft(_that);case DayPlanStatusAgreed() when agreed != null:
return agreed(_that);case DayPlanStatusNeedsReview() when needsReview != null:
return needsReview(_that);case DayPlanStatusCommitted() when committed != null:
return committed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  draft,TResult Function( DateTime agreedAt)?  agreed,TResult Function( DateTime triggeredAt,  DayPlanReviewReason reason,  DateTime? previouslyAgreedAt)?  needsReview,TResult Function( DateTime committedAt)?  committed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DayPlanStatusDraft() when draft != null:
return draft();case DayPlanStatusAgreed() when agreed != null:
return agreed(_that.agreedAt);case DayPlanStatusNeedsReview() when needsReview != null:
return needsReview(_that.triggeredAt,_that.reason,_that.previouslyAgreedAt);case DayPlanStatusCommitted() when committed != null:
return committed(_that.committedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  draft,required TResult Function( DateTime agreedAt)  agreed,required TResult Function( DateTime triggeredAt,  DayPlanReviewReason reason,  DateTime? previouslyAgreedAt)  needsReview,required TResult Function( DateTime committedAt)  committed,}) {final _that = this;
switch (_that) {
case DayPlanStatusDraft():
return draft();case DayPlanStatusAgreed():
return agreed(_that.agreedAt);case DayPlanStatusNeedsReview():
return needsReview(_that.triggeredAt,_that.reason,_that.previouslyAgreedAt);case DayPlanStatusCommitted():
return committed(_that.committedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  draft,TResult? Function( DateTime agreedAt)?  agreed,TResult? Function( DateTime triggeredAt,  DayPlanReviewReason reason,  DateTime? previouslyAgreedAt)?  needsReview,TResult? Function( DateTime committedAt)?  committed,}) {final _that = this;
switch (_that) {
case DayPlanStatusDraft() when draft != null:
return draft();case DayPlanStatusAgreed() when agreed != null:
return agreed(_that.agreedAt);case DayPlanStatusNeedsReview() when needsReview != null:
return needsReview(_that.triggeredAt,_that.reason,_that.previouslyAgreedAt);case DayPlanStatusCommitted() when committed != null:
return committed(_that.committedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class DayPlanStatusDraft implements DayPlanStatus {
  const DayPlanStatusDraft({ String? $type}): $type = $type ?? 'draft';
  factory DayPlanStatusDraft.fromJson(Map<String, dynamic> json) => _$DayPlanStatusDraftFromJson(json);



@JsonKey(name: 'runtimeType')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$DayPlanStatusDraftToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanStatusDraft);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DayPlanStatus.draft()';
}


}




/// @nodoc
@JsonSerializable()

class DayPlanStatusAgreed implements DayPlanStatus {
  const DayPlanStatusAgreed({required this.agreedAt,  String? $type}): $type = $type ?? 'agreed';
  factory DayPlanStatusAgreed.fromJson(Map<String, dynamic> json) => _$DayPlanStatusAgreedFromJson(json);

 final  DateTime agreedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of DayPlanStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayPlanStatusAgreedCopyWith<DayPlanStatusAgreed> get copyWith => _$DayPlanStatusAgreedCopyWithImpl<DayPlanStatusAgreed>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayPlanStatusAgreedToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanStatusAgreed&&(identical(other.agreedAt, agreedAt) || other.agreedAt == agreedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,agreedAt);
}

@override
String toString() {
    return 'DayPlanStatus.agreed(agreedAt: $agreedAt)';
}


}

/// @nodoc
abstract mixin class $DayPlanStatusAgreedCopyWith<$Res> implements $DayPlanStatusCopyWith<$Res> {
  factory $DayPlanStatusAgreedCopyWith(DayPlanStatusAgreed value, $Res Function(DayPlanStatusAgreed) _then) = _$DayPlanStatusAgreedCopyWithImpl;
@useResult
$Res call({
 DateTime agreedAt
});




}
/// @nodoc
class _$DayPlanStatusAgreedCopyWithImpl<$Res>
    implements $DayPlanStatusAgreedCopyWith<$Res> {
  _$DayPlanStatusAgreedCopyWithImpl(this._self, this._then);

  final DayPlanStatusAgreed _self;
  final $Res Function(DayPlanStatusAgreed) _then;

/// Create a copy of DayPlanStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? agreedAt = null,}) {
  return _then(DayPlanStatusAgreed(
agreedAt: null == agreedAt ? _self.agreedAt : agreedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DayPlanStatusNeedsReview implements DayPlanStatus {
  const DayPlanStatusNeedsReview({required this.triggeredAt, required this.reason, this.previouslyAgreedAt,  String? $type}): $type = $type ?? 'needsReview';
  factory DayPlanStatusNeedsReview.fromJson(Map<String, dynamic> json) => _$DayPlanStatusNeedsReviewFromJson(json);

 final  DateTime triggeredAt;
 final  DayPlanReviewReason reason;
/// When the plan was last agreed (before this review trigger)
 final  DateTime? previouslyAgreedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of DayPlanStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayPlanStatusNeedsReviewCopyWith<DayPlanStatusNeedsReview> get copyWith => _$DayPlanStatusNeedsReviewCopyWithImpl<DayPlanStatusNeedsReview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayPlanStatusNeedsReviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanStatusNeedsReview&&(identical(other.triggeredAt, triggeredAt) || other.triggeredAt == triggeredAt)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.previouslyAgreedAt, previouslyAgreedAt) || other.previouslyAgreedAt == previouslyAgreedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,triggeredAt,reason,previouslyAgreedAt);
}

@override
String toString() {
    return 'DayPlanStatus.needsReview(triggeredAt: $triggeredAt, reason: $reason, previouslyAgreedAt: $previouslyAgreedAt)';
}


}

/// @nodoc
abstract mixin class $DayPlanStatusNeedsReviewCopyWith<$Res> implements $DayPlanStatusCopyWith<$Res> {
  factory $DayPlanStatusNeedsReviewCopyWith(DayPlanStatusNeedsReview value, $Res Function(DayPlanStatusNeedsReview) _then) = _$DayPlanStatusNeedsReviewCopyWithImpl;
@useResult
$Res call({
 DateTime triggeredAt, DayPlanReviewReason reason, DateTime? previouslyAgreedAt
});




}
/// @nodoc
class _$DayPlanStatusNeedsReviewCopyWithImpl<$Res>
    implements $DayPlanStatusNeedsReviewCopyWith<$Res> {
  _$DayPlanStatusNeedsReviewCopyWithImpl(this._self, this._then);

  final DayPlanStatusNeedsReview _self;
  final $Res Function(DayPlanStatusNeedsReview) _then;

/// Create a copy of DayPlanStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? triggeredAt = null,Object? reason = null,Object? previouslyAgreedAt = freezed,}) {
  return _then(DayPlanStatusNeedsReview(
triggeredAt: null == triggeredAt ? _self.triggeredAt : triggeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as DayPlanReviewReason,previouslyAgreedAt: freezed == previouslyAgreedAt ? _self.previouslyAgreedAt : previouslyAgreedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DayPlanStatusCommitted implements DayPlanStatus {
  const DayPlanStatusCommitted({required this.committedAt,  String? $type}): $type = $type ?? 'committed';
  factory DayPlanStatusCommitted.fromJson(Map<String, dynamic> json) => _$DayPlanStatusCommittedFromJson(json);

 final  DateTime committedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of DayPlanStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayPlanStatusCommittedCopyWith<DayPlanStatusCommitted> get copyWith => _$DayPlanStatusCommittedCopyWithImpl<DayPlanStatusCommitted>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayPlanStatusCommittedToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanStatusCommitted&&(identical(other.committedAt, committedAt) || other.committedAt == committedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,committedAt);
}

@override
String toString() {
    return 'DayPlanStatus.committed(committedAt: $committedAt)';
}


}

/// @nodoc
abstract mixin class $DayPlanStatusCommittedCopyWith<$Res> implements $DayPlanStatusCopyWith<$Res> {
  factory $DayPlanStatusCommittedCopyWith(DayPlanStatusCommitted value, $Res Function(DayPlanStatusCommitted) _then) = _$DayPlanStatusCommittedCopyWithImpl;
@useResult
$Res call({
 DateTime committedAt
});




}
/// @nodoc
class _$DayPlanStatusCommittedCopyWithImpl<$Res>
    implements $DayPlanStatusCommittedCopyWith<$Res> {
  _$DayPlanStatusCommittedCopyWithImpl(this._self, this._then);

  final DayPlanStatusCommitted _self;
  final $Res Function(DayPlanStatusCommitted) _then;

/// Create a copy of DayPlanStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? committedAt = null,}) {
  return _then(DayPlanStatusCommitted(
committedAt: null == committedAt ? _self.committedAt : committedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PlannedBlock {

/// UUID for internal reference within the plan
 String get id;/// Which category this block is for
 String get categoryId;/// When block starts
 DateTime get startTime;/// When block ends
 DateTime get endTime;/// Optional note on the block
 String? get note;/// Optional task this block schedules.
 String? get taskId;/// Optional event this block holds time for. A block carries a task or an
/// event, never both.
 String? get eventId;/// Human-readable title used when no backing task row is available.
/// Nullable at the model layer for backwards compatibility with legacy
/// Daily OS blocks; the day-agent tool handler rejects null/blank titles
/// when parsing model-emitted blocks.
 String? get title;/// What created this block.
 PlannedBlockType get type;/// Current block lifecycle state.
 PlannedBlockState get state;/// Why this block belongs at this time. Required for AI blocks at the
/// day-agent tool-handler layer.
 String? get reason;/// Minutes of [taskId]'s estimate this plan deliberately leaves
/// unscheduled, when the block covers less than the whole task.
///
/// Null means the block is not a partial placement. It is the structured
/// form of "60 of 180 minutes, 120 left for later": the planner states the
/// remainder rather than describing it in [reason], so the day can show
/// what is left and a checker can verify the arithmetic.
 int? get remainingMinutes;
/// Create a copy of PlannedBlock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannedBlockCopyWith<PlannedBlock> get copyWith => _$PlannedBlockCopyWithImpl<PlannedBlock>(this as PlannedBlock, _$identity);

  /// Serializes this PlannedBlock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlannedBlock;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannedBlock&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.remainingMinutes, _this.remainingMinutes) || other.remainingMinutes == _this.remainingMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlannedBlock;
  return Object.hash(runtimeType,_this.id,_this.categoryId,_this.startTime,_this.endTime,_this.note,_this.taskId,_this.eventId,_this.title,_this.type,_this.state,_this.reason,_this.remainingMinutes);
}

@override
String toString() {
  final _this = this as PlannedBlock;
  return 'PlannedBlock(id: ${_this.id}, categoryId: ${_this.categoryId}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, note: ${_this.note}, taskId: ${_this.taskId}, eventId: ${_this.eventId}, title: ${_this.title}, type: ${_this.type}, state: ${_this.state}, reason: ${_this.reason}, remainingMinutes: ${_this.remainingMinutes})';
}


}

/// @nodoc
abstract mixin class $PlannedBlockCopyWith<$Res>  {
  factory $PlannedBlockCopyWith(PlannedBlock value, $Res Function(PlannedBlock) _then) = _$PlannedBlockCopyWithImpl;
@useResult
$Res call({
 String id, String categoryId, DateTime startTime, DateTime endTime, String? note, String? taskId, String? eventId, String? title, PlannedBlockType type, PlannedBlockState state, String? reason, int? remainingMinutes
});




}
/// @nodoc
class _$PlannedBlockCopyWithImpl<$Res>
    implements $PlannedBlockCopyWith<$Res> {
  _$PlannedBlockCopyWithImpl(this._self, this._then);

  final PlannedBlock _self;
  final $Res Function(PlannedBlock) _then;

/// Create a copy of PlannedBlock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? startTime = null,Object? endTime = null,Object? note = freezed,Object? taskId = freezed,Object? eventId = freezed,Object? title = freezed,Object? type = null,Object? state = null,Object? reason = freezed,Object? remainingMinutes = freezed,}) {
  return _then(PlannedBlock(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PlannedBlockType,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as PlannedBlockState,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,remainingMinutes: freezed == remainingMinutes ? _self.remainingMinutes : remainingMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlannedBlock].
extension PlannedBlockPatterns on PlannedBlock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlannedBlock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlannedBlock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlannedBlock value)  $default,){
final _that = this;
switch (_that) {
case _PlannedBlock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlannedBlock value)?  $default,){
final _that = this;
switch (_that) {
case _PlannedBlock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String categoryId,  DateTime startTime,  DateTime endTime,  String? note,  String? taskId,  String? eventId,  String? title,  PlannedBlockType type,  PlannedBlockState state,  String? reason,  int? remainingMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlannedBlock() when $default != null:
return $default(_that.id,_that.categoryId,_that.startTime,_that.endTime,_that.note,_that.taskId,_that.eventId,_that.title,_that.type,_that.state,_that.reason,_that.remainingMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String categoryId,  DateTime startTime,  DateTime endTime,  String? note,  String? taskId,  String? eventId,  String? title,  PlannedBlockType type,  PlannedBlockState state,  String? reason,  int? remainingMinutes)  $default,) {final _that = this;
switch (_that) {
case _PlannedBlock():
return $default(_that.id,_that.categoryId,_that.startTime,_that.endTime,_that.note,_that.taskId,_that.eventId,_that.title,_that.type,_that.state,_that.reason,_that.remainingMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String categoryId,  DateTime startTime,  DateTime endTime,  String? note,  String? taskId,  String? eventId,  String? title,  PlannedBlockType type,  PlannedBlockState state,  String? reason,  int? remainingMinutes)?  $default,) {final _that = this;
switch (_that) {
case _PlannedBlock() when $default != null:
return $default(_that.id,_that.categoryId,_that.startTime,_that.endTime,_that.note,_that.taskId,_that.eventId,_that.title,_that.type,_that.state,_that.reason,_that.remainingMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlannedBlock implements PlannedBlock {
  const _PlannedBlock({required this.id, required this.categoryId, required this.startTime, required this.endTime, this.note, this.taskId, this.eventId, this.title, this.type = PlannedBlockType.ai, this.state = PlannedBlockState.drafted, this.reason, this.remainingMinutes});
  factory _PlannedBlock.fromJson(Map<String, dynamic> json) => _$PlannedBlockFromJson(json);

/// UUID for internal reference within the plan
@override final  String id;
/// Which category this block is for
@override final  String categoryId;
/// When block starts
@override final  DateTime startTime;
/// When block ends
@override final  DateTime endTime;
/// Optional note on the block
@override final  String? note;
/// Optional task this block schedules.
@override final  String? taskId;
/// Optional event this block holds time for. A block carries a task or an
/// event, never both.
@override final  String? eventId;
/// Human-readable title used when no backing task row is available.
/// Nullable at the model layer for backwards compatibility with legacy
/// Daily OS blocks; the day-agent tool handler rejects null/blank titles
/// when parsing model-emitted blocks.
@override final  String? title;
/// What created this block.
@override@JsonKey() final  PlannedBlockType type;
/// Current block lifecycle state.
@override@JsonKey() final  PlannedBlockState state;
/// Why this block belongs at this time. Required for AI blocks at the
/// day-agent tool-handler layer.
@override final  String? reason;
/// Minutes of [taskId]'s estimate this plan deliberately leaves
/// unscheduled, when the block covers less than the whole task.
///
/// Null means the block is not a partial placement. It is the structured
/// form of "60 of 180 minutes, 120 left for later": the planner states the
/// remainder rather than describing it in [reason], so the day can show
/// what is left and a checker can verify the arithmetic.
@override final  int? remainingMinutes;

/// Create a copy of PlannedBlock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlannedBlockCopyWith<_PlannedBlock> get copyWith => __$PlannedBlockCopyWithImpl<_PlannedBlock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlannedBlockToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlannedBlock&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.note, note) || other.note == note)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.state, state) || other.state == state)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.remainingMinutes, remainingMinutes) || other.remainingMinutes == remainingMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,categoryId,startTime,endTime,note,taskId,eventId,title,type,state,reason,remainingMinutes);
}

@override
String toString() {
    return 'PlannedBlock(id: $id, categoryId: $categoryId, startTime: $startTime, endTime: $endTime, note: $note, taskId: $taskId, eventId: $eventId, title: $title, type: $type, state: $state, reason: $reason, remainingMinutes: $remainingMinutes)';
}


}

/// @nodoc
abstract mixin class _$PlannedBlockCopyWith<$Res> implements $PlannedBlockCopyWith<$Res> {
  factory _$PlannedBlockCopyWith(_PlannedBlock value, $Res Function(_PlannedBlock) _then) = __$PlannedBlockCopyWithImpl;
@override @useResult
$Res call({
 String id, String categoryId, DateTime startTime, DateTime endTime, String? note, String? taskId, String? eventId, String? title, PlannedBlockType type, PlannedBlockState state, String? reason, int? remainingMinutes
});




}
/// @nodoc
class __$PlannedBlockCopyWithImpl<$Res>
    implements _$PlannedBlockCopyWith<$Res> {
  __$PlannedBlockCopyWithImpl(this._self, this._then);

  final _PlannedBlock _self;
  final $Res Function(_PlannedBlock) _then;

/// Create a copy of PlannedBlock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? startTime = null,Object? endTime = null,Object? note = freezed,Object? taskId = freezed,Object? eventId = freezed,Object? title = freezed,Object? type = null,Object? state = null,Object? reason = freezed,Object? remainingMinutes = freezed,}) {
  return _then(_PlannedBlock(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PlannedBlockType,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as PlannedBlockState,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,remainingMinutes: freezed == remainingMinutes ? _self.remainingMinutes : remainingMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PinnedTaskRef {

/// References Task entity by ID
 String get taskId;/// Which category this task is pinned to
 String get categoryId;/// Display order within the category's task list
 int get sortOrder;
/// Create a copy of PinnedTaskRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PinnedTaskRefCopyWith<PinnedTaskRef> get copyWith => _$PinnedTaskRefCopyWithImpl<PinnedTaskRef>(this as PinnedTaskRef, _$identity);

  /// Serializes this PinnedTaskRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PinnedTaskRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PinnedTaskRef&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PinnedTaskRef;
  return Object.hash(runtimeType,_this.taskId,_this.categoryId,_this.sortOrder);
}

@override
String toString() {
  final _this = this as PinnedTaskRef;
  return 'PinnedTaskRef(taskId: ${_this.taskId}, categoryId: ${_this.categoryId}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $PinnedTaskRefCopyWith<$Res>  {
  factory $PinnedTaskRefCopyWith(PinnedTaskRef value, $Res Function(PinnedTaskRef) _then) = _$PinnedTaskRefCopyWithImpl;
@useResult
$Res call({
 String taskId, String categoryId, int sortOrder
});




}
/// @nodoc
class _$PinnedTaskRefCopyWithImpl<$Res>
    implements $PinnedTaskRefCopyWith<$Res> {
  _$PinnedTaskRefCopyWithImpl(this._self, this._then);

  final PinnedTaskRef _self;
  final $Res Function(PinnedTaskRef) _then;

/// Create a copy of PinnedTaskRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? categoryId = null,Object? sortOrder = null,}) {
  return _then(PinnedTaskRef(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PinnedTaskRef].
extension PinnedTaskRefPatterns on PinnedTaskRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PinnedTaskRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PinnedTaskRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PinnedTaskRef value)  $default,){
final _that = this;
switch (_that) {
case _PinnedTaskRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PinnedTaskRef value)?  $default,){
final _that = this;
switch (_that) {
case _PinnedTaskRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String taskId,  String categoryId,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PinnedTaskRef() when $default != null:
return $default(_that.taskId,_that.categoryId,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String taskId,  String categoryId,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _PinnedTaskRef():
return $default(_that.taskId,_that.categoryId,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String taskId,  String categoryId,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _PinnedTaskRef() when $default != null:
return $default(_that.taskId,_that.categoryId,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PinnedTaskRef implements PinnedTaskRef {
  const _PinnedTaskRef({required this.taskId, required this.categoryId, this.sortOrder = 0});
  factory _PinnedTaskRef.fromJson(Map<String, dynamic> json) => _$PinnedTaskRefFromJson(json);

/// References Task entity by ID
@override final  String taskId;
/// Which category this task is pinned to
@override final  String categoryId;
/// Display order within the category's task list
@override@JsonKey() final  int sortOrder;

/// Create a copy of PinnedTaskRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PinnedTaskRefCopyWith<_PinnedTaskRef> get copyWith => __$PinnedTaskRefCopyWithImpl<_PinnedTaskRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PinnedTaskRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PinnedTaskRef&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,taskId,categoryId,sortOrder);
}

@override
String toString() {
    return 'PinnedTaskRef(taskId: $taskId, categoryId: $categoryId, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$PinnedTaskRefCopyWith<$Res> implements $PinnedTaskRefCopyWith<$Res> {
  factory _$PinnedTaskRefCopyWith(_PinnedTaskRef value, $Res Function(_PinnedTaskRef) _then) = __$PinnedTaskRefCopyWithImpl;
@override @useResult
$Res call({
 String taskId, String categoryId, int sortOrder
});




}
/// @nodoc
class __$PinnedTaskRefCopyWithImpl<$Res>
    implements _$PinnedTaskRefCopyWith<$Res> {
  __$PinnedTaskRefCopyWithImpl(this._self, this._then);

  final _PinnedTaskRef _self;
  final $Res Function(_PinnedTaskRef) _then;

/// Create a copy of PinnedTaskRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? categoryId = null,Object? sortOrder = null,}) {
  return _then(_PinnedTaskRef(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DayPlanData {

/// The day this plan is for (at midnight local time)
 DateTime get planDate;/// Current status of the plan (draft/agreed/needsReview)
 DayPlanStatus get status;/// Optional label for the day (e.g., "Focused Workday", "Recovery Day")
 String? get dayLabel;/// When the plan was last agreed (convenience field, also in status)
 DateTime? get agreedAt;/// When the day was marked complete
 DateTime? get completedAt;/// Planned time blocks on the timeline
 List<PlannedBlock> get plannedBlocks;/// References to tasks pinned to categories
 List<PinnedTaskRef> get pinnedTasks;/// The tasks due on this day the user chose to leave without a slot when
/// they saved the plan. The planner reads it as their decision: such a
/// task is not asked about, or planned in, again.
 List<String> get leftOpenTaskIds;/// The goal the planner chat offered a place on this day, once the user
/// answered, whichever way: no goal is offered again that day.
 String? get askedGoalId;
/// Create a copy of DayPlanData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayPlanDataCopyWith<DayPlanData> get copyWith => _$DayPlanDataCopyWithImpl<DayPlanData>(this as DayPlanData, _$identity);

  /// Serializes this DayPlanData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayPlanData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPlanData&&(identical(other.planDate, _this.planDate) || other.planDate == _this.planDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.dayLabel, _this.dayLabel) || other.dayLabel == _this.dayLabel)&&(identical(other.agreedAt, _this.agreedAt) || other.agreedAt == _this.agreedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&const DeepCollectionEquality().equals(other.plannedBlocks, _this.plannedBlocks)&&const DeepCollectionEquality().equals(other.pinnedTasks, _this.pinnedTasks)&&const DeepCollectionEquality().equals(other.leftOpenTaskIds, _this.leftOpenTaskIds)&&(identical(other.askedGoalId, _this.askedGoalId) || other.askedGoalId == _this.askedGoalId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayPlanData;
  return Object.hash(runtimeType,_this.planDate,_this.status,_this.dayLabel,_this.agreedAt,_this.completedAt,const DeepCollectionEquality().hash(_this.plannedBlocks),const DeepCollectionEquality().hash(_this.pinnedTasks),const DeepCollectionEquality().hash(_this.leftOpenTaskIds),_this.askedGoalId);
}

@override
String toString() {
  final _this = this as DayPlanData;
  return 'DayPlanData(planDate: ${_this.planDate}, status: ${_this.status}, dayLabel: ${_this.dayLabel}, agreedAt: ${_this.agreedAt}, completedAt: ${_this.completedAt}, plannedBlocks: ${_this.plannedBlocks}, pinnedTasks: ${_this.pinnedTasks}, leftOpenTaskIds: ${_this.leftOpenTaskIds}, askedGoalId: ${_this.askedGoalId})';
}


}

/// @nodoc
abstract mixin class $DayPlanDataCopyWith<$Res>  {
  factory $DayPlanDataCopyWith(DayPlanData value, $Res Function(DayPlanData) _then) = _$DayPlanDataCopyWithImpl;
@useResult
$Res call({
 DateTime planDate, DayPlanStatus status, String? dayLabel, DateTime? agreedAt, DateTime? completedAt, List<PlannedBlock> plannedBlocks, List<PinnedTaskRef> pinnedTasks, List<String> leftOpenTaskIds, String? askedGoalId
});


$DayPlanStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$DayPlanDataCopyWithImpl<$Res>
    implements $DayPlanDataCopyWith<$Res> {
  _$DayPlanDataCopyWithImpl(this._self, this._then);

  final DayPlanData _self;
  final $Res Function(DayPlanData) _then;

/// Create a copy of DayPlanData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planDate = null,Object? status = null,Object? dayLabel = freezed,Object? agreedAt = freezed,Object? completedAt = freezed,Object? plannedBlocks = null,Object? pinnedTasks = null,Object? leftOpenTaskIds = null,Object? askedGoalId = freezed,}) {
  return _then(DayPlanData(
planDate: null == planDate ? _self.planDate : planDate // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DayPlanStatus,dayLabel: freezed == dayLabel ? _self.dayLabel : dayLabel // ignore: cast_nullable_to_non_nullable
as String?,agreedAt: freezed == agreedAt ? _self.agreedAt : agreedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,plannedBlocks: null == plannedBlocks ? _self.plannedBlocks : plannedBlocks // ignore: cast_nullable_to_non_nullable
as List<PlannedBlock>,pinnedTasks: null == pinnedTasks ? _self.pinnedTasks : pinnedTasks // ignore: cast_nullable_to_non_nullable
as List<PinnedTaskRef>,leftOpenTaskIds: null == leftOpenTaskIds ? _self.leftOpenTaskIds : leftOpenTaskIds // ignore: cast_nullable_to_non_nullable
as List<String>,askedGoalId: freezed == askedGoalId ? _self.askedGoalId : askedGoalId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of DayPlanData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayPlanStatusCopyWith<$Res> get status {
  
  return $DayPlanStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [DayPlanData].
extension DayPlanDataPatterns on DayPlanData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayPlanData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayPlanData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayPlanData value)  $default,){
final _that = this;
switch (_that) {
case _DayPlanData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayPlanData value)?  $default,){
final _that = this;
switch (_that) {
case _DayPlanData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime planDate,  DayPlanStatus status,  String? dayLabel,  DateTime? agreedAt,  DateTime? completedAt,  List<PlannedBlock> plannedBlocks,  List<PinnedTaskRef> pinnedTasks,  List<String> leftOpenTaskIds,  String? askedGoalId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayPlanData() when $default != null:
return $default(_that.planDate,_that.status,_that.dayLabel,_that.agreedAt,_that.completedAt,_that.plannedBlocks,_that.pinnedTasks,_that.leftOpenTaskIds,_that.askedGoalId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime planDate,  DayPlanStatus status,  String? dayLabel,  DateTime? agreedAt,  DateTime? completedAt,  List<PlannedBlock> plannedBlocks,  List<PinnedTaskRef> pinnedTasks,  List<String> leftOpenTaskIds,  String? askedGoalId)  $default,) {final _that = this;
switch (_that) {
case _DayPlanData():
return $default(_that.planDate,_that.status,_that.dayLabel,_that.agreedAt,_that.completedAt,_that.plannedBlocks,_that.pinnedTasks,_that.leftOpenTaskIds,_that.askedGoalId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime planDate,  DayPlanStatus status,  String? dayLabel,  DateTime? agreedAt,  DateTime? completedAt,  List<PlannedBlock> plannedBlocks,  List<PinnedTaskRef> pinnedTasks,  List<String> leftOpenTaskIds,  String? askedGoalId)?  $default,) {final _that = this;
switch (_that) {
case _DayPlanData() when $default != null:
return $default(_that.planDate,_that.status,_that.dayLabel,_that.agreedAt,_that.completedAt,_that.plannedBlocks,_that.pinnedTasks,_that.leftOpenTaskIds,_that.askedGoalId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DayPlanData implements DayPlanData {
  const _DayPlanData({required this.planDate, required this.status, this.dayLabel, this.agreedAt, this.completedAt,  List<PlannedBlock> plannedBlocks = const [],  List<PinnedTaskRef> pinnedTasks = const [],  List<String> leftOpenTaskIds = const [], this.askedGoalId}): _plannedBlocks = plannedBlocks,_pinnedTasks = pinnedTasks,_leftOpenTaskIds = leftOpenTaskIds;
  factory _DayPlanData.fromJson(Map<String, dynamic> json) => _$DayPlanDataFromJson(json);

/// The day this plan is for (at midnight local time)
@override final  DateTime planDate;
/// Current status of the plan (draft/agreed/needsReview)
@override final  DayPlanStatus status;
/// Optional label for the day (e.g., "Focused Workday", "Recovery Day")
@override final  String? dayLabel;
/// When the plan was last agreed (convenience field, also in status)
@override final  DateTime? agreedAt;
/// When the day was marked complete
@override final  DateTime? completedAt;
/// Planned time blocks on the timeline
 final  List<PlannedBlock> _plannedBlocks;
/// Planned time blocks on the timeline
@override@JsonKey() List<PlannedBlock> get plannedBlocks {
  if (_plannedBlocks is EqualUnmodifiableListView) return _plannedBlocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plannedBlocks);
}

/// References to tasks pinned to categories
 final  List<PinnedTaskRef> _pinnedTasks;
/// References to tasks pinned to categories
@override@JsonKey() List<PinnedTaskRef> get pinnedTasks {
  if (_pinnedTasks is EqualUnmodifiableListView) return _pinnedTasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pinnedTasks);
}

/// The tasks due on this day the user chose to leave without a slot when
/// they saved the plan. The planner reads it as their decision: such a
/// task is not asked about, or planned in, again.
 final  List<String> _leftOpenTaskIds;
/// The tasks due on this day the user chose to leave without a slot when
/// they saved the plan. The planner reads it as their decision: such a
/// task is not asked about, or planned in, again.
@override@JsonKey() List<String> get leftOpenTaskIds {
  if (_leftOpenTaskIds is EqualUnmodifiableListView) return _leftOpenTaskIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_leftOpenTaskIds);
}

/// The goal the planner chat offered a place on this day, once the user
/// answered, whichever way: no goal is offered again that day.
@override final  String? askedGoalId;

/// Create a copy of DayPlanData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayPlanDataCopyWith<_DayPlanData> get copyWith => __$DayPlanDataCopyWithImpl<_DayPlanData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayPlanDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayPlanData&&(identical(other.planDate, planDate) || other.planDate == planDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.dayLabel, dayLabel) || other.dayLabel == dayLabel)&&(identical(other.agreedAt, agreedAt) || other.agreedAt == agreedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&const DeepCollectionEquality().equals(other.plannedBlocks, _plannedBlocks)&&const DeepCollectionEquality().equals(other.pinnedTasks, _pinnedTasks)&&const DeepCollectionEquality().equals(other.leftOpenTaskIds, _leftOpenTaskIds)&&(identical(other.askedGoalId, askedGoalId) || other.askedGoalId == askedGoalId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planDate,status,dayLabel,agreedAt,completedAt,const DeepCollectionEquality().hash(_plannedBlocks),const DeepCollectionEquality().hash(_pinnedTasks),const DeepCollectionEquality().hash(_leftOpenTaskIds),askedGoalId);
}

@override
String toString() {
    return 'DayPlanData(planDate: $planDate, status: $status, dayLabel: $dayLabel, agreedAt: $agreedAt, completedAt: $completedAt, plannedBlocks: $plannedBlocks, pinnedTasks: $pinnedTasks, leftOpenTaskIds: $leftOpenTaskIds, askedGoalId: $askedGoalId)';
}


}

/// @nodoc
abstract mixin class _$DayPlanDataCopyWith<$Res> implements $DayPlanDataCopyWith<$Res> {
  factory _$DayPlanDataCopyWith(_DayPlanData value, $Res Function(_DayPlanData) _then) = __$DayPlanDataCopyWithImpl;
@override @useResult
$Res call({
 DateTime planDate, DayPlanStatus status, String? dayLabel, DateTime? agreedAt, DateTime? completedAt, List<PlannedBlock> plannedBlocks, List<PinnedTaskRef> pinnedTasks, List<String> leftOpenTaskIds, String? askedGoalId
});


@override $DayPlanStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$DayPlanDataCopyWithImpl<$Res>
    implements _$DayPlanDataCopyWith<$Res> {
  __$DayPlanDataCopyWithImpl(this._self, this._then);

  final _DayPlanData _self;
  final $Res Function(_DayPlanData) _then;

/// Create a copy of DayPlanData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planDate = null,Object? status = null,Object? dayLabel = freezed,Object? agreedAt = freezed,Object? completedAt = freezed,Object? plannedBlocks = null,Object? pinnedTasks = null,Object? leftOpenTaskIds = null,Object? askedGoalId = freezed,}) {
  return _then(_DayPlanData(
planDate: null == planDate ? _self.planDate : planDate // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DayPlanStatus,dayLabel: freezed == dayLabel ? _self.dayLabel : dayLabel // ignore: cast_nullable_to_non_nullable
as String?,agreedAt: freezed == agreedAt ? _self.agreedAt : agreedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,plannedBlocks: null == plannedBlocks ? _self._plannedBlocks : plannedBlocks // ignore: cast_nullable_to_non_nullable
as List<PlannedBlock>,pinnedTasks: null == pinnedTasks ? _self._pinnedTasks : pinnedTasks // ignore: cast_nullable_to_non_nullable
as List<PinnedTaskRef>,leftOpenTaskIds: null == leftOpenTaskIds ? _self._leftOpenTaskIds : leftOpenTaskIds // ignore: cast_nullable_to_non_nullable
as List<String>,askedGoalId: freezed == askedGoalId ? _self.askedGoalId : askedGoalId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of DayPlanData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayPlanStatusCopyWith<$Res> get status {
  
  return $DayPlanStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
