/// Deterministic design-review captures of the guided goal setup
/// (`GoalSetupPage`): the first question, the last one with its saved answer
/// and the skip, the wait, a failed try and the proposal — at phone and
/// desktop widths, dark and light, and the proposal in German.
///
/// PNGs are written to `LOTTI_SCREENSHOT_DIR`, or `screenshots/goal_setup`
/// when only `LOTTI_CAPTURE_SCREENSHOTS=true` is set. Run with:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-goal-setup \
///   fvm flutter test \
///   test/features/goals/ui/pages/goal_setup_page_screenshots_test.dart
/// ```
library;

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/goals/ui/pages/goal_setup_page.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_setup_fixtures.dart';

const _subdir = 'goal_setup';

const _answers = [
  'Teach the chicks to dive before the ice breaks up',
  'Seeing them catch their own krill',
  'Take them to the shallow pool on Saturday',
  'When the water is rough I take them to the sheltered bay instead',
];

const _proposal = GoalSetupProposal(
  title: 'Teach the chicks to dive',
  nextStep: 'Take the chicks to the shallow pool',
  routine: 'Diving lesson',
  routinePerWeek: 3,
  promiseWhen: 'When the water is rough',
  promiseThen: 'I take them to the sheltered bay instead',
);

final _states = <String, GoalSetupState>{
  'question_1': const GoalSetupState(),
  'question_4': GoalSetupState(
    step: GoalSetupStep.hardDays,
    answers: [..._answers.take(3), ''],
  ),
  'thinking': const GoalSetupState(
    step: GoalSetupStep.thinking,
    answers: _answers,
  ),
  'failed': const GoalSetupState(
    step: GoalSetupStep.failed,
    answers: _answers,
    failure: GoalSetupFailure.proposal,
  ),
  'proposal': const GoalSetupState(
    step: GoalSetupStep.proposal,
    answers: _answers,
    proposal: _proposal,
  ),
};

Future<void> _capture(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
  required GoalSetupState state,
  required String name,
  Locale? locale,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  applyScreenshotDevice(tester, device);
  final settings = MockSettingsDb();
  when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
  final overrides = <Override>[
    goalSetupControllerProvider.overrideWith(() => FixedGoalSetup(state)),
    goalSetupProfileProvider.overrideWith((ref) async => null),
    settingsDbProvider.overrideWithValue(settings),
    chatRecorderControllerProvider.overrideWith(
      TranscriptEmittingController.new,
    ),
    // The coach as the session shows her: her figure, the Sound switch and
    // the play control, with a voice that says nothing in a capture.
    configFlagProvider.overrideWith(
      (ref, flagName) => Stream.value(
        flagName == enableCompanionFlag || flagName == enableAiSummaryTtsFlag,
      ),
    ),
    ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
    ttsPlaybackControllerProvider.overrideWith(SilentGoalSetupVoice.new),
    spokenTrackLoaderProvider.overrideWithValue(
      (clip, text) async => throw StateError('no voice in captures'),
    ),
    ...companionLookOverrides(),
  ];
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: makeTestableWidgetNoScroll(
        const GoalSetupPage(),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        mediaQueryData: MediaQueryData(size: device.size),
        locale: locale,
        overrides: overrides,
      ),
    ),
  );
  await settleFrames(tester, 30);
  await captureScreenshot(tester, name, subdir: _subdir);
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'goal-setup screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(() {
    registerAllFallbackValues();
    return loadScreenshotFonts();
  });

  for (final device in [proDevice, desktopDevice]) {
    final viewport = device.isPhone ? 'mobile' : 'desktop';
    for (final MapEntry(key: face, value: state) in _states.entries) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('$viewport $face — $theme', (tester) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            state: state,
            name: 'goal_setup_${face}_${viewport}_$theme',
          );
        });
      }
    }
    testWidgets('$viewport proposal — dark, German', (tester) async {
      await _capture(
        tester,
        device: device,
        brightness: Brightness.dark,
        state: _states['proposal']!,
        name: 'goal_setup_proposal_${viewport}_dark_de',
        locale: const Locale('de'),
      );
    });
  }
}
