// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AgentConfig {

/// Maximum number of tool-call turns per wake.
 int get maxTurnsPerWake;/// Model identifier to use for inference.
 String get modelId;/// Inference profile ID — takes precedence over [modelId] when set.
 String? get profileId;/// Typed persistent inference setup for agent instances.
///
/// Null preserves the legacy profile/template/model resolution chain.
/// Once present, this setup is authoritative: configured setups resolve
/// only their direct model override or base profile, while disabled setups
/// prohibit inference instead of falling through to legacy defaults.
 AgentInferenceSetup? get inferenceSetup;/// Whether watched changes may schedule coalesced automatic wakes.
///
/// New agents and the first switch edit persist an explicit value
/// independently from profile/model selection. Legacy task agents read
/// null as off; legacy goal agents preserve their shipped on behavior in
/// the goal service.
 bool? get automaticUpdatesEnabled;/// This task agent's own wake cadence, overriding its category's and the
/// app default. Null follows the category — see
/// [resolveAgentWakeCadence]. Only consulted while
/// [automaticUpdatesEnabled] is on; an unknown name from a newer build
/// reads as null.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AgentWakeCadence? get wakeCadence;/// How many wakes this agent may run per calendar day, across all devices.
///
/// Synced with the identity so every device enforces the same bound. Null
/// reads as `WakeBudget.defaultMaxWakesPerDay`; every value is clamped by
/// `effectiveMaxWakesPerDay`, so a peer cannot lift the bound.
 int? get maxWakesPerDay;/// How often a project agent may update its report on its own, in
/// minutes: at most once per update slot of this length, on one device.
///
/// Synced with the identity. Null reads as hourly; see
/// `ProjectUpdateCadence` for the slots and the offered values.
 int? get updateIntervalMinutes;/// Improver ritual cadence in days. Re-homed from `AgentSlots` (PR 4 B4):
/// it is configuration set once at creation, not mutable derived state.
/// Null falls back to the default window. Reads accept the legacy
/// `AgentSlots.feedbackWindowDays` for agents created before the re-home.
 int? get feedbackWindowDays;/// Improver recursion depth: 0 = task improver, 1 = meta-improver. Re-homed
/// from `AgentSlots` (config, not mutable state); legacy slot value is the
/// read fallback for pre-existing agents.
 int? get recursionDepth;/// The language this agent writes in, as a `SupportedLanguage` code —
/// for a goal agent, the language of its briefings, reports, banners and
/// replies. Synced with the identity.
///
/// Null is "follow the journal": the agent writes in the language its
/// subject's journal is kept in (a goal's category's default language,
/// see `resolveGoalBriefingLanguage`), so a goal nobody chose a language
/// for keeps up when that language changes.
 String? get languageCode;
/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentConfigCopyWith<AgentConfig> get copyWith => _$AgentConfigCopyWithImpl<AgentConfig>(this as AgentConfig, _$identity);

  /// Serializes this AgentConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentConfig&&(identical(other.maxTurnsPerWake, _this.maxTurnsPerWake) || other.maxTurnsPerWake == _this.maxTurnsPerWake)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.inferenceSetup, _this.inferenceSetup) || other.inferenceSetup == _this.inferenceSetup)&&(identical(other.automaticUpdatesEnabled, _this.automaticUpdatesEnabled) || other.automaticUpdatesEnabled == _this.automaticUpdatesEnabled)&&(identical(other.wakeCadence, _this.wakeCadence) || other.wakeCadence == _this.wakeCadence)&&(identical(other.maxWakesPerDay, _this.maxWakesPerDay) || other.maxWakesPerDay == _this.maxWakesPerDay)&&(identical(other.updateIntervalMinutes, _this.updateIntervalMinutes) || other.updateIntervalMinutes == _this.updateIntervalMinutes)&&(identical(other.feedbackWindowDays, _this.feedbackWindowDays) || other.feedbackWindowDays == _this.feedbackWindowDays)&&(identical(other.recursionDepth, _this.recursionDepth) || other.recursionDepth == _this.recursionDepth)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentConfig;
  return Object.hash(runtimeType,_this.maxTurnsPerWake,_this.modelId,_this.profileId,_this.inferenceSetup,_this.automaticUpdatesEnabled,_this.wakeCadence,_this.maxWakesPerDay,_this.updateIntervalMinutes,_this.feedbackWindowDays,_this.recursionDepth,_this.languageCode);
}

