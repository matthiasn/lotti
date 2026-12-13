part of 'skill_inference_runner.dart';

/// The body of the prompt-generation run; the public method on SkillInferenceRunner forwards here.
extension _SkillTextRuns on SkillInferenceRunner {
  Future<void> _runPromptGeneration({
    required String entryId,
    required AutomationResult automationResult,
    String? linkedTaskId,
    List<ProcessedReferenceImage>? referenceImages,
    String? overrideModelId,
    GeminiThinkingMode? geminiThinkingMode,
  }) async {
    final skill = automationResult.skill;
    final profile = automationResult.resolvedProfile;
    if (skill == null || profile == null) {
      throw StateError(
        'AutomationResult missing skill or profile for $entryId: '
        'skill=${skill != null}, profile=${profile != null}',
      );
    }
    final target = await _resolvePromptGenerationTarget(
      profile: profile,
      overrideModelId: overrideModelId,
    );
    // Unlike the optional transcription/image slots, the prompt-generation
    // fallback is the profile's required thinking slot, so the resolved
    // target always carries a provider and model id.
    final modelId = target.modelId!;
    final effectiveThinkingMode = _thinkingModeForTarget(
      target,
      geminiThinkingMode,
    );

    await _withStatusTracking(
      entityId: entryId,
      responseType: skill.skillType.toResponseType,
      subDomain: 'runPromptGeneration',
      linkedTaskId: linkedTaskId,
      body: () async {
        // 1. Fetch the source entity.
        final entity = await _aiInputRepository.getEntity(entryId);
        if (entity == null) {
          throw StateError('Entity $entryId not found for prompt generation');
        }
        if (entity is! JournalAudio && entity is! JournalEntry) {
          throw StateError(
            'Entity $entryId is not a JournalAudio or JournalEntry '
            '(got ${entity.runtimeType}); prompt generation requires a '
            'text-bearing entry',
          );
        }

        // 2. Extract the entry content (transcript or typed text).
        final entryContent = _resolveEntryContent(entity);

        final responseId = uuid.v4();
        final generated = await _generatePrompt(
          skill: skill,
          automationResult: automationResult,
          target: target,
          thinkingMode: effectiveThinkingMode,
          source: entity,
          entryContent: entryContent,
          taskId: linkedTaskId,
          output: AiArtifactReference(
            type: AiArtifactType.journalAiResponse,
            id: responseId,
          ),
          referenceImages: referenceImages,
        );
        final start = generated.start;
        final attributionEnvelope = generated.attributionEnvelope;
        final promptResult = generated.promptResult;

        final response = generated.response;
        if (response.isEmpty) {
          throw StateError(
            'Empty prompt generation response for $entryId',
          );
        }

        // 7. Save result as AiResponseEntry. The response type is derived
        // from the skill so the same runner can serve both
        // `promptGeneration` and `imagePromptGeneration` skills without
        // mislabelling persisted responses. The `skillId` lets the UI
        // distinguish sibling prompt-generation skills (coding / design /
        // research) that share the same response type.
        final data = AiResponseData(
          model: modelId,
          systemMessage: promptResult.systemMessage,
          prompt: promptResult.userMessage,
          thoughts: '',
          response: response,
          skillId: skill.id,
          type: skill.skillType.toResponseType,
          aiAttribution: attributionEnvelope,
        );

        // Coding prompts attach to the parent task (like cover art) so each
        // generated prompt becomes part of the task context and later prompts
        // can build on earlier ones. Scoped to `SkillType.promptGeneration`
        // (coding / design / research); image-prompt generation keeps its
        // entry link. Falls back to the source entry when there is no parent
        // task.
        final linkedId =
            skill.skillType == SkillType.promptGeneration &&
                linkedTaskId != null
            ? linkedTaskId
            : entryId;

        final aiResponse = attributionEnvelope == null
            ? await _aiInputRepository.createAiResponseEntry(
                data: data,
                start: start,
                linkedId: linkedId,
                categoryId: entity.meta.categoryId,
              )
            : await _aiInputRepository.createAiResponseEntry(
                id: responseId,
                data: data,
                start: start,
                linkedId: linkedId,
                categoryId: entity.meta.categoryId,
              );
        if (aiResponse == null) {
          throw StateError('Failed to persist generated prompt for $entryId');
        }
        await _finalizeAttribution(attributionEnvelope);

        // Additionally link the coding prompt back to the source entry so it
        // shows in both the task's and the originating audio/text entry's
        // linked-entries lists. Skipped when the primary link already IS the
        // source entry (no parent task, or image-prompt generation), which
        // would otherwise create a duplicate self-link.
        //
        // Isolated in its own try/catch: the prompt is already persisted and
        // linked to the task, so a failed back-link must not propagate to
        // `_withStatusTracking` and mark the whole run as `error` — that would
        // risk a user-triggered retry creating a duplicate prompt. Log and
        // move on instead.
        if (linkedId != entryId) {
          try {
            final linked = await _aiInputRepository.createLink(
              fromId: entryId,
              toId: aiResponse.id,
            );
            if (!linked) {
              _loggingService.log(
                LogDomain.ai,
                'Secondary link from $entryId to ${aiResponse.id} not created',
                subDomain: 'runPromptGeneration',
              );
            }
          } catch (error, stackTrace) {
            _loggingService.error(
              LogDomain.ai,
              error,
              stackTrace: stackTrace,
              subDomain: 'runPromptGeneration',
              message:
                  'Secondary link from $entryId to ${aiResponse.id} failed',
            );
          }
        }

        _loggingService.log(
          LogDomain.ai,
          'Skill-based prompt generation completed for $entryId '
          '(${response.length} chars)',
          subDomain: 'runPromptGeneration',
        );
      },
    );
  }

