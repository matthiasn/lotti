// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
AiConfig _$AiConfigFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'inferenceProvider':
          return AiConfigInferenceProvider.fromJson(
            json
          );
                case 'model':
          return AiConfigModel.fromJson(
            json
          );
                case 'prompt':
          return AiConfigPrompt.fromJson(
            json
          );
                case 'inferenceProfile':
          return AiConfigInferenceProfile.fromJson(
            json
          );
                case 'skill':
          return AiConfigSkill.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'AiConfig',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$AiConfig {

 String get id; String get name; DateTime get createdAt; DateTime? get updatedAt; String? get description;/// When set, the user deleted this config. The row is kept so the deletion
/// replicates through the normal config sync path — a hard delete would
/// leave every peer free to re-seed a bundled default it never saw removed
/// — and so the seeding passes can tell "deleted" apart from "missing".
/// Reads hide these rows unless a caller explicitly asks for them.
 DateTime? get deletedAt;
/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiConfigCopyWith<AiConfig> get copyWith => _$AiConfigCopyWithImpl<AiConfig>(this as AiConfig, _$identity);

  /// Serializes this AiConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiConfig&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiConfig;
  return Object.hash(runtimeType,_this.id,_this.name,_this.createdAt,_this.updatedAt,_this.description,_this.deletedAt);
}



}

