import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/model/agent_token_usage.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/ui/agent_token_usage_section.dart';
import 'package:lotti/features/ai_consumption/model/consumption_aggregation_models.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';
import '../../ai_consumption/test_utils.dart';

const _testAgentId = 'test-agent-id';

Widget _buildSubject({
  FutureOr<List<AgentTokenUsageSummary>> Function(Ref, String)?
  summariesOverride,
  ConsumptionTotals totals = ConsumptionTotals.empty,
}) {
  return makeTestableWidget(
    const AgentTokenUsageSection(agentId: _testAgentId),
    overrides: [
      agentTokenUsageSummariesProvider.overrideWith(
        summariesOverride ?? (ref, agentId) async => <AgentTokenUsageSummary>[],
      ),
      agentConsumptionTotalsProvider.overrideWith(
        (ref, agentId) => Stream.value(totals),
      ),
    ],
  );
}

const _singleModelSummaries = [
  AgentTokenUsageSummary(
    modelId: 'models/gemini-2.5-pro',
    inputTokens: 1500,
    outputTokens: 300,
    thoughtsTokens: 200,
    cachedInputTokens: 100,
    wakeCount: 5,
  ),
];

const _multiModelSummaries = [
  AgentTokenUsageSummary(
    modelId: 'models/gemini-2.5-pro',
    inputTokens: 1000,
    outputTokens: 200,
    thoughtsTokens: 100,
    cachedInputTokens: 50,
    wakeCount: 3,
  ),
  AgentTokenUsageSummary(
    modelId: 'claude-sonnet',
    inputTokens: 500,
    outputTokens: 100,
    thoughtsTokens: 50,
    cachedInputTokens: 25,
    wakeCount: 2,
  ),
];