@override
String toString() {
  final _this = this as AgentConfig;
  return 'AgentConfig(maxTurnsPerWake: ${_this.maxTurnsPerWake}, modelId: ${_this.modelId}, profileId: ${_this.profileId}, inferenceSetup: ${_this.inferenceSetup}, automaticUpdatesEnabled: ${_this.automaticUpdatesEnabled}, wakeCadence: ${_this.wakeCadence}, maxWakesPerDay: ${_this.maxWakesPerDay}, updateIntervalMinutes: ${_this.updateIntervalMinutes}, feedbackWindowDays: ${_this.feedbackWindowDays}, recursionDepth: ${_this.recursionDepth}, languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $AgentConfigCopyWith<$Res>  {
  factory $AgentConfigCopyWith(AgentConfig value, $Res Function(AgentConfig) _then) = _$AgentConfigCopyWithImpl;
@useResult
$Res call({
 int maxTurnsPerWake, String modelId, String? profileId, AgentInferenceSetup? inferenceSetup, bool? automaticUpdatesEnabled,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AgentWakeCadence? wakeCadence, int? maxWakesPerDay, int? updateIntervalMinutes, int? feedbackWindowDays, int? recursionDepth, String? languageCode
});


$AgentInferenceSetupCopyWith<$Res>? get inferenceSetup;

}
/// @nodoc
class _$AgentConfigCopyWithImpl<$Res>
    implements $AgentConfigCopyWith<$Res> {
  _$AgentConfigCopyWithImpl(this._self, this._then);

  final AgentConfig _self;
  final $Res Function(AgentConfig) _then;

/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxTurnsPerWake = null,Object? modelId = null,Object? profileId = freezed,Object? inferenceSetup = freezed,Object? automaticUpdatesEnabled = freezed,Object? wakeCadence = freezed,Object? maxWakesPerDay = freezed,Object? updateIntervalMinutes = freezed,Object? feedbackWindowDays = freezed,Object? recursionDepth = freezed,Object? languageCode = freezed,}) {
  return _then(AgentConfig(
maxTurnsPerWake: null == maxTurnsPerWake ? _self.maxTurnsPerWake : maxTurnsPerWake // ignore: cast_nullable_to_non_nullable
as int,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String,profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,inferenceSetup: freezed == inferenceSetup ? _self.inferenceSetup : inferenceSetup // ignore: cast_nullable_to_non_nullable
as AgentInferenceSetup?,automaticUpdatesEnabled: freezed == automaticUpdatesEnabled ? _self.automaticUpdatesEnabled : automaticUpdatesEnabled // ignore: cast_nullable_to_non_nullable
as bool?,wakeCadence: freezed == wakeCadence ? _self.wakeCadence : wakeCadence // ignore: cast_nullable_to_non_nullable
as AgentWakeCadence?,maxWakesPerDay: freezed == maxWakesPerDay ? _self.maxWakesPerDay : maxWakesPerDay // ignore: cast_nullable_to_non_nullable
as int?,updateIntervalMinutes: freezed == updateIntervalMinutes ? _self.updateIntervalMinutes : updateIntervalMinutes // ignore: cast_nullable_to_non_nullable
as int?,feedbackWindowDays: freezed == feedbackWindowDays ? _self.feedbackWindowDays : feedbackWindowDays // ignore: cast_nullable_to_non_nullable
as int?,recursionDepth: freezed == recursionDepth ? _self.recursionDepth : recursionDepth // ignore: cast_nullable_to_non_nullable
as int?,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentInferenceSetupCopyWith<$Res>? get inferenceSetup {
    if (_self.inferenceSetup == null) {
    return null;
  }

  return $AgentInferenceSetupCopyWith<$Res>(_self.inferenceSetup!, (value) {
    return _then(_self.copyWith(inferenceSetup: value));
  });
}
}


/// Adds pattern-matching-related methods to [AgentConfig].
extension AgentConfigPatterns on AgentConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentConfig value)  $default,){
final _that = this;
switch (_that) {
case _AgentConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentConfig value)?  $default,){
final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int maxTurnsPerWake,  String modelId,  String? profileId,  AgentInferenceSetup? inferenceSetup,  bool? automaticUpdatesEnabled, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AgentWakeCadence? wakeCadence,  int? maxWakesPerDay,  int? updateIntervalMinutes,  int? feedbackWindowDays,  int? recursionDepth,  String? languageCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
return $default(_that.maxTurnsPerWake,_that.modelId,_that.profileId,_that.inferenceSetup,_that.automaticUpdatesEnabled,_that.wakeCadence,_that.maxWakesPerDay,_that.updateIntervalMinutes,_that.feedbackWindowDays,_that.recursionDepth,_that.languageCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int maxTurnsPerWake,  String modelId,  String? profileId,  AgentInferenceSetup? inferenceSetup,  bool? automaticUpdatesEnabled, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AgentWakeCadence? wakeCadence,  int? maxWakesPerDay,  int? updateIntervalMinutes,  int? feedbackWindowDays,  int? recursionDepth,  String? languageCode)  $default,) {final _that = this;
switch (_that) {
case _AgentConfig():
return $default(_that.maxTurnsPerWake,_that.modelId,_that.profileId,_that.inferenceSetup,_that.automaticUpdatesEnabled,_that.wakeCadence,_that.maxWakesPerDay,_that.updateIntervalMinutes,_that.feedbackWindowDays,_that.recursionDepth,_that.languageCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int maxTurnsPerWake,  String modelId,  String? profileId,  AgentInferenceSetup? inferenceSetup,  bool? automaticUpdatesEnabled, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AgentWakeCadence? wakeCadence,  int? maxWakesPerDay,  int? updateIntervalMinutes,  int? feedbackWindowDays,  int? recursionDepth,  String? languageCode)?  $default,) {final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
return $default(_that.maxTurnsPerWake,_that.modelId,_that.profileId,_that.inferenceSetup,_that.automaticUpdatesEnabled,_that.wakeCadence,_that.maxWakesPerDay,_that.updateIntervalMinutes,_that.feedbackWindowDays,_that.recursionDepth,_that.languageCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentConfig implements AgentConfig {
  const _AgentConfig({this.maxTurnsPerWake = 10, this.modelId = 'models/gemini-3-flash-preview', this.profileId, this.inferenceSetup, this.automaticUpdatesEnabled, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.wakeCadence, this.maxWakesPerDay, this.updateIntervalMinutes, this.feedbackWindowDays, this.recursionDepth, this.languageCode});
  factory _AgentConfig.fromJson(Map<String, dynamic> json) => _$AgentConfigFromJson(json);

/// Maximum number of tool-call turns per wake.
@override@JsonKey() final  int maxTurnsPerWake;
/// Model identifier to use for inference.
@override@JsonKey() final  String modelId;
/// Inference profile ID — takes precedence over [modelId] when set.
@override final  String? profileId;
/// Typed persistent inference setup for agent instances.
///
/// Null preserves the legacy profile/template/model resolution chain.
/// Once present, this setup is authoritative: configured setups resolve
/// only their direct model override or base profile, while disabled setups
/// prohibit inference instead of falling through to legacy defaults.
@override final  AgentInferenceSetup? inferenceSetup;
/// Whether watched changes may schedule coalesced automatic wakes.
///
/// New agents and the first switch edit persist an explicit value
/// independently from profile/model selection. Legacy task agents read
/// null as off; legacy goal agents preserve their shipped on behavior in
/// the goal service.
@override final  bool? automaticUpdatesEnabled;
/// This task agent's own wake cadence, overriding its category's and the
/// app default. Null follows the category — see
/// [resolveAgentWakeCadence]. Only consulted while
/// [automaticUpdatesEnabled] is on; an unknown name from a newer build
/// reads as null.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  AgentWakeCadence? wakeCadence;
/// How many wakes this agent may run per calendar day, across all devices.
///
/// Synced with the identity so every device enforces the same bound. Null
/// reads as `WakeBudget.defaultMaxWakesPerDay`; every value is clamped by
/// `effectiveMaxWakesPerDay`, so a peer cannot lift the bound.
@override final  int? maxWakesPerDay;
/// How often a project agent may update its report on its own, in
/// minutes: at most once per update slot of this length, on one device.
///
/// Synced with the identity. Null reads as hourly; see
/// `ProjectUpdateCadence` for the slots and the offered values.
@override final  int? updateIntervalMinutes;
/// Improver ritual cadence in days. Re-homed from `AgentSlots` (PR 4 B4):
/// it is configuration set once at creation, not mutable derived state.
/// Null falls back to the default window. Reads accept the legacy
/// `AgentSlots.feedbackWindowDays` for agents created before the re-home.
@override final  int? feedbackWindowDays;
/// Improver recursion depth: 0 = task improver, 1 = meta-improver. Re-homed
/// from `AgentSlots` (config, not mutable state); legacy slot value is the
/// read fallback for pre-existing agents.
@override final  int? recursionDepth;
/// The language this agent writes in, as a `SupportedLanguage` code —
/// for a goal agent, the language of its briefings, reports, banners and
/// replies. Synced with the identity.
///
/// Null is "follow the journal": the agent writes in the language its
/// subject's journal is kept in (a goal's category's default language,
/// see `resolveGoalBriefingLanguage`), so a goal nobody chose a language
/// for keeps up when that language changes.
@override final  String? languageCode;

/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentConfigCopyWith<_AgentConfig> get copyWith => __$AgentConfigCopyWithImpl<_AgentConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentConfig&&(identical(other.maxTurnsPerWake, maxTurnsPerWake) || other.maxTurnsPerWake == maxTurnsPerWake)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.inferenceSetup, inferenceSetup) || other.inferenceSetup == inferenceSetup)&&(identical(other.automaticUpdatesEnabled, automaticUpdatesEnabled) || other.automaticUpdatesEnabled == automaticUpdatesEnabled)&&(identical(other.wakeCadence, wakeCadence) || other.wakeCadence == wakeCadence)&&(identical(other.maxWakesPerDay, maxWakesPerDay) || other.maxWakesPerDay == maxWakesPerDay)&&(identical(other.updateIntervalMinutes, updateIntervalMinutes) || other.updateIntervalMinutes == updateIntervalMinutes)&&(identical(other.feedbackWindowDays, feedbackWindowDays) || other.feedbackWindowDays == feedbackWindowDays)&&(identical(other.recursionDepth, recursionDepth) || other.recursionDepth == recursionDepth)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,maxTurnsPerWake,modelId,profileId,inferenceSetup,automaticUpdatesEnabled,wakeCadence,maxWakesPerDay,updateIntervalMinutes,feedbackWindowDays,recursionDepth,languageCode);
}