/// @nodoc
abstract mixin class $AiConfigCopyWith<$Res>  {
  factory $AiConfigCopyWith(AiConfig value, $Res Function(AiConfig) _then) = _$AiConfigCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime createdAt, DateTime? updatedAt, String? description, DateTime? deletedAt
});




}
/// @nodoc
class _$AiConfigCopyWithImpl<$Res>
    implements $AiConfigCopyWith<$Res> {
  _$AiConfigCopyWithImpl(this._self, this._then);

  final AiConfig _self;
  final $Res Function(AiConfig) _then;

/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? updatedAt = freezed,Object? description = freezed,Object? deletedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiConfig].
extension AiConfigPatterns on AiConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AiConfigInferenceProvider value)?  inferenceProvider,TResult Function( AiConfigModel value)?  model,TResult Function( AiConfigPrompt value)?  prompt,TResult Function( AiConfigInferenceProfile value)?  inferenceProfile,TResult Function( AiConfigSkill value)?  skill,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AiConfigInferenceProvider() when inferenceProvider != null:
return inferenceProvider(_that);case AiConfigModel() when model != null:
return model(_that);case AiConfigPrompt() when prompt != null:
return prompt(_that);case AiConfigInferenceProfile() when inferenceProfile != null:
return inferenceProfile(_that);case AiConfigSkill() when skill != null:
return skill(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AiConfigInferenceProvider value)  inferenceProvider,required TResult Function( AiConfigModel value)  model,required TResult Function( AiConfigPrompt value)  prompt,required TResult Function( AiConfigInferenceProfile value)  inferenceProfile,required TResult Function( AiConfigSkill value)  skill,}){
final _that = this;
switch (_that) {
case AiConfigInferenceProvider():
return inferenceProvider(_that);case AiConfigModel():
return model(_that);case AiConfigPrompt():
return prompt(_that);case AiConfigInferenceProfile():
return inferenceProfile(_that);case AiConfigSkill():
return skill(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AiConfigInferenceProvider value)?  inferenceProvider,TResult? Function( AiConfigModel value)?  model,TResult? Function( AiConfigPrompt value)?  prompt,TResult? Function( AiConfigInferenceProfile value)?  inferenceProfile,TResult? Function( AiConfigSkill value)?  skill,}){
final _that = this;
switch (_that) {
case AiConfigInferenceProvider() when inferenceProvider != null:
return inferenceProvider(_that);case AiConfigModel() when model != null:
return model(_that);case AiConfigPrompt() when prompt != null:
return prompt(_that);case AiConfigInferenceProfile() when inferenceProfile != null:
return inferenceProfile(_that);case AiConfigSkill() when skill != null:
return skill(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String baseUrl,  String apiKey,  String name,  DateTime createdAt,  InferenceProviderType inferenceProviderType,  String? apiKeyStorageKey,  DateTime? updatedAt,  String? description,  DateTime? deletedAt,  bool apiKeyCleared,  bool watchNewModels)?  inferenceProvider,TResult Function( String id,  String name,  String providerModelId,  String inferenceProviderId,  DateTime createdAt,  List<Modality> inputModalities,  List<Modality> outputModalities,  bool isReasoningModel,  String? publisher,  bool supportsFunctionCalling,  GeminiThinkingMode geminiThinkingMode,  DateTime? updatedAt,  String? description,  int? maxCompletionTokens,  DateTime? deletedAt)?  model,TResult Function( String id,  String name,  String systemMessage,  String userMessage,  String defaultModelId,  List<String> modelIds,  DateTime createdAt,  bool useReasoning,  List<InputDataType> requiredInputData,  AiResponseType aiResponseType,  String? comment,  DateTime? updatedAt,  String? description,  Map<String, String>? defaultVariables,  String? category,  bool archived,  bool trackPreconfigured,  String? preconfiguredPromptId,  DateTime? deletedAt)?  prompt,TResult Function( String id,  String name,  DateTime createdAt,  String thinkingModelId,  String? chatModelId,  String? thinkingHighEndModelId,  String? imageRecognitionModelId,  String? transcriptionModelId,  String? audioPostProcessingModelId,  String? speechModelId,  String? imageGenerationModelId,  bool isDefault,  bool desktopOnly,  int seedGeneration,  List<SkillAssignment> skillAssignments,  Map<ProfileThinkingSlot, GeminiThinkingMode> thinkingLevels,  String? pinnedHostId,  DateTime? updatedAt,  String? description,  DateTime? deletedAt)?  inferenceProfile,TResult Function( String id,  String name,  DateTime createdAt,  SkillType skillType,  List<Modality> requiredInputModalities,  String systemInstructions,  String userInstructions,  ContextPolicy contextPolicy,  bool isPreconfigured,  bool useReasoning,  DateTime? updatedAt,  String? description,  String? preferredModelId,  DateTime? deletedAt)?  skill,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AiConfigInferenceProvider() when inferenceProvider != null:
return inferenceProvider(_that.id,_that.baseUrl,_that.apiKey,_that.name,_that.createdAt,_that.inferenceProviderType,_that.apiKeyStorageKey,_that.updatedAt,_that.description,_that.deletedAt,_that.apiKeyCleared,_that.watchNewModels);case AiConfigModel() when model != null:
return model(_that.id,_that.name,_that.providerModelId,_that.inferenceProviderId,_that.createdAt,_that.inputModalities,_that.outputModalities,_that.isReasoningModel,_that.publisher,_that.supportsFunctionCalling,_that.geminiThinkingMode,_that.updatedAt,_that.description,_that.maxCompletionTokens,_that.deletedAt);case AiConfigPrompt() when prompt != null:
return prompt(_that.id,_that.name,_that.systemMessage,_that.userMessage,_that.defaultModelId,_that.modelIds,_that.createdAt,_that.useReasoning,_that.requiredInputData,_that.aiResponseType,_that.comment,_that.updatedAt,_that.description,_that.defaultVariables,_that.category,_that.archived,_that.trackPreconfigured,_that.preconfiguredPromptId,_that.deletedAt);case AiConfigInferenceProfile() when inferenceProfile != null:
return inferenceProfile(_that.id,_that.name,_that.createdAt,_that.thinkingModelId,_that.chatModelId,_that.thinkingHighEndModelId,_that.imageRecognitionModelId,_that.transcriptionModelId,_that.audioPostProcessingModelId,_that.speechModelId,_that.imageGenerationModelId,_that.isDefault,_that.desktopOnly,_that.seedGeneration,_that.skillAssignments,_that.thinkingLevels,_that.pinnedHostId,_that.updatedAt,_that.description,_that.deletedAt);case AiConfigSkill() when skill != null:
return skill(_that.id,_that.name,_that.createdAt,_that.skillType,_that.requiredInputModalities,_that.systemInstructions,_that.userInstructions,_that.contextPolicy,_that.isPreconfigured,_that.useReasoning,_that.updatedAt,_that.description,_that.preferredModelId,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String baseUrl,  String apiKey,  String name,  DateTime createdAt,  InferenceProviderType inferenceProviderType,  String? apiKeyStorageKey,  DateTime? updatedAt,  String? description,  DateTime? deletedAt,  bool apiKeyCleared,  bool watchNewModels)  inferenceProvider,required TResult Function( String id,  String name,  String providerModelId,  String inferenceProviderId,  DateTime createdAt,  List<Modality> inputModalities,  List<Modality> outputModalities,  bool isReasoningModel,  String? publisher,  bool supportsFunctionCalling,  GeminiThinkingMode geminiThinkingMode,  DateTime? updatedAt,  String? description,  int? maxCompletionTokens,  DateTime? deletedAt)  model,required TResult Function( String id,  String name,  String systemMessage,  String userMessage,  String defaultModelId,  List<String> modelIds,  DateTime createdAt,  bool useReasoning,  List<InputDataType> requiredInputData,  AiResponseType aiResponseType,  String? comment,  DateTime? updatedAt,  String? description,  Map<String, String>? defaultVariables,  String? category,  bool archived,  bool trackPreconfigured,  String? preconfiguredPromptId,  DateTime? deletedAt)  prompt,required TResult Function( String id,  String name,  DateTime createdAt,  String thinkingModelId,  String? chatModelId,  String? thinkingHighEndModelId,  String? imageRecognitionModelId,  String? transcriptionModelId,  String? audioPostProcessingModelId,  String? speechModelId,  String? imageGenerationModelId,  bool isDefault,  bool desktopOnly,  int seedGeneration,  List<SkillAssignment> skillAssignments,  Map<ProfileThinkingSlot, GeminiThinkingMode> thinkingLevels,  String? pinnedHostId,  DateTime? updatedAt,  String? description,  DateTime? deletedAt)  inferenceProfile,required TResult Function( String id,  String name,  DateTime createdAt,  SkillType skillType,  List<Modality> requiredInputModalities,  String systemInstructions,  String userInstructions,  ContextPolicy contextPolicy,  bool isPreconfigured,  bool useReasoning,  DateTime? updatedAt,  String? description,  String? preferredModelId,  DateTime? deletedAt)  skill,}) {final _that = this;
switch (_that) {
case AiConfigInferenceProvider():
return inferenceProvider(_that.id,_that.baseUrl,_that.apiKey,_that.name,_that.createdAt,_that.inferenceProviderType,_that.apiKeyStorageKey,_that.updatedAt,_that.description,_that.deletedAt,_that.apiKeyCleared,_that.watchNewModels);case AiConfigModel():
return model(_that.id,_that.name,_that.providerModelId,_that.inferenceProviderId,_that.createdAt,_that.inputModalities,_that.outputModalities,_that.isReasoningModel,_that.publisher,_that.supportsFunctionCalling,_that.geminiThinkingMode,_that.updatedAt,_that.description,_that.maxCompletionTokens,_that.deletedAt);case AiConfigPrompt():
return prompt(_that.id,_that.name,_that.systemMessage,_that.userMessage,_that.defaultModelId,_that.modelIds,_that.createdAt,_that.useReasoning,_that.requiredInputData,_that.aiResponseType,_that.comment,_that.updatedAt,_that.description,_that.defaultVariables,_that.category,_that.archived,_that.trackPreconfigured,_that.preconfiguredPromptId,_that.deletedAt);case AiConfigInferenceProfile():
return inferenceProfile(_that.id,_that.name,_that.createdAt,_that.thinkingModelId,_that.chatModelId,_that.thinkingHighEndModelId,_that.imageRecognitionModelId,_that.transcriptionModelId,_that.audioPostProcessingModelId,_that.speechModelId,_that.imageGenerationModelId,_that.isDefault,_that.desktopOnly,_that.seedGeneration,_that.skillAssignments,_that.thinkingLevels,_that.pinnedHostId,_that.updatedAt,_that.description,_that.deletedAt);case AiConfigSkill():
return skill(_that.id,_that.name,_that.createdAt,_that.skillType,_that.requiredInputModalities,_that.systemInstructions,_that.userInstructions,_that.contextPolicy,_that.isPreconfigured,_that.useReasoning,_that.updatedAt,_that.description,_that.preferredModelId,_that.deletedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String baseUrl,  String apiKey,  String name,  DateTime createdAt,  InferenceProviderType inferenceProviderType,  String? apiKeyStorageKey,  DateTime? updatedAt,  String? description,  DateTime? deletedAt,  bool apiKeyCleared,  bool watchNewModels)?  inferenceProvider,TResult? Function( String id,  String name,  String providerModelId,  String inferenceProviderId,  DateTime createdAt,  List<Modality> inputModalities,  List<Modality> outputModalities,  bool isReasoningModel,  String? publisher,  bool supportsFunctionCalling,  GeminiThinkingMode geminiThinkingMode,  DateTime? updatedAt,  String? description,  int? maxCompletionTokens,  DateTime? deletedAt)?  model,TResult? Function( String id,  String name,  String systemMessage,  String userMessage,  String defaultModelId,  List<String> modelIds,  DateTime createdAt,  bool useReasoning,  List<InputDataType> requiredInputData,  AiResponseType aiResponseType,  String? comment,  DateTime? updatedAt,  String? description,  Map<String, String>? defaultVariables,  String? category,  bool archived,  bool trackPreconfigured,  String? preconfiguredPromptId,  DateTime? deletedAt)?  prompt,TResult? Function( String id,  String name,  DateTime createdAt,  String thinkingModelId,  String? chatModelId,  String? thinkingHighEndModelId,  String? imageRecognitionModelId,  String? transcriptionModelId,  String? audioPostProcessingModelId,  String? speechModelId,  String? imageGenerationModelId,  bool isDefault,  bool desktopOnly,  int seedGeneration,  List<SkillAssignment> skillAssignments,  Map<ProfileThinkingSlot, GeminiThinkingMode> thinkingLevels,  String? pinnedHostId,  DateTime? updatedAt,  String? description,  DateTime? deletedAt)?  inferenceProfile,TResult? Function( String id,  String name,  DateTime createdAt,  SkillType skillType,  List<Modality> requiredInputModalities,  String systemInstructions,  String userInstructions,  ContextPolicy contextPolicy,  bool isPreconfigured,  bool useReasoning,  DateTime? updatedAt,  String? description,  String? preferredModelId,  DateTime? deletedAt)?  skill,}) {final _that = this;
switch (_that) {
case AiConfigInferenceProvider() when inferenceProvider != null:
return inferenceProvider(_that.id,_that.baseUrl,_that.apiKey,_that.name,_that.createdAt,_that.inferenceProviderType,_that.apiKeyStorageKey,_that.updatedAt,_that.description,_that.deletedAt,_that.apiKeyCleared,_that.watchNewModels);case AiConfigModel() when model != null:
return model(_that.id,_that.name,_that.providerModelId,_that.inferenceProviderId,_that.createdAt,_that.inputModalities,_that.outputModalities,_that.isReasoningModel,_that.publisher,_that.supportsFunctionCalling,_that.geminiThinkingMode,_that.updatedAt,_that.description,_that.maxCompletionTokens,_that.deletedAt);case AiConfigPrompt() when prompt != null:
return prompt(_that.id,_that.name,_that.systemMessage,_that.userMessage,_that.defaultModelId,_that.modelIds,_that.createdAt,_that.useReasoning,_that.requiredInputData,_that.aiResponseType,_that.comment,_that.updatedAt,_that.description,_that.defaultVariables,_that.category,_that.archived,_that.trackPreconfigured,_that.preconfiguredPromptId,_that.deletedAt);case AiConfigInferenceProfile() when inferenceProfile != null:
return inferenceProfile(_that.id,_that.name,_that.createdAt,_that.thinkingModelId,_that.chatModelId,_that.thinkingHighEndModelId,_that.imageRecognitionModelId,_that.transcriptionModelId,_that.audioPostProcessingModelId,_that.speechModelId,_that.imageGenerationModelId,_that.isDefault,_that.desktopOnly,_that.seedGeneration,_that.skillAssignments,_that.thinkingLevels,_that.pinnedHostId,_that.updatedAt,_that.description,_that.deletedAt);case AiConfigSkill() when skill != null:
return skill(_that.id,_that.name,_that.createdAt,_that.skillType,_that.requiredInputModalities,_that.systemInstructions,_that.userInstructions,_that.contextPolicy,_that.isPreconfigured,_that.useReasoning,_that.updatedAt,_that.description,_that.preferredModelId,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class AiConfigInferenceProvider implements AiConfig {
  const AiConfigInferenceProvider({required this.id, required this.baseUrl, required this.apiKey, required this.name, required this.createdAt, required this.inferenceProviderType, this.apiKeyStorageKey, this.updatedAt, this.description, this.deletedAt, this.apiKeyCleared = false, this.watchNewModels = false,  String? $type}): $type = $type ?? 'inferenceProvider';
  factory AiConfigInferenceProvider.fromJson(Map<String, dynamic> json) => _$AiConfigInferenceProviderFromJson(json);

@override final  String id;
 final  String baseUrl;
/// Credential is included in E2EE sync JSON, but stripped by the local
/// database writer before persistence.
 final  String apiKey;
@override final  String name;
@override final  DateTime createdAt;
 final  InferenceProviderType inferenceProviderType;
/// Local secure-storage reference. This identifier is harmless to sync.
 final  String? apiKeyStorageKey;
@override final  DateTime? updatedAt;
@override final  String? description;
/// When set, the user deleted this config. The row is kept so the deletion
/// replicates through the normal config sync path — a hard delete would
/// leave every peer free to re-seed a bundled default it never saw removed
/// — and so the seeding passes can tell "deleted" apart from "missing".
/// Reads hide these rows unless a caller explicitly asks for them.
@override final  DateTime? deletedAt;
/// The user removed the key in this very version. A received provider
/// without a key otherwise keeps the key the receiving device holds,
/// because an empty key on the wire usually means the sender's keychain
/// read came back empty; with this set, the receiver removes its key too.
/// A version written with a key clears it again.
@JsonKey() final  bool apiKeyCleared;
/// The user wants to be told when this provider lists a model it did not
/// list before. The choice is part of the provider and travels with it;
/// which models each device has seen, and what it shows as new, does not.
@JsonKey() final  bool watchNewModels;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiConfigInferenceProviderCopyWith<AiConfigInferenceProvider> get copyWith => _$AiConfigInferenceProviderCopyWithImpl<AiConfigInferenceProvider>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiConfigInferenceProviderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiConfigInferenceProvider&&(identical(other.id, id) || other.id == id)&&(identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl)&&(identical(other.apiKey, apiKey) || other.apiKey == apiKey)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.inferenceProviderType, inferenceProviderType) || other.inferenceProviderType == inferenceProviderType)&&(identical(other.apiKeyStorageKey, apiKeyStorageKey) || other.apiKeyStorageKey == apiKeyStorageKey)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.apiKeyCleared, apiKeyCleared) || other.apiKeyCleared == apiKeyCleared)&&(identical(other.watchNewModels, watchNewModels) || other.watchNewModels == watchNewModels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,baseUrl,apiKey,name,createdAt,inferenceProviderType,apiKeyStorageKey,updatedAt,description,deletedAt,apiKeyCleared,watchNewModels);
}



}

