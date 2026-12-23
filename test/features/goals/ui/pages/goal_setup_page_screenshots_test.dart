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
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/logic/goal_setup_words.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/goals/ui/pages/goal_setup_page.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_setup_fixtures.dart';

const _subdir = 'goal_setup';

final _profile = ResolvedProfile(
  thinkingModelId: 'model-1',
  thinkingProvider: testInferenceProvider(
    name: 'Mistral',
    inferenceProviderType: InferenceProviderType.mistral,
  ),
);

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

const _healthAnswers = [
  'My blood pressure below 135/85, as my doctor says, and lose a few kilos',
  'Keeping up on the long walks again',
  'Book a check-up on Friday',
  'When I am too tired to walk after dinner I go round the block once',
];

const _healthProposal = GoalSetupProposal(
  title: 'Get my blood pressure under control',
  nextStep: 'Book a check-up',
  routine: 'Walk after dinner',
  routinePerWeek: 3,
  promiseWhen: 'When I am too tired to walk after dinner',
  promiseThen: 'I go round the block once',
  measurements: [
    GoalSetupMeasurement(
      measure: GoalSetupMeasure.bloodPressure,
      target: 135,
      lowerTarget: 85,
    ),
  ],
  notIncluded: ['Lose a few kilos'],
  suggested: {GoalSetupPart.routine},
);

const _medicineAnswers = [
  'Get my blood pressure under control without the tablets',
  'Keeping up on the long walks again',
  'Halve the dose from tomorrow',
  '',
];

const _medicineProposal = GoalSetupProposal(
  title: 'Get my blood pressure under control without the tablets',
  measurements: [
    GoalSetupMeasurement(measure: GoalSetupMeasure.bloodPressure),
  ],
  notIncluded: ['Halve the dose from tomorrow'],
  changesMedicine: true,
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
  'proposal_health': const GoalSetupState(
    step: GoalSetupStep.proposal,
    answers: _healthAnswers,
    proposal: _healthProposal,
  ),
  'proposal_medicine': const GoalSetupState(
    step: GoalSetupStep.proposal,
    answers: _medicineAnswers,
    proposal: _medicineProposal,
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
    goalSetupProfileProvider.overrideWith((ref) async => _profile),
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
  final messages = lookupAppLocalizations(locale ?? const Locale('en'));
  expect(find.text(goalSetupLine(messages, state)), findsOneWidget);
  if (state.proposal case final proposal?) {
    for (final words in [
      proposal.nextStep,
      ...proposal.notIncluded,
      for (final measurement in proposal.measurements)
        goalSetupMeasurementText(messages, measurement),
    ].where((words) => words.isNotEmpty)) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
    // Under that heading and, being on the page once, in no row of the plan.
    for (final words in proposal.notIncluded) {
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('goal-setup-not-included')),
          matching: find.text(words),
        ),
        findsOneWidget,
        reason: words,
      );
    }
    expect(
      find.text(messages.goalSetupMedicineCaution),
      proposal.changesMedicine ? findsOneWidget : findsNothing,
    );
  }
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