  /// Writes [skill]'s text for task [taskId] on the profile's high-end
  /// thinking slot, and returns it unsaved: the caller stores it where
  /// [output] names — a task document version the task agent writes.
  ///
  /// [request] is what the user asked for, in the agent's words, framed by
  /// the task's context — whose log carries the recording or note the request
  /// came in. Throws a [StateError] when the profile has no high-end model or
  /// the model answers with nothing.
  Future<SkillDocumentDraft> _generateTaskDocument({
    required AiConfigSkill skill,
    required ResolvedProfile profile,
    required String taskId,
    required String request,
    required AiArtifactReference output,
    Set<DocumentSource>? sources,
  }) async {
    final target = await _documentTarget(skill, profile);
    final task = await _aiInputRepository.getEntity(taskId);
    if (task == null) {
      throw StateError('Task $taskId not found for document generation');
    }
    // The format is the code's, not the skill's: a user's instructions may
    // leave it out, and the document needs its summary and body apart.
    final framed = skill.copyWith(
      systemInstructions:
          '${skill.systemInstructions}\n\n$documentSkillOutputFormat',
    );
    final generated = await _generatePrompt(
      skill: framed,
      automationResult: AutomationResult(
        handled: true,
        resolvedProfile: profile,
        skill: framed,
      ),
      target: target,
      thinkingMode: _thinkingModeForTarget(target, null),
      source: task,
      entryContent: request,
      taskId: taskId,
      output: output,
      sources: sources,
    );
    final response = generated.response;
    if (response.isEmpty) {
      throw StateError('Empty document generation response for $taskId');
    }
    // Finalized before the caller writes: the call was paid for either way.
    await _finalizeAttribution(generated.attributionEnvelope);
    final summary = generatedPromptSummarySection
        .firstMatch(response)
        ?.group(1)
        ?.trim();
    return SkillDocumentDraft(
      markdown: generatedPromptBody(response),
      summary: summary == null || summary.isEmpty ? null : summary,
      oneLiner: generatedDocumentOneLiner(response),
      sources: generated.sources,
    );
  }

  /// The model [skill] writes with: its own where it names one, else
  /// [profile]'s high-end thinking model. Neither falls back to another: a
  /// missing one throws [DocumentModelUnavailable] before any call.
  Future<_InferenceTarget> _documentTarget(
    AiConfigSkill skill,
    ResolvedProfile profile,
  ) async {
    final assigned = skill.preferredModelId;
    if (assigned == null) {
      final provider = profile.thinkingHighEndProvider;
      final modelId = profile.thinkingHighEndModelId;
      if (provider == null || modelId == null) {
        throw const DocumentModelUnavailable(
          DocumentModelProblem.noHighEndModel,
        );
      }
      return (
        provider: provider,
        modelId: modelId,
        model: profile.thinkingHighEndModel,
      );
    }
    final repository = _ref.read(aiConfigRepositoryProvider);
    final model = await repository.getConfigById(assigned);
    final provider = model is AiConfigModel
        ? await repository.getConfigById(model.inferenceProviderId)
        : null;
    if (model is! AiConfigModel || provider is! AiConfigInferenceProvider) {
      throw const DocumentModelUnavailable(
        DocumentModelProblem.assignedModelUnavailable,
      );
    }
    return (provider: provider, modelId: model.providerModelId, model: model);
  }