/// @nodoc
abstract mixin class $AiConfigInferenceProviderCopyWith<$Res> implements $AiConfigCopyWith<$Res> {
  factory $AiConfigInferenceProviderCopyWith(AiConfigInferenceProvider value, $Res Function(AiConfigInferenceProvider) _then) = _$AiConfigInferenceProviderCopyWithImpl;
@override @useResult
$Res call({
 String id, String baseUrl, String apiKey, String name, DateTime createdAt, InferenceProviderType inferenceProviderType, String? apiKeyStorageKey, DateTime? updatedAt, String? description, DateTime? deletedAt, bool apiKeyCleared, bool watchNewModels
});




}
/// @nodoc
class _$AiConfigInferenceProviderCopyWithImpl<$Res>
    implements $AiConfigInferenceProviderCopyWith<$Res> {
  _$AiConfigInferenceProviderCopyWithImpl(this._self, this._then);

  final AiConfigInferenceProvider _self;
  final $Res Function(AiConfigInferenceProvider) _then;

/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? baseUrl = null,Object? apiKey = null,Object? name = null,Object? createdAt = null,Object? inferenceProviderType = null,Object? apiKeyStorageKey = freezed,Object? updatedAt = freezed,Object? description = freezed,Object? deletedAt = freezed,Object? apiKeyCleared = null,Object? watchNewModels = null,}) {
  return _then(AiConfigInferenceProvider(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,apiKey: null == apiKey ? _self.apiKey : apiKey // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,inferenceProviderType: null == inferenceProviderType ? _self.inferenceProviderType : inferenceProviderType // ignore: cast_nullable_to_non_nullable
as InferenceProviderType,apiKeyStorageKey: freezed == apiKeyStorageKey ? _self.apiKeyStorageKey : apiKeyStorageKey // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,apiKeyCleared: null == apiKeyCleared ? _self.apiKeyCleared : apiKeyCleared // ignore: cast_nullable_to_non_nullable
as bool,watchNewModels: null == watchNewModels ? _self.watchNewModels : watchNewModels // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AiConfigModel implements AiConfig {
  const AiConfigModel({required this.id, required this.name, required this.providerModelId, required this.inferenceProviderId, required this.createdAt, required  List<Modality> inputModalities, required  List<Modality> outputModalities, required this.isReasoningModel, this.publisher, this.supportsFunctionCalling = false, this.geminiThinkingMode = GeminiThinkingMode.low, this.updatedAt, this.description, this.maxCompletionTokens, this.deletedAt,  String? $type}): _inputModalities = inputModalities,_outputModalities = outputModalities,$type = $type ?? 'model';
  factory AiConfigModel.fromJson(Map<String, dynamic> json) => _$AiConfigModelFromJson(json);

@override final  String id;
@override final  String name;
 final  String providerModelId;
 final  String inferenceProviderId;
@override final  DateTime createdAt;
 final  List<Modality> _inputModalities;
 List<Modality> get inputModalities {
  if (_inputModalities is EqualUnmodifiableListView) return _inputModalities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_inputModalities);
}

 final  List<Modality> _outputModalities;
 List<Modality> get outputModalities {
  if (_outputModalities is EqualUnmodifiableListView) return _outputModalities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outputModalities);
}

 final  bool isReasoningModel;
/// Structured model publisher/developer identity (for example Google,
/// Meta, Alibaba, Zhipu, or Mistral). Null when the catalog cannot provide
/// this authoritatively; UI must not infer it from an arbitrary name.
 final  String? publisher;
@JsonKey() final  bool supportsFunctionCalling;
@JsonKey() final  GeminiThinkingMode geminiThinkingMode;
@override final  DateTime? updatedAt;
@override final  String? description;
 final  int? maxCompletionTokens;
/// When set, the user deleted this config. The row is kept so the deletion
/// replicates through the normal config sync path — a hard delete would
/// leave every peer free to re-seed a bundled default it never saw removed
/// — and so the seeding passes can tell "deleted" apart from "missing".
/// Reads hide these rows unless a caller explicitly asks for them.
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiConfigModelCopyWith<AiConfigModel> get copyWith => _$AiConfigModelCopyWithImpl<AiConfigModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiConfigModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiConfigModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.providerModelId, providerModelId) || other.providerModelId == providerModelId)&&(identical(other.inferenceProviderId, inferenceProviderId) || other.inferenceProviderId == inferenceProviderId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.inputModalities, _inputModalities)&&const DeepCollectionEquality().equals(other.outputModalities, _outputModalities)&&(identical(other.isReasoningModel, isReasoningModel) || other.isReasoningModel == isReasoningModel)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.supportsFunctionCalling, supportsFunctionCalling) || other.supportsFunctionCalling == supportsFunctionCalling)&&(identical(other.geminiThinkingMode, geminiThinkingMode) || other.geminiThinkingMode == geminiThinkingMode)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.maxCompletionTokens, maxCompletionTokens) || other.maxCompletionTokens == maxCompletionTokens)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,providerModelId,inferenceProviderId,createdAt,const DeepCollectionEquality().hash(_inputModalities),const DeepCollectionEquality().hash(_outputModalities),isReasoningModel,publisher,supportsFunctionCalling,geminiThinkingMode,updatedAt,description,maxCompletionTokens,deletedAt);
}



}

