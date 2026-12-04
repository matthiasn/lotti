// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habits_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitsState {

 List<HabitDefinition> get habitDefinitions; List<HabitDefinition> get openHabits; List<HabitDefinition> get openNow; List<HabitDefinition> get pendingLater; List<HabitDefinition> get completed; List<HabitCompletionRecord> get habitCompletions; Set<String> get completedToday; Set<String> get successfulToday; Set<String> get selectedCategoryIds; List<String> get days; Map<String, Set<String>> get successfulByDay; Map<String, Set<String>> get skippedByDay; Map<String, Set<String>> get failedByDay; Map<String, Set<String>> get allByDay; int get successPercentage; int get skippedPercentage; int get failedPercentage; String get selectedInfoYmd; int get shortStreakCount; int get longStreakCount; int get timeSpanDays; double get minY; bool get zeroBased; bool get showTimeSpan; bool get showSearch; String get searchString; HabitDisplayFilter get displayFilter;/// Habits whose latest completion today was written by the
/// auto-completion engine, with the reason it recorded — what the row's
/// "auto" pill and caption show.
 Map<String, String?> get autoCompletedToday; List<HabitDefinition> get openNowAll; List<HabitDefinition> get pendingLaterAll; List<HabitDefinition> get completedAll;
/// Create a copy of HabitsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitsStateCopyWith<HabitsState> get copyWith => _$HabitsStateCopyWithImpl<HabitsState>(this as HabitsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HabitsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitsState&&const DeepCollectionEquality().equals(other.habitDefinitions, _this.habitDefinitions)&&const DeepCollectionEquality().equals(other.openHabits, _this.openHabits)&&const DeepCollectionEquality().equals(other.openNow, _this.openNow)&&const DeepCollectionEquality().equals(other.pendingLater, _this.pendingLater)&&const DeepCollectionEquality().equals(other.completed, _this.completed)&&const DeepCollectionEquality().equals(other.habitCompletions, _this.habitCompletions)&&const DeepCollectionEquality().equals(other.completedToday, _this.completedToday)&&const DeepCollectionEquality().equals(other.successfulToday, _this.successfulToday)&&const DeepCollectionEquality().equals(other.selectedCategoryIds, _this.selectedCategoryIds)&&const DeepCollectionEquality().equals(other.days, _this.days)&&const DeepCollectionEquality().equals(other.successfulByDay, _this.successfulByDay)&&const DeepCollectionEquality().equals(other.skippedByDay, _this.skippedByDay)&&const DeepCollectionEquality().equals(other.failedByDay, _this.failedByDay)&&const DeepCollectionEquality().equals(other.allByDay, _this.allByDay)&&(identical(other.successPercentage, _this.successPercentage) || other.successPercentage == _this.successPercentage)&&(identical(other.skippedPercentage, _this.skippedPercentage) || other.skippedPercentage == _this.skippedPercentage)&&(identical(other.failedPercentage, _this.failedPercentage) || other.failedPercentage == _this.failedPercentage)&&(identical(other.selectedInfoYmd, _this.selectedInfoYmd) || other.selectedInfoYmd == _this.selectedInfoYmd)&&(identical(other.shortStreakCount, _this.shortStreakCount) || other.shortStreakCount == _this.shortStreakCount)&&(identical(other.longStreakCount, _this.longStreakCount) || other.longStreakCount == _this.longStreakCount)&&(identical(other.timeSpanDays, _this.timeSpanDays) || other.timeSpanDays == _this.timeSpanDays)&&(identical(other.minY, _this.minY) || other.minY == _this.minY)&&(identical(other.zeroBased, _this.zeroBased) || other.zeroBased == _this.zeroBased)&&(identical(other.showTimeSpan, _this.showTimeSpan) || other.showTimeSpan == _this.showTimeSpan)&&(identical(other.showSearch, _this.showSearch) || other.showSearch == _this.showSearch)&&(identical(other.searchString, _this.searchString) || other.searchString == _this.searchString)&&(identical(other.displayFilter, _this.displayFilter) || other.displayFilter == _this.displayFilter)&&const DeepCollectionEquality().equals(other.autoCompletedToday, _this.autoCompletedToday)&&const DeepCollectionEquality().equals(other.openNowAll, _this.openNowAll)&&const DeepCollectionEquality().equals(other.pendingLaterAll, _this.pendingLaterAll)&&const DeepCollectionEquality().equals(other.completedAll, _this.completedAll));
}


