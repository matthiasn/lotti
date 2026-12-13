import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fallbacks.dart';
import '../../ai/benchmark/request_prefix.dart';
import '../integration/day_agent_pipeline_harness.dart';
import 'day_agent_wake_benchmark.dart';
import 'day_planner_corpus.dart';

final bool wakeBenchmarkEnabled =
    const String.fromEnvironment('LOTTI_BENCHMARK').isNotEmpty ||
    const bool.fromEnvironment('LOTTI_BENCHMARK');

void _expectNoHistoryGrowth({
  required String metric,
  required int oneMonth,
  required int twelveMonths,
}) {
  expect(
    twelveMonths,
    lessThanOrEqualTo(oneMonth),
    reason:
        '$metric grew with retained history: 1 month=$oneMonth, '
        '12 months=$twelveMonths',
  );
}

void _expectSameContext({
  required String metric,
  required int oneMonth,
  required int twelveMonths,
}) {
  expect(
    twelveMonths,
    oneMonth,
    reason:
        '$metric changed even though both corpora expose identical bounded '
        'context: 1 month=$oneMonth, 12 months=$twelveMonths',
  );
}

void main() {
  setUpAll(registerAllFallbackValues);

  test('the full-workflow harness produces every wake metric', () async {
    final benchmark = DayAgentWakeBenchmark(days: 2);
    final report = await benchmark.run();
    final samples = benchmark.comparisons;
    final capture = samples['parse']!.single;
    expect(capture.sharedBytes, isNull);
    expect(samples['digest']!.first.sharedBytes, isNull);
    final draft = samples['draft']!.single;
    expect(draft.previousBytes, capture.bytes);
    for (final section in [RequestSection.system, RequestSection.tools]) {
      final part = draft.sections[section]!;
      expect(part.sharedBytes, lessThan(part.bytes));
    }
    expect(samples['refine']!.first.previousBytes, draft.bytes);
    for (final wake in ['digest', 'refine']) {
      final pair = samples[wake]!;
      expect(pair.last.phase, RequestPhase.continuation);
      expect(pair.last.previousBytes, pair.first.bytes);
      expect(pair.last.firstChanged, RequestSection.messages);
      final tools = pair.last.sections[RequestSection.tools]!;
      expect(tools.sharedBytes, tools.bytes);
    }

    expect(
      report.keys,
      unorderedEquals(['parse', 'draft', 'refine', 'digest']),
    );
    for (final metric in report.values) {
      expect(metric.promptBytes, greaterThan(0));
      expect(metric.stablePrefixBytes, greaterThan(0));
      expect(metric.stablePrefixBytes, lessThan(metric.promptBytes));
      expect(metric.inputTokens, greaterThan(0));
      expect(metric.outputTokens, greaterThan(0));
      expect(metric.durationMicros, greaterThan(0));
      expect(metric.agentRepositoryReads, greaterThan(0));
      expect(metric.captureMetadataRowsReturned, greaterThan(0));
    }
    expect(report['parse']!.outputTokenCeiling, 4096);
    expect(report['draft']!.outputTokenCeiling, 8192);
    expect(report['refine']!.outputTokenCeiling, 4096);
    expect(report['digest']!.outputTokenCeiling, 16384);
    expect(report['parse']!.providerTurns, 1);
    expect(report['draft']!.providerTurns, 1);
    expect(report['refine']!.providerTurns, 2);
    expect(report['digest']!.providerTurns, 2);
  });

  test('aged production plans and rollups reach model prompts', () async {
    final benchmark = DayAgentWakeBenchmark(days: 15);

    await benchmark.run();

    expect(
      benchmark.modelPrompts['draft'],
      contains('Mon Jan 14 — draft plan.'),
    );
    expect(
      benchmark.modelPrompts['digest'],
      contains(r'\"daysWithPlans\": 7'),
    );
  });

  test('wake read counter covers every shared repository read path', () async {
    final repository = PipelineAgentRepository();

    await repository.getLinkById('missing-link');
    await repository.getAgentMessages('agent');
    await repository.getLinksFromMultiple(
      ['agent'],
      type: 'message_payload',
    );

    expect(repository.readCount, 3);
  });

  test(
    'wake context and repository work stay bounded from 1 to 12 months',
    () async {
      final oneMonth = await DayAgentWakeBenchmark(
        days: dayPlannerBenchmarkCorpora['1 month']!,
      ).run();
      final twelveMonths = await DayAgentWakeBenchmark(
        days: dayPlannerBenchmarkCorpora['12 months']!,
      ).run();

      for (final wake in ['parse', 'draft', 'refine', 'digest']) {
        final baseline = oneMonth[wake]!;
        final aged = twelveMonths[wake]!;

        // Zero growth is intentional: both fixtures expose the same current
        // day and bounded seven-day context. Older seeded plans are outside
        // every prompt window, so accepting even a small delta would normalize
        // the unbounded-history regression this gate exists to catch.
        _expectSameContext(
          metric: '$wake.promptBytes',
          oneMonth: baseline.promptBytes,
          twelveMonths: aged.promptBytes,
        );
        _expectNoHistoryGrowth(
          metric: '$wake.agentRepositoryReads',
          oneMonth: baseline.agentRepositoryReads,
          twelveMonths: aged.agentRepositoryReads,
        );
        _expectSameContext(
          metric: '$wake.captureMetadataRowsReturned',
          oneMonth: baseline.captureMetadataRowsReturned,
          twelveMonths: aged.captureMetadataRowsReturned,
        );
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'wake prompt and token cost across 1, 6 and 12 simulated months',
    () async {
      final reports = <String, Map<String, DayAgentWakeMetric>>{};
      for (final corpus in dayPlannerBenchmarkCorpora.entries) {
        reports[corpus.key] = await DayAgentWakeBenchmark(
          days: corpus.value,
          emitSamples: true,
        ).run();
      }

      final buffer = StringBuffer()
        ..writeln()
        ..writeln('Day-agent full-workflow cost by simulated install age')
        ..writeln();
      final header = [
        'wake.metric',
        ...dayPlannerBenchmarkCorpora.keys,
      ].join(' | ');
      buffer
        ..writeln(header)
        ..writeln('-' * header.length);
      for (final wake in ['parse', 'draft', 'refine', 'digest']) {
        for (final metricName in [
          'promptBytes',
          'stablePrefixBytes',
          'inputTokens',
          'outputTokens',
          'durationMicros',
          'agentRepositoryReads',
          'captureMetadataRowsReturned',
          'outputTokenCeiling',
          'providerTurns',
        ]) {
          buffer.writeln(
            [
              '$wake.$metricName',
              for (final label in dayPlannerBenchmarkCorpora.keys)
                '${reports[label]![wake]!.toJson()[metricName]}',
            ].join(' | '),
          );
        }
      }
      // ignore: avoid_print
      print(buffer);

      for (final report in reports.values) {
        expect(
          report.keys,
          unorderedEquals(['parse', 'draft', 'refine', 'digest']),
        );
      }
    },
    skip: wakeBenchmarkEnabled
        ? false
        : 'Full-workflow corpus benchmark is opt-in: run with '
              '--dart-define=LOTTI_BENCHMARK=1.',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