/// @nodoc
abstract mixin class $AiConfigModelCopyWith<$Res> implements $AiConfigCopyWith<$Res> {
  factory $AiConfigModelCopyWith(AiConfigModel value, $Res Function(AiConfigModel) _then) = _$AiConfigModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String providerModelId, String inferenceProviderId, DateTime createdAt, List<Modality> inputModalities, List<Modality> outputModalities, bool isReasoningModel, String? publisher, bool supportsFunctionCalling, GeminiThinkingMode geminiThinkingMode, DateTime? updatedAt, String? description, int? maxCompletionTokens, DateTime? deletedAt
});




}
/// @nodoc
class _$AiConfigModelCopyWithImpl<$Res>
    implements $AiConfigModelCopyWith<$Res> {
  _$AiConfigModelCopyWithImpl(this._self, this._then);

  final AiConfigModel _self;
  final $Res Function(AiConfigModel) _then;

/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? providerModelId = null,Object? inferenceProviderId = null,Object? createdAt = null,Object? inputModalities = null,Object? outputModalities = null,Object? isReasoningModel = null,Object? publisher = freezed,Object? supportsFunctionCalling = null,Object? geminiThinkingMode = null,Object? updatedAt = freezed,Object? description = freezed,Object? maxCompletionTokens = freezed,Object? deletedAt = freezed,}) {
  return _then(AiConfigModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,providerModelId: null == providerModelId ? _self.providerModelId : providerModelId // ignore: cast_nullable_to_non_nullable
as String,inferenceProviderId: null == inferenceProviderId ? _self.inferenceProviderId : inferenceProviderId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,inputModalities: null == inputModalities ? _self._inputModalities : inputModalities // ignore: cast_nullable_to_non_nullable
as List<Modality>,outputModalities: null == outputModalities ? _self._outputModalities : outputModalities // ignore: cast_nullable_to_non_nullable
as List<Modality>,isReasoningModel: null == isReasoningModel ? _self.isReasoningModel : isReasoningModel // ignore: cast_nullable_to_non_nullable
as bool,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,supportsFunctionCalling: null == supportsFunctionCalling ? _self.supportsFunctionCalling : supportsFunctionCalling // ignore: cast_nullable_to_non_nullable
as bool,geminiThinkingMode: null == geminiThinkingMode ? _self.geminiThinkingMode : geminiThinkingMode // ignore: cast_nullable_to_non_nullable
as GeminiThinkingMode,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,maxCompletionTokens: freezed == maxCompletionTokens ? _self.maxCompletionTokens : maxCompletionTokens // ignore: cast_nullable_to_non_nullable
as int?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AiConfigPrompt implements AiConfig {
  const AiConfigPrompt({required this.id, required this.name, required this.systemMessage, required this.userMessage, required this.defaultModelId, required  List<String> modelIds, required this.createdAt, required this.useReasoning, required  List<InputDataType> requiredInputData, required this.aiResponseType, this.comment, this.updatedAt, this.description,  Map<String, String>? defaultVariables, this.category, this.archived = false, this.trackPreconfigured = false, this.preconfiguredPromptId, this.deletedAt,  String? $type}): _modelIds = modelIds,_requiredInputData = requiredInputData,_defaultVariables = defaultVariables,$type = $type ?? 'prompt';
  factory AiConfigPrompt.fromJson(Map<String, dynamic> json) => _$AiConfigPromptFromJson(json);

@override final  String id;
@override final  String name;
 final  String systemMessage;
 final  String userMessage;
 final  String defaultModelId;
 final  List<String> _modelIds;
 List<String> get modelIds {
  if (_modelIds is EqualUnmodifiableListView) return _modelIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_modelIds);
}

@override final  DateTime createdAt;
 final  bool useReasoning;
 final  List<InputDataType> _requiredInputData;
 List<InputDataType> get requiredInputData {
  if (_requiredInputData is EqualUnmodifiableListView) return _requiredInputData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requiredInputData);
}

 final  AiResponseType aiResponseType;
 final  String? comment;
@override final  DateTime? updatedAt;
@override final  String? description;
 final  Map<String, String>? _defaultVariables;
 Map<String, String>? get defaultVariables {
  final value = _defaultVariables;
  if (value == null) return null;
  if (_defaultVariables is EqualUnmodifiableMapView) return _defaultVariables;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  String? category;
@JsonKey() final  bool archived;
@JsonKey() final  bool trackPreconfigured;
 final  String? preconfiguredPromptId;
/// When set, the user deleted this config. The row is kept so the deletion
/// replicates through the normal config sync path — a hard delete would
/// leave every peer free to re-seed a bundled default it never saw removed
/// — and so the seeding passes can tell "deleted" apart from "missing".
/// Reads hide these rows unless a caller explicitly asks for them.
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiConfigPromptCopyWith<AiConfigPrompt> get copyWith => _$AiConfigPromptCopyWithImpl<AiConfigPrompt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiConfigPromptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiConfigPrompt&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.systemMessage, systemMessage) || other.systemMessage == systemMessage)&&(identical(other.userMessage, userMessage) || other.userMessage == userMessage)&&(identical(other.defaultModelId, defaultModelId) || other.defaultModelId == defaultModelId)&&const DeepCollectionEquality().equals(other.modelIds, _modelIds)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.useReasoning, useReasoning) || other.useReasoning == useReasoning)&&const DeepCollectionEquality().equals(other.requiredInputData, _requiredInputData)&&(identical(other.aiResponseType, aiResponseType) || other.aiResponseType == aiResponseType)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.defaultVariables, _defaultVariables)&&(identical(other.category, category) || other.category == category)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.trackPreconfigured, trackPreconfigured) || other.trackPreconfigured == trackPreconfigured)&&(identical(other.preconfiguredPromptId, preconfiguredPromptId) || other.preconfiguredPromptId == preconfiguredPromptId)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,systemMessage,userMessage,defaultModelId,const DeepCollectionEquality().hash(_modelIds),createdAt,useReasoning,const DeepCollectionEquality().hash(_requiredInputData),aiResponseType,comment,updatedAt,description,const DeepCollectionEquality().hash(_defaultVariables),category,archived,trackPreconfigured,preconfiguredPromptId,deletedAt]);
}



}

