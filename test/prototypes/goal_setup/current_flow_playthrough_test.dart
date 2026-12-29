/// Plays the New Year's resolutions of the design exploration through the
/// guided setup as it ships: its real controller, prompts, parser, matching,
/// habit service and journal database. Only the model is swapped, for scripted
/// answers or, with `GOAL_SETUP_EVAL_LIVE=1`, for a real one.
///
/// Opt-in. Writes the screens and one JSON trace per scenario to
/// `LOTTI_SCREENSHOT_DIR`:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/goal-setup fvm flutter test \
///   test/prototypes/goal_setup/current_flow_playthrough_test.dart
/// ```
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/dashboards/ui/pages/measurables/measurables_page.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_habit_proposal_service.dart';
import 'package:lotti/features/goals/service/goal_setup_questions.dart';
import 'package:lotti/features/goals/service/goal_setup_service.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/goals/ui/pages/goal_setup_page.dart';
import 'package:lotti/features/habits/state/habit_editor_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/agents/test_data/ai_config_factories.dart';
import '../../features/agents/test_data/entity_factories.dart';
import '../../features/agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../features/daily_os_next/screenshot_harness.dart';
import '../../features/goals/helpers/goal_habit_fixtures.dart';
import '../../features/goals/helpers/goal_setup_fixtures.dart';
import '../../features/goals/helpers/goal_task_fixtures.dart';
import '../../helpers/fallbacks.dart';
import '../../helpers/live_eval_provider.dart';
import '../../helpers/real_journal_persistence.dart';
import '../../mocks/mocks.dart';
import '../../test_data/test_data.dart';
import '../../widget_test_utils.dart';

final _now = DateTime(2027, 1, 1, 10);
final bool _live = Platform.environment['GOAL_SETUP_EVAL_LIVE'] == '1';
final String _modelId =
    Platform.environment['GOAL_SETUP_EVAL_MODEL'] ?? 'mistral-large-4-0';

/// Which run of a live model this is, so that repeats keep their own traces.
final String _run = Platform.environment['GOAL_SETUP_EVAL_RUN'] ?? '1';

typedef _Scenario = ({
  /// What the user says, answer by answer.
  List<String> answers,

  /// The questions between them, when the model is scripted.
  List<String> questions,

  /// The model's proposal, when it is scripted.
  Map<String, Object?> proposal,

  /// The measurables ticked in the picker.
  Set<String> picked,
});

/// What is on the device before the setup: two habits a proposal comes close
/// to, and two that must never be sent.
final List<HabitDefinition> _habits = [
  goalTestHabit('walk', 'Walk'),
  goalTestHabit('sweets', 'No sweets'),
  goalTestHabit('therapy', 'Walk to therapy', private: true),
  goalTestHabit('tablet', 'Vitamin D tablet', isMedicine: true),
];

final List<MeasurableDataType> _measurables = [
  for (final (id, name, unit) in [
    ('press-ups', 'Press-ups', 'reps'),
    ('water', 'Water', 'ml'),
    ('wine', 'Glasses of wine', 'glasses'),
    ('mood', 'Low mood', 'points'),
  ])
    measurableWater.copyWith(id: id, displayName: name, unitName: unit),
];

