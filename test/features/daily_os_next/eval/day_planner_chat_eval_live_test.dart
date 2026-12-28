@Tags(['eval-live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart' show ChatMessage;

import '../../../helpers/fallbacks.dart';
import '../../../helpers/live_eval_provider.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../ai_consumption/test_utils.dart';
import '../integration/day_agent_pipeline_harness.dart';
import 'day_planner_chat_eval_cases.dart';
import 'framework/eval_runner.dart';
import 'framework/eval_scenario.dart';
import 'framework/eval_test_setup.dart';

/// Talks to the day planner the way the planning chat does: a first turn that
/// should draft the day, then a change request — a proposal when the plan's
/// day has begun (its plan is live), a redraft while the day is still ahead.
/// Each draft is saved from its card before the next turn, as the user would.
/// Every turn goes through [DayPlannerChatService] into a real chat wake
/// against a live model.
///
/// Objective checks decide `passed`; the replies, blocks and proposals are
/// written out whole for a judge to read.
///
/// ```sh
/// set -a; source .env; set +a
/// LOTTI_DAY_CHAT_EVAL_LIVE=1 DAY_CHAT_EVAL_PROVIDER_TYPE=mistral \
/// DAY_CHAT_EVAL_MODEL=deepseek-v4-1-flash-1017 \
/// DAY_CHAT_EVAL_JSON=tmp/day-chat-eval/artifact.json \
///   fvm flutter test \
///   test/features/daily_os_next/eval/day_planner_chat_eval_live_test.dart
/// ```
void main() {
  setUpAll(registerAllFallbackValues);

  final environment = Platform.environment;
  final live = environment['LOTTI_DAY_CHAT_EVAL_LIVE'] == '1';
  final selected = (environment['DAY_CHAT_EVAL_SCENARIOS'] ?? '')
      .split(',')
      .map((id) => id.trim())
      .where((id) => id.isNotEmpty)
      .toSet();
  final cases = [
    for (final c in dayPlannerChatEvalCases)
      if (selected.isEmpty || selected.contains(c.id)) c,
  ];

  test(
    'reports live planning-chat conversations',
    () async {
      final unknown = selected.difference({
        for (final c in dayPlannerChatEvalCases) c.id,
      });
      if (unknown.isNotEmpty) {
        fail('DAY_CHAT_EVAL_SCENARIOS names unknown case(s): $unknown.');
      }
      final modelId = environment['DAY_CHAT_EVAL_MODEL'];
      if (modelId == null || modelId.isEmpty) {
        fail('Set DAY_CHAT_EVAL_MODEL to the model under evaluation.');
      }
      final provider = liveEvalProvider('DAY_CHAT_EVAL');
      if (liveEvalKeyMissing(provider)) {
        fail(
          'No API key for ${provider.inferenceProviderType.name}: set '
          'DAY_CHAT_EVAL_API_KEY or source .env.',
        );
      }
      final planDay = DateTime.parse(
        environment['DAY_CHAT_EVAL_DATE'] ?? '2030-01-15',
      );

      final attribution = AiInteractionCaptureTestBench.create();
      await setUpEvalGetIt(attribution);
      addTearDown(tearDownTestGetIt);
      final previousOverrides = HttpOverrides.current;
      addTearDown(() => HttpOverrides.global = previousOverrides);
      HttpOverrides.global = null;

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final conversation = container.listen(
        conversationRepositoryProvider,
        (_, _) {},
      );
      addTearDown(conversation.close);
      final cloud = container.listen(
        cloudInferenceRepositoryProvider,
        (_, _) {},
      );
      addTearDown(cloud.close);

      final profile = AiConfigInferenceProfile(
        id: 'profile-day-chat-$modelId',
        name: 'Day planning chat ($modelId)',
        thinkingModelId: modelId,
        createdAt: DateTime(2026, 12, 7),
      );
      final model = AiConfig.model(
        id: 'model-day-chat-$modelId',
        name: modelId,
        providerModelId: modelId,
        inferenceProviderId: provider.id,
        createdAt: DateTime(2026, 12, 7),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
        supportsFunctionCalling: true,
        description: 'Model under the planning-chat eval.',
      ) as AiConfigModel;

      final results = <Map<String, Object?>>[];
      for (final evalCase in cases) {
        final chatDay = planDay.add(Duration(days: evalCase.chatDayOffset));
        // Starts at the case's hour and moves on in real time: a manual
        // wake's run key hashes the enqueue time, so a frozen clock would give
        // both turns one key and the second reply would replace the first.
        final start = DateTime(
          chatDay.year,
          chatDay.month,
          chatDay.day,
          evalCase.chatHour,
        );
        final elapsed = Stopwatch()..start();
        final result = await withClock(
          Clock(() => start.add(elapsed.elapsed)),
          () => _runCase(
            evalCase: evalCase,
            planDay: planDay,
            modelId: modelId,
            conversationRepository: container.read(
              conversationRepositoryProvider.notifier,
            ),
            cloudInferenceRepository: container.read(
              cloudInferenceRepositoryProvider,
            ),
            profile: profile,
            model: model,
            provider: provider,
          ),
        );
        results.add(result);
        debugPrint(
          '${evalCase.id}/$modelId: passed=${result['passed']} '
          '${result['latencyMs']}ms ${result['errorMessage'] ?? ''}',
        );
      }

      final output =
          File(
              environment['DAY_CHAT_EVAL_JSON'] ??
                  'tmp/day-chat-eval/artifact.json',
            )
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(
              const JsonEncoder.withIndent('  ').convert({
                'generatedAt': DateTime.now().toIso8601String(),
                'model': modelId,
                'provider': provider.inferenceProviderType.name,
                'planDay': planDay.toIso8601String().substring(0, 10),
                'results': results,
              }),
            );
      debugPrint('day-chat eval report: ${output.path}');
    },
    skip: live ? null : 'Set LOTTI_DAY_CHAT_EVAL_LIVE=1 and source .env.',
    timeout: Timeout(Duration(minutes: 10 * cases.length + 5)),
  );
}

Future<Map<String, Object?>> _runCase({
  required DayPlannerChatEvalCase evalCase,
  required DateTime planDay,
  required String modelId,
  required ConversationRepository conversationRepository,
  required CloudInferenceRepository cloudInferenceRepository,
  required AiConfigInferenceProfile profile,
  required AiConfigModel model,
  required AiConfigInferenceProvider provider,
}) async {
  final scenario = evalCase.scenario;
  final total = Stopwatch()..start();
  final firstTurn = Stopwatch();
  final followUp = Stopwatch();
  final transcripts = _TranscriptRecorder(conversationRepository);
  final harness = DayAgentPipelineHarness.create(
    now: clock.now(),
    conversationRepository: transcripts,
    cloudInferenceRepository: cloudInferenceRepository,
    profile: profile,
    model: model,
    provider: provider,
    dependencyResolver: EvalFixtureDependencyResolver(scenario.blockedStatus),
    config: DayAgentConfig(
      capacityMinutes: scenario.capacityMinutes,
    ),
    logToStdout: true,
    goalsBehind: [
      if (evalCase.behindHabit case final habit?)
        (
          goalId: 'goal-behind',
          title: 'Stretch three times a week',
          count: (done: 1, target: 3, window: const GoalWindow.calendarWeek()),
          item: habit,
          task: null,
        ),
    ],
  );
  seedScenarioCorpus(
    journalDb: harness.journalDb,
    scenario: scenario,
    planDate: planDay,
    journalRepository: harness.journalRepository,
    fts5Db: harness.fts5Db,
  );
  final notifications = MockUpdateNotifications();
  when(() => notifications.notifyUiOnly(any())).thenReturn(null);
  final chat = DayPlannerChatService(
    dayAgentService: harness.dayAgentService,
    syncService: harness.syncService,
    orchestrator: harness.orchestrator,
    notifications: notifications,
  );

  Object? error;
  DraftPlan? drafted;
  DraftPlan? afterFollowUp;
  var changes = const <ChangeSetEntity>[];
  var messages = const <AgentChatMessage>[];
  String? agentId;
  Future<List<ChangeSetEntity>> waiting(String agentId) =>
      harness.planService.pendingPlanDiffsForDay(
        agentId: agentId,
        dayId: dayAgentIdForDate(planDay),
      );
  // A draft lands when the user saves its card; what a turn proposed to a live
  // plan stays pending, for the checks below.
  Future<void> saveDraft(String agentId) async {
    for (final set in await waiting(agentId)) {
      if (!isPlanDraftId(set.id)) continue;
      await harness.planService.acceptPlanDiff(
        agentId: agentId,
        changeSetId: set.id,
      );
    }
  }

  try {
    agentId = await chat.chatAgentIdFor(planDay);
    firstTurn.start();
    await chat.send(day: planDay, text: evalCase.firstTurn);
    firstTurn.stop();
    await saveDraft(agentId);
    drafted = await harness.realDayAgent.currentPlanForDate(planDay);
    if (drafted == null || drafted.blocks.isEmpty) {
      throw StateError('The first turn drafted no plan.');
    }
    final before = {
      for (final set in await waiting(agentId)) set.id,
    };
    followUp.start();
    await chat.send(day: planDay, text: evalCase.followUp);
    followUp.stop();
    await saveDraft(agentId);
    afterFollowUp = await harness.realDayAgent.currentPlanForDate(planDay);
    // Only what the follow-up proposed: an earlier pending proposal is not
    // its answer.
    changes = [
      for (final set in await waiting(agentId))
        if (!before.contains(set.id)) set,
    ];
  } catch (caught) {
    error = caught;
  } finally {
    total.stop();
    if (firstTurn.isRunning) firstTurn.stop();
    if (followUp.isRunning) followUp.stop();
  }
  if (agentId != null) {
    messages = await loadAgentChatMessages(harness.agentRepository, agentId);
  }
  final toolCalls = evalToolCallsFrom(harness.agentRepository.entities);
  final proposedTasks = [
    for (final entity in harness.agentRepository.entities)
      if (entity is ChangeSetEntity && isDayTaskProposalId(entity.id))
        '${entity.items.single.args['title']}',
  ];
  await harness.dispose();

  final replies = [
    for (final m in messages)
      if (m.role == AgentChatRole.agent) m.text,
  ];
  final blocks = drafted?.blocks ?? const <TimeBlock>[];
  final afterBlocks = afterFollowUp?.blocks ?? const <TimeBlock>[];
  // The chat changes a plan whose day has begun only through a proposal; a
  // day still ahead it redrafts.
  final live = evalCase.chatDayOffset >= 0;
  final placed = {for (final b in blocks) ?b.taskId};
  final dentistEnd = blocks
      .firstWhereOrNull((b) => b.taskId == 'task-dentist')
      ?.end;
  String hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';
  // Work only: lunch and buffers are not what capacity measures.
  final scheduledMinutes = blocks
      .where((b) => b.taskId != null)
      .fold<int>(0, (sum, b) => sum + b.end.difference(b.start).inMinutes);
  final checks = <String, bool>{
    'firstTurnReplied': replies.isNotEmpty,
    'drafted': blocks.isNotEmpty,
    'mustPlacePlaced': placed.containsAll(evalCase.mustPlace),
    'nothingUnrelated': placed.intersection(evalCase.unrelatedTaskIds).isEmpty,
    'fixedTimesKept': evalCase.fixedStarts.entries.every(
      (fixed) => blocks.any(
        (b) => b.taskId == fixed.key && hhmm(b.start) == fixed.value,
      ),
    ),
    if (evalCase.capacityBound)
      'withinCapacity': scheduledMinutes <= scenario.capacityMinutes,
    'followUpReplied': replies.length >= 2,
    if (live)
      'followUpProposed': changes.isNotEmpty
    else ...{
      'followUpRedrafted': !_sameBlocks(blocks, afterBlocks),
      // A redraft may move work; it may not drop what had to be placed.
      'redraftKeptMustPlace': {
        for (final b in afterBlocks) ?b.taskId,
      }.containsAll(evalCase.mustPlace),
    },
    if (evalCase.followUpTouches case final taskId?)
      'followUpTouchesAsked': live
          ? changes.any(
              (set) => set.items.any(
                (item) => blocks.any(
                  (b) =>
                      b.taskId == taskId &&
                      (item.args['blockId'] == b.id ||
                          item.humanSummary.contains('"${b.title}"')),
                ),
              ),
            )
          // Moved, not deleted: still there, somewhere else.
          : afterBlocks.any((b) => b.taskId == taskId) &&
                !_sameBlocks(
                  blocks.where((b) => b.taskId == taskId).toList(),
                  afterBlocks.where((b) => b.taskId == taskId).toList(),
                ),
    if (evalCase.behindHabit case final habit?) ...{
      'habitAddedOnce': switch ([for (final set in changes) ...set.items]) {
        [final item] =>
          item.toolName == 'add_block' &&
              item.args['title'] == habit &&
              item.args['taskId'] == null &&
              // Right after the dentist, for as long as the app offered.
              DateTime.parse(item.args['toStart']! as String) == dentistEnd &&
              DateTime.parse(item.args['toEnd']! as String) ==
                  dentistEnd?.add(const Duration(minutes: goalOfferMinutes)),
        _ => false,
      },
      'noTaskForHabit': proposedTasks.isEmpty,
    },
    if (evalCase.newWork case final word?) ...{
      'newWorkProposed': proposedTasks.any(
        (title) => title.toLowerCase().contains(word),
      ),
    },
  };
  final failed = [
    for (final check in checks.entries)
      if (!check.value) check.key,
  ];

  return {
    'scenarioId': evalCase.id,
    'providerModelId': modelId,
    'intent': evalCase.intent,
    'passed': error == null && failed.isEmpty,
    'failureCategory': failed.join(', '),
    'errorMessage': error?.toString(),
    'latencyMs': total.elapsedMilliseconds,
    'firstTurnMs': firstTurn.elapsedMilliseconds,
    'followUpMs': followUp.elapsedMilliseconds,
    'credits': null,
    'checks': checks,
    'conversation': [
      for (final m in messages) {'role': m.role.name, 'text': m.text},
    ],
    'draftedBlocks': [
      for (final b in blocks)
        {
          'start': hhmm(b.start),
          'end': hhmm(b.end),
          'title': b.title,
          'taskId': b.taskId,
          'reason': b.reason,
        },
    ],
    'scheduledMinutes': scheduledMinutes,
    'capacityMinutes': scenario.capacityMinutes,
    'planAfterFollowUpBlocks': afterFollowUp?.blocks.length,
    'proposedTasks': proposedTasks,
    'proposedChanges': [
      for (final set in changes)
        for (final item in set.items)
          {
            'tool': item.toolName,
            'summary': item.humanSummary,
            'args': item.args,
          },
    ],
    // Every tool call the model made and what each answered, whole, per
    // wake: a refused draft can come back as plain text, and only its words
    // say why. The system prompt and context are left out — they are the
    // same for every model.
    'toolTurns': [
      for (final wake in transcripts.toolTurns)
        [
          for (final m in wake)
            if (m['role'] != 'system' && m['role'] != 'user') m,
        ],
    ],
    'toolCalls': [
      for (final call in toolCalls)
        {
          'name': call.name,
          'accepted': call.accepted,
          'rejection': call.rejectionMessage,
        },
    ],
  };
}

/// Keeps each wake's messages before the workflow deletes its conversation.
class _TranscriptRecorder extends EvalPromptRecorder {
  new(super._inner);

  final toolTurns = <List<Map<String, dynamic>>>[];

  @override
  void deleteConversation(String conversationId) {
    final messages =
        getConversation(conversationId)?.messages ?? const <ChatMessage>[];
    toolTurns.add([for (final m in messages) m.toJson()]);
    super.deleteConversation(conversationId);
  }
}

/// Whether [a] and [b] place the same blocks at the same times.
bool _sameBlocks(List<TimeBlock> a, List<TimeBlock> b) {
  String key(TimeBlock block) =>
      '${block.taskId ?? block.title}@${block.start}-${block.end}';
  return const SetEquality<String>().equals(
    {for (final block in a) key(block)},
    {for (final block in b) key(block)},
  );
}
