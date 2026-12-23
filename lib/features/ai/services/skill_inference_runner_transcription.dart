part of 'skill_inference_runner.dart';

/// Transcription for [SkillInferenceRunner]: transcribe-and-summarize, saving the transcript, and the follow-up audio summary. A private extension because they use the runner's private deps and are driven by runTranscription.
extension _SkillInferenceRunnerTranscription on SkillInferenceRunner {
  /// The body of [runTranscription] behind its single-flight registry:
  /// transcribes, saves the transcript, and then runs the audio summary that
  /// follows it ([_audioSummaryFollowUp]). Returns the failure the status
  /// tracking reported, or null once the transcript is saved; the summary
  /// follows only a saved transcript.
  ///
  /// A speech-to-text engine's transcript that a summary follows is the
  /// composite step: its text is written at once, so the reader has it while
  /// the summary runs, and the summary call proposes corrections against the
  /// speech dictionary. The text stays as heard until the user accepts one;
  /// while any is pending, the summary waits. Otherwise it lands as an entry
  /// of its own.
  Future<Object?> _transcribeAndSummarize({
    required String audioEntryId,
    required AutomationResult automationResult,
    required AiConfigSkill skill,
    required ResolvedProfile profile,
    required AiConfigInferenceProvider provider,
    required String modelId,
    required GeminiThinkingMode? effectiveThinkingMode,
    required String? linkedTaskId,
    required List<String> knownTerms,
  }) async {
    final followUp = _audioSummaryFollowUp(
      automationResult: automationResult,
      speechToText: routesToSpeechToText(provider, modelId),
    );
    final correctsText =
        followUp != null && routesToSpeechToText(provider, modelId);
    // The text the transcript left on the recording; null when an edit made
    // during the run was kept instead.
    EntryText? writtenText;
    var proposalsWait = false;
    Object? failure;
    await _withStatusTracking(
      entityId: audioEntryId,
      responseType: skill.skillType.toResponseType,
      subDomain: 'runTranscription',
      linkedTaskId: linkedTaskId,
      onError: (error) => failure = error,
      body: () async {
        // 1. Fetch the audio entity.
        final entity = await _aiInputRepository.getEntity(audioEntryId);
        if (entity is! JournalAudio) {
          throw StateError('Entity $audioEntryId is not a JournalAudio');
        }

        // 2. Build context for prompts (fetch terms once, reuse for both
        // prompt text and provider-level context biasing).
        final speechDictionaryTerms = mergeSpeechTerms(
          knownTerms,
          await _promptBuilderHelper.getSpeechDictionaryTerms(entity),
        );
        final speechDictionary =
            SkillInferenceRunner._formatSpeechDictionaryText(
              speechDictionaryTerms,
            );
        final taskContext = linkedTaskId != null
            ? await _aiInputRepository.buildTaskDetailsJson(id: linkedTaskId)
            : null;
        final currentTaskSummary = await _buildCurrentTaskSummary(
          entity,
          linkedTaskId,
        );

        // 3. Build prompts via SkillPromptBuilder.
        const promptBuilder = SkillPromptBuilder();
        final promptResult = promptBuilder.build(
          skill: skill,
          speechDictionary: speechDictionary,
          taskContext: taskContext,
          currentTaskSummary: currentTaskSummary,
        );

        // 4. Prepare audio data.
        final fullPath = await AudioUtils.getFullAudioPath(entity);
        final file = File(fullPath);
        final bytes = await file.readAsBytes();
        final audioBase64 = base64Encode(bytes);

        // 5. Call inference with separate system/user messages.
        final start = DateTime.now();
        final transcriptId = uuid.v4();
        final attribution = await _beginAttribution(
          workType: AiWorkType.audioTranscription,
          source: entity,
          output: AiArtifactReference(
            type: AiArtifactType.journalAudio,
            id: audioEntryId,
            subId: transcriptId,
          ),
          skill: skill,
          automationResult: automationResult,
          taskId: linkedTaskId,
        );
        final impactCollector =
            provider.inferenceProviderType == InferenceProviderType.melious
            ? InferenceImpactCollector()
            : null;
        List<AudioTimedSegment>? segments;
        // The only provider that times what it hears with every transcript.
        final onSegments =
            provider.inferenceProviderType == InferenceProviderType.mistral
            ? (List<AudioTimedSegment> heard) => segments = heard
            : null;
        final responseStream = impactCollector == null
            ? _cloudRepository.generateWithAudio(
                promptResult.userMessage,
                model: modelId,
                audioBase64: audioBase64,
                baseUrl: provider.baseUrl,
                apiKey: provider.apiKey,
                provider: provider,
                systemMessage: promptResult.systemMessage,
                geminiThinkingMode: effectiveThinkingMode,
                speechDictionaryTerms: speechDictionaryTerms.isNotEmpty
                    ? speechDictionaryTerms
                    : null,
                onSegments: onSegments,
              )
            : _cloudRepository.generateWithAudio(
                promptResult.userMessage,
                model: modelId,
                audioBase64: audioBase64,
                baseUrl: provider.baseUrl,
                apiKey: provider.apiKey,
                provider: provider,
                systemMessage: promptResult.systemMessage,
                geminiThinkingMode: effectiveThinkingMode,
                speechDictionaryTerms: speechDictionaryTerms.isNotEmpty
                    ? speechDictionaryTerms
                    : null,
                impactCollector: impactCollector,
              );

        // 6. Collect streaming response.
        final collected = await _collectStream(responseStream)
            .onError<TranscriptionException>((error, stackTrace) async {
              if (error.completedSegments > 0) {
                try {
                  final failedAttribution = await _recordAttributedConsumption(
                    attribution: attribution,
                    entryId: audioEntryId,
                    taskId: linkedTaskId,
                    categoryId: entity.meta.categoryId,
                    skillId: skill.id,
                    provider: provider,
                    modelId: modelId,
                    responseType: skill.skillType.toResponseType,
                    usage: error.partialUsage,
                    impact: error.partialImpact,
                    start: start,
                    interactionKind: AiInteractionKind.audioTranscription,
                    requestText:
                        '${promptResult.systemMessage}\n${promptResult.userMessage}',
                    responseText: '',
                    status: AiWorkStatus.failed,
                    errorCode: 'transcription_incomplete',
                    errorSummary:
                        'Transcription failed after completed audio segments.',
                  );
                  await _finalizeAttribution(failedAttribution);
                } catch (accountingError, accountingStackTrace) {
                  _loggingService.error(
                    LogDomain.ai,
                    accountingError,
                    stackTrace: accountingStackTrace,
                    subDomain: 'runTranscription.accounting',
                  );
                }
              }
              Error.throwWithStackTrace(error, stackTrace);
            });

        final response = collected.content.trim();

        // With names to expect, corrections by sound and spelling are
        // proposed against them and the category dictionary. What those
        // rules cannot reach, the post-processing that follows a
        // speech-to-text engine proposes with the names in its prompt; a
        // multimodal model read them in its own.
        final proposed = knownTerms.isEmpty
            ? const <TranscriptCorrection>[]
            : proposeTermCorrections(response, speechDictionaryTerms);

        // The Melious chat-audio adapter supplies provider-reported billing
        // and environmental impact through this collector; other providers
        // leave it empty.
        final attributionEnvelope = await _recordAttributedConsumption(
          attribution: attribution,
          entryId: audioEntryId,
          taskId: linkedTaskId,
          categoryId: entity.meta.categoryId,
          skillId: skill.id,
          provider: provider,
          modelId: modelId,
          responseType: skill.skillType.toResponseType,
          usage: collected.usage,
          impact: impactCollector?.impact,
          start: start,
          interactionKind: AiInteractionKind.audioTranscription,
          requestText:
              '${promptResult.systemMessage}\n${promptResult.userMessage}',
          responseText: collected.content,
        );

        if (response.isEmpty) {
          throw StateError('Empty transcription response for $audioEntryId');
        }

        // 7. Save result — append the AudioTranscript and set entryText.
        final transcript = AudioTranscript(
          created: DateTime.now(),
          library: provider.name,
          model: modelId,
          detectedLanguage: '-',
          transcript: response,
          processingTime: DateTime.now().difference(start),
          id: transcriptId,
          aiAttribution: attributionEnvelope,
        );

        writtenText = await _saveTranscript(
          audioEntryId: audioEntryId,
          textAtStart: entity.entryText,
          transcript: transcript,
          proposed: proposed,
          timings: segments == null
              ? const {}
              : spokenTimings(
                  text: response,
                  audioBytes: bytes,
                  providerId: provider.id,
                  model: modelId,
                  segments: segments!,
                  createdAt: transcript.created,
                ),
        );
        proposalsWait = writtenText != null && proposed.isNotEmpty;
        // The transcript is saved, so the run succeeded: a bookkeeping
        // failure from here on must not fail it, or the summary and the
        // caller's agent wake would be skipped for a transcript that exists.
        // The envelope is saved on the transcript itself, where peers project
        // it from; only this device's ledger row is missing, and logged.
        try {
          await _finalizeAttribution(attributionEnvelope);
        } catch (accountingError, accountingStackTrace) {
          _loggingService.error(
            LogDomain.ai,
            accountingError,
            stackTrace: accountingStackTrace,
            subDomain: 'runTranscription.accounting',
          );
        }

        _loggingService.log(
          LogDomain.ai,
          'Skill-based transcription completed for $audioEntryId '
          '(${response.length} chars)',
          subDomain: 'runTranscription',
        );
      },
    );

    // A failed run has no new transcript to summarize: a summary now would
    // pay to restate whatever the recording held before.
    if (failure != null) return failure;

    // Outside the status-tracking body on purpose. Inside it, the
    // transcription's own Siri-waveform bar kept animating through the summary
    // call — reporting "transcribing" for a run that had already written its
    // transcript. The summary tracks its own status, and awaiting here still
    // orders it before the caller's agent nudge so the agent's first read sees
    // the summary, or knows that corrections hold it back.
    if (followUp != null) {
      await _runFollowUpSummary(
        audioEntryId: audioEntryId,
        followUp: followUp,
        linkedTaskId: linkedTaskId,
        // Corrections are proposed for the text just written; after an edit
        // kept during the run there is none, and the edit stays.
        heardText: correctsText && writtenText != null
            ? (text: writtenText)
            : null,
        knownTerms: knownTerms,
      );
    } else if (proposalsWait) {
      try {
        await _holdSummary(audioEntryId, onlyIfSummarized: true);
      } catch (error, stackTrace) {
        _loggingService.error(
          LogDomain.ai,
          error,
          stackTrace: stackTrace,
          subDomain: 'runTranscription.holdSummary',
        );
      }
    }
    return null;
  }

