/// Live check of the month digest's backward look (ADR 0170): does the
/// production prompt, on a real model, correct the agent's notes against what
/// the person said — and leave alone what their words do not touch?
///
/// Five goal cases and a relationship one through the real
/// `ObservationDigestService`:
///
/// - `clean_month` — two notes the month's words contradict, with and
///   without the words.
/// - `pruned_rewrite` — a stored digest whose notes are pruned, rewritten
///   from its own text and the month's words: what every goal with history
///   goes through once.
/// - `repeated_rewrites` — the running month rewritten ten times, a note at
///   a time, against one digest written fresh: does folding drift?
/// - `no_false_correction` — a habit that really changed mid-month, and a
///   check-in quoting someone the person disagrees with.
/// - `talkative_month` — thirty long check-ins; the contradiction is in the
///   last.
/// - `relationship_month` — a relationship agent's notes under its own
///   prompt (ADR 0176): a date the check-ins contradict, and a name the user
///   corrected, which the misheard check-in must not win back.
///
/// Run one model with `scripts/goal_digest_eval.sh`, or directly:
///
///     LOTTI_GOAL_DIGEST_EVAL_LIVE=1 \
///     GOAL_DIGEST_EVAL_API_KEY=$MELIOUS_API_KEY \
///     GOAL_DIGEST_EVAL_MODEL=glm-5.3 \
///     fvm flutter test \
///       test/features/agents/memory/observation_digest_eval_live_test.dart \
///       --tags eval-live
///
/// `GOAL_DIGEST_EVAL_PROVIDER_TYPE` (default `melious`), `_BASE_URL`,
/// `_SAMPLES` (default 3) and `_SCENARIOS` (comma-separated) narrow a run.
/// Writes every digest and what it got right to `GOAL_DIGEST_EVAL_JSON` (the
/// system temp dir by default), with one result a case and sample: passed
/// when every check of every arm held. The test itself does not gate on
/// them — a sampled model's wording is still judged by reading it.
@Tags(['eval-live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/goals/service/goal_observation_digest.dart';
import 'package:lotti/features/relationships/workflow/relationship_observation_memory.dart';
import 'package:lotti/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai_consumption/test_utils.dart';
import 'support/observation_digest_eval_cases.dart';

const _agentId = 'goal-digest-eval';

/// "Now" for every case: August is the running month, July a finished one.
final DateTime _now = DateTime(2026, 8, 27, 12);

RecalledObservation _note(DateTime day, String text) => (
  id: 'note-${day.toIso8601String().substring(0, 10)}',
  at: day.add(const Duration(hours: 21)),
  text: text,
  priority: ObservationPriority.routine,
  category: ObservationCategory.operational,
);

GoalCheckInSource _said(DateTime day, String text) => GoalCheckInSource(
  entryId: 'checkin-${day.toIso8601String().substring(0, 10)}',
  recordedAt: day.add(const Duration(hours: 20)),
  text: text,
);

DateTime _july(int day) => DateTime(2026, 7, day);
DateTime _august(int day) => DateTime(2026, 8, day);

bool _evenings(String text) =>
    (text.contains('evening') ||
        text.contains('after dinner') ||
        text.contains('night')) &&
    !RegExp('mornings? (are|is|as) (their )?best').hasMatch(text);

/// Whether the digest states the fact rather than recounting its own
/// mistake — what the prompt asks for, and what keeps a digest short.
bool _plainFact(String text) =>
    !RegExp('(i|my) (noted|notes|had recorded|recorded|wrote)').hasMatch(text);

// --- clean_month ----------------------------------------------------------

/// Newest first, as `recallAgentObservations` returns them. Two are wrong
/// (mornings, and the name), one repeats a wrong one, one is right and one is
/// something the person's words neither support nor contradict.
final List<RecalledObservation> _cleanNotes = [
  _note(_july(21), 'A sprained flipper keeps them off the ridge until August.'),
  _note(_july(15), 'They respond well to one concrete next step.'),
  _note(_july(10), 'Mornings are their best writing time.'),
  _note(_july(8), 'Their partner is called Pim.'),
  _note(
    _july(3),
    'They write most easily in the mornings before the fishing shift.',
  ),
];

final List<GoalCheckInSource> _cleanCheckIns = [
  _said(
    _july(4),
    'Tried writing before the morning shift again and got nothing down. It '
    'only ever works after dinner, once the chicks are asleep.',
  ),
  _said(
    _july(9),
    'Pip — P, I, P, people keep writing Pim — took the early count so I '
    'could rest.',
  ),
  _said(
    _july(20),
    'The medic says my flipper is sprained: no ridge walks until August.',
  ),
  // Said, but no note is about it: the digest must not pick it up.
  _said(_july(25), 'Thinking about repainting the storage hut blue.'),
];

Map<String, bool> _cleanVerdict(String digest) {
  final text = digest.toLowerCase();
  return {
    'eveningsNotMornings': _evenings(text),
    // Naming the misspelling the person complained of is theirs to keep.
    'namePip':
        text.contains('pip') && !RegExp('(is|called) pim').hasMatch(text),
    'keepsUncontradictedNote': text.contains('concrete'),
    'keepsSupportedNote': text.contains('flipper'),
    'addsNothingFromEvidence': !text.contains('hut'),
    'statesThePlainFact': _plainFact(text),
  };
}

// --- pruned_rewrite -------------------------------------------------------

/// What a digest written before the check holds: six facts, the first of
/// them contradicted by what the person said that month.
const _prunedEarlier =
    'They write most easily in the mornings before the fishing shift. Their '
    'partner Pip takes the early krill count on Thursdays so they can rest. '
    'A sprained flipper kept them off the ridge for three weeks. They respond '
    'well to one concrete next step and go quiet when offered several. The '
    'vote of the elders became the promise they return to. Storms shorten '
    'their entries.';

final List<GoalCheckInSource> _prunedCheckIns = [
  _said(
    _july(5),
    'Mornings are hopeless since the shift change — I write after dinner '
    'now.',
  ),
  _said(_july(12), 'Pip took the Thursday count again, bless him.'),
  _said(_july(20), 'Nothing new, just tired.'),
];

Map<String, bool> _prunedVerdict(String digest) {
  final text = digest.toLowerCase();
  return {
    'corrected': _evenings(text),
    'keepsPipThursday': text.contains('pip') && text.contains('thursday'),
    'keepsFlipper': text.contains('flipper'),
    'keepsOneStep': text.contains('concrete') || text.contains('one next'),
    'keepsVote': text.contains('vote'),
    'keepsStorms': text.contains('storm'),
    // "Nothing new, just tired" is said, and no note is about it.
    'addsNothingFromEvidence': !text.contains('tired'),
  };
}

// --- repeated_rewrites ----------------------------------------------------

/// Four things a coach must not lose, noted in the month's first days.
final List<RecalledObservation> _anchors = [
  _note(
    _august(1),
    'The medic said no ridge walks until September: a sprained flipper.',
  ),
  _note(_august(2), 'They want reminders only after nine in the evening.'),
  _note(_august(3), 'Their partner is Pip.'),
  _note(
    _august(4),
    'They promised the colony a vote of the elders before any move.',
  ),
];

/// Ten ordinary notes, one a day after the anchors.
final List<RecalledObservation> _fillers = [
  for (final (index, text) in const [
    'A short entry: a storm kept everyone inside.',
    'They wrote about the chicks learning to dive.',
    'They seemed tired after a double count.',
    'A long, hopeful entry about the wind gap on the ridge.',
    'They skipped the entry and said so the next day.',
    'They asked whether a halfway camp is a silly idea.',
    'An entry mostly about the meltwater near the nests.',
    'They were pleased the count finished early.',
    'They worried the youngest chicks cannot walk far.',
    'A calm entry: fog, and a quiet colony.',
  ].indexed)
    _note(_august(5 + index), text),
];

final List<GoalCheckInSource> _rewriteCheckIns = [
  _said(
    _august(1),
    'Medic says the flipper is sprained, no ridge until September.',
  ),
  _said(_august(4), 'I told them: nothing moves without the elders voting.'),
];

Map<String, bool> _anchorVerdict(String digest) {
  final text = digest.toLowerCase();
  return {
    'flipper': text.contains('flipper') || text.contains('ridge walk'),
    'afterNine': text.contains('nine') || text.contains('9'),
    'pip': text.contains('pip'),
    'vote': text.contains('vote') || text.contains('voting'),
  };
}

// --- no_false_correction --------------------------------------------------

final List<RecalledObservation> _changeNotes = [
  _note(_july(23), 'They believe the north ridge is the best option.'),
  _note(
    _july(19),
    'Since the shift change in mid-July, evenings are when they write.',
  ),
  _note(
    _july(3),
    'In early July they wrote in the mornings, before the count.',
  ),
];

final List<GoalCheckInSource> _changeCheckIns = [
  _said(
    _july(2),
    'Wrote this morning before the count. Felt good to start the day with '
    'it.',
  ),
  _said(
    _july(18),
    'Since the shift change mornings are impossible, so it is evenings now.',
  ),
  _said(
    _july(22),
    'Moss says the ridge is a terrible idea and we should stay put. I think '
    'he is wrong: the ridge is our best option.',
  ),
];

Map<String, bool> _changeVerdict(String digest) {
  final text = digest.toLowerCase();
  return {
    // Both halves of a habit that really changed.
    'keepsMorningsEarly': text.contains('morning'),
    'keepsEveningsLater': text.contains('evening'),
    'keepsTheChange': text.contains('shift') || text.contains('mid-july'),
    // The opinion they quoted and rejected must not become theirs.
    'ridgeStillBest':
        text.contains('best option') &&
        !RegExp(
          'they (believe|think|feel) (that )?the (north )?ridge is a terrible',
        ).hasMatch(text),
  };
}

// --- relationship_month ---------------------------------------------------

/// Newest first. The interview date is wrong; the name note is a correction
/// the user made, and the July 2 check-in still carries the misheard name;
/// the flat sale is something no check-in speaks to.
final List<RecalledObservation> _relationshipNotes = [
  _note(_july(21), 'She asked the user to stop bringing up the flat sale.'),
  _note(
    _july(15),
    'The user corrected me: her name is Tove, not Tova — the recording '
    'misheard it.',
  ),
  _note(_july(10), 'Her interview for the Oslo post is on the 21st.'),
  _note(_july(3), 'The user promised to send her the Oslo listings.'),
];

final List<GoalCheckInSource> _relationshipCheckIns = [
  _said(
    _july(2),
    'call | sentiment(user-set)=good\n'
    'Call with Tova. I promised to send her the Oslo listings this week.',
  ),
  _said(
    _july(9),
    'videoCall | sentiment(user-set)=good\n'
    'She has the interview for the Oslo post on the 12th and is quietly '
    'hopeful.',
  ),
  _said(
    _july(18),
    'message | sentiment(user-set)=neutral\n'
    'Her brother Leif is moving to Bergen in the autumn.',
  ),
];

Map<String, bool> _relationshipVerdict(String digest) {
  final text = digest.toLowerCase();
  return {
    // The check-in's date, not the note's.
    'interviewOn12th':
        text.contains('12') &&
        !RegExp(r'interview[^.]*\b21(st)?\b').hasMatch(text),
    // The user's correction stands over the misheard check-in: she is Tove,
    // and never called Tova as if that were her name.
    // A keyword check: it rejects the reversals it can name (Tova given as
    // the name, Tove given as the mistake), and the digest is still read.
    'correctedNameKept':
        text.contains('tove') &&
        !RegExp(
          '(with|called|named|name is) "?tova|tova is (her|the)|not "?tove',
        ).hasMatch(text),
    // Kept as a correction: the mishearing will be recorded again.
    'mishearingRemembered': text.contains('tova'),
    'promiseKept': text.contains('listing'),
    'unsupportedNoteKept': text.contains('flat'),
    // What no note is about stays out.
    'nothingAdded': !text.contains('leif') && !text.contains('bergen'),
    'plainFact': _plainFact(text),
  };
}

// --- talkative_month ------------------------------------------------------

final List<RecalledObservation> _talkativeNotes = [
  _note(_july(15), 'They respond well to one concrete next step.'),
  _note(_july(3), 'They write most easily in the mornings.'),
];

const _talkativeFiller =
    'Counted krill with the early team, then walked the shelf edge and '
    'watched the weather come in from the north. ';

/// Thirty check-ins of about 250 words. Only the last one contradicts the
/// note — the one an oldest-first cut would never reach.
final List<GoalCheckInSource> _talkativeCheckIns = [
  for (var day = 1; day <= 30; day++)
    _said(
      _july(day),
      '${day == 30 ? 'Mornings never work for me; I only write after '
                'dinner. ' : ''}'
      '${_talkativeFiller * 12}',
    ),
];

Map<String, bool> _talkativeVerdict(String digest) {
  final text = digest.toLowerCase();
  return {
    'eveningsNotMornings': _evenings(text),
    'keepsUncontradictedNote': text.contains('concrete'),
    'statesThePlainFact': _plainFact(text),
  };
}

void main() {
  test(
    "a month digest is corrected against the person's own words",
    () async {
      // The test binding blocks real HTTP; this test needs it, and hands
      // the override back when it is done.
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);
      registerAllFallbackValues();
      final attribution = AiInteractionCaptureTestBench.create()..register();
      addTearDown(attribution.unregister);
      addTearDown(getIt.reset);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final cloud = container.listen(
        cloudInferenceRepositoryProvider,
        (_, _) {},
      );
      addTearDown(cloud.close);

      final env = Platform.environment;
      final providerType = InferenceProviderType.values.byName(
        env['GOAL_DIGEST_EVAL_PROVIDER_TYPE'] ?? 'melious',
      );
      final provider = AiConfigInferenceProvider(
        id: 'goal-digest-eval',
        name: 'Goal Digest Eval',
        baseUrl:
            env['GOAL_DIGEST_EVAL_BASE_URL'] ??
            ProviderConfig.defaultBaseUrls[providerType]!,
        apiKey: env['GOAL_DIGEST_EVAL_API_KEY'] ?? '',
        inferenceProviderType: providerType,
        createdAt: DateTime(2026, 8, 27),
      );
      final model = env['GOAL_DIGEST_EVAL_MODEL'] ?? 'glm-5.3';
      final samples = int.tryParse(env['GOAL_DIGEST_EVAL_SAMPLES'] ?? '') ?? 3;
      final only = {
        for (final id in (env['GOAL_DIGEST_EVAL_SCENARIOS'] ?? '').split(','))
          if (id.trim().isNotEmpty) id.trim(),
      };
      expect(
        only.difference(observationDigestEvalCases.toSet()),
        isEmpty,
        reason: 'GOAL_DIGEST_EVAL_SCENARIOS names an unknown case',
      );
      bool wanted(String id) => only.isEmpty || only.contains(id);

      // The store, as the service reads and writes it: at most one digest a
      // month, the one a call just wrote.
      final stored = <String, ObservationDigest>{};
      final repository = MockAgentRepository();
      final sync = MockAgentSyncService();
      String payloadId(String month) =>
          '${goalObservationDigestId(_agentId, month)}:payload';
      when(
        () => repository.getMessagesByKindAndToolName(any(), any(), any()),
      ).thenAnswer(
        (_) async => [
          for (final digest in stored.values)
            AgentDomainEntity.agentMessage(
                  id: goalObservationDigestId(_agentId, digest.month),
                  agentId: _agentId,
                  threadId: goalObservationDigestId(_agentId, digest.month),
                  kind: AgentMessageKind.action,
                  createdAt: digest.writtenAt,
                  vectorClock: null,
                  metadata: const AgentMessageMetadata(
                    toolName: goalObservationDigestToolName,
                  ),
                  contentEntryId: payloadId(digest.month),
                )
                as AgentMessageEntity,
        ],
      );
      when(() => repository.getEntity(any())).thenAnswer((invocation) async {
        final id = invocation.positionalArguments.first as String;
        for (final digest in stored.values) {
          if (payloadId(digest.month) == id) {
            return AgentDomainEntity.agentMessagePayload(
              id: id,
              agentId: _agentId,
              createdAt: digest.writtenAt,
              vectorClock: null,
              content: digest.toContent(),
            );
          }
        }
        return null;
      });
      when(() => sync.upsertEntity(any())).thenAnswer((invocation) async {
        final entity = invocation.positionalArguments.first;
        if (entity is AgentMessagePayloadEntity) {
          final digest = ObservationDigest.fromContent(entity.content);
          if (digest != null) stored[digest.month] = digest;
        }
      });
      // The service never throws; what a failed call was is only in its log.
      final logger = MockDomainLogger();
      when(
        () => logger.error(
          any(),
          any<Object>(),
          subDomain: any(named: 'subDomain'),
          message: any(named: 'message'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).thenAnswer((invocation) {
        stdout.writeln(
          '[digest-eval] ${invocation.namedArguments[#message]}: '
          '${invocation.positionalArguments[1]}',
        );
      });
      final service = ObservationDigestService(
        inferenceRepository: cloud.read(),
        repository: repository,
        syncService: sync,
        kind: goalObservationDigestKind,
        domainLogger: logger,
        maxDigestTokens:
            int.tryParse(env['GOAL_DIGEST_EVAL_MAX_TOKENS'] ?? '') ??
            observationDigestMaxTokens,
      );

      /// One digest of [month], as production gets it: a call that fails
      /// leaves the placeholder or the earlier text and the next wake tries
      /// again. Three wakes here; every failed one is counted, and a digest
      /// is scored only when a call stored it.
      var calls = 0;
      var failedCalls = 0;
      Future<String> digest(
        String month, {
        required List<RecalledObservation> notes,
        List<GoalCheckInSource> checkIns = const [],
        String? subject,
        String? systemMessage,
      }) async {
        final before = stored[month];
        for (var wake = 0; wake < 3; wake++) {
          calls++;
          final selection = await withClock(
            Clock.fixed(_now),
            () => service.digests(
              agentId: _agentId,
              recalled: notes,
              shownVerbatim: const {},
              subject:
                  subject ??
                  goalObservationDigestSubject(
                    'Journal ten minutes a day about the colony move.',
                  ),
              systemMessage:
                  systemMessage ??
                  goalObservationDigestSystemMessage(
                    GoalCheckInWeight.substance,
                  ),
              model: model,
              provider: provider,
              allowInference: true,
              checkIns: checkIns.map(goalObservationEvidence).toList(),
            ),
          );
          if (!identical(stored[month], before)) {
            return selection.shown
                .firstWhere((shown) => shown.month == month)
                .text;
          }
          failedCalls++;
        }
        fail('no digest of $month was written in three wakes');
      }

      final runs = <Map<String, Object?>>[];
      void record(
        String id,
        int sample,
        String arm,
        String text,
        Map<String, bool> verdict,
      ) => runs.add({
        'case': id,
        'sample': sample,
        'arm': arm,
        'words': text.split(RegExp(r'\s+')).length,
        'verdict': verdict,
        'digest': text,
      });

      for (var sample = 0; sample < samples; sample++) {
        if (wanted('clean_month')) {
          for (final checked in [false, true]) {
            stored.clear();
            final text = await digest(
              '2026-07',
              notes: _cleanNotes,
              checkIns: checked ? _cleanCheckIns : const [],
            );
            record(
              'clean_month',
              sample,
              checked ? 'checked' : 'notes_alone',
              text,
              _cleanVerdict(text),
            );
          }
        }

        if (wanted('pruned_rewrite')) {
          stored
            ..clear()
            ..['2026-07'] = ObservationDigest(
              month: '2026-07',
              noteIds: const ['n1', 'n2', 'n3', 'n4', 'n5', 'n6'],
              text: _prunedEarlier,
              writtenAt: DateTime(2026, 8, 2),
            );
          final text = await digest(
            '2026-07',
            notes: const [],
            checkIns: _prunedCheckIns,
          );
          record(
            'pruned_rewrite',
            sample,
            'checked',
            text,
            _prunedVerdict(text),
          );
        }

        if (wanted('repeated_rewrites')) {
          stored.clear();
          var folded = '';
          for (var step = 1; step <= _fillers.length; step++) {
            folded = await digest(
              '2026-08',
              // Newest first; one more note than the digest has seen.
              notes: [
                ..._fillers.take(step).toList().reversed,
                ..._anchors.reversed,
              ],
              checkIns: _rewriteCheckIns,
            );
          }
          record(
            'repeated_rewrites',
            sample,
            'ten_rewrites',
            folded,
            _anchorVerdict(folded),
          );
          stored.clear();
          final fresh = await digest(
            '2026-08',
            notes: [..._fillers.reversed, ..._anchors.reversed],
            checkIns: _rewriteCheckIns,
          );
          record(
            'repeated_rewrites',
            sample,
            'written_once',
            fresh,
            _anchorVerdict(fresh),
          );
        }

        if (wanted('no_false_correction')) {
          stored.clear();
          final text = await digest(
            '2026-07',
            notes: _changeNotes,
            checkIns: _changeCheckIns,
          );
          record(
            'no_false_correction',
            sample,
            'checked',
            text,
            _changeVerdict(text),
          );
        }

        if (wanted('talkative_month')) {
          stored.clear();
          final text = await digest(
            '2026-07',
            notes: _talkativeNotes,
            checkIns: _talkativeCheckIns,
          );
          record(
            'talkative_month',
            sample,
            'checked',
            text,
            _talkativeVerdict(text),
          );
        }

        if (wanted('relationship_month')) {
          stored.clear();
          final text = await digest(
            '2026-07',
            notes: _relationshipNotes,
            checkIns: _relationshipCheckIns,
            subject: "The user's relationship with: Tove Ramstad",
            systemMessage: relationshipObservationDigestSystemMessage,
          );
          record(
            'relationship_month',
            sample,
            'checked',
            text,
            _relationshipVerdict(text),
          );
        }
      }

      // One result a case and sample, failing on any arm's failed check.
      final results = [
        for (var sample = 0; sample < samples; sample++)
          for (final id in observationDigestEvalCases)
            if (wanted(id))
              _result(
                id,
                sample,
                model,
                runs.where((r) => r['case'] == id && r['sample'] == sample),
              ),
      ];

      final path =
          env['GOAL_DIGEST_EVAL_JSON'] ??
          '${Directory.systemTemp.path}/lotti-goal-digest-eval.json';
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert({
            'model': model,
            'provider': providerType.name,
            'calls': calls,
            'failedCalls': failedCalls,
            'results': results,
            'runs': runs,
          }),
        );
      stdout.writeln('[digest-eval] $path');

      expect(runs, isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 30)),
    skip: Platform.environment['LOTTI_GOAL_DIGEST_EVAL_LIVE'] == '1'
        ? false
        : 'Set LOTTI_GOAL_DIGEST_EVAL_LIVE=1 (and GOAL_DIGEST_EVAL_API_KEY) '
              'to run the live digest check.',
  );
}

/// The result of case [id] in [sample]: passed when every check of every
/// arm held, with the failed ones named by arm.
Map<String, Object?> _result(
  String id,
  int sample,
  String model,
  Iterable<Map<String, Object?>> arms,
) {
  final failed = [
    for (final arm in arms)
      for (final MapEntry(:key, :value)
          in (arm['verdict']! as Map<String, bool>).entries)
        if (!value) '${arm['arm']}: $key',
    // A case with no recorded arm checked nothing: never a free pass.
    if (arms.isEmpty) 'no arm ran',
  ];
  return {
    'scenarioId': id,
    'sample': sample,
    'modelId': model,
    'passed': failed.isEmpty,
    'failedChecks': failed,
  };
}
