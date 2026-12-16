// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entry_link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
EntryLink _$EntryLinkFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'rating':
          return RatingLink.fromJson(
            json
          );
                case 'project':
          return ProjectLink.fromJson(
            json
          );
                case 'blocks':
          return BlocksLink.fromJson(
            json
          );
                case 'followsUp':
          return FollowsUpLink.fromJson(
            json
          );
                case 'duplicates':
          return DuplicatesLink.fromJson(
            json
          );
                case 'fixes':
          return FixesLink.fromJson(
            json
          );
                case 'supersedes':
          return SupersedesLink.fromJson(
            json
          );
                case 'relationship':
          return RelationshipLink.fromJson(
            json
          );
                case 'charter':
          return CharterLink.fromJson(
            json
          );
                case 'goal':
          return GoalLink.fromJson(
            json
          );
        
          default:
            return BasicLink.fromJson(
  json
);
        }
      
}

/// @nodoc
mixin _$EntryLink {

 String get id; String get fromId; String get toId; DateTime get createdAt; DateTime get updatedAt; VectorClock? get vectorClock; bool? get hidden; bool? get collapsed; DateTime? get deletedAt;
/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntryLinkCopyWith<EntryLink> get copyWith => _$EntryLinkCopyWithImpl<EntryLink>(this as EntryLink, _$identity);

  /// Serializes this EntryLink to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EntryLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntryLink&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromId, _this.fromId) || other.fromId == _this.fromId)&&(identical(other.toId, _this.toId) || other.toId == _this.toId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.vectorClock, _this.vectorClock) || other.vectorClock == _this.vectorClock)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden)&&(identical(other.collapsed, _this.collapsed) || other.collapsed == _this.collapsed)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EntryLink;
  return Object.hash(runtimeType,_this.id,_this.fromId,_this.toId,_this.createdAt,_this.updatedAt,_this.vectorClock,_this.hidden,_this.collapsed,_this.deletedAt);
}

