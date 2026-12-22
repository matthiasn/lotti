/// Deterministic design-review captures of the goal check-in sheet, opened as
/// the app opens it from the goal bar's *Write a check-in*: on a phone and on
/// a wide window.
///
/// PNGs are written to `LOTTI_SCREENSHOT_DIR`, or
/// `screenshots/goal_checkin` when only `LOTTI_CAPTURE_SCREENSHOTS=true` is
/// set. Run with:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-goal-checkin-screenshots \
///   fvm flutter test \
///   test/features/goals/ui/checkins/goal_checkin_composer_screenshots_test.dart
/// ```
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_composer.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../daily_os_next/screenshot_harness.dart';

const _subdir = 'goal_checkin';
const _agentId = 'goal-1';

Future<void> _capture(
  WidgetTester tester,
  String name, {
  required Brightness brightness,
  ScreenshotDevice device = proDevice,
}) async {
  applyScreenshotDevice(tester, device);
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => GoalCheckInComposer.show(
                  context,
                  agentId: _agentId,
                  goalTitle: 'Stretch three times a week',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        mediaQueryData: MediaQueryData(size: device.size),
        overrides: [
          goalCaptureTargetProvider(
            _agentId,
          ).overrideWith((ref) async => 'goal-row-1'),
          goalCategoryIdProvider(_agentId).overrideWith((ref) async => null),
          goalAgentProfileProvider(_agentId).overrideWith(
            (ref) async => ResolvedProfile(
              thinkingModelId: 'model-1',
              thinkingProvider: testInferenceProvider(name: 'Mistral'),
            ),
          ),
        ],
      ),
    ),
  );
  await tester.tap(find.text('open'));
  // The writing clock ticks: pump frames by hand.
  await settleFrames(tester, 30);
  final theme = brightness == Brightness.dark ? 'dark' : 'light';
  await captureScreenshot(
    tester,
    'goal_checkin_${name}_${device.name}_$theme',
    subdir: _subdir,
  );
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'goal check-in screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);
  setUp(setUpTestGetIt);
  tearDown(tearDownTestGetIt);

  for (final brightness in [Brightness.dark, Brightness.light]) {
    final theme = brightness == Brightness.dark ? 'dark' : 'light';
    testWidgets('writing $theme', (tester) async {
      await _capture(tester, 'writing', brightness: brightness);
    });
  }

  testWidgets('writing on a wide window', (tester) async {
    await _capture(
      tester,
      'writing',
      brightness: Brightness.dark,
      device: desktopDevice,
    );
  });
}
