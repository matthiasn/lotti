/// Deterministic manual screenshots of a task document's page — reading the
/// agent's version, its versions, an older one, and the review of what the
/// agent changed — at phone and desktop sizes, light and dark.
///
/// A social clip names its story in `LOTTI_CLIP_STORY` (see
/// `tools/social_clips`): one more capture then shows the page with the
/// clip's own document on it.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; generated PNGs are
/// staging inputs for PR descriptions and are never committed here.
library;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_enums.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/features/documents/ui/widgets/document_edit_view.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/clip_story.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../ai_consumption/test_utils.dart';
import '../../daily_os_next/screenshot_harness.dart';

const ({String taskId, String documentId}) _key = (
  taskId: 'task-1',
  documentId: 'doc-roll-call',
);

/// The text scale of the large-text captures.
const _largeTextScale = 1.5;

/// The document's title, in a clip's own words when a clip tells its story.
final String _title = clipStoryText('Habitat roll-call summary');

/// The user's own first version.
final TaskDocumentVersionEntry _first = taskDocumentVersionEntry(
  id: 'version-1',
  documentId: _key.documentId,
  markdown:
      '# Habitat roll-call\n\n'
      'All 36 penguins answered the morning roll-call in the orbital '
      'habitat.\n\n'
      '## Next steps\n\n'
      '- Recalibrate the ice-floe heaters before the night cycle\n'
      '- Share the fish-delivery schedule with Mission Control\n\n'
      'Send the summary to the ground crew by radio.',
);

/// The agent's version, written over the first an hour and a half later.
final TaskDocumentVersionEntry _second = taskDocumentVersionEntry(
  number: 2,
  id: 'version-2',
  documentId: _key.documentId,
  author: TaskDocumentAuthor.agent,
  baseVersionId: 'version-1',
  changeSummary: _changeSummary,
  writtenSecond: 90 * 60,
  markdown: _secondMarkdown,
);

/// What the agent says it changed, in a clip's own words when a clip tells
/// its story.
final String _changeSummary = clipStoryText(
  'Corrected the head count and added the swim check.',
);

/// The agent's text, in a clip's own words when a clip tells its story.
final String _secondMarkdown = clipStoryText(
  '# Habitat roll-call\n\n'
  'All 37 penguins answered the morning roll-call in the orbital '
  'habitat, Pip included.\n\n'
  '## Next steps\n\n'
  '- Recalibrate the ice-floe heaters before the night cycle\n'
  '- Share the fish-delivery schedule with Mission Control\n\n'
  'Book the Thursday swim check for the whole colony.',
);

/// A document the agent wrote from nothing, with the writing skill.
const ({String taskId, String documentId}) _specKey = (
  taskId: 'task-1',
  documentId: 'doc-heater-spec',
);

final TaskDocumentVersionEntry _spec = () {
  final version = taskDocumentVersionEntry(
    id: 'version-spec',
    documentId: _specKey.documentId,
    author: TaskDocumentAuthor.agent,
    markdown:
        'Keep the habitat between -2 and 1 °C through the night cycle.\n\n'
        '## Requirements\n\n'
        '- Each ice-floe heater reads its own sensor once a minute\n'
        '- A heater that stops answering is reported to Mission Control\n\n'
        '## Done when\n\n'
        '- One night passes without a manual correction',
  );
  return version.copyWith(
    data: version.data.copyWith(
      skillId: skillPromptGenId,
      oneLiner: 'How the ice-floe heaters hold the temperature overnight.',
      summary: 'Requirements and checks for the heater control.',
    ),
  );
}();

/// The provider's name for the model that wrote the agent's versions.
const _modelId = 'mistral-large-4';

/// The usage record of the call that wrote each of the agent's versions.
MockConsumptionRepository _consumption() {
  final repository = MockConsumptionRepository();
  when(() => repository.getAttributionForArtifact(any())).thenAnswer(
    (_) async => makeAiWorkAttribution(attributionId: 'written'),
  );
  when(() => repository.interactionsForAttribution('written')).thenAnswer(
    (_) async => [
      AiConsumptionEvent(
        id: 'call',
        createdAt: taskDocFixtureEpoch,
        providerType: InferenceProviderType.mistral,
        responseType: AiConsumptionResponseType.textGeneration,
        vectorClock: null,
        providerModelId: _modelId,
      ),
    ],
  );
  return repository;
}

