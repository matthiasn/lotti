/// An agent's recall over its own log (ADR 0057 decision 1, ADR 0173): the
/// shared `search_memory` tool for the agents whose wake context is the
/// compacted event log — task and project agents.
///
/// A fold replaces the oldest part of the log with a summary, and the folded
/// entries are not read again (ADR 0017). They are still stored. This is how
/// the agent reads them: by keyword, by period, or by id.
library;

import 'package:lotti/features/agents/memory/memory_search.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/sync/agent_log_compactor.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/services/domain_logging.dart';

/// The tool's name, shared with the day agent's.
const agentMemorySearchToolName = 'search_memory';

/// How much of one recalled entry a keyword or period search shows; pulling
/// it up by id reads it whole, up to [agentMemoryResultTokenBudget].
const int agentMemoryHitTokenBudget = 250;

/// How much one recall may add to a wake. Hits past it are counted, not
/// listed.
const int agentMemoryResultTokenBudget = 1500;

/// What a single pulled-up entry leaves of [agentMemoryResultTokenBudget]
/// for the header, the entry's date, kind, id and links around its text.
const int agentMemoryRenderReserveTokens = 200;

/// How many recalls one wake may make. A wake that needs more is fishing.
const int agentMemorySearchesPerWake = 3;

/// The answer once a wake has used its recalls.
const agentMemoryExhaustedAnswer =
    'No more memory searches this wake ($agentMemorySearchesPerWake used); '
    'work with what you recalled.';

/// The `search_memory` tool as a log-reading agent is offered it.
const agentMemorySearchTool = AgentToolDefinition(
  name: agentMemorySearchToolName,
  description:
      'Recall from your own history beyond what this wake shows: every '
      'entry and every note of yours that the summary at the top of the log '
      'has folded away, word for word, newest first. Use it when the task '
      'at hand turns on an earlier decision, number, name or reason that '
      'the summary does not state, or states too briefly to act on. With '
      '`query`, returns entries containing all the keywords; with '
      '`from`/`to`, only entries in that period — put a date there, never '
      'in `query`; with `ids`, pulls up entries by id. Never use it to '
      'restate what the log already shows. At most three calls per wake.',
  parameters: memorySearchParameters,
);

/// Runs one recall for a wake: the `search_memory` call's arguments in, what
/// the model reads back out. Every outcome is an answer — a search that
/// found nothing, one that failed and one past the wake's cap included — so
/// a recall never leaves a tool call unresolved.
typedef AgentMemoryRecall = Future<String> Function(Map<String, dynamic> args);

/// [AgentMemoryRecall] for one wake of [agentId], over its captured log, its
/// observations, and the [inlineEvents] the wake's own assembly was given
/// (resolved proposal verdicts, for a task agent).
///
/// [loadInlineEvents] is for a corpus the wake does not hold: it is read on
/// the first recall and kept for the wake's later ones, so a wake that never
/// recalls never reads it. A load that throws is logged and costs the recall
/// that source, never the recall.
AgentMemoryRecall agentMemoryRecall({
  required AgentSyncService syncService,
  required String agentId,
  required DomainLogger logger,
  List<InputEvent> inlineEvents = const [],
  Future<List<InputEvent>> Function()? loadInlineEvents,
}) {
  var searches = 0;
  List<InputEvent>? loaded;
  return (args) async {
    final request = parseMemorySearchRequest(args);
    if (request == null) return memorySearchMissingTermsError;
    if (searches >= agentMemorySearchesPerWake) {
      return agentMemoryExhaustedAnswer;
    }
    searches++;
    if (loaded == null && loadInlineEvents != null) {
      try {
        loaded = await loadInlineEvents();
      } catch (error, stackTrace) {
        logger.error(
          LogDomain.agentWorkflow,
          error,
          stackTrace: stackTrace,
          subDomain: 'AgentMemoryRecall',
          message: 'agent memory search could not read its history',
        );
      }
    }
    try {
      final hits = await runMemorySearch(
        AgentLogCompactor(
          syncService: syncService,
          inlineEvents: [...inlineEvents, ...?loaded],
        ),
        agentId,
        request,
      );
      return formatMemorySearchResult(
        request,
        hits,
        // By id is how a cut hit is read whole, so an id gets the recall's
        // whole budget rather than the slice a search already showed.
        hitTokenBudget: request.ids.isNotEmpty
            ? agentMemoryResultTokenBudget - agentMemoryRenderReserveTokens
            : agentMemoryHitTokenBudget,
        totalTokenBudget: agentMemoryResultTokenBudget,
      );
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'AgentMemoryRecall',
        message: 'agent memory search failed',
      );
      return memorySearchFailedError;
    }
  };
}
