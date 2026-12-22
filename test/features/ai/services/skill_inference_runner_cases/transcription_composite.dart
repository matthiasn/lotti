part of '../skill_inference_runner_test.dart';

/// The composite step: a speech-to-text engine's transcript in a task's
/// context is written at once, as heard. The summary call proposes corrections
/// against the speech dictionary; while one waits for the user, the text stays
/// as heard and there is no summary.
extension _TranscriptionCompositeCases on _SkillInferenceTestSetup {
  void registerTranscriptionComposite() {
    group('composite transcription', () {
      const raw =
          'Today we moved the build to Cuban Eddies and it stayed green. '
          'Next the staging cluster moves too, once Cuban Eddies has the new '
          'ingress. Everyone agreed the rollout can start on Monday morning, '
          'and Wanja tells the team.';
      final kubernetes = SpeechDictionaryEntry(
        id: speechDictionaryEntryId('Kubernetes'),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        term: 'Kubernetes',
        vectorClock: null,
        misheardAs: const ['Cooper Netties'],
      );

      AiConfigInferenceProvider whisper() => testInferenceProvider(
        id: 'p-whisper',
        inferenceProviderType: InferenceProviderType.whisper,
      );

      /// A transcription on [transcriptionProvider] for a profile that
      /// automates it and, with [automatesSummary], the summary too;
      /// [automated] false is the user's own tap. [postProcessingModel] is
      /// the profile's audio post-processing slot, on provider `p-post`;
      /// [postProcessingUnavailable] is that slot set but unresolvable here.
      AutomationResult transcriptionFor({
        required AiConfigInferenceProvider transcriptionProvider,
        bool automated = true,
        bool automatesSummary = true,
        bool summarySwitchedOff = false,
        AiConfigSkill? skill,
        AiConfigModel? thinkingModel,
        AiConfigModel? postProcessingModel,
        bool postProcessingUnavailable = false,
      }) => AutomationResult(
        handled: true,
        resolvedProfile: ResolvedProfile(
          thinkingModelId: 'models/gemini-flash',
          thinkingProvider: testInferenceProvider(id: 'p-flash'),
          thinkingModel: thinkingModel,
          audioPostProcessingModelId: postProcessingModel?.providerModelId,
          audioPostProcessingProvider: postProcessingModel == null
              ? null
              : testInferenceProvider(id: 'p-post'),
          audioPostProcessingModel: postProcessingModel,
          audioPostProcessingModelUnavailable: postProcessingUnavailable,
          transcriptionModelId: 'whisper-large-v3',
          transcriptionProvider: transcriptionProvider,
          skillAssignments: [
            const SkillAssignment(
              skillId: skillTranscribeContextId,
              automate: true,
            ),
            if (automatesSummary)
              const SkillAssignment(
                skillId: skillAudioSummaryId,
                automate: true,
              ),
            if (summarySwitchedOff)
              const SkillAssignment(skillId: skillAudioSummaryId),
          ],
        ),
        skill: skill ?? findBuiltInSkill(skillTranscribeContextId),
        skillAssignment: automated
            ? const SkillAssignment(
                skillId: skillTranscribeContextId,
                automate: true,
              )
            : null,
      );

      /// The text of the recording after each write the run makes, in order.
      late List<String?> textWrites;

      /// The recording as it is stored now.
      late JournalAudio stored;

      /// The summary call, once made.
      Invocation? lastSummaryCall;

      /// Stubs the run end to end. The audio reads back what was last
      /// written; [editAfterTranscript] stands for the user typing into the
      /// recording while its summary runs.
      Future<void> stubRun({
        String transcript = raw,
        String? editAfterTranscript,
        List<SpeechDictionaryEntry> dictionary = const [],
      }) async {
        await createStubAudioFile();
        textWrites = [];
        lastSummaryCall = null;
        stored = makeAudioEntity();
        when(
          () => mockAiInputRepo.getEntity('audio-1'),
        ).thenAnswer((_) async => stored);
        when(
          () => mockJournalRepo.deleteJournalEntity(any()),
        ).thenAnswer((_) async => true);
        when(
          () => mockJournalRepo.updateJournalEntity(
            any(),
            onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
          ),
        ).thenAnswer((invocation) async {
          final written = invocation.positionalArguments.first as JournalAudio;
          textWrites.add(written.entryText?.plainText);
          stored = written;
          if (editAfterTranscript != null &&
              (written.data.transcripts?.isNotEmpty ?? false)) {
            stored = written.copyWith(
              entryText: EntryText(
                plainText: editAfterTranscript,
                markdown: editAfterTranscript,
              ),
            );
          }
          return true;
        });
        when(
          () => mockPromptBuilderHelper.getSpeechDictionaryTerms(any()),
        ).thenAnswer((_) async => [for (final e in dictionary) e.term]);
        when(
          () => mockPromptBuilderHelper.getSpeechDictionaryEntries(any()),
        ).thenAnswer((_) async => dictionary);
        when(
          () => mockTaskSummaryResolver.resolve(any()),
        ).thenAnswer((_) async => null);
        when(
          () => mockAiInputRepo.buildTaskDetailsJson(id: any(named: 'id')),
        ).thenAnswer((_) async => null);
        when(
          () => mockJournalRepo.getLinkedToEntities(
            linkedTo: any(named: 'linkedTo'),
          ),
        ).thenAnswer((_) async => <JournalEntity>[]);
        when(
          () => mockCloudRepo.generateWithAudio(
            any(),
            model: any(named: 'model'),
            audioBase64: any(named: 'audioBase64'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: any(named: 'provider'),
            systemMessage: any(named: 'systemMessage'),
            speechDictionaryTerms: any(named: 'speechDictionaryTerms'),
          ),
        ).thenAnswer((_) => Stream.fromIterable([makeStreamChunk(transcript)]));
        when(
          () => mockAiInputRepo.createAiResponseEntry(
            id: any(named: 'id'),
            data: any(named: 'data'),
            start: any(named: 'start'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((invocation) async => makePersistedResponse(invocation));
        stubLoggingEvent();
        stubLoggingException();
      }

      /// The summary call publishes the tiers and [corrections]; null makes
      /// it narrate instead, twice, so the summary fails.
      void stubSummary(List<Map<String, String>>? corrections) {
        when(
          () => mockCloudRepo.generate(
            any(),
            model: any(named: 'model'),
            temperature: any(named: 'temperature'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: any(named: 'provider'),
            systemMessage: any(named: 'systemMessage'),
            tools: any(named: 'tools'),
            toolChoice: any(named: 'toolChoice'),
            geminiThinkingMode: any(named: 'geminiThinkingMode'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).thenAnswer((invocation) {
          lastSummaryCall = invocation;
          if (corrections == null) {
            return Stream.fromIterable([makeStreamChunk('A summary.')]);
          }
          return Stream.value(
            _toolCallChunk(recordingSummaryToolName, {
              EntrySummaryToolArgs.oneLiner: 'Build moved.',
              EntrySummaryToolArgs.tldr: 'Rollout on Monday.',
              EntrySummaryToolArgs.summary: '## Rollout',
              TranscriptNameCorrectionToolArgs.corrections: corrections,
            }),
          );
        });
      }

      AiResponseEntry makeSummary(
        String id, {
        AiResponseType type = AiResponseType.audioSummary,
      }) => AiResponseEntry(
        meta: Metadata(
          id: id,
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          dateFrom: DateTime(2024),
          dateTo: DateTime(2024),
        ),
        data: AiResponseData(
          model: 'm',
          systemMessage: '',
          prompt: '',
          thoughts: '',
          response: 'An older summary.',
          type: type,
        ),
      );

      void verifyNoSummary() => verifyNever(
        () => mockAiInputRepo.createAiResponseEntry(
          id: any(named: 'id'),
          data: any(named: 'data'),
          start: any(named: 'start'),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
        ),
      );

      AiResponseData savedSummary() =>
          verify(
                () => mockAiInputRepo.createAiResponseEntry(
                  id: any(named: 'id'),
                  data: captureAny(named: 'data'),
                  start: any(named: 'start'),
                  linkedId: 'audio-1',
                  categoryId: any(named: 'categoryId'),
                ),
              ).captured.single
              as AiResponseData;

      /// The run asked about [firstOccurrence] and did nothing more: the
      /// text reads as heard, nothing was learned, no summary was saved.
      void expectAsked({String heard = raw}) {
        expect(textWrites, [heard, heard]);
        expect(stored.entryText?.plainText, heard);
        expect(stored.newestTranscript?.transcript, heard);
        expect(proposalsOf(stored.pendingCorrections), [
          (heard: 'Cuban Eddies', term: 'Kubernetes'),
        ]);
        expect(stored.newestTranscript?.summaryAwaitsReview, isTrue);
        verifyNoSummary();
        verifyNever(
          () => mockSpeechDictionaryRepository.learnMisheardForms(any()),
        );
      }

      /// The occurrence in the first sentence was the term; the second one
      /// is left for the model to judge, and it did not report it.
      const firstOccurrence = [
        {
          TranscriptNameCorrectionToolArgs.heard: 'Cuban Eddies',
          TranscriptNameCorrectionToolArgs.term: 'Kubernetes',
          TranscriptNameCorrectionToolArgs.context:
              'moved the build to Cuban Eddies and',
        },
      ];

      test(
        'writes the words as heard, then asks about the correction',
        () async {
          await stubRun(dictionary: [kubernetes]);
          stubSummary(firstOccurrence);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: whisper(),
            ),
            linkedTaskId: 'task-1',
          );

          // The transcript is saved with its raw text, so the reader has it
          // while the summary runs; the correction then waits beside it, for
          // the occurrence it names only.
          expectAsked();
          expect(stored.pendingCorrections.single.offsets, [
            raw.indexOf('Cuban Eddies'),
          ]);
          // Both writes apply only to the version they were built on, so an
          // edit stored in between refuses them (TranscriptionRun.tla,
          // GuardedFill).
          expect(
            verify(
              () => mockJournalRepo.updateJournalEntity(
                any(),
                onlyIfUnchanged: captureAny(named: 'onlyIfUnchanged'),
              ),
            ).captured,
            [true, true],
          );
          final prompt = lastSummaryCall!.positionalArguments.first as String;
          expect(prompt, contains('**Speech Dictionary:**'));
          expect(
            prompt,
            contains('- Kubernetes (misheard before as: Cooper Netties)'),
          );
        },
      );

      test('a re-transcription replaces the old text, asks about the new '
          'words and withdraws the summary of the old ones', () async {
        await stubRun(dictionary: [kubernetes]);
        // The recording already has text from an earlier transcription.
        stored = makeAudioEntity(plainText: 'An older take.');
        when(
          () => mockJournalRepo.getLinkedEntitiesIncludingPrivate(
            linkedTo: 'audio-1',
          ),
        ).thenAnswer(
          (_) async => [
            makeSummary('old-summary'),
            makeSummary('a-reply', type: AiResponseType.audioTranscription),
          ],
        );
        stubSummary(firstOccurrence);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        expectAsked();
        final prompt = lastSummaryCall!.positionalArguments.first as String;
        expect(prompt, contains(raw));
        expect(prompt, isNot(contains('An older take.')));
        expect(
          verify(
            () => mockJournalRepo.deleteJournalEntity(captureAny()),
          ).captured,
          ['old-summary'],
        );
      });

      test('proposals that cannot be stored are logged, and the summary keeps '
          'to the words as heard', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(firstOccurrence);
        var writes = 0;
        var current = makeAudioEntity();
        when(
          () => mockAiInputRepo.getEntity('audio-1'),
        ).thenAnswer((_) async => current);
        when(
          () => mockJournalRepo.updateJournalEntity(
            any(),
            onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
          ),
        ).thenAnswer((invocation) async {
          // The transcript's own write lands; every text write is refused.
          if (++writes > 1) return false;
          current = invocation.positionalArguments.first as JournalAudio;
          return true;
        });

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        // The transcript's write, then three refused ones.
        expect(writes, 4);
        savedSummary();
        final prompt = lastSummaryCall!.positionalArguments.first as String;
        expect(prompt, contains(raw));
        expect(prompt, isNot(contains('Kubernetes')));
        verify(
          () => mockLoggingService.error(
            LogDomain.ai,
            any<Object>(that: isA<StateError>()),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'runTranscription.writeText',
          ),
        ).called(1);
      });

      // The run reports through its status tracking; a logger failing while
      // it does is one way for a failure to escape it. The follow-up's catch
      // keeps it from failing a transcription that was saved.
      test(
        "a failure thrown outside the summary's status tracking is logged "
        'and swallowed, so the saved transcript still stands',
        () async {
          await stubRun(dictionary: [kubernetes]);
          stubSummary(null);
          final loggerFailure = StateError('log sink closed');
          when(
            () => mockLoggingService.error(
              LogDomain.ai,
              any<Object>(),
              stackTrace: any(named: 'stackTrace'),
              subDomain: 'runAudioSummary',
            ),
          ).thenThrow(loggerFailure);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: whisper(),
            ),
            linkedTaskId: 'task-1',
          );

          verify(
            () => mockLoggingService.error(
              LogDomain.ai,
              loggerFailure,
              stackTrace: any(named: 'stackTrace'),
              subDomain: 'maybeRunAudioSummary',
            ),
          ).called(1);
          expect(stored.data.transcripts?.last.transcript, raw);
        },
      );

      test('a recording deleted while its summary ran gets no text', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(firstOccurrence);
        var current = makeAudioEntity();
        // Gone once the model has answered: the re-read before persisting
        // finds nothing.
        when(
          () => mockAiInputRepo.getEntity('audio-1'),
        ).thenAnswer((_) async => lastSummaryCall == null ? current : null);
        when(
          () => mockJournalRepo.updateJournalEntity(
            any(),
            onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
          ),
        ).thenAnswer((invocation) async {
          current = invocation.positionalArguments.first as JournalAudio;
          textWrites.add(current.entryText?.plainText);
          return true;
        });

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        expect(lastSummaryCall, isNotNull);
        expect(textWrites, [raw]);
        verifyNever(
          () => mockAiInputRepo.createAiResponseEntry(
            id: any(named: 'id'),
            data: any(named: 'data'),
            start: any(named: 'start'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
          ),
        );
      });

      test('keeps the raw transcript when the summary fails', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(null);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        expect(textWrites, [raw]);
        verifyNever(
          () => mockSpeechDictionaryRepository.learnMisheardForms(any()),
        );
      });

      test('keeps an edit made while the summary ran', () async {
        await stubRun(
          dictionary: [kubernetes],
          editAfterTranscript: 'My own words.',
        );
        stubSummary(firstOccurrence);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        // Only the transcript's own write: nothing is asked about words the
        // user already replaced.
        expect(textWrites, [raw]);
        expect(stored.entryText?.plainText, 'My own words.');
        expect(stored.pendingCorrections, isEmpty);
      });

      test('keeps an edit made while the engine listened — one that cleared '
          'the text, too — and asks nothing', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(firstOccurrence);
        // A re-transcription: the run's first read sees the older text;
        // every later one sees it cleared, then whatever was written.
        var reads = 0;
        var current = makeAudioEntity();
        when(() => mockAiInputRepo.getEntity('audio-1')).thenAnswer(
          (_) async => reads++ == 0
              ? makeAudioEntity(plainText: 'An older take.')
              : current,
        );
        when(
          () => mockJournalRepo.updateJournalEntity(
            any(),
            onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
          ),
        ).thenAnswer((invocation) async {
          current = invocation.positionalArguments.first as JournalAudio;
          textWrites.add(current.entryText?.plainText);
          return true;
        });

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        // The transcript joins the history under the edit, which nothing
        // fills or asks about.
        expect(lastSummaryCall, isNotNull);
        expect(textWrites, [null]);
        expect(current.pendingCorrections, isEmpty);
      });

      test('asks about a note too short to summarize', () async {
        const short = 'Deploy to Cuban Eddies.';
        await stubRun(transcript: short, dictionary: [kubernetes]);
        stubSummary([
          {
            TranscriptNameCorrectionToolArgs.heard: 'Cuban Eddies',
            TranscriptNameCorrectionToolArgs.term: 'Kubernetes',
            TranscriptNameCorrectionToolArgs.context: 'Deploy to Cuban Eddies',
          },
        ]);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        expectAsked(heard: short);
      });

      test('a multimodal model writes its text at once and its summary '
          'corrects nothing', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(firstOccurrence);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(
            transcriptionProvider: testInferenceProvider(id: 'p-gemini'),
          ),
          linkedTaskId: 'task-1',
        );

        expect(textWrites, [raw]);
        verifyNever(
          () => mockSpeechDictionaryRepository.learnMisheardForms(any()),
        );
      });

      test('the user asking for a transcription in the task context gets the '
          'composite step', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(firstOccurrence);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(
            transcriptionProvider: whisper(),
            automated: false,
          ),
          linkedTaskId: 'task-1',
        );

        expectAsked();
      });

      // The category automates speech recognition in the task context and
      // nothing else: the run must be the same composite step the AI menu
      // starts, through to the linked summary.
      test(
        'the category automating speech recognition in the task context '
        'alone still gets the composite step and its summary',
        () async {
          await stubRun(dictionary: [kubernetes]);
          stubSummary(const []);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: whisper(),
              automatesSummary: false,
            ),
            linkedTaskId: 'task-1',
          );

          expect(textWrites, [raw]);
          expect(lastSummaryCall, isNotNull);
          expect(savedSummary().type, AiResponseType.audioSummary);
        },
      );

      // The profile form's "Summarize Recording" switch, turned off, holds on
      // a speech-to-text engine too: no summary call, so the raw text stays.
      for (final automated in [true, false]) {
        test(
          'a profile that switched the summary off gets none — '
          '${automated ? 'started by the category' : 'started by hand'}',
          () async {
            await stubRun(dictionary: [kubernetes]);
            stubSummary(firstOccurrence);

            await runner.runTranscription(
              audioEntryId: 'audio-1',
              automationResult: transcriptionFor(
                transcriptionProvider: whisper(),
                automated: automated,
                automatesSummary: false,
                summarySwitchedOff: true,
              ),
              linkedTaskId: 'task-1',
            );

            expect(textWrites, [raw]);
            expect(lastSummaryCall, isNull);
          },
        );
      }

      // The direct speech-to-text fallback, run without an inference
      // profile, puts its transcription model in the thinking slot.
      test(
        'a profile whose thinking model cannot call tools schedules no '
        'summary and writes the transcript at once',
        () async {
          await stubRun(dictionary: [kubernetes]);
          stubSummary(firstOccurrence);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: whisper(),
              automatesSummary: false,
              thinkingModel: testAiModel(providerModelId: 'whisper-large-v3'),
            ),
            linkedTaskId: 'task-1',
          );

          expect(textWrites, [raw]);
          expect(lastSummaryCall, isNull);
        },
      );

      for (final automated in [true, false]) {
        test(
          "the composite step runs on the profile's audio post-processing "
          'model when one is set — '
          '${automated ? 'started by the category' : 'started by hand'}',
          () async {
            await stubRun(dictionary: [kubernetes]);
            stubSummary(const []);

            await runner.runTranscription(
              audioEntryId: 'audio-1',
              automationResult: transcriptionFor(
                transcriptionProvider: whisper(),
                automated: automated,
                postProcessingModel: testAiModel(
                  id: 'post-row',
                  providerModelId: 'post-native',
                ).copyWith(supportsFunctionCalling: true),
              ),
              linkedTaskId: 'task-1',
            );

            expect(textWrites, [raw]);
            expect(lastSummaryCall!.namedArguments[#model], 'post-native');
            expect(
              (lastSummaryCall!.namedArguments[#provider]
                      as AiConfigInferenceProvider)
                  .id,
              'p-post',
            );
            expect(savedSummary().model, 'post-native');
          },
        );
      }

      test(
        'without a post-processing model the composite step runs on the '
        'thinking model, as before',
        () async {
          await stubRun(dictionary: [kubernetes]);
          stubSummary(firstOccurrence);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: whisper(),
            ),
            linkedTaskId: 'task-1',
          );

          expectAsked();
          expect(
            lastSummaryCall!.namedArguments[#model],
            'models/gemini-flash',
          );
        },
      );

      test(
        'a tool-capable post-processing model gets the summary although the '
        'thinking model cannot call tools',
        () async {
          await stubRun(dictionary: [kubernetes]);
          stubSummary(firstOccurrence);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: whisper(),
              automatesSummary: false,
              thinkingModel: testAiModel(providerModelId: 'whisper-large-v3'),
              postProcessingModel: testAiModel(
                id: 'post-row',
                providerModelId: 'post-native',
              ).copyWith(supportsFunctionCalling: true),
            ),
            linkedTaskId: 'task-1',
          );

          expectAsked();
          expect(lastSummaryCall!.namedArguments[#model], 'post-native');
        },
      );

      for (final toollessThinking in [false, true]) {
        test(
          'a post-processing model this device cannot resolve fails the step '
          'visibly and never falls back to the thinking model — the '
          'transcript is still written, uncorrected'
          '${toollessThinking ? ', however unable that thinking model' : ''}',
          () async {
            await stubRun(dictionary: [kubernetes]);
            stubSummary(firstOccurrence);

            await runner.runTranscription(
              audioEntryId: 'audio-1',
              automationResult: transcriptionFor(
                transcriptionProvider: whisper(),
                postProcessingUnavailable: true,
                thinkingModel: toollessThinking
                    ? testAiModel(providerModelId: 'whisper-large-v3')
                    : null,
              ),
              linkedTaskId: 'task-1',
            );

            expect(textWrites, [raw]);
            expect(lastSummaryCall, isNull);
            verifyNever(
              () => mockAiInputRepo.createAiResponseEntry(
                id: any(named: 'id'),
                data: any(named: 'data'),
                start: any(named: 'start'),
                linkedId: any(named: 'linkedId'),
                categoryId: any(named: 'categoryId'),
              ),
            );
            for (final id in ['audio-1', 'task-1']) {
              expect(
                container.read(
                  inferenceStatusControllerProvider((
                    id: id,
                    aiResponseType: AiResponseType.audioSummary,
                  )),
                ),
                InferenceStatus.error,
              );
              expect(
                container.read(
                  inferenceErrorControllerProvider((
                    id: id,
                    aiResponseType: AiResponseType.audioSummary,
                  )),
                ),
                contains('Audio post-processing model unavailable'),
              );
            }
          },
        );
      }

      test(
        'a check-in with no task is framed by the person it is about, and a '
        'name it expects is asked about though the dictionary does not know it',
        () async {
          // No dictionary term reaches the recording; only the check-in's
          // expected name does.
          await stubRun();
          stubSummary(firstOccurrence);
          final person = fallbackRelationshipEntry;
          when(
            () => mockJournalRepo.getLinkedToEntities(linkedTo: 'audio-1'),
          ).thenAnswer((_) async => [person]);
          when(
            () => mockAiInputRepo.getEntity(person.meta.id),
          ).thenAnswer((_) async => person);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: whisper(),
              automated: false,
            ),
            knownTerms: const ['Kubernetes'],
          );

          expectAsked();
          final prompt = lastSummaryCall!.positionalArguments.first as String;
          expect(prompt, contains('**Person Context:**'));
          expect(prompt, contains('"name": "Fallback Person"'));
          expect(prompt, contains('**Speech Dictionary:**\n'));
          expect(prompt, contains('- Kubernetes'));
          expect(prompt, isNot(contains('**Task Context:**')));
        },
      );

      for (final automated in [true, false]) {
        test(
          'the plain transcription on a speech-to-text engine is checked '
          'too — ${automated ? 'automated without an automated summary' : 'asked for by the user'}',
          () async {
            await stubRun(dictionary: [kubernetes]);
            stubSummary(firstOccurrence);

            await runner.runTranscription(
              audioEntryId: 'audio-1',
              automationResult: transcriptionFor(
                transcriptionProvider: whisper(),
                automated: automated,
                automatesSummary: false,
                skill: findBuiltInSkill(skillTranscribeId),
              ),
              linkedTaskId: 'task-1',
            );

            expectAsked();
            expect(lastSummaryCall, isNotNull);
          },
        );
      }

      test(
        'a multimodal model asked by hand writes its text at once and '
        'chains nothing — it read the dictionary in its own prompt',
        () async {
          await stubRun(dictionary: [kubernetes]);
          stubSummary(firstOccurrence);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: transcriptionFor(
              transcriptionProvider: testInferenceProvider(id: 'p-omni'),
              automated: false,
              skill: findBuiltInSkill(skillTranscribeId),
            ),
            linkedTaskId: 'task-1',
          );

          expect(textWrites, [raw]);
          expect(lastSummaryCall, isNull);
        },
      );

      test('a summary of a recording left without text fills it with the words '
          'as heard, and asks about them', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(firstOccurrence);
        // A transcription whose composite step never finished, from before
        // its raw text was written at once.
        stored = makeAudioEntity().copyWith(
          data: makeAudioEntity().data.copyWith(
            transcripts: [
              AudioTranscript(
                created: DateTime(2024),
                library: 'whisper',
                model: 'whisper-large-v3',
                detectedLanguage: '-',
                transcript: raw,
              ),
            ],
          ),
        );
        await runner.runAudioSummary(
          audioEntryId: 'audio-1',
          automationResult: AutomationResult(
            handled: true,
            skill: findBuiltInSkill(skillAudioSummaryId),
            resolvedProfile: ResolvedProfile(
              thinkingModelId: 'models/gemini-flash',
              thinkingProvider: testInferenceProvider(id: 'p-flash'),
            ),
          ),
          linkedTaskId: 'task-1',
        );

        expect(textWrites, [raw, raw]);
        expect(proposalsOf(stored.pendingCorrections), [
          (heard: 'Cuban Eddies', term: 'Kubernetes'),
        ]);
      });

      test('a failed summary of a recording left without text still '
          'fills it, with the raw transcript', () async {
        await stubRun(dictionary: [kubernetes]);
        stubSummary(null);
        // A transcription whose composite step never finished, from before
        // its raw text was written at once.
        stored = makeAudioEntity().copyWith(
          data: makeAudioEntity().data.copyWith(
            transcripts: [
              AudioTranscript(
                created: DateTime(2024),
                library: 'whisper',
                model: 'whisper-large-v3',
                detectedLanguage: '-',
                transcript: raw,
              ),
            ],
          ),
        );
        await runner.runAudioSummary(
          audioEntryId: 'audio-1',
          automationResult: AutomationResult(
            handled: true,
            skill: findBuiltInSkill(skillAudioSummaryId),
            resolvedProfile: ResolvedProfile(
              thinkingModelId: 'models/gemini-flash',
              thinkingProvider: testInferenceProvider(id: 'p-flash'),
            ),
          ),
          linkedTaskId: 'task-1',
        );

        expect(textWrites, [raw]);
      });

      group('a version the dictionary would rewrite', () {
        const said =
            'For the next release we stay on Opus 5.6 for the review bot. '
            'Everyone agreed the rollout can start on Monday morning, once '
            'the staging cluster has moved over as well. Wanja keeps an eye '
            'on the bill until then.';
        const accepted =
            'For the next release we stay on Opus 4.5 for the review bot. '
            'Everyone agreed the rollout can start on Monday morning, once '
            'the staging cluster has moved over as well. Wanja keeps an eye '
            'on the bill until then.';

        // The form an earlier build learned by applying the correction
        // unasked: the reason it kept coming back.
        final opus = SpeechDictionaryEntry(
          id: speechDictionaryEntryId('Opus 4.5'),
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
          term: 'Opus 4.5',
          vectorClock: null,
          misheardAs: const ['Opus 5.6'],
        );

        /// A summarizer that reports the version misheard whenever it is
        /// shown the dictionary, and asserts as intent every version its
        /// prompt mentions.
        void stubEchoingSummary({bool reports = true}) {
          when(
            () => mockCloudRepo.generate(
              any(),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              tools: any(named: 'tools'),
              toolChoice: any(named: 'toolChoice'),
              geminiThinkingMode: any(named: 'geminiThinkingMode'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).thenAnswer((invocation) {
            lastSummaryCall = invocation;
            final prompt =
                '${invocation.namedArguments[#systemMessage]}\n'
                '${invocation.positionalArguments.first}';
            final versions = {
              for (final match in RegExp(r'Opus \d\.\d').allMatches(prompt))
                match.group(0)!,
            }.join(', ');
            return Stream.value(
              _toolCallChunk(recordingSummaryToolName, {
                EntrySummaryToolArgs.oneLiner: 'Uses $versions.',
                EntrySummaryToolArgs.tldr: 'The release uses $versions.',
                EntrySummaryToolArgs.summary: 'They want $versions.',
                TranscriptNameCorrectionToolArgs.corrections: [
                  if (reports && prompt.contains('Opus 4.5'))
                    {
                      TranscriptNameCorrectionToolArgs.heard: 'Opus 5.6',
                      TranscriptNameCorrectionToolArgs.term: 'Opus 4.5',
                      TranscriptNameCorrectionToolArgs.context:
                          'stay on Opus 5.6 for',
                    },
                ],
              }),
            );
          });
        }

        AutomationResult summaryRequest() => AutomationResult(
          handled: true,
          skill: findBuiltInSkill(skillAudioSummaryId),
          resolvedProfile: ResolvedProfile(
            thinkingModelId: 'models/gemini-flash',
            thinkingProvider: testInferenceProvider(id: 'p-flash'),
          ),
        );

        Future<void> transcribe() => runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(transcriptionProvider: whisper()),
          linkedTaskId: 'task-1',
        );

        /// Decides through the real service, on the recording as the run
        /// left it, and runs the summary it starts on the real runner.
        Future<TranscriptCorrectionOutcome> decide({
          required bool accept,
        }) async {
          when(
            () => mockJournalDb.journalEntityById('audio-1'),
          ).thenAnswer((_) async => stored);
          final decisions = ProviderContainer(
            overrides: [
              journalDbProvider.overrideWithValue(mockJournalDb),
              journalRepositoryProvider.overrideWithValue(mockJournalRepo),
              domainLoggerProvider.overrideWithValue(mockLoggingService),
              speechDictionaryRepositoryProvider.overrideWithValue(
                mockSpeechDictionaryRepository,
              ),
              triggerSkillProvider.overrideWith(
                (ref, params) => runner.runAudioSummary(
                  audioEntryId: params.entityId,
                  automationResult: summaryRequest(),
                ),
              ),
            ],
          );
          addTearDown(decisions.dispose);
          final outcome = await decisions
              .read(transcriptCorrectionServiceProvider)
              .decide(
                audioId: 'audio-1',
                correctionId: stored.pendingCorrections.single.id,
                accept: accept,
              );
          await pumpEventQueue();
          return outcome;
        }

        test('rejected: the transcript keeps what was said, and the '
            'summary neither reads nor asserts the replacement', () async {
          await stubRun(transcript: said, dictionary: [opus]);
          stubEchoingSummary();
          await transcribe();

          // Proposed, with nothing claimed yet.
          expect(stored.entryText?.plainText, said);
          expect(proposalsOf(stored.pendingCorrections), [
            (heard: 'Opus 5.6', term: 'Opus 4.5'),
          ]);
          verifyNoSummary();

          final outcome = await decide(accept: false);

          expect(outcome, TranscriptCorrectionOutcome.resumedSummary);
          expect(stored.entryText?.plainText, said);
          expect(
            stored.newestTranscript?.corrections?.single.status,
            TranscriptCorrectionStatus.rejected,
          );
          final call = lastSummaryCall!;
          expect(call.positionalArguments.first, contains('Opus 5.6'));
          expect(call.positionalArguments.first, isNot(contains('Opus 4.5')));
          expect(
            call.namedArguments[#systemMessage],
            isNot(contains('Opus 4.5')),
          );
          final summary = savedSummary();
          for (final text in [
            summary.oneLiner,
            summary.tldr,
            summary.response,
          ]) {
            expect(text, contains('Opus 5.6'));
            expect(text, isNot(contains('Opus 4.5')));
          }
          // The pair an earlier build learned is unlearned.
          verify(
            () => mockSpeechDictionaryRepository.forgetMisheardForm((
              from: 'Opus 5.6',
              to: 'Opus 4.5',
            )),
          ).called(1);
          verifyNever(
            () => mockSpeechDictionaryRepository.learnMisheardForms(any()),
          );
        });

        test('accepted: transcript and summary both carry it, and the '
            'words as heard stay on record', () async {
          await stubRun(transcript: said, dictionary: [opus]);
          stubEchoingSummary();
          await transcribe();

          await decide(accept: true);

          expect(stored.entryText?.plainText, accepted);
          expect(stored.newestTranscript?.transcript, said);
          expect(savedSummary().response, 'They want Opus 4.5.');
          verify(
            () => mockSpeechDictionaryRepository.learnMisheardForms([
              (from: 'Opus 5.6', to: 'Opus 4.5'),
            ]),
          ).called(1);
        });

        test('pending: a summary asked for by hand waits too, without a '
            'model call', () async {
          await stubRun(transcript: said, dictionary: [opus]);
          stubEchoingSummary();
          await transcribe();
          lastSummaryCall = null;

          await runner.runAudioSummary(
            audioEntryId: 'audio-1',
            automationResult: summaryRequest(),
          );

          expect(lastSummaryCall, isNull);
          verifyNoSummary();
          expect(stored.pendingCorrections, hasLength(1));
        });

        test('a model that uses the term without reporting it is asked '
            'again without the dictionary', () async {
          await stubRun(transcript: said, dictionary: [opus]);
          stubEchoingSummary(reports: false);
          await transcribe();

          expect(savedSummary().response, 'They want Opus 5.6.');
          expect(stored.entryText?.plainText, said);
          expect(stored.pendingCorrections, isEmpty);
        });

        test(
          'a term that only frames the recording was not said either',
          () async {
            await stubRun(transcript: said, dictionary: [opus]);
            stubEchoingSummary(reports: false);
            final person = fallbackRelationshipEntry.copyWith(
              data: fallbackRelationshipEntry.data.copyWith(title: 'Opus 4.5'),
            );
            when(
              () => mockJournalRepo.getLinkedToEntities(linkedTo: 'audio-1'),
            ).thenAnswer((_) async => [person]);
            when(
              () => mockAiInputRepo.getEntity(person.meta.id),
            ).thenAnswer((_) async => person);

            await runner.runTranscription(
              audioEntryId: 'audio-1',
              automationResult: transcriptionFor(
                transcriptionProvider: whisper(),
                automated: false,
              ),
            );

            final prompt = lastSummaryCall!.positionalArguments.first as String;
            expect(prompt, contains('**Person Context:**'));
            expect(prompt, isNot(contains('**Speech Dictionary:**')));
          },
        );

        test('words that became unsettled while the summary was written '
            'withdraw it', () async {
          await stubRun(transcript: said);
          stubEchoingSummary();
          final settled = makeAudioEntity(plainText: said);
          final unsettled = settled.copyWith(
            data: settled.data.copyWith(
              transcripts: [
                AudioTranscript(
                  created: DateTime(2024),
                  library: 'whisper',
                  model: 'whisper-large-v3',
                  detectedLanguage: '-',
                  transcript: said,
                  corrections: [
                    TranscriptCorrection(
                      id: 'c1',
                      heard: 'Opus 5.6',
                      term: 'Opus 4.5',
                      offsets: [said.indexOf('Opus')],
                    ),
                  ],
                ),
              ],
            ),
          );
          when(() => mockAiInputRepo.getEntity('audio-1')).thenAnswer(
            (_) async => lastSummaryCall == null ? settled : unsettled,
          );

          await runner.runAudioSummary(
            audioEntryId: 'audio-1',
            automationResult: summaryRequest(),
          );

          expect(lastSummaryCall, isNotNull);
          verifyNoSummary();
          expect(stored.newestTranscript?.summaryAwaitsReview, isTrue);
        });
      });

      test('a multimodal model whose words are asked about withdraws the '
          'summary the recording had', () async {
        await stubRun(transcript: 'Vanja said the cluster moves on Monday.');
        when(
          () => mockJournalRepo.getLinkedEntitiesIncludingPrivate(
            linkedTo: 'audio-1',
          ),
        ).thenAnswer((_) async => [makeSummary('old-summary')]);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(
            transcriptionProvider: testInferenceProvider(id: 'p-omni'),
            automated: false,
          ),
          knownTerms: const ['Wanja'],
        );

        expect(stored.newestTranscript?.summaryAwaitsReview, isTrue);
        verify(
          () => mockJournalRepo.deleteJournalEntity('old-summary'),
        ).called(1);
      });

      test('a summary that cannot be withdrawn is logged; the transcript and '
          'its questions stay', () async {
        await stubRun(transcript: 'Vanja said the cluster moves on Monday.');
        when(
          () => mockJournalRepo.getLinkedEntitiesIncludingPrivate(
            linkedTo: 'audio-1',
          ),
        ).thenThrow(StateError('database locked'));

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: transcriptionFor(
            transcriptionProvider: testInferenceProvider(id: 'p-omni'),
            automated: false,
          ),
          knownTerms: const ['Wanja'],
        );

        expect(proposalsOf(stored.pendingCorrections), [
          (heard: 'Vanja', term: 'Wanja'),
        ]);
        verify(
          () => mockLoggingService.error(
            LogDomain.ai,
            any<Object>(that: isA<StateError>()),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'runTranscription.holdSummary',
          ),
        ).called(1);
      });
    });
  }
}

/// One streamed call to the tool [name] with [arguments].
ChatStreamEvent _toolCallChunk(String name, Map<String, Object?> arguments) =>
    ChatStreamEvent(
      id: 'resp-tool',
      choices: [
        ChatStreamChoice(
          delta: ChatDelta(
            toolCalls: [
              ToolCallDelta(
                index: 0,
                id: 'call-1',
                function: FunctionCallDelta(
                  name: name,
                  arguments: jsonEncode(arguments),
                ),
              ),
            ],
          ),
          index: 0,
        ),
      ],
      object: 'chat.completion.chunk',
      created: DateTime(2024).millisecondsSinceEpoch ~/ 1000,
    );
