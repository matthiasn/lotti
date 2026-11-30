import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

/// What tells one agent kind's digests from another's in the store and in
/// the consumption log. The tool name is also what the retention sweep reads
/// (`observationDigestToolNamesByKind`).
class ObservationDigestKind {
  const ObservationDigestKind({
    required this.toolName,
    required this.automationId,
    required this.automationDisplayName,
  });

  /// The action message's tool name, and the prefix of a digest's id.
  final String toolName;
  final String automationId;
  final String automationDisplayName;

  /// Deterministic id of one month's digest — the month is the key, so a
  /// month digested on two devices converges on one row.
  String id(String agentId, String month) => '$toolName:$agentId:$month';
}

/// Something the person said or recorded in a month, which a digest of the
/// agent's notes is checked against.
typedef ObservationEvidence = ({String id, DateTime at, String text});

/// One month of the agent's older observations, condensed: the month as
/// `YYYY-MM`, how many notes it stands for, and the digest.
typedef ObservationDigestFact = ({String month, int notes, String text});

/// The month digests one wake reads: those `shown` within its budget, newest
/// first, and the `monthsNotShown` (`YYYY-MM`, newest first) it has no room
/// for — reachable by recall alone (ADR 0169).
typedef ObservationDigestSelection = ({
  List<ObservationDigestFact> shown,
  List<String> monthsNotShown,
});

/// How many months one wake may digest. An agent with a year of notes
/// digests it over a few wakes rather than in one.
const observationDigestsPerWake = 2;

/// Tokens the digests may take in a wake's FACTS, newest month first.
const observationDigestTokenBudget = 600;

/// The word limit a month's digest is written to.
const observationDigestWords = 120;

/// The most of a digest that is stored: the bound the completion cap used
/// to be, now on the text alone. A digest past it has ignored its word
/// limit, and FACTS has room for few of those.
const observationDigestTextTokens = 400;

/// The hard stop behind the word limit — on the whole completion, which on
/// a model that reasons before it answers includes the reasoning. At 400,
/// and still at 1,200, Mistral Large 4 spent it all thinking the check
/// through and returned no text (ADR 0171); the word limit in the prompt is
/// what bounds the digest.
const observationDigestMaxTokens = 4000;

/// Tokens of the person's own words one digest is checked against
/// (ADR 0171): a month of daily check-ins of about 150 words reads whole. A
/// one-shot call, never a wake's context.
const observationEvidenceTokenBudget = 6000;

/// The most of one check-in the digest call reads. A busier month shares
/// [observationEvidenceTokenBudget] evenly, so every check-in is read in
/// part rather than the newest not at all, down to
/// [observationEvidenceEntryFloorTokens].
const observationEvidenceEntryTokens = 300;

/// The least of one check-in worth reading; past it the newest are counted,
/// not listed.
const observationEvidenceEntryFloorTokens = 40;

/// The local calendar month [at] falls in, as `YYYY-MM`.
String observationMonth(DateTime at) {
  final local = at.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-$month';
}

/// A stored digest of one month of the agent's observations.
class ObservationDigest {
  const ObservationDigest({
    required this.month,
    required this.noteIds,
    required this.text,
    required this.writtenAt,
    this.checkedCheckInIds = const [],
  });

  /// `YYYY-MM`, as [observationMonth] names it.
  final String month;

  /// Every observation the digest was written from. Grows when a note syncs
  /// in late; never shrinks, so a note pruned from the store after it was
  /// digested lives on in [text].
  final List<String> noteIds;
  final String text;
  final DateTime writtenAt;

  /// The month's check-ins the digest was checked against (ADR 0170), each
  /// as [observationCheckKey]: its id and a hash of its words. Empty on a
  /// digest written before the check existed, or for a month the person said
  /// nothing in; a check-in missing from it — new, or its words edited since
  /// — has the digest checked again.
  final List<String> checkedCheckInIds;

  Map<String, Object?> toContent() => {
    'month': month,
    'noteIds': noteIds,
    'text': text,
    'writtenAt': writtenAt.toUtc().toIso8601String(),
    if (checkedCheckInIds.isNotEmpty) 'checkedCheckInIds': checkedCheckInIds,
  };

  static ObservationDigest? fromContent(Map<String, Object?> content) {
    final month = content['month'];
    final noteIds = content['noteIds'];
    final text = content['text'];
    final writtenAt = DateTime.tryParse(content['writtenAt'] as String? ?? '');
    final checked = content['checkedCheckInIds'];
    if (month is! String ||
        noteIds is! List ||
        text is! String ||
        text.trim().isEmpty ||
        writtenAt == null) {
      return null;
    }
    return ObservationDigest(
      month: month,
      noteIds: [...noteIds.whereType<String>()],
      text: text.trim(),
      writtenAt: writtenAt,
      checkedCheckInIds: [
        if (checked is List) ...checked.whereType<String>(),
      ],
    );
  }
}