  /// Appends [transcript] to the recording's history, with the corrections
  /// [proposed] for it and the [timings] of its words, and sets its text to
  /// the words as heard, re-reading the recording first so a change made
  /// during the inference is kept.
  /// Returns the text written, or null when an edit was kept instead.
  ///
  /// Two rules decide what the write carries:
  /// - **An edit made during the run wins.** When the recording's text is no
  ///   longer [textAtStart] — the user, or a synced peer, changed it while the
  ///   model was listening — that text is kept and the transcript only joins
  ///   the history, without proposals. A re-transcription of text edited
  ///   *before* the run still replaces it, as the user asked.
  /// - **The write applies only to the row it was built on.** It is guarded
  ///   on the re-read's version (`onlyIfUnchanged`), so an edit stored after
  ///   the re-read — synced, or typed here — refuses it instead of being
  ///   overwritten, and the next attempt is built on that edit.
  /// - **A write that does not land is retried, then fails the run.**
  ///   `updateJournalEntity` returns false when the write was refused — a
  ///   version was stored since the re-read — or when it threw and logged. A
  ///   fresh re-read carries the change, so the next attempt normally lands.
  ///   After [_transcriptSaveAttempts] this throws, so the run reports an
  ///   error instead of claiming a transcript nobody can find.
  /// - **A transcript is saved once.** A write can commit and still report
  ///   false, when a step after the commit throws. Every re-read therefore
  ///   first looks for the transcript's id: once it is there the transcript
  ///   is saved, and it is neither appended again nor reported lost.
  Future<EntryText?> _saveTranscript({
    required String audioEntryId,
    required EntryText? textAtStart,
    required AudioTranscript transcript,
    required List<TranscriptCorrection> proposed,
    required Map<String, AudioTranscriptTiming> timings,
  }) async {
    final text = transcript.transcript;
    final written = EntryText(plainText: text, markdown: text);
    for (var attempt = 1; ; attempt++) {
      final currentAudio =
          await EntityStateHelper.getCurrentEntityState<JournalAudio>(
            entityId: audioEntryId,
            aiInputRepo: _aiInputRepository,
            entityTypeName: 'audio transcription',
            domainLogger: _loggingService,
          );
      if (currentAudio == null) {
        throw StateError('Audio entity $audioEntryId disappeared mid-run');
      }
      final existingTranscripts = currentAudio.data.transcripts ?? [];
      if (existingTranscripts.any((saved) => saved.id == transcript.id)) {
        return currentAudio.entryText == written ? written : null;
      }
      if (attempt > _transcriptSaveAttempts) {
        throw StateError(
          'Transcript for $audioEntryId was not saved after '
          '$_transcriptSaveAttempts attempts',
        );
      }

      final editedDuringRun = currentAudio.entryText != textAtStart;
      final updated = currentAudio.copyWith(
        data: currentAudio.data.copyWith(
          transcripts: [
            ...existingTranscripts,
            if (editedDuringRun || proposed.isEmpty)
              transcript
            else
              transcript.copyWith(corrections: proposed),
          ],
          transcriptTimings: {
            ...currentAudio.data.transcriptTimings,
            ...timings,
          },
        ),
        entryText: editedDuringRun ? currentAudio.entryText : written,
      );
      if (await _journalRepository.updateJournalEntity(
        updated,
        onlyIfUnchanged: true,
      )) {
        return editedDuringRun ? null : written;
      }
      _loggingService.log(
        LogDomain.ai,
        'Transcript write for $audioEntryId did not land '
        '(attempt $attempt); re-reading',
        subDomain: 'runTranscription',
      );
    }
  }
}