final Map<String, _Scenario> _scenarios = {
  'sugar': (
    answers: [
      'I want to cut out sugar this year. No sweets or sugary drinks from Monday to Friday.',
      'When the craving comes in the afternoon I eat an apple.',
    ],
    questions: ['What will you do when the craving comes?'],
    proposal: {
      'goal_title': 'Cut out sugar this year',
      'about': 'I want to cut out sugar this year.',
      'habits': [
        {
          'title': 'No sugary food or drinks',
          'timesPerWeek': 5,
          'countQuote': 'from Monday to Friday',
          'searchWords': ['sweets', 'no sweets', 'sugar free'],
        },
      ],
      'measurements': <Object>[],
      'not_included': <Object>[],
      'changes_medicine': false,
      'promise_when': 'When the craving comes in the afternoon',
      'promise_then': 'I eat an apple',
    },
    picked: {},
  ),
  'walks': (
    answers: [
      'I want to walk more. A morning walk on five days a week and an evening walk on three days a week.',
      'I already did the morning walk on Monday, Tuesday and Wednesday.',
    ],
    questions: ['On which recent days did you already walk?'],
    proposal: {
      'goal_title': 'Walk more',
      'about': 'I want to walk more.',
      'habits': [
        {
          'title': 'Morning walk',
          'timesPerWeek': 5,
          'countQuote': 'A morning walk on five days a week',
          'searchWords': ['walk', 'morning walk'],
          'doneDays': ['2026-12-28', '2026-12-29', '2026-12-30'],
          'doneQuote':
              'I already did the morning walk on Monday, Tuesday and Wednesday',
        },
        {
          'title': 'Evening walk',
          'timesPerWeek': 3,
          'countQuote': 'an evening walk on three days a week',
          'searchWords': ['walk', 'evening walk'],
        },
      ],
      'measurements': <Object>[],
      'not_included': <Object>[],
      'changes_medicine': false,
    },
    picked: {},
  ),
  'floss': (
    answers: [
      'My dentist told me off. I want healthy gums, so I want to floss five times a week.',
      'Usually I am too tired in the evening.',
    ],
    questions: ['What usually gets in the way?'],
    proposal: {
      'goal_title': 'Healthy gums',
      'about': 'My dentist told me off. I want healthy gums.',
      'habits': [
        {
          'title': 'Floss',
          'timesPerWeek': 5,
          'countQuote': 'floss five times a week',
          'searchWords': ['floss', 'dental floss'],
        },
      ],
      'measurements': <Object>[],
      'not_included': ['Usually I am too tired in the evening'],
      'changes_medicine': false,
    },
    picked: {},
  ),
  'pushups': _pushUps(picked: {}),
  'pushups_picked': _pushUps(picked: {'press-ups'}),
};

_Scenario _pushUps({required Set<String> picked}) => (
  answers: [
    'I want to get fitter. 30 push-ups every day, and I want to see the number go up.',
    'I have not started yet.',
  ],
  questions: ['Are you doing push-ups already?'],
  proposal: {
    'goal_title': 'Get fitter',
    'about': 'I want to get fitter.',
    'habits': [
      {
        'title': 'Push-ups',
        'timesPerWeek': 7,
        'countQuote': '30 push-ups every day',
        'searchWords': ['push-ups', 'pushups'],
        if (picked.isNotEmpty) 'measurable': 'Press-ups',
      },
    ],
    'measurements': <Object>[],
    'not_included': ['30 push-ups', 'I want to see the number go up'],
    'changes_medicine': false,
  },
  picked: picked,
);

/// One scenario played to its proposal and accepted as it stood.
typedef _Played = ({
  List<GoalSetupState> asked,
  GoalSetupState end,
  Map<String, Object?> trace,
});

/// [call], with what it threw kept beside the request it was for: the
/// controller only logs it.
Future<T> _recorded<T>(
  List<Map<String, Object?>> sent,
  Future<T> Function() call,
) async {
  try {
    return await call();
  } on Object catch (error) {
    sent.last['error'] = '$error';
    rethrow;
  }
}

