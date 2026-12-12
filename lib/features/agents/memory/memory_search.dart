/// The `search_memory` tool shared by every agent that recalls from its own
/// memory log (ADR 0057 decision 1): the parameter schema, argument parsing,
/// the search itself over an [AgentLogCompactor], and the text the model reads
/// back. Each agent supplies only its corpus — the inline events the compactor
/// scans beside the agent's observations — and the tool's description.
library;

import 'package:lotti/features/agents/memory/memory_links.dart';
import 'package:lotti/features/agents/sync/agent_log_compactor.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';

/// The parameters a memory-search tool declares: `query` keywords and/or a
/// `from`/`to` period, or `ids` to pull up, and a `limit`.
const Map<String, Object?> memorySearchParameters = {
  'type': 'object',
  'properties': memorySearchProperties,
  'additionalProperties': false,
};

/// Shared so log-reading agents can additionally advertise continuations.
const Map<String, Object> memorySearchProperties = {
  'query': {
    'type': 'string',
    'description': 'Keywords to match (all must appear, any order).',
  },
  'ids': {
    'type': 'array',
    'items': {'type': 'string'},
    'description':
        'Specific entry ids to pull up (e.g. to follow a '
        '[[relation:id]] link). Provide query, a period, or ids.',
  },
  'from': {
    'type': 'string',
    'description':
        'Only entries on or after this local day (YYYY-MM-DD). With or '
        'without query.',
  },
  'to': {
    'type': 'string',
    'description':
        'Only entries on or before this local day (YYYY-MM-DD). With or '
        'without query.',
  },
  'limit': {
    'type': 'integer',
    'description': 'Max entries to return (1-20, default 8).',
    'minimum': 1,
    'maximum': 20,
  },
};

/// What the model answers when it asked for nothing.
const memorySearchMissingTermsError =
    'Error: provide "query" keywords, a "from"/"to" period (YYYY-MM-DD), or '
    '"ids" to recall.';

/// What the model answers when the search itself failed.
const memorySearchFailedError = 'Error: memory search failed.';

/// One parsed memory search: ids to pull up, or a keyword `query` and/or a
/// period — `from` and `to` are local days, both inclusive.
typedef MemorySearchRequest = ({
  String query,
  Set<String> ids,
  int limit,
  DateTime? from,
  DateTime? to,
});

/// Parses a memory-search tool call, or null when it names neither keywords,
/// a period, nor ids. A `from`/`to` that is not a `YYYY-MM-DD` calendar day
/// is dropped — the result names the period actually searched. A `limit` outside 1–20 is clamped. A missing or non-integer one
/// defaults to 8 for keywords, and to every id asked for (at most 20) for
/// ids — pulling up three named entries returns all three. Tolerant of blank
/// and non-string ids.
MemorySearchRequest? parseMemorySearchRequest(Map<String, dynamic> args) {
  final rawIds = args['ids'];
  final ids = rawIds is List
      ? <String>{
          for (final e in rawIds)
            if (e is String && e.trim().isNotEmpty) e.trim(),
        }
      : const <String>{};
  final rawQuery = args['query'];
  final query = rawQuery is String ? rawQuery.trim() : '';
  final from = _localDay(args['from']);
  final to = _localDay(args['to']);
  if (ids.isEmpty && query.isEmpty && from == null && to == null) return null;
  final rawLimit = args['limit'];
  final limit = rawLimit is int
      ? rawLimit.clamp(1, 20)
      : ids.isNotEmpty
      ? ids.length.clamp(1, 20)
      : 8;
  return (query: query, ids: ids, limit: limit, from: from, to: to);
}

DateTime? _localDay(Object? raw) {
  if (raw is! String) return null;
  final parsed = DateTime.tryParse(raw.trim());
  if (parsed == null) return null;
  final day = DateTime(parsed.year, parsed.month, parsed.day);
  // `tryParse` rolls 2026-02-30 over into March; a day that does not read
  // back as written was never on the calendar.
  return raw.trim().startsWith(_day(day)) ? day : null;
}

