@Tags(['eval-live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/companion/model/companion_reaction.dart';
import 'package:lotti/features/front_agent/model/front_logged_time_chart.dart';
import 'package:lotti/features/front_agent/model/front_reply_surface.dart';
import 'package:lotti/features/front_agent/model/front_report_quote.dart';
import 'package:lotti/features/front_agent/model/front_routing_index.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_contract.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_strategy.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_workflow.dart';
import 'package:lotti/features/front_agent/workflow/front_report_lookups.dart';
import 'package:lotti/features/insights/model/insights_models.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import 'support/front_agent_answer_scenarios.dart';
import 'support/front_agent_routing_scenarios.dart';

/// Her answer to a question against a real model, scenario by scenario, with
/// the production strategy, system message and reply parser, a hand-held
/// index (`frontEvalIndex`) and fixed lookup results — so the thing measured
/// is whether a model writes her answer in the reply format: UI blocks
/// first, prose always, cards by id.
///
/// Per scenario and model it reports whether an answer was taken, its prose,
/// the components drawn, the format failures logged, and the provider calls
/// against the three-call bound. A capacity error (HTTP 429) is retried with
/// exponential backoff. The artifact goes outside the repository.
///
/// Run it with:
///
/// ```sh
/// LOTTI_FRONT_ANSWER_EVAL_LIVE=1 \
///   MISTRAL_API_KEY=… \
///   FRONT_ANSWER_EVAL_JSON=/tmp/front-answer-eval.json \
///   fvm flutter test test/features/ai/eval/front_agent_answer_eval_live_test.dart
/// ```
///
/// `FRONT_ANSWER_EVAL_MODELS` (comma-separated) picks the models,
/// `FRONT_ANSWER_EVAL_RUNS` how often each scenario runs and
/// `FRONT_ANSWER_EVAL_SCENARIOS` (comma-separated) which. The provider is
/// Mistral unless `FRONT_ANSWER_EVAL_PROVIDER_TYPE` names another, with
/// `FRONT_ANSWER_EVAL_BASE_URL` and `FRONT_ANSWER_EVAL_API_KEY` — how LottiGym
/// runs it on Melious.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  test(
    'answers every scenario through the real contract and reports',
    timeout: const Timeout(Duration(minutes: 30)),
    () async {
      HttpOverrides.global = null;
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);

      final env = Platform.environment;
      final providerType = InferenceProviderType.values.byName(
        env['FRONT_ANSWER_EVAL_PROVIDER_TYPE'] ?? 'mistral',
      );
      final apiKey =
          env['FRONT_ANSWER_EVAL_API_KEY'] ?? env['MISTRAL_API_KEY'] ?? '';
      final output = env['FRONT_ANSWER_EVAL_JSON'];
      expect(apiKey, isNotEmpty, reason: 'Set MISTRAL_API_KEY');
      expect(output, isNotNull, reason: 'Set FRONT_ANSWER_EVAL_JSON');
      final artifactFile = File(output!).absolute;
      expect(
        artifactFile.path.startsWith(
          '${Directory.current.absolute.path}${Platform.pathSeparator}',
        ),
        isFalse,
        reason: 'Generated model output must stay outside the repository',
      );
      final models =
          (env['FRONT_ANSWER_EVAL_MODELS'] ??
                  'mistral-large-4-0,deepseek-v4-1-flash-1017,zai-glm-5-3-flash')
              .split(',');
      final runs = int.parse(env['FRONT_ANSWER_EVAL_RUNS'] ?? '1');
      final selected = env['FRONT_ANSWER_EVAL_SCENARIOS']
          ?.split(',')
          .map((id) => id.trim())
          .toSet();
      expect(
        selected?.difference({for (final s in frontAnswerScenarios) s.id}),
        anyOf(isNull, isEmpty),
        reason: 'FRONT_ANSWER_EVAL_SCENARIOS names an unknown scenario',
      );
      final scenarios = frontAnswerScenarios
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
                id: 'front-answer-eval-provider',
                name: 'Front answer eval',
                baseUrl:
                    env['FRONT_ANSWER_EVAL_BASE_URL'] ??
                    ProviderConfig.defaultBaseUrls[providerType]!,
                apiKey: apiKey,
                inferenceProviderType: providerType,
                createdAt: DateTime(2026, 11, 12),
              )
              as AiConfigInferenceProvider;
      final inferenceRepo = CloudInferenceWrapper(
        cloudRepository: container.read(cloudInferenceRepositoryProvider),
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
      final today = DateTime(now.year, now.month, now.day);
      final due = [
        for (final row in frontEvalIndex.rows)
          if (row.id == 'task-fish-order' || row.id == 'task-bay-c-seam') row,
      ];
      expect(due, hasLength(2));

      final rows = <Map<String, Object?>>[];
      var passed = 0;
      var total = 0;
      for (final model in models) {
        for (final scenario in scenarios) {
          for (var run = 0; run < runs; run++) {
            total++;
            final formatFailures = <String>[];
            final logger = MockDomainLogger();
            when(
              () => logger.log(
                any(),
                any(),
                subDomain: any(named: 'subDomain'),
                level: any(named: 'level'),
              ),
            ).thenAnswer((invocation) {
              final message = invocation.positionalArguments[1] as String;
              if (message.startsWith('front reply format')) {
                formatFailures.add(message);
              }
            });
            // A retry after a 429 is a new turn: a strategy kept from the
            // failed attempt would still count its lookups.
            FrontAgentStrategy newStrategy() => FrontAgentStrategy(
              syncService: syncService,
              domainLogger: logger,
              agentId: 'front-answer-eval',
              threadId: 'thread-${scenario.id}',
              runKey: 'run-${scenario.id}-$run',
              input: scenario.input,
              index: frontEvalIndex,
              now: now,
              corpusMatcher: (_) async => const [],
              dueTaskLister: (query) async => FrontDueTasks(
                window: query.window,
                today: today,
                through: today,
                rows: scenario.dueNone ? const [] : due,
              ),
              loggedTimeSummarizer: (query) async => FrontLoggedTime(
                period: query.period,
                from: today.subtract(const Duration(days: 6)),
                through: today,
                byCategory: const [
                  (name: 'Colony care', seconds: 64800),
                  (name: 'Station maintenance', seconds: 50400),
                ],
                chart: const FrontLoggedTimeChart(
                  range: InsightsRange(startDay: 20397, endDayExclusive: 20404),
                  categoryIds: {},
                ),
              ),
              reports: FrontReportLookups(
                reader: (ids) async => {
                  for (final id in ids) id: ?frontAnswerReports[id],
                },
              ),
            );

            var strategy = newStrategy();
            final watch = Stopwatch()..start();
            Object? failure;
            var providerCalls = 0;
            try {
              await _withBackoff(() async {
                strategy = newStrategy();
                formatFailures.clear();
                final conversationId = conversations.createConversation(
                  systemMessage: frontAgentSystemMessage(CompanionSass.warm),
                );
                try {
                  // The turn as the workflow runs it: one send, her answer
                  // taken, then the one repair the budget allows.
                  Future<void> send(String message, int budget) =>
                      conversations.sendMessage(
                        conversationId: conversationId,
                        message: message,
                        model: model,
                        provider: provider,
                        inferenceRepo: inferenceRepo,
                        tools: tools,
                        temperature: 0,
                        strategy: strategy,
                        rethrowInferenceErrors: true,
                        turnBudget: budget,
                      );
                  await send(
                    renderFrontTurn(
                      index: frontEvalIndex,
                      recent: const [],
                      input: scenario.input,
                      now: now,
                    ),
                    frontProviderCallsPerTurn,
                  );
                  final manager = conversations.getConversation(conversationId);
                  frontTakeAnswer(strategy, manager);
                  final calls = manager?.turnCount ?? frontProviderCallsPerTurn;
                  if (!strategy.hasTerminalOutput &&
                      calls < frontProviderCallsPerTurn) {
                    await send(
                      frontContinuationInstruction(
                        answerLookups: strategy.answerLookupCalls,
                        rejectedDispatches: strategy.rejectedDispatches,
                      ),
                      frontProviderCallsPerTurn - calls,
                    );
                    frontTakeAnswer(strategy, manager);
                  }
                  providerCalls = manager?.turnCount ?? 0;
                } finally {
                  conversations.deleteConversation(conversationId);
                }
              });
            } catch (error) {
              failure = error;
            }
            watch.stop();

            final drawn = [
              for (final component in strategy.replyComponents)
                component['component'],
            ];
            final cards = {
              for (final component in strategy.replyComponents)
                if (component case {'items': final List<Object?> items})
                  for (final item in items) (item! as Map)['id'],
            };
            final quoted = <String, Set<String>>{};
            for (final component in strategy.replyComponents) {
              if (component['component'] !=
                  FrontReplyComponents.reportSections) {
                continue;
              }
              final quote = FrontReportQuote.fromJson(component['quote']);
              if (quote == null) continue;
              quoted
                  .putIfAbsent(quote.taskId, () => {})
                  .addAll(quote.sections.map((section) => section.title));
            }
            final failed = <String>[
              if (failure != null) 'threw',
              if (strategy.replyToUser == null) 'no answer taken',
              if (formatFailures.isNotEmpty) 'format failure logged',
              for (final want in scenario.wants)
                if (!drawn.contains(want)) 'missing $want',
              if (scenario.proseOnly &&
                  drawn.any((type) => type != FrontReplyComponents.text))
                'drew UI with nothing to show',
              for (final id in scenario.cardIds)
                if (!cards.contains(id)) 'missing card $id',
              if (strategy.dispatch != null) 'dispatched a question',
              for (final MapEntry(key: taskId, value: titles)
                  in scenario.quotes.entries)
                for (final title in titles)
                  if (!(quoted[taskId]?.contains(title) ?? false))
                    'did not quote $title of $taskId',
            ];
            if (failed.isEmpty) passed++;
            rows.add({
              'modelId': model,
              'scenarioId': scenario.id,
              'passed': failed.isEmpty,
              'input': scenario.input,
              'answer': strategy.replyToUser,
              'drawn': drawn,
              'cards': cards.toList(),
              'quoted': {
                for (final MapEntry(:key, :value) in quoted.entries)
                  key: value.toList(),
              },
              'formatFailures': formatFailures,
              'lookupCalls': strategy.lookupCalls,
              'providerCalls': providerCalls,
              'latencyMs': watch.elapsedMilliseconds,
              'error': failure?.toString(),
              'failedChecks': failed,
            });
            artifactFile.writeAsStringSync(
              const JsonEncoder.withIndent('  ').convert({
                'schemaVersion': 1,
                'models': models,
                'total': total,
                'passed': passed,
                'results': rows,
              }),
            );
          }
        }
      }
      // The artifact is the result; a model may lose a scenario without the
      // run being a failure, but a run that never reached a model is.
      expect(rows.where((r) => r['error'] != null), isEmpty);
    },
    skip: Platform.environment['LOTTI_FRONT_ANSWER_EVAL_LIVE'] == '1'
        ? false
        : 'Set LOTTI_FRONT_ANSWER_EVAL_LIVE=1 (and MISTRAL_API_KEY) to run '
              'the live answer eval.',
  );
}

/// Runs [body], and again after a wait that doubles each time, while the
/// provider answers that it is out of capacity (HTTP 429).
Future<void> _withBackoff(Future<void> Function() body) async {
  for (var attempt = 0; ; attempt++) {
    try {
      return await body();
    } catch (error) {
      if (!'$error'.contains('429') || attempt >= 7) rethrow;
      await Future<void>.delayed(Duration(seconds: 2 << attempt));
    }
  }
}
