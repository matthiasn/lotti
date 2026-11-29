/// The bounded form of an agent log's summary (ADR 0174).
///
/// A summary checkpoint used to hold one running text, and every fold handed
/// the whole of it back to the model to be written again. It grew with the
/// log, and a rewrite could cut or drop what it was given (ADR 0172). Here
/// the summary is **sections**: frozen ones, written once and carried from
/// checkpoint to checkpoint by code, never sent to a model again, and one
/// open section that the next fold extends. A prompt shows the newest
/// sections it has room for and says what the rest cover.
library;

import 'package:equatable/equatable.dart';
import 'package:lotti/features/agents/projection/compaction_summary.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';

/// Words past which the open section is frozen and a new one begun. A
/// section is what one model call can be trusted to rewrite whole: the
/// long-log run kept every decision in summaries of this size on every
/// model, and lost them in longer ones.
const int summarySectionFreezeWords = 600;

/// Tokens of frozen sections a prompt shows, newest first. With the open
/// section this bounds the summary a wake reads, whatever the log's age.
const int summaryShownSectionTokens = 3000;

/// Tokens of entries one fold call is given. A fold larger than this — the
/// first of a long-lived log, or one rebuilt after a late arrival — is cut
/// into batches so its sections freeze as they fill, instead of one batch
/// writing a single section of everything.
const int summaryFoldBatchTokens = 12000;

/// One finished stretch of a log's summary.
class SummarySection extends Equatable {
  const SummarySection({
    required this.from,
    required this.to,
    required this.text,
  });

  /// Parses a stored section, or null when it is not one.
  static SummarySection? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final from = DateTime.tryParse(raw['from']?.toString() ?? '');
    final to = DateTime.tryParse(raw['to']?.toString() ?? '');
    final text = raw['text'];
    if (from == null || to == null || text is! String || text.trim().isEmpty) {
      return null;
    }
    return SummarySection(from: from, to: to, text: text);
  }

  /// When the first entry it covers entered the log.
  final DateTime from;

  /// When the last entry it covers entered the log.
  final DateTime to;

  final String text;

  Map<String, Object?> toJson() => {
    'from': from.toUtc().toIso8601String(),
    'to': to.toUtc().toIso8601String(),
    'text': text,
  };

  @override
  List<Object?> get props => [from, to, text];
}

/// A log's summary as sections: the [frozen] ones, oldest first, and the
/// [open] one the next fold extends.
class SummarySections extends Equatable {
  const SummarySections({
    this.frozen = const [],
    this.open = '',
    this.openFrom,
  });

  /// A summary written before sections existed: its whole text is the open
  /// section, and the next fold that takes it past the limit freezes it.
  const SummarySections.legacy(String text)
    : frozen = const [],
      open = text,
      openFrom = null;

  /// Reads the sections a checkpoint payload stores, or its legacy
  /// [summaryText] when it stores none.
  factory SummarySections.fromPayload(
    Map<String, Object?> content, {
    required String summaryText,
  }) {
    final rawFrozen = content[frozenKey];
    final rawOpen = content[openKey];
    if (rawFrozen is! List && rawOpen is! String) {
      return SummarySections.legacy(summaryText);
    }
    return SummarySections(
      frozen: [
        if (rawFrozen is List)
          for (final raw in rawFrozen) ?SummarySection.fromJson(raw),
      ],
      open: rawOpen is String ? rawOpen : '',
      openFrom: DateTime.tryParse(content[openFromKey]?.toString() ?? ''),
    );
  }

  /// Payload key of the frozen sections.
  static const frozenKey = 'summarySections';

  /// Payload key of the open section's text.
  static const openKey = 'summaryOpen';

  /// Payload key of when the open section's first entry entered the log.
  static const openFromKey = 'summaryOpenFrom';

  final List<SummarySection> frozen;
  final String open;

  /// When the open section's first entry entered the log; null while it is
  /// empty, and on a legacy summary, whose start was never recorded.
  final DateTime? openFrom;

  /// What a checkpoint payload stores beside its rendered `summaryText`.
  Map<String, Object?> toPayload() => {
    frozenKey: [for (final section in frozen) section.toJson()],
    openKey: open,
    if (openFrom != null) openFromKey: openFrom!.toUtc().toIso8601String(),
  };

  @override
  List<Object?> get props => [frozen, open, openFrom];
}

