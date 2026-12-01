/// Deterministic manual screenshots of a task document's page — reading the
/// agent's version, its History, an older version, and the review of what
/// the agent changed — at phone and desktop sizes, light and dark.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; generated PNGs are
/// staging inputs for PR descriptions and are never committed here.
library;

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_read_aloud.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/widgets/tts_play_button.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../companion/companion_overrides.dart';
import '../../daily_os_next/screenshot_harness.dart';
import '../../tts/test_utils.dart';

const ({String taskId, String documentId}) _key = (
  taskId: 'task-1',
  documentId: 'doc-roll-call',
);

/// The text scale of the large-text captures.
const _largeTextScale = 1.5;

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
  changeSummary: 'Corrected the head count and added the swim check.',
  writtenSecond: 90 * 60,
  markdown:
      '# Habitat roll-call\n\n'
      'All 37 penguins answered the morning roll-call in the orbital '
      'habitat, Pip included.\n\n'
      '## Next steps\n\n'
      '- Recalibrate the ice-floe heaters before the night cycle\n'
      '- Share the fish-delivery schedule with Mission Control\n\n'
      'Book the Thursday swim check for the whole colony.',
);

/// A document the user spoke: the raw transcript of the recording made to
/// start it, as its first version.
final TaskDocumentVersionEntry _dictation = () {
  final version = taskDocumentVersionEntry(
    id: 'version-1',
    documentId: _key.documentId,
    markdown:
        'okay so the roll-call this morning, all 37 penguins answered, Pip '
        'too, um, and we still have to recalibrate the ice-floe heaters '
        'before the night cycle, and the fish delivery schedule needs to go '
        'to Mission Control, oh and book the Thursday swim check for '
        'everyone',
  );
  return version.copyWith(
    data: version.data.copyWith(recordingId: 'roll-call-recording'),
  );
}();

/// The agent's write-up of [_dictation], ten minutes later.
final TaskDocumentVersionEntry _writeUp = taskDocumentVersionEntry(
  number: 2,
  id: 'version-2',
  documentId: _key.documentId,
  author: TaskDocumentAuthor.agent,
  baseVersionId: 'version-1',
  changeSummary: 'Wrote up the dictated roll-call notes.',
  writtenSecond: 10 * 60,
  markdown:
      '# Morning roll-call\n\n'
      'All 37 penguins answered the morning roll-call, Pip included.\n\n'
      '## Next steps\n\n'
      '- Recalibrate the ice-floe heaters before the night cycle\n'
      '- Send the fish-delivery schedule to Mission Control\n'
      '- Book the Thursday swim check for the whole colony',
);

/// What the page shows: its title, the version on show and the history.
typedef _Story = ({
  String title,
  TaskDocumentVersionEntry current,
  List<TaskDocumentVersionEntry> versions,
});

/// The agent's revision of the user's own first version.
final _Story _revised = (
  title: 'Habitat roll-call summary',
  current: _second,
  versions: [_second, _first],
);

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
        expect(find.text('Habitat roll-call summary'), findsOneWidget);
        expect(
          find.textContaining('All 37 penguins answered'),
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
        // The way to hear it, and the companion who reads it, in small.
        expect(find.byType(TtsPlayButton), findsOneWidget);
        expect(find.byType(CompanionSpeaker), findsOneWidget);
        await capture(tester, 'page');
      });

      _testAtCaptureTime('$viewport task document being read — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
          reading: true,
        );
        // Partway through: the control is the way to stop, with its arc.
        // By the title, with her stage a tap away, and in the bar, which
        // stays put over the text.
        final control = tester.widget<TtsPlayButton>(
          find.descendant(
            of: find.byType(TaskDocumentReadAloud),
            matching: find.byType(TtsPlayButton),
          ),
        );
        expect(control.mode, TtsButtonMode.playing);
        expect(control.progress, 0.4);
        expect(
          find.byKey(TaskDocumentReadAloudKeys.expandBadge),
          findsOneWidget,
        );
        expect(find.byKey(TaskDocumentReadAloudKeys.barStop), findsOneWidget);
        await capture(tester, 'page_reading');
      });

      _testAtCaptureTime('$viewport task document dictated — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
          story: (
            title: 'Dictated document',
            current: _dictation,
            versions: [_dictation],
          ),
        );
        // The recording's words as they were said, and that the user
        // dictated them.
        expect(find.text('Dictated document'), findsOneWidget);
        expect(find.textContaining('okay so the roll-call'), findsOneWidget);
        expect(find.textContaining('Dictated by you'), findsOneWidget);
        await capture(tester, 'dictated');
      });

      _testAtCaptureTime('$viewport task document written up — $theme', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          device: device,
          brightness: brightness,
          largeText: largeText,
          story: (
            title: 'Morning roll-call',
            current: _writeUp,
            versions: [_writeUp, _dictation],
          ),
        );
        await tester.tap(find.byKey(TaskDocumentPageKeys.review));
        await settleFrames(tester, 30);

        // The agent's write-up beside the dictation it came from, with the
        // way back to it.
        expect(find.textContaining('the Thursday swim check'), findsWidgets);
        expect(find.textContaining('okay so the roll-call'), findsOneWidget);
        expect(find.text('Restore v1'), findsOneWidget);
        await capture(tester, 'written_up_review');
      });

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
        expect(find.text('v2 · 30 min ago'), findsOneWidget);
        expect(find.text('v1 · 2 h ago'), findsOneWidget);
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

        expect(find.textContaining('Pip included'), findsOneWidget);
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
  bool reading = false,
  _Story? story,
}) async {
  final shown = story ?? _revised;
  applyScreenshotDevice(tester, device);
  if (largeText) {
    tester.platformDispatcher.textScaleFactorTestValue = _largeTextScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: _key.documentId,
    title: shown.title,
    current: shown.current.ref,
  );
  final repository = MockTaskDocumentRepository();
  for (final version in shown.versions) {
    when(
      () => repository.version(version.id),
    ).thenAnswer((_) async => version);
  }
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
          ).overrideWith((ref) async => shown.current),
          taskDocumentVersionsProvider(
            _key,
          ).overrideWith((ref) async => shown.versions),
          // The task's chat on, as for anyone who uses it.
          queryChatEnabledProvider.overrideWithValue(true),
          // Read aloud and the companion on, with the on-device voice of a
          // task that has no agent, and her in one fixed outfit.
          configFlagProvider.overrideWith(
            (ref, flagName) => Stream.value(
              flagName == enableAiSummaryTtsFlag ||
                  flagName == enableCompanionFlag,
            ),
          ),
          ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
          // The voice held still: silent, or partway through this document.
          ttsPlaybackControllerProvider.overrideWith(
            () => RecordingTtsPlayback(
              reading
                  ? TtsPlaybackState(
                      status: TtsPlaybackStatus.playing,
                      sourceId: taskDocumentSpeechSourceId(_key.documentId),
                      duration: const Duration(seconds: 100),
                      position: const Duration(seconds: 40),
                    )
                  : const TtsPlaybackState(),
            ),
          ),
          taskAgentProvider.overrideWith((ref, id) async => null),
          ...companionLookOverrides(),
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
