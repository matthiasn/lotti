/// Deterministic design-review captures of where a document is written with
/// a skill: a proposal's review card inside the task's AI summary card, the
/// task's Documents header, and the sheet its add action opens — by hand, its
/// skill picker, and with a skill chosen — at desktop and phone widths, dark
/// and light.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; the PNGs are staging
/// inputs for a pull request and are never committed:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-document-writing/after \
///   fvm flutter test \
///   test/features/agents/ui/ai_summary_card/document_writing_screenshots_test.dart
/// ```
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/ui/image_generation/reference_image_selection_widget.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_helper.dart';
import '../../../ai/test_utils.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../query/query_test_utils.dart';
import '../../test_data/change_set_factories.dart';
import '../../test_data/entity_factories.dart';
import '../evolution/widgets/evolution_recorder_test_utils.dart';
import 'test_bench.dart';

const _subdir = 'document_writing';
const String _taskId = AgentTestBench.taskId;

/// The task card's real rendered width on desktop (see `screenshots_test`).
const _desktopCardWidth = 730.0;

final AiConfigInferenceProvider _mistral = AiTestDataFactory.createTestProvider(
  id: 'p-mistral',
  name: 'Mistral',
  type: InferenceProviderType.mistral,
);

final AiConfig _large = AiConfig.model(
  id: 'm-large',
  name: 'Mistral Large 4',
  providerModelId: 'mistral-large-latest',
  inferenceProviderId: 'p-mistral',
  createdAt: DateTime(2026, 12, 13),
  inputModalities: const [Modality.text, Modality.image],
  outputModalities: const [Modality.text],
  isReasoningModel: true,
);

/// A second model, so the model field opens a list to choose from.
final AiConfig _medium = AiConfig.model(
  id: 'm-medium',
  name: 'Mistral Medium 3',
  providerModelId: 'mistral-medium-latest',
  inferenceProviderId: 'p-mistral',
  createdAt: DateTime(2026, 12, 13),
  inputModalities: const [Modality.text],
  outputModalities: const [Modality.text],
  isReasoningModel: true,
);

final _profile = AiConfig.inferenceProfile(
  id: 'profile-1',
  name: 'Penguin profile',
  createdAt: DateTime(2026, 12, 13),
  thinkingModelId: 'm-large',
  thinkingHighEndModelId: 'm-large',
);

List<DocumentSkill> _skills() => [
  for (final id in [
    documentSkillGeneralId,
    skillPromptGenId,
    documentSkillMeetingSummaryId,
  ])
    if (findDocumentSkillDefault(id) case final skill?)
      DocumentSkill(skill: skill, defaultSkill: skill),
];

MockAiConfigRepository _repository() {
  final repository = MockAiConfigRepository();
  when(() => repository.getConfigById(any())).thenAnswer(
    (invocation) async => switch (invocation.positionalArguments.first) {
      'profile-1' => _profile,
      'm-large' => _large,
      'm-medium' => _medium,
      'p-mistral' => _mistral,
      _ => null,
    },
  );
  when(
    () => repository.watchConfigsByType(AiConfigType.model),
  ).thenAnswer((_) => Stream.value([_large, _medium]));
  when(
    () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
  ).thenAnswer((_) => Stream.value([_mistral]));
  return repository;
}

/// The task's images: four of the app's own tutorial illustrations, copied
/// into the documents directory the captures run against.
const _imageFiles = ['s_0_1.png', 's_1_1.png', 's_1_6.png', 's_1_3.png'];

List<JournalImage> _images() => [
  for (final (index, file) in _imageFiles.indexed)
    JournalImage(
      meta: Metadata(
        id: 'image-$index',
        createdAt: DateTime(2026, 12, 13),
        updatedAt: DateTime(2026, 12, 13),
        dateFrom: DateTime(2026, 12, 13),
        dateTo: DateTime(2026, 12, 13),
      ),
      data: ImageData(
        imageId: 'image-$index',
        imageFile: file,
        imageDirectory: '/images/',
        capturedAt: DateTime(2026, 12, 13),
      ),
    ),
];