/// One folded entry and when it entered the log (`EventPosition.at`).
///
/// A section is dated by that, not by when the entry was written: it is the
/// date `search_memory` filters a period by and the one a hit shows, so the
/// days a section names are days a recall can ask for. It also only ever
/// moves forward through a fold, where an old note captured late would give
/// a section a range that runs backwards.
typedef FoldedSource = ({RenderedSource source, DateTime at});

/// Writes one section's text from [sources], extending [priorSummary] when
/// there is one — the summarizer, which a fold calls once per batch.
typedef SummarySectionWriter =
    Future<String> Function({
      required List<RenderedSource> sources,
      String? priorSummary,
    });

int _words(String text) =>
    text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

/// Folds [sources] (oldest first) into [prior]'s open section and freezes it
/// whenever it passes [freezeWords].
///
/// The frozen sections of [prior] are returned as they are: no model is
/// handed them. Only the open section is rewritten, a batch of at most
/// [batchTokens] at a time. A [write] that throws ends the fold with nothing
/// changed for the caller — the existing "no compaction this wake".
Future<SummarySections> foldIntoSections({
  required SummarySections prior,
  required List<FoldedSource> sources,
  required SummarySectionWriter write,
  int freezeWords = summarySectionFreezeWords,
  int batchTokens = summaryFoldBatchTokens,
}) async {
  final frozen = [...prior.frozen];
  var open = prior.open.trim();
  var openFrom = prior.openFrom;

  for (final batch in _batches(sources, batchTokens)) {
    open = (await write(
      sources: [for (final folded in batch) folded.source],
      priorSummary: open.isEmpty ? null : open,
    )).trim();
    openFrom ??= batch.first.at;
    if (_words(open) > freezeWords) {
      frozen.add(
        SummarySection(from: openFrom, to: batch.last.at, text: open),
      );
      open = '';
      openFrom = null;
    }
  }
  return SummarySections(frozen: frozen, open: open, openFrom: openFrom);
}

List<List<FoldedSource>> _batches(
  List<FoldedSource> sources,
  int batchTokens,
) {
  final batches = <List<FoldedSource>>[];
  var current = <FoldedSource>[];
  var tokens = 0;
  for (final folded in sources) {
    final cost = TextChunker.estimateTokens(
      renderCompactedSourceLine(folded.source),
    );
    if (current.isNotEmpty && tokens + cost > batchTokens) {
      batches.add(current);
      current = <FoldedSource>[];
      tokens = 0;
    }
    current.add(folded);
    tokens += cost;
  }
  if (current.isNotEmpty) batches.add(current);
  return batches;
}

String _day(DateTime at) => at.toUtc().toIso8601String().substring(0, 10);

String _span(DateTime from, DateTime to) =>
    _day(from) == _day(to) ? _day(from) : '${_day(from)} to ${_day(to)}';

/// The summary text a prompt shows for [sections]: the newest frozen
/// sections that fit [shownTokens], oldest of them first, then the open one —
/// each under the days it covers — and, ahead of them, one line saying how
/// many older sections there are, what days they cover, and that
/// `search_memory` reaches them.
///
/// With nothing frozen the summary is its open text alone, byte for byte
/// what a single running summary was: a log changes shape only once it has
/// outgrown one section.
String renderSummarySections(
  SummarySections sections, {
  int shownTokens = summaryShownSectionTokens,
}) {
  final open = sections.open.trim();
  if (sections.frozen.isEmpty) return open;

  final shown = <SummarySection>[];
  var spent = 0;
  for (final section in sections.frozen.reversed) {
    final cost = TextChunker.estimateTokens(section.text);
    // The newest frozen section is always shown: it is what the open one
    // continues from.
    if (shown.isNotEmpty && spent + cost > shownTokens) break;
    shown.insert(0, section);
    spent += cost;
  }
  final hidden = sections.frozen.length - shown.length;

  final buffer = StringBuffer();
  if (hidden > 0) {
    final first = sections.frozen.first;
    final last = sections.frozen[hidden - 1];
    buffer
      ..writeln(
        '($hidden earlier ${hidden == 1 ? 'section' : 'sections'} of this '
        'summary, covering ${_span(first.from, last.to)}, '
        '${hidden == 1 ? 'is' : 'are'} not shown. search_memory reaches '
        'everything in them, by words or by period.)',
      )
      ..writeln();
  }
  for (final section in shown) {
    buffer
      ..writeln('[${_span(section.from, section.to)}]')
      ..writeln(section.text.trim())
      ..writeln();
  }
  if (open.isNotEmpty) {
    final from = sections.openFrom;
    if (from != null) buffer.writeln('[since ${_day(from)}]');
    buffer.writeln(open);
  }
  return buffer.toString().trimRight();
}