@override
String toString() {
    return 'AgentConfig(maxTurnsPerWake: $maxTurnsPerWake, modelId: $modelId, profileId: $profileId, inferenceSetup: $inferenceSetup, automaticUpdatesEnabled: $automaticUpdatesEnabled, wakeCadence: $wakeCadence, maxWakesPerDay: $maxWakesPerDay, updateIntervalMinutes: $updateIntervalMinutes, feedbackWindowDays: $feedbackWindowDays, recursionDepth: $recursionDepth, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$AgentConfigCopyWith<$Res> implements $AgentConfigCopyWith<$Res> {
  factory _$AgentConfigCopyWith(_AgentConfig value, $Res Function(_AgentConfig) _then) = __$AgentConfigCopyWithImpl;
@override @useResult
$Res call({
 int maxTurnsPerWake, String modelId, String? profileId, AgentInferenceSetup? inferenceSetup, bool? automaticUpdatesEnabled,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AgentWakeCadence? wakeCadence, int? maxWakesPerDay, int? updateIntervalMinutes, int? feedbackWindowDays, int? recursionDepth, String? languageCode
});


@override $AgentInferenceSetupCopyWith<$Res>? get inferenceSetup;

}
/// @nodoc
class __$AgentConfigCopyWithImpl<$Res>
    implements _$AgentConfigCopyWith<$Res> {
  __$AgentConfigCopyWithImpl(this._self, this._then);

  final _AgentConfig _self;
  final $Res Function(_AgentConfig) _then;

/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxTurnsPerWake = null,Object? modelId = null,Object? profileId = freezed,Object? inferenceSetup = freezed,Object? automaticUpdatesEnabled = freezed,Object? wakeCadence = freezed,Object? maxWakesPerDay = freezed,Object? updateIntervalMinutes = freezed,Object? feedbackWindowDays = freezed,Object? recursionDepth = freezed,Object? languageCode = freezed,}) {
  return _then(_AgentConfig(
maxTurnsPerWake: null == maxTurnsPerWake ? _self.maxTurnsPerWake : maxTurnsPerWake // ignore: cast_nullable_to_non_nullable
as int,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String,profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,inferenceSetup: freezed == inferenceSetup ? _self.inferenceSetup : inferenceSetup // ignore: cast_nullable_to_non_nullable
as AgentInferenceSetup?,automaticUpdatesEnabled: freezed == automaticUpdatesEnabled ? _self.automaticUpdatesEnabled : automaticUpdatesEnabled // ignore: cast_nullable_to_non_nullable
as bool?,wakeCadence: freezed == wakeCadence ? _self.wakeCadence : wakeCadence // ignore: cast_nullable_to_non_nullable
as AgentWakeCadence?,maxWakesPerDay: freezed == maxWakesPerDay ? _self.maxWakesPerDay : maxWakesPerDay // ignore: cast_nullable_to_non_nullable
as int?,updateIntervalMinutes: freezed == updateIntervalMinutes ? _self.updateIntervalMinutes : updateIntervalMinutes // ignore: cast_nullable_to_non_nullable
as int?,feedbackWindowDays: freezed == feedbackWindowDays ? _self.feedbackWindowDays : feedbackWindowDays // ignore: cast_nullable_to_non_nullable
as int?,recursionDepth: freezed == recursionDepth ? _self.recursionDepth : recursionDepth // ignore: cast_nullable_to_non_nullable
as int?,languageCode: freezed == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentInferenceSetupCopyWith<$Res>? get inferenceSetup {
    if (_self.inferenceSetup == null) {
    return null;
  }

  return $AgentInferenceSetupCopyWith<$Res>(_self.inferenceSetup!, (value) {
    return _then(_self.copyWith(inferenceSetup: value));
  });
}
}


/// @nodoc
mixin _$AgentInferenceSetup {

@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled) AgentInferenceSetupMode get mode;@JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown) AgentInferenceSetupOrigin get origin;/// Base inference profile. Its non-thinking slots remain available when a
/// direct thinking-model override is selected.
 String? get baseProfileId;/// Config-row ID (`AiConfigModel.id`) for the agent's thinking model.
/// This is deliberately not a provider-native `providerModelId`.
 String? get thinkingModelOverrideId;/// Category/template ID whose default was copied, when applicable.
 String? get originEntityId;
/// Create a copy of AgentInferenceSetup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentInferenceSetupCopyWith<AgentInferenceSetup> get copyWith => _$AgentInferenceSetupCopyWithImpl<AgentInferenceSetup>(this as AgentInferenceSetup, _$identity);

  /// Serializes this AgentInferenceSetup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentInferenceSetup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentInferenceSetup&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.baseProfileId, _this.baseProfileId) || other.baseProfileId == _this.baseProfileId)&&(identical(other.thinkingModelOverrideId, _this.thinkingModelOverrideId) || other.thinkingModelOverrideId == _this.thinkingModelOverrideId)&&(identical(other.originEntityId, _this.originEntityId) || other.originEntityId == _this.originEntityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentInferenceSetup;
  return Object.hash(runtimeType,_this.mode,_this.origin,_this.baseProfileId,_this.thinkingModelOverrideId,_this.originEntityId);
}

@override
String toString() {
  final _this = this as AgentInferenceSetup;
  return 'AgentInferenceSetup(mode: ${_this.mode}, origin: ${_this.origin}, baseProfileId: ${_this.baseProfileId}, thinkingModelOverrideId: ${_this.thinkingModelOverrideId}, originEntityId: ${_this.originEntityId})';
}


}

/// @nodoc
abstract mixin class $AgentInferenceSetupCopyWith<$Res>  {
  factory $AgentInferenceSetupCopyWith(AgentInferenceSetup value, $Res Function(AgentInferenceSetup) _then) = _$AgentInferenceSetupCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled) AgentInferenceSetupMode mode,@JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown) AgentInferenceSetupOrigin origin, String? baseProfileId, String? thinkingModelOverrideId, String? originEntityId
});




}
/// @nodoc
class _$AgentInferenceSetupCopyWithImpl<$Res>
    implements $AgentInferenceSetupCopyWith<$Res> {
  _$AgentInferenceSetupCopyWithImpl(this._self, this._then);

  final AgentInferenceSetup _self;
  final $Res Function(AgentInferenceSetup) _then;

/// Create a copy of AgentInferenceSetup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? origin = null,Object? baseProfileId = freezed,Object? thinkingModelOverrideId = freezed,Object? originEntityId = freezed,}) {
  return _then(AgentInferenceSetup(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AgentInferenceSetupMode,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as AgentInferenceSetupOrigin,baseProfileId: freezed == baseProfileId ? _self.baseProfileId : baseProfileId // ignore: cast_nullable_to_non_nullable
as String?,thinkingModelOverrideId: freezed == thinkingModelOverrideId ? _self.thinkingModelOverrideId : thinkingModelOverrideId // ignore: cast_nullable_to_non_nullable
as String?,originEntityId: freezed == originEntityId ? _self.originEntityId : originEntityId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentInferenceSetup].
extension AgentInferenceSetupPatterns on AgentInferenceSetup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentInferenceSetup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentInferenceSetup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentInferenceSetup value)  $default,){
final _that = this;
switch (_that) {
case _AgentInferenceSetup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentInferenceSetup value)?  $default,){
final _that = this;
switch (_that) {
case _AgentInferenceSetup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled)  AgentInferenceSetupMode mode, @JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown)  AgentInferenceSetupOrigin origin,  String? baseProfileId,  String? thinkingModelOverrideId,  String? originEntityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentInferenceSetup() when $default != null:
return $default(_that.mode,_that.origin,_that.baseProfileId,_that.thinkingModelOverrideId,_that.originEntityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled)  AgentInferenceSetupMode mode, @JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown)  AgentInferenceSetupOrigin origin,  String? baseProfileId,  String? thinkingModelOverrideId,  String? originEntityId)  $default,) {final _that = this;
switch (_that) {
case _AgentInferenceSetup():
return $default(_that.mode,_that.origin,_that.baseProfileId,_that.thinkingModelOverrideId,_that.originEntityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled)  AgentInferenceSetupMode mode, @JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown)  AgentInferenceSetupOrigin origin,  String? baseProfileId,  String? thinkingModelOverrideId,  String? originEntityId)?  $default,) {final _that = this;
switch (_that) {
case _AgentInferenceSetup() when $default != null:
return $default(_that.mode,_that.origin,_that.baseProfileId,_that.thinkingModelOverrideId,_that.originEntityId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentInferenceSetup implements AgentInferenceSetup {
  const _AgentInferenceSetup({@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled) required this.mode, @JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown) required this.origin, this.baseProfileId, this.thinkingModelOverrideId, this.originEntityId});
  factory _AgentInferenceSetup.fromJson(Map<String, dynamic> json) => _$AgentInferenceSetupFromJson(json);

@override@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled) final  AgentInferenceSetupMode mode;
@override@JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown) final  AgentInferenceSetupOrigin origin;
/// Base inference profile. Its non-thinking slots remain available when a
/// direct thinking-model override is selected.
@override final  String? baseProfileId;
/// Config-row ID (`AiConfigModel.id`) for the agent's thinking model.
/// This is deliberately not a provider-native `providerModelId`.
@override final  String? thinkingModelOverrideId;
/// Category/template ID whose default was copied, when applicable.
@override final  String? originEntityId;

