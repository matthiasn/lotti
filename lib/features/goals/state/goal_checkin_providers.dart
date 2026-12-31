import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/goals/logic/goal_timeline_projection.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/workflow/goal_question.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';

/// Whether the latest durable transcription attempt for `entryId` failed.
///
/// The live inference controller is intentionally short-lived. This lookup is
/// the restart-safe half of the timeline state: failed logical work retains
/// the audio entry as its intended output even though no transcript carrier
/// was produced.
final FutureProviderFamily<bool, String> goalAudioTranscriptionFailedProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, entryId) async {
      final attribution = await ref
          .watch(consumptionRepositoryProvider)
          .getLatestAttributionForArtifact(
            type: AiArtifactType.journalAudio,
            id: entryId,
          );
      return attribution?.workType == AiWorkType.audioTranscription &&
          attribution?.status == AiWorkStatus.failed;
    }, name: 'goalAudioTranscriptionFailedProvider');

/// The journal id of the goal coached by an agent, or null while the journal
/// stack is unavailable.
///
/// Derived, not looked up, so it resolves synchronously. Safe for READS — a
/// goal row that does not exist yet simply has no linked entries — but never
/// use it as a capture target: see [goalCaptureTargetProvider].
final ProviderFamily<String?, String> goalEntryIdProvider = Provider.autoDispose
    .family<String?, String>(
      (ref, agentId) =>
          ref.watch(goalRepositoryProvider)?.goalIdForAgent(agentId),
      name: 'goalEntryIdProvider',
    );

/// The entries linked to a goal — its check-ins.
///
/// Rides the shared linked-entries projection, so a recording added anywhere
/// appears here without this feature owning a query or a refresh path.
final ProviderFamily<List<JournalEntity>, String> goalCheckInEntriesProvider =
    Provider.autoDispose.family<List<JournalEntity>, String>((ref, agentId) {
      final goalId = ref.watch(goalEntryIdProvider(agentId));
      if (goalId == null) return const [];
      return ref.watch(resolvedOutgoingLinkedEntriesProvider(goalId));
    }, name: 'goalCheckInEntriesProvider');

/// Everything on a goal's timeline, newest first: free-form check-ins merged
/// with the standing daily reflections and the photos of each day.
final ProviderFamily<List<GoalTimelineItem>, String> goalTimelineItemsProvider =
    Provider.autoDispose.family<List<GoalTimelineItem>, String>((ref, agentId) {
      final health = ref.watch(goalAgentHealthProvider(agentId)).value;
      return goalTimelineItems(
        entries: ref.watch(goalCheckInEntriesProvider(agentId)),
        assessments:
            ref.watch(goalAssessmentHistoryProvider(agentId)).value ?? const [],
        // Reflections are judgements against a spec version, so only those
        // passed on the CURRENT one belong on the rail.
        specVersionId: health?.spec?.id,
      );
    }, name: 'goalTimelineItemsProvider');

/// The goal row a new check-in may be linked to, or null when there is none.
///
/// **Capture must go through this, never through [goalEntryIdProvider].**
/// `createDbEntity` only creates the link when the parent id actually
/// resolves, so linking to a derived id whose row has not been written yet
/// produces an entry that saves successfully, is silently unlinked, and never
/// appears on the timeline — with no later repair, because the mirror writes
/// the goal and knows nothing about the orphan.
///
/// Repairs as it checks: a goal whose mirror has not run yet (freshly synced,
/// or a write that failed) gets one here rather than refusing the user's
/// recording.
final FutureProviderFamily<String?, String> goalCaptureTargetProvider =
    FutureProvider.autoDispose.family<String?, String>((ref, agentId) async {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      final existing = await repository.getGoalForAgent(agentId);
      if (existing != null) return existing.meta.id;
      final mirrored = await ref
          .watch(goalMirrorServiceProvider)
          ?.mirrorHead(agentId);
      return mirrored?.meta.id;
    }, name: 'goalCaptureTargetProvider');

/// The category the goal is filed in — its journal row's — which every
/// check-in recorded against it takes, so a goal's recordings and notes sit
/// in its category the way a person's check-ins sit in theirs. Null when the
/// goal has none, or no row yet.
final FutureProviderFamily<String?, String> goalCategoryIdProvider =
    FutureProvider.autoDispose.family<String?, String>((ref, agentId) async {
      final goal = await ref
          .watch(goalRepositoryProvider)
          ?.getGoalForAgent(agentId);
      return goal?.meta.categoryId;
    }, name: 'goalCategoryIdProvider');

/// Where the goal's check-in history stands before it has anything to show.
enum GoalCheckInsLoad {
  /// A read is still on its way: the history may well hold check-ins.
  loading,

