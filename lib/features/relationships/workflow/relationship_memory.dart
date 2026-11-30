/// A relationship agent's recall (ADR 0175): everything the user recorded
/// about one person, beyond the bounded slice a wake's FACTS carry.
///
/// FACTS hold the ten newest check-ins as excerpts, a few notes and the
/// newest voice notes and photos. The rest stays in the journal and was out
/// of the agent's reach. `search_relationship_memory` reads it on demand
/// through the shared recall (`agentMemoryRecall`), beside the agent's own
/// observations.
library;

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/memory/memory_search.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/workflow/relationship_agent_contract.dart';
import 'package:lotti/features/relationships/workflow/relationship_facts_renderer.dart';
import 'package:lotti/features/relationships/workflow/relationship_observation_memory.dart';
import 'package:lotti/services/domain_logging.dart';

/// The tool's name, in the relationship surface's `<verb>_relationship_<noun>`
/// form.
const relationshipMemorySearchToolName = 'search_relationship_memory';

/// The turn a wake takes after recalling: read the answer, finish the work.
const relationshipMemoryContinuationPrompt =
    'Continue with what you recalled: return every tool call this wake '
    'still needs, together, in this response. Search again only if a needed '
    'detail is still missing.';

/// The kinds a recalled entry reads as, beside the shared `observation`.
abstract final class RelationshipMemoryEntryTypes {
  /// One check-in, with the text of its entries.
  static const checkIn = 'checkIn';

  /// A note the user wrote about the person.
  static const note = 'note';

  /// A voice note on the person's timeline, as its transcript.
  static const voiceNote = 'voiceNote';

  /// A photo on the person's timeline, as the text written with it.
  static const photo = 'photo';
}

/// The `search_relationship_memory` tool.
const relationshipMemorySearchTool = AgentToolDefinition(
  name: relationshipMemorySearchToolName,
  description:
      'Recall from everything recorded about this person beyond FACTS: '
      'every check-in in full, every note, voice note and photo text, and '
      'your own observations, newest first. Use it when the pending '
      'message or the briefing turns on something older than FACTS list, or '
      'on the full text of an entry FACTS show cut. FACTS say how many '
      'older check-ins there are and since when. With `query`, returns '
      'entries containing all the keywords; with `from`/`to`, only entries '
      'in that period — put a date there, never in `query`; with `ids`, '
      'pulls up entries by id (a checkInId from FACTS reads that check-in '
      'whole). Call it alone, before the other tools: you get one more '
      'response to act on what it returns. Never use it to restate FACTS. '
      'At most three calls per wake.',
  parameters: memorySearchParameters,
);

/// Whether the person's record holds more than FACTS list: check-ins past
/// the window, or notes, voice notes and photos past what the timeline
/// section carries. Without any, a recall could only return what the agent
/// is already reading, so the tool is not offered.
bool relationshipHasHistoryBeyondFacts({
  required List<CheckInEntry> checkIns,
  required List<JournalEntity> timelineEntries,
  bool olderNotes = false,
}) {
  if (olderNotes || checkIns.length > relationshipCheckInLookback) return true;
  final notes = timelineEntries.whereType<JournalEntry>();
  final pinned = notes.where((n) => n.meta.starred ?? false).length;
  if (pinned > relationshipNoteLookback ||
      notes.length - pinned > relationshipNoteLookback) {
    return true;
  }
  return timelineEntries.whereType<JournalAudio>().length >
          relationshipTimelineMediaLookback ||
      timelineEntries.whereType<JournalImage>().length >
          relationshipTimelineMediaLookback;
}

/// The tool surface for one wake: the fixed relationship tools, and
/// `search_relationship_memory` when [hasHistoryBeyondFacts].
List<AgentToolDefinition> relationshipAgentToolsFor({
  required bool hasHistoryBeyondFacts,
}) => [
  ...relationshipAgentTools,
  if (hasHistoryBeyondFacts) relationshipMemorySearchTool,
];

