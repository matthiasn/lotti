import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/state/agent_card_ready_provider.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_charter_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/utils/async_value_settled.dart';
import 'package:lotti/utils/consts.dart';

/// Whether a goal's page can be laid out once and for all: every section
/// draws nothing until its own read is in, and then pushes the ones under it
/// down.
final ProviderFamily<bool, String> goalPageReadyProvider = Provider.autoDispose
    .family<bool, String>((ref, agentId) {
      final health = ref.watch(goalAgentHealthProvider(agentId));
      final promise = ref.watch(goalPromiseProvider(agentId));
      final promiseId = promise.value?.id;
      final spanDays = ref.watch(
        habitsControllerProvider.select((state) => state.timeSpanDays),
      );
      return [
        health.isSettled,
        promise.isSettled,
        ref.watch(agentIdentityProvider(agentId)).isSettled,
        ref.watch(agentCardReadyProvider(agentId)),
        ref.watch(selfTargetedSuggestionListProvider(agentId)).isSettled,
        ref.watch(goalHomeRowProvider(agentId)).resolved,
        ref.watch(goalCharterEntriesProvider(agentId)).isSettled,
        ref.watch(agentKnowledgeProvider(agentId)).isSettled,
        ref.watch(goalCheckInsLoadProvider(agentId)) !=
            GoalCheckInsLoad.loading,
        ref.watch(configFlagProvider(privateFlag)).isSettled,
        if (promiseId != null)
          ref.watch(goalPromiseKeptProvider(promiseId)).isSettled,
        if (health.value?.spec != null)
          ref
              .watch(
                goalAgentProgressViewForSpanProvider((
                  agentId: agentId,
                  historyDays: spanDays,
                )),
              )
              .isSettled,
      ].every((isSettled) => isSettled);
    }, name: 'goalPageReadyProvider');
