part of 'skill_inference_runner.dart';

/// The text corrections are proposed for: the raw transcript just written.
/// When the recording's text is no longer this, it was edited since, and
/// nothing is proposed for it.
typedef _HeardText = ({EntryText? text});

/// The summary of a recording, and the composite step that checks its
/// transcript against the speech dictionary in the same call. A private
/// extension because it uses the runner's private deps.
extension _SkillInferenceRunnerRecording on SkillInferenceRunner {
  /// The post-processing that follows a transcription, or null when none
  /// does.
  ///
  /// - **A profile that switched the summary off gets none**, on any
  ///   transcriber: an audio-summary assignment with `automate: false` is the
  ///   profile form's "Summarize Recording" switch, turned off. A profile
  ///   with no such assignment at all follows the rules below.
  /// - **On a speech-to-text engine it otherwise always follows**, however the run
  ///   started — the AI menu, a category's automation, a check-in. Such an
  ///   engine cannot read the speech dictionary or the recording's context,
  ///   so the correction against them is part of transcribing at all. The
  ///   step is framed by what the recording belongs to — its task, or the
  ///   person, goal, project or event it was recorded for — and by the
  ///   speech dictionary alone when nothing frames it. An automated run uses
  ///   the profile's automated audio summary when it has one, and otherwise
  ///   the built-in summary, attributed to the automation that started it.
  /// - **Any other automated transcription** — a multimodal model that read
  ///   the dictionary and the context in its own prompt — chains the
  ///   profile's automated audio summary only: only
  ///   `ProfileAutomationService` sets a `skillAssignment`, and only after
  ///   the category's consent check. Started by hand, it chains nothing.
  AutomationResult? _audioSummaryFollowUp({
    required AutomationResult automationResult,
    required bool speechToText,
  }) {
    final profile = automationResult.resolvedProfile;
    if (profile == null) return null;
    // The profile's "Summarize Recording" switch, turned off, holds for every
    // transcriber: no summary, and no correction riding on it.
    final summaryAssignments = profile.skillAssignments.where(
      (a) => findBuiltInSkill(a.skillId)?.skillType == SkillType.audioSummary,
    );
    if (summaryAssignments.isNotEmpty &&
        !summaryAssignments.any((a) => a.automate)) {
      return null;
    }
    // A summary needs a post-processing model that can call its tool; with
    // none, no summary is scheduled and no correction follows the written
    // transcript for a call that `_summarizeRecording` would skip. A
    // post-processing model that does not resolve here is not judged by the
    // thinking model it would otherwise fall back to: the summary is still
    // scheduled, so its run reports the missing model.
    if (!profile.audioPostProcessingModelUnavailable &&
        profile.effectiveAudioPostProcessingModel?.supportsFunctionCalling ==
            false) {
      return null;
    }

    final automatedRun = automationResult.skillAssignment;
    final automatedSummary = automatedRun == null
        ? null
        : profile.skillAssignments
              .where((a) => a.automate)
              .map((a) => (assignment: a, skill: findBuiltInSkill(a.skillId)))
              .where((pair) => pair.skill?.skillType == SkillType.audioSummary)
              .firstOrNull;
    if (automatedSummary != null) {
      return AutomationResult(
        handled: true,
        skill: automatedSummary.skill,
        skillAssignment: automatedSummary.assignment,
        resolvedProfile: profile,
      );
    }

    if (!speechToText) return null;
    final summary = findBuiltInSkill(skillAudioSummaryId);
    if (summary == null) return null;
    return AutomationResult(
      handled: true,
      skill: summary,
      skillAssignment: automatedRun,
      resolvedProfile: profile,
    );
  }

