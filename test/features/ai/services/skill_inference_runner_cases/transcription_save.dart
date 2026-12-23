part of '../skill_inference_runner_test.dart';

/// Saving the transcript back onto the recording, and one run per recording
/// at a time — the fixes `specs/tla/TranscriptionRun.tla` pins with its
/// `CheckWrite`, `RetryConflict`, `KeepConcurrentEdit` and `SingleFlight`
/// switches.
extension _TranscriptionSaveCases on _SkillInferenceTestSetup {
  void registerTranscriptionSave() {
    group('saving the transcript', () {
      const transcriptText = 'Penguins queue at the dock';

      InferenceStatus statusOf(String id) => container.read(
        inferenceStatusControllerProvider((
          id: id,
          aiResponseType: AiResponseType.audioTranscription,
        )),
      );

      void stubInference(
        Stream<ChatStreamEvent> Function() stream,
      ) {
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
        ).thenAnswer((_) => stream());
      }

      void Function() inferenceCall() =>
          () => mockCloudRepo.generateWithAudio(
            any(),
            model: any(named: 'model'),
            audioBase64: any(named: 'audioBase64'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: any(named: 'provider'),
            systemMessage: any(named: 'systemMessage'),
            speechDictionaryTerms: any(named: 'speechDictionaryTerms'),
          );

      /// The first read returns [first]; every later read (the re-read before
      /// each write attempt) returns what [reread] gives for that attempt.
      Future<void> stubRun({
        required JournalAudio first,
        required bool Function(int attempt) writeLands,
        JournalAudio Function(int attempt)? reread,
      }) async {
        await createStubAudioFile();
        var reads = 0;
        when(() => mockAiInputRepo.getEntity(first.meta.id)).thenAnswer((
          _,
        ) async {
          reads++;
          return reads == 1 ? first : (reread?.call(reads - 1) ?? first);
        });
        var writes = 0;
        when(
          () => mockJournalRepo.updateJournalEntity(
            any(),
            onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
          ),
        ).thenAnswer((_) async => writeLands(++writes));
        when(
          () => mockPromptBuilderHelper.getSpeechDictionaryTerms(any()),
        ).thenAnswer((_) async => []);
        when(
          () => mockTaskSummaryResolver.resolve(any()),
        ).thenAnswer((_) async => null);
        stubInference(
          () => Stream.fromIterable([makeStreamChunk(transcriptText)]),
        );
        stubLoggingEvent();
        stubLoggingException();
      }

      List<JournalAudio> writes() => verify(
        () => mockJournalRepo.updateJournalEntity(
          captureAny(),
          onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
        ),
      ).captured.cast<JournalAudio>();

      test(
        'when each part was spoken is kept with the transcript, beside what '
        'was known about other words',
        () async {
          _registerInteractionCapture();
          const segments = [
            AudioTimedSegment(
              text: transcriptText,
              startMilliseconds: 0,
              endMilliseconds: 2500,
            ),
          ];
          final earlier = spokenTimings(
            text: 'Earlier words',
            audioBytes: const [1],
            providerId: 'other',
            model: 'other-model',
            segments: const [
              AudioTimedSegment(
                text: 'Earlier words',
                startMilliseconds: 0,
                endMilliseconds: 900,
              ),
            ],
            createdAt: DateTime(2024, 3, 15),
          );
          final audio = makeAudioEntity();
          await stubRun(
            first: audio.copyWith(
              data: audio.data.copyWith(transcriptTimings: earlier),
            ),
            writeLands: (_) => true,
          );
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
              onSegments: any(named: 'onSegments'),
            ),
          ).thenAnswer((invocation) {
            (invocation.namedArguments[#onSegments]
                as void Function(List<AudioTimedSegment>))(segments);
            return Stream.value(makeStreamChunk(transcriptText));
          });

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(
              providerType: InferenceProviderType.mistral,
            ),
          );

          final written = writes().last;
          final fingerprint = sha256
              .convert(utf8.encode(transcriptText))
              .toString();
          expect(written.data.transcriptTimings.keys, [
            earlier.keys.single,
            fingerprint,
          ]);
          final timing = written.data.transcriptTimings[fingerprint]!;
          expect(timing.segments, segments);
          expect(
            timing.model,
            written.data.transcripts!.last.model,
          );
          // A passage of it can be played.
          expect(
            spokenHighlight(
              written,
              quote: transcriptText,
              source: AudioHighlightSource.agent,
            )?.endMilliseconds,
            2500,
          );
        },
      );

      test(
        'a write the database never takes fails the run instead of '
        'reporting a transcript nobody can find',
        () async {
          final attribution = _registerInteractionCapture();
          await stubRun(first: makeAudioEntity(), writeLands: (_) => false);
          final errors = <Object>[];

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            onError: errors.add,
          );

          expect(writes(), hasLength(3));
          expect(
            errors.single,
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('was not saved after 3 attempts'),
            ),
          );
          expect(statusOf('audio-1'), InferenceStatus.error);
          // No succeeded record for work whose output does not exist.
          verifyNever(() => attribution.service.finalize(any()));
        },
      );

      test(
        'a write refused because a synced edit landed is re-read and '
        'retried, carrying the edit',
        () async {
          final attribution = _registerInteractionCapture();
          final audio = makeAudioEntity();
          // The peer starred the recording while the model was listening.
          final starredByPeer = audio.copyWith(
            meta: audio.meta.copyWith(starred: true),
          );
          await stubRun(
            first: audio,
            reread: (attempt) => attempt == 1 ? audio : starredByPeer,
            writeLands: (attempt) => attempt == 2,
          );
          final errors = <Object>[];

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            onError: errors.add,
          );

          final attempts = writes();
          expect(attempts, hasLength(2));
          expect(attempts.last.meta.starred, isTrue);
          expect(attempts.last.entryText?.plainText, transcriptText);
          expect(
            attempts.last.data.transcripts?.map((t) => t.transcript),
            [transcriptText],
          );
          expect(errors, isEmpty);
          expect(statusOf('audio-1'), InferenceStatus.idle);
          final record =
              verify(
                    () => attribution.service.finalize(captureAny()),
                  ).captured.single
                  as AiWorkAttribution;
          expect(record.status, AiWorkStatus.succeeded);
        },
      );

      test(
        'text edited while the model was listening is kept, and the '
        'transcript joins the history',
        () async {
          final audio = makeAudioEntity();
          final edited = makeAudioEntity(
            plainText: 'Typed while it was listening',
          );
          await stubRun(
            first: audio,
            reread: (_) => edited,
            writeLands: (_) => true,
          );

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
          );

          final written = writes().single;
          expect(written.entryText?.plainText, 'Typed while it was listening');
          expect(
            written.data.transcripts?.map((t) => t.transcript),
            [transcriptText],
          );
        },
      );

      test(
        're-transcribing replaces text that was there before the run',
        () async {
          final audio = makeAudioEntity(plainText: 'Earlier words');
          await stubRun(first: audio, writeLands: (_) => true);

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
          );

          expect(writes().single.entryText?.plainText, transcriptText);
        },
      );

      test('the write applies only to the version it was built on', () async {
        await stubRun(first: makeAudioEntity(), writeLands: (_) => true);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: makeTranscriptionResult(),
        );

        verify(
          () => mockJournalRepo.updateJournalEntity(
            any(),
            onlyIfUnchanged: true,
          ),
        ).called(1);
      });

      /// The first write that carries [landsOn]'s attempt is stored, though
      /// every write reports false: the next re-read sees it.
      Future<void> stubLandedButFailed(int landsOn) async {
        final audio = makeAudioEntity();
        JournalAudio? stored;
        await stubRun(
          first: audio,
          reread: (_) => stored ?? audio,
          writeLands: (_) => false,
        );
        var attempt = 0;
        when(
          () => mockJournalRepo.updateJournalEntity(
            any(),
            onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
          ),
        ).thenAnswer((invocation) async {
          if (++attempt == landsOn) {
            stored = invocation.positionalArguments.first as JournalAudio;
          }
          return false;
        });
      }

      test(
        'a write that was stored but reported failure is not appended '
        'again, and the run succeeds',
        () async {
          final attribution = _registerInteractionCapture();
          await stubLandedButFailed(1);
          final errors = <Object>[];

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            onError: errors.add,
          );

          expect(writes(), hasLength(1));
          expect(errors, isEmpty);
          expect(statusOf('audio-1'), InferenceStatus.idle);
          final record =
              verify(
                    () => attribution.service.finalize(captureAny()),
                  ).captured.single
                  as AiWorkAttribution;
          expect(record.status, AiWorkStatus.succeeded);
        },
      );

      test(
        'a last attempt that was stored but reported failure is not '
        'reported as lost',
        () async {
          await stubLandedButFailed(3);
          final errors = <Object>[];

          await runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            onError: errors.add,
          );

          expect(writes(), hasLength(3));
          expect(errors, isEmpty);
          expect(statusOf('audio-1'), InferenceStatus.idle);
        },
      );

      test(
        'the request that registers first owns the run, however long its '
        'model lookup takes',
        () async {
          await stubRun(first: makeAudioEntity(), writeLands: (_) => true);
          final overrideProvider = AiConfig.inferenceProvider(
            id: 'p-override',
            baseUrl: 'https://override.example.com',
            name: 'Override Provider',
            inferenceProviderType: InferenceProviderType.openAi,
            apiKey: 'override-key',
            createdAt: DateTime(2024),
          ) as AiConfigInferenceProvider;
          final lookup = Completer<AiConfig?>();
          when(
            () => mockAiConfigRepo.getConfigById('override-model-id'),
          ).thenAnswer((_) => lookup.future);
          when(
            () => mockAiConfigRepo.getConfigById('p-override'),
          ).thenAnswer((_) async => overrideProvider);

          // The user picked a model for this recording; the automatic
          // trigger, with no override, arrives while that lookup is open.
          final picked = runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            overrideModelId: 'override-model-id',
          );
          await pumpEventQueue();
          final automatic = runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
          );
          await pumpEventQueue();
          lookup.complete(
            AiConfig.model(
              id: 'override-model-id',
              name: 'Mistral Cloud',
              providerModelId: 'mistral/voxtral-mini',
              inferenceProviderId: 'p-override',
              createdAt: DateTime(2024),
              inputModalities: const [Modality.audio, Modality.text],
              outputModalities: const [Modality.text],
              isReasoningModel: false,
            ),
          );
          await Future.wait([picked, automatic]);

          verify(
            () => mockCloudRepo.generateWithAudio(
              any(),
              model: 'mistral/voxtral-mini',
              audioBase64: any(named: 'audioBase64'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: overrideProvider,
              systemMessage: any(named: 'systemMessage'),
              speechDictionaryTerms: any(named: 'speechDictionaryTerms'),
            ),
          ).called(1);
          verifyNever(inferenceCall());
        },
      );

      test(
        'a second request while one is in flight joins it: one inference, '
        'one transcript, and both callers see the outcome',
        () async {
          await stubRun(first: makeAudioEntity(), writeLands: (_) => true);
          final inference = StreamController<ChatStreamEvent>();
          addTearDown(inference.close);
          // The run reads the audio file first, which is real IO: wait for
          // the provider call itself rather than a number of event-loop turns.
          final inferenceStarted = Completer<void>();
          stubInference(() {
            if (!inferenceStarted.isCompleted) inferenceStarted.complete();
            return inference.stream;
          });
          final errors = <Object>[];
          var joinedDone = false;

          final first = runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            onError: errors.add,
          );
          await pumpEventQueue();
          final joined = runner
              .runTranscription(
                audioEntryId: 'audio-1',
                automationResult: makeTranscriptionResult(),
                onError: errors.add,
              )
              .whenComplete(() => joinedDone = true);
          await inferenceStarted.future;
          await pumpEventQueue();

          verify(inferenceCall()).called(1);
          expect(joinedDone, isFalse);

          inference.add(makeStreamChunk(transcriptText));
          await inference.close();
          await Future.wait([first, joined]);

          verifyNever(inferenceCall());
          expect(writes(), hasLength(1));
          expect(errors, isEmpty);
          expect(statusOf('audio-1'), InferenceStatus.idle);
        },
      );

      test(
        'a joined request receives the run failure through onError',
        () async {
          await stubRun(first: makeAudioEntity(), writeLands: (_) => true);
          final inference = StreamController<ChatStreamEvent>();
          addTearDown(inference.close);
          stubInference(() => inference.stream);
          final firstErrors = <Object>[];
          final joinedErrors = <Object>[];

          final first = runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            onError: firstErrors.add,
          );
          await pumpEventQueue();
          final joined = runner.runTranscription(
            audioEntryId: 'audio-1',
            automationResult: makeTranscriptionResult(),
            onError: joinedErrors.add,
          );
          await pumpEventQueue();
          final failure = TranscriptionException('Upstream unavailable');
          inference.addError(failure);
          await Future.wait([first, joined]);

          expect(firstErrors.single, same(failure));
          expect(joinedErrors.single, same(failure));
          verify(inferenceCall()).called(1);
        },
      );

      test(
        'a short recording finishing beside a long one on the same task: '
        'both complete, the task runs until the long one ends, and the next '
        'recording transcribes',
        () async {
          final long = makeAudioEntity(id: 'audio-long');
          await stubRun(first: long, writeLands: (_) => true);
          for (final id in ['audio-short', 'audio-next']) {
            when(
              () => mockAiInputRepo.getEntity(id),
            ).thenAnswer((_) async => makeAudioEntity(id: id));
          }
          when(
            () => mockAiInputRepo.buildTaskDetailsJson(id: 'task-1'),
          ).thenAnswer((_) async => '{}');
          final longInference = StreamController<ChatStreamEvent>();
          addTearDown(longInference.close);
          final longStarted = Completer<void>();
          var calls = 0;
          stubInference(() {
            if (++calls > 1) {
              return Stream.fromIterable([makeStreamChunk(transcriptText)]);
            }
            longStarted.complete();
            return longInference.stream;
          });
          final errors = <Object>[];

          final longRun = runner.runTranscription(
            audioEntryId: 'audio-long',
            automationResult: makeTranscriptionResult(),
            linkedTaskId: 'task-1',
            onError: errors.add,
          );
          await longStarted.future;

          await runner.runTranscription(
            audioEntryId: 'audio-short',
            automationResult: makeTranscriptionResult(),
            linkedTaskId: 'task-1',
            onError: errors.add,
          );

          expect(statusOf('audio-short'), InferenceStatus.idle);
          expect(statusOf('audio-long'), InferenceStatus.running);
          // The task's bars stay up while the long recording transcribes.
          expect(statusOf('task-1'), InferenceStatus.running);

          longInference.add(makeStreamChunk(transcriptText));
          await longInference.close();
          await longRun;

          expect(statusOf('audio-long'), InferenceStatus.idle);
          expect(statusOf('task-1'), InferenceStatus.idle);

          await runner.runTranscription(
            audioEntryId: 'audio-next',
            automationResult: makeTranscriptionResult(),
            linkedTaskId: 'task-1',
            onError: errors.add,
          );

          verify(inferenceCall()).called(3);
          expect(
            writes().map((audio) => audio.meta.id),
            unorderedEquals(['audio-short', 'audio-long', 'audio-next']),
          );
          expect(errors, isEmpty);
          expect(statusOf('task-1'), InferenceStatus.idle);
        },
      );

      test('a request after the run finished transcribes again', () async {
        await stubRun(first: makeAudioEntity(), writeLands: (_) => true);

        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: makeTranscriptionResult(),
        );
        await runner.runTranscription(
          audioEntryId: 'audio-1',
          automationResult: makeTranscriptionResult(),
        );

        verify(inferenceCall()).called(2);
      });
    });
  }
}