String _day(DateTime day) => day.toIso8601String().substring(0, 10);

/// Runs [request] over [compactor]'s view of [agentId]'s log: ids are pulled
/// up directly, otherwise every keyword must appear, within the period when
/// one is given. Newest first.
Future<List<MemoryLogHit>> runMemorySearch(
  AgentLogCompactor compactor,
  String agentId,
  MemorySearchRequest request, {
  Set<String> extraKnownIds = const {},
}) => request.ids.isNotEmpty
    ? compactor.resolveByIds(
        agentId,
        ids: request.ids,
        limit: request.limit,
        extraKnownIds: extraKnownIds,
      )
    : compactor.searchLog(
        agentId,
        query: request.query,
        limit: request.limit,
        from: request.from,
        // Inclusive day → exclusive instant. Calendar arithmetic, so a DST
        // day is still one day.
        before: switch (request.to) {
          final to? => DateTime(to.year, to.month, to.day + 1),
          null => null,
        },
        extraKnownIds: extraKnownIds,
      );

/// How many of a hit's links are listed when a hit budget is in force — the
/// rest are counted. Links are parsed from the hit's FULL text, so without a
/// cap one note full of `[[relation:id]]` tokens would outgrow any budget its
/// cut text keeps to.
const int memorySearchBudgetedLinksPerHit = 8;

/// The text the model reads back for [hits] of [request].
///
/// Unbounded by default — the day agent's form. A caller with a wake budget
/// passes [hitTokenBudget], which cuts each hit's text to fit, and
/// [totalTokenBudget], which stops listing hits once the next would exceed it
/// and says how many were left out, so the model can narrow its query
/// rather than read a wall of history.
String formatMemorySearchResult(
  MemorySearchRequest request,
  List<MemoryLogHit> hits, {
  int? hitTokenBudget,
  int? totalTokenBudget,
}) {
  final ids = request.ids;
  final period = [
    if (request.from case final from?) 'from ${_day(from)}',
    if (request.to case final to?) 'to ${_day(to)}',
  ].join(' ');
  final subject = ids.isNotEmpty
      ? 'ids ${ids.join(', ')}'
      : [
          if (request.query.isNotEmpty) '"${request.query}"',
          if (period.isNotEmpty) period,
        ].join(' ');
  if (hits.isEmpty) return 'No memory entries match $subject.';

  final lines = <String>[];
  var spent = 0;
  for (final hit in hits) {
    final text = hitTokenBudget == null
        ? hit.text
        : TextChunker.truncateToTokens(hit.text, hitTokenBudget);
    final line = StringBuffer(
      '- [${hit.at.toIso8601String()}] '
      '(${hit.type}${hit.edited ? ', edited' : ''}) '
      '(id: ${hit.contentEntryId}) $text',
    );
    if (hit.supersededByEntryId != null) {
      line.write(' [superseded by ${hit.supersededByEntryId}]');
    }
    if (hit.links.isNotEmpty) {
      final shown = hitTokenBudget == null
          ? hit.links
          : hit.links.take(memorySearchBudgetedLinksPerHit).toList();
      final unlisted = hit.links.length - shown.length;
      line
        ..writeln()
        ..write('  links: ${shown.map(formatLink).join(', ')}');
      if (unlisted > 0) line.write(' (+$unlisted more)');
    }
    final rendered = line.toString();
    final cost = TextChunker.estimateTokens(rendered);
    if (totalTokenBudget != null &&
        lines.isNotEmpty &&
        spent + cost > totalTokenBudget) {
      break;
    }
    lines.add(rendered);
    spent += cost;
  }

  final buf = StringBuffer(
    'Found ${hits.length} memory match(es) for $subject (most recent first):',
  );
  for (final line in lines) {
    buf
      ..writeln()
      ..write(line);
  }
  final omitted = hits.length - lines.length;
  if (omitted > 0) {
    buf
      ..writeln()
      ..write(
        '($omitted more not shown — narrow the query or pull them up by id.)',
      );
  }
  return buf.toString();
}
