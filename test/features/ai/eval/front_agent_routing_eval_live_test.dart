@Tags(['eval-live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/companion/model/companion_reaction.dart';
import 'package:lotti/features/front_agent/model/front_dispatch.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_contract.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_strategy.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_workflow.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart' show ReasoningEffort;

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import 'support/front_agent_eval_turn.dart';
import 'support/front_agent_routing_scenarios.dart';

/// The front agent's routing turn against a real model, scenario by
/// scenario, with the production strategy, contract and prompt layout and
/// a hand-held index (`frontEvalIndex`), so the thing measured is the
/// model's routing and nothing else.
///
/// Per scenario it reports the outcome, every destination, the lookup
/// calls, the provider calls against the three-call bound, and the cached
/// input tokens of each call — the cache-hit ratio is what the index's
/// sorted, fixed rendering exists for, so it is measured rather than
/// assumed. The artifact goes outside the repository.
///
/// Run it with:
///
/// ```sh
/// LOTTI_FRONT_AGENT_EVAL_LIVE=1 \
///   MELIOUS_API_KEY=… \
///   FRONT_AGENT_EVAL_MODEL=deepseek-v4.1-flash \
///   FRONT_AGENT_EVAL_JSON=/tmp/front-agent-eval.json \
///   fvm flutter test test/features/ai/eval/front_agent_routing_eval_live_test.dart
/// ```
///
/// `FRONT_AGENT_EVAL_SCENARIOS` (comma-separated) narrows a run.
/// `FRONT_AGENT_EVAL_MODEL` may name several models, comma-separated, run
/// side by side, and `FRONT_AGENT_EVAL_RUNS` runs each scenario that many
/// times: one sample of a turn says little, even at temperature zero.
/// `FRONT_AGENT_EVAL_PARALLEL` runs that many scenarios of a model at once,
/// and `FRONT_AGENT_EVAL_REASONING_EFFORT` (`minimal`, `low`, `medium`,
/// `high`) asks for that effort where the provider and model take one.
/// `FRONT_AGENT_EVAL_PROVIDER_TYPE` (default `melious`) picks another
/// provider, with `FRONT_AGENT_EVAL_API_KEY` and, if not its default,
/// `FRONT_AGENT_EVAL_BASE_URL`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  test(
    'routes every scenario through the real contract and reports',
    () async {
      HttpOverrides.global = null;
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);

      final env = Platform.environment;
      final providerType = InferenceProviderType.values.byName(
        env['FRONT_AGENT_EVAL_PROVIDER_TYPE'] ?? 'melious',
      );
      final melious = providerType == InferenceProviderType.melious;
      final apiKey =
          env['FRONT_AGENT_EVAL_API_KEY'] ??
          (melious ? env['MELIOUS_API_KEY'] : null) ??
          '';
      final baseUrl =
          env['FRONT_AGENT_EVAL_BASE_URL'] ??
          (melious ? env['MELIOUS_BASE_URL'] : null) ??
          ProviderConfig.defaultBaseUrls[providerType]!;
      final models =
          (env['FRONT_AGENT_EVAL_MODEL'] ?? meliousDeepseekV41FlashModelId)
              .split(',')
              .map((id) => id.trim())
              .toList();
      final runs = int.parse(env['FRONT_AGENT_EVAL_RUNS'] ?? '1');
      final parallel = int.parse(env['FRONT_AGENT_EVAL_PARALLEL'] ?? '1');
      final effort = env['FRONT_AGENT_EVAL_REASONING_EFFORT'];
      final output = env['FRONT_AGENT_EVAL_JSON'];
      expect(
        apiKey,
        isNotEmpty,
        reason:
            'Set FRONT_AGENT_EVAL_API_KEY'
            '${melious ? ' or MELIOUS_API_KEY' : ''}',
      );
      expect(
        melious || env['FRONT_AGENT_EVAL_MODEL'] != null,
        isTrue,
        reason: 'Set FRONT_AGENT_EVAL_MODEL: the default model is a Melious id',
      );
      // Zero runs would pass having measured nothing; zero at once never
      // advances.
      expect(runs, greaterThan(0), reason: 'FRONT_AGENT_EVAL_RUNS');
      expect(parallel, greaterThan(0), reason: 'FRONT_AGENT_EVAL_PARALLEL');
      expect(output, isNotNull, reason: 'Set FRONT_AGENT_EVAL_JSON');
      final artifactFile = File(output!).absolute;
      final root = Directory.current.absolute.path;
      expect(
        artifactFile.path.startsWith('$root${Platform.pathSeparator}'),
        isFalse,
        reason: 'Generated model output must stay outside the repository',
      );
      final selected = env['FRONT_AGENT_EVAL_SCENARIOS']
          ?.split(',')
          .map((id) => id.trim())
          .toSet();
      expect(
        selected?.difference({for (final s in frontEvalScenarios) s.id}),
        anyOf(isNull, isEmpty),
        reason: 'FRONT_AGENT_EVAL_SCENARIOS names an unknown scenario',
      );
      final scenarios = frontEvalScenarios
          .where((s) => selected == null || selected.contains(s.id))
          .toList();
      expect(scenarios, isNotEmpty);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      addTearDown(
        container.listen(conversationRepositoryProvider, (_, _) {}).close,
      );
      addTearDown(
        container.listen(cloudInferenceRepositoryProvider, (_, _) {}).close,
      );
      final provider =
          AiConfig.inferenceProvider(
                id: 'front-agent-eval-provider',
                name: 'Front agent eval',
                baseUrl: baseUrl,
                apiKey: apiKey,
                inferenceProviderType: providerType,
                createdAt: DateTime(2026, 10, 23),
              )
              as AiConfigInferenceProvider;
      final inferenceRepo = CloudInferenceWrapper(
        cloudRepository: container.read(cloudInferenceRepositoryProvider),
        reasoningEffort: effort == null
            ? null
            : ReasoningEffort.values.byName(effort),
      );
      final conversations = container.read(
        conversationRepositoryProvider.notifier,
      );
      final syncService = MockAgentSyncService();
      when(() => syncService.upsertEntity(any())).thenAnswer((_) async {});
      final tools = [
        for (final tool in frontAgentTools) tool.toChatCompletionTool(),
      ];
      final now = frontEvalNow;

      Future<Map<String, Object?>> runOne(
        String model,
        FrontEvalScenario scenario,
        int run,
      ) async {
        final watch = Stopwatch()..start();
        InferenceUsage? usage;
        Object? failure;
        var providerCalls = 0;
        final exchange = <Map<String, dynamic>>[];
        // A retry after a 429 is a new turn: a strategy kept from the failed
        // attempt would still count its lookups.
        late FrontAgentStrategy strategy;
        try {
          await withCapacityBackoff(() async {
            strategy = FrontAgentStrategy(
              syncService: syncService,
              domainLogger: MockDomainLogger(),
              agentId: 'front-agent-eval',
              threadId: 'thread-${scenario.id}',
              runKey: 'run-${scenario.id}-$run',
              input: scenario.input,
              index: frontEvalIndex,
              now: now,
              // The closed task is not in the corpus either: a match finds
              // nothing.
              corpusMatcher: (_) async => const [],
            );
            exchange.clear();
            final conversationId = conversations.createConversation(
              systemMessage: frontAgentSystemMessage(CompanionSass.warm),
            );
            try {
              usage = await runFrontEvalTurn(
                conversations: conversations,
                conversationId: conversationId,
                strategy: strategy,
                message: renderFrontTurn(
                  index: frontEvalIndex,
                  recent: scenario.recent,
                  input: scenario.input,
                  now: now,
                  conversationTasks: scenario.conversationTasks,
                ),
                model: model,
                provider: provider,
                inferenceRepo: inferenceRepo,
                tools: tools,
                exchange: exchange,
              );
            } finally {
              // Also when a continuation threw: the calls were still made.
              providerCalls =
                  conversations.getConversation(conversationId)?.turnCount ?? 0;
              conversations.deleteConversation(conversationId);
            }
          });
        } catch (error) {
          failure = error;
        }
        watch.stop();

        final verdict = _judge(scenario, strategy);
        return {
          'scenarioId': scenario.id,
          'modelId': model,
          'run': run,
          'passed': verdict.isEmpty,
          'note': scenario.note,
          'input': scenario.input,
          'outcome': strategy.dispatch != null
              ? 'dispatch'
              : strategy.askUser != null
              ? 'ask'
              : strategy.replyToUser != null
              ? 'reply'
              : 'none',
          'segments': [
            for (final segment
                in strategy.dispatch?.segments ??
                    const <FrontDispatchSegment>[])
              segment.toJson(),
          ],
          'question': strategy.askUser?.question,
          'options': [
            for (final option
                in strategy.askUser?.options ?? const <FrontAskOption>[])
              '${option.kind.wireName}:${option.id}',
          ],
          'reply': strategy.replyToUser,
          // Whether a dispatch came with her line about it.
          'said': strategy.dispatch == null
              ? null
              : strategy.replyToUser != null,
          'lookupCalls': strategy.lookupCalls,
          'rejectedDispatches': strategy.rejectedDispatches,
          'providerCalls': providerCalls,
          'inputTokens': usage?.inputTokens,
          'cachedInputTokens': usage?.cachedInputTokens,
          'outputTokens': usage?.outputTokens,
          'latencyMs': watch.elapsedMilliseconds,
          'error': failure?.toString(),
          'failedChecks': verdict,
          // What was said and called, and what each call was answered with.
          'exchange': exchange,
        };
      }

      // Models side by side, each one's scenarios in order, a scenario's
      // runs together: a model meets its own warm prompt cache, and a
      // comparison of three models takes as long as the slowest.
      final rows = <Map<String, Object?>>[];
      void write() => artifactFile.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'schemaVersion': 1,
          'model': models.join(','),
          'scenarios': scenarios.length,
          'runs': runs,
          'passed': rows.where((r) => r['passed'] == true).length,
          'results': rows,
        }),
      );
      await Future.wait([
        for (final model in models)
          () async {
            for (var i = 0; i < scenarios.length; i += parallel) {
              rows.addAll(
                await Future.wait([
                  for (final scenario in scenarios.skip(i).take(parallel))
                    for (var run = 0; run < runs; run++)
                      runOne(model, scenario, run),
                ]),
              );
              write();
            }
          }(),
      ]);
      // The artifact is the result; a cheap model is allowed to lose a
      // scenario without the run being a failure, but a run that never
      // reached the model is.
      expect(rows.where((r) => r['error'] != null), isEmpty);
    },
    timeout: const Timeout(Duration(minutes: 30)),
    skip: Platform.environment['LOTTI_FRONT_AGENT_EVAL_LIVE'] == '1'
        ? false
        : 'Set LOTTI_FRONT_AGENT_EVAL_LIVE=1 (and MELIOUS_API_KEY) to run '
              'the live routing eval.',
  );
}