/// What every capture reads: the skills, the models, the task's profile and
/// images, and a proposal with no draft saved.
List<Override> _overrides() => [
  taskDocumentImagesProvider(_taskId).overrideWith((ref) async => _images()),
  documentSkillsProvider.overrideWith((ref) => Stream.value(_skills())),
  aiConfigRepositoryProvider.overrideWithValue(_repository()),
  subjectProfileIdProvider.overrideWith((ref, id) async => 'profile-1'),
  taskDocumentSourceProvider.overrideWithValue(null),
  queryChatEnabledProvider.overrideWithValue(true),
  proposedDocumentOutcomeUnknownProvider.overrideWith(
    (ref, key) => Future.syncValue(false),
  ),
  proposedDocumentDraftSavedProvider.overrideWith(
    (ref, key) => Future.syncValue(false),
  ),
];

UnifiedSuggestionList _proposal() {
  const item = ChangeItem(
    toolName: TaskAgentToolNames.proposeDocument,
    args: {
      'newTitle': 'Spec: Habitat roll-call export',
      'request':
          'Write a spec for exporting the morning roll-call as a '
          'CSV the ground crew can open, with one row per penguin and the '
          'time each one answered. Keep the existing radio summary as it is.',
      'skillId': skillPromptGenId,
      'profileId': 'profile-1',
    },
    humanSummary: 'Write document "Spec: Habitat roll-call export"',
  );
  final changeSet = makeTestChangeSet(id: 'cs-doc', items: [item]);
  return UnifiedSuggestionList(
    open: [
      PendingSuggestion(
        changeSet: changeSet,
        itemIndex: 0,
        item: item,
        fingerprint: 'fp-doc',
      ),
    ],
    activity: const [],
    agentName: 'Task Laura',
  );
}

ThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? DesignSystemTheme.dark()
    : DesignSystemTheme.light();

String _themeName(Brightness brightness) =>
    brightness == Brightness.dark ? 'dark' : 'light';

Future<void> _captureCard(
  WidgetTester tester,
  ScreenshotDevice device,
  Brightness brightness,
) async {
  applyScreenshotDevice(tester, device);
  final isDesktop = !device.isPhone;
  final card = RepaintBoundary(
    key: screenshotBoundaryKey,
    child: AgentTestBench(
      report: makeTestReport(
        tldr:
            'Roll-call export is scoped: one CSV per morning, one row per '
            'penguin. The spec is ready to write.',
      ),
      suggestions: _proposal(),
      mediaQueryData: MediaQueryData(size: device.size),
      theme: _theme(brightness),
      surfaceConstraints: BoxConstraints.tight(device.size),
      padding: isDesktop
          ? const EdgeInsets.all(40)
          : const EdgeInsets.fromLTRB(12, 16, 12, 12),
      width: isDesktop ? _desktopCardWidth : device.size.width - 24,
      extraOverrides: _overrides(),
    ).build(),
  );
  // The thumbnails subscribe to their decode on first build, before the
  // cache is seeded: seed it, then build the card again to read from it.
  await tester.pumpWidget(card);
  await settleFrames(tester);
  await _seedThumbnails(tester);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(card);
  await settleFrames(tester);
  expect(find.text('Spec: Habitat roll-call export'), findsOneWidget);
  await _pickTwoImages(tester);
  await captureScreenshot(
    tester,
    '${device.name}_proposal_card_${_themeName(brightness)}',
    subdir: _subdir,
  );
}

