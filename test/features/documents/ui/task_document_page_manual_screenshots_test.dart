/// Deterministic manual screenshots of a task document's page — reading the
/// agent's version, its History, an older version, and the review of what
/// the agent changed — at phone and desktop sizes, light and dark.
///
/// A social clip names its story in `LOTTI_CLIP_STORY` (see
/// `tools/social_clips`): one more capture then shows the page with the
/// clip's own document on it.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; generated PNGs are
/// staging inputs for PR descriptions and are never committed here.
library;

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/clip_story.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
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

  setUpAll(loadScreenshotFonts);

  for (final device in [proDevice, desktopDevice]) {
    for (final (brightness, largeText) in [
      (Brightness.light, false),
      (Brightness.dark, false),
      // One phone set at a large accessibility text size: whether the bars,
      // the notice and the sheet still fit is only seen there.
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
          TaskDocumentPageKeys.copy,
          TaskDocumentPageKeys.history,
          TaskDocumentPageKeys.delete,
          TaskDocumentPageKeys.review,
        ]) {
          expect(find.byKey(action), findsOneWidget);
        }
        expect(find.text('Ask about this task'), findsNothing);
        await capture(tester, 'page');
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
          expect(find.byKey(TaskDocumentPageKeys.review), findsOneWidget);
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
        await tester.tap(find.byKey(TaskDocumentPageKeys.history));
        await settleFrames(tester, 30);

        expect(
          find.byKey(TaskDocumentHistoryKeys.row('version-1')),
          findsOneWidget,
        );
        expect(find.byKey(TaskDocumentHistoryKeys.current), findsOneWidget);
        // Ages, not the date the harness happens to run on.
        expect(find.textContaining('30 min ago'), findsWidgets);
        expect(find.textContaining('2 h ago'), findsWidgets);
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
        await tester.tap(find.byKey(TaskDocumentPageKeys.history));
        await settleFrames(tester, 30);
        await tester.tap(find.byKey(TaskDocumentHistoryKeys.row('version-1')));
        await settleFrames(tester, 30);

        // In the History sheet itself, under the line that leads back.
        expect(find.byKey(TaskDocumentHistoryKeys.back), findsOneWidget);
        expect(find.byKey(TaskDocumentHistoryKeys.restore), findsOneWidget);
        expect(find.textContaining('All 36 penguins'), findsOneWidget);
        await capture(tester, 'version');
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
        await tester.tap(find.byKey(TaskDocumentPageKeys.review));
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
}) async {
  applyScreenshotDevice(tester, device);
  if (largeText) {
    tester.platformDispatcher.textScaleFactorTestValue = _largeTextScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: _key.documentId,
    title: _title,
    current: _second.ref,
  );
  final repository = MockTaskDocumentRepository();
  when(() => repository.version('version-1')).thenAnswer((_) async => _first);
  when(() => repository.version('version-2')).thenAnswer((_) async => _second);
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      // The shared test host, sized by the device the harness applied.
      child: makeTestableWidgetNoScroll(
        TaskDocumentPage(
          taskId: _key.taskId,
          documentId: _key.documentId,
        ),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        locale: manualScreenshotLocale,
        overrides: [
          taskDocumentRepositoryProvider.overrideWithValue(repository),
          taskDocumentProvider(_key).overrideWith((ref) => document),
          taskDocumentGoneProvider(_key).overrideWith((ref) => false),
          taskDocumentCurrentVersionProvider(
            _key,
          ).overrideWith((ref) async => _second),
          taskDocumentVersionsProvider(
            _key,
          ).overrideWith((ref) async => [_second, _first]),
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