/// What a digest records of one check-in it was checked against: the entry
/// and its words, so a transcript corrected afterwards checks the month
/// again.
String observationCheckKey(ObservationEvidence said) =>
    '${said.id}:${sha256.convert(utf8.encode(said.text.trim()))}';

/// Every stored month digest of [agentId], by month: what a wake picks its
/// `observationDigests` from, and what a recall searches past them.
Future<Map<String, ObservationDigest>> readObservationDigests(
  AgentRepository repository,
  String agentId,
  ObservationDigestKind kind,
) async {
  final messages = await repository.getMessagesByKindAndToolName(
    agentId,
    AgentMessageKind.action,
    kind.toolName,
  );
  final digests = <String, ObservationDigest>{};
  for (final message in messages) {
    final payloadId = message.contentEntryId;
    if (payloadId == null) continue;
    final payload = await repository.getEntity(payloadId);
    if (payload is! AgentMessagePayloadEntity) continue;
    final digest = ObservationDigest.fromContent(payload.content);
    if (digest != null) digests[digest.month] = digest;
  }
  return digests;
}

/// The kind a stored digest reads as in a recall.
const observationDigestEntryType = 'observationDigest';

/// The stored [digests] of [agentId] as a recall's inline events (ADR 0169):
/// a wake shows only the newest few, and the notes behind an older one are
/// pruned, so without them a month could be reached by nothing. A digest
/// stands on the last day of its month, so a recall of that month's period
/// finds it.
List<InputEvent> observationDigestEvents({
  required ObservationDigestKind kind,
  required String agentId,
  required Iterable<ObservationDigest> digests,
}) => [
  for (final digest in digests)
    if (DateTime.tryParse('${digest.month}-01') case final first?)
      InputEvent.inline(
        position: EventPosition(
          at: DateTime(first.year, first.month + 1, 0),
          sourceAt: DateTime(first.year, first.month + 1, 0),
          key: 'digest|${digest.month}',
        ),
        contentEntryId: kind.id(agentId, digest.month),
        sourceCreatedAt: DateTime(first.year, first.month + 1, 0),
        inlineContent: {
          'entryType': observationDigestEntryType,
          'text':
              'My notes of ${digest.month}, condensed '
              '(${digest.noteIds.length} notes): ${digest.text}',
        },
      ),
];

/// Placeholder for a month whose digest is not yet written: the agent learns
/// a stretch of its memory exists and is not yet readable.
String observationDigestPlaceholder(int notes) =>
    '($notes notes from this month are not yet digested)';

/// Compacts an agent's older observations into one digest per month, and
/// picks the digests a wake reads (ADR 0156) — for goal agents and, with
/// their own [kind] and prompt, relationship agents (ADR 0176).
///
/// A wake reads its newest observations verbatim and the older critical
/// ones (`goalObservationSelection`); everything else used to fall out of
/// view, and after 180 days out of the store. A finished month is digested
/// once, with the wake's own model, under the caller's system prompt, and
/// rewritten only when a note it has not seen syncs
/// in — folding its earlier text in, so notes pruned since are never lost.
/// Inference runs only on wakes that allow it and at most
/// [observationDigestsPerWake] times per wake. Never throws: memory is
/// additive context, and a digest that could not be read or written must
/// not cost the wake.
class ObservationDigestService {
  ObservationDigestService({
    required CloudInferenceRepository inferenceRepository,
    required this._repository,
    required this._syncService,
    required this.kind,
    this._domainLogger,
    this.maxDigestTokens = observationDigestMaxTokens,
  }) : _inference = inferenceRepository;

  /// Whose digests these are.
  final ObservationDigestKind kind;

  final CloudInferenceRepository _inference;
  final AgentRepository _repository;
  final AgentSyncService _syncService;
  final DomainLogger? _domainLogger;

  /// The hard stop behind the word limit in the prompt.
  final int maxDigestTokens;

  static const double _temperature = 0.3;