/// The task's chat opened from the card on a phone: the agent asks what the
/// spec needs decided.
Future<void> _captureChat(
  WidgetTester tester,
  ScreenshotDevice device,
  Brightness brightness, {
  bool answered = false,
}) async {
  applyScreenshotDevice(tester, device);
  const scope = QueryScope(kind: QueryScopeKind.task, id: _taskId);
  final task = testTask.copyWith(
    meta: testTask.meta.copyWith(
      id: _taskId,
      categoryId: categoryMindfulness.id,
    ),
    data: testTask.data.copyWith(title: 'Export the habitat roll-call'),
  );
  final category = categoryMindfulness.copyWith(name: 'Penguin Parade');
  final access = QueryAccessSnapshot(
    showPrivate: false,
    categories: {category.id: category},
    entries: {_taskId: task},
  );
  final events = <QueryChatEventData>[
    const QueryChatEventData.created(
      scope: scope,
      title: 'Spec: Habitat roll-call export',
    ),
    const QueryChatEventData.question(
      text: 'Let’s talk about “Spec: Habitat roll-call export”.',
    ),
    const QueryChatEventData.answer(
      questionId: 'e1',
      text:
          'You recorded that Pip was missing from the count and nobody '
          'noticed until morning. How should the export show a penguin who '
          'did not answer?',
      coverage: QueryCoverage(),
      clarification: QueryClarification(
        options: ['A row with no time', 'A separate list at the top'],
        forDocument: true,
      ),
    ),
    if (answered) ...[
      const QueryChatEventData.question(text: 'A row with no time'),
      QueryChatEventData.answer(
        questionId: 'e3',
        text: '',
        coverage: const QueryCoverage(),
        proposedActions: [_proposal().open.single.item],
      ),
    ],
    QueryChatEventData.read(throughEventId: answered ? 'e4' : 'e2'),
  ];
  final card = RepaintBoundary(
    key: screenshotBoundaryKey,
    child: AgentTestBench(
      report: makeTestReport(
        tldr:
            'Roll-call export is scoped: one CSV per morning, one row per '
            'penguin. The spec is ready to write.',
      ),
      suggestions: _proposal(),
      mediaQueryData: MediaQueryData(size: device.size),
      theme: _theme(brightness),
      surfaceConstraints: BoxConstraints.tight(device.size),
      width: device.size.width - 24,
      wrap: (card) => QueryCompanion(
        scope: scope,
        entryViewBuilder: (_) => const SizedBox.shrink(),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            child: card,
          ),
        ),
      ),
      extraOverrides: [
        ..._overrides(),
        queryChatTargetProvider(scope).overrideWith(
          (ref) async => QueryChatTarget(
            scope: scope,
            label: task.data.title,
            agent: makeTestIdentity(
              id: 'agent',
              agentId: 'agent',
              displayName: 'Task Laura',
            ),
            categoryId: category.id,
            categoryLabel: category.name,
          ),
        ),
        queryChatStoreProvider.overrideWithValue(MockQueryChatStore()),
        labelsStreamProvider.overrideWith((ref) => Stream.value(const [])),
        settingsDbProvider.overrideWithValue(MockSettingsDb()),
        queryChatActionServiceProvider.overrideWithValue(
          MockQueryChatActionService(),
        ),
        queryActionChangeSetProvider((
          agentId: 'agent',
          questionId: 'e3',
        )).overrideWith((ref) => Stream.value(null)),
        querySourceAccessProvider.overrideWithValue(
          QueryTestBench().crawler.access,
        ),
        queryChatDataProvider((agentId: 'agent', scope: scope)).overrideWith(
          (ref) => Stream.value(
            QueryChatData(
              projection: QueryChatProjection([
                for (final (index, data) in events.indexed)
                  AgentQueryChatEventEntity(
                    id: 'e$index',
                    agentId: 'agent',
                    chatId: 'chat',
                    data: data,
                    createdAt: DateTime(2026, 12, 29, 9, index),
                    vectorClock: null,
                  ),
              ]),
              access: access,
            ),
          ),
        ),
        chatRecorderControllerProvider.overrideWith(
          TranscriptEmittingController.new,
        ),
      ],
    ).build(),
  );
  await tester.pumpWidget(card);
  await settleFrames(tester);
  ProviderScope.containerOf(
    tester.element(find.byType(QueryCompanion)),
  ).read(queryPaneOpenProvider(scope).notifier).open = true;
  await settleFrames(tester);
  expect(find.text('A row with no time'), findsOneWidget);
  await captureScreenshot(
    tester,
    '${device.name}_task_chat${answered ? '_answered' : ''}_'
    '${_themeName(brightness)}',
    subdir: _subdir,
  );
}