@override
int get hashCode {
  final _this = this as HabitsState;
  return Object.hashAll([runtimeType,const DeepCollectionEquality().hash(_this.habitDefinitions),const DeepCollectionEquality().hash(_this.openHabits),const DeepCollectionEquality().hash(_this.openNow),const DeepCollectionEquality().hash(_this.pendingLater),const DeepCollectionEquality().hash(_this.completed),const DeepCollectionEquality().hash(_this.habitCompletions),const DeepCollectionEquality().hash(_this.completedToday),const DeepCollectionEquality().hash(_this.successfulToday),const DeepCollectionEquality().hash(_this.selectedCategoryIds),const DeepCollectionEquality().hash(_this.days),const DeepCollectionEquality().hash(_this.successfulByDay),const DeepCollectionEquality().hash(_this.skippedByDay),const DeepCollectionEquality().hash(_this.failedByDay),const DeepCollectionEquality().hash(_this.allByDay),_this.successPercentage,_this.skippedPercentage,_this.failedPercentage,_this.selectedInfoYmd,_this.shortStreakCount,_this.longStreakCount,_this.timeSpanDays,_this.minY,_this.zeroBased,_this.showTimeSpan,_this.showSearch,_this.searchString,_this.displayFilter,const DeepCollectionEquality().hash(_this.autoCompletedToday),const DeepCollectionEquality().hash(_this.openNowAll),const DeepCollectionEquality().hash(_this.pendingLaterAll),const DeepCollectionEquality().hash(_this.completedAll)]);
}

@override
String toString() {
  final _this = this as HabitsState;
  return 'HabitsState(habitDefinitions: ${_this.habitDefinitions}, openHabits: ${_this.openHabits}, openNow: ${_this.openNow}, pendingLater: ${_this.pendingLater}, completed: ${_this.completed}, habitCompletions: ${_this.habitCompletions}, completedToday: ${_this.completedToday}, successfulToday: ${_this.successfulToday}, selectedCategoryIds: ${_this.selectedCategoryIds}, days: ${_this.days}, successfulByDay: ${_this.successfulByDay}, skippedByDay: ${_this.skippedByDay}, failedByDay: ${_this.failedByDay}, allByDay: ${_this.allByDay}, successPercentage: ${_this.successPercentage}, skippedPercentage: ${_this.skippedPercentage}, failedPercentage: ${_this.failedPercentage}, selectedInfoYmd: ${_this.selectedInfoYmd}, shortStreakCount: ${_this.shortStreakCount}, longStreakCount: ${_this.longStreakCount}, timeSpanDays: ${_this.timeSpanDays}, minY: ${_this.minY}, zeroBased: ${_this.zeroBased}, showTimeSpan: ${_this.showTimeSpan}, showSearch: ${_this.showSearch}, searchString: ${_this.searchString}, displayFilter: ${_this.displayFilter}, autoCompletedToday: ${_this.autoCompletedToday}, openNowAll: ${_this.openNowAll}, pendingLaterAll: ${_this.pendingLaterAll}, completedAll: ${_this.completedAll})';
}


}