Future<_Played> _play(String name, _Scenario scenario) async {
  final store = RealJournalPersistence();
  await store.setUp();
  final agents = MockAgentRepository();
  when(
    () => agents.getEntity(any()),
  ).thenAnswer((_) async => makeTestIdentity(agentId: 'goal'));
  final habits = GoalHabitProposalService(
    journalDb: store.journalDb,
    persistence: store.persistenceLogic,
    revisions: MockGoalSpecRevisionService(),
    completions: GoalHabitCompletionService(
      agentRepository: agents,
      journalDb: store.journalDb,
      persistenceLogic: store.persistenceLogic,
      orchestrator: MockWakeOrchestrator(),
    ),
  );
  for (final habit in _habits) {
    await store.journalDb.upsertHabitDefinition(habit);
  }
  for (var ago = 2; ago < 24; ago += 2) {
    final day = DateTime(_now.year, _now.month, _now.day - ago, 9);
    await store.persistenceLogic.createHabitCompletionEntry(
      data: HabitCompletionData(
        habitId: 'walk',
        dateFrom: day,
        dateTo: day,
        completionType: HabitCompletionType.success,
      ),
      habitDefinition: null,
    );
  }

  final inference = MockCloudInferenceRepository();
  final provider = _live
      ? liveEvalProvider(
          'GOAL_SETUP_EVAL',
          defaultType: InferenceProviderType.mistral,
        )
      : testInferenceProvider();
  final profile = ResolvedProfile(
    thinkingModelId: _modelId,
    thinkingProvider: provider,
  );
  final sent = <Map<String, Object?>>[];
  final questions = [...scenario.questions];
  final container = ProviderContainer(
    overrides: [
      domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      goalHabitProposalServiceProvider.overrideWithValue(habits),
      goalSetupAskerProvider.overrideWith(
        (ref) => (input, languageCode) async {
          sent.add({
            'call': 'question',
            'prompt': goalSetupPrompt(input, _now),
          });
          if (!_live) {
            stubGoalSetupToolCall(inference, goalSetupQuestionToolName, {
              'enough': questions.isEmpty,
              'question': questions.isEmpty ? '' : questions.removeAt(0),
            });
          }
          return _recorded(
            sent,
            () => askGoalSetupQuestion(
              repository: _live
                  ? ref.read(cloudInferenceRepositoryProvider)
                  : inference,
              profile: profile,
              input: input,
              languageCode: languageCode,
              today: _now,
            ),
          );
        },
      ),
      goalSetupWriterProvider.overrideWith(
        (ref) => (input, languageCode) async {
          sent.add({
            'call': 'proposal',
            'prompt': goalSetupPrompt(input, _now),
          });
          if (!_live) {
            stubGoalSetupToolCall(
              inference,
              goalSetupToolName,
              scenario.proposal,
            );
          }
          return _recorded(
            sent,
            () => writeGoalSetup(
              repository: _live
                  ? ref.read(cloudInferenceRepositoryProvider)
                  : inference,
              profile: profile,
              input: input,
              languageCode: languageCode,
              today: _now,
            ),
          );
        },
      ),
    ],
  );
  final asked = <GoalSetupState>[];
  final watch = Stopwatch()..start();
  final (
    end,
    matches,
    accepted,
    bothLinked,
  ) = await withClock(Clock.fixed(_now), () async {
    container.listen(goalSetupControllerProvider, (_, _) {});
    // Held as the app's agent workflows hold it. The setup only reads it, and
    // once nothing listens its HTTP client is closed mid-request.
    if (_live) container.listen(cloudInferenceRepositoryProvider, (_, _) {});
    final controller = container.read(goalSetupControllerProvider.notifier)
      ..showMeasurables([
        for (final measurable in _measurables)
          if (scenario.picked.contains(measurable.id))
            (
              id: measurable.id,
              name: measurable.displayName,
              unit: measurable.unitName,
            ),
      ]);
    GoalSetupState now() => container.read(goalSetupControllerProvider);
    for (final answer in scenario.answers) {
      if (now().step != GoalSetupStep.asking) break;
      asked.add(now());
      await controller.answer(answer, languageCode: 'en');
    }
    if (now().step == GoalSetupStep.asking) {
      asked.add(now());
      await controller.finish('', languageCode: 'en');
    }
    final proposal = now().proposal;
    if (proposal == null) return (now(), null, null, null);
    final matches = [
      for (final habit in proposal.habits)
        [
          for (final match in await habits.matches(
            habit.title,
            searchWords: habit.searchWords,
          ))
            '${match.habit.name} (${match.sameName ? 'same name' : 'partial'}, ${match.doneLately} of $goalHabitRecentDays days)',
        ],
    ];
    // What the sheet offers for both walks: the one "Walk" they already have.
    final bothLinked = name == 'walks' && !_live
        ? await _accept(
            store,
            habits,
            proposal.copyWith(
              habits: [
                for (final habit in proposal.habits) habit.linkedTo('walk'),
              ],
            ),
          )
        : null;
    return (
      now(),
      matches,
      await _accept(store, habits, proposal),
      bothLinked,
    );
  });
  watch.stop();
  final trace = <String, Object?>{
    'scenario': name,
    'model': _live ? _modelId : 'scripted',
    'seconds': _live ? watch.elapsed.inSeconds : null,
    'step': end.step.name,
    'conversation': [
      for (final turn in end.turns)
        {'coach': turn.question, 'user': turn.answer},
    ],
    'sent': sent,
    if (end.proposal case final proposal?) ...{
      'title': proposal.title,
      'about': proposal.about,
      'habits': [
        for (final (index, habit) in proposal.habits.indexed)
          {
            ...habit.toArgs(),
            'suggested': habit.suggested,
            'device_matches': matches?[index],
          },
      ],
      'promise': '${proposal.promiseWhen} / ${proposal.promiseThen}',
      'next_step': proposal.nextStep,
      'only_remembered': proposal.notIncluded,
      'accepted': accepted,
      'accepted_with_both_linked_to_walk': ?bothLinked,
    },
  };
  container.dispose();
  await store.tearDown();
  return (asked: asked, end: end, trace: trace);
}

