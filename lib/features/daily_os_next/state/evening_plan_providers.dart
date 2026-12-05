import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/agents/tools/evening_plan_turn_tool.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_service.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/l10n/device_messages.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:openai_dart/openai_dart.dart';

/// The UI token of an evening-plan write: the record or one of its banners.
/// The writes go through the sync service, which notifies nothing itself.
const eveningPlanNotification = 'EVENING_PLAN';

/// One model call of a planning turn, on the Daily OS planner's own model:
/// a single pinned tool call with thinking turned down, since a turn has to
/// answer in about three seconds. The call is billed to the planner under
/// the session's id as its run key, so the chat can show its running total
/// (`agentRunConsumptionTotalsProvider`).
final eveningPlanTurnGeneratorProvider = Provider<EveningPlanTurnGenerator>(
  (ref) => ({required prompt, required sessionId}) async {
    final profile = await ref.read(dayAgentProfileProvider.future);
    if (profile == null) throw const EveningPlanUnavailableException();
    final answer = await ref
        .read(cloudInferenceRepositoryProvider)
        .generateToolCalls(
          prompt: prompt,
          systemMessage: eveningPlanTurnSystemMessage,
          model: profile.thinkingModelId,
          provider: profile.thinkingProvider,
          temperature: 0.2,
          maxCompletionTokens: eveningPlanTurnMaxTokens,
          geminiThinkingMode: GeminiThinkingMode.minimal,
          reasoningEffort: ReasoningEffort.minimal,
          tools: const [eveningPlanTurnTool],
          toolChoice: eveningPlanTurnToolChoiceFor(profile.thinkingModelId),
          attribution: OneShotGenerationAttribution(
            workType: AiWorkType.textGeneration,
            automationId: 'automation:daily-os-evening-plan',
            automationDisplayName: 'Daily OS evening plan',
            interactionContext: AiCapturedContext(
              agentId: dailyOsPlannerAgentId,
              wakeRunKey: sessionId,
              threadId: sessionId,
            ),
          ),
        );
    return answer.toolCalls;
  },
  name: 'eveningPlanTurnGeneratorProvider',
);

/// The planning goal and the banners of the evening plan.
final eveningPlanPromptsProvider = Provider<EveningPlanPrompts>(
  (ref) => EveningPlanPrompts(
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    journalDb: ref.watch(journalDbProvider),
    persistenceLogic: ref.read(persistenceLogicProvider),
    goalAgentService: ref.watch(goalAgentServiceProvider),
    habitCompletions: ref.watch(goalHabitCompletionServiceProvider),
    copy: () {
      final messages = deviceMessages();
      return (
        startHeadline: messages.dailyOsEveningPlanBannerStart,
        startCta: messages.dailyOsEveningPlanBannerStartCta,
        resumeHeadline: messages.dailyOsEveningPlanBannerResume,
        resumeCta: messages.dailyOsEveningPlanBannerResumeCta,
        morningHeadline: messages.dailyOsEveningPlanBannerMorning,
        morningCta: messages.dailyOsEveningPlanBannerMorningCta,
        goalTitle: messages.dailyOsEveningPlanGoalTitle,
        goalStatement: messages.dailyOsEveningPlanGoalStatement,
      );
    },
    onChanged: () => ref.read(updateNotificationsProvider).notifyUiOnly({
      eveningPlanNotification,
    }),
  ),
  name: 'eveningPlanPromptsProvider',
);

/// The backend of the evening planning chat.
final eveningPlanServiceProvider = Provider<EveningPlanService>(
  (ref) => EveningPlanService(
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    journalDb: ref.watch(journalDbProvider),
    persistenceLogic: ref.read(persistenceLogicProvider),
    shutdownService: ref.watch(dayAgentShutdownServiceProvider),
    generateTurn: ref.watch(eveningPlanTurnGeneratorProvider),
    newId: uuid.v1,
    goalSuggestions: () => eveningPlanGoalSuggestions(ref),
    onConfirmed: (plan) =>
        ref.read(eveningPlanPromptsProvider).onConfirmed(plan),
    onChanged: () => ref.read(updateNotificationsProvider).notifyUiOnly({
      eveningPlanNotification,
    }),
  ),
  name: 'eveningPlanServiceProvider',
);

/// The active goals that are behind, as optional chips — never the planning
/// goal itself, which the session is busy completing.
Future<List<EveningPlanItem>> eveningPlanGoalSuggestions(Ref ref) async {
  final goals = await ref.read(activeGoalAgentsProvider.future);
  final items = <EveningPlanItem>[];
  for (final goal in goals) {
    if (goal.agentId == eveningPlanningGoalAgentId) continue;
    final health = await ref.read(goalAgentHealthProvider(goal.agentId).future);
    final status = health.trackStatus;
    if (status != GoalTrackStatus.atRisk &&
        status != GoalTrackStatus.offTrack) {
      continue;
    }
    items.add(
      EveningPlanItem(
        id: 'goal:${goal.agentId}',
        title: health.spec?.title ?? goal.displayName,
        goalId: goal.agentId,
      ),
    );
  }
  return items;
}