  /// Runs [followUp] after a saved transcription. Failures never propagate:
  /// the transcript is persisted and is the valuable artifact, and a summary
  /// failure surfacing here would mark the transcription as failed and invite
  /// a retry that re-transcribes audio that transcribed fine.
  Future<void> _runFollowUpSummary({
    required String audioEntryId,
    required AutomationResult followUp,
    required String? linkedTaskId,
    required _HeardText? heardText,
    required List<String> knownTerms,
  }) async {
    try {
      await _runAudioSummary(
        audioEntryId: audioEntryId,
        automationResult: followUp,
        linkedTaskId: linkedTaskId,
        heardText: heardText,
        knownTerms: knownTerms,
      );
    } catch (error, stackTrace) {
      // The run reports through its status tracking; this is the seam that
      // protects a persisted transcript from a failure outside it.
      _loggingService.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: 'maybeRunAudioSummary',
      );
    }
  }

  /// Summarizes a recording in its task's context: a one-liner, a TLDR and a
  /// full summary, saved as an [AiResponseEntry] linked from the recording.
  ///
  /// The prompt is bounded by the recording, not the task: it carries this
  /// recording's text, the task's title and language, the task's current
  /// report, and the speech dictionary terms that reach the recording —
  /// never the task's log, the other recordings' transcripts or the linked
  /// tasks, which grow without limit.
  ///
  /// The same call reports where the transcript misheard a dictionary term
  /// ([recordingSummaryTool]). With [heardText] — a transcription by a
  /// speech-to-text engine, whose raw text was just written — those reports
  /// are kept on the transcript as proposals the user accepts or rejects, and
  /// the summary waits for the last decision ([_holdSummary]). Without it
  /// the dictionary stays out of the prompt: the text came from a model that
  /// read it itself, or its corrections are already decided.
  /// [fillEmptyText] gives a recording that has a transcript but no text yet
  /// — the state a composite step that never finished leaves — its raw words
  /// first, and then treats them as just heard.
  /// [knownTerms] — the names a check-in expects — are proposed like
  /// dictionary terms, but never learned into the dictionary.
  ///
  /// A recording with a correction still pending is never summarized: the
  /// run ends without a model call and leaves the summary waiting.
  Future<void> _runAudioSummary({
    required String audioEntryId,
    required AutomationResult automationResult,
    String? linkedTaskId,
    String? overrideModelId,
    GeminiThinkingMode? geminiThinkingMode,
    _HeardText? heardText,
    bool fillEmptyText = false,
    List<String> knownTerms = const [],
  }) async {
    final skill = automationResult.skill;
    final profile = automationResult.resolvedProfile;
    if (skill == null || profile == null) {
      throw StateError(
        'AutomationResult missing skill or profile for $audioEntryId: '
        'skill=${skill != null}, profile=${profile != null}',
      );
    }
    final heard =
        heardText ??
        (fillEmptyText ? await _fillEmptyText(audioEntryId) : null);
    final summarized = await _summarizeRecording(
      audioEntryId: audioEntryId,
      automationResult: automationResult,
      skill: skill,
      profile: profile,
      linkedTaskId: linkedTaskId,
      overrideModelId: overrideModelId,
      geminiThinkingMode: geminiThinkingMode,
      heard: heard,
      knownTerms: knownTerms,
    );
    if (summarized) return;
    // Nothing could stand: the text was edited or its corrections decided
    // meanwhile, or the answer used a dictionary term nobody said. Once more,
    // on the text as it is now and without the dictionary, which ends it
    // either way.
    await _summarizeRecording(
      audioEntryId: audioEntryId,
      automationResult: automationResult,
      skill: skill,
      profile: profile,
      linkedTaskId: linkedTaskId,
      overrideModelId: overrideModelId,
      geminiThinkingMode: geminiThinkingMode,
      heard: null,
      knownTerms: knownTerms,
    );
  }

  /// The model call and its persistence. False when nothing it had could
  /// stand and the recording has to be summarized again, without [heard].
  Future<bool> _summarizeRecording({
    required String audioEntryId,
    required AutomationResult automationResult,
    required AiConfigSkill skill,
    required ResolvedProfile profile,
    required String? linkedTaskId,
    required String? overrideModelId,
    required GeminiThinkingMode? geminiThinkingMode,
    required _HeardText? heard,
    required List<String> knownTerms,
  }) async {
    final correct = heard != null;
    final target = await _resolveAudioSummaryTarget(
      profile: profile,
      overrideModelId: overrideModelId,
    );
    final provider = target.provider;
    final modelId = target.modelId;
    // Only a post-processing model the profile names but this device cannot
    // resolve leaves the target empty — the thinking slot it otherwise falls
    // back to is required. Fail where the user sees it, through the status
    // tracking, instead of quietly running on the model they chose another
    // one over; the written transcript stays.
    if (provider == null || modelId == null) {
      await _withStatusTracking(
        entityId: audioEntryId,
        responseType: skill.skillType.toResponseType,
        subDomain: 'runAudioSummary',
        linkedTaskId: linkedTaskId,
        body: () async =>
            throw StateError('Audio post-processing model unavailable'),
      );
      return true;
    }
    final effectiveThinkingMode = _thinkingModeForTarget(
      target,
      geminiThinkingMode,
    );

    // The profile form constrains both slots this can resolve to — audio
    // post-processing and thinking — to tool-capable models, so this is an
    // assertion rather than a fallback: it only fires for a profile seeded
    // programmatically or a model row whose capability flag is wrong. Firing a pinned tool call at a model that cannot call tools
    // burns the call and returns nothing usable.
    if (target.model != null && !target.model!.supportsFunctionCalling) {
      _loggingService.log(
        LogDomain.ai,
        'Skipping audio summary for $audioEntryId: resolved model $modelId '
        'is not marked as supporting function calling',
        subDomain: 'runAudioSummary',
      );
      return true;
    }

    var stands = true;
    await _withStatusTracking(
      entityId: audioEntryId,
      responseType: skill.skillType.toResponseType,
      subDomain: 'runAudioSummary',
      linkedTaskId: linkedTaskId,
      body: () async {
        final entity = await _aiInputRepository.getEntity(audioEntryId);
        if (entity is! JournalAudio) {
          throw StateError('Entity $audioEntryId is not a JournalAudio');
        }

        // A summary of words the user has not settled would be read as
        // settled. With [heard] the call still runs, for its proposals.
        if (!correct && entity.pendingCorrections.isNotEmpty) {
          // Decided since that read, it can be summarized after all.
          stands = await _holdSummary(audioEntryId);
          return;
        }

        // An edit wins over the raw transcript, the precedence every other
        // consumer uses — except when correcting: the proposals are for the
        // newest transcript, which is the text just written.
        final entryContent = correct
            ? _latestTranscriptText(entity) ?? _resolveEntryContent(entity)
            : _resolveEntryContent(entity);
        final entries = correct
            ? withKnownTerms(
                await _promptBuilderHelper.getSpeechDictionaryEntries(entity),
                knownTerms,
              )
            : const <SpeechDictionaryEntry>[];
        // A note too short to summarize is still worth correcting.
        final worthIt =
            entryContent.length >= _audioSummaryMinChars ||
            (correct && entries.isNotEmpty);
        if (!worthIt) {
          _loggingService.log(
            LogDomain.ai,
            'Skipping audio summary for $audioEntryId: transcript is '
            '${entryContent.length} chars, under the '
            '$_audioSummaryMinChars minimum',
            subDomain: 'runAudioSummary',
          );
          return;
        }

        // Framed by what the recording belongs to, when anything.
        final subject = await _recordingContextResolver.subjectOf(
          audioEntryId,
          linkedTaskId: linkedTaskId,
        );
        final context = subject == null
            ? null
            : await _recordingContextResolver.contextFor(subject);

        const promptBuilder = SkillPromptBuilder();
        final promptResult = promptBuilder.build(
          skill: skill,
          entryContent: entryContent,
          taskContext: context?.headerJson,
          currentTaskSummary: context?.report,
          contextLabel: context?.label ?? 'Task',
          reportHeading: context?.reportHeading ?? 'Task Report',
          transcriptCorrection: recordingCorrectionPrompt(entries),
        );

        final start = DateTime.now();
        final responseId = uuid.v4();
        final attribution = await _beginAttribution(
          workType: AiWorkType.audioSummary,
          source: entity,
          output: AiArtifactReference(
            type: AiArtifactType.journalAiResponse,
            id: responseId,
          ),
          skill: skill,
          automationResult: automationResult,
          taskId: linkedTaskId,
        );
        // Each attempt gets its OWN collector: a single mutable slot shared
        // across the retry would let the second call's impact overwrite the
        // first's and silently drop a real provider charge from the ledger.
        Future<
          ({
            List<ToolCall> toolCalls,
            Usage? usage,
            MeliousCallImpact? impact,
          })
        >
        callModel(String userMessage) async {
          final collector = InferenceImpactCollector();
          final result = await _collectStream(
            _cloudRepository.generate(
              userMessage,
              model: modelId,
              temperature: null,
              baseUrl: provider.baseUrl,
              apiKey: provider.apiKey,
              provider: provider,
              systemMessage: promptResult.systemMessage,
              tools: [recordingSummaryTool],
              toolChoice: recordingSummaryToolChoiceFor(modelId),
              geminiThinkingMode: effectiveThinkingMode,
              impactCollector: collector,
            ),
          );
          return (
            toolCalls: result.toolCalls,
            usage: result.usage,
            impact: collector.impact,
          );
        }

        // One forced retry covers the common failure — a model that narrates
        // instead of calling, or leaves a tier out — without turning a
        // misbehaving model into an unbounded loop. Spend from both attempts
        // is billed, even when the retry fails too.
        var attempt = await callModel(promptResult.userMessage);
        var usage = attempt.usage;
        var impact = attempt.impact;
        RecordingSummary? result;
        EntrySummaryToolException? failure;
        try {
          result = parseRecordingSummaryToolCall(attempt.toolCalls);
        } on EntrySummaryToolException catch (first) {
          _loggingService.log(
            LogDomain.ai,
            'Audio summary tool call rejected for $audioEntryId '
            '(${first.reason}) — retrying once',
            subDomain: 'runAudioSummary',
          );
          attempt = await callModel(
            '${promptResult.userMessage}\n\n'
            'Your previous response was rejected: ${first.reason}. '
            'Call the $recordingSummaryToolName tool with all of its '
            'arguments and respond with nothing else.',
          );
          usage = SkillInferenceRunner._mergeUsage(usage, attempt.usage);
          impact = SkillInferenceRunner._mergeImpact(impact, attempt.impact);
          try {
            result = parseRecordingSummaryToolCall(attempt.toolCalls);
          } on EntrySummaryToolException catch (second) {
            failure = second;
          }
        }

        final attributionEnvelope = await _recordAttributedConsumption(
          attribution: attribution,
          entryId: audioEntryId,
          taskId: linkedTaskId,
          categoryId: entity.meta.categoryId,
          skillId: skill.id,
          provider: provider,
          modelId: modelId,
          responseType: skill.skillType.toResponseType,
          usage: usage,
          impact: impact,
          start: start,
          interactionKind: AiInteractionKind.textGeneration,
          requestText:
              '${promptResult.systemMessage}\n${promptResult.userMessage}',
          responseText: result?.summary.summary ?? '',
        );

        if (result == null) {
          throw failure!;
        }
        final summary = result.summary;

        if (correct) {
          final proposed = proposeRecordingCorrections(
            entryContent,
            result.corrections,
            entries,
          );
          _loggingService.log(
            LogDomain.ai,
            'Transcript corrections for $audioEntryId: ${proposed.length} of '
            '${result.corrections.length} proposed',
            subDomain: 'runAudioSummary',
          );
          final asks =
              proposed.isNotEmpty || entity.pendingCorrections.isNotEmpty;
          final withheld =
              asks &&
              await _saveProposals(
                audioEntryId: audioEntryId,
                heard: heard,
                proposed: proposed,
              );
          // Dropped with proposals: written in one call with them, it cannot
          // be trusted to keep to the words that were said.
          stands =
              withheld ||
              (!asks &&
                  !_usesUnsaidTerm(summary, entries, [
                    entryContent,
                    ?context?.headerJson,
                    ?context?.report,
                  ]));
          if (withheld || !stands) {
            await _finalizeAttribution(attributionEnvelope);
            return;
          }
        }

        // Re-read the source before persisting so a recording deleted
        // mid-run cannot leave a detached summary behind.
        final currentAudio =
            await EntityStateHelper.getCurrentEntityState<JournalAudio>(
              entityId: audioEntryId,
              aiInputRepo: _aiInputRepository,
              entityTypeName: 'audio summary',
              domainLogger: _loggingService,
            );
        if (currentAudio == null) {
          throw StateError('Audio entity $audioEntryId disappeared mid-run');
        }
        // Transcribed again, here or on another device, since it was read:
        // these words are no longer the settled ones.
        if (currentAudio.pendingCorrections.isNotEmpty) {
          await _holdSummary(audioEntryId);
          await _finalizeAttribution(attributionEnvelope);
          return;
        }

        // Linked to the AUDIO entry, never to the task: the summary is about
        // this recording, and the collapsed card resolves it by walking the
        // recording's linked responses.
        final aiResponse = await _aiInputRepository.createAiResponseEntry(
          id: responseId,
          data: AiResponseData(
            model: modelId,
            systemMessage: promptResult.systemMessage,
            prompt: promptResult.userMessage,
            thoughts: '',
            response: summary.summary,
            oneLiner: summary.oneLiner,
            tldr: summary.tldr,
            skillId: skill.id,
            type: skill.skillType.toResponseType,
            aiAttribution: attributionEnvelope,
          ),
          start: start,
          linkedId: audioEntryId,
          categoryId: entity.meta.categoryId,
        );
        if (aiResponse == null) {
          throw StateError('Failed to persist audio summary for $audioEntryId');
        }
        await _finalizeAttribution(attributionEnvelope);

        await _notifyParentTasksOfNestedResponse(
          sourceEntryId: audioEntryId,
          linkedTaskId: linkedTaskId,
          subDomain: 'runAudioSummary',
        );

        _loggingService.log(
          LogDomain.ai,
          'Skill-based audio summary completed for $audioEntryId '
          '(${summary.summary.length} chars)',
          subDomain: 'runAudioSummary',
        );
      },
    );
    return stands;
  }

  /// Gives a recording that has a transcript but no text its raw words, and
  /// answers with them; null when nothing was filled.
  Future<_HeardText?> _fillEmptyText(String audioEntryId) async {
    EntryText? filled;
    await _updateRecording(audioEntryId, (current) {
      filled = null;
      final text = _textAwaitsTranscript(current)
          ? _latestTranscriptText(current)
          : null;
      if (text == null) return null;
      filled = EntryText(plainText: text, markdown: text);
      return current.copyWith(entryText: filled);
    });
    return filled == null ? null : (text: filled);
  }

  /// Keeps [proposed] on the newest transcript and holds the summary back
  /// for them. Answers false, keeping nothing, when the recording's text is
  /// no longer [heard]: an edit made meanwhile, here or on another device, is
  /// the user's own wording.
  Future<bool> _saveProposals({
    required String audioEntryId,
    required _HeardText heard,
    required List<TranscriptCorrection> proposed,
  }) => _holdSummary(
    audioEntryId,
    corrections: (current, existing) => current.entryText == heard.text
        ? mergeCorrections(existing, proposed)
        : const [],
  );

  /// Marks the recording's summary as waiting for its corrections and
  /// deletes the ones it already has: they were written from other words, and
  /// every reader of a summary takes the newest one it finds. Answers false,
  /// changing nothing, when no correction is pending after all.
  ///
  /// [corrections] replaces the transcript's own in the same write, so none
  /// can be decided before the mark is there to act on.
  ///
  /// With [onlyIfSummarized] a recording nothing summarizes stays unmarked,
  /// so deciding its corrections starts no summary it never had.
  Future<bool> _holdSummary(
    String audioEntryId, {
    List<TranscriptCorrection> Function(
      JournalAudio current,
      List<TranscriptCorrection> existing,
    )?
    corrections,
    bool onlyIfSummarized = false,
  }) async {
    final earlier = [
      for (final entity
          in await _journalRepository.getLinkedEntitiesIncludingPrivate(
            linkedTo: audioEntryId,
          ))
        if (entity is AiResponseEntry &&
            entity.data.type == AiResponseType.audioSummary)
          entity.meta.id,
    ];
    if (onlyIfSummarized && earlier.isEmpty) return false;
    final held = await _updateRecording(audioEntryId, (current) {
      final transcript = current.newestTranscript;
      if (transcript == null) return null;
      final existing = transcript.corrections ?? const [];
      final kept = corrections?.call(current, existing) ?? existing;
      if (!kept.any((correction) => correction.isPending)) return null;
      return _withTranscript(
        current,
        transcript.copyWith(corrections: kept, summaryAwaitsReview: true),
      );
    });
    if (!held) return false;
    for (final id in earlier) {
      await _journalRepository.deleteJournalEntity(id);
    }
    return true;
  }

  /// Writes what [change] makes of the stored recording; [change] answers
  /// null to leave it alone. Answers whether it was written.
  ///
  /// The write is guarded on the re-read's version, like the transcript's
  /// own ([_saveTranscript]), and a refused write is re-read and retried. A
  /// write that never lands is logged, not thrown: the transcript is saved.
  Future<bool> _updateRecording(
    String audioEntryId,
    JournalAudio? Function(JournalAudio current) change,
  ) async {
    try {
      for (var attempt = 1; ; attempt++) {
        final current =
            await EntityStateHelper.getCurrentEntityState<JournalAudio>(
              entityId: audioEntryId,
              aiInputRepo: _aiInputRepository,
              entityTypeName: 'audio transcript text',
              domainLogger: _loggingService,
            );
        final updated = current == null ? null : change(current);
        if (updated == null) return false;
        if (await _journalRepository.updateJournalEntity(
          updated,
          onlyIfUnchanged: true,
        )) {
          return true;
        }
        if (attempt >= _transcriptSaveAttempts) {
          throw StateError(
            'Transcript text for $audioEntryId was not saved after '
            '$_transcriptSaveAttempts attempts',
          );
        }
      }
    } catch (error, stackTrace) {
      _loggingService.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: 'runTranscription.writeText',
      );
      return false;
    }
  }
}

