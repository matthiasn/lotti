import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/features/agents/state/agent_card_ready_provider.dart';
import 'package:lotti/features/relationships/state/relationship_proposal_providers.dart';
import 'package:lotti/features/relationships/state/relationships_providers.dart';
import 'package:lotti/utils/async_value_settled.dart';

/// Whether a person's page can be laid out once and for all: the person, the
/// briefing and its proposals have each been read.
final ProviderFamily<bool, String> personPageReadyProvider = Provider
    .autoDispose
    .family<bool, String>(
      (ref, relationshipId) => [
        ref
            .watch(relationshipDetailControllerProvider(relationshipId))
            .isSettled,
        ref.watch(
          agentCardReadyProvider(relationshipAgentIdFor(relationshipId)),
        ),
        ref.watch(relationshipSuggestionListProvider(relationshipId)).isSettled,
      ].every((isSettled) => isSettled),
      name: 'personPageReadyProvider',
    );
