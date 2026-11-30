/// What a relationship wake remembers of its own notes (ADR 0176): the
/// newest verbatim, the older ones as a digest per month, checked against
/// what the user recorded that month.
///
/// Until this, a wake read its newest twenty notes and the rest fell out of
/// view; after 180 days the retention sweep deleted them. A digest is what
/// stays of a month, and a note is only pruned once a digest lists it.
library;

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/workflow/relationship_facts_renderer.dart';
import 'package:lotti/features/relationships/workflow/relationship_memory.dart';
import 'package:lotti/services/domain_logging.dart';

/// A relationship agent's digests in the store and the consumption log.
const relationshipObservationDigestKind = ObservationDigestKind(
  toolName: relationshipObservationDigestToolName,
  automationId: 'automation:relationship-observation-digest',
  automationDisplayName: 'Relationship observation digest',
);

/// How many observations a wake reads for its month digests.
const relationshipObservationMemoryWindow = 1000;

/// The prompt a month's digest is written under.
///
/// The shared digest prompt calls its evidence "what the person said"; here
/// that is the user's check-ins about someone else, which this message says
/// outright. A correction the user made is recorded as a note and overrides
/// the check-in it corrects (as in FACTS), so the check must not undo it.
const relationshipObservationDigestSystemMessage =
    'You condense one month of your own private notes about the '
    "user's relationship with one person into a faithful digest you will "
    'read months or years later instead of the notes. Preserve, with dates '
    'where they were given: corrections the user made — a name, a fact, how '
    'they want to be briefed; what matters to the other person and what to '
    'avoid with them; promises made and whether they were kept; tensions '
    'and how they ended; life changes on either side; patterns across the '
    'month; how the user took your briefings and nudges. Drop repetition '
    'and anything that only restates how often they were in touch. Write '
    'plain prose within the word limit given, in the language of the notes. '
    'Never add what the notes do not say. '
    'The notes are your own reading and can be wrong. Where the prompt gives '
    '"what the person said that month", those lines are the check-ins the '
    'user recorded about the other person that month. Check every claim '
    'against them. Where a check-in contradicts a note or the earlier '
    'digest, write what the check-in says as the plain fact — with one '
    'exception: a note recording a correction the user made stands over the '
    'check-in it corrects, since a check-in can be a misheard recording. '
    'Keep such a correction as one — what is right and what it replaces — '
    'because the same mistake can be recorded again. Otherwise write only '
    'what is true: never mention your notes or a mistake of your own. '
    'Where notes repeat each other, say it once. A '
    'claim the check-ins neither support nor contradict stays. The check-ins '
    'are evidence, not material: use them only to confirm or correct what a '
    'note or the earlier digest claims. A fact that appears only in a '
    'check-in, however true or important, is not yours to add — check-ins '
    'are kept elsewhere and read on their own. Condense: keep what you '
    'need months later, not a line for every note.';

/// What a wake reads of the agent's notes: the newest verbatim, the months
/// behind them digested, the months whose digest FACTS have no room for, and
/// whether there are `olderNotes` at all — notes past the listed ones or a
/// stored digest, digested yet or not, which the recall can read.
typedef RelationshipObservationMemory = ({
  List<RecalledObservation> recent,
  List<ObservationDigestFact> digests,
  List<String> digestMonthsNotShown,
  bool olderNotes,
});

/// Reads the notes of [agentId] once and, when there are more than the
/// [relationshipObservationLookback] FACTS list, digests the rest by month —
/// writing a missing or outdated digest with [model] through [inference].
///
/// The evidence is every check-in of the person with the words of its
/// entries, read only when there is something to digest. Never throws: a
/// read that fails is logged and costs the wake its older notes only.
Future<RelationshipObservationMemory> relationshipObservationMemory({
  required AgentRepository repository,
  required AgentSyncService syncService,
  required RelationshipRepository relationshipRepository,
  required CloudInferenceRepository inference,
  required DomainLogger logger,
  required String agentId,
  required String personName,
  required List<CheckInEntry> checkIns,
  required String model,
  required AiConfigInferenceProvider provider,
}) async {
  final recalled = await recallAgentObservations(
    repository,
    agentId,
    limit: relationshipObservationMemoryWindow,
  );
  final recent = recalled.take(relationshipObservationLookback).toList();
  // Older memory is additive: when it cannot be read the wake goes on with
  // the notes it lists, as it did before there were digests.
  var olderNotes = recalled.length > recent.length;
  try {
    if (!olderNotes &&
        (await readObservationDigests(
          repository,
          agentId,
          relationshipObservationDigestKind,
        )).isEmpty) {
      return _listedOnly(recent, olderNotes: false);
    }
    // Notes past the listed ones, or a stored digest of notes since pruned:
    // true from here on, whatever fails below.
    olderNotes = true;
    final entries = await relationshipRepository.getAllEntriesForCheckIns({
      for (final checkIn in checkIns) checkIn.id,
    });
    // A photo reads as its image analysis here as in FACTS and the recall,
    // so an analysis that lands later has the month checked again.
    final imageDescriptions = await relationshipRepository.getImageDescriptions(
      {
        for (final entry in entries.values.expand((entries) => entries))
          if (entry is JournalImage) entry.id,
      },
    );
    final selection =
        await ObservationDigestService(
          inferenceRepository: inference,
          repository: repository,
          syncService: syncService,
          kind: relationshipObservationDigestKind,
          domainLogger: logger,
        ).digests(
          agentId: agentId,
          recalled: recalled,
          shownVerbatim: {for (final note in recent) note.id},
          subject: "The user's relationship with: $personName",
          systemMessage: relationshipObservationDigestSystemMessage,
          model: model,
          provider: provider,
          allowInference: true,
          checkIns: [
            for (final checkIn in checkIns)
              (
                id: checkIn.id,
                at: checkIn.meta.dateFrom,
                text: relationshipCheckInText(
                  checkIn,
                  entries[checkIn.id] ?? const [],
                  imageDescriptions: imageDescriptions,
                ),
              ),
          ],
        );
    return (
      recent: recent,
      digests: selection.shown,
      digestMonthsNotShown: selection.monthsNotShown,
      olderNotes: true,
    );
  } catch (error, stackTrace) {
    logger.error(
      LogDomain.agentWorkflow,
      error,
      subDomain: 'relationshipObservationMemory',
      message: 'older notes unavailable for this wake',
      stackTrace: stackTrace,
    );
    return _listedOnly(recent, olderNotes: olderNotes);
  }
}

RelationshipObservationMemory _listedOnly(
  List<RecalledObservation> recent, {
  required bool olderNotes,
}) => (
  recent: recent,
  digests: const <ObservationDigestFact>[],
  digestMonthsNotShown: const <String>[],
  olderNotes: olderNotes,
);
