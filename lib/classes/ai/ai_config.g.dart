// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiConfigInferenceProvider _$AiConfigInferenceProviderFromJson(
  Map<String, dynamic> json,
) => AiConfigInferenceProvider(
  id: json['id'] as String,
  baseUrl: json['baseUrl'] as String,
  apiKey: json['apiKey'] as String,
  name: json['name'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  inferenceProviderType: $enumDecode(
    _$InferenceProviderTypeEnumMap,
    json['inferenceProviderType'],
  ),
  apiKeyStorageKey: json['apiKeyStorageKey'] as String?,
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
  description: json['description'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  apiKeyCleared: json['apiKeyCleared'] as bool? ?? false,
  watchNewModels: json['watchNewModels'] as bool? ?? false,
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AiConfigInferenceProviderToJson(
  AiConfigInferenceProvider instance,
) => <String, dynamic>{
  'id': instance.id,
  'baseUrl': instance.baseUrl,
  'apiKey': instance.apiKey,
  'name': instance.name,
  'createdAt': instance.createdAt.toIso8601String(),
  'inferenceProviderType':
      _$InferenceProviderTypeEnumMap[instance.inferenceProviderType]!,
  'apiKeyStorageKey': instance.apiKeyStorageKey,
  'updatedAt': instance.updatedAt?.toIso8601String(),
  'description': instance.description,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'apiKeyCleared': instance.apiKeyCleared,
  'watchNewModels': instance.watchNewModels,
  'runtimeType': instance.$type,
};

const _$InferenceProviderTypeEnumMap = {
  InferenceProviderType.alibaba: 'alibaba',
  InferenceProviderType.anthropic: 'anthropic',
  InferenceProviderType.elevenLabs: 'elevenLabs',
  InferenceProviderType.gemini: 'gemini',
  InferenceProviderType.genericOpenAi: 'genericOpenAi',
  InferenceProviderType.lotti: 'lotti',
  InferenceProviderType.melious: 'melious',
  InferenceProviderType.mistral: 'mistral',
  InferenceProviderType.nebiusAiStudio: 'nebiusAiStudio',
  InferenceProviderType.omlx: 'omlx',
  InferenceProviderType.openAi: 'openAi',
  InferenceProviderType.openRouter: 'openRouter',
  InferenceProviderType.ollama: 'ollama',
  InferenceProviderType.voxtral: 'voxtral',
  InferenceProviderType.whisper: 'whisper',
  InferenceProviderType.sherpa: 'sherpa',
  InferenceProviderType.tinyAsr: 'tinyAsr',
};

AiConfigModel _$AiConfigModelFromJson(Map<String, dynamic> json) =>
    AiConfigModel(
      id: json['id'] as String,
      name: json['name'] as String,
      providerModelId: json['providerModelId'] as String,
      inferenceProviderId: json['inferenceProviderId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      inputModalities: (json['inputModalities'] as List<dynamic>)
          .map((e) => $enumDecode(_$ModalityEnumMap, e))
          .toList(),
      outputModalities: (json['outputModalities'] as List<dynamic>)
          .map((e) => $enumDecode(_$ModalityEnumMap, e))
          .toList(),
      isReasoningModel: json['isReasoningModel'] as bool,
      publisher: json['publisher'] as String?,
      supportsFunctionCalling:
          json['supportsFunctionCalling'] as bool? ?? false,
      geminiThinkingMode:
          $enumDecodeNullable(
            _$GeminiThinkingModeEnumMap,
            json['geminiThinkingMode'],
          ) ??
          GeminiThinkingMode.low,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      description: json['description'] as String?,
      maxCompletionTokens: (json['maxCompletionTokens'] as num?)?.toInt(),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AiConfigModelToJson(AiConfigModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'providerModelId': instance.providerModelId,
      'inferenceProviderId': instance.inferenceProviderId,
      'createdAt': instance.createdAt.toIso8601String(),
      'inputModalities': instance.inputModalities
          .map((e) => _$ModalityEnumMap[e]!)
          .toList(),
      'outputModalities': instance.outputModalities
          .map((e) => _$ModalityEnumMap[e]!)
          .toList(),
      'isReasoningModel': instance.isReasoningModel,
      'publisher': instance.publisher,
      'supportsFunctionCalling': instance.supportsFunctionCalling,
      'geminiThinkingMode':
          _$GeminiThinkingModeEnumMap[instance.geminiThinkingMode]!,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'description': instance.description,
      'maxCompletionTokens': instance.maxCompletionTokens,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$ModalityEnumMap = {
  Modality.text: 'text',
  Modality.audio: 'audio',
  Modality.image: 'image',
};

const _$GeminiThinkingModeEnumMap = {
  GeminiThinkingMode.minimal: 'minimal',
  GeminiThinkingMode.low: 'low',
  GeminiThinkingMode.medium: 'medium',
  GeminiThinkingMode.high: 'high',
};

AiConfigPrompt _$AiConfigPromptFromJson(Map<String, dynamic> json) =>
    AiConfigPrompt(
      id: json['id'] as String,
      name: json['name'] as String,
      systemMessage: json['systemMessage'] as String,
      userMessage: json['userMessage'] as String,
      defaultModelId: json['defaultModelId'] as String,
      modelIds: (json['modelIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      useReasoning: json['useReasoning'] as bool,
      requiredInputData: (json['requiredInputData'] as List<dynamic>)
          .map((e) => $enumDecode(_$InputDataTypeEnumMap, e))
          .toList(),
      aiResponseType: $enumDecode(
        _$AiResponseTypeEnumMap,
        json['aiResponseType'],
      ),
      comment: json['comment'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      description: json['description'] as String?,
      defaultVariables: (json['defaultVariables'] as Map<String, dynamic>?)
          ?.map((k, e) => MapEntry(k, e as String)),
      category: json['category'] as String?,
      archived: json['archived'] as bool? ?? false,
      trackPreconfigured: json['trackPreconfigured'] as bool? ?? false,
      preconfiguredPromptId: json['preconfiguredPromptId'] as String?,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AiConfigPromptToJson(AiConfigPrompt instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'systemMessage': instance.systemMessage,
      'userMessage': instance.userMessage,
      'defaultModelId': instance.defaultModelId,
      'modelIds': instance.modelIds,
      'createdAt': instance.createdAt.toIso8601String(),
      'useReasoning': instance.useReasoning,
      'requiredInputData': instance.requiredInputData
          .map((e) => _$InputDataTypeEnumMap[e]!)
          .toList(),
      'aiResponseType': _$AiResponseTypeEnumMap[instance.aiResponseType]!,
      'comment': instance.comment,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'description': instance.description,
      'defaultVariables': instance.defaultVariables,
      'category': instance.category,
      'archived': instance.archived,
      'trackPreconfigured': instance.trackPreconfigured,
      'preconfiguredPromptId': instance.preconfiguredPromptId,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$InputDataTypeEnumMap = {
  InputDataType.task: 'task',
  InputDataType.tasksList: 'tasksList',
  InputDataType.audioFiles: 'audioFiles',
  InputDataType.images: 'images',
};

const _$AiResponseTypeEnumMap = {
  AiResponseType.taskSummary: 'TaskSummary',
  AiResponseType.imageAnalysis: 'ImageAnalysis',
  AiResponseType.audioTranscription: 'AudioTranscription',
  AiResponseType.checklistUpdates: 'ChecklistUpdates',
  AiResponseType.promptGeneration: 'PromptGeneration',
  AiResponseType.imagePromptGeneration: 'ImagePromptGeneration',
  AiResponseType.imageGeneration: 'ImageGeneration',
  AiResponseType.audioSummary: 'AudioSummary',
  AiResponseType.pullRequestSummary: 'PullRequestSummary',
};

AiConfigInferenceProfile _$AiConfigInferenceProfileFromJson(
  Map<String, dynamic> json,
) => AiConfigInferenceProfile(
  id: json['id'] as String,
  name: json['name'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  thinkingModelId: json['thinkingModelId'] as String,
  chatModelId: json['chatModelId'] as String?,
  thinkingHighEndModelId: json['thinkingHighEndModelId'] as String?,
  imageRecognitionModelId: json['imageRecognitionModelId'] as String?,
  transcriptionModelId: json['transcriptionModelId'] as String?,
  audioPostProcessingModelId: json['audioPostProcessingModelId'] as String?,
  speechModelId: json['speechModelId'] as String?,
  imageGenerationModelId: json['imageGenerationModelId'] as String?,
  isDefault: json['isDefault'] as bool? ?? false,
  desktopOnly: json['desktopOnly'] as bool? ?? false,
  seedGeneration: (json['seedGeneration'] as num?)?.toInt() ?? 0,
  skillAssignments:
      (json['skillAssignments'] as List<dynamic>?)
          ?.map((e) => SkillAssignment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  thinkingLevels:
      (json['thinkingLevels'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          $enumDecode(_$ProfileThinkingSlotEnumMap, k),
          $enumDecode(_$GeminiThinkingModeEnumMap, e),
        ),
      ) ??
      const <ProfileThinkingSlot, GeminiThinkingMode>{},
  pinnedHostId: json['pinnedHostId'] as String?,
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
  description: json['description'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AiConfigInferenceProfileToJson(
  AiConfigInferenceProfile instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'createdAt': instance.createdAt.toIso8601String(),
  'thinkingModelId': instance.thinkingModelId,
  'chatModelId': instance.chatModelId,
  'thinkingHighEndModelId': instance.thinkingHighEndModelId,
  'imageRecognitionModelId': instance.imageRecognitionModelId,
  'transcriptionModelId': instance.transcriptionModelId,
  'audioPostProcessingModelId': instance.audioPostProcessingModelId,
  'speechModelId': instance.speechModelId,
  'imageGenerationModelId': instance.imageGenerationModelId,
  'isDefault': instance.isDefault,
  'desktopOnly': instance.desktopOnly,
  'seedGeneration': instance.seedGeneration,
  'skillAssignments': instance.skillAssignments,
  'thinkingLevels': instance.thinkingLevels.map(
    (k, e) => MapEntry(
      _$ProfileThinkingSlotEnumMap[k]!,
      _$GeminiThinkingModeEnumMap[e]!,
    ),
  ),
  'pinnedHostId': instance.pinnedHostId,
  'updatedAt': instance.updatedAt?.toIso8601String(),
  'description': instance.description,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'runtimeType': instance.$type,
};

const _$ProfileThinkingSlotEnumMap = {
  ProfileThinkingSlot.thinking: 'thinking',
  ProfileThinkingSlot.chat: 'chat',
  ProfileThinkingSlot.thinkingHighEnd: 'thinkingHighEnd',
  ProfileThinkingSlot.imageRecognition: 'imageRecognition',
  ProfileThinkingSlot.audioPostProcessing: 'audioPostProcessing',
};

AiConfigSkill _$AiConfigSkillFromJson(Map<String, dynamic> json) =>
    AiConfigSkill(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      skillType: $enumDecode(_$SkillTypeEnumMap, json['skillType']),
      requiredInputModalities:
          (json['requiredInputModalities'] as List<dynamic>)
              .map((e) => $enumDecode(_$ModalityEnumMap, e))
              .toList(),
      systemInstructions: json['systemInstructions'] as String,
      userInstructions: json['userInstructions'] as String,
      contextPolicy:
          $enumDecodeNullable(_$ContextPolicyEnumMap, json['contextPolicy']) ??
          ContextPolicy.none,
      isPreconfigured: json['isPreconfigured'] as bool? ?? false,
      useReasoning: json['useReasoning'] as bool? ?? false,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      description: json['description'] as String?,
      preferredModelId: json['preferredModelId'] as String?,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$AiConfigSkillToJson(AiConfigSkill instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'createdAt': instance.createdAt.toIso8601String(),
      'skillType': _$SkillTypeEnumMap[instance.skillType]!,
      'requiredInputModalities': instance.requiredInputModalities
          .map((e) => _$ModalityEnumMap[e]!)
          .toList(),
      'systemInstructions': instance.systemInstructions,
      'userInstructions': instance.userInstructions,
      'contextPolicy': _$ContextPolicyEnumMap[instance.contextPolicy]!,
      'isPreconfigured': instance.isPreconfigured,
      'useReasoning': instance.useReasoning,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'description': instance.description,
      'preferredModelId': instance.preferredModelId,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

const _$SkillTypeEnumMap = {
  SkillType.transcription: 'transcription',
  SkillType.imageAnalysis: 'imageAnalysis',
  SkillType.imageGeneration: 'imageGeneration',
  SkillType.promptGeneration: 'promptGeneration',
  SkillType.imagePromptGeneration: 'imagePromptGeneration',
  SkillType.audioSummary: 'audioSummary',
};

const _$ContextPolicyEnumMap = {
  ContextPolicy.none: 'none',
  ContextPolicy.dictionaryOnly: 'dictionaryOnly',
  ContextPolicy.taskSummary: 'taskSummary',
  ContextPolicy.fullTask: 'fullTask',
};