@override
String toString() {
  final _this = this as EntryLink;
  return 'EntryLink(id: ${_this.id}, fromId: ${_this.fromId}, toId: ${_this.toId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, vectorClock: ${_this.vectorClock}, hidden: ${_this.hidden}, collapsed: ${_this.collapsed}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $EntryLinkCopyWith<$Res>  {
  factory $EntryLinkCopyWith(EntryLink value, $Res Function(EntryLink) _then) = _$EntryLinkCopyWithImpl;
@useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$EntryLinkCopyWithImpl<$Res>
    implements $EntryLinkCopyWith<$Res> {
  _$EntryLinkCopyWithImpl(this._self, this._then);

  final EntryLink _self;
  final $Res Function(EntryLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [EntryLink].
extension EntryLinkPatterns on EntryLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BasicLink value)?  basic,TResult Function( RatingLink value)?  rating,TResult Function( ProjectLink value)?  project,TResult Function( BlocksLink value)?  blocks,TResult Function( FollowsUpLink value)?  followsUp,TResult Function( DuplicatesLink value)?  duplicates,TResult Function( FixesLink value)?  fixes,TResult Function( SupersedesLink value)?  supersedes,TResult Function( RelationshipLink value)?  relationship,TResult Function( CharterLink value)?  charter,TResult Function( GoalLink value)?  goal,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BasicLink() when basic != null:
return basic(_that);case RatingLink() when rating != null:
return rating(_that);case ProjectLink() when project != null:
return project(_that);case BlocksLink() when blocks != null:
return blocks(_that);case FollowsUpLink() when followsUp != null:
return followsUp(_that);case DuplicatesLink() when duplicates != null:
return duplicates(_that);case FixesLink() when fixes != null:
return fixes(_that);case SupersedesLink() when supersedes != null:
return supersedes(_that);case RelationshipLink() when relationship != null:
return relationship(_that);case CharterLink() when charter != null:
return charter(_that);case GoalLink() when goal != null:
return goal(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BasicLink value)  basic,required TResult Function( RatingLink value)  rating,required TResult Function( ProjectLink value)  project,required TResult Function( BlocksLink value)  blocks,required TResult Function( FollowsUpLink value)  followsUp,required TResult Function( DuplicatesLink value)  duplicates,required TResult Function( FixesLink value)  fixes,required TResult Function( SupersedesLink value)  supersedes,required TResult Function( RelationshipLink value)  relationship,required TResult Function( CharterLink value)  charter,required TResult Function( GoalLink value)  goal,}){
final _that = this;
switch (_that) {
case BasicLink():
return basic(_that);case RatingLink():
return rating(_that);case ProjectLink():
return project(_that);case BlocksLink():
return blocks(_that);case FollowsUpLink():
return followsUp(_that);case DuplicatesLink():
return duplicates(_that);case FixesLink():
return fixes(_that);case SupersedesLink():
return supersedes(_that);case RelationshipLink():
return relationship(_that);case CharterLink():
return charter(_that);case GoalLink():
return goal(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BasicLink value)?  basic,TResult? Function( RatingLink value)?  rating,TResult? Function( ProjectLink value)?  project,TResult? Function( BlocksLink value)?  blocks,TResult? Function( FollowsUpLink value)?  followsUp,TResult? Function( DuplicatesLink value)?  duplicates,TResult? Function( FixesLink value)?  fixes,TResult? Function( SupersedesLink value)?  supersedes,TResult? Function( RelationshipLink value)?  relationship,TResult? Function( CharterLink value)?  charter,TResult? Function( GoalLink value)?  goal,}){
final _that = this;
switch (_that) {
case BasicLink() when basic != null:
return basic(_that);case RatingLink() when rating != null:
return rating(_that);case ProjectLink() when project != null:
return project(_that);case BlocksLink() when blocks != null:
return blocks(_that);case FollowsUpLink() when followsUp != null:
return followsUp(_that);case DuplicatesLink() when duplicates != null:
return duplicates(_that);case FixesLink() when fixes != null:
return fixes(_that);case SupersedesLink() when supersedes != null:
return supersedes(_that);case RelationshipLink() when relationship != null:
return relationship(_that);case CharterLink() when charter != null:
return charter(_that);case GoalLink() when goal != null:
return goal(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  basic,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  rating,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  project,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  blocks,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  followsUp,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  duplicates,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  fixes,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  supersedes,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  relationship,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  charter,TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  goal,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BasicLink() when basic != null:
return basic(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case RatingLink() when rating != null:
return rating(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case ProjectLink() when project != null:
return project(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case BlocksLink() when blocks != null:
return blocks(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case FollowsUpLink() when followsUp != null:
return followsUp(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case DuplicatesLink() when duplicates != null:
return duplicates(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case FixesLink() when fixes != null:
return fixes(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case SupersedesLink() when supersedes != null:
return supersedes(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case RelationshipLink() when relationship != null:
return relationship(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case CharterLink() when charter != null:
return charter(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case GoalLink() when goal != null:
return goal(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  basic,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  rating,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  project,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  blocks,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  followsUp,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  duplicates,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  fixes,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  supersedes,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  relationship,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  charter,required TResult Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)  goal,}) {final _that = this;
switch (_that) {
case BasicLink():
return basic(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case RatingLink():
return rating(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case ProjectLink():
return project(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case BlocksLink():
return blocks(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case FollowsUpLink():
return followsUp(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case DuplicatesLink():
return duplicates(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case FixesLink():
return fixes(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case SupersedesLink():
return supersedes(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case RelationshipLink():
return relationship(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case CharterLink():
return charter(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case GoalLink():
return goal(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  basic,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  rating,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  project,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  blocks,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  followsUp,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  duplicates,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  fixes,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  supersedes,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  relationship,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  charter,TResult? Function( String id,  String fromId,  String toId,  DateTime createdAt,  DateTime updatedAt,  VectorClock? vectorClock,  bool? hidden,  bool? collapsed,  DateTime? deletedAt)?  goal,}) {final _that = this;
switch (_that) {
case BasicLink() when basic != null:
return basic(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case RatingLink() when rating != null:
return rating(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case ProjectLink() when project != null:
return project(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case BlocksLink() when blocks != null:
return blocks(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case FollowsUpLink() when followsUp != null:
return followsUp(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case DuplicatesLink() when duplicates != null:
return duplicates(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case FixesLink() when fixes != null:
return fixes(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case SupersedesLink() when supersedes != null:
return supersedes(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case RelationshipLink() when relationship != null:
return relationship(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case CharterLink() when charter != null:
return charter(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case GoalLink() when goal != null:
return goal(_that.id,_that.fromId,_that.toId,_that.createdAt,_that.updatedAt,_that.vectorClock,_that.hidden,_that.collapsed,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class BasicLink implements EntryLink {
  const BasicLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'basic';
  factory BasicLink.fromJson(Map<String, dynamic> json) => _$BasicLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BasicLinkCopyWith<BasicLink> get copyWith => _$BasicLinkCopyWithImpl<BasicLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BasicLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BasicLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.basic(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $BasicLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $BasicLinkCopyWith(BasicLink value, $Res Function(BasicLink) _then) = _$BasicLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$BasicLinkCopyWithImpl<$Res>
    implements $BasicLinkCopyWith<$Res> {
  _$BasicLinkCopyWithImpl(this._self, this._then);

  final BasicLink _self;
  final $Res Function(BasicLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(BasicLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class RatingLink implements EntryLink {
  const RatingLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'rating';
  factory RatingLink.fromJson(Map<String, dynamic> json) => _$RatingLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingLinkCopyWith<RatingLink> get copyWith => _$RatingLinkCopyWithImpl<RatingLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RatingLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.rating(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $RatingLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $RatingLinkCopyWith(RatingLink value, $Res Function(RatingLink) _then) = _$RatingLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$RatingLinkCopyWithImpl<$Res>
    implements $RatingLinkCopyWith<$Res> {
  _$RatingLinkCopyWithImpl(this._self, this._then);

  final RatingLink _self;
  final $Res Function(RatingLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(RatingLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ProjectLink implements EntryLink {
  const ProjectLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'project';
  factory ProjectLink.fromJson(Map<String, dynamic> json) => _$ProjectLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectLinkCopyWith<ProjectLink> get copyWith => _$ProjectLinkCopyWithImpl<ProjectLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.project(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $ProjectLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $ProjectLinkCopyWith(ProjectLink value, $Res Function(ProjectLink) _then) = _$ProjectLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$ProjectLinkCopyWithImpl<$Res>
    implements $ProjectLinkCopyWith<$Res> {
  _$ProjectLinkCopyWithImpl(this._self, this._then);

  final ProjectLink _self;
  final $Res Function(ProjectLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(ProjectLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class BlocksLink implements EntryLink {
  const BlocksLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'blocks';
  factory BlocksLink.fromJson(Map<String, dynamic> json) => _$BlocksLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlocksLinkCopyWith<BlocksLink> get copyWith => _$BlocksLinkCopyWithImpl<BlocksLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BlocksLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlocksLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.blocks(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $BlocksLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $BlocksLinkCopyWith(BlocksLink value, $Res Function(BlocksLink) _then) = _$BlocksLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$BlocksLinkCopyWithImpl<$Res>
    implements $BlocksLinkCopyWith<$Res> {
  _$BlocksLinkCopyWithImpl(this._self, this._then);

  final BlocksLink _self;
  final $Res Function(BlocksLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(BlocksLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class FollowsUpLink implements EntryLink {
  const FollowsUpLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'followsUp';
  factory FollowsUpLink.fromJson(Map<String, dynamic> json) => _$FollowsUpLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FollowsUpLinkCopyWith<FollowsUpLink> get copyWith => _$FollowsUpLinkCopyWithImpl<FollowsUpLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FollowsUpLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FollowsUpLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.followsUp(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $FollowsUpLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $FollowsUpLinkCopyWith(FollowsUpLink value, $Res Function(FollowsUpLink) _then) = _$FollowsUpLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$FollowsUpLinkCopyWithImpl<$Res>
    implements $FollowsUpLinkCopyWith<$Res> {
  _$FollowsUpLinkCopyWithImpl(this._self, this._then);

  final FollowsUpLink _self;
  final $Res Function(FollowsUpLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(FollowsUpLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DuplicatesLink implements EntryLink {
  const DuplicatesLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'duplicates';
  factory DuplicatesLink.fromJson(Map<String, dynamic> json) => _$DuplicatesLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuplicatesLinkCopyWith<DuplicatesLink> get copyWith => _$DuplicatesLinkCopyWithImpl<DuplicatesLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuplicatesLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicatesLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.duplicates(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DuplicatesLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $DuplicatesLinkCopyWith(DuplicatesLink value, $Res Function(DuplicatesLink) _then) = _$DuplicatesLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$DuplicatesLinkCopyWithImpl<$Res>
    implements $DuplicatesLinkCopyWith<$Res> {
  _$DuplicatesLinkCopyWithImpl(this._self, this._then);

  final DuplicatesLink _self;
  final $Res Function(DuplicatesLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(DuplicatesLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class FixesLink implements EntryLink {
  const FixesLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'fixes';
  factory FixesLink.fromJson(Map<String, dynamic> json) => _$FixesLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixesLinkCopyWith<FixesLink> get copyWith => _$FixesLinkCopyWithImpl<FixesLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixesLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FixesLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.fixes(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $FixesLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $FixesLinkCopyWith(FixesLink value, $Res Function(FixesLink) _then) = _$FixesLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$FixesLinkCopyWithImpl<$Res>
    implements $FixesLinkCopyWith<$Res> {
  _$FixesLinkCopyWithImpl(this._self, this._then);

  final FixesLink _self;
  final $Res Function(FixesLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(FixesLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SupersedesLink implements EntryLink {
  const SupersedesLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'supersedes';
  factory SupersedesLink.fromJson(Map<String, dynamic> json) => _$SupersedesLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupersedesLinkCopyWith<SupersedesLink> get copyWith => _$SupersedesLinkCopyWithImpl<SupersedesLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupersedesLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SupersedesLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.supersedes(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $SupersedesLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $SupersedesLinkCopyWith(SupersedesLink value, $Res Function(SupersedesLink) _then) = _$SupersedesLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$SupersedesLinkCopyWithImpl<$Res>
    implements $SupersedesLinkCopyWith<$Res> {
  _$SupersedesLinkCopyWithImpl(this._self, this._then);

  final SupersedesLink _self;
  final $Res Function(SupersedesLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(SupersedesLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class RelationshipLink implements EntryLink {
  const RelationshipLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'relationship';
  factory RelationshipLink.fromJson(Map<String, dynamic> json) => _$RelationshipLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RelationshipLinkCopyWith<RelationshipLink> get copyWith => _$RelationshipLinkCopyWithImpl<RelationshipLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RelationshipLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RelationshipLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.relationship(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $RelationshipLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $RelationshipLinkCopyWith(RelationshipLink value, $Res Function(RelationshipLink) _then) = _$RelationshipLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$RelationshipLinkCopyWithImpl<$Res>
    implements $RelationshipLinkCopyWith<$Res> {
  _$RelationshipLinkCopyWithImpl(this._self, this._then);

  final RelationshipLink _self;
  final $Res Function(RelationshipLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(RelationshipLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class CharterLink implements EntryLink {
  const CharterLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'charter';
  factory CharterLink.fromJson(Map<String, dynamic> json) => _$CharterLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharterLinkCopyWith<CharterLink> get copyWith => _$CharterLinkCopyWithImpl<CharterLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CharterLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CharterLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.charter(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $CharterLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $CharterLinkCopyWith(CharterLink value, $Res Function(CharterLink) _then) = _$CharterLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$CharterLinkCopyWithImpl<$Res>
    implements $CharterLinkCopyWith<$Res> {
  _$CharterLinkCopyWithImpl(this._self, this._then);

  final CharterLink _self;
  final $Res Function(CharterLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(CharterLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class GoalLink implements EntryLink {
  const GoalLink({required this.id, required this.fromId, required this.toId, required this.createdAt, required this.updatedAt, required this.vectorClock, this.hidden, this.collapsed, this.deletedAt,  String? $type}): $type = $type ?? 'goal';
  factory GoalLink.fromJson(Map<String, dynamic> json) => _$GoalLinkFromJson(json);

@override final  String id;
@override final  String fromId;
@override final  String toId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  VectorClock? vectorClock;
@override final  bool? hidden;
@override final  bool? collapsed;
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalLinkCopyWith<GoalLink> get copyWith => _$GoalLinkCopyWithImpl<GoalLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalLink&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.vectorClock, vectorClock) || other.vectorClock == vectorClock)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.collapsed, collapsed) || other.collapsed == collapsed)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,toId,createdAt,updatedAt,vectorClock,hidden,collapsed,deletedAt);
}

@override
String toString() {
    return 'EntryLink.goal(id: $id, fromId: $fromId, toId: $toId, createdAt: $createdAt, updatedAt: $updatedAt, vectorClock: $vectorClock, hidden: $hidden, collapsed: $collapsed, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $GoalLinkCopyWith<$Res> implements $EntryLinkCopyWith<$Res> {
  factory $GoalLinkCopyWith(GoalLink value, $Res Function(GoalLink) _then) = _$GoalLinkCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String toId, DateTime createdAt, DateTime updatedAt, VectorClock? vectorClock, bool? hidden, bool? collapsed, DateTime? deletedAt
});




}
/// @nodoc
class _$GoalLinkCopyWithImpl<$Res>
    implements $GoalLinkCopyWith<$Res> {
  _$GoalLinkCopyWithImpl(this._self, this._then);

  final GoalLink _self;
  final $Res Function(GoalLink) _then;

/// Create a copy of EntryLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? toId = null,Object? createdAt = null,Object? updatedAt = null,Object? vectorClock = freezed,Object? hidden = freezed,Object? collapsed = freezed,Object? deletedAt = freezed,}) {
  return _then(GoalLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,vectorClock: freezed == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as VectorClock?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool?,collapsed: freezed == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as bool?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
