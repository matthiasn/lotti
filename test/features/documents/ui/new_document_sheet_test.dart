import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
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
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document_sheet.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_utils/material_ui_finders.dart';
import '../../../widget_test_utils.dart';
import '../../agents/fake_task_document_source.dart';
import '../../ai/test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final prompt = findDocumentSkillDefault(skillPromptGenId)!;
  final meeting = findDocumentSkillDefault(documentSkillMeetingSummaryId)!;
  final general = findDocumentSkillDefault(documentSkillGeneralId)!;
  final skills = [
    DocumentSkill(skill: general, defaultSkill: general),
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
  late MockTaskDocumentRepository documentRepository;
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
      imageIds: any(named: 'imageIds'),
      thinkingMode: any(named: 'thinkingMode'),
    ),
  ).thenAnswer((_) => outcome());

  setUp(() {
    repository = MockAiConfigRepository();
    generator = MockTaskDocumentGenerator();
    journalDb = MockJournalDb();
    documentRepository = MockTaskDocumentRepository();
    when(
      () => documentRepository.writeVersion(
        documentId: any(named: 'documentId'),
        markdown: any(named: 'markdown'),
        author: any(named: 'author'),
        baseVersionId: any(named: 'baseVersionId'),
      ),
    ).thenAnswer(
      (_) async => (status: TaskDocumentWriteStatus.written, version: null),
    );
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
    List<JournalImage> images = const [],
  }) async {
    await tester.binding.setSurfaceSize(const Size(600, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showNewDocumentSheet(
                context,
                taskId: 'task-1',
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
          taskDocumentImagesProvider.overrideWith(
            (ref, taskId) async => images,
          ),
          taskDocumentGeneratorProvider.overrideWithValue(generator),
          proposedDocumentDraftsProvider.overrideWithValue(
            ProposedDocumentDrafts(settingsDb: settingsDb),
          ),
          journalDbProvider.overrideWithValue(journalDb),
          taskDocumentRepositoryProvider.overrideWithValue(documentRepository),
          domainLoggerProvider.overrideWithValue(logger ?? MockDomainLogger()),
        ],
      ),
    );
    // Keep the focus intent alive past the sheet, as the page would.
    ProviderScope.containerOf(
      tester.element(find.text('open')),
    ).listen(taskFocusControllerProvider('task-1'), (_, _) {});
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  TaskFocusIntent? focusIntent(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.text('open', skipOffstage: false)),
      ).read(taskFocusControllerProvider('task-1'));

  DesignSystemButton generate(WidgetTester tester) =>
      tester.widget<DesignSystemButton>(
        find.byKey(NewDocumentSheetKeys.generate),
      );

  Future<void> chooseSkill(WidgetTester tester, String? id) async {
    await tester.tap(find.byKey(DocumentWritingControlsKeys.skillField));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        id == null
            ? DocumentWritingControlsKeys.writeYourself
            : DocumentWritingControlsKeys.skill(id),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(NewDocumentSheetKeys.titleField),
      'Roll-call fix prompt',
    );
    await chooseSkill(tester, skillPromptGenId);
    await tester.enterText(
      find.byKey(NewDocumentSheetKeys.requestField),
      'Fix the double count at the roll-call.',
    );
    await tester.pump();
  }

  testWidgets(
    "the skill picker is the sheet's next page, not a second sheet, and "
    'what was typed is still there when it slides back',
    (tester) async {
      await open(tester);
      final sheets = find.byWidgetPredicate((w) => w is WoltModalSheet);
      await tester.enterText(
        find.byKey(NewDocumentSheetKeys.titleField),
        'Roll-call fix prompt',
      );
      await tester.enterText(
        find.byKey(NewDocumentSheetKeys.requestField),
        'Fix the double count at the roll-call.',
      );

      await tester.tap(find.byKey(DocumentWritingControlsKeys.skillField));
      await tester.pumpAndSettle();
      expect(sheets, findsOneWidget);
      expect(find.byKey(NewDocumentSheetKeys.titleField), findsNothing);

      // Back keeps the choice and the text.
      await tester.tap(findMaterialTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Roll-call fix prompt'), findsOneWidget);
      expect(find.text('Fix the double count at the roll-call.'), findsOne);
      expect(find.text('General writing'), findsOneWidget);

      await chooseSkill(tester, skillPromptGenId);
      expect(sheets, findsOneWidget);
      expect(find.text('Coding prompt'), findsOneWidget);
      expect(find.text('Roll-call fix prompt'), findsOneWidget);
      expect(find.text('Fix the double count at the roll-call.'), findsOne);
    },
  );

  testWidgets(
    'a model chosen on the picker page is the one Generate writes with',
    (tester) async {
      final lens = AiConfig.model(
        id: 'm-lens',
        name: 'Lens Pro',
        providerModelId: 'm-lens',
        inferenceProviderId: 'p1',
        createdAt: DateTime(2026, 12, 13),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
      );
      when(() => repository.getConfigById('m-lens')).thenAnswer(
        (_) async => lens,
      );
      when(
        () => repository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([writer, lens]));
      when(
        () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) => Stream.value([cloud]));
      await open(tester);
      await fill(tester);

      final modelField = find.text('Writer Pro · default');
      await tester.ensureVisible(modelField);
      await tester.pumpAndSettle();
      await tester.tap(modelField);
      await tester.pumpAndSettle();
      // The form is gone while the picker page shows.
      expect(find.byKey(NewDocumentSheetKeys.titleField), findsNothing);
      await tester.tap(find.text('Lens Pro'));
      await tester.pumpAndSettle();

      expect(find.text('Lens Pro'), findsOneWidget);
      await tester.ensureVisible(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();
      verify(
        () => generator.generate(
          taskId: 'task-1',
          skillId: skillPromptGenId,
          modelId: 'm-lens',
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'a model chosen on the picker page that takes images offers the '
    "task's images, and the ones picked go to Generate",
    (tester) async {
      final documentsDir = Directory.systemTemp.createTempSync('sheet_images_');
      await setUpTestGetIt(
        additionalSetup: () => getIt.registerSingleton<Directory>(documentsDir),
      );
      addTearDown(() async {
        await tearDownTestGetIt();
        documentsDir.deleteSync(recursive: true);
      });
      final vision = AiConfig.model(
        id: 'm-vision',
        name: 'Vision Pro',
        providerModelId: 'm-vision',
        inferenceProviderId: 'p1',
        createdAt: DateTime(2026, 12, 13),
        inputModalities: const [Modality.text, Modality.image],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
      );
      when(
        () => repository.getConfigById('m-vision'),
      ).thenAnswer((_) async => vision);
      when(
        () => repository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([writer, vision]));
      when(
        () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) => Stream.value([cloud]));
      // No files behind them: the tiles show their placeholder.
      final image = JournalImage(
        meta: Metadata(
          id: 'image-0',
          createdAt: DateTime(2026, 12, 13),
          updatedAt: DateTime(2026, 12, 13),
          dateFrom: DateTime(2026, 12, 13),
          dateTo: DateTime(2026, 12, 13),
        ),
        data: ImageData(
          imageId: 'image-0',
          imageFile: 'image-0.png',
          imageDirectory: '/images/',
          capturedAt: DateTime(2026, 12, 13),
        ),
      );
      await open(tester, images: [image]);
      await fill(tester);
      expect(
        find.byKey(DocumentWritingControlsKeys.image('image-0')),
        findsNothing,
      );

      final modelField = find.text('Writer Pro · default');
      await tester.ensureVisible(modelField);
      await tester.pumpAndSettle();
      await tester.tap(modelField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vision Pro'));
      await tester.pumpAndSettle();

      final tile = find.byKey(DocumentWritingControlsKeys.image('image-0'));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();
      verify(
        () => generator.generate(
          taskId: 'task-1',
          skillId: skillPromptGenId,
          modelId: 'm-vision',
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
          imageIds: ['image-0'],
        ),
      ).called(1);
    },
  );

  group('written by hand, the last choice in the picker', () {
    DesignSystemButton save(WidgetTester tester) => tester
        .widget<DesignSystemButton>(find.byKey(NewDocumentSheetKeys.save));

    Future<void> tapSave(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(NewDocumentSheetKeys.save));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NewDocumentSheetKeys.save));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'offers no writing call; Save waits for a title, then creates the '
      'document with its text as the first version, scrolls the task to it '
      'and closes',
      (tester) async {
        final created = taskDocumentEntry(clock: {'a': 1}, id: 'doc-new');
        when(
          () => documentRepository.create(
            taskId: 'task-1',
            title: 'Meeting summary',
          ),
        ).thenAnswer((_) async => created);
        await open(tester);
        await chooseSkill(tester, null);
        await chooseSkill(tester, null);

        expect(find.byKey(NewDocumentSheetKeys.generate), findsNothing);
        expect(find.byType(DocumentWritingControls), findsNothing);
        expect(save(tester).onPressed, isNull);

        await tester.enterText(
          find.byKey(NewDocumentSheetKeys.titleField),
          '  Meeting summary  ',
        );
        await tester.enterText(
          find.byKey(NewDocumentSheetKeys.textField),
          '# Summary',
        );
        await tester.pump();
        expect(save(tester).onPressed, isNotNull);

        await tapSave(tester);

        verify(
          () => documentRepository.writeVersion(
            documentId: 'doc-new',
            markdown: '# Summary',
            author: TaskDocumentAuthor.user,
            baseVersionId: null,
          ),
        ).called(1);
        expect(focusIntent(tester)?.target, TaskFocusTarget.documents);
        expect(find.byType(NewDocumentSheet), findsNothing);
        verifyNever(
          () => generator.generate(
            taskId: any(named: 'taskId'),
            skillId: any(named: 'skillId'),
            modelId: any(named: 'modelId'),
            profileId: any(named: 'profileId'),
            request: any(named: 'request'),
            versionId: any(named: 'versionId'),
            sources: any(named: 'sources'),
          ),
        );
      },
    );

    testWidgets('with no text, is created without a version', (tester) async {
      when(
        () => documentRepository.create(taskId: 'task-1', title: 'Notes'),
      ).thenAnswer(
        (_) async => taskDocumentEntry(clock: {'a': 1}, id: 'doc-new'),
      );
      await open(tester);
      await chooseSkill(tester, null);
      await tester.enterText(
        find.byKey(NewDocumentSheetKeys.titleField),
        'Notes',
      );
      await tester.pump();

      await tapSave(tester);

      verifyNever(
        () => documentRepository.writeVersion(
          documentId: any(named: 'documentId'),
          markdown: any(named: 'markdown'),
          author: any(named: 'author'),
          baseVersionId: any(named: 'baseVersionId'),
        ),
      );
      expect(find.byType(NewDocumentSheet), findsNothing);
    });

    testWidgets(
      'whose text failed to save is not created a second time on retry, and '
      'its title is fixed once it is',
      (tester) async {
        when(
          () => documentRepository.create(taskId: 'task-1', title: 'Notes'),
        ).thenAnswer(
          (_) async => taskDocumentEntry(clock: {'a': 1}, id: 'doc-new'),
        );
        when(
          () => documentRepository.writeVersion(
            documentId: any(named: 'documentId'),
            markdown: any(named: 'markdown'),
            author: any(named: 'author'),
            baseVersionId: any(named: 'baseVersionId'),
          ),
        ).thenAnswer(
          (_) async => (status: TaskDocumentWriteStatus.failed, version: null),
        );
        await open(tester);
        await chooseSkill(tester, null);
        await chooseSkill(tester, null);
        await tester.enterText(
          find.byKey(NewDocumentSheetKeys.titleField),
          'Notes',
        );
        await tester.enterText(
          find.byKey(NewDocumentSheetKeys.textField),
          'Hi',
        );
        await tester.pump();

        await tapSave(tester);
        expect(find.text("That didn't save — please try again."), findsOne);
        expect(find.byType(NewDocumentSheet), findsOneWidget);
        expect(
          tester
              .widget<TextField>(
                find.descendant(
                  of: find.byKey(NewDocumentSheetKeys.titleField),
                  matching: find.byType(TextField),
                ),
              )
              .enabled,
          isFalse,
        );

        when(
          () => documentRepository.writeVersion(
            documentId: any(named: 'documentId'),
            markdown: any(named: 'markdown'),
            author: any(named: 'author'),
            baseVersionId: any(named: 'baseVersionId'),
          ),
        ).thenAnswer(
          (_) async => (status: TaskDocumentWriteStatus.written, version: null),
        );
        await tapSave(tester);

        verify(
          () => documentRepository.create(taskId: 'task-1', title: 'Notes'),
        ).called(1);
        expect(find.byType(NewDocumentSheet), findsNothing);
      },
    );

    testWidgets(
      'whose text a version beat to the new document says so, keeps the '
      'text, and the next Save writes it over that version',
      (tester) async {
        final created = taskDocumentEntry(clock: {'a': 1}, id: 'doc-new');
        when(
          () => documentRepository.create(taskId: 'task-1', title: 'Notes'),
        ).thenAnswer((_) async => created);
        when(() => documentRepository.document('doc-new')).thenAnswer(
          (_) async => taskDocumentEntry(
            clock: {'a': 2},
            id: 'doc-new',
            current: taskDocumentRef(1, id: 'v-peer'),
          ),
        );
        when(
          () => documentRepository.writeVersion(
            documentId: any(named: 'documentId'),
            markdown: any(named: 'markdown'),
            author: any(named: 'author'),
            baseVersionId: null,
          ),
        ).thenAnswer(
          (_) async => (status: TaskDocumentWriteStatus.stale, version: null),
        );
        await open(tester);
        await chooseSkill(tester, null);
        await chooseSkill(tester, null);
        await tester.enterText(
          find.byKey(NewDocumentSheetKeys.titleField),
          'Notes',
        );
        await tester.enterText(
          find.byKey(NewDocumentSheetKeys.textField),
          'Hi',
        );
        await tester.pump();

        await tapSave(tester);
        expect(
          find.text(
            'This document changed while you were editing. Save again to '
            'keep your text; the other version stays in History.',
          ),
          findsOne,
        );
        expect(find.text('Hi'), findsOneWidget);

        await tapSave(tester);

        verify(
          () => documentRepository.writeVersion(
            documentId: 'doc-new',
            markdown: 'Hi',
            author: TaskDocumentAuthor.user,
            baseVersionId: 'v-peer',
          ),
        ).called(1);
        verify(
          () => documentRepository.create(taskId: 'task-1', title: 'Notes'),
        ).called(1);
        expect(find.byType(NewDocumentSheet), findsNothing);
      },
    );

    testWidgets('that could not be created says so and stays open', (
      tester,
    ) async {
      when(
        () => documentRepository.create(taskId: 'task-1', title: 'Notes'),
      ).thenAnswer((_) async => null);
      await open(tester);
      await chooseSkill(tester, null);
      await tester.enterText(
        find.byKey(NewDocumentSheetKeys.titleField),
        'Notes',
      );
      await tester.pump();

      await tapSave(tester);

      expect(find.text("That didn't save — please try again."), findsOne);
      expect(find.byType(NewDocumentSheet), findsOneWidget);
    });

    testWidgets(
      'choosing a skill swaps the text for the writing request, and choosing '
      '"Write it yourself" again swaps it back',
      (tester) async {
        await open(tester);
        await chooseSkill(tester, null);
        await chooseSkill(tester, null);

        await chooseSkill(tester, skillPromptGenId);
        expect(find.byKey(NewDocumentSheetKeys.textField), findsNothing);
        expect(find.byKey(NewDocumentSheetKeys.requestField), findsOneWidget);
        expect(find.byKey(NewDocumentSheetKeys.generate), findsOneWidget);

        await chooseSkill(tester, null);
        expect(find.byKey(NewDocumentSheetKeys.textField), findsOneWidget);
        expect(find.byKey(NewDocumentSheetKeys.requestField), findsNothing);
        expect(find.byKey(NewDocumentSheetKeys.save), findsOneWidget);
      },
    );
  });

  testWidgets(
    'Generate waits for a title, a request and a skill, then writes the '
    "document at once with the task profile's model and closes",
    (tester) async {
      await open(tester);

      // Not choosing a skill is still the agent writing: general writing.
      expect(find.text('General writing'), findsOneWidget);
      expect(find.byKey(NewDocumentSheetKeys.textField), findsNothing);
      expect(generate(tester).onPressed, isNull);
      await fill(tester);
      expect(find.text('Writer Pro · default'), findsOneWidget);
      expect(find.text('Sent to Penguin Cloud to write'), findsOneWidget);
      expect(generate(tester).onPressed, isNotNull);

      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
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
      expect(find.byType(NewDocumentSheet), findsNothing);
      expect(find.text('Document written'), findsOneWidget);
    },
  );

  testWidgets(
    'without a skill chosen, the agent writes it with General Writing',
    (tester) async {
      await open(tester);
      await tester.enterText(
        find.byKey(NewDocumentSheetKeys.titleField),
        'Roll-call notes',
      );
      await tester.enterText(
        find.byKey(NewDocumentSheetKeys.requestField),
        'Who answered the roll-call.',
      );
      await tester.pump();
      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      verify(
        () => generator.generate(
          taskId: 'task-1',
          skillId: documentSkillGeneralId,
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: 'Who answered the roll-call.',
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      ).called(1);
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
    await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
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
      DocumentSource.project,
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

      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      expect(find.byType(NewDocumentSheet), findsOneWidget);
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
              find.byKey(NewDocumentSheetKeys.requestField),
            )
            .enabled,
        isFalse,
      );

      documents.applyOutcome = const TaskDocumentApplied(
        documentId: 'doc-roll-call',
        versionId: 'v-1',
      );
      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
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
      expect(find.byType(NewDocumentSheet), findsNothing);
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
      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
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

      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();

      expect(find.byType(NewDocumentSheet), findsOneWidget);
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
          subDomain: 'NewDocumentSheet',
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
      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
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

  group('thinking level', () {
    final mistral = AiTestDataFactory.createTestProvider(
      id: 'p-mistral',
      name: 'Penguin Mistral',
      type: InferenceProviderType.mistral,
    );
    AiConfigModel mistralModel(
      String id,
      String name,
      String providerModelId,
    ) => AiConfig.model(
      id: id,
      name: name,
      providerModelId: providerModelId,
      inferenceProviderId: 'p-mistral',
      createdAt: DateTime(2026, 12, 13),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: true,
    ) as AiConfigModel;
    final flash = mistralModel('m-flash', 'Flash Five', 'mistral-5-flash');
    final large = mistralModel(
      'm-large',
      'Large Four',
      'mistral-large-4-0',
    ).copyWith(geminiThinkingMode: GeminiThinkingMode.medium);
    final thinkingProfile = AiConfig.inferenceProfile(
      id: 'profile-thinking',
      name: 'Thinking profile',
      createdAt: DateTime(2026, 12, 13),
      thinkingModelId: 'm-fast',
      thinkingHighEndModelId: 'm-flash',
      thinkingLevels: const {
        ProfileThinkingSlot.thinkingHighEnd: GeminiThinkingMode.high,
      },
    );

    setUp(() {
      final byId = <String, AiConfig>{
        'profile-thinking': thinkingProfile,
        'm-flash': flash,
        'm-large': large,
        'p-mistral': mistral,
      };
      when(() => repository.getConfigById(any())).thenAnswer(
        (invocation) async => byId[invocation.positionalArguments.first],
      );
      when(
        () => repository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([flash, large]));
      when(
        () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) => Stream.value([mistral]));
    });

    Future<GeminiThinkingMode?> generatedWith(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
      await tester.pumpAndSettle();
      return verify(
            () => generator.generate(
              taskId: any(named: 'taskId'),
              skillId: any(named: 'skillId'),
              modelId: any(named: 'modelId'),
              profileId: any(named: 'profileId'),
              request: any(named: 'request'),
              versionId: any(named: 'versionId'),
              sources: any(named: 'sources'),
              imageIds: any(named: 'imageIds'),
              thinkingMode: captureAny(named: 'thinkingMode'),
            ),
          ).captured.single
          as GeminiThinkingMode?;
    }

    Future<void> pickLow(WidgetTester tester) async {
      await tester.tap(find.text('High · default'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Low').last);
      await tester.pumpAndSettle();
    }

    testWidgets(
      "the profile's level shows and is written with, until another is "
      'picked',
      (tester) async {
        await open(tester, profileId: 'profile-thinking');
        await fill(tester);
        expect(find.text('Thinking level'), findsOneWidget);
        expect(find.text('High · default'), findsOneWidget);

        await pickLow(tester);

        expect(find.text('Low'), findsOneWidget);
        expect(await generatedWith(tester), GeminiThinkingMode.low);
      },
    );

    testWidgets(
      "with none picked, the profile's level is what is written with",
      (tester) async {
        await open(tester, profileId: 'profile-thinking');
        await fill(tester);

        expect(await generatedWith(tester), GeminiThinkingMode.high);
      },
    );

    testWidgets('another skill drops the level picked', (tester) async {
      await open(tester, profileId: 'profile-thinking');
      await fill(tester);
      await pickLow(tester);

      await chooseSkill(tester, documentSkillMeetingSummaryId);
      await tester.enterText(
        find.byKey(NewDocumentSheetKeys.requestField),
        'Sum up the roll-call.',
      );
      await tester.pump();

      expect(find.text('High · default'), findsOneWidget);
      expect(await generatedWith(tester), GeminiThinkingMode.high);
    });

    testWidgets('another model drops the level picked', (tester) async {
      await open(tester, profileId: 'profile-thinking');
      await fill(tester);
      await pickLow(tester);

      await tester.tap(find.text('Flash Five · default'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Large Four').last);
      await tester.pumpAndSettle();

      // Large Four's row saves medium and the profile's high is Flash's alone.
      expect(find.text('Medium · default'), findsOneWidget);
      expect(await generatedWith(tester), GeminiThinkingMode.medium);
    });

    testWidgets(
      'a generate that does not finish keeps the level it was written with',
      (tester) async {
        when(
          () => generator.generate(
            taskId: any(named: 'taskId'),
            skillId: any(named: 'skillId'),
            modelId: any(named: 'modelId'),
            profileId: any(named: 'profileId'),
            request: any(named: 'request'),
            versionId: any(named: 'versionId'),
            sources: any(named: 'sources'),
            imageIds: any(named: 'imageIds'),
            thinkingMode: any(named: 'thinkingMode'),
          ),
        ).thenThrow(StateError('writing failed'));
        await open(tester, profileId: 'profile-thinking');
        await fill(tester);
        expect(find.text('High · default'), findsOneWidget);

        await tester.ensureVisible(find.byKey(NewDocumentSheetKeys.generate));
        await tester.tap(find.byKey(NewDocumentSheetKeys.generate));
        await tester.pumpAndSettle();

        // Recorded with the draft: the level in force, no longer "default".
        expect(find.text('High'), findsOneWidget);
        expect(find.text('High · default'), findsNothing);
      },
    );
  });
}