/// Create a copy of AgentInferenceSetup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentInferenceSetupCopyWith<_AgentInferenceSetup> get copyWith => __$AgentInferenceSetupCopyWithImpl<_AgentInferenceSetup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentInferenceSetupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentInferenceSetup&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.baseProfileId, baseProfileId) || other.baseProfileId == baseProfileId)&&(identical(other.thinkingModelOverrideId, thinkingModelOverrideId) || other.thinkingModelOverrideId == thinkingModelOverrideId)&&(identical(other.originEntityId, originEntityId) || other.originEntityId == originEntityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,origin,baseProfileId,thinkingModelOverrideId,originEntityId);
}

@override
String toString() {
    return 'AgentInferenceSetup(mode: $mode, origin: $origin, baseProfileId: $baseProfileId, thinkingModelOverrideId: $thinkingModelOverrideId, originEntityId: $originEntityId)';
}


}

/// @nodoc
abstract mixin class _$AgentInferenceSetupCopyWith<$Res> implements $AgentInferenceSetupCopyWith<$Res> {
  factory _$AgentInferenceSetupCopyWith(_AgentInferenceSetup value, $Res Function(_AgentInferenceSetup) _then) = __$AgentInferenceSetupCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AgentInferenceSetupMode.disabled) AgentInferenceSetupMode mode,@JsonKey(unknownEnumValue: AgentInferenceSetupOrigin.unknown) AgentInferenceSetupOrigin origin, String? baseProfileId, String? thinkingModelOverrideId, String? originEntityId
});




}
/// @nodoc
class __$AgentInferenceSetupCopyWithImpl<$Res>
    implements _$AgentInferenceSetupCopyWith<$Res> {
  __$AgentInferenceSetupCopyWithImpl(this._self, this._then);

  final _AgentInferenceSetup _self;
  final $Res Function(_AgentInferenceSetup) _then;

/// Create a copy of AgentInferenceSetup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? origin = null,Object? baseProfileId = freezed,Object? thinkingModelOverrideId = freezed,Object? originEntityId = freezed,}) {
  return _then(_AgentInferenceSetup(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AgentInferenceSetupMode,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as AgentInferenceSetupOrigin,baseProfileId: freezed == baseProfileId ? _self.baseProfileId : baseProfileId // ignore: cast_nullable_to_non_nullable
as String?,thinkingModelOverrideId: freezed == thinkingModelOverrideId ? _self.thinkingModelOverrideId : thinkingModelOverrideId // ignore: cast_nullable_to_non_nullable
as String?,originEntityId: freezed == originEntityId ? _self.originEntityId : originEntityId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AgentSlots {

/// The journal-domain task ID this agent is working on.
 String? get activeTaskId;/// The day-plan ID this agent is working on.
 String? get activeDayId;/// The project ID this agent is working on.
 String? get activeProjectId;/// The event ID this agent is working on.
 String? get activeEventId;/// The template ID this improver agent manages.
 String? get activeTemplateId;/// When the last one-on-one ritual completed.
 DateTime? get lastOneOnOneAt;/// Incremental feedback scan watermark.
 DateTime? get lastFeedbackScanAt;/// Configurable ritual frequency in days (default 7).
 int? get feedbackWindowDays;/// Total one-on-one sessions completed by this improver (per-host G-counter
/// so concurrent multi-device increments converge to the exact total).
@JsonKey(name: 'totalSessionsCompletedByHost') GCounter get totalSessionsCompleted;/// Recursion depth: 0 = task improver, 1 = meta-improver.
 int? get recursionDepth;/// When the last daily wake completed for project agents.
 DateTime? get lastDailyWakeAt;/// When the last weekly review completed for project agents.
 DateTime? get lastWeeklyReviewAt;/// Total weekly review sessions completed by this project agent (per-host
/// G-counter; not yet incremented anywhere — wired up when the feature lands).
@JsonKey(name: 'weeklyReviewCountByHost') GCounter get weeklyReviewCount;/// Most recent project-linked activity that is not reflected in the
/// current project report yet. `null` means the summary is up to date.
 DateTime? get pendingProjectActivityAt;/// When the task agent last said it could not meet what the user asked
/// (`flag_unmet_request`): its wake completed, the user's request did
/// not. A watermark merged by latest instant, so every device converges
/// on the newest flag; it stands while newer than
/// [unmetRequestClearedAt] (`AgentStateEntity.hasOpenUnmetRequest`).
 DateTime? get unmetRequestAt;/// The agent's one-sentence account of what it could not do, written with
/// [unmetRequestAt] and carried with it through a merge: the reason of
/// the newer flag wins.
 String? get unmetRequestReason;/// When the user last cleared the flag on the task card. Merged by latest
/// instant, so a clear on one device clears it on every device, and a flag
/// raised after the clear stands again.
 DateTime? get unmetRequestClearedAt;
/// Create a copy of AgentSlots
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentSlotsCopyWith<AgentSlots> get copyWith => _$AgentSlotsCopyWithImpl<AgentSlots>(this as AgentSlots, _$identity);

  /// Serializes this AgentSlots to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentSlots;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentSlots&&(identical(other.activeTaskId, _this.activeTaskId) || other.activeTaskId == _this.activeTaskId)&&(identical(other.activeDayId, _this.activeDayId) || other.activeDayId == _this.activeDayId)&&(identical(other.activeProjectId, _this.activeProjectId) || other.activeProjectId == _this.activeProjectId)&&(identical(other.activeEventId, _this.activeEventId) || other.activeEventId == _this.activeEventId)&&(identical(other.activeTemplateId, _this.activeTemplateId) || other.activeTemplateId == _this.activeTemplateId)&&(identical(other.lastOneOnOneAt, _this.lastOneOnOneAt) || other.lastOneOnOneAt == _this.lastOneOnOneAt)&&(identical(other.lastFeedbackScanAt, _this.lastFeedbackScanAt) || other.lastFeedbackScanAt == _this.lastFeedbackScanAt)&&(identical(other.feedbackWindowDays, _this.feedbackWindowDays) || other.feedbackWindowDays == _this.feedbackWindowDays)&&(identical(other.totalSessionsCompleted, _this.totalSessionsCompleted) || other.totalSessionsCompleted == _this.totalSessionsCompleted)&&(identical(other.recursionDepth, _this.recursionDepth) || other.recursionDepth == _this.recursionDepth)&&(identical(other.lastDailyWakeAt, _this.lastDailyWakeAt) || other.lastDailyWakeAt == _this.lastDailyWakeAt)&&(identical(other.lastWeeklyReviewAt, _this.lastWeeklyReviewAt) || other.lastWeeklyReviewAt == _this.lastWeeklyReviewAt)&&(identical(other.weeklyReviewCount, _this.weeklyReviewCount) || other.weeklyReviewCount == _this.weeklyReviewCount)&&(identical(other.pendingProjectActivityAt, _this.pendingProjectActivityAt) || other.pendingProjectActivityAt == _this.pendingProjectActivityAt)&&(identical(other.unmetRequestAt, _this.unmetRequestAt) || other.unmetRequestAt == _this.unmetRequestAt)&&(identical(other.unmetRequestReason, _this.unmetRequestReason) || other.unmetRequestReason == _this.unmetRequestReason)&&(identical(other.unmetRequestClearedAt, _this.unmetRequestClearedAt) || other.unmetRequestClearedAt == _this.unmetRequestClearedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentSlots;
  return Object.hash(runtimeType,_this.activeTaskId,_this.activeDayId,_this.activeProjectId,_this.activeEventId,_this.activeTemplateId,_this.lastOneOnOneAt,_this.lastFeedbackScanAt,_this.feedbackWindowDays,_this.totalSessionsCompleted,_this.recursionDepth,_this.lastDailyWakeAt,_this.lastWeeklyReviewAt,_this.weeklyReviewCount,_this.pendingProjectActivityAt,_this.unmetRequestAt,_this.unmetRequestReason,_this.unmetRequestClearedAt);
}

@override
String toString() {
  final _this = this as AgentSlots;
  return 'AgentSlots(activeTaskId: ${_this.activeTaskId}, activeDayId: ${_this.activeDayId}, activeProjectId: ${_this.activeProjectId}, activeEventId: ${_this.activeEventId}, activeTemplateId: ${_this.activeTemplateId}, lastOneOnOneAt: ${_this.lastOneOnOneAt}, lastFeedbackScanAt: ${_this.lastFeedbackScanAt}, feedbackWindowDays: ${_this.feedbackWindowDays}, totalSessionsCompleted: ${_this.totalSessionsCompleted}, recursionDepth: ${_this.recursionDepth}, lastDailyWakeAt: ${_this.lastDailyWakeAt}, lastWeeklyReviewAt: ${_this.lastWeeklyReviewAt}, weeklyReviewCount: ${_this.weeklyReviewCount}, pendingProjectActivityAt: ${_this.pendingProjectActivityAt}, unmetRequestAt: ${_this.unmetRequestAt}, unmetRequestReason: ${_this.unmetRequestReason}, unmetRequestClearedAt: ${_this.unmetRequestClearedAt})';
}


}

/// @nodoc
abstract mixin class $AgentSlotsCopyWith<$Res>  {
  factory $AgentSlotsCopyWith(AgentSlots value, $Res Function(AgentSlots) _then) = _$AgentSlotsCopyWithImpl;
@useResult
$Res call({
 String? activeTaskId, String? activeDayId, String? activeProjectId, String? activeEventId, String? activeTemplateId, DateTime? lastOneOnOneAt, DateTime? lastFeedbackScanAt, int? feedbackWindowDays,@JsonKey(name: 'totalSessionsCompletedByHost') GCounter totalSessionsCompleted, int? recursionDepth, DateTime? lastDailyWakeAt, DateTime? lastWeeklyReviewAt,@JsonKey(name: 'weeklyReviewCountByHost') GCounter weeklyReviewCount, DateTime? pendingProjectActivityAt, DateTime? unmetRequestAt, String? unmetRequestReason, DateTime? unmetRequestClearedAt
});




}
/// @nodoc
class _$AgentSlotsCopyWithImpl<$Res>
    implements $AgentSlotsCopyWith<$Res> {
  _$AgentSlotsCopyWithImpl(this._self, this._then);

  final AgentSlots _self;
  final $Res Function(AgentSlots) _then;

/// Create a copy of AgentSlots
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activeTaskId = freezed,Object? activeDayId = freezed,Object? activeProjectId = freezed,Object? activeEventId = freezed,Object? activeTemplateId = freezed,Object? lastOneOnOneAt = freezed,Object? lastFeedbackScanAt = freezed,Object? feedbackWindowDays = freezed,Object? totalSessionsCompleted = null,Object? recursionDepth = freezed,Object? lastDailyWakeAt = freezed,Object? lastWeeklyReviewAt = freezed,Object? weeklyReviewCount = null,Object? pendingProjectActivityAt = freezed,Object? unmetRequestAt = freezed,Object? unmetRequestReason = freezed,Object? unmetRequestClearedAt = freezed,}) {
  return _then(AgentSlots(
activeTaskId: freezed == activeTaskId ? _self.activeTaskId : activeTaskId // ignore: cast_nullable_to_non_nullable
as String?,activeDayId: freezed == activeDayId ? _self.activeDayId : activeDayId // ignore: cast_nullable_to_non_nullable
as String?,activeProjectId: freezed == activeProjectId ? _self.activeProjectId : activeProjectId // ignore: cast_nullable_to_non_nullable
as String?,activeEventId: freezed == activeEventId ? _self.activeEventId : activeEventId // ignore: cast_nullable_to_non_nullable
as String?,activeTemplateId: freezed == activeTemplateId ? _self.activeTemplateId : activeTemplateId // ignore: cast_nullable_to_non_nullable
as String?,lastOneOnOneAt: freezed == lastOneOnOneAt ? _self.lastOneOnOneAt : lastOneOnOneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastFeedbackScanAt: freezed == lastFeedbackScanAt ? _self.lastFeedbackScanAt : lastFeedbackScanAt // ignore: cast_nullable_to_non_nullable
as DateTime?,feedbackWindowDays: freezed == feedbackWindowDays ? _self.feedbackWindowDays : feedbackWindowDays // ignore: cast_nullable_to_non_nullable
as int?,totalSessionsCompleted: null == totalSessionsCompleted ? _self.totalSessionsCompleted : totalSessionsCompleted // ignore: cast_nullable_to_non_nullable
as GCounter,recursionDepth: freezed == recursionDepth ? _self.recursionDepth : recursionDepth // ignore: cast_nullable_to_non_nullable
as int?,lastDailyWakeAt: freezed == lastDailyWakeAt ? _self.lastDailyWakeAt : lastDailyWakeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastWeeklyReviewAt: freezed == lastWeeklyReviewAt ? _self.lastWeeklyReviewAt : lastWeeklyReviewAt // ignore: cast_nullable_to_non_nullable
as DateTime?,weeklyReviewCount: null == weeklyReviewCount ? _self.weeklyReviewCount : weeklyReviewCount // ignore: cast_nullable_to_non_nullable
as GCounter,pendingProjectActivityAt: freezed == pendingProjectActivityAt ? _self.pendingProjectActivityAt : pendingProjectActivityAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unmetRequestAt: freezed == unmetRequestAt ? _self.unmetRequestAt : unmetRequestAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unmetRequestReason: freezed == unmetRequestReason ? _self.unmetRequestReason : unmetRequestReason // ignore: cast_nullable_to_non_nullable
as String?,unmetRequestClearedAt: freezed == unmetRequestClearedAt ? _self.unmetRequestClearedAt : unmetRequestClearedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentSlots].
extension AgentSlotsPatterns on AgentSlots {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentSlots value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentSlots() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentSlots value)  $default,){
final _that = this;
switch (_that) {
case _AgentSlots():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentSlots value)?  $default,){
final _that = this;
switch (_that) {
case _AgentSlots() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? activeTaskId,  String? activeDayId,  String? activeProjectId,  String? activeEventId,  String? activeTemplateId,  DateTime? lastOneOnOneAt,  DateTime? lastFeedbackScanAt,  int? feedbackWindowDays, @JsonKey(name: 'totalSessionsCompletedByHost')  GCounter totalSessionsCompleted,  int? recursionDepth,  DateTime? lastDailyWakeAt,  DateTime? lastWeeklyReviewAt, @JsonKey(name: 'weeklyReviewCountByHost')  GCounter weeklyReviewCount,  DateTime? pendingProjectActivityAt,  DateTime? unmetRequestAt,  String? unmetRequestReason,  DateTime? unmetRequestClearedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentSlots() when $default != null:
return $default(_that.activeTaskId,_that.activeDayId,_that.activeProjectId,_that.activeEventId,_that.activeTemplateId,_that.lastOneOnOneAt,_that.lastFeedbackScanAt,_that.feedbackWindowDays,_that.totalSessionsCompleted,_that.recursionDepth,_that.lastDailyWakeAt,_that.lastWeeklyReviewAt,_that.weeklyReviewCount,_that.pendingProjectActivityAt,_that.unmetRequestAt,_that.unmetRequestReason,_that.unmetRequestClearedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? activeTaskId,  String? activeDayId,  String? activeProjectId,  String? activeEventId,  String? activeTemplateId,  DateTime? lastOneOnOneAt,  DateTime? lastFeedbackScanAt,  int? feedbackWindowDays, @JsonKey(name: 'totalSessionsCompletedByHost')  GCounter totalSessionsCompleted,  int? recursionDepth,  DateTime? lastDailyWakeAt,  DateTime? lastWeeklyReviewAt, @JsonKey(name: 'weeklyReviewCountByHost')  GCounter weeklyReviewCount,  DateTime? pendingProjectActivityAt,  DateTime? unmetRequestAt,  String? unmetRequestReason,  DateTime? unmetRequestClearedAt)  $default,) {final _that = this;
switch (_that) {
case _AgentSlots():
return $default(_that.activeTaskId,_that.activeDayId,_that.activeProjectId,_that.activeEventId,_that.activeTemplateId,_that.lastOneOnOneAt,_that.lastFeedbackScanAt,_that.feedbackWindowDays,_that.totalSessionsCompleted,_that.recursionDepth,_that.lastDailyWakeAt,_that.lastWeeklyReviewAt,_that.weeklyReviewCount,_that.pendingProjectActivityAt,_that.unmetRequestAt,_that.unmetRequestReason,_that.unmetRequestClearedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? activeTaskId,  String? activeDayId,  String? activeProjectId,  String? activeEventId,  String? activeTemplateId,  DateTime? lastOneOnOneAt,  DateTime? lastFeedbackScanAt,  int? feedbackWindowDays, @JsonKey(name: 'totalSessionsCompletedByHost')  GCounter totalSessionsCompleted,  int? recursionDepth,  DateTime? lastDailyWakeAt,  DateTime? lastWeeklyReviewAt, @JsonKey(name: 'weeklyReviewCountByHost')  GCounter weeklyReviewCount,  DateTime? pendingProjectActivityAt,  DateTime? unmetRequestAt,  String? unmetRequestReason,  DateTime? unmetRequestClearedAt)?  $default,) {final _that = this;
switch (_that) {
case _AgentSlots() when $default != null:
return $default(_that.activeTaskId,_that.activeDayId,_that.activeProjectId,_that.activeEventId,_that.activeTemplateId,_that.lastOneOnOneAt,_that.lastFeedbackScanAt,_that.feedbackWindowDays,_that.totalSessionsCompleted,_that.recursionDepth,_that.lastDailyWakeAt,_that.lastWeeklyReviewAt,_that.weeklyReviewCount,_that.pendingProjectActivityAt,_that.unmetRequestAt,_that.unmetRequestReason,_that.unmetRequestClearedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentSlots implements AgentSlots {
  const _AgentSlots({this.activeTaskId, this.activeDayId, this.activeProjectId, this.activeEventId, this.activeTemplateId, this.lastOneOnOneAt, this.lastFeedbackScanAt, this.feedbackWindowDays, @JsonKey(name: 'totalSessionsCompletedByHost') this.totalSessionsCompleted = const GCounter.empty(), this.recursionDepth, this.lastDailyWakeAt, this.lastWeeklyReviewAt, @JsonKey(name: 'weeklyReviewCountByHost') this.weeklyReviewCount = const GCounter.empty(), this.pendingProjectActivityAt, this.unmetRequestAt, this.unmetRequestReason, this.unmetRequestClearedAt});
  factory _AgentSlots.fromJson(Map<String, dynamic> json) => _$AgentSlotsFromJson(json);

/// The journal-domain task ID this agent is working on.
@override final  String? activeTaskId;
/// The day-plan ID this agent is working on.
@override final  String? activeDayId;
/// The project ID this agent is working on.
@override final  String? activeProjectId;
/// The event ID this agent is working on.
@override final  String? activeEventId;
/// The template ID this improver agent manages.
@override final  String? activeTemplateId;
/// When the last one-on-one ritual completed.
@override final  DateTime? lastOneOnOneAt;
/// Incremental feedback scan watermark.
@override final  DateTime? lastFeedbackScanAt;
/// Configurable ritual frequency in days (default 7).
@override final  int? feedbackWindowDays;
/// Total one-on-one sessions completed by this improver (per-host G-counter
/// so concurrent multi-device increments converge to the exact total).
@override@JsonKey(name: 'totalSessionsCompletedByHost') final  GCounter totalSessionsCompleted;
/// Recursion depth: 0 = task improver, 1 = meta-improver.
@override final  int? recursionDepth;
/// When the last daily wake completed for project agents.
@override final  DateTime? lastDailyWakeAt;
/// When the last weekly review completed for project agents.
@override final  DateTime? lastWeeklyReviewAt;
/// Total weekly review sessions completed by this project agent (per-host
/// G-counter; not yet incremented anywhere — wired up when the feature lands).
@override@JsonKey(name: 'weeklyReviewCountByHost') final  GCounter weeklyReviewCount;
/// Most recent project-linked activity that is not reflected in the
/// current project report yet. `null` means the summary is up to date.
@override final  DateTime? pendingProjectActivityAt;
/// When the task agent last said it could not meet what the user asked
/// (`flag_unmet_request`): its wake completed, the user's request did
/// not. A watermark merged by latest instant, so every device converges
/// on the newest flag; it stands while newer than
/// [unmetRequestClearedAt] (`AgentStateEntity.hasOpenUnmetRequest`).
@override final  DateTime? unmetRequestAt;
/// The agent's one-sentence account of what it could not do, written with
/// [unmetRequestAt] and carried with it through a merge: the reason of
/// the newer flag wins.
@override final  String? unmetRequestReason;
/// When the user last cleared the flag on the task card. Merged by latest
/// instant, so a clear on one device clears it on every device, and a flag
/// raised after the clear stands again.
@override final  DateTime? unmetRequestClearedAt;

/// Create a copy of AgentSlots
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentSlotsCopyWith<_AgentSlots> get copyWith => __$AgentSlotsCopyWithImpl<_AgentSlots>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentSlotsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentSlots&&(identical(other.activeTaskId, activeTaskId) || other.activeTaskId == activeTaskId)&&(identical(other.activeDayId, activeDayId) || other.activeDayId == activeDayId)&&(identical(other.activeProjectId, activeProjectId) || other.activeProjectId == activeProjectId)&&(identical(other.activeEventId, activeEventId) || other.activeEventId == activeEventId)&&(identical(other.activeTemplateId, activeTemplateId) || other.activeTemplateId == activeTemplateId)&&(identical(other.lastOneOnOneAt, lastOneOnOneAt) || other.lastOneOnOneAt == lastOneOnOneAt)&&(identical(other.lastFeedbackScanAt, lastFeedbackScanAt) || other.lastFeedbackScanAt == lastFeedbackScanAt)&&(identical(other.feedbackWindowDays, feedbackWindowDays) || other.feedbackWindowDays == feedbackWindowDays)&&(identical(other.totalSessionsCompleted, totalSessionsCompleted) || other.totalSessionsCompleted == totalSessionsCompleted)&&(identical(other.recursionDepth, recursionDepth) || other.recursionDepth == recursionDepth)&&(identical(other.lastDailyWakeAt, lastDailyWakeAt) || other.lastDailyWakeAt == lastDailyWakeAt)&&(identical(other.lastWeeklyReviewAt, lastWeeklyReviewAt) || other.lastWeeklyReviewAt == lastWeeklyReviewAt)&&(identical(other.weeklyReviewCount, weeklyReviewCount) || other.weeklyReviewCount == weeklyReviewCount)&&(identical(other.pendingProjectActivityAt, pendingProjectActivityAt) || other.pendingProjectActivityAt == pendingProjectActivityAt)&&(identical(other.unmetRequestAt, unmetRequestAt) || other.unmetRequestAt == unmetRequestAt)&&(identical(other.unmetRequestReason, unmetRequestReason) || other.unmetRequestReason == unmetRequestReason)&&(identical(other.unmetRequestClearedAt, unmetRequestClearedAt) || other.unmetRequestClearedAt == unmetRequestClearedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,activeTaskId,activeDayId,activeProjectId,activeEventId,activeTemplateId,lastOneOnOneAt,lastFeedbackScanAt,feedbackWindowDays,totalSessionsCompleted,recursionDepth,lastDailyWakeAt,lastWeeklyReviewAt,weeklyReviewCount,pendingProjectActivityAt,unmetRequestAt,unmetRequestReason,unmetRequestClearedAt);
}

@override
String toString() {
    return 'AgentSlots(activeTaskId: $activeTaskId, activeDayId: $activeDayId, activeProjectId: $activeProjectId, activeEventId: $activeEventId, activeTemplateId: $activeTemplateId, lastOneOnOneAt: $lastOneOnOneAt, lastFeedbackScanAt: $lastFeedbackScanAt, feedbackWindowDays: $feedbackWindowDays, totalSessionsCompleted: $totalSessionsCompleted, recursionDepth: $recursionDepth, lastDailyWakeAt: $lastDailyWakeAt, lastWeeklyReviewAt: $lastWeeklyReviewAt, weeklyReviewCount: $weeklyReviewCount, pendingProjectActivityAt: $pendingProjectActivityAt, unmetRequestAt: $unmetRequestAt, unmetRequestReason: $unmetRequestReason, unmetRequestClearedAt: $unmetRequestClearedAt)';
}


}

/// @nodoc
abstract mixin class _$AgentSlotsCopyWith<$Res> implements $AgentSlotsCopyWith<$Res> {
  factory _$AgentSlotsCopyWith(_AgentSlots value, $Res Function(_AgentSlots) _then) = __$AgentSlotsCopyWithImpl;
@override @useResult
$Res call({
 String? activeTaskId, String? activeDayId, String? activeProjectId, String? activeEventId, String? activeTemplateId, DateTime? lastOneOnOneAt, DateTime? lastFeedbackScanAt, int? feedbackWindowDays,@JsonKey(name: 'totalSessionsCompletedByHost') GCounter totalSessionsCompleted, int? recursionDepth, DateTime? lastDailyWakeAt, DateTime? lastWeeklyReviewAt,@JsonKey(name: 'weeklyReviewCountByHost') GCounter weeklyReviewCount, DateTime? pendingProjectActivityAt, DateTime? unmetRequestAt, String? unmetRequestReason, DateTime? unmetRequestClearedAt
});




}
/// @nodoc
class __$AgentSlotsCopyWithImpl<$Res>
    implements _$AgentSlotsCopyWith<$Res> {
  __$AgentSlotsCopyWithImpl(this._self, this._then);

  final _AgentSlots _self;
  final $Res Function(_AgentSlots) _then;

/// Create a copy of AgentSlots
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activeTaskId = freezed,Object? activeDayId = freezed,Object? activeProjectId = freezed,Object? activeEventId = freezed,Object? activeTemplateId = freezed,Object? lastOneOnOneAt = freezed,Object? lastFeedbackScanAt = freezed,Object? feedbackWindowDays = freezed,Object? totalSessionsCompleted = null,Object? recursionDepth = freezed,Object? lastDailyWakeAt = freezed,Object? lastWeeklyReviewAt = freezed,Object? weeklyReviewCount = null,Object? pendingProjectActivityAt = freezed,Object? unmetRequestAt = freezed,Object? unmetRequestReason = freezed,Object? unmetRequestClearedAt = freezed,}) {
  return _then(_AgentSlots(
activeTaskId: freezed == activeTaskId ? _self.activeTaskId : activeTaskId // ignore: cast_nullable_to_non_nullable
as String?,activeDayId: freezed == activeDayId ? _self.activeDayId : activeDayId // ignore: cast_nullable_to_non_nullable
as String?,activeProjectId: freezed == activeProjectId ? _self.activeProjectId : activeProjectId // ignore: cast_nullable_to_non_nullable
as String?,activeEventId: freezed == activeEventId ? _self.activeEventId : activeEventId // ignore: cast_nullable_to_non_nullable
as String?,activeTemplateId: freezed == activeTemplateId ? _self.activeTemplateId : activeTemplateId // ignore: cast_nullable_to_non_nullable
as String?,lastOneOnOneAt: freezed == lastOneOnOneAt ? _self.lastOneOnOneAt : lastOneOnOneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastFeedbackScanAt: freezed == lastFeedbackScanAt ? _self.lastFeedbackScanAt : lastFeedbackScanAt // ignore: cast_nullable_to_non_nullable
as DateTime?,feedbackWindowDays: freezed == feedbackWindowDays ? _self.feedbackWindowDays : feedbackWindowDays // ignore: cast_nullable_to_non_nullable
as int?,totalSessionsCompleted: null == totalSessionsCompleted ? _self.totalSessionsCompleted : totalSessionsCompleted // ignore: cast_nullable_to_non_nullable
as GCounter,recursionDepth: freezed == recursionDepth ? _self.recursionDepth : recursionDepth // ignore: cast_nullable_to_non_nullable
as int?,lastDailyWakeAt: freezed == lastDailyWakeAt ? _self.lastDailyWakeAt : lastDailyWakeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastWeeklyReviewAt: freezed == lastWeeklyReviewAt ? _self.lastWeeklyReviewAt : lastWeeklyReviewAt // ignore: cast_nullable_to_non_nullable
as DateTime?,weeklyReviewCount: null == weeklyReviewCount ? _self.weeklyReviewCount : weeklyReviewCount // ignore: cast_nullable_to_non_nullable
as GCounter,pendingProjectActivityAt: freezed == pendingProjectActivityAt ? _self.pendingProjectActivityAt : pendingProjectActivityAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unmetRequestAt: freezed == unmetRequestAt ? _self.unmetRequestAt : unmetRequestAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unmetRequestReason: freezed == unmetRequestReason ? _self.unmetRequestReason : unmetRequestReason // ignore: cast_nullable_to_non_nullable
as String?,unmetRequestClearedAt: freezed == unmetRequestClearedAt ? _self.unmetRequestClearedAt : unmetRequestClearedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AgentMessageMetadata {

/// The run key of the wake that produced this message.
 String? get runKey;/// Tool name if this is an action or toolResult message.
 String? get toolName;/// Operation ID for idempotency tracking.
 String? get operationId;/// Error message if the tool call failed.
 String? get errorMessage;/// Whether the tool call was denied by policy.
 bool get policyDenied;/// Denial reason if policyDenied is true.
 String? get denialReason;/// Tags this message as recording the completion of a wake milestone.
///
/// When set, the message's `createdAt` is the source of truth for the
/// corresponding derived watermark (e.g. `lastWakeAt`,
/// `slots.lastOneOnOneAt`). The State-as-Projection fold (PR 4) reads these
/// markers so watermarks converge across devices instead of being clobbered
/// by LWW. Null on every message today — emission is wired in B2.
///
/// Forward-compatible: a milestone value an older client doesn't recognise
/// deserialises to `null` rather than throwing.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AgentMilestone? get milestone;/// When set, this is a **retraction** event (ADR 0020): the captured input
/// source identified by this `contentEntryId` is soft-retracted from the
/// agent's active consideration as of this message's position in the log
/// (the user deleted or unlinked it). The original content snapshot stays
/// in the log — auditable — and a later capture of the same source un-does
/// the retraction. `projectInputFrontier` folds these to exclude retracted
/// sources from the wake context. Null on every non-retraction message.
 String? get retractsContentEntryId;
/// Create a copy of AgentMessageMetadata
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentMessageMetadataCopyWith<AgentMessageMetadata> get copyWith => _$AgentMessageMetadataCopyWithImpl<AgentMessageMetadata>(this as AgentMessageMetadata, _$identity);

  /// Serializes this AgentMessageMetadata to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgentMessageMetadata;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentMessageMetadata&&(identical(other.runKey, _this.runKey) || other.runKey == _this.runKey)&&(identical(other.toolName, _this.toolName) || other.toolName == _this.toolName)&&(identical(other.operationId, _this.operationId) || other.operationId == _this.operationId)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&(identical(other.policyDenied, _this.policyDenied) || other.policyDenied == _this.policyDenied)&&(identical(other.denialReason, _this.denialReason) || other.denialReason == _this.denialReason)&&(identical(other.milestone, _this.milestone) || other.milestone == _this.milestone)&&(identical(other.retractsContentEntryId, _this.retractsContentEntryId) || other.retractsContentEntryId == _this.retractsContentEntryId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgentMessageMetadata;
  return Object.hash(runtimeType,_this.runKey,_this.toolName,_this.operationId,_this.errorMessage,_this.policyDenied,_this.denialReason,_this.milestone,_this.retractsContentEntryId);
}

@override
String toString() {
  final _this = this as AgentMessageMetadata;
  return 'AgentMessageMetadata(runKey: ${_this.runKey}, toolName: ${_this.toolName}, operationId: ${_this.operationId}, errorMessage: ${_this.errorMessage}, policyDenied: ${_this.policyDenied}, denialReason: ${_this.denialReason}, milestone: ${_this.milestone}, retractsContentEntryId: ${_this.retractsContentEntryId})';
}


}

/// @nodoc
abstract mixin class $AgentMessageMetadataCopyWith<$Res>  {
  factory $AgentMessageMetadataCopyWith(AgentMessageMetadata value, $Res Function(AgentMessageMetadata) _then) = _$AgentMessageMetadataCopyWithImpl;
@useResult
$Res call({
 String? runKey, String? toolName, String? operationId, String? errorMessage, bool policyDenied, String? denialReason,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AgentMilestone? milestone, String? retractsContentEntryId
});




}
/// @nodoc
class _$AgentMessageMetadataCopyWithImpl<$Res>
    implements $AgentMessageMetadataCopyWith<$Res> {
  _$AgentMessageMetadataCopyWithImpl(this._self, this._then);

  final AgentMessageMetadata _self;
  final $Res Function(AgentMessageMetadata) _then;

/// Create a copy of AgentMessageMetadata
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? runKey = freezed,Object? toolName = freezed,Object? operationId = freezed,Object? errorMessage = freezed,Object? policyDenied = null,Object? denialReason = freezed,Object? milestone = freezed,Object? retractsContentEntryId = freezed,}) {
  return _then(AgentMessageMetadata(
runKey: freezed == runKey ? _self.runKey : runKey // ignore: cast_nullable_to_non_nullable
as String?,toolName: freezed == toolName ? _self.toolName : toolName // ignore: cast_nullable_to_non_nullable
as String?,operationId: freezed == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,policyDenied: null == policyDenied ? _self.policyDenied : policyDenied // ignore: cast_nullable_to_non_nullable
as bool,denialReason: freezed == denialReason ? _self.denialReason : denialReason // ignore: cast_nullable_to_non_nullable
as String?,milestone: freezed == milestone ? _self.milestone : milestone // ignore: cast_nullable_to_non_nullable
as AgentMilestone?,retractsContentEntryId: freezed == retractsContentEntryId ? _self.retractsContentEntryId : retractsContentEntryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentMessageMetadata].
extension AgentMessageMetadataPatterns on AgentMessageMetadata {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentMessageMetadata value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentMessageMetadata() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentMessageMetadata value)  $default,){
final _that = this;
switch (_that) {
case _AgentMessageMetadata():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentMessageMetadata value)?  $default,){
final _that = this;
switch (_that) {
case _AgentMessageMetadata() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? runKey,  String? toolName,  String? operationId,  String? errorMessage,  bool policyDenied,  String? denialReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AgentMilestone? milestone,  String? retractsContentEntryId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentMessageMetadata() when $default != null:
return $default(_that.runKey,_that.toolName,_that.operationId,_that.errorMessage,_that.policyDenied,_that.denialReason,_that.milestone,_that.retractsContentEntryId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? runKey,  String? toolName,  String? operationId,  String? errorMessage,  bool policyDenied,  String? denialReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AgentMilestone? milestone,  String? retractsContentEntryId)  $default,) {final _that = this;
switch (_that) {
case _AgentMessageMetadata():
return $default(_that.runKey,_that.toolName,_that.operationId,_that.errorMessage,_that.policyDenied,_that.denialReason,_that.milestone,_that.retractsContentEntryId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? runKey,  String? toolName,  String? operationId,  String? errorMessage,  bool policyDenied,  String? denialReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AgentMilestone? milestone,  String? retractsContentEntryId)?  $default,) {final _that = this;
switch (_that) {
case _AgentMessageMetadata() when $default != null:
return $default(_that.runKey,_that.toolName,_that.operationId,_that.errorMessage,_that.policyDenied,_that.denialReason,_that.milestone,_that.retractsContentEntryId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentMessageMetadata implements AgentMessageMetadata {
  const _AgentMessageMetadata({this.runKey, this.toolName, this.operationId, this.errorMessage, this.policyDenied = false, this.denialReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.milestone, this.retractsContentEntryId});
  factory _AgentMessageMetadata.fromJson(Map<String, dynamic> json) => _$AgentMessageMetadataFromJson(json);

/// The run key of the wake that produced this message.
@override final  String? runKey;
/// Tool name if this is an action or toolResult message.
@override final  String? toolName;
/// Operation ID for idempotency tracking.
@override final  String? operationId;
/// Error message if the tool call failed.
@override final  String? errorMessage;
/// Whether the tool call was denied by policy.
@override@JsonKey() final  bool policyDenied;
/// Denial reason if policyDenied is true.
@override final  String? denialReason;
/// Tags this message as recording the completion of a wake milestone.
///
/// When set, the message's `createdAt` is the source of truth for the
/// corresponding derived watermark (e.g. `lastWakeAt`,
/// `slots.lastOneOnOneAt`). The State-as-Projection fold (PR 4) reads these
/// markers so watermarks converge across devices instead of being clobbered
/// by LWW. Null on every message today — emission is wired in B2.
///
/// Forward-compatible: a milestone value an older client doesn't recognise
/// deserialises to `null` rather than throwing.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  AgentMilestone? milestone;
/// When set, this is a **retraction** event (ADR 0020): the captured input
/// source identified by this `contentEntryId` is soft-retracted from the
/// agent's active consideration as of this message's position in the log
/// (the user deleted or unlinked it). The original content snapshot stays
/// in the log — auditable — and a later capture of the same source un-does
/// the retraction. `projectInputFrontier` folds these to exclude retracted
/// sources from the wake context. Null on every non-retraction message.
@override final  String? retractsContentEntryId;

/// Create a copy of AgentMessageMetadata
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentMessageMetadataCopyWith<_AgentMessageMetadata> get copyWith => __$AgentMessageMetadataCopyWithImpl<_AgentMessageMetadata>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentMessageMetadataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentMessageMetadata&&(identical(other.runKey, runKey) || other.runKey == runKey)&&(identical(other.toolName, toolName) || other.toolName == toolName)&&(identical(other.operationId, operationId) || other.operationId == operationId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.policyDenied, policyDenied) || other.policyDenied == policyDenied)&&(identical(other.denialReason, denialReason) || other.denialReason == denialReason)&&(identical(other.milestone, milestone) || other.milestone == milestone)&&(identical(other.retractsContentEntryId, retractsContentEntryId) || other.retractsContentEntryId == retractsContentEntryId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,runKey,toolName,operationId,errorMessage,policyDenied,denialReason,milestone,retractsContentEntryId);
}

@override
String toString() {
    return 'AgentMessageMetadata(runKey: $runKey, toolName: $toolName, operationId: $operationId, errorMessage: $errorMessage, policyDenied: $policyDenied, denialReason: $denialReason, milestone: $milestone, retractsContentEntryId: $retractsContentEntryId)';
}


}

/// @nodoc
abstract mixin class _$AgentMessageMetadataCopyWith<$Res> implements $AgentMessageMetadataCopyWith<$Res> {
  factory _$AgentMessageMetadataCopyWith(_AgentMessageMetadata value, $Res Function(_AgentMessageMetadata) _then) = __$AgentMessageMetadataCopyWithImpl;
@override @useResult
$Res call({
 String? runKey, String? toolName, String? operationId, String? errorMessage, bool policyDenied, String? denialReason,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AgentMilestone? milestone, String? retractsContentEntryId
});




}
/// @nodoc
class __$AgentMessageMetadataCopyWithImpl<$Res>
    implements _$AgentMessageMetadataCopyWith<$Res> {
  __$AgentMessageMetadataCopyWithImpl(this._self, this._then);

  final _AgentMessageMetadata _self;
  final $Res Function(_AgentMessageMetadata) _then;

/// Create a copy of AgentMessageMetadata
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? runKey = freezed,Object? toolName = freezed,Object? operationId = freezed,Object? errorMessage = freezed,Object? policyDenied = null,Object? denialReason = freezed,Object? milestone = freezed,Object? retractsContentEntryId = freezed,}) {
  return _then(_AgentMessageMetadata(
runKey: freezed == runKey ? _self.runKey : runKey // ignore: cast_nullable_to_non_nullable
as String?,toolName: freezed == toolName ? _self.toolName : toolName // ignore: cast_nullable_to_non_nullable
as String?,operationId: freezed == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,policyDenied: null == policyDenied ? _self.policyDenied : policyDenied // ignore: cast_nullable_to_non_nullable
as bool,denialReason: freezed == denialReason ? _self.denialReason : denialReason // ignore: cast_nullable_to_non_nullable
as String?,milestone: freezed == milestone ? _self.milestone : milestone // ignore: cast_nullable_to_non_nullable
as AgentMilestone?,retractsContentEntryId: freezed == retractsContentEntryId ? _self.retractsContentEntryId : retractsContentEntryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
