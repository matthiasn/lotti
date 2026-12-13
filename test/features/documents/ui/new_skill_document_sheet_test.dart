import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/ui/inference_profile_slot_field.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/documents/ui/new_skill_document_sheet.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../agents/fake_task_document_source.dart';
import '../../ai/test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final prompt = findDocumentSkillDefault(skillPromptGenId)!;
  final meeting = findDocumentSkillDefault(documentSkillMeetingSummaryId)!;
  final skills = [
    DocumentSkill(skill: meeting, defaultSkill: meeting),
    DocumentSkill(skill: prompt, defaultSkill: prompt),
  ];
  final writer = AiConfig.model(
    id: 'm-writer',
    name: 'Writer Pro',
    providerModelId: 'm-writer',
    inferenceProviderId: 'p1',
    createdAt: DateTime(2026, 12, 13),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
  );
  final cloud = AiTestDataFactory.createTestProvider(
    id: 'p1',
    name: 'Penguin Cloud',
  );
  final profile = AiConfig.inferenceProfile(
    id: 'profile-1',
    name: 'Penguin profile',
    createdAt: DateTime(2026, 12, 13),
    thinkingModelId: 'm-fast',
    thinkingHighEndModelId: 'm-writer',
  );

  late MockAiConfigRepository repository;
  late MockTaskDocumentGenerator generator;
  late MockJournalDb journalDb;
  late SettingsDb settingsDb;
  late FakeTaskDocumentSource documents;

  void generates(Future<TaskDocumentGeneration> Function() outcome) => when(
    () => generator.generate(
      taskId: any(named: 'taskId'),
      skillId: any(named: 'skillId'),
      modelId: any(named: 'modelId'),
      profileId: any(named: 'profileId'),
      request: any(named: 'request'),
      versionId: any(named: 'versionId'),
      sources: any(named: 'sources'),
    ),
  ).thenAnswer((_) => outcome());

  setUp(() {
    repository = MockAiConfigRepository();
    generator = MockTaskDocumentGenerator();
    journalDb = MockJournalDb();
    settingsDb = SettingsDb(inMemoryDatabase: true);
    documents = FakeTaskDocumentSource()
      ..applyOutcome = const TaskDocumentApplied(
        documentId: 'doc-roll-call',
        versionId: 'v-1',
      );
    when(() => repository.getConfigById(any())).thenAnswer(
      (invocation) async => switch (invocation.positionalArguments.first) {
        'profile-1' => profile,
        'm-writer' => writer,
        'p1' => cloud,
        _ => null,
      },
    );
    when(
      () => repository.watchConfigsByType(any()),
    ).thenAnswer((_) => Stream.value([writer]));
    when(
      () => journalDb.journalEntityMapForIdsIncludingDeleted(any()),
    ).thenAnswer((_) async => {});
    generates(
      () async => const TaskDocumentGenerated(
        markdown: 'Fix the roll-call count.',
        summary: 'A prompt for the recount.',
        skillId: skillPromptGenId,
        skillRevision: 'rev-1',
      ),
    );
  });
  tearDown(() => settingsDb.close());

  /// Opens the sheet over a page, so Generate's close can be seen.
  Future<void> open(
    WidgetTester tester, {
    String? profileId = 'profile-1',
    DomainLogger? logger,
  }) async {
    await tester.binding.setSurfaceSize(const Size(600, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                    body: SingleChildScrollView(
                      child: NewSkillDocumentSheet(taskId: 'task-1'),
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        overrides: [
          documentSkillsProvider.overrideWith((ref) => Stream.value(skills)),
          aiConfigRepositoryProvider.overrideWithValue(repository),
          subjectProfileIdProvider.overrideWith(
            (ref, taskId) async => profileId,
          ),
          taskDocumentSourceProvider.overrideWithValue(documents),
          taskDocumentGeneratorProvider.overrideWithValue(generator),
          proposedDocumentDraftsProvider.overrideWithValue(
            ProposedDocumentDrafts(settingsDb: settingsDb),
          ),
          journalDbProvider.overrideWithValue(journalDb),
          domainLoggerProvider.overrideWithValue(logger ?? MockDomainLogger()),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  DesignSystemButton generate(WidgetTester tester) =>
      tester.widget<DesignSystemButton>(
        find.byKey(NewSkillDocumentSheetKeys.generate),
      );

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(NewSkillDocumentSheetKeys.titleField),
      'Roll-call fix prompt',
    );
    await tester.enterText(
      find.byKey(NewSkillDocumentSheetKeys.requestField),
      'Fix the double count at the roll-call.',
    );
    await tester.tap(find.text('Choose a skill'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coding prompt').last);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Generate waits for a title, a request and a skill, then writes the '
    "document at once with the task profile's model and closes",
    (tester) async {
      await open(tester);

      expect(generate(tester).onPressed, isNull);
      await fill(tester);
      expect(find.text('Writer Pro · default'), findsOneWidget);
      expect(find.text('Sent to Penguin Cloud to write'), findsOneWidget);
      expect(generate(tester).onPressed, isNotNull);

      await tester.tap(find.byKey(NewSkillDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      final call = verify(
        () => generator.generate(
          taskId: 'task-1',
          skillId: skillPromptGenId,
          modelId: null,
          profileId: 'profile-1',
          request: 'Fix the double count at the roll-call.',
          versionId: any(named: 'versionId'),
          sources: captureAny(named: 'sources'),
        ),
      )..called(1);
      // Every source on: none named, so the call reads them all.
      expect(call.captured.single, isNull);
      expect(documents.applied.single.newTitle, 'Roll-call fix prompt');
      expect(documents.applied.single.markdown, 'Fix the roll-call count.');
      expect(documents.applied.single.firstDraft, isTrue);
      expect(find.byType(NewSkillDocumentSheet), findsNothing);
      expect(find.text('Document written'), findsOneWidget);
    },
  );

  testWidgets('a source the user turns off is left out of the call', (
    tester,
  ) async {
    await open(tester);
    await fill(tester);

    await tester.tap(
      find.byKey(
        DocumentWritingControlsKeys.source(DocumentSource.pullRequests),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NewSkillDocumentSheetKeys.generate));
    await tester.pumpAndSettle();

    final sources =
        verify(
              () => generator.generate(
                taskId: any(named: 'taskId'),
                skillId: any(named: 'skillId'),
                modelId: any(named: 'modelId'),
                profileId: any(named: 'profileId'),
                request: any(named: 'request'),
                versionId: any(named: 'versionId'),
                sources: captureAny(named: 'sources'),
              ),
            ).captured.single
            as Set<DocumentSource>;
    expect(sources, {
      DocumentSource.linkedTasks,
      DocumentSource.categoryKnowledge,
    });
  });

  testWidgets(
    'a failed write keeps the sheet open with what was typed, and the next '
    'Generate stores the saved text without paying for the call again',
    (tester) async {
      documents.applyOutcome = const TaskDocumentApplyRefused(
        reason: 'the task is busy',
        permanent: false,
      );
      await open(tester);
      await fill(tester);

      await tester.tap(find.byKey(NewSkillDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      expect(find.byType(NewSkillDocumentSheet), findsOneWidget);
      expect(find.text('Roll-call fix prompt'), findsOneWidget);
      expect(
        find.text(
          'The document could not be written. Check the skill and the model, '
          'then try again.',
        ),
        findsOneWidget,
      );
      // The text is written: what it was asked for can no longer change,
      // since the next Generate only stores it.
      expect(
        find.text(
          'The text is already written. Generate saves it to the task, with '
          'no new writing call.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(
              find.byKey(NewSkillDocumentSheetKeys.requestField),
            )
            .enabled,
        isFalse,
      );

      documents.applyOutcome = const TaskDocumentApplied(
        documentId: 'doc-roll-call',
        versionId: 'v-1',
      );
      await tester.tap(find.byKey(NewSkillDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      verify(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      ).called(1);
      expect(documents.applied, hasLength(2));
      expect(find.byType(NewSkillDocumentSheet), findsNothing);
    },
  );

  testWidgets(
    'without a profile model, Generate waits until the user picks one',
    (tester) async {
      when(
        () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) => Stream.value([cloud]));
      await open(tester, profileId: null);
      await fill(tester);

      expect(find.text('Choose a model'), findsOneWidget);
      expect(generate(tester).onPressed, isNull);

      await tester.tap(find.text('Choose a model'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Writer Pro').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NewSkillDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      verify(
        () => generator.generate(
          taskId: 'task-1',
          skillId: any(named: 'skillId'),
          modelId: 'm-writer',
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'a write that throws is logged, and the sheet stays open saying so',
    (tester) async {
      final logger = MockDomainLogger();
      documents.applyError = Exception('disk full');
      await open(tester, logger: logger);
      await fill(tester);

      await tester.tap(find.byKey(NewSkillDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      expect(find.byType(NewSkillDocumentSheet), findsOneWidget);
      expect(
        find.text(
          'The document could not be written. Check the skill and the model, '
          'then try again.',
        ),
        findsOneWidget,
      );
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          any<Object>(),
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'NewSkillDocumentSheet',
          message: any(named: 'message'),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'a sheet closed while its document is written leaves the page the user '
    'went on to alone when the write lands',
    (tester) async {
      final writing = Completer<TaskDocumentGeneration>();
      generates(() => writing.future);
      await open(tester);
      await fill(tester);
      await tester.tap(find.byKey(NewSkillDocumentSheetKeys.generate));
      await tester.pump();
      // While it writes, the model can no longer change.
      expect(find.byType(ModelSlotField), findsNothing);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..pop();
      await tester.pumpAndSettle();
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('elsewhere')),
        ),
      );
      await tester.pumpAndSettle();

      writing.complete(
        const TaskDocumentGenerated(
          markdown: 'Fix the roll-call count.',
          summary: 'A prompt for the recount.',
          skillId: skillPromptGenId,
          skillRevision: 'rev-1',
        ),
      );
      await tester.pumpAndSettle();

      // Written all the same, and the page the user is on stays.
      expect(documents.applied, hasLength(1));
      expect(find.text('elsewhere'), findsOneWidget);
    },
  );
}