/// Accepts [proposal] through the service the app uses and answers what is
/// stored afterwards.
Future<Map<String, Object?>> _accept(
  RealJournalPersistence store,
  GoalHabitProposalService habits,
  GoalSetupProposal proposal,
) async {
  final agentId = GoalSetupService.goalIdOf('session');
  final agents = MockAgentService();
  final goalAgents = MockGoalAgentService();
  final goals = MockGoalRepository();
  final goalTasks = MockGoalTaskRepository();
  final nextSteps = MockGoalNextStepService();
  final promises = MockGoalPromiseService();
  final knowledge = MockAgentKnowledgeService();
  GoalCriterion? criterion;
  when(() => agents.getAgent(any())).thenAnswer((_) async => null);
  when(
    () => goalAgents.createGoalAgent(
      title: any(named: 'title'),
      statement: any(named: 'statement'),
      criteria: any(named: 'criteria'),
      agentId: any(named: 'agentId'),
      checkInsAreSubstance: any(named: 'checkInsAreSubstance'),
    ),
  ).thenAnswer((call) async {
    criterion = call.namedArguments[#criteria] as GoalCriterion;
    return makeTestIdentity(agentId: agentId);
  });
  when(() => goals.goalIdForAgent(any())).thenReturn('goal-row');
  when(
    () => goals.getGoalForAgent(any()),
  ).thenAnswer((_) async => goalTestEntry('goal-row'));
  when(() => goals.charterEntries(any())).thenAnswer((_) async => []);
  when(
    () => goals.createCharterEntry(
      agentId: any(named: 'agentId'),
      text: any(named: 'text'),
    ),
  ).thenAnswer((_) async => testTextEntry);
  when(() => promises.promiseOf(any())).thenAnswer((_) async => null);
  when(
    () => promises.save(
      agentId: any(named: 'agentId'),
      when: any(named: 'when'),
      then: any(named: 'then'),
      id: any(named: 'id'),
    ),
  ).thenAnswer((_) async => habitFlossing);
  when(() => goalTasks.tasksOf(any())).thenAnswer((_) async => []);
  when(
    () => goalTasks.link(
      goalId: any(named: 'goalId'),
      taskId: any(named: 'taskId'),
    ),
  ).thenAnswer((_) async => true);
  when(
    () => nextSteps.add(
      agentId: any(named: 'agentId'),
      title: any(named: 'title'),
      due: any(named: 'due'),
      uuidV5Input: any(named: 'uuidV5Input'),
    ),
  ).thenAnswer((_) async => goalTestTask('step'));
  when(() => knowledge.allFor(any())).thenAnswer((_) async => []);
  when(
    () => knowledge.propose(
      agentId: any(named: 'agentId'),
      key: any(named: 'key'),
      hook: any(named: 'hook'),
      statement: any(named: 'statement'),
      source: any(named: 'source'),
      userConfirmed: any(named: 'userConfirmed'),
    ),
  ).thenAnswer((_) async => _kept('written'));
  await GoalSetupService(
    agents: agents,
    goalAgents: goalAgents,
    goals: goals,
    mirror: null,
    goalTasks: goalTasks,
    nextSteps: nextSteps,
    promises: promises,
    habits: habits,
    knowledge: knowledge,
  ).accept(sessionId: 'session', proposal: proposal, languageCode: 'en');
  final stored = await store.journalDb.getAllHabitDefinitionsAllPrivate();
  return {
    'habits_on_device': [for (final habit in stored) habit.name],
    'goal_counts': jsonDecode(jsonEncode(criterion?.toJson())),
    'days_marked': {
      for (final habit in stored)
        if (!_habits.any((had) => had.id == habit.id))
          habit.name: [
            for (final entry
                in await store.journalDb
                    .getHabitCompletionsByHabitIdIncludingPrivate(
                      habitId: habit.id,
                      rangeStart: DateTime(2026, 10),
                      rangeEnd: DateTime(2027, 2),
                    ))
              goalDayKey(entry.meta.dateFrom),
          ],
    },
  };
}

PlannerKnowledgeEntity _kept(String key) => AgentDomainEntity.plannerKnowledge(
  id: key,
  agentId: 'goal',
  key: key,
  hook: 'hook',
  statementText: 'statement',
  source: KnowledgeSource.userStated,
  status: KnowledgeStatus.confirmed,
  createdAt: _now,
  updatedAt: _now,
  vectorClock: null,
) as PlannerKnowledgeEntity;

Future<void> _show(
  WidgetTester tester,
  GoalSetupState state,
  String name, {
  Finder? open,
}) async {
  applyScreenshotDevice(tester, proDevice);
  final settings = MockSettingsDb();
  when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: makeTestableWidgetNoScroll(
        const GoalSetupPage(),
        theme: DesignSystemTheme.dark(),
        mediaQueryData: MediaQueryData(size: proDevice.size),
        overrides: [
          goalSetupControllerProvider.overrideWith(() => FixedGoalSetup(state)),
          goalSetupProfileProvider.overrideWith(
            (ref) async => ResolvedProfile(
              thinkingModelId: 'model',
              thinkingProvider: testInferenceProvider(
                name: 'Mistral',
                inferenceProviderType: InferenceProviderType.mistral,
              ),
            ),
          ),
          settingsDbProvider.overrideWithValue(settings),
          measurableDataTypesStreamProvider.overrideWith(
            (ref) => Stream.value(_measurables),
          ),
          workoutTypesProvider.overrideWith((ref) async => const []),
          goalHabitMatchesProvider.overrideWith(
            (ref, asked) async => [
              for (final match in matchGoalHabits(
                title: asked.title,
                searchWords: asked.searchWords.split('\n'),
                habits: _habits.where((habit) => !habit.private),
              ))
                GoalHabitMatch(
                  habit: match.habit,
                  sameName: match.sameName,
                  doneLately: match.habit.id == 'walk' ? 11 : 0,
                ),
            ],
          ),
          chatRecorderControllerProvider.overrideWith(
            TranscriptEmittingController.new,
          ),
          configFlagProvider.overrideWith((ref, _) => Stream.value(false)),
        ],
      ),
    ),
  );
  await settleFrames(tester, 30);
  if (open != null) {
    await tester.tap(open);
    await settleFrames(tester, 30);
  }
  await captureScreenshot(tester, name, subdir: 'playthrough');
}

