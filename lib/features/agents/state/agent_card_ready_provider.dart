import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/utils/async_value_settled.dart';
import 'package:lotti/utils/consts.dart';

/// Whether what decides the height of an agent's card has been read once: its
/// report, its state, its model setup, and the two switches that put the
/// companion on the card's edge.
final ProviderFamily<bool, String> agentCardReadyProvider = Provider.autoDispose
    .family<bool, String>(
      (ref, agentId) => [
        ref.watch(configFlagProvider(enableAiSummaryTtsFlag)).isSettled,
        ref.watch(configFlagProvider(enableCompanionFlag)).isSettled,
        ref.watch(agentReportProvider(agentId)).isSettled,
        ref.watch(agentStateProvider(agentId)).isSettled,
        ref.watch(taskAgentResolvedSetupProvider(agentId)).isSettled,
      ].every((isSettled) => isSettled),
      name: 'agentCardReadyProvider',
    );
