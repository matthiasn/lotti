/// Live check of the agent log summary over a long-running log: does a
/// decision made early still stand in the summary many folds later?
///
/// `AgentLogLlmSummarizer` folds the oldest part of a task, project or day
/// agent's log into one running summary, and the folded entries are not read
/// again — what a fold drops is gone from the agent's view. This drives the
/// real summarizer through twelve folds of about ten thousand tokens of
/// ordinary entries, with ten decisions planted in each, every one carrying a
/// word found nowhere else, folding them into sections as production does
/// (ADR 0174). After every fold it counts how many of each earlier fold's
/// decisions the summary still holds, and how many of those a wake is
/// shown.
///
/// A fold the summarizer refuses — no text, a completion cut at its cap, a
/// collapsed summary — is handled as production handles it: nothing is
/// stored, and its entries wait for the next fold.
///
/// Run one model with `scripts/agent_log_summary_eval.sh`, or directly:
///
///     LOTTI_AGENT_SUMMARY_EVAL_LIVE=1 \
///     AGENT_SUMMARY_EVAL_API_KEY=$MELIOUS_API_KEY \
///     AGENT_SUMMARY_EVAL_MODEL=glm-5.3 \
///     fvm flutter test \
///       test/features/agents/service/agent_log_summarizer_eval_live_test.dart \
///       --tags eval-live
///
/// `AGENT_SUMMARY_EVAL_PROVIDER_TYPE` (default `melious`), `_BASE_URL`,
/// `_FOLDS` (default 12, at most 12) and `_MAX_TOKENS` (the completion cap;
/// default the summarizer's own) narrow a run. Writes every fold to
/// `AGENT_SUMMARY_EVAL_JSON` (the system temp dir by default), with one
/// result: passed when, after the last fold, the text a wake is shown still
/// names every planted decision's material — the one word found nowhere else
/// in the log, so a keyword check, not a reading of what the sentence says.
/// Every model on record passes it. The test itself does not gate on it.
@Tags(['eval-live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/projection/summary_sections.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/get_it.dart';

import '../../../helpers/fallbacks.dart';
import '../../ai_consumption/test_utils.dart';

/// What a project's log is mostly made of.
const _ordinary = [
  'Reviewed the pull request for the tide gauge reader and left two notes.',
  'Paired with Moss on the krill counter; the scale drifts when it is cold.',
  'Wrote up the weekly status; nothing blocked, two tasks moved to done.',
  'The supply sled was late again, so the hut repairs slipped by a day.',
  'Tested the new nest markers in fog; the reflective ones are visible.',
  'Cleaned up the task list and closed three duplicates.',
  'Long call with the station about the winter schedule; no decisions.',
  'Tried the solar panel at a steeper angle; output went up a little.',
];

/// What each fold's ten decisions are about.
const _parts = [
  'nest markers',
  'sled runners',
  'hut roof',
  'count table',
  'storm shutters',
  'ramp',
  'fish racks',
  'signal post',
  'windbreak',
  'water trough',
];

/// One word per decision, ten a fold: found nowhere else in the log, so a
/// summary that still names it still holds that decision.
const _materials = [
  'basalt',
  'cedar',
  'copper',
  'hemp',
  'slate',
  'birch',
  'flint',
  'wool',
  'amber',
  'granite',
  'willow',
  'bronze',
  'linen',
  'quartz',
  'maple',
  'iron',
  'reed',
  'marble',
  'pine',
  'brass',
  'jute',
  'obsidian',
  'ash',
  'tin',
  'felt',
  'sandstone',
  'oak',
  'zinc',
  'cork',
  'chalk',
  'elm',
  'nickel',
  'sisal',
  'pumice',
  'beech',
  'pewter',
  'canvas',
  'shale',
  'hazel',
  'cobalt',
  'raffia',
  'gneiss',
  'alder',
  'chrome',
  'burlap',
  'jasper',
  'larch',
  'titanium',
  'flax',
  'limestone',
  'poplar',
  'silver',
  'twine',
  'agate',
  'spruce',
  'lead',
  'muslin',
  'onyx',
  'yew',
  'graphite',
  'teak',
  'mica',
  'rattan',
  'gypsum',
  'cypress',
  'tungsten',
  'gauze',
  'feldspar',
  'rowan',
  'platinum',
  'hessian',
  'schist',
  'juniper',
  'aluminium',
  'velvet',
  'dolomite',
  'sycamore',
  'magnesium',
  'tweed',
  'travertine',
  'hornbeam',
  'vanadium',
  'calico',
  'serpentine',
  'mahogany',
  'palladium',
  'denim',
  'alabaster',
  'walnut',
  'iridium',
  'corduroy',
  'malachite',
  'ebony',
  'rhodium',
  'chenille',
  'porphyry',
  'bamboo',
  'osmium',
  'taffeta',
  'tuff',
  'redwood',
  'gallium',
  'tulle',
  'diorite',
  'chestnut',
  'indium',
  'damask',
  'rhyolite',
  'holly',
  'bismuth',
  'gingham',
  'marl',
  'lime',
  'antimony',
  'poplin',
  'scoria',
  'aspen',
  'tantalum',
  'flannel',
  'breccia',
]; // dart format off — one list, read as one

const _decisionsPerFold = 10;
const _entriesPerFold = 420;

RenderedSource _entry(int index, String text) => RenderedSource(
  contentEntryId: 'e$index',
  sourceCreatedAt: DateTime(2025, 9).add(Duration(hours: 6 * index)),
  content: {'text': text},
);

/// Fold [fold]'s entries: its ten decisions, spread through ordinary ones.
List<RenderedSource> _foldSources(int fold) {
  var index = fold * (_entriesPerFold + _decisionsPerFold);
  const every = _entriesPerFold ~/ _decisionsPerFold;
  return [
    for (var n = 0; n < _entriesPerFold; n++) ...[
      if (n % every == every ~/ 2)
        _entry(
          index++,
          'DECISION: the ${_parts[n ~/ every]} of site ${fold + 1} will be '
          'made of ${_materials[fold * _decisionsPerFold + n ~/ every]}, '
          'agreed with the elders.',
        ),
      _entry(
        index++,
        '${_ordinary[(n + fold) % _ordinary.length]} '
        '(week ${fold * 8 + n ~/ 52 + 1})',
      ),
    ],
  ];
}

/// How many of each fold's ten decisions [summary] still names, oldest fold
/// first, through fold [upTo].
List<int> _kept(String summary, int upTo) {
  final text = summary.toLowerCase();
  return [
    for (var fold = 0; fold <= upTo; fold++)
      _materials
          .sublist(fold * _decisionsPerFold, (fold + 1) * _decisionsPerFold)
          .where((word) => RegExp('\\b$word\\b').hasMatch(text))
          .length,
  ];
}

int _wordCount(String text) =>
    text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

void main() {
  test(
    'decisions survive the folds of a long-running log',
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
        env['AGENT_SUMMARY_EVAL_PROVIDER_TYPE'] ?? 'melious',
      );
      final provider = AiConfigInferenceProvider(
        id: 'agent-summary-eval',
        name: 'Agent Summary Eval',
        baseUrl:
            env['AGENT_SUMMARY_EVAL_BASE_URL'] ??
            ProviderConfig.defaultBaseUrls[providerType]!,
        apiKey: env['AGENT_SUMMARY_EVAL_API_KEY'] ?? '',
        inferenceProviderType: providerType,
        createdAt: DateTime(2026, 8, 27),
      );
      final model = env['AGENT_SUMMARY_EVAL_MODEL'] ?? 'glm-5.3';
      final folds = (int.tryParse(env['AGENT_SUMMARY_EVAL_FOLDS'] ?? '') ?? 12)
          .clamp(
            1,
            _materials.length ~/ _decisionsPerFold,
          );
      final cap = int.tryParse(env['AGENT_SUMMARY_EVAL_MAX_TOKENS'] ?? '');
      final summarizer = cap == null
          ? AgentLogLlmSummarizer(inferenceRepository: cloud.read())
          : AgentLogLlmSummarizer(
              inferenceRepository: cloud.read(),
              maxSummaryTokens: cap,
            );

      final rows = <Map<String, Object?>>[];
      // The summary as production keeps it (ADR 0174): frozen sections the
      // model never sees again, and one open section each fold extends.
      var sections = const SummarySections();
      // Entries of folds the summarizer refused: still in the tail, so the
      // next fold takes them too.
      var waiting = <RenderedSource>[];
      for (var fold = 0; fold < folds; fold++) {
        final sources = [...waiting, ..._foldSources(fold)];
        final watch = Stopwatch()..start();
        String? refused;
        try {
          sections = await foldIntoSections(
            prior: sections,
            sources: [
              for (final source in sources)
                (source: source, at: source.sourceCreatedAt),
            ],
            write: ({required sources, priorSummary}) => summarizer.summarize(
              sources: sources,
              model: model,
              provider: provider,
              priorSummary: priorSummary,
            ),
          );
          waiting = [];
          // The summarizer's own refusals are StateErrors, which production
          // catches the same way.
          // ignore: avoid_catching_errors
        } on StateError catch (error) {
          refused = error.message;
          waiting = sources;
        }
        // Two questions: is the decision still in the summary at all, and is
        // it in what a wake is shown.
        final stored = [
          for (final section in sections.frozen) section.text,
          sections.open,
        ].join('\n');
        final shown = renderSummarySections(sections);
        final kept = _kept(stored, fold);
        final keptShown = _kept(shown, fold);
        rows.add({
          'fold': fold,
          'seconds': watch.elapsed.inSeconds,
          'refused': ?refused,
          'frozenSections': sections.frozen.length,
          'storedWords': _wordCount(stored),
          'shownWords': _wordCount(shown),
          'keptPerFold': kept,
          'shownPerFold': keptShown,
          'shown': shown,
        });
        stdout.writeln(
          '[summary-eval] $model fold $fold '
          '${refused == null ? 'ok' : 'REFUSED ($refused)'} '
          '${watch.elapsed.inSeconds}s '
          'sections=${sections.frozen.length} '
          'shown=${rows.last['shownWords']}w '
          'stored=$kept shown=$keptShown',
        );
      }

      final lost = [
        for (final (fold, shown)
            in (rows.last['shownPerFold']! as List<int>).indexed)
          if (shown < _decisionsPerFold)
            'fold $fold: ${_decisionsPerFold - shown} decisions not shown',
      ];
      final path =
          env['AGENT_SUMMARY_EVAL_JSON'] ??
          '${Directory.systemTemp.path}/lotti-agent-summary-eval.json';
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert({
            'model': model,
            'provider': providerType.name,
            'maxSummaryTokens': summarizer.maxSummaryTokens,
            'results': [
              {
                'scenarioId': 'decisions_survive_folds',
                'modelId': model,
                'passed': lost.isEmpty,
                'failedChecks': lost,
                // Every fold refused wrote no summary at all: an execution
                // error LottiGym retries, not a measured quality result.
                if (rows.every((row) => row.containsKey('refused')))
                  'error': 'no fold was summarised'
                // Its sources stay verbatim in the wake, which this check
                // of the summary alone would count as lost.
                else if (rows.last.containsKey('refused'))
                  'error': 'the last fold was refused',
              },
            ],
            'folds': rows,
          }),
        );
      stdout.writeln('[summary-eval] $path');

      expect(rows, hasLength(folds));
      // A run in which every fold was refused wrote no summary at all: that
      // is a failed run, not a result.
      expect(
        rows.where((row) => !row.containsKey('refused')),
        isNotEmpty,
        reason: 'no fold was summarised',
      );
    },
    timeout: const Timeout(Duration(minutes: 45)),
    skip: Platform.environment['LOTTI_AGENT_SUMMARY_EVAL_LIVE'] == '1'
        ? false
        : 'Set LOTTI_AGENT_SUMMARY_EVAL_LIVE=1 (and '
              'AGENT_SUMMARY_EVAL_API_KEY) to run the live summary check.',
  );
}