/// @nodoc
abstract mixin class $AiConfigPromptCopyWith<$Res> implements $AiConfigCopyWith<$Res> {
  factory $AiConfigPromptCopyWith(AiConfigPrompt value, $Res Function(AiConfigPrompt) _then) = _$AiConfigPromptCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String systemMessage, String userMessage, String defaultModelId, List<String> modelIds, DateTime createdAt, bool useReasoning, List<InputDataType> requiredInputData, AiResponseType aiResponseType, String? comment, DateTime? updatedAt, String? description, Map<String, String>? defaultVariables, String? category, bool archived, bool trackPreconfigured, String? preconfiguredPromptId, DateTime? deletedAt
});




}
/// @nodoc
class _$AiConfigPromptCopyWithImpl<$Res>
    implements $AiConfigPromptCopyWith<$Res> {
  _$AiConfigPromptCopyWithImpl(this._self, this._then);

  final AiConfigPrompt _self;
  final $Res Function(AiConfigPrompt) _then;

/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? systemMessage = null,Object? userMessage = null,Object? defaultModelId = null,Object? modelIds = null,Object? createdAt = null,Object? useReasoning = null,Object? requiredInputData = null,Object? aiResponseType = null,Object? comment = freezed,Object? updatedAt = freezed,Object? description = freezed,Object? defaultVariables = freezed,Object? category = freezed,Object? archived = null,Object? trackPreconfigured = null,Object? preconfiguredPromptId = freezed,Object? deletedAt = freezed,}) {
  return _then(AiConfigPrompt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,systemMessage: null == systemMessage ? _self.systemMessage : systemMessage // ignore: cast_nullable_to_non_nullable
as String,userMessage: null == userMessage ? _self.userMessage : userMessage // ignore: cast_nullable_to_non_nullable
as String,defaultModelId: null == defaultModelId ? _self.defaultModelId : defaultModelId // ignore: cast_nullable_to_non_nullable
as String,modelIds: null == modelIds ? _self._modelIds : modelIds // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,useReasoning: null == useReasoning ? _self.useReasoning : useReasoning // ignore: cast_nullable_to_non_nullable
as bool,requiredInputData: null == requiredInputData ? _self._requiredInputData : requiredInputData // ignore: cast_nullable_to_non_nullable
as List<InputDataType>,aiResponseType: null == aiResponseType ? _self.aiResponseType : aiResponseType // ignore: cast_nullable_to_non_nullable
as AiResponseType,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,defaultVariables: freezed == defaultVariables ? _self._defaultVariables : defaultVariables // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,trackPreconfigured: null == trackPreconfigured ? _self.trackPreconfigured : trackPreconfigured // ignore: cast_nullable_to_non_nullable
as bool,preconfiguredPromptId: freezed == preconfiguredPromptId ? _self.preconfiguredPromptId : preconfiguredPromptId // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AiConfigInferenceProfile implements AiConfig {
  const AiConfigInferenceProfile({required this.id, required this.name, required this.createdAt, required this.thinkingModelId, this.chatModelId, this.thinkingHighEndModelId, this.imageRecognitionModelId, this.transcriptionModelId, this.audioPostProcessingModelId, this.speechModelId, this.imageGenerationModelId, this.isDefault = false, this.desktopOnly = false, this.seedGeneration = 0,  List<SkillAssignment> skillAssignments = const [],  Map<ProfileThinkingSlot, GeminiThinkingMode> thinkingLevels = const <ProfileThinkingSlot, GeminiThinkingMode>{}, this.pinnedHostId, this.updatedAt, this.description, this.deletedAt,  String? $type}): _skillAssignments = skillAssignments,_thinkingLevels = thinkingLevels,$type = $type ?? 'inferenceProfile';
  factory AiConfigInferenceProfile.fromJson(Map<String, dynamic> json) => _$AiConfigInferenceProfileFromJson(json);

@override final  String id;
@override final  String name;
@override final  DateTime createdAt;
/// Model config id for agentic thinking (tool calling, reasoning).
 final  String thinkingModelId;
/// Optional model config id for interactive query chat. When unset,
/// chat uses the agent's resolved thinking model.
 final  String? chatModelId;
/// Model config id for high-end thinking tasks (e.g. coding prompt
/// generation) where quality matters more than speed/cost.
/// Falls back to the regular thinking model when not set.
 final  String? thinkingHighEndModelId;
/// Model config id for image recognition / vision tasks.
 final  String? imageRecognitionModelId;
/// Model config id for audio transcription.
 final  String? transcriptionModelId;
/// Optional model config id for audio post-processing: the step after a
/// transcription that corrects the transcript against the speech
/// dictionary and writes the recording's one-liner, TLDR and summary.
/// When unset, the step runs on the thinking model.
 final  String? audioPostProcessingModelId;
/// Optional model config id for speech synthesis: the cloud voice, such
/// as Voxtral TTS, that reads summaries and answers aloud. When unset,
/// read-aloud uses the on-device voice.
 final  String? speechModelId;
/// Model config id for image generation.
 final  String? imageGenerationModelId;
/// Whether this is a system-seeded default (non-deletable).
@JsonKey() final  bool isDefault;
/// Whether this profile requires a desktop environment (e.g. Ollama).
@JsonKey() final  bool desktopOnly;
/// Version of the bundled seed defaults already applied to this profile.
///
/// Persisting the generation makes default migrations one-shot. Once a
/// profile has been migrated, later user changes to its model slots are
/// never mistaken for an older bundled default on startup.
@JsonKey() final  int seedGeneration;
/// Skills assigned to this profile.
 final  List<SkillAssignment> _skillAssignments;
/// Skills assigned to this profile.
@JsonKey() List<SkillAssignment> get skillAssignments {
  if (_skillAssignments is EqualUnmodifiableListView) return _skillAssignments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skillAssignments);
}

/// How hard each slot's model thinks in this profile, so one model row
/// can think in one profile and answer straight away in another. A slot
/// without an entry keeps its model row's saved level.
 final  Map<ProfileThinkingSlot, GeminiThinkingMode> _thinkingLevels;
/// How hard each slot's model thinks in this profile, so one model row
/// can think in one profile and answer straight away in another. A slot
/// without an entry keeps its model row's saved level.
@JsonKey() Map<ProfileThinkingSlot, GeminiThinkingMode> get thinkingLevels {
  if (_thinkingLevels is EqualUnmodifiableMapView) return _thinkingLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_thinkingLevels);
}