/// The recall for one wake of [agentId] about the person [checkIns] and
/// [timelineEntries] belong to. The wake has read those already; the entries
/// of every check-in, and the image analysis of every photo, are read on the
/// first recall, since a wake reads them for what it lists only.
AgentMemoryRecall relationshipMemoryRecall({
  required AgentSyncService syncService,
  required RelationshipRepository repository,
  required String agentId,
  required DomainLogger logger,
  required List<CheckInEntry> checkIns,
  required List<JournalEntity> timelineEntries,
}) => agentMemoryRecall(
  syncService: syncService,
  agentId: agentId,
  logger: logger,
  loadInlineEvents: () async {
    final checkInEntries = await repository.getAllEntriesForCheckIns({
      for (final checkIn in checkIns) checkIn.id,
    });
    return [
      ...relationshipMemoryEvents(
        checkIns: checkIns,
        checkInEntries: checkInEntries,
        timelineEntries: timelineEntries,
        imageDescriptions: await repository.getImageDescriptions({
          for (final entry in [
            ...timelineEntries,
            ...checkInEntries.values.expand((entries) => entries),
          ])
            if (entry is JournalImage) entry.id,
        }),
      ),
      // The agent's month digests of its own notes (ADR 0176): the notes
      // behind an old one are pruned, so the digest is all that is left.
      ...observationDigestEvents(
        kind: relationshipObservationDigestKind,
        agentId: agentId,
        digests: (await readObservationDigests(
          syncService.repository,
          agentId,
          relationshipObservationDigestKind,
        )).values,
      ),
    ];
  },
);

/// Everything recorded about a person as the memory log's inline events:
/// each check-in with its [checkInEntries], and each note, voice note and
/// photo on the timeline that has words — a photo's being its image analysis
/// from [imageDescriptions] and its caption. Meetings carry no words of the
/// user's and are left out. They interleave with the agent's observations
/// by when they happened.
List<InputEvent> relationshipMemoryEvents({
  required List<CheckInEntry> checkIns,
  required Map<String, List<JournalEntity>> checkInEntries,
  required List<JournalEntity> timelineEntries,
  Map<String, String> imageDescriptions = const {},
}) => [
  for (final checkIn in checkIns)
    _event(
      id: checkIn.id,
      at: checkIn.meta.dateFrom,
      type: RelationshipMemoryEntryTypes.checkIn,
      key: 'checkin',
      text: relationshipCheckInText(
        checkIn,
        checkInEntries[checkIn.id] ?? const [],
        imageDescriptions: imageDescriptions,
      ),
    ),
  for (final entry in timelineEntries)
    if (_timelineType(entry) case final type?)
      if (_words(entry, imageDescriptions) case final words
          when words.isNotEmpty)
        _event(
          id: entry.id,
          at: entry.meta.dateFrom,
          type: type,
          key: 'timeline',
          text: words,
        ),
];

InputEvent _event({
  required String id,
  required DateTime at,
  required String type,
  required String key,
  required String text,
}) => InputEvent.inline(
  position: EventPosition(at: at, sourceAt: at, key: '$key|$id'),
  contentEntryId: id,
  sourceCreatedAt: at,
  inlineContent: {'entryType': type, 'text': text},
);

/// An entry's words: for a photo its image analysis, then its own text.
String _words(
  JournalEntity entity, [
  Map<String, String> descriptions = const {},
]) => [
  ?descriptions[entity.id]?.trim(),
  entity.entryText?.plainText.trim() ?? '',
].where((part) => part.isNotEmpty).join(' — ');

String? _timelineType(JournalEntity entry) => switch (entry) {
  JournalAudio() => RelationshipMemoryEntryTypes.voiceNote,
  JournalImage() => RelationshipMemoryEntryTypes.photo,
  JournalEntry() => RelationshipMemoryEntryTypes.note,
  _ => null,
};

/// A check-in in full: how it happened and what the user set on it, then
/// its saved text and the words of each entry, in the order they were added.
String relationshipCheckInText(
  CheckInEntry checkIn,
  List<JournalEntity> entries, {
  Map<String, String> imageDescriptions = const {},
}) {
  final data = checkIn.data;
  final payAttentionTo = data.payAttentionTo?.trim() ?? '';
  final avoid = data.avoid?.trim() ?? '';
  return [
    [
      data.interactionType.name,
      if (data.sentiment case final sentiment?)
        'sentiment(user-set)=${sentiment.name}',
      if (data.topics.isNotEmpty) 'topics=${data.topics.join(', ')}',
    ].join(' | '),
    if (payAttentionTo.isNotEmpty) 'payAttentionTo: $payAttentionTo',
    if (avoid.isNotEmpty) 'avoid: $avoid',
    if (_words(checkIn) case final words when words.isNotEmpty) words,
    for (final entry in entries)
      if (_words(entry, imageDescriptions) case final words
          when words.isNotEmpty)
        '${switch (entry) {
          JournalAudio() => 'recording',
          JournalImage() => 'photo',
          _ => 'comment',
        }}: $words',
  ].join('\n');
}
