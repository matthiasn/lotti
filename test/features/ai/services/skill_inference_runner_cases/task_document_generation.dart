part of '../skill_inference_runner_test.dart';

extension _TaskDocumentGenerationCases on _SkillInferenceTestSetup {
  void registerTaskDocumentGeneration() {
    final highEndProvider = testInferenceProvider(id: 'p-high-end');
    const output = AiArtifactReference(
      type: AiArtifactType.journalEntry,
      id: 'version-1',
    );

    void stubTaskContext() {
      when(
        () => mockAiInputRepo.buildTaskDetailsJson(id: 'task-doc'),
      ).thenAnswer((_) async => '{"id":"task-doc"}');
      when(
        () => mockAiInputRepo.buildLinkedTasksJson('task-doc'),
      ).thenAnswer(
        (_) async => '{"linked_from":[{"id":"task-floe"}],"linked_to":[]}',
      );
      when(
        () => mockAiInputRepo.getEntity('task-doc'),
      ).thenAnswer((_) async => makeTaskEntity('task-doc'));
    }

    void stubResponse(String text) {
      when(
        () => mockCloudRepo.generate(
          any(),
          model: any(named: 'model'),
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          provider: any(named: 'provider'),
          systemMessage: any(named: 'systemMessage'),
          impactCollector: any(named: 'impactCollector'),
        ),
      ).thenAnswer((_) => Stream.value(makeStreamChunk(text)));
    }

    ResolvedProfile profileWithHighEnd() => makePromptGenerationResult(
      thinkingHighEndModelId: 'models/high-end',
      thinkingHighEndProvider: highEndProvider,
    ).resolvedProfile!;

    group('generateTaskDocument', () {
      group('thinking level', () {
        final mistral = testInferenceProvider(
          id: 'p-mistral',
          inferenceProviderType: InferenceProviderType.mistral,
          name: 'Mistral',
        );
        ResolvedProfile flashProfile() => ResolvedProfile(
          thinkingModelId: 'models/gemini-flash',
          thinkingProvider: testInferenceProvider(id: 'p-flash'),
          thinkingHighEndModelId: 'mistral-5-flash',
          thinkingHighEndProvider: mistral,
          // The profile's level for this slot, as ProfileResolver puts it
          // on the model.
          thinkingHighEndModel: AiConfig.model(
            id: 'm-flash',
            name: 'Flash Five',
            providerModelId: 'mistral-5-flash',
            inferenceProviderId: 'p-mistral',
            createdAt: DateTime(2026, 12, 13),
            inputModalities: const [Modality.text],
            outputModalities: const [Modality.text],
            isReasoningModel: true,
            geminiThinkingMode: GeminiThinkingMode.medium,
          ) as AiConfigModel,
        );

        Future<GeminiThinkingMode?> sentLevel({
          GeminiThinkingMode? thinkingMode,
        }) async {
          stubTaskContext();
          stubLoggingEvent();
          when(
            () => mockCloudRepo.generate(
              any(),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              geminiThinkingMode: any(named: 'geminiThinkingMode'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).thenAnswer(
            (_) => Stream.value(
              makeStreamChunk('## Summary\nS\n\n## Document\nD'),
            ),
          );
          await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: flashProfile(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
            thinkingMode: thinkingMode,
          );
          return verify(
                () => mockCloudRepo.generate(
                  any(),
                  model: any(named: 'model'),
                  temperature: any(named: 'temperature'),
                  baseUrl: any(named: 'baseUrl'),
                  apiKey: any(named: 'apiKey'),
                  provider: any(named: 'provider'),
                  systemMessage: any(named: 'systemMessage'),
                  geminiThinkingMode: captureAny(named: 'geminiThinkingMode'),
                  impactCollector: any(named: 'impactCollector'),
                ),
              ).captured.single
              as GeminiThinkingMode?;
        }

        test(
          'the level the user chose is the one the model is asked for',
          () async {
            expect(
              await sentLevel(thinkingMode: GeminiThinkingMode.high),
              GeminiThinkingMode.high,
            );
          },
        );

        test("with none chosen, the model's own level is asked for", () async {
          expect(await sentLevel(), GeminiThinkingMode.medium);
        });
      });

      test(
        'an image file that cannot be read is logged and left out, and the '
        'document is still written, from the text alone',
        () async {
          stubTaskContext();
          stubLoggingEvent();
          stubResponse('## Summary\nS\n\n## Document\nD');
          final stored = File('${tempDir.path}/images/test.jpg');
          await stored.parent.create(recursive: true);
          await stored.writeAsBytes([0xFF, 0xD8]);
          // Unreadable: it exists, but reading it throws.
          Process.runSync('chmod', ['000', stored.path]);
          addTearDown(() => Process.runSync('chmod', ['644', stored.path]));
          when(
            () => mockAiInputRepo.getEntity('img-1'),
          ).thenAnswer((_) async => makeImageEntity());

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
            sources: const {},
            imageIds: ['img-1'],
          );

          expect(draft.markdown, 'D');
          verify(
            () => mockLoggingService.error(
              LogDomain.ai,
              any<Object>(that: isA<FileSystemException>()),
              stackTrace: any(named: 'stackTrace'),
              subDomain: any(named: 'subDomain'),
              message: 'Image img-1 left out of the document call',
            ),
          ).called(1);
          verifyNever(
            () => mockCloudRepo.generateWithImages(
              any(),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              images: any(named: 'images'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          );
        },
        // Unreadable files need POSIX permissions.
        skip: Platform.isWindows,
      );

      test(
        'shows the model the images the user picked, skipping an id that is '
        'no longer an image, and writes as usual without any',
        () async {
          stubTaskContext();
          stubLoggingEvent();
          final stored = File('${tempDir.path}/images/test.jpg');
          await stored.parent.create(recursive: true);
          await stored.writeAsBytes([0xFF, 0xD8]);
          when(
            () => mockAiInputRepo.getEntity('img-1'),
          ).thenAnswer((_) async => makeImageEntity());
          when(
            () => mockAiInputRepo.getEntity('img-gone'),
          ).thenAnswer((_) async => null);
          when(
            () => mockCloudRepo.generateWithImages(
              any(),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              images: any(named: 'images'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).thenAnswer(
            (_) => Stream.value(
              makeStreamChunk('## Summary\nS\n\n## Document\nD'),
            ),
          );

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
            sources: const {},
            imageIds: ['img-1', 'img-gone'],
          );

          expect(draft.markdown, 'D');
          final images =
              verify(
                    () => mockCloudRepo.generateWithImages(
                      any(),
                      baseUrl: any(named: 'baseUrl'),
                      apiKey: any(named: 'apiKey'),
                      model: any(named: 'model'),
                      temperature: any(named: 'temperature'),
                      images: captureAny(named: 'images'),
                      provider: any(named: 'provider'),
                      systemMessage: any(named: 'systemMessage'),
                      impactCollector: any(named: 'impactCollector'),
                    ),
                  ).captured.single
                  as List<String>;
          expect(images, hasLength(1));
          verifyNever(
            () => mockCloudRepo.generate(
              any(),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          );
        },
      );

      test(
        'reads only the sources it is allowed, names the ones that held '
        'something, and returns the one-liner apart from the summary',
        () async {
          stubTaskContext();
          when(
            () => mockAiInputRepo.buildCategoryKnowledge('task-doc'),
          ).thenAnswer((_) async => 'Penguins nest in colonies.');
          stubResponse(
            '## One-liner\nNotes from the roll-call.\n\n'
            '## Summary\nWho answered.\n\n## Document\nEvery penguin.',
          );
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes from the roll-call.',
            output: output,
            sources: {DocumentSource.categoryKnowledge},
          );

          expect(draft.oneLiner, 'Notes from the roll-call.');
          expect(draft.summary, 'Who answered.');
          expect(draft.markdown, 'Every penguin.');
          expect(draft.sources, {DocumentSource.categoryKnowledge});
          verifyNever(() => mockAiInputRepo.buildLinkedTasksJson(any()));
          final userMessage =
              verify(
                    () => mockCloudRepo.generate(
                      captureAny(),
                      model: any(named: 'model'),
                      temperature: any(named: 'temperature'),
                      baseUrl: any(named: 'baseUrl'),
                      apiKey: any(named: 'apiKey'),
                      provider: any(named: 'provider'),
                      systemMessage: any(named: 'systemMessage'),
                      impactCollector: any(named: 'impactCollector'),
                    ),
                  ).captured.single
                  as String;
          expect(userMessage, contains('Penguins nest in colonies.'));
        },
      );

      String capturedUserMessage() =>
          verify(
                () => mockCloudRepo.generate(
                  captureAny(),
                  model: any(named: 'model'),
                  temperature: any(named: 'temperature'),
                  baseUrl: any(named: 'baseUrl'),
                  apiKey: any(named: 'apiKey'),
                  provider: any(named: 'provider'),
                  systemMessage: any(named: 'systemMessage'),
                  impactCollector: any(named: 'impactCollector'),
                ),
              ).captured.single
              as String;

      test(
        "a task in a project is written from the project's state and "
        'summary beside its linked tasks, category knowledge and pull '
        'requests',
        () async {
          stubTaskContext();
          when(
            () => mockAiInputRepo.buildCategoryKnowledge('task-doc'),
          ).thenAnswer((_) async => 'Penguins nest in colonies.');
          when(
            () => mockPullRequestContext.contextFor(
              'task-doc',
              audience: PullRequestContextAudience.codingPrompt,
            ),
          ).thenAnswer((_) async => 'PR #7 Count the colony: merged');
          when(
            () => mockAiInputRepo.buildProjectContextJsonForTask(
              'task-doc',
              requireReport: false,
            ),
          ).thenAnswer(
            (_) async => jsonEncode({
              'project': {'title': 'Colony census', 'status': 'ON HOLD'},
              'latestProjectAgentReport': {
                'tldr': 'Waiting for the ice to settle.',
              },
            }),
          );
          stubResponse('## Summary\nS\n\n## Document\nD');
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill.copyWith(id: skillPromptGenId),
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
          );

          expect(draft.sources, DocumentSource.values.toSet());
          final userMessage = capturedUserMessage();
          expect(userMessage, contains('**Project:**'));
          expect(userMessage, contains('"status":"ON HOLD"'));
          expect(userMessage, contains('Waiting for the ice to settle.'));
          expect(userMessage, contains('Penguins nest in colonies.'));
          expect(userMessage, contains('"id":"task-floe"'));
          expect(userMessage, contains('PR #7 Count the colony: merged'));
        },
      );

      test(
        'a project switched off is never read, and a task in no project '
        'gets no project block',
        () async {
          stubTaskContext();
          stubResponse('## Summary\nS\n\n## Document\nD');
          stubLoggingEvent();

          final narrowed = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
            sources: {DocumentSource.linkedTasks},
          );

          expect(narrowed.sources, {DocumentSource.linkedTasks});
          expect(capturedUserMessage(), isNot(contains('**Project:**')));
          verifyNever(
            () => mockAiInputRepo.buildProjectContextJsonForTask(
              any(),
              requireReport: any(named: 'requireReport'),
            ),
          );

          // The setup's task is in no project: the repository answers `{}`.
          final unprojected = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
          );

          expect(unprojected.sources, {DocumentSource.linkedTasks});
          final userMessage = capturedUserMessage();
          expect(userMessage, isNot(contains('**Project:**')));
          expect(userMessage, isNot(contains('{}')));
        },
      );

      test(
        'with every source switched off reads the task alone',
        () async {
          stubTaskContext();
          stubResponse('## Summary\nS\n\n## Document\nD');
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
            sources: const {},
          );

          expect(draft.sources, isEmpty);
          verifyNever(() => mockAiInputRepo.buildLinkedTasksJson(any()));
          verifyNever(() => mockAiInputRepo.buildCategoryKnowledge(any()));
          verify(
            () => mockAiInputRepo.buildTaskDetailsJson(id: 'task-doc'),
          ).called(1);
        },
      );

      test(
        'an unlinked task does not name linked tasks among its sources',
        () async {
          stubTaskContext();
          when(
            () => mockAiInputRepo.buildLinkedTasksJson('task-doc'),
          ).thenAnswer(
            (_) async => '{"linked_from":[],"linked_to":[]}',
          );
          stubResponse('## Summary\nS\n\n## Document\nD');
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
          );

          expect(draft.sources, isEmpty);
        },
      );

      test(
        'without a choice reads every source; one that held nothing is not '
        'named, and a draft without a one-liner has none',
        () async {
          stubTaskContext();
          stubResponse('## Summary\nS\n\n## Document\nD');
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Notes.',
            output: output,
          );

          // The setup's category knowledge and pull requests are empty.
          expect(draft.sources, {DocumentSource.linkedTasks});
          expect(draft.oneLiner, isNull);
          verify(() => mockAiInputRepo.buildLinkedTasksJson('task-doc'))
              .called(1);
          verify(() => mockAiInputRepo.buildCategoryKnowledge('task-doc'))
              .called(1);
        },
      );

      test(
        'writes on the high-end model from the request in the task context, '
        'returns the prompt and its summary, and saves nothing',
        () async {
          stubTaskContext();
          stubResponse(
            '## Summary\nFix the sync stall.\n\n## Prompt\nReproduce it.',
          );
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Write a coding prompt for the sync fix.',
            output: output,
          );

          expect(draft.markdown, 'Reproduce it.');
          expect(draft.summary, 'Fix the sync stall.');
          final captured = verify(
            () => mockCloudRepo.generate(
              captureAny(),
              model: captureAny(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: captureAny(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).captured;
          final userMessage = captured[0] as String;
          expect(userMessage, contains('Write a coding prompt for the sync'));
          expect(userMessage, contains('{"id":"task-doc"}'));
          expect(captured[1], 'models/high-end');
          expect(captured[2], highEndProvider);
          verifyNever(
            () => mockAiInputRepo.createAiResponseEntry(
              id: any(named: 'id'),
              data: any(named: 'data'),
              start: any(named: 'start'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          );
        },
      );

      test(
        'attributes the call to the output it names and finalizes the '
        'attribution',
        () async {
          final attribution = _registerInteractionCapture();
          stubTaskContext();
          stubResponse('## Summary\nS\n\n## Prompt\nP');
          stubLoggingEvent();

          await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'A coding prompt.',
            output: output,
          );

          final start =
              verify(
                    () => attribution.service.begin(captureAny()),
                  ).captured.single
                  as AiAttributionStart;
          expect(start.intendedOutputs, [output]);
          expect(start.taskId, 'task-doc');
          expect(_capturedEvents(attribution), hasLength(1));
          verify(() => attribution.service.finalize(any())).called(1);
        },
      );

      test(
        'counts a prompt skill as prompt work, and any other writing skill '
        'as text',
        () async {
          final attribution = _registerInteractionCapture();
          final meeting = findDocumentSkillDefault(
            documentSkillMeetingSummaryId,
          )!;
          for (final (skill, expected) in [
            (
              testPromptGenSkill.copyWith(id: skillPromptGenId),
              AiWorkType.codingPrompt,
            ),
            (
              testPromptGenSkill.copyWith(
                id: documentSkillCustomizationId(skillPromptGenId),
              ),
              AiWorkType.codingPrompt,
            ),
            (meeting, AiWorkType.textGeneration),
            (
              meeting.copyWith(id: 'document-skill-own'),
              AiWorkType.textGeneration,
            ),
          ]) {
            clearInteractions(attribution.service);
            stubTaskContext();
            stubResponse('## Summary\nS\n\n## Document\nD');
            stubLoggingEvent();

            await runner.generateTaskDocument(
              skill: skill,
              profile: profileWithHighEnd(),
              taskId: 'task-doc',
              request: 'Write it.',
              output: output,
            );

            final start =
                verify(
                      () => attribution.service.begin(captureAny()),
                    ).captured.single
                    as AiAttributionStart;
            expect(start.workType, expected, reason: skill.id);
          }
        },
      );

      test(
        'keeps a response without sections whole, with no summary',
        () async {
          stubTaskContext();
          stubResponse('Just the prompt.');
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'A coding prompt.',
            output: output,
          );

          expect(draft.markdown, 'Just the prompt.');
          expect(draft.summary, isNull);
        },
      );

      test(
        'refuses a profile without a high-end model before any call, rather '
        'than falling back to the thinking model',
        () async {
          await expectLater(
            runner.generateTaskDocument(
              skill: testPromptGenSkill,
              profile: makePromptGenerationResult().resolvedProfile!,
              taskId: 'task-doc',
              request: 'A coding prompt.',
              output: output,
            ),
            throwsA(
              isA<DocumentModelUnavailable>().having(
                (e) => e.problem,
                'problem',
                DocumentModelProblem.noHighEndModel,
              ),
            ),
          );
          verifyNever(
            () => mockCloudRepo.generate(
              any(),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          );
        },
      );

      test(
        "writes with the skill's own model over the profile's, its "
        'instructions followed by the output format',
        () async {
          final ownProvider = testInferenceProvider(id: 'p-own');
          final ownModel = AiConfig.model(
            id: 'model-own',
            name: 'Own model',
            providerModelId: 'models/own',
            inferenceProviderId: 'p-own',
            createdAt: DateTime(2026),
            inputModalities: const [Modality.text],
            outputModalities: const [Modality.text],
            isReasoningModel: true,
          );
          when(
            () => mockAiConfigRepo.getConfigById('model-own'),
          ).thenAnswer((_) async => ownModel);
          when(
            () => mockAiConfigRepo.getConfigById('p-own'),
          ).thenAnswer((_) async => ownProvider);
          stubTaskContext();
          stubResponse('## Summary\nS\n\n## Document\nThe email.');
          stubLoggingEvent();

          final draft = await runner.generateTaskDocument(
            skill: testPromptGenSkill.copyWith(
              systemInstructions: 'Write a follow-up email.',
              preferredModelId: 'model-own',
            ),
            profile: profileWithHighEnd(),
            taskId: 'task-doc',
            request: 'Email the colony.',
            output: output,
          );

          expect(draft.markdown, 'The email.');
          final captured = verify(
            () => mockCloudRepo.generate(
              any(),
              model: captureAny(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: captureAny(named: 'provider'),
              systemMessage: captureAny(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).captured;
          expect(captured[0], 'models/own');
          expect(captured[1], ownProvider);
          final system = captured[2] as String;
          expect(system, contains('Write a follow-up email.'));
          expect(system, contains(documentSkillOutputFormat));
          expect(
            system.indexOf('Write a follow-up email.'),
            lessThan(system.indexOf(documentSkillOutputFormat)),
          );
        },
      );

      test(
        "refuses before any call when the skill's own model is gone, "
        "rather than writing on the profile's",
        () async {
          when(
            () => mockAiConfigRepo.getConfigById('model-gone'),
          ).thenAnswer((_) async => null);

          await expectLater(
            runner.generateTaskDocument(
              skill: testPromptGenSkill.copyWith(
                preferredModelId: 'model-gone',
              ),
              profile: profileWithHighEnd(),
              taskId: 'task-doc',
              request: 'A coding prompt.',
              output: output,
            ),
            throwsA(
              isA<DocumentModelUnavailable>().having(
                (e) => e.problem,
                'problem',
                DocumentModelProblem.assignedModelUnavailable,
              ),
            ),
          );
          verifyNever(
            () => mockCloudRepo.generate(
              any(),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          );
        },
      );

      test('refuses a task that no longer exists before any call', () async {
        when(
          () => mockAiInputRepo.getEntity('task-gone'),
        ).thenAnswer((_) async => null);

        await expectLater(
          runner.generateTaskDocument(
            skill: testPromptGenSkill,
            profile: profileWithHighEnd(),
            taskId: 'task-gone',
            request: 'A coding prompt.',
            output: output,
          ),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('task-gone not found'),
            ),
          ),
        );
        verifyNever(
          () => mockCloudRepo.generate(
            any(),
            model: any(named: 'model'),
            temperature: any(named: 'temperature'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: any(named: 'provider'),
            systemMessage: any(named: 'systemMessage'),
            impactCollector: any(named: 'impactCollector'),
          ),
        );
      });

      for (final response in [
        '   ',
        '## Summary\nPaid.\n\n## Document\n  ',
        '## Prompt',
      ]) {
        test('rejects an empty document body in "$response"', () async {
          stubTaskContext();
          stubResponse(response);
          stubLoggingEvent();

          await expectLater(
            runner.generateTaskDocument(
              skill: testPromptGenSkill,
              profile: profileWithHighEnd(),
              taskId: 'task-doc',
              request: 'A coding prompt.',
              output: output,
            ),
            throwsStateError,
          );
        });
      }
    });

    group('summarizeTaskDocument', () {
      Future<DocumentTextSummary> summarize(ResolvedProfile profile) =>
          runner.summarizeTaskDocument(
            profile: profile,
            taskId: 'task-doc',
            title: 'Feeding plan',
            markdown: 'Feed the colony at noon.',
            output: output,
          );

      test("reads the title and the text with the profile's thinking model — "
          'not the high-end one, and nothing else of the task — and answers '
          'with the one-liner and the summary', () async {
        stubTaskContext();
        stubLoggingEvent();
        stubResponse(
          '## One-liner\nWhen the colony is fed.\n\n'
          '## Summary\nThe colony is fed at noon.',
        );
        final profile = profileWithHighEnd();

        final described = await summarize(profile);

        expect(described.oneLiner, 'When the colony is fed.');
        expect(described.summary, 'The colony is fed at noon.');
        final captured = verify(
          () => mockCloudRepo.generate(
            captureAny(),
            model: captureAny(named: 'model'),
            temperature: any(named: 'temperature'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: captureAny(named: 'provider'),
            systemMessage: captureAny(named: 'systemMessage'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).captured;
        final userMessage = captured[0] as String;
        expect(userMessage, contains('Title: Feeding plan'));
        expect(
          userMessage,
          contains('<document>\nFeed the colony at noon.\n</document>'),
        );
        expect(captured[1], profile.thinkingModelId);
        expect(captured[1], isNot('models/high-end'));
        expect(captured[2], profile.thinkingProvider);
        expect(captured[3], documentSummarySkill.systemInstructions);
        verifyNever(
          () => mockAiInputRepo.buildTaskDetailsJson(id: any(named: 'id')),
        );
      });

      test('answers with null for a part the model left out', () async {
        stubTaskContext();
        stubLoggingEvent();
        stubResponse('## One-liner\nWhen the colony is fed.');

        final described = await summarize(profileWithHighEnd());

        expect(described.oneLiner, 'When the colony is fed.');
        expect(described.summary, isNull);
      });

      test('answers with nothing for a response in no section, or with an '
          'empty summary', () async {
        stubTaskContext();
        stubLoggingEvent();
        stubResponse('It is a feeding plan.\n\n## Summary\n  ');

        final described = await summarize(profileWithHighEnd());

        expect(described.oneLiner, isNull);
        expect(described.summary, isNull);
      });

      test('attributes the call to the version described, as text work the '
          'summary skill did unasked — automation, not a request of the '
          "user's — and finalizes it", () async {
        final attribution = _registerInteractionCapture();
        stubTaskContext();
        stubLoggingEvent();
        stubResponse('## One-liner\nO\n\n## Summary\nS');

        await summarize(profileWithHighEnd());

        final start =
            verify(
                  () => attribution.service.begin(captureAny()),
                ).captured.single
                as AiAttributionStart;
        expect(start.intendedOutputs, [output]);
        expect(start.taskId, 'task-doc');
        expect(start.workType, AiWorkType.textGeneration);
        expect(start.trigger.skillId, documentSummarySkillId);
        expect(start.trigger.type, AiTriggerType.automatic);
        expect(start.initiator.type, AiActorType.automation);
        expect(start.initiator.id, 'automation:$documentSummarySkillId');
        expect(_capturedEvents(attribution), hasLength(1));
        verify(() => attribution.service.finalize(any())).called(1);
      });

      group('a call that fails', () {
        final failure = StateError('offline');

        void stubFailure() => when(
          () => mockCloudRepo.generate(
            any(),
            model: any(named: 'model'),
            temperature: any(named: 'temperature'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: any(named: 'provider'),
            systemMessage: any(named: 'systemMessage'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).thenAnswer((_) => Stream.error(failure));

        test('closes its attribution as failed, so no session stays open, '
            "and fails with the call's own error", () async {
          final attribution = _registerInteractionCapture();
          stubTaskContext();
          stubLoggingEvent();
          stubFailure();

          await expectLater(
            summarize(profileWithHighEnd()),
            throwsA(same(failure)),
          );

          final closed =
              verify(
                    () => attribution.service.finalize(captureAny()),
                  ).captured.single
                  as AiWorkAttribution;
          expect(closed.status, AiWorkStatus.failed);
          expect(closed.errorCode, 'document_summary_failed');
          expect(closed.primaryOutput, output);
          expect(_capturedEvents(attribution), hasLength(1));
        });

        test('still fails with its own error when closing the attribution '
            'fails too, which is logged', () async {
          final attribution = _registerInteractionCapture();
          stubTaskContext();
          stubLoggingEvent();
          stubLoggingException();
          stubFailure();
          final closing = StateError('ledger closed');
          when(
            () => attribution.service.finalize(any()),
          ).thenThrow(closing);

          await expectLater(
            summarize(profileWithHighEnd()),
            throwsA(same(failure)),
          );

          verify(
            () => mockLoggingService.error(
              LogDomain.ai,
              closing,
              stackTrace: any<StackTrace?>(
                named: 'stackTrace',
                that: isNotNull,
              ),
              subDomain: 'summarizeTaskDocument.accounting',
            ),
          ).called(1);
        });
      });

      test('throws for a task that is gone, before any call', () async {
        when(
          () => mockAiInputRepo.getEntity('task-doc'),
        ).thenAnswer((_) async => null);

        await expectLater(summarize(profileWithHighEnd()), throwsStateError);
        verifyNever(
          () => mockCloudRepo.generate(
            any(),
            model: any(named: 'model'),
            temperature: any(named: 'temperature'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: any(named: 'provider'),
            systemMessage: any(named: 'systemMessage'),
            impactCollector: any(named: 'impactCollector'),
          ),
        );
      });
    });

    group('writeEventChapter', () {
      final event = testRehearsalEvent;

      test("reads the sources with the profile's high-end model, or its "
          "thinking model where it has none, as the user's own request on the "
          'event', () async {
        final attribution = _registerInteractionCapture();
        stubLoggingEvent();
        stubResponse(' {"paragraphs": []} ');
        final highEnd = profileWithHighEnd();
        final plain = makePromptGenerationResult().resolvedProfile!;
        for (final (profile, model, provider) in [
          (highEnd, 'models/high-end', highEndProvider),
          (plain, plain.thinkingModelId, plain.thinkingProvider),
        ]) {
          expect(
            await runner.writeEventChapter(
              profile: profile,
              event: event,
              sources: '<source number="1">We rowed.</source>',
              output: output,
            ),
            '{"paragraphs": []}',
          );
          final captured = verify(
            () => mockCloudRepo.generate(
              captureAny(),
              model: captureAny(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: captureAny(named: 'provider'),
              systemMessage: captureAny(named: 'systemMessage'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).captured;
          expect(captured[0], endsWith('We rowed.</source>'));
          expect(captured.sublist(1), [
            model,
            provider,
            eventChapterSkill.systemInstructions,
          ]);
        }

        final start =
            verify(
                  () => attribution.service.begin(captureAny()),
                ).captured.first
                as AiAttributionStart;
        expect(start.intendedOutputs, [output]);
        expect(start.taskId, isNull);
        expect(start.trigger.skillId, eventChapterSkillId);
        expect(start.trigger.type, isNot(AiTriggerType.automatic));
        expect(start.initiator.type, isNot(AiActorType.automation));
      });
    });
  }
}