/// Vector-clock host UUID of the device this profile is pinned to.
///
/// When set, the auto-trigger pipeline runs this profile's inference only
/// on the device whose `VectorClockService.getHost()` matches. Other
/// devices receiving a synced audio entry that references this profile
/// skip auto-triggering — preventing duplicate inference races between
/// multiple capable desktops.
///
/// Null means "no pin" — the auto-trigger does not claim entries for this
/// profile on any device. Manual inference is unaffected.
 final  String? pinnedHostId;
@override final  DateTime? updatedAt;
@override final  String? description;
/// When set, the user deleted this config. The row is kept so the deletion
/// replicates through the normal config sync path — a hard delete would
/// leave every peer free to re-seed a bundled default it never saw removed
/// — and so the seeding passes can tell "deleted" apart from "missing".
/// Reads hide these rows unless a caller explicitly asks for them.
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiConfigInferenceProfileCopyWith<AiConfigInferenceProfile> get copyWith => _$AiConfigInferenceProfileCopyWithImpl<AiConfigInferenceProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiConfigInferenceProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiConfigInferenceProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.thinkingModelId, thinkingModelId) || other.thinkingModelId == thinkingModelId)&&(identical(other.chatModelId, chatModelId) || other.chatModelId == chatModelId)&&(identical(other.thinkingHighEndModelId, thinkingHighEndModelId) || other.thinkingHighEndModelId == thinkingHighEndModelId)&&(identical(other.imageRecognitionModelId, imageRecognitionModelId) || other.imageRecognitionModelId == imageRecognitionModelId)&&(identical(other.transcriptionModelId, transcriptionModelId) || other.transcriptionModelId == transcriptionModelId)&&(identical(other.audioPostProcessingModelId, audioPostProcessingModelId) || other.audioPostProcessingModelId == audioPostProcessingModelId)&&(identical(other.speechModelId, speechModelId) || other.speechModelId == speechModelId)&&(identical(other.imageGenerationModelId, imageGenerationModelId) || other.imageGenerationModelId == imageGenerationModelId)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.desktopOnly, desktopOnly) || other.desktopOnly == desktopOnly)&&(identical(other.seedGeneration, seedGeneration) || other.seedGeneration == seedGeneration)&&const DeepCollectionEquality().equals(other.skillAssignments, _skillAssignments)&&const DeepCollectionEquality().equals(other.thinkingLevels, _thinkingLevels)&&(identical(other.pinnedHostId, pinnedHostId) || other.pinnedHostId == pinnedHostId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,createdAt,thinkingModelId,chatModelId,thinkingHighEndModelId,imageRecognitionModelId,transcriptionModelId,audioPostProcessingModelId,speechModelId,imageGenerationModelId,isDefault,desktopOnly,seedGeneration,const DeepCollectionEquality().hash(_skillAssignments),const DeepCollectionEquality().hash(_thinkingLevels),pinnedHostId,updatedAt,description,deletedAt]);
}



}

