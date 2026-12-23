import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/voice_auto_send_controller.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/dashboards/ui/pages/measurables/measurables_page.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/service/goal_setup_questions.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/goals/ui/pages/goal_setup_page.dart';
import 'package:lotti/features/goals/ui/setup/goal_setup_proposal.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_setup_fixtures.dart';

const _turns = <GoalSetupTurn>[
  (question: goalSetupOpener, answer: 'Teach the chicks to dive'),
  (question: _question, answer: 'Tuesday and Saturday'),
];

/// What the coach asks once she knows what it is about.
const _question = 'On which days did you already do it?';

/// The session on its second question, and back on the first.
final _second = GoalSetupState(
  turns: _turns.sublist(0, 1),
  question: _question,
);
const _backOnFirst = GoalSetupState(draft: 'Teach the chicks to dive');

const _proposal = GoalSetupProposal(
  title: 'Teach the chicks to dive',
  nextStep: 'Take them to the shallow pool',
);

final _cloudProfile = ResolvedProfile(
  thinkingModelId: 'model-1',
  thinkingProvider: testInferenceProvider(),
);

void main() {
  late FixedGoalSetup setup;
  late SilentGoalSetupVoice voice;
  late StartableTranscriptController recorder;
  late MockSettingsDb settings;
  late List<String> navigated;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    voice = SilentGoalSetupVoice();
    recorder = StartableTranscriptController();
    settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    navigated = [];
    beamToNamedOverride = navigated.add;
  });

  tearDown(() => beamToNamedOverride = null);

  /// Pumps the session at [state]. [speech] switches read-aloud on for the
  /// app; [figure] the companion.
  Future<void> pumpPage(
    WidgetTester tester, {
    GoalSetupState state = const GoalSetupState(),
    bool speech = true,
    bool figure = false,
    bool screenReader = false,
    ResolvedProfile? profile,
    List<MeasurableDataType> measurables = const [],
  }) async {
    setup = FixedGoalSetup(state);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalSetupPage(),
        mediaQueryData: MediaQueryData(
          size: const Size(800, 1400),
          accessibleNavigation: screenReader,
        ),
        overrides: <Override>[
          goalSetupControllerProvider.overrideWith(() => setup),
          goalSetupProfileProvider.overrideWith((ref) async => profile),
          settingsDbProvider.overrideWithValue(settings),
          measurableDataTypesStreamProvider.overrideWith(
            (ref) => Stream.value(measurables),
          ),
          chatRecorderControllerProvider.overrideWith(() => recorder),
          settingsDefaultDictationTargetProvider.overrideWithValue(
            () async => throw StateError('not resolved in tests'),
          ),
          configFlagProvider.overrideWith(
            (ref, flagName) => Stream.value(
              (speech && flagName == enableAiSummaryTtsFlag) ||
                  (figure && flagName == enableCompanionFlag),
            ),
          ),
          ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
          ttsPlaybackControllerProvider.overrideWith(() => voice),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) async => throw StateError('no voice in tests'),
          ),
          ...companionLookOverrides(),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  String line(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('goal-setup-line'))).data!;

  TextField answerField(WidgetTester tester) => tester.widget(
    find.descendant(
      of: find.byKey(const ValueKey('goal-setup-answer')),
      matching: find.byType(TextField),
    ),
  );

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('goal-setup-answer')),
        matching: find.byType(TextField),
      ),
      text,
    );
    await tester.pump();
  }

  group("the coach's line", () {
    final en = AppLocalizationsEn();
    for (final (state, expected) in [
      (const GoalSetupState(), en.goalSetupQuestionWant),
      (_second, _question),
      (
        const GoalSetupState(step: GoalSetupStep.following),
        en.goalSetupNextThinking,
      ),
      (
        const GoalSetupState(step: GoalSetupStep.thinking),
        en.goalSetupThinking,
      ),
      (
        const GoalSetupState(
          step: GoalSetupStep.failed,
          failure: GoalSetupFailure.proposal,
        ),
        en.goalSetupFailed,
      ),
      (
        const GoalSetupState(
          step: GoalSetupStep.failed,
          failure: GoalSetupFailure.noModel,
        ),
        en.goalSetupNoModel,
      ),
      (
        const GoalSetupState(step: GoalSetupStep.proposal, proposal: _proposal),
        'This is your goal: Teach the chicks to dive. Shall we start?',
      ),
    ]) {
      test('at ${state.step.name} (${state.failure?.name}) is "$expected"', () {
        expect(goalSetupLine(en, state), expected);
      });
    }
  });

  test('she says each habit with how often and how many days are already '
      'done', () {
    final en = AppLocalizationsEn();
    expect(
      goalSetupSpokenLine(
        en,
        GoalSetupState(
          step: GoalSetupStep.proposal,
          proposal: GoalSetupProposal(
            title: 'Ship it',
            habits: [
              GoalHabitProposal(
                title: 'Open a PR',
                perWeek: 7,
                days: [DateTime(2027), DateTime(2027, 1, 2)],
              ),
              const GoalHabitProposal(title: 'iOS release', perWeek: 1),
            ],
          ),
        ),
      ),
      'What you will do. Open a PR, Every day, 2 days already done. '
      'iOS release, Once a week. '
      'This is your goal: Ship it. Shall we start?',
    );
  });

  test('she says what she will watch and the caution in full before the '
      'question, which the heading shows alone', () {
    final en = AppLocalizationsEn();
    const state = GoalSetupState(
      step: GoalSetupStep.proposal,
      proposal: GoalSetupProposal(
        title: 'Teach the chicks to dive',
        measurements: [
          GoalSetupMeasurement(
            measure: GoalSetupMeasure.bloodPressure,
            target: 135,
            lowerTarget: 85,
          ),
        ],
        notIncluded: ['Halve the dose from tomorrow'],
        changesMedicine: true,
      ),
    );
    const question =
        'This is your goal: Teach the chicks to dive. Shall we start?';

    expect(goalSetupLine(en, state), question);
    expect(
      goalSetupSpokenLine(en, state),
      'What we watch. Blood pressure: at most 135 over 85. '
      'I will also remember: Halve the dose from tomorrow. '
      '${en.goalSetupMedicineCaution} $question',
    );
    expect(
      goalSetupSpokenLine(
        en,
        const GoalSetupState(step: GoalSetupStep.proposal, proposal: _proposal),
      ),
      question,
    );
    expect(
      goalSetupSpokenLine(
        en,
        const GoalSetupState(
          step: GoalSetupStep.proposal,
          proposal: GoalSetupProposal(
            title: 'Teach the chicks to dive',
            notIncluded: ['Walk more', 'by summer'],
          ),
        ),
      ),
      'I will also remember: Walk more, by summer. $question',
    );
    expect(
      goalSetupSpokenLine(en, const GoalSetupState()),
      en.goalSetupQuestionWant,
    );
  });

  testWidgets('says where the answers go before the first one is given, and '
      'only there', (tester) async {
    await pumpPage(tester, profile: _cloudProfile);
    expect(find.text('Sent to Gemini'), findsOneWidget);

    setup.show(_second);
    await tester.pump();
    expect(find.text('Sent to Gemini'), findsNothing);
  });

  testWidgets('opens on the first question with its help, and an answer '
      "sent from the field reaches the session in the page's language", (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('New goal. Question 1'), findsOneWidget);
    expect(line(tester), 'What do you want this year?');
    expect(
      find.text('Say it or write it the way you would tell a friend.'),
      findsOneWidget,
    );
    // Nothing was answered yet: no saved line, and nothing to finish.
    expect(find.byKey(const ValueKey('goal-setup-saved')), findsNothing);
    expect(find.byKey(const ValueKey('goal-setup-finish')), findsNothing);

    await type(tester, 'Teach the chicks to dive');
    await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
    await tester.pump();

    expect(setup.calls, ['answer:Teach the chicks to dive:en']);
  });

  testWidgets('a later question shows the answer before it with Undo, '
      'which goes back; its field opens on what was answered to it', (
    tester,
  ) async {
    await pumpPage(
      tester,
      state: _second,
    );

    expect(find.text('New goal. Question 2'), findsOneWidget);
    expect(find.text('Noted: Teach the chicks to dive'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goal-setup-undo')));
    expect(setup.calls, ['back']);

    // Going back: the field holds the first answer again, to be changed.
    setup.show(
      _backOnFirst,
    );
    await tester.pump();
    expect(answerField(tester).controller!.text, 'Teach the chicks to dive');

    // Going on: the next question's field is empty.
    setup.show(
      _second,
    );
    await tester.pump();
    expect(answerField(tester).controller!.text, isEmpty);
  });

  testWidgets("That's all goes to the proposal with what is in the field, "
      'also while the next question is being thought of', (tester) async {
    await pumpPage(tester, state: _second);
    await type(tester, 'Tuesday');
    await tester.tap(find.byKey(const ValueKey('goal-setup-finish')));
    expect(setup.calls, ['finish:Tuesday:en']);

    setup.show(
      const GoalSetupState(step: GoalSetupStep.following, turns: _turns),
    );
    await tester.pump();
    expect(line(tester), 'Let me think what to ask next.');
    expect(find.byKey(const ValueKey('goal-setup-answer')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('goal-setup-finish')));
    expect(setup.calls.last, 'finish::en');
  });

  group('showing the coach measurements', () {
    final krill = measurableWater.copyWith(
      id: 'krill',
      displayName: 'Krill caught',
      unitName: 'g',
    );

    testWidgets('is offered with what is sent of them, and only a picked one '
        'reaches the session', (tester) async {
      await pumpPage(tester, measurables: [krill, measurableWater]);
      await tester.tap(find.byKey(const ValueKey('goal-setup-measurables')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Only the ones you pick'), findsOneWidget);
      // Health data is not on offer here.
      expect(find.text('Steps'), findsNothing);
      await tester.tap(find.text('Krill caught'));
      await tester.pump();

      const picked = (id: 'krill', name: 'Krill caught', unit: 'g');
      expect(setup.shown, [
        [picked],
      ]);
    });

    testWidgets('one picked earlier stays when another is added', (
      tester,
    ) async {
      const picked = (id: 'krill', name: 'Krill caught', unit: 'g');
      await pumpPage(
        tester,
        measurables: [krill, measurableWater],
        state: const GoalSetupState(measurables: [picked]),
      );
      await tester.tap(find.byKey(const ValueKey('goal-setup-measurables')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(measurableWater.displayName));
      await tester.pump();

      expect(setup.shown.single, [
        picked,
        (
          id: measurableWater.id,
          name: measurableWater.displayName,
          unit: measurableWater.unitName,
        ),
      ]);
    });

    testWidgets('a picked one is named on the page and taken back with a '
        'tap', (tester) async {
      await pumpPage(
        tester,
        measurables: [krill],
        state: const GoalSetupState(
          measurables: [(id: 'krill', name: 'Krill caught', unit: 'g')],
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey('goal-setup-measurable-krill')),
      );
      expect(setup.shown, [isEmpty]);
    });

    testWidgets('is not offered to someone who measures nothing', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(
        find.byKey(const ValueKey('goal-setup-measurables')),
        findsNothing,
      );
    });
  });

  testWidgets('Fill it in myself opens the form, carrying what was said '
      'first when there is something', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('goal-setup-by-hand')));
    expect(navigated, [goalCreatePath]);

    navigated.clear();
    setup.show(
      _second,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goal-setup-by-hand')));
    expect(navigated, [
      goalCreatePathWith(intention: 'Teach the chicks to dive'),
    ]);
  });

  testWidgets('on the first question Fill it in myself carries what is in '
      'the field, sent or not', (tester) async {
    await pumpPage(tester);
    await type(tester, '  Swim more ');
    await tester.tap(find.byKey(const ValueKey('goal-setup-by-hand')));
    expect(navigated, [goalCreatePathWith(intention: 'Swim more')]);

    // Back on the first question with an earlier answer rewritten: the
    // field wins over what was sent before.
    navigated.clear();
    setup.show(
      _second,
    );
    await tester.pump();
    setup.show(
      _backOnFirst,
    );
    await tester.pump();
    await type(tester, 'Teach the chicks to swim');
    await tester.tap(find.byKey(const ValueKey('goal-setup-by-hand')));
    expect(navigated, [
      goalCreatePathWith(intention: 'Teach the chicks to swim'),
    ]);
  });

  testWidgets('Close returns to the Goals list', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('goal-setup-close')));
    expect(navigated, [goalsRootPath]);
  });

  testWidgets('while the proposal is made the answers are listed and '
      'there is nothing to answer', (tester) async {
    await pumpPage(
      tester,
      state: const GoalSetupState(
        step: GoalSetupStep.thinking,
        turns: _turns,
      ),
    );

    expect(find.text('New goal. Almost done'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-setup-thinking')), findsOneWidget);
    for (final (question: _, :answer) in _turns) {
      expect(find.text('Noted: $answer'), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('goal-setup-answer')), findsNothing);
    expect(find.byKey(const ValueKey('goal-setup-by-hand')), findsNothing);
  });

  testWidgets('a failed proposal offers another try, a changed answer and '
      'the form', (tester) async {
    await pumpPage(
      tester,
      state: const GoalSetupState(
        step: GoalSetupStep.failed,
        turns: _turns,
        failure: GoalSetupFailure.proposal,
      ),
    );

    expect(line(tester), contains('I could not put it together'));
    await tester.tap(find.byKey(const ValueKey('goal-setup-retry')));
    await tester.tap(find.byKey(const ValueKey('goal-setup-change')));
    expect(setup.calls, ['retry:en', 'back']);
    expect(find.byKey(const ValueKey('goal-setup-by-hand')), findsOneWidget);
  });

  testWidgets('without a model there is nothing to try again: the form is '
      'the way on', (tester) async {
    await pumpPage(
      tester,
      state: const GoalSetupState(
        step: GoalSetupStep.failed,
        turns: _turns,
        failure: GoalSetupFailure.noModel,
      ),
    );

    expect(line(tester), contains('I need a model'));
    expect(find.byKey(const ValueKey('goal-setup-retry')), findsNothing);
    expect(find.byKey(const ValueKey('goal-setup-by-hand')), findsOneWidget);
  });

  testWidgets('the proposal is shown to accept, and the goal it makes '
      'opens once it is saved', (tester) async {
    const proposed = GoalSetupState(
      step: GoalSetupStep.proposal,
      turns: _turns,
      proposal: _proposal,
    );
    await pumpPage(tester, state: proposed);

    expect(find.text('New goal. Last step'), findsOneWidget);
    expect(find.byType(GoalSetupProposalView), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-setup-answer')), findsNothing);
    await tester.tap(find.text('Yes, start'));
    expect(setup.calls, ['accept:en']);

    setup.show(
      const GoalSetupState(
        step: GoalSetupStep.proposal,
        turns: _turns,
        proposal: _proposal,
        goalAgentId: 'goal-1',
      ),
    );
    await tester.pump();
    expect(navigated, [goalDetailPath('goal-1')]);
  });

  testWidgets('a save that failed shows on the proposal', (tester) async {
    await pumpPage(
      tester,
      state: const GoalSetupState(
        step: GoalSetupStep.proposal,
        turns: _turns,
        proposal: _proposal,
        failure: GoalSetupFailure.save,
      ),
    );
    expect(find.text('That did not work. Nothing is lost.'), findsOneWidget);
  });

  group('her voice', () {
    testWidgets('reads the numbers back on the proposal, by herself and from '
        'her play control', (tester) async {
      await pumpPage(
        tester,
        state: const GoalSetupState(
          step: GoalSetupStep.proposal,
          turns: _turns,
          proposal: GoalSetupProposal(
            title: 'Teach the chicks to dive',
            measurements: [
              GoalSetupMeasurement(
                measure: GoalSetupMeasure.bloodPressure,
                target: 135,
                lowerTarget: 85,
              ),
            ],
          ),
        ),
      );
      expect(voice.spoken.single, contains('at most 135 over 85'));
      expect(
        tester
            .widget<SummaryReadAloudButton>(find.byType(SummaryReadAloudButton))
            .text,
        contains('at most 135 over 85'),
      );
      expect(line(tester), isNot(contains('135')));
    });

    testWidgets('says each line once when it becomes the line, in the '
        "page's language", (tester) async {
      await pumpPage(tester);
      expect(voice.spoken, ['goal-setup:en:What do you want this year?']);

      // The page rebuilding on the same question does not repeat her.
      setup.show(
        const GoalSetupState(
          measurables: [(id: 'krill', name: 'Krill caught', unit: 'g')],
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(voice.spoken, hasLength(1));

      setup.show(_second);
      await tester.pump();
      await tester.pump();
      expect(voice.spoken.last, contains(_question));
      expect(voice.spoken, hasLength(2));
    });

    testWidgets('an answer ends it at once', (tester) async {
      await pumpPage(tester);
      final before = voice.stops;

      await type(tester, 'Teach the chicks to dive');
      await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
      await tester.pump();

      expect(voice.stops, greaterThan(before));
    });

    testWidgets('Sound off stops her, is remembered, and the next line is '
        'not said', (tester) async {
      await pumpPage(tester);
      final before = voice.stops;

      await tester.tap(find.byKey(const ValueKey('goal-setup-sound')));
      await tester.pump();

      expect(voice.stops, greaterThan(before));
      verify(
        () => settings.saveSettingsItem(goalSetupSoundSettingsKey, 'false'),
      ).called(1);
      setup.show(_second);
      await tester.pump();
      await tester.pump();
      expect(voice.spoken, hasLength(1));

      // Back on: remembered as on, and she speaks the line that is up.
      await tester.tap(find.byKey(const ValueKey('goal-setup-sound')));
      await tester.pump();
      await tester.pump();
      verify(
        () => settings.saveSettingsItem(goalSetupSoundSettingsKey, 'true'),
      ).called(1);
      clearInteractions(settings);
      expect(voice.spoken, hasLength(2));
      expect(voice.spoken.last, contains(_question));

      // Off and on again on the same line: she says it once more.
      await tester.tap(find.byKey(const ValueKey('goal-setup-sound')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('goal-setup-sound')));
      await tester.pump();
      await tester.pump();
      expect(voice.spoken, hasLength(3));
      expect(voice.spoken.last, voice.spoken[1]);
    });

    testWidgets('a session opened with Sound remembered off shows the '
        'switch off', (tester) async {
      when(
        () => settings.itemByKey(goalSetupSoundSettingsKey),
      ).thenAnswer((_) async => 'false');
      await pumpPage(tester);

      expect(
        tester
            .widget<DesignSystemToggle>(
              find.byKey(const ValueKey('goal-setup-sound')),
            )
            .value,
        isFalse,
      );
      setup.show(_second);
      await tester.pump();
      await tester.pump();
      // Not the first line either: she waited for the remembered choice.
      expect(voice.spoken, isEmpty);
    });

    testWidgets('she waits for the remembered choice before her first line', (
      tester,
    ) async {
      final stored = Completer<String?>();
      when(
        () => settings.itemByKey(goalSetupSoundSettingsKey),
      ).thenAnswer((_) => stored.future);
      await pumpPage(tester);
      expect(voice.spoken, isEmpty);

      stored.complete(null);
      await tester.pump();
      await tester.pump();
      expect(voice.spoken, hasLength(1));
    });

    testWidgets('a choice that cannot be read leaves Sound on', (tester) async {
      when(
        () => settings.itemByKey(goalSetupSoundSettingsKey),
      ).thenAnswer((_) async => throw StateError('no settings'));
      await pumpPage(tester);

      expect(
        tester
            .widget<DesignSystemToggle>(
              find.byKey(const ValueKey('goal-setup-sound')),
            )
            .value,
        isTrue,
      );
      expect(voice.spoken, hasLength(1));
    });

    testWidgets('a line read by hand ends when the question changes, also '
        'when the next one is not said', (tester) async {
      // With a screen reader no line is said on its own.
      await pumpPage(tester, screenReader: true);
      final before = voice.stops;

      setup.show(_second);
      await tester.pump();
      await tester.pump();

      expect(voice.stops, before + 1);
      expect(voice.spoken, isEmpty);
    });

    testWidgets('Sound switched off while the remembered choice is read '
        'stays off', (tester) async {
      final stored = Completer<String?>();
      when(
        () => settings.itemByKey(goalSetupSoundSettingsKey),
      ).thenAnswer((_) => stored.future);
      await pumpPage(tester);
      await tester.tap(find.byKey(const ValueKey('goal-setup-sound')));
      await tester.pump();

      stored.complete(null);
      await tester.pump();
      await tester.pump();

      expect(
        tester
            .widget<DesignSystemToggle>(
              find.byKey(const ValueKey('goal-setup-sound')),
            )
            .value,
        isFalse,
      );
      expect(voice.spoken, isEmpty);
    });

    testWidgets('a line about to be said is dropped once the microphone is '
        'open', (tester) async {
      final slow = _SlowToStopVoice();
      voice = slow;
      await pumpPage(tester);
      // Her line waits for the one before it to stop.
      expect(voice.spoken, isEmpty);

      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      expect(recorder.startCalls, 1);
      slow.stopped.complete();
      await tester.pump();
      await tester.pump();

      expect(voice.spoken, isEmpty);
    });

    testWidgets('a system back, which closes the page without Close, ends '
        'her line too', (tester) async {
      await pumpPage(tester);
      final before = voice.stops;

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(voice.stops, before + 1);
    });

    testWidgets('with a screen reader she stays silent: the line is '
        'announced instead', (tester) async {
      await pumpPage(tester, screenReader: true);
      expect(voice.spoken, isEmpty);
      expect(line(tester), 'What do you want this year?');
    });

    testWidgets('without read-aloud there is no Sound switch and nothing '
        'is said', (tester) async {
      await pumpPage(tester, speech: false);
      expect(find.byKey(const ValueKey('goal-setup-sound')), findsNothing);
      expect(voice.spoken, isEmpty);
    });

    testWidgets('her figure stands in the session when the companion is on, '
        "under the session's own utterance", (tester) async {
      await pumpPage(tester, figure: true);
      expect(
        tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker)).sourceId,
        goalSetupSpeechSourceId,
      );
    });

    testWidgets('and is absent while the companion is off', (tester) async {
      await pumpPage(tester);
      expect(find.byType(CompanionSpeaker), findsNothing);
    });
  });

  group('speaking an answer', () {
    testWidgets('the microphone ends her voice and starts a take; the '
        'words land in the field to be read before they are sent', (
      tester,
    ) async {
      await pumpPage(tester);
      final before = voice.stops;

      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      expect(recorder.startCalls, 1);
      expect(recorder.lastTranscriptionTargetResolver, isNotNull);
      expect(voice.stops, greaterThan(before));

      recorder.emitTranscript('  Teach the chicks to dive ');
      await tester.pump();
      await tester.pump();

      expect(answerField(tester).controller!.text, 'Teach the chicks to dive');
      expect(find.textContaining('Did I hear you right?'), findsOneWidget);
      // Nothing is saved before the user sends it.
      expect(setup.calls, isEmpty);
      expect(recorder.clearResultCalls, 1);

      await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
      await tester.pump();
      expect(setup.calls, ['answer:Teach the chicks to dive:en']);
    });

    group('with Send when I finish speaking on', () {
      setUp(() {
        when(
          () => settings.itemByKey(voiceAutoSendSettingsKey),
        ).thenAnswer((_) async => 'true');
      });

      testWidgets('the finished transcript is sent once, never what was '
          'heard so far', (tester) async {
        await pumpPage(tester);
        await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
        await tester.pump();
        recorder.emitPartialTranscript('Teach the');
        await tester.pump();
        expect(setup.calls, isEmpty);

        recorder.emitTranscript(' Teach the chicks to dive ');
        await tester.pump();
        await tester.pump();
        await tester.pump();
        expect(setup.calls, ['answer:Teach the chicks to dive:en']);
      });

      testWidgets('words that may be misheard wait to be read', (
        tester,
      ) async {
        await pumpPage(tester);
        await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
        await tester.pump();
        recorder.emitTranscript(
          correctedRecordingWords,
          corrections: correctedRecording().pendingCorrections,
        );
        await tester.pump();
        await tester.pump();

        expect(setup.calls, isEmpty);
        expect(answerField(tester).controller!.text, correctedRecordingWords);
      });

      testWidgets('switching it off is remembered, and the next take waits '
          'for Send', (tester) async {
        await pumpPage(tester);
        await tester.tap(find.byKey(const ValueKey('voice-auto-send')));
        await tester.pump();
        verify(
          () => settings.saveSettingsItem(voiceAutoSendSettingsKey, 'false'),
        ).called(1);

        await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
        await tester.pump();
        recorder.emitTranscript('Teach the chicks to dive');
        await tester.pump();
        await tester.pump();
        expect(setup.calls, isEmpty);
      });
    });

    testWidgets('more spoken words are added to what is written', (
      tester,
    ) async {
      await pumpPage(tester);
      await type(tester, 'Teach the chicks');
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      recorder.emitTranscript('to dive');
      await tester.pump();
      await tester.pump();

      expect(answerField(tester).controller!.text, 'Teach the chicks to dive');
    });

    testWidgets('what may be misheard is asked about, not changed', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      recorder.emitTranscript(
        correctedRecordingWords,
        corrections: correctedRecording().pendingCorrections,
      );
      await tester.pump();
      await tester.pump();

      expect(answerField(tester).controller!.text, correctedRecordingWords);
      expect(find.text('Opus 5.6 → Opus 4.5'), findsOneWidget);
    });

    testWidgets('a take that fails says why under the field, until the '
        'user types', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      recorder.emitError('no microphone');
      await tester.pump();
      await tester.pump();

      expect(find.byKey(DesignSystemChatInputKeys.error), findsOneWidget);

      await type(tester, 'Teach');
      expect(find.byKey(DesignSystemChatInputKeys.error), findsNothing);
    });

    testWidgets('words from a take another surface started do not land '
        'here', (tester) async {
      await pumpPage(tester);

      recorder.emitTranscript('a note for somewhere else');
      await tester.pump();
      await tester.pump();

      expect(answerField(tester).controller!.text, isEmpty);
      expect(recorder.clearResultCalls, 0);
    });

    testWidgets('a take that ends with nothing heard is over: what another '
        'surface records next does not land here', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();

      // Silence, or the take was cancelled: back to idle without words.
      await recorder.cancel();
      await tester.pump();
      recorder.emitTranscript('a note for somewhere else');
      await tester.pump();
      await tester.pump();

      expect(answerField(tester).controller!.text, isEmpty);
      expect(recorder.clearResultCalls, 0);
    });

    testWidgets('a take belongs to its question: going back while it runs '
        'cancels it, and its words do not land in the other field', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: _second,
      );
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();

      setup.show(
        _backOnFirst,
      );
      await tester.pump();
      expect(recorder.cancelCalls, 1);

      recorder.emitTranscript('seeing them catch krill');
      await tester.pump();
      await tester.pump();
      expect(answerField(tester).controller!.text, 'Teach the chicks to dive');
    });

    testWidgets('the microphone waits for a take that is still being '
        'cancelled, so the tap is not lost', (tester) async {
      final slow = _SlowToCancelRecorder();
      recorder = slow;
      await pumpPage(
        tester,
        state: _second,
      );
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      setup.show(
        _backOnFirst,
      );
      await tester.pump();
      expect(recorder.cancelCalls, 1);

      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      expect(recorder.startCalls, 1);

      slow.cancelled.complete();
      await tester.pump();
      await tester.pump();
      expect(recorder.startCalls, 2);
    });

    testWidgets('a microphone tap that is still waiting is dropped when '
        'the question changes, so no take starts where nothing can end it', (
      tester,
    ) async {
      final slow = _SlowToCancelRecorder();
      recorder = slow;
      await pumpPage(tester, state: _second);
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();
      setup.show(
        _backOnFirst,
      );
      await tester.pump();
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();

      setup.show(_second);
      await tester.pump();
      slow.cancelled.complete();
      await tester.pump();
      await tester.pump();

      expect(recorder.startCalls, 1);
    });

    testWidgets('leaving while recording cancels the take the page '
        'started', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
      await tester.pump();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(recorder.cancelCalls, 1);
    });
  });
}

/// A voice whose stop takes until [stopped] completes.
class _SlowToStopVoice extends SilentGoalSetupVoice {
  final stopped = Completer<void>();

  @override
  Future<void> stop({String? sourceId}) async {
    await super.stop(sourceId: sourceId);
    await stopped.future;
  }
}

/// A recorder whose cancel takes until [cancelled] completes.
class _SlowToCancelRecorder extends StartableTranscriptController {
  final cancelled = Completer<void>();

  @override
  Future<void> cancel() async {
    await super.cancel();
    await cancelled.future;
  }
}