/// @nodoc
abstract mixin class $HabitsStateCopyWith<$Res>  {
  factory $HabitsStateCopyWith(HabitsState value, $Res Function(HabitsState) _then) = _$HabitsStateCopyWithImpl;
@useResult
$Res call({
 List<HabitDefinition> habitDefinitions, List<HabitDefinition> openHabits, List<HabitDefinition> openNow, List<HabitDefinition> pendingLater, List<HabitDefinition> completed, List<HabitCompletionRecord> habitCompletions, Set<String> completedToday, Set<String> successfulToday, Set<String> selectedCategoryIds, List<String> days, Map<String, Set<String>> successfulByDay, Map<String, Set<String>> skippedByDay, Map<String, Set<String>> failedByDay, Map<String, Set<String>> allByDay, int successPercentage, int skippedPercentage, int failedPercentage, String selectedInfoYmd, int shortStreakCount, int longStreakCount, int timeSpanDays, double minY, bool zeroBased, bool showTimeSpan, bool showSearch, String searchString, HabitDisplayFilter displayFilter, Map<String, String?> autoCompletedToday, List<HabitDefinition> openNowAll, List<HabitDefinition> pendingLaterAll, List<HabitDefinition> completedAll
});




}
/// @nodoc
class _$HabitsStateCopyWithImpl<$Res>
    implements $HabitsStateCopyWith<$Res> {
  _$HabitsStateCopyWithImpl(this._self, this._then);

  final HabitsState _self;
  final $Res Function(HabitsState) _then;

/// Create a copy of HabitsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? habitDefinitions = null,Object? openHabits = null,Object? openNow = null,Object? pendingLater = null,Object? completed = null,Object? habitCompletions = null,Object? completedToday = null,Object? successfulToday = null,Object? selectedCategoryIds = null,Object? days = null,Object? successfulByDay = null,Object? skippedByDay = null,Object? failedByDay = null,Object? allByDay = null,Object? successPercentage = null,Object? skippedPercentage = null,Object? failedPercentage = null,Object? selectedInfoYmd = null,Object? shortStreakCount = null,Object? longStreakCount = null,Object? timeSpanDays = null,Object? minY = null,Object? zeroBased = null,Object? showTimeSpan = null,Object? showSearch = null,Object? searchString = null,Object? displayFilter = null,Object? autoCompletedToday = null,Object? openNowAll = null,Object? pendingLaterAll = null,Object? completedAll = null,}) {
  return _then(HabitsState(
habitDefinitions: null == habitDefinitions ? _self.habitDefinitions : habitDefinitions // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,openHabits: null == openHabits ? _self.openHabits : openHabits // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,pendingLater: null == pendingLater ? _self.pendingLater : pendingLater // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,habitCompletions: null == habitCompletions ? _self.habitCompletions : habitCompletions // ignore: cast_nullable_to_non_nullable
as List<HabitCompletionRecord>,completedToday: null == completedToday ? _self.completedToday : completedToday // ignore: cast_nullable_to_non_nullable
as Set<String>,successfulToday: null == successfulToday ? _self.successfulToday : successfulToday // ignore: cast_nullable_to_non_nullable
as Set<String>,selectedCategoryIds: null == selectedCategoryIds ? _self.selectedCategoryIds : selectedCategoryIds // ignore: cast_nullable_to_non_nullable
as Set<String>,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<String>,successfulByDay: null == successfulByDay ? _self.successfulByDay : successfulByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,skippedByDay: null == skippedByDay ? _self.skippedByDay : skippedByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,failedByDay: null == failedByDay ? _self.failedByDay : failedByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,allByDay: null == allByDay ? _self.allByDay : allByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,successPercentage: null == successPercentage ? _self.successPercentage : successPercentage // ignore: cast_nullable_to_non_nullable
as int,skippedPercentage: null == skippedPercentage ? _self.skippedPercentage : skippedPercentage // ignore: cast_nullable_to_non_nullable
as int,failedPercentage: null == failedPercentage ? _self.failedPercentage : failedPercentage // ignore: cast_nullable_to_non_nullable
as int,selectedInfoYmd: null == selectedInfoYmd ? _self.selectedInfoYmd : selectedInfoYmd // ignore: cast_nullable_to_non_nullable
as String,shortStreakCount: null == shortStreakCount ? _self.shortStreakCount : shortStreakCount // ignore: cast_nullable_to_non_nullable
as int,longStreakCount: null == longStreakCount ? _self.longStreakCount : longStreakCount // ignore: cast_nullable_to_non_nullable
as int,timeSpanDays: null == timeSpanDays ? _self.timeSpanDays : timeSpanDays // ignore: cast_nullable_to_non_nullable
as int,minY: null == minY ? _self.minY : minY // ignore: cast_nullable_to_non_nullable
as double,zeroBased: null == zeroBased ? _self.zeroBased : zeroBased // ignore: cast_nullable_to_non_nullable
as bool,showTimeSpan: null == showTimeSpan ? _self.showTimeSpan : showTimeSpan // ignore: cast_nullable_to_non_nullable
as bool,showSearch: null == showSearch ? _self.showSearch : showSearch // ignore: cast_nullable_to_non_nullable
as bool,searchString: null == searchString ? _self.searchString : searchString // ignore: cast_nullable_to_non_nullable
as String,displayFilter: null == displayFilter ? _self.displayFilter : displayFilter // ignore: cast_nullable_to_non_nullable
as HabitDisplayFilter,autoCompletedToday: null == autoCompletedToday ? _self.autoCompletedToday : autoCompletedToday // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,openNowAll: null == openNowAll ? _self.openNowAll : openNowAll // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,pendingLaterAll: null == pendingLaterAll ? _self.pendingLaterAll : pendingLaterAll // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,completedAll: null == completedAll ? _self.completedAll : completedAll // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,
  ));
}

}