/// The paragraph under the agent's heading, which the page shows: the demo's
/// or the clip's, whichever story is told.
final String _agentParagraph = _secondMarkdown.split('\n\n')[1];

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'task document page manual screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture manual screenshots.',
    );
    return;
  }

  setUpAll(() async {
    registerAllFallbackValues();
    await loadScreenshotFonts();
  });

  for (final device in [proDevice, desktopDevice]) {
    for (final (brightness, largeText) in [
      (Brightness.light, false),
      (Brightness.dark, false),
      // One phone set at a large accessibility text size: whether the bars and
      // the sheet still fit is only seen there.
      if (device.isPhone) (Brightness.dark, true),
    ]) {
      final viewport = device.isPhone ? 'mobile' : 'desktop';
      final theme = largeText
          ? '${brightness.name}_large_text'
          : brightness.name;

      Future<void> capture(WidgetTester tester, String surface) =>
          captureScreenshot(
            tester,
            'task_document_${surface}_${viewport}_$theme',
            subdir: 'manual',
          );

      _testAtCaptureTime('$viewport task document page — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
        );
        // What the capture is of: the title, the agent's text and the
        // actions — and no Ask of the page's own.
        expect(find.text(_title), findsOneWidget);
        expect(
          find.textContaining(_agentParagraph, findRichText: true),
          findsOneWidget,
        );
        for (final action in [
          TaskDocumentPageKeys.edit,
          TaskDocumentPageKeys.menu,
          TaskDocumentPageKeys.byline,
        ]) {
          expect(find.byKey(action), findsOneWidget);
        }
        expect(find.text('Ask about this task'), findsNothing);
        await capture(tester, 'page');
      });

      _testAtCaptureTime('$viewport task document first version — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
          key: _specKey,
          title: 'Ice-floe heater control',
          versions: [_spec],
        );
        expect(find.textContaining('reads its own sensor'), findsOneWidget);
        await capture(tester, 'first_page');
      });

      _testAtCaptureTime('$viewport task documents section — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
          section: true,
        );
        expect(find.text('Ice-floe heater control'), findsOneWidget);
        await capture(tester, 'section');
      });

      // A clip shows the document its narrator asked for, as the agent
      // left it.
      if (clipStoryActive && device.isPhone && !largeText) {
        _testAtCaptureTime('$viewport clip task document page — $theme', (
          tester,
        ) async {
          await _pumpPage(
            tester,
            device: device,
            brightness: brightness,
            largeText: largeText,
          );
          expect(find.text(_title), findsOneWidget);
          await capture(tester, 'clip_page');
        });
      }

      _testAtCaptureTime('$viewport task document history — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
        );
        await tester.tap(find.byKey(TaskDocumentPageKeys.byline));
        await settleFrames(tester, 30);

        expect(
          find.byKey(TaskDocumentHistoryKeys.row('version-1')),
          findsOneWidget,
        );
        expect(find.byKey(TaskDocumentHistoryKeys.current), findsOneWidget);
        expect(find.text(_changeSummary), findsOneWidget);
        expect(find.text('First version'), findsOneWidget);
        await capture(tester, 'history');
      });

      _testAtCaptureTime('$viewport task document older version — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
        );
        await tester.tap(find.byKey(TaskDocumentPageKeys.byline));
        await settleFrames(tester, 30);
        await tester.tap(find.byKey(TaskDocumentHistoryKeys.row('version-1')));
        await settleFrames(tester, 30);

        // In the History sheet itself, under the line that leads back.
        expect(find.byKey(TaskDocumentHistoryKeys.back), findsOneWidget);
        expect(find.byKey(TaskDocumentHistoryKeys.restore), findsOneWidget);
        expect(find.textContaining('All 36 penguins'), findsOneWidget);
        await capture(tester, 'version');
      });

      _testAtCaptureTime('$viewport task document editing — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
        );
        await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
        await settleFrames(tester, 30);
        expect(find.byType(DocumentEditView), findsOneWidget);
        expect(find.textContaining(_agentParagraph), findsOneWidget);
        await capture(tester, 'editing');
      });

      _testAtCaptureTime('$viewport task document review — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
        );
        ProviderScope.containerOf(
          tester.element(find.byType(TaskDocumentPage)),
        ).read(documentReviewOpenProvider(_key.taskId).notifier).open((
          taskId: _key.taskId,
          documentId: _key.documentId,
          versionId: 'version-2',
        ));
        await settleFrames(tester, 30);

        expect(find.text(_changeSummary), findsOneWidget);
        // The demo's v2 rewrites v1's paragraph, so the two read as one row.
        // A story replaces v2 alone: every block of v1 is removed and the
        // story's added below them, off the screen.
        if (!clipStoryActive) {
          expect(
            find.textContaining(_agentParagraph, findRichText: true),
            findsOneWidget,
          );
        }
        expect(find.text('Restore v1'), findsOneWidget);
        expect(find.byKey(TaskDocumentPageKeys.closeReview), findsOneWidget);
        await capture(tester, 'review');
      });
    }
  }
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
  required bool largeText,
  ({String taskId, String documentId}) key = _key,
  String? title,
  List<TaskDocumentVersionEntry>? versions,
  bool section = false,
}) async {
  final shown = versions ?? [_second, _first];
  applyScreenshotDevice(tester, device);
  if (largeText) {
    tester.platformDispatcher.textScaleFactorTestValue = _largeTextScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: key.documentId,
    title: title ?? _title,
    current: shown.first.ref,
  );
  final spec = taskDocumentEntry(
    clock: {'a': 1},
    id: _specKey.documentId,
    title: 'Ice-floe heater control',
    current: _spec.ref,
  );
  final navService = MockNavService();
  final openDocument = ValueNotifier<({String taskId, String documentId})?>(
    null,
  );
  addTearDown(openDocument.dispose);
  when(() => navService.desktopTaskDocument).thenReturn(openDocument);
  final aiConfig = MockAiConfigRepository();
  when(() => aiConfig.watchConfigsByType(any())).thenAnswer(
    (_) => Stream.value([
      AiConfig.model(
        id: 'model-large',
        name: 'Mistral Large 4',
        providerModelId: _modelId,
        inferenceProviderId: 'provider',
        createdAt: taskDocFixtureEpoch,
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
      ),
    ]),
  );
  final repository = MockTaskDocumentRepository();
  when(() => repository.version('version-1')).thenAnswer((_) async => _first);
  when(() => repository.version('version-2')).thenAnswer((_) async => _second);
  when(() => repository.document(any())).thenAnswer((_) async => document);
  when(() => repository.currentVersion(any()))
      .thenAnswer((_) async => shown.first);
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      // The shared test host, sized by the device the harness applied.
      child: makeTestableWidgetNoScroll(
        section
            ? Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: TaskDocumentsSection(taskId: _key.taskId),
                    ),
                  ),
                ),
              )
            : TaskDocumentPage(
                taskId: key.taskId,
                documentId: key.documentId,
              ),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        locale: manualScreenshotLocale,
        overrides: [
          taskDocumentRepositoryProvider.overrideWithValue(repository),
          navServiceProvider.overrideWithValue(navService),
          consumptionRepositoryProvider.overrideWithValue(_consumption()),
          aiConfigRepositoryProvider.overrideWithValue(aiConfig),
          taskDocumentsProvider(
            _key.taskId,
          ).overrideWith((ref) => [document, spec]),
          taskDocumentProvider(key).overrideWith((ref) => document),
          taskDocumentGoneProvider(key).overrideWith((ref) => false),
          taskDocumentCurrentVersionProvider(
            key,
          ).overrideWith((ref) async => shown.first),
          if (section) ...[
            taskDocumentProvider(_specKey).overrideWith((ref) => spec),
            taskDocumentCurrentVersionProvider(
              _specKey,
            ).overrideWith((ref) async => _spec),
            taskDocumentVersionsProvider(
              _specKey,
            ).overrideWith((ref) async => [_spec]),
          ],
          taskDocumentVersionsProvider(
            key,
          ).overrideWith((ref) async => shown),
          // The task's chat on, as for anyone who uses it.
          queryChatEnabledProvider.overrideWithValue(true),
        ],
      ),
    ),
  );
  await settleFrames(tester, 8);
}

/// A capture scenario two hours after the first version was written, for as
/// long as it runs: the fixed clock covers every tap, rebuild and capture,
/// so each surface reads the same ages whenever the harness is run.
void _testAtCaptureTime(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(
  description,
  (tester) => withClock(
    Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
    () => body(tester),
  ),
);
