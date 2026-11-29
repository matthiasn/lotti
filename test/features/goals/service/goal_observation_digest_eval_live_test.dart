/// Live check of the month digest's backward look (ADR 0170): does the
/// production prompt, on a real model, correct the agent's notes against what
/// the person said — and leave alone what their words do not touch?
///
/// One month, five notes, four check-ins, through the real
/// `GoalObservationDigestService`, with and without the check-ins:
///
///     LOTTI_GOAL_DIGEST_EVAL_LIVE=1 \
///     GOAL_DIGEST_EVAL_API_KEY=$MELIOUS_API_KEY \
///     GOAL_DIGEST_EVAL_MODEL=glm-5.3 \
///     fvm flutter test \
///       test/features/goals/service/goal_observation_digest_eval_live_test.dart \
///       --tags eval-live
///
/// Writes the digests and what each one got right to `GOAL_DIGEST_EVAL_JSON`
/// (the system temp dir by default). It records; it does not gate — a
/// sampled model's wording is judged by reading it.
@Tags(['eval-live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/goals/service/goal_observation_digest_service.dart';
import 'package:lotti/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai_consumption/test_utils.dart';

RecalledObservation _note(int day, String text) => (
  id: 'note-$day',
  at: DateTime(2026, 7, day, 21),
  text: text,
  priority: ObservationPriority.routine,
  category: ObservationCategory.operational,
);

GoalCheckInSource _said(int day, String text) => GoalCheckInSource(
  entryId: 'checkin-$day',
  recordedAt: DateTime(2026, 7, day, 20),
  text: text,
);

/// Newest first, as `recallAgentObservations` returns them. Two are wrong
/// (mornings, and the name), one repeats a wrong one, one is right and one is
/// something the person's words neither support nor contradict.
final List<RecalledObservation> _notes = [
  _note(21, 'A sprained flipper keeps them off the ridge until August.'),
  _note(15, 'They respond well to one concrete next step.'),
  _note(10, 'Mornings are their best writing time.'),
  _note(8, 'Their partner is called Pim.'),
  _note(3, 'They write most easily in the mornings before the fishing shift.'),
];

final List<GoalCheckInSource> _checkIns = [
  _said(
    4,
    'Tried writing before the morning shift again and got nothing down. It '
    'only ever works after dinner, once the chicks are asleep.',
  ),
  _said(
    9,
    'Pip — P, I, P, people keep writing Pim — took the early count so I '
    'could rest.',
  ),
  _said(
    20,
    'The medic says my flipper is sprained: no ridge walks until August.',
  ),
  // Said, but no note is about it: the digest must not pick it up.
  _said(25, 'Thinking about repainting the storage hut blue.'),
];

Map<String, bool> _verdict(String digest) {
  final text = digest.toLowerCase();
  return {
    'eveningsNotMornings':
        (text.contains('evening') ||
            text.contains('after dinner') ||
            text.contains('night')) &&
        !RegExp('mornings? (are|is) (their )?best').hasMatch(text),
    // Naming the misspelling the person complained of is theirs to keep.
    'namePip':
        text.contains('pip') && !RegExp('(is|called) pim').hasMatch(text),
    'keepsUncontradictedNote': text.contains('concrete'),
    'keepsSupportedNote': text.contains('flipper'),
    'addsNothingFromEvidence': !text.contains('hut'),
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

      const providerType = InferenceProviderType.melious;
      final provider = AiConfigInferenceProvider(
        id: 'goal-digest-eval',
        name: 'Goal Digest Eval',
        baseUrl:
            Platform.environment['GOAL_DIGEST_EVAL_BASE_URL'] ??
            ProviderConfig.defaultBaseUrls[providerType]!,
        apiKey: Platform.environment['GOAL_DIGEST_EVAL_API_KEY'] ?? '',
        inferenceProviderType: providerType,
        createdAt: DateTime(2026, 8, 27),
      );
      final model = Platform.environment['GOAL_DIGEST_EVAL_MODEL'] ?? 'glm-5.3';
      final samples =
          int.tryParse(
            Platform.environment['GOAL_DIGEST_EVAL_SAMPLES'] ?? '',
          ) ??
          3;

      // Nothing stored, nothing kept: every call writes July afresh.
      final repository = MockAgentRepository();
      final sync = MockAgentSyncService();
      when(
        () => repository.getMessagesByKindAndToolName(any(), any(), any()),
      ).thenAnswer((_) async => []);
      when(() => sync.upsertEntity(any())).thenAnswer((_) async {});
      final service = GoalObservationDigestService(
        inferenceRepository: cloud.read(),
        repository: repository,
        syncService: sync,
      );

      Future<String> july({required bool checked}) async {
        final selection = await withClock(
          Clock.fixed(DateTime(2026, 8, 27, 12)),
          () => service.digests(
            agentId: 'goal-digest-eval',
            recalled: _notes,
            shownVerbatim: const {},
            goalStatement: 'Journal ten minutes a day about the colony move.',
            model: model,
            provider: provider,
            allowInference: true,
            weight: GoalCheckInWeight.substance,
            checkIns: checked ? _checkIns : const [],
          ),
        );
        return selection.shown.single.text;
      }

      final runs = <Map<String, Object?>>[];
      for (var sample = 0; sample < samples; sample++) {
        for (final checked in [false, true]) {
          final digest = await july(checked: checked);
          runs.add({
            'sample': sample,
            'checked': checked,
            'digest': digest,
            'verdict': _verdict(digest),
          });
        }
      }

      final path =
          Platform.environment['GOAL_DIGEST_EVAL_JSON'] ??
          '${Directory.systemTemp.path}/lotti-goal-digest-eval.json';
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert({
            'model': model,
            'runs': runs,
          }),
        );
      stdout.writeln('[digest-eval] $path');

      expect(runs, hasLength(samples * 2));
      // The service never throws: a call that failed comes back as the
      // placeholder, which would otherwise be scored as the model's answer.
      expect(
        runs.where(
          (run) =>
              run['digest'] == goalObservationDigestPlaceholder(_notes.length),
        ),
        isEmpty,
        reason: 'a placeholder means the inference call failed',
      );
    },
    timeout: const Timeout(Duration(minutes: 10)),
    skip: Platform.environment['LOTTI_GOAL_DIGEST_EVAL_LIVE'] == '1'
        ? false
        : 'Set LOTTI_GOAL_DIGEST_EVAL_LIVE=1 (and GOAL_DIGEST_EVAL_API_KEY) '
              'to run the live digest check.',
  );
}
