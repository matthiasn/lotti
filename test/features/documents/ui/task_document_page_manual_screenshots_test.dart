/// Deterministic manual screenshots of a task document's page — its title,
/// actions and text — at phone and desktop sizes, light and dark.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; generated PNGs are
/// staging inputs for PR descriptions and are never committed here.
library;

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../widget_test_utils.dart';
import '../../daily_os_next/screenshot_harness.dart';

const ({String taskId, String documentId}) _key = (
  taskId: 'task-1',
  documentId: 'doc-roll-call',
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
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final viewport = device.isPhone ? 'mobile' : 'desktop';
      final theme = brightness.name;

      testWidgets('$viewport task document page — $theme', (tester) async {
        await _pumpPage(tester, device: device, brightness: brightness);
        // What the capture is of: the title, the text and the actions —
        // and no Ask of the page's own.
        expect(find.text('Habitat roll-call summary'), findsOneWidget);
        expect(
          find.textContaining('All 37 penguins answered'),
          findsOneWidget,
        );
        for (final action in [
          TaskDocumentPageKeys.edit,
          TaskDocumentPageKeys.copy,
          TaskDocumentPageKeys.history,
        ]) {
          expect(find.byKey(action), findsOneWidget);
        }
        expect(find.text('Ask about this task'), findsNothing);
        await captureScreenshot(
          tester,
          'task_document_page_${viewport}_$theme',
          subdir: 'manual',
        );
      });
    }
  }
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
}) async {
  applyScreenshotDevice(tester, device);
  final version = taskDocumentVersionEntry(
    id: 'version-1',
    documentId: _key.documentId,
    markdown:
        '# Habitat roll-call\n\n'
        'All 37 penguins answered the morning roll-call in the orbital '
        'habitat.\n\n'
        '## Next steps\n\n'
        '- Recalibrate the ice-floe heaters before the night cycle\n'
        '- Share the fish-delivery schedule with Mission Control\n'
        '- Book the Thursday swim check',
  );
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: _key.documentId,
    title: 'Habitat roll-call summary',
    current: version.ref,
  );
  await withClock(
    Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
    () async {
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
              taskDocumentProvider(_key).overrideWith((ref) => document),
              taskDocumentGoneProvider(_key).overrideWith((ref) => false),
              taskDocumentCurrentVersionProvider(
                _key,
              ).overrideWith((ref) async => version),
              taskDocumentVersionsProvider(
                _key,
              ).overrideWith((ref) async => [version]),
              // The task's chat on, as for anyone who uses it.
              queryChatEnabledProvider.overrideWithValue(true),
            ],
          ),
        ),
      );
      await settleFrames(tester, 8);
    },
  );
}
