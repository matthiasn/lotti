/// Deterministic design-review captures of the guided goal setup
/// (`GoalSetupPage`): the first question, one that follows from the answer, the
/// waits, a failed try, the proposal and the sheet a proposed habit is checked
/// in — at phone and desktop widths, dark and light, and the proposal in
/// German.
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

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/dashboards/ui/pages/measurables/measurables_page.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/logic/goal_setup_words.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/service/goal_setup_questions.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/goals/ui/goal_habit_sheet.dart';
import 'package:lotti/features/goals/ui/pages/goal_setup_page.dart';
import 'package:lotti/features/habits/state/habit_editor_providers.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_habit_fixtures.dart';
import '../../helpers/goal_setup_fixtures.dart';

const _subdir = 'goal_setup';

final _profile = ResolvedProfile(
  thinkingModelId: 'model-1',
  thinkingProvider: testInferenceProvider(
    name: 'Mistral',
    inferenceProviderType: InferenceProviderType.mistral,
  ),
);

const _turns = <GoalSetupTurn>[
  (
    question: goalSetupOpener,
    answer:
        'Get the krill app out into the world: at least one PR a day, one iOS '
        'release every week and one Linux release every week',
  ),
  (
    question: _question,
    answer: 'I opened a PR every day for the past two weeks',
  ),
];

const _question =
    'You already open PRs. On which days did you do it lately, so I can count '
    'them?';

/// Two weeks up to the day the captures are taken on.
final List<DateTime> _twoWeeks = [
  for (var day = 1; day <= 14; day++)
    DateUtils.addDaysToDate(DateUtils.dateOnly(_now), day - 14),
];
final _now = DateTime(2026, 12, 23, 10);

final _proposal = GoalSetupProposal(
  title: 'Get the krill app out into the world',
  habits: [
    GoalHabitProposal(
      title: 'Open a pull request',
      perWeek: 7,
      habitId: 'pr',
      days: _twoWeeks,
      daysSaid: 'every day for the past two weeks',
    ),
    const GoalHabitProposal(title: 'Publish an iOS release', perWeek: 1),
    const GoalHabitProposal(title: 'Publish a Linux release', perWeek: 1),
  ],
  notIncluded: const ['Ask the other colonies what they need'],
);

const _healthTurns = <GoalSetupTurn>[
  (
    question: goalSetupOpener,
    answer:
        'My blood pressure below 135/85, as my doctor says, and lose a few '
        'kilos. I book a check-up on Friday.',
  ),
];

const _healthProposal = GoalSetupProposal(
  title: 'Get my blood pressure under control',
  nextStep: 'Book a check-up',
  habits: [
    GoalHabitProposal(title: 'Walk after dinner', perWeek: 3, suggested: true),
  ],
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
);

const _medicineTurns = <GoalSetupTurn>[
  (
    question: goalSetupOpener,
    answer: 'Get my blood pressure under control without the tablets',
  ),
  (question: 'What will you do first?', answer: 'Halve the dose from tomorrow'),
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
  'question_2': GoalSetupState(
    turns: _turns.sublist(0, 1),
    question: _question,
    measurables: const [(id: 'krill', name: 'Krill caught', unit: 'g')],
  ),
  'following': GoalSetupState(
    step: GoalSetupStep.following,
    turns: _turns.sublist(0, 1),
  ),
  'thinking': const GoalSetupState(step: GoalSetupStep.thinking, turns: _turns),
  'failed': const GoalSetupState(
    step: GoalSetupStep.failed,
    turns: _turns,
    failure: GoalSetupFailure.proposal,
  ),
  'proposal': GoalSetupState(
    step: GoalSetupStep.proposal,
    turns: _turns,
    proposal: _proposal,
  ),
  'proposal_health': const GoalSetupState(
    step: GoalSetupStep.proposal,
    turns: _healthTurns,
    proposal: _healthProposal,
  ),
  'proposal_medicine': const GoalSetupState(
    step: GoalSetupStep.proposal,
    turns: _medicineTurns,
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
  bool openHabit = false,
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
    measurableDataTypesStreamProvider.overrideWith(
      (ref) => Stream.value([
        measurableWater.copyWith(
          id: 'krill',
          displayName: 'Krill caught',
          unitName: 'g',
        ),
      ]),
    ),
    workoutTypesProvider.overrideWith((ref) async => const []),
    goalHabitMatchesProvider.overrideWith(
      (ref, asked) async => [
        GoalHabitMatch(
          habit: goalTestHabit('pr', 'Open a pull request'),
          sameName: true,
          doneLately: 9,
        ),
        GoalHabitMatch(
          habit: goalTestHabit('review', 'Review a pull request'),
          sameName: false,
          doneLately: 3,
        ),
      ],
    ),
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
          of: find.byKey(const ValueKey('goal-setup-remembered')),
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
  if (openHabit) {
    await tester.tap(find.byKey(const ValueKey('goal-setup-part-habit-0')));
    await settleFrames(tester, 30);
    expect(find.byType(GoalHabitSheet), findsOneWidget);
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
    for (final brightness in [Brightness.dark, Brightness.light]) {
      final theme = brightness == Brightness.dark ? 'dark' : 'light';
      testWidgets('$viewport habit sheet — $theme', (tester) async {
        await withClock(
          Clock.fixed(_now),
          () => _capture(
            tester,
            device: device,
            brightness: brightness,
            state: _states['proposal']!,
            name: 'goal_setup_habit_${viewport}_$theme',
            openHabit: true,
          ),
        );
      });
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
