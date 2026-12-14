import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/memory/memory_links.dart';
import 'package:lotti/features/agents/projection/compaction_summary.dart';
import 'package:lotti/features/agents/projection/content_digest.dart';
import 'package:lotti/features/agents/projection/decision_events.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/projection/summary_sections.dart';
import 'package:lotti/features/agents/sync/agent_input_capture_service.dart';
import 'package:lotti/features/agents/sync/agent_log_compactor.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart' show ChatMessage;

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai/benchmark/offline_request.dart';
import '../../ai/benchmark/request_prefix.dart';
import '../test_data/entity_factories.dart';
import 'in_memory_agent_repository.dart';

const _agentId = 'agent-1';

extension on AgentLogCompactor {
  Future<String?> maybeCompact({
    required String agentId,
    required int budget,
    required AgentSummarizer summarize,
    required DateTime at,
    int? retainTokens,
    String? threadId,
    String? runKey,
  }) async => (await compactAndAssemble(
    agentId: agentId,
    budget: budget,
    summarize: summarize,
    at: at,
    retainTokens: retainTokens,
    threadId: threadId,
    runKey: runKey,
  )).newSummaryId;

  Future<String> assembleContext(String agentId) async =>
      (await assembleContextDetailed(agentId)).text;
}

void main() {
  setUpAll(registerAllFallbackValues);

  late InMemoryAgentRepository repo;
  late AgentSyncService sync;
  late AgentInputCaptureService capture;
  late AgentLogCompactor compactor;
  late List<({int count, String? prior})> summarizeCalls;

  Future<String> stubSummarize({
    required List<RenderedSource> sources,
    String? priorSummary,
  }) async {
    summarizeCalls.add((count: sources.length, prior: priorSummary));
    return 'SUMMARY(${sources.length})';
  }

  setUp(() {
    repo = InMemoryAgentRepository()..seed([makeTestState(agentId: _agentId)]);
    final vc = MockVectorClockService();
    var counter = 0;
    when(
      () => vc.getNextVectorClock(
        previous: any(named: 'previous'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async => VectorClock({'h1': ++counter}));
    final outbox = MockOutboxService();
    when(() => outbox.enqueueMessage(any())).thenAnswer((_) async {});
    sync = AgentSyncService(
      repository: repo,
      outboxService: outbox,
      vectorClockService: vc,
    );
    capture = AgentInputCaptureService(syncService: sync);
    compactor = AgentLogCompactor(syncService: sync);
    summarizeCalls = [];
  });

  RenderedSource src(String entryId, String text, {required int day}) =>
      RenderedSource(
        contentEntryId: entryId,
        sourceCreatedAt: DateTime.utc(2024, 3, day),
        content: {'text': text},
      );

  /// A capture another device wrote at [day] and this one receives by sync:
  /// stamped by that device's clock, not after this device's log.
  Future<void> arrivesFromPeer(RenderedSource source, int day) async {
    final at = DateTime.utc(2024, 3, day);
    final digest = ContentDigest.of(source.content);
    await repo.upsertEntity(
      AgentDomainEntity.agentMessagePayload(
        id: digest,
        agentId: AgentInputCaptureService.sharedContentAgentId,
        createdAt: at,
        vectorClock: null,
        content: source.content,
      ),
    );
    await repo.upsertLink(
      AgentLink.messagePayload(
        id: 'peer-${source.contentEntryId}-$day',
        fromId: _agentId,
        toId: digest,
        createdAt: at,
        updatedAt: at,
        vectorClock: null,
        contentEntryId: source.contentEntryId,
        sourceCreatedAt: source.sourceCreatedAt,
      ),
    );
  }

  Future<void> captureAll(List<RenderedSource> sources, int day) =>
      capture.captureWakeInputs(
        agentId: _agentId,
        sources: sources,
        at: DateTime.utc(2024, 3, day),
      );

  Future<String?> compact({required int budget, int? retain, int day = 20}) =>
      compactor.maybeCompact(
        agentId: _agentId,
        budget: budget,
        retainTokens: retain,
        summarize: stubSummarize,
        at: DateTime.utc(2024, 3, day),
      );

  /// The token cost the compactor assigns a captured `{'text': ...}` payload —
  /// used to pick budgets relative to real entry sizes instead of guessing.
  int tokensOf(String text) =>
      TextChunker.estimateTokens(jsonEncode({'text': text}));

  List<AgentMessageEntity> summaryMessages() =>
      repo.messages.where((m) => m.kind == AgentMessageKind.summary).toList();

  /// The read-side view the prompt assembly derives: the active checkpoint
  /// (if any) and stable labels for the visible event tail after its cutoff.
  Future<({SummaryCheckpoint? checkpoint, List<String> tailEntryIds})>
  activeView() async {
    final log = projectInputEvents(
      messages: repo.messages,
      links: repo.links,
    );
    final checkpoint = selectActiveSummary(
      summaries: await compactor.loadSummaries(_agentId),
      log: log,
    );
    final tail = visibleTailEvents(log: log, cutoff: checkpoint?.cutoff);
    return (
      checkpoint: checkpoint,
      tailEntryIds: [
        for (final event in tail)
          if (event.inlineContent?['entryType'] == 'retraction')
            'retraction:${event.inlineContent?['sourceEntryId']}'
          else
            event.contentEntryId,
      ],
    );
  }

  // A fully isolated harness — Glados re-runs its body many times, so
  // property tests must not share the setUp's accumulating repo/compactor.
  ({
    AgentInputCaptureService capture,
    AgentLogCompactor compactor,
  })
  buildHarness() {
    final harnessRepo = InMemoryAgentRepository()
      ..seed([makeTestState(agentId: _agentId)]);
    final vc = MockVectorClockService();
    var counter = 0;
    when(
      () => vc.getNextVectorClock(
        previous: any(named: 'previous'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async => VectorClock({'h1': ++counter}));
    final outbox = MockOutboxService();
    when(() => outbox.enqueueMessage(any())).thenAnswer((_) async {});
    final harnessSync = AgentSyncService(
      repository: harnessRepo,
      outboxService: outbox,
      vectorClockService: vc,
    );
    return (
      capture: AgentInputCaptureService(syncService: harnessSync),
      compactor: AgentLogCompactor(syncService: harnessSync),
    );
  }

  test('returns null when nothing is captured', () async {
    expect(await compact(budget: 0), isNull);
    expect(summaryMessages(), isEmpty);
  });

  test('assembleContext is empty before anything is captured', () async {
    expect(await compactor.assembleContext(_agentId), isEmpty);
  });

  test(
    'assembleContext renders the active summary above the uncovered tail',
    () async {
      await captureAll([
        src('e1', 'alpha', day: 1),
        src('e2', 'beta', day: 2),
        src('e3', 'gamma', day: 3),
      ], 10);
      await compact(budget: 0); // folds e1,e2 into a summary; tail = [e3]

      final context = await compactor.assembleContext(_agentId);
      expect(context, contains('Summary of earlier activity'));
      expect(context, contains('SUMMARY(2)'));
      expect(context, contains('gamma')); // uncovered tail rendered verbatim
      expect(context, isNot(contains('alpha'))); // folded away into the summary
      expect(context, isNot(contains('beta')));
    },
  );

  test(
    'assembleContext orders the uncovered tail by time then entry id',
    () async {
      // e2 and e3 share a timestamp, so the chronological tiebreak orders them by
      // entry id; no compaction keeps all three as the verbatim tail.
      await captureAll([
        src('e1', 'alpha', day: 1),
        src('e3', 'charlie', day: 3),
        src('e2', 'bravo', day: 3),
      ], 10);

      final context = await compactor.assembleContext(_agentId);
      expect(context.indexOf('alpha'), lessThan(context.indexOf('bravo')));
      expect(context.indexOf('bravo'), lessThan(context.indexOf('charlie')));
    },
  );

  test(
    'a dense payload folds before the newest correction on a measured route',
    () async {
      final ids = 'a4d621ad-4384-41c5-91ed-d6edd12b214e' * 20;
      await captureAll([
        src('e1', 'references: $ids', day: 1),
        src('e2', 'Keep the appointment on Friday', day: 2),
      ], 10);
      expect(await compact(budget: 300), isNull);
      compactor = AgentLogCompactor(
        syncService: sync,
        estimateTailTokens: estimateStructuredTokens,
      );
      expect(await compact(budget: 300), isNotNull);
      final view = await activeView();
      expect(view.checkpoint!.coveredSources.keys, ['e1']);
      expect(view.tailEntryIds, ['e2']);
      expect(
        await compactor.assembleContext(_agentId),
        contains('Keep the appointment on Friday'),
      );
    },
  );

  test('does not compact when the tail fits the budget', () async {
    await captureAll([src('e1', 'a', day: 1), src('e2', 'b', day: 2)], 10);
    expect(await compact(budget: 100000), isNull);
    expect(summaryMessages(), isEmpty);
  });

  test('hysteresis: no fold while the tail fits the trigger, even above the '
      'retain mark', () async {
    await captureAll([src('e1', 'a', day: 1), src('e2', 'b', day: 2)], 10);
    // The retain (low) watermark is irrelevant until the trigger (high)
    // watermark is exceeded — between folds, wakes are pure reads and the
    // prompt's summary block stays byte-stable (prefix-cache friendly).
    expect(await compact(budget: 100000, retain: 0), isNull);
    expect(summaryMessages(), isEmpty);
  });

  test(
    'folds down to the retain watermark once the trigger is exceeded',
    () async {
      await captureAll([
        src('e1', 'alpha alpha alpha', day: 1),
        src('e2', 'bravo bravo bravo', day: 2),
        src('e3', 'charlie charlie', day: 3),
      ], 10);
      // Trigger chosen so a fold-to-trigger would fold ONLY e1 (e2+e3 still
      // fit), but the retain watermark folds deeper — e1 AND e2 — leaving
      // headroom so the next wakes do not immediately re-summarize.
      final budget =
          tokensOf('bravo bravo bravo') + tokensOf('charlie charlie');
      expect(await compact(budget: budget, retain: 0), isNotNull);
      expect(summarizeCalls.single.count, 2); // e1 + e2 folded, not just e1

      final view = await activeView();
      expect(view.checkpoint!.coveredSources.keys.toSet(), {'e1', 'e2'});
      expect(view.tailEntryIds, ['e3']);
    },
  );

  test('a retain at or above the trigger folds only to the trigger', () async {
    await captureAll([
      src('e1', 'alpha alpha alpha', day: 1),
      src('e2', 'bravo bravo bravo', day: 2),
      src('e3', 'charlie charlie', day: 3),
    ], 10);
    final budget = tokensOf('bravo bravo bravo') + tokensOf('charlie charlie');
    // Degenerate watermarks (retain >= trigger) fall back to fold-to-trigger.
    expect(await compact(budget: budget, retain: budget), isNotNull);
    expect(summarizeCalls.single.count, 1); // only e1

    final view = await activeView();
    expect(view.checkpoint!.coveredSources.keys.toSet(), {'e1'});
    expect(view.tailEntryIds, ['e2', 'e3']);
  });

  test(
    'folds the oldest sources into a summary when the tail overflows',
    () async {
      await captureAll([
        src('e1', 'a', day: 1),
        src('e2', 'b', day: 2),
        src('e3', 'c', day: 3),
      ], 10);

      // budget 0 ⇒ fold everything but the newest entry.
      final summaryId = await compact(budget: 0);
      expect(summaryId, isNotNull);
      expect(summaryMessages(), hasLength(1));

      // The summarizer saw the two oldest sources, no prior summary.
      expect(summarizeCalls.single.count, 2);
      expect(summarizeCalls.single.prior, isNull);

      final checkpoints = await compactor.loadSummaries(_agentId);
      expect(checkpoints.single.coveredSources.keys.toSet(), {'e1', 'e2'});

      final view = await activeView();
      expect(view.checkpoint!.summaryText, 'SUMMARY(2)');
      expect(view.tailEntryIds, ['e3']); // newest stays verbatim
    },
  );

  test(
    'a second compaction folds in the prior summary and grows coverage',
    () async {
      await captureAll([
        src('e1', 'a', day: 1),
        src('e2', 'b', day: 2),
        src('e3', 'c', day: 3),
      ], 10);
      await compact(budget: 0); // covers {e1,e2}, tail [e3]

      // More content arrives — pass the full current set so nothing is retracted.
      await captureAll([
        src('e1', 'a', day: 1),
        src('e2', 'b', day: 2),
        src('e3', 'c', day: 3),
        src('e4', 'd', day: 4),
        src('e5', 'e', day: 5),
      ], 11);

      final summaryId = await compact(
        budget: 0,
        day: 21,
      ); // folds e3,e4; keep e5
      expect(summaryId, isNotNull);
      expect(summaryMessages(), hasLength(2));

      // The second summarization received the prior summary text.
      expect(summarizeCalls.last.prior, 'SUMMARY(2)');

      final view = await activeView();
      expect(view.checkpoint!.coveredSources.keys.toSet(), {
        'e1',
        'e2',
        'e3',
        'e4',
      });
      expect(view.tailEntryIds, ['e5']);
    },
  );

  test('an edit of folded content keeps the checkpoint and appends an '
      'edited line to the tail', () async {
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 10);
    await compact(budget: 0); // covers {e1,e2}, tail [e3]

    // e1 is edited after the fold: a NEW event appends; the checkpoint stays
    // active (no full-tail re-expansion as under state-shaped coverage).
    await captureAll([
      src('e1', 'alpha REVISED', day: 1),
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 11);

    final view = await activeView();
    expect(view.checkpoint, isNotNull);
    expect(view.tailEntryIds, ['e3', 'e1']); // edit appended after the tail

    final context = await compactor.assembleContext(_agentId);
    expect(context, contains('SUMMARY(2)'));
    expect(context, contains('(id: e1, entry, edited) alpha REVISED'));
    // The folded original does not resurface verbatim.
    expect(context.indexOf('gamma'), lessThan(context.indexOf('alpha')));
  });

  test('an edit within the tail appends; the original line stays', () async {
    await captureAll([src('e1', 'first wording', day: 1)], 10);
    await captureAll([src('e1', 'second wording', day: 1)], 11);

    final context = await compactor.assembleContext(_agentId);
    expect(context, contains('(id: e1, entry) first wording'));
    expect(context, contains('(id: e1, entry, edited) second wording'));
    expect(
      context.indexOf('first wording'),
      lessThan(context.indexOf('second wording')),
    );
  });

  test('a retraction of covered content keeps the checkpoint and appends a '
      'retraction line', () async {
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 10);
    await compact(budget: 0); // covers {e1,e2}, tail [e3]

    // e1 is deleted: the wake re-captures without it → retraction event.
    await captureAll([
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 11);

    final view = await activeView();
    expect(view.checkpoint, isNotNull);
    expect(view.tailEntryIds, ['e3', 'retraction:e1']);

    final context = await compactor.assembleContext(_agentId);
    expect(context, contains('SUMMARY(2)'));
    expect(context, isNot(contains('alpha')));
    expect(context, contains('gamma'));
    expect(
      context,
      contains(
        '(id: e1, retraction) '
        'no longer appears in the current task context',
      ),
    );
  });

  /// Seeds an observation (payload + message) directly into the repo, the
  /// shape `record_observations` persists.
  Future<void> seedObservation(String id, String text, {required int day}) {
    repo.seed([
      AgentDomainEntity.agentMessagePayload(
        id: 'pl-$id',
        agentId: _agentId,
        createdAt: DateTime.utc(2024, 3, day),
        vectorClock: null,
        content: <String, Object?>{'text': text},
      ),
      AgentDomainEntity.agentMessage(
        id: id,
        agentId: _agentId,
        threadId: id,
        kind: AgentMessageKind.observation,
        createdAt: DateTime.utc(2024, 3, day),
        vectorClock: null,
        contentEntryId: 'pl-$id',
        metadata: const AgentMessageMetadata(),
      ),
    ]);
    return Future.value();
  }

  test('the assembled context is append-only across wakes: each earlier '
      'context is a byte prefix of the next', () async {
    // The provider prefix-cache invariant, end to end: between folds, new
    // events (captures, edits, observations, retractions) may only APPEND
    // bytes to the assembled task log — never change existing ones.
    await captureAll([src('e1', 'first note', day: 1)], 10);
    final first = await compactor.assembleContext(_agentId);

    await seedObservation('obs-1', 'a private note', day: 11);
    await captureAll([
      src('e1', 'first note', day: 1),
      src('e2', 'second note', day: 12),
    ], 12);
    final second = await compactor.assembleContext(_agentId);

    // An EDIT also only appends (the original line is frozen).
    await captureAll([
      src('e1', 'first note REVISED', day: 1),
      src('e2', 'second note', day: 12),
    ], 13);
    final third = await compactor.assembleContext(_agentId);

    // A RETRACTION also only appends; the prior captured line is retained as
    // historical evidence, followed by the explicit correction signal.
    await captureAll([src('e1', 'first note REVISED', day: 1)], 14);
    final fourth = await compactor.assembleContext(_agentId);

    expect(second, startsWith(first));
    expect(third, startsWith(second));
    expect(fourth, startsWith(third));
    expect(third, contains('(id: e1, entry, edited) first note REVISED'));
    expect(
      fourth,
      contains(
        '(id: e2, retraction) '
        'no longer appears in the current task context',
      ),
    );
  });

  test('a late-arriving pre-cutoff event (sync) re-expands the tail and the '
      'next fold re-covers it', () async {
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 10);
    // Isolate only the production log projection in a fixed user message.
    RequestSnapshot logRequest(String text) =>
        OfflineRequest(messages: [ChatMessage.user(text)]).openAI();
    final initial = logRequest(await compactor.assembleContext(_agentId));
    await expectLater(
      compactor.maybeCompact(
        agentId: _agentId,
        budget: 0,
        at: DateTime.utc(2024, 3, 19),
        summarize: ({required sources, priorSummary}) async =>
            throw StateError('rejected'),
      ),
      throwsStateError,
    );
    final preserved = logRequest(await compactor.assembleContext(_agentId))
        .compare(initial, RequestPhase.opening);
    reportPrefix(PrefixScenario.rejectedFold, preserved);
    expect(preserved.sharedBytes, initial.bytes);

    await compact(budget: 0); // covers {e1,e2}, cutoff at day 10, tail [e3]
    final folded = await compactor.assembleContext(_agentId);
    expect(folded, contains('SUMMARY(2)'));

    // Another device captured e-late BEFORE this device folded (capture time
    // day 8 < cutoff day 10) and it syncs in now: it is in neither the prose
    // nor the post-cutoff tail, so the checkpoint must die.
    await arrivesFromPeer(src('e-late', 'late from other device', day: 4), 8);

    final reExpanded = await compactor.assembleContext(_agentId);
    expect(reExpanded, isNot(contains('SUMMARY(2)')));
    expect(reExpanded, contains('late from other device'));
    final expanded = logRequest(reExpanded)
        .compare(logRequest(folded), RequestPhase.opening);
    reportPrefix(PrefixScenario.lateSync, expanded);
    expect(expanded.firstChanged, RequestSection.messages);
    expect(reExpanded, contains('alpha')); // full verbatim re-expansion
    expect(reExpanded, contains('gamma'));

    // The next fold re-covers everything including the late arrival, and the
    // new checkpoint is complete again.
    await compact(budget: 0, day: 21);
    final refolded = await compactor.assembleContext(_agentId);
    expect(refolded, contains('Summary of earlier activity'));
    expect(refolded, isNot(contains('late from other device')));
    final recovered = logRequest(refolded)
        .compare(logRequest(reExpanded), RequestPhase.opening);
    reportPrefix(PrefixScenario.refold, recovered);
    expect(recovered.bytes, lessThan(expanded.bytes));
    expect(refolded, contains('gamma')); // newest stays verbatim

    final view = await activeView();
    expect(view.checkpoint!.coveredSources.keys, contains('e-late'));
  });

  // ADR 0071, specs/tla/LogCompaction.tla NoLostContext: the checkpoint keyed
  // coverage by source alone, so another device's edit of a covered source,
  // captured before this fold and synced after it, stayed hidden for good.
  test('a late-arriving edit of a folded source before the cutoff re-expands '
      'the tail instead of vanishing', () async {
    await captureAll([src('e1', 'alpha', day: 1)], 1);
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 10);
    await compact(budget: 0); // covers {e1, e2}, cutoff at day 10
    expect(await compactor.assembleContext(_agentId), contains('SUMMARY(2)'));

    // The other device edited e1 at day 8 — after the folded version (day 1),
    // before the cutoff — and it syncs in now.
    await arrivesFromPeer(src('e1', 'alpha edited elsewhere', day: 1), 8);

    final reExpanded = await compactor.assembleContext(_agentId);
    expect(reExpanded, isNot(contains('SUMMARY(2)')));
    expect(reExpanded, contains('alpha edited elsewhere'));
  });

  test('assembleContextAsOf re-derives a past view byte-identically after '
      'later appends and folds', () async {
    // Wake 1's view: a fold covering {e1,e2}, tail [e3].
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 10);
    await compact(budget: 0);
    final wake1 = await compactor.assembleContextDetailed(_agentId);
    expect(wake1.activeSummaryId, isNotNull);
    expect(wake1.lastEventPosition, isNotNull);

    // History moves on: new content, an edit, an observation, another fold.
    await seedObservation('obs-1', 'later note', day: 12);
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta REVISED', day: 2),
      src('e3', 'gamma', day: 3),
      src('e4', 'delta', day: 13),
    ], 13);
    await compact(budget: 0, day: 14);
    final nowView = await compactor.assembleContext(_agentId);
    expect(nowView, isNot(wake1.text));

    // The pinned marker reproduces wake 1's exact block.
    final reconstructed = await compactor.assembleContextAsOf(
      _agentId,
      summaryId: wake1.activeSummaryId,
      until: wake1.lastEventPosition,
    );
    expect(reconstructed, wake1.text);
  });

  test('assembleContextAsOf preserves content retracted AFTER the wake — the '
      'append-only log keeps the past render intact', () async {
    await captureAll([
      src('e1', 'sensitive note', day: 1),
      src('e2', 'other note', day: 2),
    ], 10);
    final wake1 = await compactor.assembleContextDetailed(_agentId);
    expect(wake1.text, contains('sensitive note'));

    // The user deletes e1 after the wake (re-capture without it). The
    // retraction is appended past wake 1's boundary, so it never reaches back
    // into the pinned reconstruction — retractions document later state, they
    // do not retroactively redact what an earlier wake saw.
    await captureAll([src('e2', 'other note', day: 2)], 11);

    // The retraction really landed: the current view carries a retraction
    // marker for e1, so the historical check below proves the append-only
    // boundary, not a missing delete.
    final view = await activeView();
    expect(view.tailEntryIds, contains('retraction:e1'));

    final reconstructed = await compactor.assembleContextAsOf(
      _agentId,
      summaryId: wake1.activeSummaryId,
      until: wake1.lastEventPosition,
    );
    expect(reconstructed, wake1.text);
    expect(reconstructed, contains('sensitive note'));
    expect(reconstructed, contains('other note'));
  });

  test('decision events share the substrate: they interleave, render with '
      'IDs, and fold', () async {
    await captureAll([src('e1', 'user note', day: 9)], 9);
    await captureAll([
      src('e1', 'user note', day: 9),
      src('e2', 'newest note', day: 12),
    ], 12);

    final decisionCompactor = AgentLogCompactor(
      syncService: sync,
      inlineEvents: decisionEventsFromLedger([
        LedgerEntry(
          changeSetId: 'cs-1',
          itemIndex: 0,
          toolName: 'set_task_title',
          args: const {},
          humanSummary: 'Set title to "X"',
          fingerprint: 'set_task_title:42',
          status: ChangeItemStatus.confirmed,
          createdAt: DateTime.utc(2024, 3, 10),
          resolvedAt: DateTime.utc(2024, 3, 11),
          resolvedBy: DecisionActor.user,
          verdict: ChangeDecisionVerdict.confirmed,
        ),
      ]),
    );

    final context = await decisionCompactor.assembleContext(_agentId);
    expect(
      context,
      contains(
        '(id: cs-1:0, decision) [fp=set_task_title:42] ✓ `set_task_title`: '
        'Set title to "X" — confirmed by user',
      ),
    );
    // Event order: capture(day 9) < decision(day 11) < capture(day 12).
    expect(
      context.indexOf('user note'),
      lessThan(context.indexOf('(id: cs-1:0, decision)')),
    );
    expect(
      context.indexOf('(id: cs-1:0, decision)'),
      lessThan(context.indexOf('newest note')),
    );

    // budget 0 ⇒ fold everything but the newest event: the capture AND the
    // decision fold into the summary by the same watermarks.
    expect(
      await decisionCompactor.maybeCompact(
        agentId: _agentId,
        budget: 0,
        summarize: stubSummarize,
        at: DateTime.utc(2024, 3, 13),
      ),
      isNotNull,
    );
    expect(summarizeCalls.single.count, 2);

    final folded = await decisionCompactor.assembleContext(_agentId);
    expect(folded, contains('SUMMARY(2)'));
    expect(folded, isNot(contains('(id: cs-1:0, decision)')));
    expect(folded, contains('newest note'));
  });

  test(
    'observations interleave with captured content and expose IDs',
    () async {
      await captureAll([src('e1', 'user note', day: 9)], 9);
      await seedObservation('obs-1', 'I noticed the scope changed.', day: 11);
      await captureAll([
        src('e1', 'user note', day: 9),
        src('e2', 'later user note', day: 12),
      ], 12);

      final context = await compactor.assembleContext(_agentId);
      expect(
        context,
        contains(
          '(id: obs-1, observation) I noticed the scope changed.',
        ),
      );
      // Single substrate, event order: capture(day 9) < observation(day 11)
      // < capture(day 12).
      expect(
        context.indexOf('user note'),
        lessThan(context.indexOf('I noticed')),
      );
      expect(
        context.indexOf('I noticed'),
        lessThan(context.indexOf('later user note')),
      );
    },
  );

  test('observations fold into summaries by the same watermarks', () async {
    await captureAll([src('e1', 'alpha', day: 1)], 10);
    await seedObservation('obs-1', 'an old private note', day: 11);
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'omega', day: 12),
    ], 12);

    // budget 0 ⇒ fold everything but the newest event (e2's capture).
    expect(await compact(budget: 0, day: 13), isNotNull);
    // The summarizer folded the capture AND the observation.
    expect(summarizeCalls.single.count, 2);

    final context = await compactor.assembleContext(_agentId);
    expect(context, contains('SUMMARY(2)'));
    expect(context, isNot(contains('an old private note')));
    expect(context, contains('omega'));
  });

  test('a retraction of tail-only content keeps its line and appends the '
      'retraction', () async {
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta', day: 2),
      src('e3', 'gamma', day: 3),
    ], 10);
    await compact(budget: 0); // covers {e1,e2}, tail [e3]

    // e3 (uncovered) is deleted.
    await captureAll([
      src('e1', 'alpha', day: 1),
      src('e2', 'beta', day: 2),
    ], 11);

    final view = await activeView();
    expect(view.checkpoint, isNotNull);
    expect(view.tailEntryIds, ['e3', 'retraction:e3']);

    final context = await compactor.assembleContext(_agentId);
    expect(context, contains('SUMMARY(2)'));
    expect(context, contains('gamma'));
    expect(
      context,
      contains(
        '(id: e3, retraction) '
        'no longer appears in the current task context',
      ),
    );
  });

  test(
    'loadSummaries skips checkpoints whose payload is missing or has the '
    'wrong entity type',
    () async {
      final at = DateTime.utc(2024, 3, 10);
      // Summary message pointing at a payload id that does not exist.
      await repo.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: 'sum-missing',
          agentId: _agentId,
          threadId: 'sum-missing',
          kind: AgentMessageKind.summary,
          createdAt: at,
          vectorClock: null,
          contentEntryId: 'no-such-payload',
          metadata: const AgentMessageMetadata(),
        ),
      );
      // Summary message whose contentEntryId resolves to a NON-payload
      // entity (the seeded agent state).
      final stateId = repo.entities.whereType<AgentStateEntity>().single.id;
      await repo.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: 'sum-wrong-type',
          agentId: _agentId,
          threadId: 'sum-wrong-type',
          kind: AgentMessageKind.summary,
          createdAt: at,
          vectorClock: null,
          contentEntryId: stateId,
          metadata: const AgentMessageMetadata(),
        ),
      );

      // Both rows are silently skipped — no checkpoint, no crash.
      expect(await compactor.loadSummaries(_agentId), isEmpty);
    },
  );

  test(
    'a re-produced checkpoint payload dedupes by content digest: the '
    'payload write is skipped, only a new summary message is appended',
    () async {
      await captureAll([src('e1', 'alpha', day: 1)], 1);
      await captureAll([src('e2', 'beta', day: 2)], 2);

      // First compaction folds e1 and writes checkpoint payload D.
      final budget = tokensOf('beta');
      expect(await compact(budget: budget), isNotNull);
      final firstSummary = summaryMessages().single;
      final payloadId = firstSummary.contentEntryId!;
      final payloadWritesAfterFirst = repo.entityWriteCount(payloadId);

      // Soft-delete the summary message: the checkpoint disappears from the
      // active view, but the content-addressed payload D stays.
      await repo.upsertEntity(
        firstSummary.copyWith(deletedAt: DateTime.utc(2024, 3, 21)),
      );

      // Re-compacting the identical log re-derives the identical payload
      // content → same digest → the `getEntity(payloadId) == null` guard
      // skips the write (ADR 0017 convergence), while a fresh summary
      // message still lands.
      expect(await compact(budget: budget, day: 22), isNotNull);

      expect(
        repo.entityWriteCount(payloadId),
        payloadWritesAfterFirst,
        reason: 'duplicate payload content must not be re-written',
      );
      final liveSummaries = summaryMessages()
          .where((m) => m.deletedAt == null)
          .toList();
      expect(liveSummaries, hasLength(1));
      expect(liveSummaries.single.contentEntryId, payloadId);
      expect(liveSummaries.single.id, isNot(firstSummary.id));
    },
  );

  group('deferred inline events (lazy capture content)', () {
    // Mirrors `dayCaptureEvents`: position + id are eager, transcript resolves
    // on demand so a long-lived agent never reloads its whole history.
    InputEvent deferredCapture(String id, {required int day}) =>
        InputEvent.inlineDeferred(
          position: EventPosition(
            at: DateTime.utc(2024, 3, day, 0, 1),
            sourceAt: DateTime.utc(2024, 3, day),
            key: 'capture|$id',
          ),
          contentEntryId: id,
          sourceCreatedAt: DateTime.utc(2024, 3, day),
        );

    test(
      'the read path resolves content ONLY for the post-cutoff tail; covered '
      'captures stay covered without ever reloading their transcript',
      () async {
        final resolvedIds = <String>[];
        Future<Map<String, Object?>?> resolver(String id) async {
          resolvedIds.add(id);
          return <String, Object?>{'entryType': 'capture', 'text': 'body $id'};
        }

        final events = [
          deferredCapture('c1', day: 1),
          deferredCapture('c2', day: 2),
          deferredCapture('c3', day: 3),
        ];
        final c = AgentLogCompactor(
          syncService: sync,
          inlineEvents: events,
          resolveInlineContent: resolver,
        );

        // First fold covers {c1, c2}; tail = [c3]. (The fold legitimately reads
        // the folded sources once to summarize them.)
        expect(
          await c.maybeCompact(
            agentId: _agentId,
            budget: 0,
            summarize: stubSummarize,
            at: DateTime.utc(2024, 3, 20),
          ),
          isNotNull,
        );

        // The warm-wake invariant: a subsequent assembly reads ONLY the tail.
        resolvedIds.clear();
        final assembled = await c.assembleContextDetailed(_agentId);
        expect(resolvedIds, ['c3']);
        expect(assembled.text, contains('body c3'));
        expect(assembled.text, isNot(contains('body c1')));
        expect(assembled.text, isNot(contains('body c2')));

        // The checkpoint is still active even though c1/c2 content was never
        // reloaded — coverage is proven by id, not by content.
        final active = selectActiveSummary(
          summaries: await c.loadSummaries(_agentId),
          log: projectInputEvents(
            messages: repo.messages,
            links: repo.links,
            inlineEvents: events,
          ),
        );
        expect(active, isNotNull);
      },
    );

    // ADR 0071, specs/tla/LogCompaction.tla NoDeadCheckpoint: an event whose
    // content has not resolved yet (not synced) cannot be covered, so a fold
    // past it wrote a checkpoint its own log rejected, and every later wake
    // summarized the same tail again.
    test('a fold stops before the first event whose content did not resolve '
        'and its checkpoint is active', () async {
      Future<Map<String, Object?>?> resolver(String id) async => id == 'c2'
          ? null
          : <String, Object?>{'entryType': 'capture', 'text': 'body $id'};
      final events = [
        for (var day = 1; day <= 4; day++) deferredCapture('c$day', day: day),
      ];
      final c = AgentLogCompactor(
        syncService: sync,
        inlineEvents: events,
        resolveInlineContent: resolver,
      );

      final summaryId = await c.maybeCompact(
        agentId: _agentId,
        budget: 0,
        summarize: stubSummarize,
        at: DateTime.utc(2024, 3, 20),
      );

      expect(summaryId, isNotNull);
      expect(summarizeCalls.single.count, 1, reason: 'only c1 is folded');
      final active = selectActiveSummary(
        summaries: await c.loadSummaries(_agentId),
        log: projectInputEvents(
          messages: repo.messages,
          links: repo.links,
          inlineEvents: events,
        ),
      );
      expect(active?.id, summaryId);
      expect(active!.cutoff, events.first.position);
      expect(active.coveredSources.keys, ['c1']);
    });

    test('no fold when the oldest tail event did not resolve', () async {
      Future<Map<String, Object?>?> resolver(String id) async => id == 'c1'
          ? null
          : <String, Object?>{'entryType': 'capture', 'text': 'body $id'};
      final c = AgentLogCompactor(
        syncService: sync,
        inlineEvents: [
          for (var day = 1; day <= 3; day++) deferredCapture('c$day', day: day),
        ],
        resolveInlineContent: resolver,
      );

      final summaryId = await c.maybeCompact(
        agentId: _agentId,
        budget: 0,
        summarize: stubSummarize,
        at: DateTime.utc(2024, 3, 20),
      );

      expect(summaryId, isNull);
      expect(summarizeCalls, isEmpty);
      expect(summaryMessages(), isEmpty);
    });

    test(
      'a late-arriving deferred capture BEFORE the cutoff invalidates the '
      'checkpoint (convergence preserved without loading content)',
      () async {
        Future<Map<String, Object?>?> resolver(String id) async =>
            <String, Object?>{'entryType': 'capture', 'text': 'body $id'};

        final folded = [
          deferredCapture('c1', day: 1),
          deferredCapture('c2', day: 2),
          deferredCapture('c3', day: 3),
        ];
        final c = AgentLogCompactor(
          syncService: sync,
          inlineEvents: folded,
          resolveInlineContent: resolver,
        );
        // Covers {c1, c2}; cutoff at c2 (day 2).
        await c.maybeCompact(
          agentId: _agentId,
          budget: 0,
          summarize: stubSummarize,
          at: DateTime.utc(2024, 3, 20),
        );

        // A peer's capture lands at day 1 (before the cutoff) and is NOT in the
        // checkpoint's covered set. The completeness check keys on id, so it is
        // detected even though its transcript is never loaded.
        final withLateArrival = projectInputEvents(
          messages: repo.messages,
          links: repo.links,
          inlineEvents: [...folded, deferredCapture('c1b', day: 1)],
        );
        final active = selectActiveSummary(
          summaries: await c.loadSummaries(_agentId),
          log: withLateArrival,
        );
        expect(
          active,
          isNull,
          reason:
              'an uncovered pre-cutoff event must invalidate the checkpoint',
        );
      },
    );
  });

  group('summary sections (ADR 0174)', () {
    String words(int count, String word) => List.filled(count, word).join(' ');

    Future<Map<String, Object?>> activePayload() async {
      final active = (await activeView()).checkpoint!;
      return ((await repo.getEntity(active.contentDigest))!
              as AgentMessagePayloadEntity)
          .content;
    }

    test('a section past its limit is frozen; later folds carry it '
        'untouched, hand the model only the open section, and the prompt '
        'reads the sections under their days', () async {
      final priors = <String?>[];
      var call = 0;
      Future<String?> fold(int day) => compactor.maybeCompact(
        agentId: _agentId,
        budget: 0,
        at: DateTime.utc(2024, 3, day),
        summarize: ({required sources, priorSummary}) async {
          priors.add(priorSummary);
          call++;
          // The first fold overfills a section; the second starts the next.
          return call == 1
              ? words(summarySectionFreezeWords + 1, 'early')
              : 'Late facts.';
        },
      );

      await captureAll([
        src('e1', 'alpha', day: 1),
        src('e2', 'beta', day: 2),
      ], 10);
      await fold(11); // folds e1; tail = [e2]

      final first = await activePayload();
      final frozen = (first[SummarySections.frozenKey]! as List).single as Map;
      // Dated by when the entry entered the log — the 10th — not by when it
      // was written, the 1st: the day a period search would find it under.
      expect(frozen['from'], DateTime.utc(2024, 3, 10).toIso8601String());
      expect(frozen['to'], DateTime.utc(2024, 3, 10).toIso8601String());
      expect(first[SummarySections.openKey], isEmpty);
      // A single frozen section and nothing open: its text under its day.
      expect(first['summaryText'], startsWith('[2024-03-10]\nearly early'));

      await captureAll([
        src('e1', 'alpha', day: 1),
        src('e2', 'beta', day: 2),
        src('e3', 'gamma', day: 3),
      ], 12);
      await fold(13); // folds e2; tail = [e3]

      // The frozen section was never handed back to the model.
      expect(priors, [null, null]);
      final second = await activePayload();
      expect(
        second[SummarySections.frozenKey],
        first[SummarySections.frozenKey],
      );
      expect(second[SummarySections.openKey], 'Late facts.');
      expect(
        second[SummarySections.openFromKey],
        DateTime.utc(2024, 3, 10).toIso8601String(),
      );

      // The section's day is one a recall can ask for: the entry it covers
      // is found under it, and not under the day it was written.
      final byCaptureDay = await compactor.searchLog(
        _agentId,
        query: 'alpha',
        from: DateTime.utc(2024, 3, 10),
        before: DateTime.utc(2024, 3, 11),
      );
      expect(byCaptureDay.single.contentEntryId, 'e1');
      expect(
        await compactor.searchLog(
          _agentId,
          query: 'alpha',
          from: DateTime.utc(2024, 3),
          before: DateTime.utc(2024, 3, 2),
        ),
        isEmpty,
      );

      final context = await compactor.assembleContext(_agentId);
      expect(
        context.indexOf('[2024-03-10]'),
        lessThan(context.indexOf('[since 2024-03-10]\nLate facts.')),
      );
      expect(context, contains('gamma'));
    });

    test('a checkpoint written before sections is taken as one open '
        'section: its text is handed to the next fold as before', () async {
      await captureAll([
        src('e1', 'alpha', day: 1),
        src('e2', 'beta', day: 2),
      ], 10);
      await compact(budget: 0); // 'SUMMARY(1)', tail = [e2]

      // Strip the section fields, as a build before ADR 0174 stored it.
      final payload = (await activePayload()).map(MapEntry.new)
        ..remove(SummarySections.frozenKey)
        ..remove(SummarySections.openKey)
        ..remove(SummarySections.openFromKey);
      final summary = summaryMessages().single;
      await sync.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: 'legacy-payload',
          agentId: _agentId,
          createdAt: DateTime.utc(2024, 3, 10),
          vectorClock: null,
          content: payload,
        ),
      );
      await sync.upsertEntity(
        summary.copyWith(contentEntryId: 'legacy-payload'),
      );

      await captureAll([
        src('e1', 'alpha', day: 1),
        src('e2', 'beta', day: 2),
        src('e3', 'gamma', day: 3),
      ], 12);
      await compact(budget: 0, day: 13);

      expect(summarizeCalls.last.prior, 'SUMMARY(1)');
      final upgraded = await activePayload();
      expect(upgraded[SummarySections.frozenKey], isEmpty);
      expect(upgraded[SummarySections.openKey], 'SUMMARY(1)');
      expect(upgraded['summaryText'], 'SUMMARY(1)');
    });
  });

  group('searchLog (recall)', () {
    test('finds folded content the summary no longer shows verbatim', () async {
      await captureAll([
        src('e1', 'buy milk and eggs', day: 1),
        src('e2', 'call the dentist', day: 2),
        src('e3', 'review the Q3 report', day: 3),
      ], 10);
      await compact(budget: 0); // folds e1,e2 into the summary; tail = [e3]

      final folded = await compactor.searchLog(_agentId, query: 'milk');
      expect(folded.map((h) => h.contentEntryId), ['e1']);
      expect(folded.single.text, 'buy milk and eggs');

      final tail = await compactor.searchLog(_agentId, query: 'report');
      expect(tail.map((h) => h.contentEntryId), ['e3']);
    });

    test('term-AND, case-insensitive, newest-first, and limit', () async {
      await captureAll([
        src('e1', 'morning gym session', day: 1),
        src('e2', 'gym membership renewal', day: 2),
        src('e3', 'evening gym plan', day: 3),
      ], 10);

      // All three mention "gym"; results are newest-first, case-insensitive.
      final all = await compactor.searchLog(_agentId, query: 'GYM');
      expect(all.map((h) => h.contentEntryId), ['e3', 'e2', 'e1']);

      // All terms must appear (AND).
      final both = await compactor.searchLog(_agentId, query: 'gym renewal');
      expect(both.map((h) => h.contentEntryId), ['e2']);

      // limit caps the result, keeping the newest.
      final capped = await compactor.searchLog(
        _agentId,
        query: 'gym',
        limit: 1,
      );
      expect(capped.map((h) => h.contentEntryId), ['e3']);
    });

    test('a period keeps entries from its start up to, not including, its '
        'end — with keywords or alone', () async {
      // Each wake captures everything still linked: leaving a source out
      // would retract it.
      final sources = [
        src('e1', 'morning gym session', day: 1),
        src('e2', 'gym membership renewal', day: 2),
        src('e3', 'evening gym plan', day: 3),
        src('e4', 'call the dentist', day: 3),
      ];
      await captureAll(sources.sublist(0, 1), 1);
      await captureAll(sources.sublist(0, 2), 2);
      await captureAll(sources, 3);

      Future<List<String>> ids({
        String query = '',
        DateTime? from,
        DateTime? before,
      }) async => [
        for (final hit in await compactor.searchLog(
          _agentId,
          query: query,
          from: from,
          before: before,
        ))
          hit.contentEntryId,
      ];

      expect(await ids(query: 'gym', from: DateTime.utc(2024, 3, 2)), [
        'e3',
        'e2',
      ]);
      expect(await ids(query: 'gym', before: DateTime.utc(2024, 3, 3)), [
        'e2',
        'e1',
      ]);
      expect(
        await ids(
          from: DateTime.utc(2024, 3, 2),
          before: DateTime.utc(2024, 3, 3),
        ),
        ['e2'],
      );
      expect(
        (await ids(from: DateTime.utc(2024, 3, 3))).toSet(),
        {'e3', 'e4'},
      );
      expect(await ids(from: DateTime.utc(2024, 3, 4)), isEmpty);
    });

    test('empty and no-match queries return nothing', () async {
      await captureAll([src('e1', 'alpha', day: 1)], 10);
      expect(await compactor.searchLog(_agentId, query: '   '), isEmpty);
      expect(await compactor.searchLog(_agentId, query: 'zzz'), isEmpty);
    });

    test('resolves DEFERRED inline capture content on demand', () async {
      final event = InputEvent.inlineDeferred(
        position: EventPosition(
          at: DateTime.utc(2024, 3, 5, 0, 1),
          sourceAt: DateTime.utc(2024, 3, 5),
          key: 'capture|cap-x',
        ),
        contentEntryId: 'cap-x',
        sourceCreatedAt: DateTime.utc(2024, 3, 5),
      );
      final c = AgentLogCompactor(
        syncService: sync,
        inlineEvents: [event],
        resolveInlineContent: (_) async => <String, Object?>{
          'entryType': 'capture',
          'text': 'lazy transcript about taxes',
        },
      );

      final hits = await c.searchLog(_agentId, query: 'taxes');
      expect(hits.single.contentEntryId, 'cap-x');
      expect(hits.single.type, 'capture');
      expect(hits.single.text, 'lazy transcript about taxes');
    });

    test(
      'searches structured content with no text field by its JSON',
      () async {
        final event = InputEvent.inlineDeferred(
          position: EventPosition(
            at: DateTime.utc(2024, 3, 6, 0, 1),
            sourceAt: DateTime.utc(2024, 3, 6),
            key: 'capture|cap-json',
          ),
          contentEntryId: 'cap-json',
          sourceCreatedAt: DateTime.utc(2024, 3, 6),
        );
        final c = AgentLogCompactor(
          syncService: sync,
          inlineEvents: [event],
          resolveInlineContent: (_) async => <String, Object?>{
            'entryType': 'capture',
            'items': ['restock herring', 'oil the conveyor'],
          },
        );

        final hits = await c.searchLog(_agentId, query: 'herring');

        expect(hits.single.contentEntryId, 'cap-json');
        expect(
          hits.single.text,
          '{"entryType":"capture","items":["restock herring","oil the conveyor"]}',
        );
      },
    );
  });

  group('resolveByIds (follow a link)', () {
    test(
      'pulls up the requested entries newest-first, skipping unknowns',
      () async {
        await captureAll([
          src('e1', 'buy milk', day: 1),
          src('e2', 'call dentist', day: 2),
          src('e3', 'review report', day: 3),
        ], 10);

        final hits = await compactor.resolveByIds(_agentId, ids: {'e1', 'e3'});
        expect(hits.map((h) => h.contentEntryId), ['e3', 'e1']); // newest-first
        expect(
          await compactor.resolveByIds(_agentId, ids: {'ghost'}),
          isEmpty,
        );
      },
    );

    test('an empty id set short-circuits without scanning', () async {
      await captureAll([src('e1', 'note', day: 1)], 10);
      expect(await compactor.resolveByIds(_agentId, ids: const {}), isEmpty);
    });

    test('reaches entries already folded into the summary', () async {
      await captureAll([
        src('e1', 'buy milk and eggs', day: 1),
        src('e2', 'review the Q3 report', day: 2),
      ], 10);
      await compact(budget: 0); // folds e1 into the summary; tail = [e2]

      final hits = await compactor.resolveByIds(_agentId, ids: {'e1'});
      expect(hits.single.contentEntryId, 'e1');
      expect(hits.single.text, 'buy milk and eggs');
    });
  });

  group('author-time links on hits', () {
    test('searchLog validates outgoing links against the log', () async {
      await captureAll([src('cap1', 'standup with the team', day: 1)], 10);
      await seedObservation(
        'o1',
        'planning note [[relates:cap1]] [[relates:ghost]]',
        day: 11,
      );

      final hit = (await compactor.searchLog(
        _agentId,
        query: 'planning',
      )).single;
      final byTarget = {for (final l in hit.links) l.link.entryId: l};
      expect(byTarget['cap1']!.exists, isTrue);
      expect(byTarget['cap1']!.link.relation, LinkRelation.relates);
      expect(byTarget['ghost']!.exists, isFalse);
    });

    test('flags an entry superseded by a newer note', () async {
      await seedObservation('a', 'old gym plan', day: 1);
      await seedObservation('b', 'new gym plan [[supersedes:a]]', day: 2);

      final hits = await compactor.searchLog(_agentId, query: 'gym');
      final byId = {for (final h in hits) h.contentEntryId: h};
      expect(byId['a']!.supersededByEntryId, 'b');
      expect(byId['b']!.supersededByEntryId, isNull);
      // The superseding note carries the (existing) outgoing supersedes link.
      expect(byId['b']!.links.single.link.entryId, 'a');
      expect(byId['b']!.links.single.exists, isTrue);
    });

    test('entries without links expose an empty link list', () async {
      await captureAll([src('e1', 'just a plain capture', day: 1)], 10);
      final hit = (await compactor.searchLog(_agentId, query: 'plain')).single;
      expect(hit.links, isEmpty);
      expect(hit.supersededByEntryId, isNull);
    });

    test('extraKnownIds widens validation to ids outside the log', () async {
      // A link to a durable-knowledge key (e.g. a `moc-…` map) lives outside
      // the episodic log, so it is a dead link until the caller widens the set.
      await seedObservation(
        'o1',
        'see the map [[relates:moc-deep-work]]',
        day: 1,
      );

      final plain = (await compactor.searchLog(_agentId, query: 'map')).single;
      expect(plain.links.single.exists, isFalse);

      final widened = (await compactor.searchLog(
        _agentId,
        query: 'map',
        extraKnownIds: {'moc-deep-work'},
      )).single;
      expect(widened.links.single.exists, isTrue);
    });

    test('forward-follows an outgoing link to the superseding entry', () async {
      await seedObservation('a', 'gym plan v1', day: 1);
      await seedObservation('b', 'gym plan v2 [[supersedes:a]]', day: 2);
      await seedObservation('c', 'gym recap [[relates:a]]', day: 3);

      final hits = await compactor.searchLog(_agentId, query: 'gym');
      final c = hits.firstWhere((h) => h.contentEntryId == 'c');
      expect(c.links.single.link.entryId, 'a');
      expect(c.links.single.liveEntryId, 'b'); // jumped to the live version
      expect(c.links.single.superseded, isTrue);
    });
  });

  group('properties', () {
    glados.Glados(
      glados.ListAnys(
        glados.any,
      ).listWithLengthInRange(
        1,
        6,
        glados.IntAnys(glados.any).intInRange(0, 1000),
      ),
      glados.ExploreConfig(numRuns: 40),
    ).test(
      'assembleContext is append-only as captures accumulate (the '
      'prefix-cache invariant)',
      (vals) async {
        final h = buildHarness();
        var prev = '';
        // Capture cumulatively (each wake re-submits the prefix + one new
        // entry); between folds every render must only APPEND bytes.
        for (var k = 0; k < vals.length; k++) {
          final sources = [
            for (var i = 0; i <= k; i++)
              src('e$i', 'note $i v${vals[i]}', day: i + 1),
          ];
          await h.capture.captureWakeInputs(
            agentId: _agentId,
            sources: sources,
            at: DateTime.utc(2024, 3, 10 + k),
          );
          final ctx = await h.compactor.assembleContext(_agentId);
          expect(
            ctx.startsWith(prev),
            isTrue,
            reason: 'append-only broke at step $k for $vals',
          );
          prev = ctx;
        }
      },
      tags: 'glados',
    );

    const vocab = ['alpha', 'beta', 'gamma', 'delta', 'epsilon'];
    glados.Glados2(
      glados.ListAnys(glados.any).listWithLengthInRange(
        1,
        6,
        glados.ListAnys(
          glados.any,
        ).listWithLengthInRange(
          1,
          3,
          glados.IntAnys(glados.any).intInRange(0, 5),
        ),
      ),
      glados.ListAnys(
        glados.any,
      ).listWithLengthInRange(
        1,
        2,
        glados.IntAnys(glados.any).intInRange(0, 5),
      ),
      glados.ExploreConfig(numRuns: 50),
    ).test(
      'searchLog hits satisfy term-AND, the limit, and recency order',
      (docs, queryIdx) async {
        final h = buildHarness();
        for (var i = 0; i < docs.length; i++) {
          final text = docs[i].map((w) => vocab[w]).join(' ');
          await h.capture.captureWakeInputs(
            agentId: _agentId,
            sources: [src('d$i', text, day: i + 1)],
            at: DateTime.utc(2024, 3, 10 + i),
          );
        }
        final query = queryIdx.map((w) => vocab[w]).join(' ');
        final terms = query.toLowerCase().split(' ');
        final hits = await h.compactor.searchLog(
          _agentId,
          query: query,
          limit: 3,
        );

        expect(hits.length, lessThanOrEqualTo(3));
        for (final hit in hits) {
          final haystack = hit.text.toLowerCase();
          expect(
            terms.every(haystack.contains),
            isTrue,
            reason: 'hit "${hit.text}" missing a term of "$query"',
          );
        }
        for (var i = 1; i < hits.length; i++) {
          expect(
            hits[i].at.isAfter(hits[i - 1].at),
            isFalse,
            reason: 'recency order broken',
          );
        }
      },
      tags: 'glados',
    );
  });
}