  /// A read failed: the history cannot say whether there are any.
  failed,

  /// Everything is read: an empty history really is empty.
  settled,
}

/// Whether the goal's check-in history has settled, so the rail can tell
/// "no check-ins yet" from "not read yet" and "could not read".
///
/// [goalTimelineItemsProvider] is a plain list over the shared linked-entries
/// projection, which turns a first load and a failure alike into `[]`; on
/// its own the rail showed its invitation to record to someone with fifty
/// check-ins while they loaded. The history reads the goal's links, each
/// link's entry and the assessments, so it has settled once all three have:
/// a link whose entry is still loading is a not-yet, not a fact (the task
/// page's first-run rule).
final ProviderFamily<GoalCheckInsLoad, String> goalCheckInsLoadProvider =
    Provider.autoDispose.family<GoalCheckInsLoad, String>((ref, agentId) {
      final assessments = ref.watch(goalAssessmentHistoryProvider(agentId));
      final goalId = ref.watch(goalEntryIdProvider(agentId));
      final links = goalId == null
          ? null
          : ref.watch(linkedEntriesControllerProvider(goalId));
      if ((links != null && links.hasError && !links.hasValue) ||
          (assessments.hasError && !assessments.hasValue)) {
        return GoalCheckInsLoad.failed;
      }
      if ((links != null && !links.hasValue) || !assessments.hasValue) {
        return GoalCheckInsLoad.loading;
      }
      // An entry still on its way holds the rail and one whose read failed
      // fails it; one that resolved to nothing (deleted, private) must not
      // keep it spinning forever.
      for (final link in links?.value ?? const <EntryLink>[]) {
        final entry = ref.watch(entryControllerProvider(link.toId));
        if (!entry.hasValue && !entry.hasError) return GoalCheckInsLoad.loading;
        // A read that failed cannot say the history is empty either.
        if (entry.hasError && !entry.hasValue) return GoalCheckInsLoad.failed;
      }
      return GoalCheckInsLoad.settled;
    }, name: 'goalCheckInsLoadProvider');

/// The agent's question still waiting for the user (ADR 0146) — its chat
/// message, whose id tells one question from a later one in the same words —
/// or null when it never asked, or the user has said something since:
/// a chat turn, or a check-in linked to the goal. The goal's action bar floats
/// it over the strip, so the user answers it the way they check in.
final ProviderFamily<AgentChatMessage?, String> goalOpenQuestionProvider =
    Provider.autoDispose.family<AgentChatMessage?, String>((ref, agentId) {
      final messages =
          ref.watch(agentChatProjectionProvider(agentId)).value ?? const [];
      final question = messages
          .where(
            (message) =>
                message.role == AgentChatRole.agent &&
                isGoalQuestionOperationId(message.operationId),
          )
          .lastOrNull;
      if (question == null) return null;
      final asked = question.createdAt;
      final repliedInChat = messages.any(
        (message) =>
            message.role == AgentChatRole.user &&
            message.createdAt.isAfter(asked),
      );
      final checkedInSince = ref
          .watch(goalCheckInEntriesProvider(agentId))
          .any(
            (entry) =>
                goalCheckInFrom(entry) != null &&
                entry.meta.createdAt.isAfter(asked),
          );
      return repliedInChat || checkedInSince ? null : question;
    }, name: 'goalOpenQuestionProvider');

/// Resolves again when a model, provider or profile changes, or another
/// profile becomes the default: a line that says where words go must not name
/// the route they took before.
void watchGoalModelSettings(Ref ref) {
  ref.watch(defaultInferenceProfileControllerProvider.select((v) => v.value));
  for (final type in [
    AiConfigType.inferenceProfile,
    AiConfigType.model,
    AiConfigType.inferenceProvider,
  ]) {
    ref.watch(aiConfigByTypeControllerProvider(type).select((v) => v.value));
  }
}

/// The profile a goal's coach reads check-ins with, resolved as its runs
/// resolve it; null when it has none to run on.
final FutureProviderFamily<ResolvedProfile?, String> goalAgentProfileProvider =
    FutureProvider.autoDispose.family<ResolvedProfile?, String>((
      ref,
      agentId,
    ) async {
      final agent = await ref.watch(agentIdentityProvider(agentId).future);
      if (agent is! AgentIdentityEntity) return null;
      watchGoalModelSettings(ref);
      final setup = await ref
          .watch(profileResolverProvider)
          .resolveStandalone(
            agentConfig: agent.config,
            legacyModelId: meliousGlm52ModelId,
          );
      return setup.profile;
    }, name: 'goalAgentProfileProvider');