/// Adds pattern-matching-related methods to [HabitsState].
extension HabitsStatePatterns on HabitsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitsState value)  $default,){
final _that = this;
switch (_that) {
case _HabitsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitsState value)?  $default,){
final _that = this;
switch (_that) {
case _HabitsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<HabitDefinition> habitDefinitions,  List<HabitDefinition> openHabits,  List<HabitDefinition> openNow,  List<HabitDefinition> pendingLater,  List<HabitDefinition> completed,  List<HabitCompletionRecord> habitCompletions,  Set<String> completedToday,  Set<String> successfulToday,  Set<String> selectedCategoryIds,  List<String> days,  Map<String, Set<String>> successfulByDay,  Map<String, Set<String>> skippedByDay,  Map<String, Set<String>> failedByDay,  Map<String, Set<String>> allByDay,  int successPercentage,  int skippedPercentage,  int failedPercentage,  String selectedInfoYmd,  int shortStreakCount,  int longStreakCount,  int timeSpanDays,  double minY,  bool zeroBased,  bool showTimeSpan,  bool showSearch,  String searchString,  HabitDisplayFilter displayFilter,  Map<String, String?> autoCompletedToday,  List<HabitDefinition> openNowAll,  List<HabitDefinition> pendingLaterAll,  List<HabitDefinition> completedAll)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitsState() when $default != null:
return $default(_that.habitDefinitions,_that.openHabits,_that.openNow,_that.pendingLater,_that.completed,_that.habitCompletions,_that.completedToday,_that.successfulToday,_that.selectedCategoryIds,_that.days,_that.successfulByDay,_that.skippedByDay,_that.failedByDay,_that.allByDay,_that.successPercentage,_that.skippedPercentage,_that.failedPercentage,_that.selectedInfoYmd,_that.shortStreakCount,_that.longStreakCount,_that.timeSpanDays,_that.minY,_that.zeroBased,_that.showTimeSpan,_that.showSearch,_that.searchString,_that.displayFilter,_that.autoCompletedToday,_that.openNowAll,_that.pendingLaterAll,_that.completedAll);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<HabitDefinition> habitDefinitions,  List<HabitDefinition> openHabits,  List<HabitDefinition> openNow,  List<HabitDefinition> pendingLater,  List<HabitDefinition> completed,  List<HabitCompletionRecord> habitCompletions,  Set<String> completedToday,  Set<String> successfulToday,  Set<String> selectedCategoryIds,  List<String> days,  Map<String, Set<String>> successfulByDay,  Map<String, Set<String>> skippedByDay,  Map<String, Set<String>> failedByDay,  Map<String, Set<String>> allByDay,  int successPercentage,  int skippedPercentage,  int failedPercentage,  String selectedInfoYmd,  int shortStreakCount,  int longStreakCount,  int timeSpanDays,  double minY,  bool zeroBased,  bool showTimeSpan,  bool showSearch,  String searchString,  HabitDisplayFilter displayFilter,  Map<String, String?> autoCompletedToday,  List<HabitDefinition> openNowAll,  List<HabitDefinition> pendingLaterAll,  List<HabitDefinition> completedAll)  $default,) {final _that = this;
switch (_that) {
case _HabitsState():
return $default(_that.habitDefinitions,_that.openHabits,_that.openNow,_that.pendingLater,_that.completed,_that.habitCompletions,_that.completedToday,_that.successfulToday,_that.selectedCategoryIds,_that.days,_that.successfulByDay,_that.skippedByDay,_that.failedByDay,_that.allByDay,_that.successPercentage,_that.skippedPercentage,_that.failedPercentage,_that.selectedInfoYmd,_that.shortStreakCount,_that.longStreakCount,_that.timeSpanDays,_that.minY,_that.zeroBased,_that.showTimeSpan,_that.showSearch,_that.searchString,_that.displayFilter,_that.autoCompletedToday,_that.openNowAll,_that.pendingLaterAll,_that.completedAll);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<HabitDefinition> habitDefinitions,  List<HabitDefinition> openHabits,  List<HabitDefinition> openNow,  List<HabitDefinition> pendingLater,  List<HabitDefinition> completed,  List<HabitCompletionRecord> habitCompletions,  Set<String> completedToday,  Set<String> successfulToday,  Set<String> selectedCategoryIds,  List<String> days,  Map<String, Set<String>> successfulByDay,  Map<String, Set<String>> skippedByDay,  Map<String, Set<String>> failedByDay,  Map<String, Set<String>> allByDay,  int successPercentage,  int skippedPercentage,  int failedPercentage,  String selectedInfoYmd,  int shortStreakCount,  int longStreakCount,  int timeSpanDays,  double minY,  bool zeroBased,  bool showTimeSpan,  bool showSearch,  String searchString,  HabitDisplayFilter displayFilter,  Map<String, String?> autoCompletedToday,  List<HabitDefinition> openNowAll,  List<HabitDefinition> pendingLaterAll,  List<HabitDefinition> completedAll)?  $default,) {final _that = this;
switch (_that) {
case _HabitsState() when $default != null:
return $default(_that.habitDefinitions,_that.openHabits,_that.openNow,_that.pendingLater,_that.completed,_that.habitCompletions,_that.completedToday,_that.successfulToday,_that.selectedCategoryIds,_that.days,_that.successfulByDay,_that.skippedByDay,_that.failedByDay,_that.allByDay,_that.successPercentage,_that.skippedPercentage,_that.failedPercentage,_that.selectedInfoYmd,_that.shortStreakCount,_that.longStreakCount,_that.timeSpanDays,_that.minY,_that.zeroBased,_that.showTimeSpan,_that.showSearch,_that.searchString,_that.displayFilter,_that.autoCompletedToday,_that.openNowAll,_that.pendingLaterAll,_that.completedAll);case _:
  return null;

}
}

}