Future<void> _captureSheet(
  WidgetTester tester,
  ScreenshotDevice device,
  Brightness brightness,
) async {
  applyScreenshotDevice(tester, device);
  final documentRepository = MockTaskDocumentRepository();
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: 'doc-roll-call',
    title: 'Habitat roll-call summary',
  );
  when(
    () => documentRepository.currentVersion(any()),
  ).thenAnswer((_) async => null);
  final navService = MockNavService();
  final openDocument = ValueNotifier<({String taskId, String documentId})?>(
    null,
  );
  addTearDown(openDocument.dispose);
  when(() => navService.desktopTaskDocument).thenReturn(openDocument);
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: RiverpodWidgetTestBench(
        theme: _theme(brightness),
        mediaQueryData: MediaQueryData(size: device.size),
        surfaceConstraints: BoxConstraints.tight(device.size),
        overrides: [
          ..._overrides(),
          navServiceProvider.overrideWithValue(navService),
          taskDocumentRepositoryProvider.overrideWithValue(documentRepository),
          taskDocumentsProvider(_taskId).overrideWith((ref) => [document]),
        ],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: device.isPhone ? null : _desktopCardWidth,
              child: const TaskDocumentsSection(taskId: _taskId),
            ),
          ),
        ),
      ),
    ),
  );
  await settleFrames(tester);
  await captureScreenshot(
    tester,
    '${device.name}_documents_header_${_themeName(brightness)}',
    subdir: _subdir,
  );

  // The one way in: the plus opens the sheet, the agent writing with
  // general writing unless another skill is chosen.
  await tester.tap(find.byKey(TaskDocumentsSectionKeys.add));
  await settleFrames(tester);
  expect(find.text('General writing'), findsOneWidget);
  await captureScreenshot(
    tester,
    '${device.name}_new_document_sheet_default_${_themeName(brightness)}',
    subdir: _subdir,
  );

  await tester.tap(find.byKey(DocumentWritingControlsKeys.skillField));
  await settleFrames(tester);
  await captureScreenshot(
    tester,
    '${device.name}_new_document_skill_picker_${_themeName(brightness)}',
    subdir: _subdir,
  );
  // Writing it by hand is the picker's last choice.
  await tester.tap(find.byKey(DocumentWritingControlsKeys.writeYourself));
  await settleFrames(tester);
  await captureScreenshot(
    tester,
    '${device.name}_new_document_sheet_by_hand_${_themeName(brightness)}',
    subdir: _subdir,
  );

  await tester.tap(find.byKey(DocumentWritingControlsKeys.skillField));
  await settleFrames(tester);
  await tester.tap(
    find.byKey(DocumentWritingControlsKeys.skill(skillPromptGenId)),
  );
  await settleFrames(tester);
  await _pickTwoImages(tester);
  await captureScreenshot(
    tester,
    '${device.name}_new_document_sheet_${_themeName(brightness)}',
    subdir: _subdir,
  );

  // The model field's own list of models.
  final modelField = find.text('Mistral Large 4 · default');
  await tester.ensureVisible(modelField);
  await settleFrames(tester);
  await tester.tap(modelField);
  await settleFrames(tester);
  await captureScreenshot(
    tester,
    '${device.name}_new_document_model_picker_${_themeName(brightness)}',
    subdir: _subdir,
  );
}

/// Picks the first two of the task's images and lets every thumbnail decode.
Future<void> _pickTwoImages(WidgetTester tester) async {
  for (final image in _images().take(2)) {
    final tile = find.byKey(DocumentWritingControlsKeys.image(image.meta.id));
    await tester.ensureVisible(tile);
    await settleFrames(tester);
    await tester.tap(tile);
    await tester.pump();
  }
  await settleFrames(tester);
  await _seedThumbnails(tester);
  await settleFrames(tester);
}

/// Decodes every thumbnail on screen into the image cache.
Future<void> _seedThumbnails(WidgetTester tester) => seedCoverResizeImages(
  tester,
  find.descendant(
    of: find.byType(ReferenceImageTile),
    matching: find.byType(Image),
  ),
);

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'document writing screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  late Directory documents;
  setUpAll(() async {
    registerFallbackValue(
      taskDocumentEntry(clock: {'a': 1}, id: 'fallback', title: 'Fallback'),
    );
    await loadScreenshotFonts();
    documents = Directory.systemTemp.createTempSync('document-writing-');
    Directory('${documents.path}/images').createSync();
    for (final file in _imageFiles) {
      File(
        'assets/images/tutorial/$file',
      ).copySync('${documents.path}/images/$file');
    }
    if (getIt.isRegistered<Directory>()) await getIt.unregister<Directory>();
    getIt.registerSingleton<Directory>(documents);
  });
  tearDownAll(() {
    getIt.unregister<Directory>();
    documents.deleteSync(recursive: true);
  });

  for (final device in [desktopDevice, proDevice]) {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      final theme = _themeName(brightness);
      testWidgets('${device.name} proposal card $theme', (tester) async {
        await _captureCard(tester, device, brightness);
      });
      if (device.isPhone) {
        testWidgets('${device.name} task chat $theme', (tester) async {
          await _captureChat(tester, device, brightness);
        });
        testWidgets('${device.name} answered chat $theme', (tester) async {
          await _captureChat(tester, device, brightness, answered: true);
        });
      }
      testWidgets('${device.name} new document sheet $theme', (tester) async {
        await _captureSheet(tester, device, brightness);
      });
    }
  }
}