  /// The call every prompt skill makes: [entryContent] framed by the task's
  /// context, sent to [target], its usage recorded against [output].
  ///
  /// The category brief rides along so the prompt is framed by the same
  /// knowledge a task-agent wake is, and a coding prompt also gets the task's
  /// pull requests, refreshed from GitHub for it. [referenceImages] go along
  /// only when the target accepts chat images; an empty selection is the
  /// text-only request.
  Future<
    ({
      String response,
      DateTime start,
      AiWorkAttribution? attributionEnvelope,
      SkillPromptResult promptResult,
      Set<DocumentSource> sources,
    })
  >
  _generatePrompt({
    required AiConfigSkill skill,
    required AutomationResult automationResult,
    required _InferenceTarget target,
    required GeminiThinkingMode? thinkingMode,
    required JournalEntity source,
    required String entryContent,
    required String? taskId,
    required AiArtifactReference output,
    List<ProcessedReferenceImage>? referenceImages,
    Set<DocumentSource>? sources,
  }) async {
    final provider = target.provider!;
    final modelId = target.modelId!;
    final entryId = source.id;
    // Null allows every source; a document's review card may narrow it.
    bool allowed(DocumentSource kind) => sources?.contains(kind) ?? true;
    final (
      String? taskContext,
      String? linkedTasks,
      String? categoryKnowledge,
      String? pullRequests,
    ) = taskId != null
        ? await (
            _aiInputRepository.buildTaskDetailsJson(id: taskId),
            allowed(DocumentSource.linkedTasks)
                ? _aiInputRepository.buildLinkedTasksJson(taskId)
                : Future<String?>.value(),
            allowed(DocumentSource.categoryKnowledge)
                ? _aiInputRepository.buildCategoryKnowledge(taskId)
                : Future<String?>.value(),
            SkillInferenceRunner._carriesPullRequests(skill) &&
                    allowed(DocumentSource.pullRequests)
                ? _pullRequestContext(taskId)
                : Future<String?>.value(),
          ).wait
        : (null, null, null, null);
    bool held(String? context) => context != null && context.trim().isNotEmpty;
    final read = {
      if (_holdsLinkedTask(linkedTasks)) DocumentSource.linkedTasks,
      if (held(categoryKnowledge)) DocumentSource.categoryKnowledge,
      if (held(pullRequests)) DocumentSource.pullRequests,
    };

    const promptBuilder = SkillPromptBuilder();
    final promptResult = promptBuilder.build(
      skill: skill,
      entryContent: entryContent,
      taskContext: taskContext,
      linkedTasks: linkedTasks,
      categoryKnowledge: categoryKnowledge,
      pullRequests: pullRequests,
    );

    final start = DateTime.now();
    final attribution = await _beginAttribution(
      workType: SkillInferenceRunner._textWorkType(skill),
      source: source,
      output: output,
      skill: skill,
      automationResult: automationResult,
      taskId: taskId,
    );
    final impactCollector = InferenceImpactCollector();
    final requestedImageCount = referenceImages?.length ?? 0;
    final resolvedModel = target.model;
    final selectedImages =
        resolvedModel != null &&
            supportsChatImageInput(
              model: resolvedModel,
              provider: target.provider,
            )
        ? referenceImages ?? const []
        : const <ProcessedReferenceImage>[];
    if (requestedImageCount > 0 && selectedImages.isEmpty) {
      _loggingService.log(
        LogDomain.ai,
        resolvedModel == null
            ? 'Dropping $requestedImageCount selected image(s) for '
                  '$entryId: model metadata is unavailable for $modelId'
            : 'Dropping $requestedImageCount selected image(s) for '
                  '$entryId: resolved model $modelId does not accept '
                  'chat images',
        subDomain: 'runPromptGeneration',
      );
    }
    final responseStream = selectedImages.isEmpty
        ? _cloudRepository.generate(
            promptResult.userMessage,
            model: modelId,
            temperature: null,
            baseUrl: provider.baseUrl,
            apiKey: provider.apiKey,
            provider: provider,
            systemMessage: promptResult.systemMessage,
            geminiThinkingMode: thinkingMode,
            impactCollector: impactCollector,
          )
        : _cloudRepository.generateWithImages(
            promptResult.userMessage,
            model: modelId,
            temperature: null,
            baseUrl: provider.baseUrl,
            apiKey: provider.apiKey,
            provider: provider,
            systemMessage: promptResult.systemMessage,
            images: selectedImages
                .map((image) => image.base64Data)
                .toList(growable: false),
            geminiThinkingMode: thinkingMode,
            impactCollector: impactCollector,
          );

    // 6. Collect streaming response.
    final collected = await _collectStream(responseStream);

    final attributionEnvelope = await _recordAttributedConsumption(
      attribution: attribution,
      entryId: entryId,
      taskId: taskId,
      categoryId: source.meta.categoryId,
      skillId: skill.id,
      provider: provider,
      modelId: modelId,
      responseType: skill.skillType.toResponseType,
      usage: collected.usage,
      impact: impactCollector.impact,
      start: start,
      interactionKind: AiInteractionKind.textGeneration,
      requestText: '${promptResult.systemMessage}\n${promptResult.userMessage}',
      responseText: collected.content,
    );

    return (
      response: collected.content.trim(),
      start: start,
      attributionEnvelope: attributionEnvelope,
      promptResult: promptResult,
      sources: read,
    );
  }
}

/// Whether [linkedTasksJson] names a linked task: an unlinked task's JSON
/// still holds its two empty lists.
bool _holdsLinkedTask(String? linkedTasksJson) {
  if (linkedTasksJson == null) return false;
  final Object? data;
  try {
    data = jsonDecode(linkedTasksJson);
  } on FormatException {
    return linkedTasksJson.trim().isNotEmpty;
  }
  return data is Map &&
      [data['linked_from'], data['linked_to']].any(
        (tasks) => tasks is List && tasks.isNotEmpty,
      );
}