/// @nodoc


class _HabitsState implements HabitsState {
  const _HabitsState({required  List<HabitDefinition> habitDefinitions, required  List<HabitDefinition> openHabits, required  List<HabitDefinition> openNow, required  List<HabitDefinition> pendingLater, required  List<HabitDefinition> completed, required  List<HabitCompletionRecord> habitCompletions, required  Set<String> completedToday, required  Set<String> successfulToday, required  Set<String> selectedCategoryIds, required  List<String> days, required  Map<String, Set<String>> successfulByDay, required  Map<String, Set<String>> skippedByDay, required  Map<String, Set<String>> failedByDay, required  Map<String, Set<String>> allByDay, required this.successPercentage, required this.skippedPercentage, required this.failedPercentage, required this.selectedInfoYmd, required this.shortStreakCount, required this.longStreakCount, required this.timeSpanDays, required this.minY, required this.zeroBased, required this.showTimeSpan, required this.showSearch, required this.searchString, required this.displayFilter,  Map<String, String?> autoCompletedToday = const <String, String?>{},  List<HabitDefinition> openNowAll = const <HabitDefinition>[],  List<HabitDefinition> pendingLaterAll = const <HabitDefinition>[],  List<HabitDefinition> completedAll = const <HabitDefinition>[]}): _habitDefinitions = habitDefinitions,_openHabits = openHabits,_openNow = openNow,_pendingLater = pendingLater,_completed = completed,_habitCompletions = habitCompletions,_completedToday = completedToday,_successfulToday = successfulToday,_selectedCategoryIds = selectedCategoryIds,_days = days,_successfulByDay = successfulByDay,_skippedByDay = skippedByDay,_failedByDay = failedByDay,_allByDay = allByDay,_autoCompletedToday = autoCompletedToday,_openNowAll = openNowAll,_pendingLaterAll = pendingLaterAll,_completedAll = completedAll;
  

 final  List<HabitDefinition> _habitDefinitions;
@override List<HabitDefinition> get habitDefinitions {
  if (_habitDefinitions is EqualUnmodifiableListView) return _habitDefinitions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_habitDefinitions);
}

 final  List<HabitDefinition> _openHabits;
@override List<HabitDefinition> get openHabits {
  if (_openHabits is EqualUnmodifiableListView) return _openHabits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_openHabits);
}

 final  List<HabitDefinition> _openNow;
@override List<HabitDefinition> get openNow {
  if (_openNow is EqualUnmodifiableListView) return _openNow;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_openNow);
}

 final  List<HabitDefinition> _pendingLater;
@override List<HabitDefinition> get pendingLater {
  if (_pendingLater is EqualUnmodifiableListView) return _pendingLater;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingLater);
}

 final  List<HabitDefinition> _completed;
@override List<HabitDefinition> get completed {
  if (_completed is EqualUnmodifiableListView) return _completed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_completed);
}

 final  List<HabitCompletionRecord> _habitCompletions;
@override List<HabitCompletionRecord> get habitCompletions {
  if (_habitCompletions is EqualUnmodifiableListView) return _habitCompletions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_habitCompletions);
}

 final  Set<String> _completedToday;
@override Set<String> get completedToday {
  if (_completedToday is EqualUnmodifiableSetView) return _completedToday;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_completedToday);
}

 final  Set<String> _successfulToday;
@override Set<String> get successfulToday {
  if (_successfulToday is EqualUnmodifiableSetView) return _successfulToday;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_successfulToday);
}

 final  Set<String> _selectedCategoryIds;
@override Set<String> get selectedCategoryIds {
  if (_selectedCategoryIds is EqualUnmodifiableSetView) return _selectedCategoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedCategoryIds);
}

 final  List<String> _days;
@override List<String> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

 final  Map<String, Set<String>> _successfulByDay;