  /// The month digests a wake of [agentId] reads, newest first, within
  /// [tokenBudget] — writing up to [observationDigestsPerWake] missing
  /// or outdated ones first when [allowInference] — and the months that did
  /// not fit it.
  ///
  /// [recalled] is the agent's observation window, newest first; a month is
  /// shown unless every note of it is among [shownVerbatim]. The running
  /// month is digested as it goes (ADR 0170), on every wake that brings a
  /// note or a check-in it has not seen — but only once it holds notes the
  /// wake does not show verbatim: a digest nothing reads is not written.
  ///
  /// [subject] is the line the prompt opens with — whom or what the notes
  /// are about — and [systemMessage] the prompt the digest is written under.
  ///
  /// [checkIns] are the person's own words, every month of them. A digest is
  /// written, and rewritten, against its month's (ADR 0170): one that has not
  /// been checked against a check-in of its month is outdated like one that
  /// has not seen a note.
  Future<ObservationDigestSelection> digests({
    required String agentId,
    required List<RecalledObservation> recalled,
    required Set<String> shownVerbatim,
    required String subject,
    required String systemMessage,
    required String model,
    required AiConfigInferenceProvider provider,
    required bool allowInference,
    List<ObservationEvidence> checkIns = const [],
    int tokenBudget = observationDigestTokenBudget,
  }) async {
    try {
      final current = observationMonth(clock.now());
      final saidByMonth = <String, List<ObservationEvidence>>{};
      for (final checkIn in checkIns) {
        (saidByMonth[observationMonth(checkIn.at)] ??= []).add(
          checkIn,
        );
      }
      final byMonth = <String, List<RecalledObservation>>{};
      for (final observation in recalled) {
        final month = observationMonth(observation.at);
        if (month.compareTo(current) > 0) continue;
        (byMonth[month] ??= []).add(observation);
      }
      final stored = await readObservationDigests(
        _repository,
        agentId,
        kind,
      );
      final months = {...byMonth.keys, ...stored.keys}.toList()
        ..sort((a, b) => b.compareTo(a));

      final shown = <ObservationDigestFact>[];
      final monthsNotShown = <String>[];
      var written = 0;
      var spent = 0;
      for (final month in months) {
        final notes = [...?byMonth[month]].reversed.toList();
        var digest = stored[month];
        final known = {...?digest?.noteIds};
        final said = [...?saidByMonth[month]]
          ..sort((a, b) => a.at.compareTo(b.at));
        final checked = {...?digest?.checkedCheckInIds};
        final outdated =
            notes.any((note) => !known.contains(note.id)) ||
            said.any(
              (checkIn) => !checked.contains(observationCheckKey(checkIn)),
            );
        // Shown unless the wake lists every note of it — the ones a digest
        // alone still holds included: with a note pruned, the digest is its
        // only copy.
        final listed = {for (final note in notes) note.id};
        final needed =
            notes.any((note) => !shownVerbatim.contains(note.id)) ||
            !known.every(listed.contains);
        final due = month != current || needed;
        if (outdated &&
            due &&
            allowInference &&
            written < observationDigestsPerWake) {
          written++;
          digest =
              await _write(
                agentId: agentId,
                month: month,
                notes: notes,
                said: said,
                earlier: digest,
                subject: subject,
                systemMessage: systemMessage,
                model: model,
                provider: provider,
              ) ??
              digest;
        }
        if (!needed) continue;
        final text = digest?.text ?? observationDigestPlaceholder(notes.length);
        final cost = TextChunker.estimateTokens(text);
        if (spent + cost > tokenBudget) {
          monthsNotShown.add(month);
          continue;
        }
        spent += cost;
        shown.add((
          month: month,
          notes: digest == null
              ? notes.length
              : {...digest.noteIds, ...notes.map((n) => n.id)}.length,
          text: text,
        ));
      }
      return (shown: shown, monthsNotShown: monthsNotShown);
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'observationDigest',
        message: 'observation digests unavailable for this wake',
        stackTrace: stackTrace,
      );
      return (
        shown: const <ObservationDigestFact>[],
        monthsNotShown: const <String>[],
      );
    }
  }

  /// Writes and stores [month]'s digest from [notes] (oldest first) and the
  /// [earlier] digest of it, or returns null when that fails.
  Future<ObservationDigest?> _write({
    required String agentId,
    required String month,
    required List<RecalledObservation> notes,
    required List<ObservationEvidence> said,
    required ObservationDigest? earlier,
    required String subject,
    required String systemMessage,
    required String model,
    required AiConfigInferenceProvider provider,
  }) async {
    try {
      // The earlier text is folded in only for what it alone still holds —
      // notes pruned since. With every note listed it is rewritten from the
      // notes, so a running month's digest never drifts from fold to fold.
      final listed = {for (final note in notes) note.id};
      final holdsMore =
          earlier != null && !earlier.noteIds.every(listed.contains);
      final written = (await _inference.generateText(
        prompt: observationDigestPrompt(
          subject: subject,
          month: month,
          notes: notes,
          said: said,
          earlier: holdsMore ? earlier.text : null,
        ),
        systemMessage: systemMessage,
        model: model,
        provider: provider,
        temperature: _temperature,
        maxCompletionTokens: maxDigestTokens,
        geminiThinkingMode: GeminiThinkingMode.minimal,
        reasoningEffort: ReasoningEffort.minimal,
        attribution: OneShotGenerationAttribution(
          workType: AiWorkType.internalInference,
          triggerType: AiTriggerType.automatic,
          automationId: kind.automationId,
          automationDisplayName: kind.automationDisplayName,
          interactionContext: AiCapturedContext(agentId: agentId),
        ),
      )).trim();
      if (written.isEmpty) {
        throw const FormatException('observation digest returned no text');
      }
      final text = TextChunker.truncateToTokens(
        written,
        observationDigestTextTokens,
      );
      final digest = ObservationDigest(
        month: month,
        noteIds: {...?earlier?.noteIds, ...notes.map((n) => n.id)}.toList(),
        text: text,
        writtenAt: clock.now(),
        // Every check-in of the month as it reads now, the ones past the
        // evidence budget too: the call saw as much as it is ever given.
        // Not the earlier keys: a superseded wording is no longer evidence.
        checkedCheckInIds: said.map(observationCheckKey).toList(),
      );
      await _persist(agentId, digest);
      return digest;
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'observationDigest',
        message: 'observation digest failed for $month',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> _persist(String agentId, ObservationDigest digest) async {
    final id = kind.id(agentId, digest.month);
    final payloadId = '$id:payload';
    await _syncService.runInTransaction(() async {
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: payloadId,
          agentId: agentId,
          createdAt: digest.writtenAt,
          vectorClock: null,
          content: digest.toContent(),
        ),
      );
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: id,
          agentId: agentId,
          threadId: id,
          // An action, like the check-in digests: as an observation it would
          // count among the notes it digests, and the retention sweep, which
          // forgets observations after 180 days, would forget it too.
          kind: AgentMessageKind.action,
          createdAt: digest.writtenAt,
          vectorClock: null,
          metadata: AgentMessageMetadata(toolName: kind.toolName),
          contentEntryId: payloadId,
        ),
      );
    });
  }
}