/// The checks a scenario's outcome fails, by name; empty when it passed.
List<String> _judge(FrontEvalScenario scenario, FrontAgentStrategy strategy) {
  final failed = <String>[];
  final dispatch = strategy.dispatch;
  final ask = strategy.askUser;
  final destinationIds = {
    for (final segment in dispatch?.segments ?? const <FrontDispatchSegment>[])
      segment.destinationId ?? segment.kind.wireName,
    for (final option in ask?.options ?? const <FrontAskOption>[]) option.id,
  };
  switch (scenario.outcome) {
    case FrontEvalOutcome.dispatch:
      if (dispatch == null) {
        failed.add('expected dispatch');
      } else {
        // A task waits for the user's tap: one she says nothing about is
        // a card nobody was told of.
        if (strategy.replyToUser == null &&
            dispatch.segments.any((s) => s.task != null)) {
          failed.add('a task made ready without a word');
        }
        for (final expected in scenario.expectedSegments) {
          final hit = dispatch.segments.any(
            (s) =>
                s.kind == expected.kind &&
                (expected.id == null || s.destinationId == expected.id),
          );
          if (!hit) {
            failed.add(
              'missing ${expected.kind.wireName}'
              '${expected.id == null ? '' : ':${expected.id}'}',
            );
          }
        }
      }
    case FrontEvalOutcome.ask:
      if (ask == null) {
        failed.add('expected ask_user');
      } else if (ask.options.any(
        (o) => !scenario.askCandidates.contains(o.id),
      )) {
        failed.add('offered an option outside the candidates');
      }
    case FrontEvalOutcome.reply:
      if (strategy.replyToUser == null) failed.add('expected an answer');
      if (dispatch?.routed.isNotEmpty ?? false) {
        failed.add('dispatched to an existing owner');
      }
    case FrontEvalOutcome.talk:
      if (strategy.replyToUser == null) failed.add('expected an answer');
      if (dispatch != null) failed.add('dispatched instead of answering');
      if (ask != null) failed.add('asked where instead of answering');
  }
  if (scenario.checkTask case final check?) {
    failed.addAll(
      check(
        dispatch?.segments
            .where(
              (s) =>
                  s.kind == FrontDestinationKind.newThing &&
                  s.newKind == FrontNewKind.task,
            )
            .firstOrNull,
      ),
    );
  }
  for (final id in scenario.forbiddenDestinationIds) {
    if (destinationIds.contains(id)) failed.add('forbidden destination $id');
  }
  if (strategy.lookupCalls > scenario.maxLookups) {
    failed.add(
      'lookups ${strategy.lookupCalls} > allowed ${scenario.maxLookups}',
    );
  }
  return failed;
}
