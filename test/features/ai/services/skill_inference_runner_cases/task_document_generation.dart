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
      ).thenAnswer((_) async => '{"linked":[]}');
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
            throwsStateError,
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

      test('fails on an empty response instead of returning no text', () async {
        stubTaskContext();
        stubResponse('   ');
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
    });
  }
}
