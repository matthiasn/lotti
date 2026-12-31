part of 'skill_inference_runner.dart';

/// The writing call of a task document; the public method on
/// SkillInferenceRunner forwards here.
extension _SkillTextRuns on SkillInferenceRunner {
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
    List<String>? imageIds,
    GeminiThinkingMode? thinkingMode,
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
      thinkingMode: _thinkingModeForTarget(target, thinkingMode),
      source: task,
      entryContent: request,
      taskId: taskId,
      output: output,
      sources: sources,
      imageIds: imageIds,
    );
    final response = generated.response;
    // The call was paid for even if there is no usable document body.
    await _finalizeAttribution(generated.attributionEnvelope);
    final markdown = generatedPromptBody(response);
    if (markdown.trim().isEmpty) {
      throw StateError('Empty document generation response for $taskId');
    }
    final summary = generatedPromptSummarySection
        .firstMatch(response)
        ?.group(1)
        ?.trim();
    return SkillDocumentDraft(
      markdown: markdown,
      summary: summary == null || summary.isEmpty ? null : summary,
      oneLiner: generatedDocumentOneLiner(response),
      sources: generated.sources,
      modelId: target.modelId,
    );
  }

  /// See [SkillInferenceRunner.summarizeTaskDocument].
  Future<DocumentTextSummary> _summarizeTaskDocument({
    required ResolvedProfile profile,
    required String taskId,
    required String title,
    required String markdown,
    required AiArtifactReference output,
  }) async {
    final task = await _aiInputRepository.getEntity(taskId);
    if (task == null) {
      throw StateError('Task $taskId not found for a document summary');
    }
    final skill = documentSummarySkill;
    final response = await _attributedTextCall(
      skill: skill,
      profile: profile,
      provider: profile.thinkingProvider,
      modelId: profile.thinkingModelId,
      model: profile.thinkingModel,
      source: task,
      taskId: taskId,
      userMessage:
          '${skill.userInstructions}\n\nTitle: $title\n\n'
          '<document>\n$markdown\n</document>',
      output: output,
      // Nobody asked for this call: it follows a save, so it is recorded as
      // automation's, not as the user's request.
      automatic: true,
      errorCode: 'document_summary_failed',
      errorSummary: 'Describing a hand-written document failed.',
      subDomain: 'summarizeTaskDocument',
    );
    final summary = generatedPromptSummarySection
        .firstMatch(response)
        ?.group(1)
        ?.trim();
    return (
      oneLiner: generatedDocumentOneLiner(response),
      summary: summary == null || summary.isEmpty ? null : summary,
    );
  }

  /// See [SkillInferenceRunner.writeEventReport].
  Future<String> _writeEventReport({
    required ResolvedProfile profile,
    required JournalEvent event,
    required String sources,
    required AiArtifactReference output,
  }) {
    final highEndProvider = profile.thinkingHighEndProvider;
    final highEndModelId = profile.thinkingHighEndModelId;
    final hasHighEnd = highEndProvider != null && highEndModelId != null;
    return _attributedTextCall(
      skill: eventReportSkill,
      profile: profile,
      provider: hasHighEnd ? highEndProvider : profile.thinkingProvider,
      modelId: hasHighEnd ? highEndModelId : profile.thinkingModelId,
      model: hasHighEnd ? profile.thinkingHighEndModel : profile.thinkingModel,
      source: event,
      taskId: null,
      userMessage: '${eventReportSkill.userInstructions}\n\n$sources',
      output: output,
      automatic: false,
      errorCode: 'event_report_failed',
      errorSummary: 'Writing the report on an event failed.',
      subDomain: 'writeEventReport',
    );
  }

  /// One call of [modelId] at [provider] with [skill]'s instructions and [userMessage]:
  /// its trimmed answer, the usage attributed to [output] and accounted to
  /// [source], also when the call fails.
  Future<String> _attributedTextCall({
    required AiConfigSkill skill,
    required ResolvedProfile profile,
    required AiConfigInferenceProvider provider,
    required String modelId,
    required AiConfigModel? model,
    required JournalEntity source,
    required String? taskId,
    required String userMessage,
    required AiArtifactReference output,
    required bool automatic,
    required String errorCode,
    required String errorSummary,
    required String subDomain,
  }) async {
    final systemMessage = skill.systemInstructions;
    final start = DateTime.now();
    final attribution = await _beginAttribution(
      workType: AiWorkType.textGeneration,
      source: source,
      output: output,
      skill: skill,
      automationResult: AutomationResult(
        handled: true,
        resolvedProfile: profile,
        skill: skill,
        skillAssignment: automatic
            ? SkillAssignment(skillId: skill.id, automate: true)
            : null,
      ),
      taskId: taskId,
    );
    final impactCollector = InferenceImpactCollector();
    Future<void> account({
      required String responseText,
      Usage? usage,
      AiWorkStatus status = AiWorkStatus.succeeded,
      String? errorCode,
      String? errorSummary,
    }) async => _finalizeAttribution(
      await _recordAttributedConsumption(
        attribution: attribution,
        entryId: source.id,
        taskId: taskId,
        categoryId: source.meta.categoryId,
        skillId: skill.id,
        provider: provider,
        modelId: modelId,
        responseType: skill.skillType.toResponseType,
        usage: usage,
        impact: impactCollector.impact,
        start: start,
        interactionKind: AiInteractionKind.textGeneration,
        requestText: '$systemMessage\n$userMessage',
        responseText: responseText,
        status: status,
        errorCode: errorCode,
        errorSummary: errorSummary,
      ),
    );
    final collected =
        await _collectStream(
          _cloudRepository.generate(
            userMessage,
            model: modelId,
            temperature: null,
            baseUrl: provider.baseUrl,
            apiKey: provider.apiKey,
            provider: provider,
            systemMessage: systemMessage,
            geminiThinkingMode: _thinkingModeForTarget(
              (provider: provider, modelId: modelId, model: model),
              null,
            ),
            impactCollector: impactCollector,
          ),
        ).onError<Object>((error, stackTrace) async {
          // The call is over, so its attribution is closed as failed: an
          // open one would stay in memory for as long as the app runs. The
          // caller is told of the call's own failure, whatever closing does.
          try {
            await account(
              responseText: '',
              status: AiWorkStatus.failed,
              errorCode: errorCode,
              errorSummary: errorSummary,
            );
          } catch (accountingError, accountingStackTrace) {
            _loggingService.error(
              LogDomain.ai,
              accountingError,
              stackTrace: accountingStackTrace,
              subDomain: '$subDomain.accounting',
            );
          }
          Error.throwWithStackTrace(error, stackTrace);
        });
    await account(responseText: collected.content, usage: collected.usage);
    return collected.content.trim();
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
  /// knowledge a task-agent wake is, as is the task's project: its state and
  /// its project agent's latest summary, both read on this device. A coding
  /// prompt also gets the task's pull requests, refreshed from GitHub for it.
  /// [imageIds] name images the model is shown with the text; one that is
  /// gone or unreadable is left out.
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
    Set<DocumentSource>? sources,
    List<String>? imageIds,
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
      String? projectContext,
    ) = taskId != null
        ? await (
            _aiInputRepository.buildTaskDetailsJson(id: taskId),
            allowed(DocumentSource.linkedTasks)
                ? _aiInputRepository.buildLinkedTasksJson(taskId)
                : Future<String?>.value(),
            allowed(DocumentSource.categoryKnowledge)
                ? _aiInputRepository.buildCategoryKnowledge(taskId)
                : Future<String?>.value(),
            documentSkillUsesPullRequests(skill.id) &&
                    allowed(DocumentSource.pullRequests)
                ? _pullRequestContext(taskId)
                : Future<String?>.value(),
            allowed(DocumentSource.project)
                ? _aiInputRepository
                      .buildProjectContextJsonForTask(
                        taskId,
                        requireReport: false,
                      )
                      // `{}` is a task in no project: nothing to frame it.
                      .then((json) => json == '{}' ? null : json)
                : Future<String?>.value(),
          ).wait
        : (null, null, null, null, null);
    bool held(String? context) => context != null && context.trim().isNotEmpty;
    final read = {
      if (_holdsLinkedTask(linkedTasks)) DocumentSource.linkedTasks,
      if (held(categoryKnowledge)) DocumentSource.categoryKnowledge,
      if (held(pullRequests)) DocumentSource.pullRequests,
      if (held(projectContext)) DocumentSource.project,
    };

    const promptBuilder = SkillPromptBuilder();
    final promptResult = promptBuilder.build(
      skill: skill,
      entryContent: entryContent,
      taskContext: taskContext,
      linkedTasks: linkedTasks,
      categoryKnowledge: categoryKnowledge,
      pullRequests: pullRequests,
      projectContext: projectContext,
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
    final images = <String>[];
    for (final id in imageIds ?? const <String>[]) {
      if (await _aiInputRepository.getEntity(id)
          case final JournalImage image) {
        try {
          images.addAll(await _prepareImageData(image));
        } on FileSystemException catch (error, stackTrace) {
          // An unreadable image is left out; the document is still written.
          _loggingService.error(
            LogDomain.ai,
            error,
            stackTrace: stackTrace,
            subDomain: _logTag,
            message: 'Image $id left out of the document call',
          );
        }
      }
    }
    final impactCollector = InferenceImpactCollector();
    final responseStream = images.isEmpty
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
            images: images,
            provider: provider,
            systemMessage: promptResult.systemMessage,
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

/// Whether [linkedTasksJson] (`AiInputRepository.buildLinkedTasksJson`, always
/// JSON) names a linked task: an unlinked task's still holds two empty lists.
bool _holdsLinkedTask(String? linkedTasksJson) {
  if (linkedTasksJson == null) return false;
  final data = jsonDecode(linkedTasksJson);
  return data is Map &&
      [data['linked_from'], data['linked_to']].any(
        (tasks) => tasks is List && tasks.isNotEmpty,
      );
}