void main() {
  if (!screenshotCaptureEnabled) {
    test('goal setup playthrough (opt-in)', () {}, skip: 'opt-in');
    return;
  }

  final played = <String, _Played>{};

  setUpAll(() async {
    registerAllFallbackValues();
    registerFallbackValue(const GoalHabitProposal(title: 'Habit'));
    registerFallbackValue(KnowledgeSource.userStated);
    await loadScreenshotFonts();
  });

  for (final MapEntry(key: name, value: scenario) in _scenarios.entries) {
    test('$name: plays to an accepted goal', () async {
      if (_live) HttpOverrides.global = null;
      final result = played[name] = await _play(name, scenario);
      final kind = _live ? 'live_${_modelId}_$_run' : 'scripted';
      File(
        '${Platform.environment['LOTTI_SCREENSHOT_DIR']}/'
        'trace_${name}_$kind.json',
      ).writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(result.trace),
      );
      expect(result.end.step, GoalSetupStep.proposal);
      final sent = jsonEncode(result.trace['sent']);
      for (final secret in [
        'therapy',
        'Vitamin',
        'Glasses of wine',
        'Low mood',
        if (scenario.picked.isEmpty) 'Press-ups',
      ]) {
        expect(sent, isNot(contains(secret)), reason: 'sent to the model');
      }
    }, timeout: const Timeout(Duration(minutes: 3)));

    if (_live) continue;
    testWidgets(
      '$name: screens',
      (tester) => withClock(Clock.fixed(_now), () async {
        final result = played[name]!;
        for (final (index, state) in result.asked.indexed) {
          await tester.pumpWidget(const SizedBox.shrink());
          await _show(tester, state, 'now_${name}_question_${index + 1}');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await _show(tester, result.end, 'now_${name}_proposal');
        await tester.pumpWidget(const SizedBox.shrink());
        await _show(
          tester,
          result.end,
          'now_${name}_habit_sheet',
          open: find.byKey(const ValueKey('goal-setup-part-habit-0')),
        );
        if (name == 'pushups') {
          await tester.pumpWidget(const SizedBox.shrink());
          await _show(
            tester,
            result.asked.first,
            'now_${name}_measurable_picker',
            open: find.byKey(const ValueKey('goal-setup-measurables')),
          );
        }
      }),
    );
  }
}