/// [audio] with its newest transcript replaced by [transcript].
JournalAudio _withTranscript(JournalAudio audio, AudioTranscript transcript) {
  final newest = audio.newestTranscript;
  return audio.copyWith(
    data: audio.data.copyWith(
      transcripts: [
        for (final existing in audio.data.transcripts!)
          if (identical(existing, newest)) transcript else existing,
      ],
    ),
  );
}

/// Whether [summary] uses one of the [entries]' terms that none of [sources]
/// — the words said and what frames them — contains: a correction made
/// without being reported.
bool _usesUnsaidTerm(
  EntrySummary summary,
  List<SpeechDictionaryEntry> entries,
  List<String> sources,
) {
  final written = '${summary.oneLiner}\n${summary.tldr}\n${summary.summary}'
      .toLowerCase();
  final said = sources.join('\n').toLowerCase();
  return entries.any((entry) {
    final term = entry.term.toLowerCase();
    return wholeWords(term).hasMatch(written) && !said.contains(term);
  });
}

/// The text of [audio]'s newest transcript, or null when it has none.
String? _latestTranscriptText(JournalAudio audio) {
  final text = audio.newestTranscript?.transcript.trim();
  return text == null || text.isEmpty ? null : text;
}

/// Whether a recording's text is still waiting for its transcript: it has a
/// transcript but no text, as a composite step that never finished — or one
/// from before its raw text was written at once — leaves it.
bool _textAwaitsTranscript(JournalAudio audio) =>
    (audio.entryText?.plainText.trim().isEmpty ?? true) &&
    _latestTranscriptText(audio) != null;