@override Map<String, Set<String>> get successfulByDay {
  if (_successfulByDay is EqualUnmodifiableMapView) return _successfulByDay;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_successfulByDay);
}

 final  Map<String, Set<String>> _skippedByDay;
@override Map<String, Set<String>> get skippedByDay {
  if (_skippedByDay is EqualUnmodifiableMapView) return _skippedByDay;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_skippedByDay);
}

 final  Map<String, Set<String>> _failedByDay;
@override Map<String, Set<String>> get failedByDay {
  if (_failedByDay is EqualUnmodifiableMapView) return _failedByDay;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_failedByDay);
}

 final  Map<String, Set<String>> _allByDay;
@override Map<String, Set<String>> get allByDay {
  if (_allByDay is EqualUnmodifiableMapView) return _allByDay;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_allByDay);
}

@override final  int successPercentage;
@override final  int skippedPercentage;
@override final  int failedPercentage;
@override final  String selectedInfoYmd;
@override final  int shortStreakCount;
@override final  int longStreakCount;
@override final  int timeSpanDays;
@override final  double minY;
@override final  bool zeroBased;
@override final  bool showTimeSpan;
@override final  bool showSearch;
@override final  String searchString;
@override final  HabitDisplayFilter displayFilter;
/// Habits whose latest completion today was written by the
/// auto-completion engine, with the reason it recorded — what the row's
/// "auto" pill and caption show.
 final  Map<String, String?> _autoCompletedToday;
/// Habits whose latest completion today was written by the
/// auto-completion engine, with the reason it recorded — what the row's
/// "auto" pill and caption show.
@override@JsonKey() Map<String, String?> get autoCompletedToday {
  if (_autoCompletedToday is EqualUnmodifiableMapView) return _autoCompletedToday;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_autoCompletedToday);
}

 final  List<HabitDefinition> _openNowAll;
@override@JsonKey() List<HabitDefinition> get openNowAll {
  if (_openNowAll is EqualUnmodifiableListView) return _openNowAll;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_openNowAll);
}

 final  List<HabitDefinition> _pendingLaterAll;
@override@JsonKey() List<HabitDefinition> get pendingLaterAll {
  if (_pendingLaterAll is EqualUnmodifiableListView) return _pendingLaterAll;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingLaterAll);
}

 final  List<HabitDefinition> _completedAll;
@override@JsonKey() List<HabitDefinition> get completedAll {
  if (_completedAll is EqualUnmodifiableListView) return _completedAll;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_completedAll);
}


/// Create a copy of HabitsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitsStateCopyWith<_HabitsState> get copyWith => __$HabitsStateCopyWithImpl<_HabitsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitsState&&const DeepCollectionEquality().equals(other.habitDefinitions, _habitDefinitions)&&const DeepCollectionEquality().equals(other.openHabits, _openHabits)&&const DeepCollectionEquality().equals(other.openNow, _openNow)&&const DeepCollectionEquality().equals(other.pendingLater, _pendingLater)&&const DeepCollectionEquality().equals(other.completed, _completed)&&const DeepCollectionEquality().equals(other.habitCompletions, _habitCompletions)&&const DeepCollectionEquality().equals(other.completedToday, _completedToday)&&const DeepCollectionEquality().equals(other.successfulToday, _successfulToday)&&const DeepCollectionEquality().equals(other.selectedCategoryIds, _selectedCategoryIds)&&const DeepCollectionEquality().equals(other.days, _days)&&const DeepCollectionEquality().equals(other.successfulByDay, _successfulByDay)&&const DeepCollectionEquality().equals(other.skippedByDay, _skippedByDay)&&const DeepCollectionEquality().equals(other.failedByDay, _failedByDay)&&const DeepCollectionEquality().equals(other.allByDay, _allByDay)&&(identical(other.successPercentage, successPercentage) || other.successPercentage == successPercentage)&&(identical(other.skippedPercentage, skippedPercentage) || other.skippedPercentage == skippedPercentage)&&(identical(other.failedPercentage, failedPercentage) || other.failedPercentage == failedPercentage)&&(identical(other.selectedInfoYmd, selectedInfoYmd) || other.selectedInfoYmd == selectedInfoYmd)&&(identical(other.shortStreakCount, shortStreakCount) || other.shortStreakCount == shortStreakCount)&&(identical(other.longStreakCount, longStreakCount) || other.longStreakCount == longStreakCount)&&(identical(other.timeSpanDays, timeSpanDays) || other.timeSpanDays == timeSpanDays)&&(identical(other.minY, minY) || other.minY == minY)&&(identical(other.zeroBased, zeroBased) || other.zeroBased == zeroBased)&&(identical(other.showTimeSpan, showTimeSpan) || other.showTimeSpan == showTimeSpan)&&(identical(other.showSearch, showSearch) || other.showSearch == showSearch)&&(identical(other.searchString, searchString) || other.searchString == searchString)&&(identical(other.displayFilter, displayFilter) || other.displayFilter == displayFilter)&&const DeepCollectionEquality().equals(other.autoCompletedToday, _autoCompletedToday)&&const DeepCollectionEquality().equals(other.openNowAll, _openNowAll)&&const DeepCollectionEquality().equals(other.pendingLaterAll, _pendingLaterAll)&&const DeepCollectionEquality().equals(other.completedAll, _completedAll));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,const DeepCollectionEquality().hash(_habitDefinitions),const DeepCollectionEquality().hash(_openHabits),const DeepCollectionEquality().hash(_openNow),const DeepCollectionEquality().hash(_pendingLater),const DeepCollectionEquality().hash(_completed),const DeepCollectionEquality().hash(_habitCompletions),const DeepCollectionEquality().hash(_completedToday),const DeepCollectionEquality().hash(_successfulToday),const DeepCollectionEquality().hash(_selectedCategoryIds),const DeepCollectionEquality().hash(_days),const DeepCollectionEquality().hash(_successfulByDay),const DeepCollectionEquality().hash(_skippedByDay),const DeepCollectionEquality().hash(_failedByDay),const DeepCollectionEquality().hash(_allByDay),successPercentage,skippedPercentage,failedPercentage,selectedInfoYmd,shortStreakCount,longStreakCount,timeSpanDays,minY,zeroBased,showTimeSpan,showSearch,searchString,displayFilter,const DeepCollectionEquality().hash(_autoCompletedToday),const DeepCollectionEquality().hash(_openNowAll),const DeepCollectionEquality().hash(_pendingLaterAll),const DeepCollectionEquality().hash(_completedAll)]);
}