void main() {
  group('AgentTokenUsageSection – cost attribution', () {
    testWidgets("the heading carries the agent's lifetime cost", (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildSubject(
          totals: makeConsumptionTotals(
            callCount: 3,
            impactCallCount: 2,
            inputTokens: 1200,
            outputTokens: 800,
            totalTokens: 2000,
            credits: 0.42,
            energyKwh: 0.012,
            carbonGCo2: 3.4,
            waterLiters: 0.012,
          ),
        ),
      );
      await tester.pump();

      final pill = find.byKey(const ValueKey('agent-consumption-totals'));
      expect(
        find.descendant(of: pill, matching: find.text('€0.42 · 12 Wh · 3.4 g')),
        findsOneWidget,
      );
    });

    testWidgets('an agent that has made no calls shows no cost', (
      tester,
    ) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pump();

      expect(find.textContaining('€'), findsNothing);
    });
  });

  group('AgentTokenUsageSection', () {
    testWidgets('shows heading text', (tester) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pump();

      final context = tester.element(find.byType(AgentTokenUsageSection));
      expect(
        find.text(context.messages.agentTokenUsageHeading),
        findsOneWidget,
      );
    });

    testWidgets('shows loading indicator while data loads', (tester) async {
      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) =>
              Completer<List<AgentTokenUsageSummary>>().future,
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows empty message when no data', (tester) async {
      await tester.pumpWidget(_buildSubject());
      await tester.pump();

      final context = tester.element(find.byType(AgentTokenUsageSection));
      expect(
        find.text(context.messages.agentTokenUsageEmpty),
        findsOneWidget,
      );
    });

    testWidgets('shows error message on failure', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const AgentTokenUsageSection(agentId: _testAgentId),
          overrides: [
            agentTokenUsageSummariesProvider(_testAgentId).overrideWithValue(
              AsyncValue<List<AgentTokenUsageSummary>>.error(
                Exception('token fetch failed'),
                StackTrace.current,
              ),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(
        find.textContaining('token fetch failed'),
        findsOneWidget,
      );
    });

    testWidgets('displays model name without path prefix', (tester) async {
      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => [
            const AgentTokenUsageSummary(
              modelId: 'providers/anthropic/models/claude-3-opus',
              inputTokens: 10,
            ),
          ],
        ),
      );
      await tester.pump();

      // Should show only the portion after the last slash
      expect(find.text('claude-3-opus'), findsOneWidget);
      expect(
        find.text('providers/anthropic/models/claude-3-opus'),
        findsNothing,
      );
    });

    testWidgets('displays model name as-is when no slash present', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => [
            const AgentTokenUsageSummary(
              modelId: 'gpt-4o',
              inputTokens: 10,
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('gpt-4o'), findsOneWidget);
    });
  });

  group('TokenUsageTable - wide layout', () {
    testWidgets('renders Table widget with header row at wide width', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => _singleModelSummaries,
        ),
      );
      await tester.pump();

      expect(find.byType(Table), findsOneWidget);

      final context = tester.element(find.byType(AgentTokenUsageSection));
      expect(
        find.text(context.messages.agentTokenUsageModel),
        findsOneWidget,
      );
      expect(
        find.text(context.messages.agentTokenUsageInputTokens),
        findsOneWidget,
      );
      expect(
        find.text(context.messages.agentTokenUsageOutputTokens),
        findsOneWidget,
      );
    });

    testWidgets('shows formatted token counts in wide layout', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => _singleModelSummaries,
        ),
      );
      await tester.pump();

      expect(find.text('gemini-2.5-pro'), findsOneWidget);
      expect(find.text('1,500'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);
      expect(find.text('200'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      // No total row for single model
      final context = tester.element(find.byType(AgentTokenUsageSection));
      expect(
        find.text(context.messages.agentTokenUsageTotalTokens),
        findsNothing,
      );
    });

    testWidgets('shows grand total row when multiple models in wide layout', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => _multiModelSummaries,
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(AgentTokenUsageSection));

      expect(
        find.text(context.messages.agentTokenUsageTotalTokens),
        findsOneWidget,
      );

      // Grand totals: 1500, 300, 150, 75, 5
      expect(find.text('1,500'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);
      expect(find.text('150'), findsOneWidget);
      expect(find.text('75'), findsOneWidget);

      expect(find.text('gemini-2.5-pro'), findsOneWidget);
      expect(find.text('claude-sonnet'), findsOneWidget);

      // Cache hit rate per model (50/1000, 25/500) and for the total
      // (75/1500): 5% in all three rows.
      expect(find.text('5%'), findsNWidgets(3));
    });

    testWidgets('shows the cache hit rate column in wide layout', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => const [
            AgentTokenUsageSummary(
              modelId: 'mistral-small-latest',
              inputTokens: 1234,
              outputTokens: 89,
              cachedInputTokens: 567,
              wakeCount: 1,
            ),
            AgentTokenUsageSummary(
              modelId: 'local-model',
              inputTokens: 900,
              outputTokens: 12,
              wakeCount: 1,
            ),
          ],
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(AgentTokenUsageSection));
      expect(
        find.text(context.messages.agentTokenUsageCacheHitRate),
        findsOneWidget,
      );
      // 567 of 1,234 input tokens cached; the total row carries the same
      // share because the second model did not report cache usage.
      expect(find.text('567'), findsNWidgets(2));
      expect(find.text('46%'), findsNWidgets(2));
      // Neither a count nor a hit rate was reported for the local model.
      expect(find.text('—'), findsNWidgets(2));
      expect(find.text('0%'), findsNothing);
    });
  });

  group('TokenUsageTable - narrow layout', () {
    testWidgets('distinguishes a reported miss from missing cache data', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, id) async => const [
            AgentTokenUsageSummary(modelId: 'unknown', inputTokens: 80),
            AgentTokenUsageSummary(
              modelId: 'miss',
              inputTokens: 40,
              cachedInputTokens: 0,
            ),
          ],
        ),
      );
      await tester.pump();
      expect(find.byType(Table), findsNothing);
      expect(find.text('—'), findsNWidgets(2));
      // The measured model and the aggregate both report a real zero.
      expect(find.text('0%'), findsNWidgets(2));
    });

    testWidgets('renders card layout instead of Table at narrow width', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => _singleModelSummaries,
        ),
      );
      await tester.pump();

      // No Table in narrow layout
      expect(find.byType(Table), findsNothing);

      // Model name shown as card header
      expect(find.text('gemini-2.5-pro'), findsOneWidget);

      // Token values still displayed
      expect(find.text('1,500'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);
      expect(find.text('200'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets(
      'shows label:value pairs with localized labels in narrow layout',
      (tester) async {
        tester.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view
            ..resetPhysicalSize()
            ..resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _buildSubject(
            summariesOverride: (ref, agentId) async => _singleModelSummaries,
          ),
        );
        await tester.pump();

        final context = tester.element(find.byType(AgentTokenUsageSection));

        // Labels are present as "Label: " prefix text
        expect(
          find.textContaining(context.messages.agentTokenUsageInputTokens),
          findsOneWidget,
        );
        expect(
          find.textContaining(context.messages.agentTokenUsageOutputTokens),
          findsOneWidget,
        );
        // 100 of 1,500 input tokens cached rounds to 7%.
        expect(
          find.text('${context.messages.agentTokenUsageCacheHitRate}: '),
          findsOneWidget,
        );
        expect(find.text('7%'), findsOneWidget);
      },
    );

    testWidgets('shows total card with divider for multiple models in narrow', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => _multiModelSummaries,
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(AgentTokenUsageSection));

      // Both model names
      expect(find.text('gemini-2.5-pro'), findsOneWidget);
      expect(find.text('claude-sonnet'), findsOneWidget);

      // Total card
      expect(
        find.text(context.messages.agentTokenUsageTotalTokens),
        findsOneWidget,
      );

      // Divider separating models from total
      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('no total card for single model in narrow layout', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSubject(
          summariesOverride: (ref, agentId) async => _singleModelSummaries,
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(AgentTokenUsageSection));
      expect(
        find.text(context.messages.agentTokenUsageTotalTokens),
        findsNothing,
      );
      expect(find.byType(Divider), findsNothing);
    });
  });
}