/// @nodoc
abstract mixin class $AiConfigInferenceProfileCopyWith<$Res> implements $AiConfigCopyWith<$Res> {
  factory $AiConfigInferenceProfileCopyWith(AiConfigInferenceProfile value, $Res Function(AiConfigInferenceProfile) _then) = _$AiConfigInferenceProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime createdAt, String thinkingModelId, String? chatModelId, String? thinkingHighEndModelId, String? imageRecognitionModelId, String? transcriptionModelId, String? audioPostProcessingModelId, String? speechModelId, String? imageGenerationModelId, bool isDefault, bool desktopOnly, int seedGeneration, List<SkillAssignment> skillAssignments, Map<ProfileThinkingSlot, GeminiThinkingMode> thinkingLevels, String? pinnedHostId, DateTime? updatedAt, String? description, DateTime? deletedAt
});




}
/// @nodoc
class _$AiConfigInferenceProfileCopyWithImpl<$Res>
    implements $AiConfigInferenceProfileCopyWith<$Res> {
  _$AiConfigInferenceProfileCopyWithImpl(this._self, this._then);

  final AiConfigInferenceProfile _self;
  final $Res Function(AiConfigInferenceProfile) _then;

/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? thinkingModelId = null,Object? chatModelId = freezed,Object? thinkingHighEndModelId = freezed,Object? imageRecognitionModelId = freezed,Object? transcriptionModelId = freezed,Object? audioPostProcessingModelId = freezed,Object? speechModelId = freezed,Object? imageGenerationModelId = freezed,Object? isDefault = null,Object? desktopOnly = null,Object? seedGeneration = null,Object? skillAssignments = null,Object? thinkingLevels = null,Object? pinnedHostId = freezed,Object? updatedAt = freezed,Object? description = freezed,Object? deletedAt = freezed,}) {
  return _then(AiConfigInferenceProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,thinkingModelId: null == thinkingModelId ? _self.thinkingModelId : thinkingModelId // ignore: cast_nullable_to_non_nullable
as String,chatModelId: freezed == chatModelId ? _self.chatModelId : chatModelId // ignore: cast_nullable_to_non_nullable
as String?,thinkingHighEndModelId: freezed == thinkingHighEndModelId ? _self.thinkingHighEndModelId : thinkingHighEndModelId // ignore: cast_nullable_to_non_nullable
as String?,imageRecognitionModelId: freezed == imageRecognitionModelId ? _self.imageRecognitionModelId : imageRecognitionModelId // ignore: cast_nullable_to_non_nullable
as String?,transcriptionModelId: freezed == transcriptionModelId ? _self.transcriptionModelId : transcriptionModelId // ignore: cast_nullable_to_non_nullable
as String?,audioPostProcessingModelId: freezed == audioPostProcessingModelId ? _self.audioPostProcessingModelId : audioPostProcessingModelId // ignore: cast_nullable_to_non_nullable
as String?,speechModelId: freezed == speechModelId ? _self.speechModelId : speechModelId // ignore: cast_nullable_to_non_nullable
as String?,imageGenerationModelId: freezed == imageGenerationModelId ? _self.imageGenerationModelId : imageGenerationModelId // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,desktopOnly: null == desktopOnly ? _self.desktopOnly : desktopOnly // ignore: cast_nullable_to_non_nullable
as bool,seedGeneration: null == seedGeneration ? _self.seedGeneration : seedGeneration // ignore: cast_nullable_to_non_nullable
as int,skillAssignments: null == skillAssignments ? _self._skillAssignments : skillAssignments // ignore: cast_nullable_to_non_nullable
as List<SkillAssignment>,thinkingLevels: null == thinkingLevels ? _self._thinkingLevels : thinkingLevels // ignore: cast_nullable_to_non_nullable
as Map<ProfileThinkingSlot, GeminiThinkingMode>,pinnedHostId: freezed == pinnedHostId ? _self.pinnedHostId : pinnedHostId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AiConfigSkill implements AiConfig {
  const AiConfigSkill({required this.id, required this.name, required this.createdAt, required this.skillType, required  List<Modality> requiredInputModalities, required this.systemInstructions, required this.userInstructions, this.contextPolicy = ContextPolicy.none, this.isPreconfigured = false, this.useReasoning = false, this.updatedAt, this.description, this.preferredModelId, this.deletedAt,  String? $type}): _requiredInputModalities = requiredInputModalities,$type = $type ?? 'skill';
  factory AiConfigSkill.fromJson(Map<String, dynamic> json) => _$AiConfigSkillFromJson(json);

@override final  String id;
@override final  String name;
@override final  DateTime createdAt;
 final  SkillType skillType;
 final  List<Modality> _requiredInputModalities;
 List<Modality> get requiredInputModalities {
  if (_requiredInputModalities is EqualUnmodifiableListView) return _requiredInputModalities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requiredInputModalities);
}

/// User-editable prose instructions for the system role.
/// Does NOT contain placeholders — the prompt builder wraps these
/// with the appropriate context based on `skillType` and
/// `contextPolicy` at runtime.
 final  String systemInstructions;
/// User-editable prose instructions for the user message.
/// Same rule: no placeholders, prompt builder handles injection.
 final  String userInstructions;
/// How much task context the prompt builder should inject.
@JsonKey() final  ContextPolicy contextPolicy;
/// Whether this is a system-seeded skill (non-deletable).
@JsonKey() final  bool isPreconfigured;
/// Whether the skill uses reasoning/extended thinking.
@JsonKey() final  bool useReasoning;
@override final  DateTime? updatedAt;
@override final  String? description;
/// The model a document skill writes with, an `AiConfigModel.id`; null
/// uses the task's profile. An older client drops it when it re-saves the
/// skill, which then falls back to the profile (ADR 0186).
 final  String? preferredModelId;
/// When set, the user deleted this config. The row is kept so the deletion
/// replicates through the normal config sync path — a hard delete would
/// leave every peer free to re-seed a bundled default it never saw removed
/// — and so the seeding passes can tell "deleted" apart from "missing".
/// Reads hide these rows unless a caller explicitly asks for them.
@override final  DateTime? deletedAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiConfigSkillCopyWith<AiConfigSkill> get copyWith => _$AiConfigSkillCopyWithImpl<AiConfigSkill>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiConfigSkillToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiConfigSkill&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.skillType, skillType) || other.skillType == skillType)&&const DeepCollectionEquality().equals(other.requiredInputModalities, _requiredInputModalities)&&(identical(other.systemInstructions, systemInstructions) || other.systemInstructions == systemInstructions)&&(identical(other.userInstructions, userInstructions) || other.userInstructions == userInstructions)&&(identical(other.contextPolicy, contextPolicy) || other.contextPolicy == contextPolicy)&&(identical(other.isPreconfigured, isPreconfigured) || other.isPreconfigured == isPreconfigured)&&(identical(other.useReasoning, useReasoning) || other.useReasoning == useReasoning)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.preferredModelId, preferredModelId) || other.preferredModelId == preferredModelId)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,createdAt,skillType,const DeepCollectionEquality().hash(_requiredInputModalities),systemInstructions,userInstructions,contextPolicy,isPreconfigured,useReasoning,updatedAt,description,preferredModelId,deletedAt);
}



}