/// The prompt one month's digest is written from: the [subject] line, the month, the
/// [earlier] digest of it when a late note is folded in, and its [notes]
/// oldest first, critical ones marked.
String observationDigestPrompt({
  required String subject,
  required String month,
  required List<RecalledObservation> notes,
  List<ObservationEvidence> said = const [],
  String? earlier,
}) {
  final buffer = StringBuffer()
    ..writeln(subject)
    ..writeln()
    ..writeln(
      'Month: $month, ${notes.length} notes, oldest first. '
      'Word limit: $observationDigestWords.',
    );
  if (earlier != null) {
    buffer
      ..writeln()
      ..writeln(
        'Your earlier digest of this month, which may cover notes no longer '
        'listed — keep what it says'
        '${said.isEmpty ? '' : ', unless what the person said contradicts it'}:',
      )
      ..writeln(earlier);
  }
  buffer.writeln();
  if (notes.isEmpty && earlier != null && said.isNotEmpty) {
    buffer
      ..writeln(
        'No notes of this month are left. Write the earlier digest again, '
        'changing only what their words below contradict. Add no new '
        'sentence.',
      )
      ..writeln();
  }
  for (final note in notes) {
    final day = note.at.toLocal().toIso8601String().substring(0, 10);
    final mark = note.priority == ObservationPriority.critical
        ? ' (critical)'
        : '';
    buffer.writeln('$day$mark: ${note.text}');
  }
  if (said.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln(
        'What the person said that month, in their own words, oldest '
        'first. Evidence for checking the claims above only — do not '
        'summarise it:',
      );
    // Less the date each line opens with, so an even share of the budget
    // really does list every check-in.
    final perEntry = (observationEvidenceTokenBudget ~/ said.length - 10).clamp(
      observationEvidenceEntryFloorTokens,
      observationEvidenceEntryTokens,
    );
    var spent = 0;
    var listed = 0;
    for (final checkIn in said) {
      final day = checkIn.at.toLocal().toIso8601String().substring(
        0,
        10,
      );
      final line =
          '$day: '
          '${TextChunker.truncateToTokens(checkIn.text, perEntry)}';
      final cost = TextChunker.estimateTokens(line);
      if (spent + cost > observationEvidenceTokenBudget) break;
      spent += cost;
      listed++;
      buffer.writeln(line);
    }
    if (listed < said.length) {
      buffer.writeln('(${said.length - listed} more not shown)');
    }
  }
  return buffer.toString();
}