@override
String toString() {
    return 'HabitsState(habitDefinitions: $habitDefinitions, openHabits: $openHabits, openNow: $openNow, pendingLater: $pendingLater, completed: $completed, habitCompletions: $habitCompletions, completedToday: $completedToday, successfulToday: $successfulToday, selectedCategoryIds: $selectedCategoryIds, days: $days, successfulByDay: $successfulByDay, skippedByDay: $skippedByDay, failedByDay: $failedByDay, allByDay: $allByDay, successPercentage: $successPercentage, skippedPercentage: $skippedPercentage, failedPercentage: $failedPercentage, selectedInfoYmd: $selectedInfoYmd, shortStreakCount: $shortStreakCount, longStreakCount: $longStreakCount, timeSpanDays: $timeSpanDays, minY: $minY, zeroBased: $zeroBased, showTimeSpan: $showTimeSpan, showSearch: $showSearch, searchString: $searchString, displayFilter: $displayFilter, autoCompletedToday: $autoCompletedToday, openNowAll: $openNowAll, pendingLaterAll: $pendingLaterAll, completedAll: $completedAll)';
}


}

/// @nodoc
abstract mixin class _$HabitsStateCopyWith<$Res> implements $HabitsStateCopyWith<$Res> {
  factory _$HabitsStateCopyWith(_HabitsState value, $Res Function(_HabitsState) _then) = __$HabitsStateCopyWithImpl;
@override @useResult
$Res call({
 List<HabitDefinition> habitDefinitions, List<HabitDefinition> openHabits, List<HabitDefinition> openNow, List<HabitDefinition> pendingLater, List<HabitDefinition> completed, List<HabitCompletionRecord> habitCompletions, Set<String> completedToday, Set<String> successfulToday, Set<String> selectedCategoryIds, List<String> days, Map<String, Set<String>> successfulByDay, Map<String, Set<String>> skippedByDay, Map<String, Set<String>> failedByDay, Map<String, Set<String>> allByDay, int successPercentage, int skippedPercentage, int failedPercentage, String selectedInfoYmd, int shortStreakCount, int longStreakCount, int timeSpanDays, double minY, bool zeroBased, bool showTimeSpan, bool showSearch, String searchString, HabitDisplayFilter displayFilter, Map<String, String?> autoCompletedToday, List<HabitDefinition> openNowAll, List<HabitDefinition> pendingLaterAll, List<HabitDefinition> completedAll
});




}
/// @nodoc
class __$HabitsStateCopyWithImpl<$Res>
    implements _$HabitsStateCopyWith<$Res> {
  __$HabitsStateCopyWithImpl(this._self, this._then);

  final _HabitsState _self;
  final $Res Function(_HabitsState) _then;

/// Create a copy of HabitsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? habitDefinitions = null,Object? openHabits = null,Object? openNow = null,Object? pendingLater = null,Object? completed = null,Object? habitCompletions = null,Object? completedToday = null,Object? successfulToday = null,Object? selectedCategoryIds = null,Object? days = null,Object? successfulByDay = null,Object? skippedByDay = null,Object? failedByDay = null,Object? allByDay = null,Object? successPercentage = null,Object? skippedPercentage = null,Object? failedPercentage = null,Object? selectedInfoYmd = null,Object? shortStreakCount = null,Object? longStreakCount = null,Object? timeSpanDays = null,Object? minY = null,Object? zeroBased = null,Object? showTimeSpan = null,Object? showSearch = null,Object? searchString = null,Object? displayFilter = null,Object? autoCompletedToday = null,Object? openNowAll = null,Object? pendingLaterAll = null,Object? completedAll = null,}) {
  return _then(_HabitsState(
habitDefinitions: null == habitDefinitions ? _self._habitDefinitions : habitDefinitions // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,openHabits: null == openHabits ? _self._openHabits : openHabits // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,openNow: null == openNow ? _self._openNow : openNow // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,pendingLater: null == pendingLater ? _self._pendingLater : pendingLater // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,completed: null == completed ? _self._completed : completed // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,habitCompletions: null == habitCompletions ? _self._habitCompletions : habitCompletions // ignore: cast_nullable_to_non_nullable
as List<HabitCompletionRecord>,completedToday: null == completedToday ? _self._completedToday : completedToday // ignore: cast_nullable_to_non_nullable
as Set<String>,successfulToday: null == successfulToday ? _self._successfulToday : successfulToday // ignore: cast_nullable_to_non_nullable
as Set<String>,selectedCategoryIds: null == selectedCategoryIds ? _self._selectedCategoryIds : selectedCategoryIds // ignore: cast_nullable_to_non_nullable
as Set<String>,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<String>,successfulByDay: null == successfulByDay ? _self._successfulByDay : successfulByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,skippedByDay: null == skippedByDay ? _self._skippedByDay : skippedByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,failedByDay: null == failedByDay ? _self._failedByDay : failedByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,allByDay: null == allByDay ? _self._allByDay : allByDay // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,successPercentage: null == successPercentage ? _self.successPercentage : successPercentage // ignore: cast_nullable_to_non_nullable
as int,skippedPercentage: null == skippedPercentage ? _self.skippedPercentage : skippedPercentage // ignore: cast_nullable_to_non_nullable
as int,failedPercentage: null == failedPercentage ? _self.failedPercentage : failedPercentage // ignore: cast_nullable_to_non_nullable
as int,selectedInfoYmd: null == selectedInfoYmd ? _self.selectedInfoYmd : selectedInfoYmd // ignore: cast_nullable_to_non_nullable
as String,shortStreakCount: null == shortStreakCount ? _self.shortStreakCount : shortStreakCount // ignore: cast_nullable_to_non_nullable
as int,longStreakCount: null == longStreakCount ? _self.longStreakCount : longStreakCount // ignore: cast_nullable_to_non_nullable
as int,timeSpanDays: null == timeSpanDays ? _self.timeSpanDays : timeSpanDays // ignore: cast_nullable_to_non_nullable
as int,minY: null == minY ? _self.minY : minY // ignore: cast_nullable_to_non_nullable
as double,zeroBased: null == zeroBased ? _self.zeroBased : zeroBased // ignore: cast_nullable_to_non_nullable
as bool,showTimeSpan: null == showTimeSpan ? _self.showTimeSpan : showTimeSpan // ignore: cast_nullable_to_non_nullable
as bool,showSearch: null == showSearch ? _self.showSearch : showSearch // ignore: cast_nullable_to_non_nullable
as bool,searchString: null == searchString ? _self.searchString : searchString // ignore: cast_nullable_to_non_nullable
as String,displayFilter: null == displayFilter ? _self.displayFilter : displayFilter // ignore: cast_nullable_to_non_nullable
as HabitDisplayFilter,autoCompletedToday: null == autoCompletedToday ? _self._autoCompletedToday : autoCompletedToday // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,openNowAll: null == openNowAll ? _self._openNowAll : openNowAll // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,pendingLaterAll: null == pendingLaterAll ? _self._pendingLaterAll : pendingLaterAll // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,completedAll: null == completedAll ? _self._completedAll : completedAll // ignore: cast_nullable_to_non_nullable
as List<HabitDefinition>,
  ));
}


}

// dart format on