/// @nodoc
abstract mixin class $AiConfigSkillCopyWith<$Res> implements $AiConfigCopyWith<$Res> {
  factory $AiConfigSkillCopyWith(AiConfigSkill value, $Res Function(AiConfigSkill) _then) = _$AiConfigSkillCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime createdAt, SkillType skillType, List<Modality> requiredInputModalities, String systemInstructions, String userInstructions, ContextPolicy contextPolicy, bool isPreconfigured, bool useReasoning, DateTime? updatedAt, String? description, String? preferredModelId, DateTime? deletedAt
});




}
/// @nodoc
class _$AiConfigSkillCopyWithImpl<$Res>
    implements $AiConfigSkillCopyWith<$Res> {
  _$AiConfigSkillCopyWithImpl(this._self, this._then);

  final AiConfigSkill _self;
  final $Res Function(AiConfigSkill) _then;

/// Create a copy of AiConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? skillType = null,Object? requiredInputModalities = null,Object? systemInstructions = null,Object? userInstructions = null,Object? contextPolicy = null,Object? isPreconfigured = null,Object? useReasoning = null,Object? updatedAt = freezed,Object? description = freezed,Object? preferredModelId = freezed,Object? deletedAt = freezed,}) {
  return _then(AiConfigSkill(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,skillType: null == skillType ? _self.skillType : skillType // ignore: cast_nullable_to_non_nullable
as SkillType,requiredInputModalities: null == requiredInputModalities ? _self._requiredInputModalities : requiredInputModalities // ignore: cast_nullable_to_non_nullable
as List<Modality>,systemInstructions: null == systemInstructions ? _self.systemInstructions : systemInstructions // ignore: cast_nullable_to_non_nullable
as String,userInstructions: null == userInstructions ? _self.userInstructions : userInstructions // ignore: cast_nullable_to_non_nullable
as String,contextPolicy: null == contextPolicy ? _self.contextPolicy : contextPolicy // ignore: cast_nullable_to_non_nullable
as ContextPolicy,isPreconfigured: null == isPreconfigured ? _self.isPreconfigured : isPreconfigured // ignore: cast_nullable_to_non_nullable
as bool,useReasoning: null == useReasoning ? _self.useReasoning : useReasoning // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,preferredModelId: freezed == preferredModelId ? _self.preferredModelId : preferredModelId // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
