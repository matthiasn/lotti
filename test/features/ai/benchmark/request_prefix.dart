import 'dart:convert';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';

/// Byte overlap only. A provider may apply a different template and tokenizer.
int commonPrefixBytes(List<int> previous, List<int> current) {
  var offset = 0;
  while (offset < previous.length &&
      offset < current.length &&
      previous[offset] == current[offset]) {
    offset++;
  }
  return offset;
}

enum RequestRoute { mistral, gemini, openAI, logical }

enum RequestPhase { opening, continuation, retry, editor, repair, fold }

enum RequestSection {
  settings,
  system,
  messages,
  tools,
  choice,
  signatures,
  toolResults,
}

/// Only model-facing fields. Keep adapter order and conversation/tool IDs.
/// Never include request headers, endpoints, routing keys or transport IDs.
const _sections = <String, RequestSection>{
  'model': RequestSection.settings,
  'temperature': RequestSection.settings,
  'max_tokens': RequestSection.settings,
  'max_completion_tokens': RequestSection.settings,
  'reasoning_effort': RequestSection.settings,
  'generationConfig': RequestSection.settings,
  'messages': RequestSection.messages,
  'contents': RequestSection.messages,
  'systemInstruction': RequestSection.system,
  'tools': RequestSection.tools,
  'tool_choice': RequestSection.choice,
  'toolConfig': RequestSection.choice,
  'signatures': RequestSection.signatures,
};

Uint8List _encode(Object? value) => utf8.encode(jsonEncode(value));

/// An in-memory snapshot taken at send time, never serialized into results.
/// [RequestRoute.logical] is the pre-adapter conversation used in evals.
class RequestSnapshot {
  factory fromBody(RequestRoute route, Map<String, dynamic> body) {
    final ordered = Map.of(body)
      ..removeWhere((k, _) => !_sections.containsKey(k));
    final components = <RequestSection, Map<String, Object?>>{};
    void put(RequestSection section, String key, Object? value) {
      (components[section] ??= {})[key] = value;
    }

    for (final entry in ordered.entries) {
      final key = entry.key;
      if (key == 'messages') {
        final messages = (entry.value as List).cast<Map<String, dynamic>>();
        final system = messages
            .takeWhile((m) => m['role'] == 'system')
            .toList();
        if (system.isNotEmpty) put(RequestSection.system, key, system);
        final results = messages.where((m) => m['role'] == 'tool').toList();
        if (results.isNotEmpty) put(RequestSection.toolResults, key, results);
        put(
          RequestSection.messages,
          key,
          messages.skip(system.length).toList(),
        );
      } else {
        if (key == 'contents') {
          final parts = [
            for (final turn
                in (entry.value as List).cast<Map<String, dynamic>>())
              ...(turn['parts'] as List).cast<Map<String, dynamic>>(),
          ];
          final responses = parts
              .where((p) => p.containsKey('functionResponse'))
              .toList();
          final signatures = parts
              .where((p) => p.containsKey('thoughtSignature'))
              .map((p) => p['thoughtSignature'])
              .toList();
          if (responses.isNotEmpty) {
            put(RequestSection.toolResults, 'parts', responses);
          }
          if (signatures.isNotEmpty) {
            put(RequestSection.signatures, 'thoughtSignatures', signatures);
          }
        }
        put(_sections[key]!, key, entry.value);
      }
    }
    return RequestSnapshot._(
      route,
      _encode(ordered),
      {for (final e in components.entries) e.key: _encode(e.value)},
      {for (final e in ordered.entries) e.key: _encode(e.value)},
    );
  }

  new _(this.route, this._body, this._components, this._fields);

  final RequestRoute route;
  final Uint8List _body;
  final Map<RequestSection, Uint8List> _components;
  final Map<String, Uint8List> _fields;

  int get bytes => _body.length;

  RequestSection? _firstDifference(RequestSnapshot previous) {
    final old = previous._fields.entries.iterator;
    const eq = ListEquality<int>();
    for (final field in _fields.entries) {
      if (!old.moveNext()) return _sections[field.key];
      if (field.key != old.current.key) {
        return _sections[_fields.containsKey(old.current.key)
            ? field.key
            : old.current.key];
      }
      if (!eq.equals(old.current.value, field.value)) {
        if (field.key == 'messages' &&
            !eq.equals(
              previous._components[RequestSection.system],
              _components[RequestSection.system],
            )) {
          return RequestSection.system;
        }
        return _sections[field.key];
      }
    }
    return old.moveNext() ? _sections[old.current.key] : null;
  }

  /// Each section is measured independently as a compact JSON object.
  /// Its framing means section lengths are not additive.
  RequestComparison compare(RequestSnapshot? previous, RequestPhase phase) {
    if (previous != null && previous.route != route) {
      throw ArgumentError('Cannot compare different adapter routes');
    }
    return RequestComparison._(
      route,
      phase,
      bytes,
      estimateInputTokens(utf8.decode(_body)),
      previous?.bytes,
      previous == null ? null : commonPrefixBytes(previous._body, _body),
      previous == null ? null : _firstDifference(previous),
      {
        for (final key in RequestSection.values)
          if (_components.containsKey(key) ||
              (previous?._components.containsKey(key) ?? false))
            key: (
              bytes: _components[key]?.length ?? 0,
              estimatedTokens: _components[key] == null
                  ? 0
                  : estimateInputTokens(utf8.decode(_components[key]!)),
              previousBytes: previous == null
                  ? null
                  : previous._components[key]?.length ?? 0,
              sharedBytes: previous == null
                  ? null
                  : commonPrefixBytes(
                      previous._components[key] ?? const [],
                      _components[key] ?? const [],
                    ),
            ),
      },
    );
  }
}

typedef SectionComparison = ({
  int bytes,
  int estimatedTokens,
  int? previousBytes,
  int? sharedBytes,
});

/// Safe to report. A null overlap is an unmatched sample, not a miss.
class RequestComparison {
  const new _(
    this.route,
    this.phase,
    this.bytes,
    this.estimatedTokens,
    this.previousBytes,
    this.sharedBytes,
    this.firstChanged,
    this.sections,
  );
  final RequestRoute route;
  final RequestPhase phase;
  final int bytes;
  final int estimatedTokens;
  final int? previousBytes;
  final int? sharedBytes;
  final RequestSection? firstChanged;
  final Map<RequestSection, SectionComparison> sections;

  Map<String, Object?> toJson() => {
    'route': route.name,
    'phase': phase.name,
    'bytes': bytes,
    'estimatedTokens': estimatedTokens,
    'previousBytes': previousBytes,
    'sharedBytes': sharedBytes,
    'firstChanged': firstChanged?.name,
    'sections': {
      for (final e in sections.entries)
        e.key.name: {
          'bytes': e.value.bytes,
          'estimatedTokens': e.value.estimatedTokens,
          'previousBytes': e.value.previousBytes,
          'sharedBytes': e.value.sharedBytes,
        },
    },
  };
}

typedef _Scope = (RequestRoute, String, String, String);

/// One run. Compare openings across wakes, follow-ups within a conversation,
/// and editor/fold openings only against their own prior phase.
/// The grouping keys deliberately never appear in [RequestComparison].
class RequestSeries {
  final _openings = <(_Scope, RequestPhase), RequestSnapshot>{};
  final _turns = <(_Scope, String), RequestSnapshot>{};
  final _samples = <RequestComparison>[];
  int _skipped = 0;

  void skipWake() => _skipped++;

  RequestComparison record(
    RequestSnapshot request, {
    required String model,
    required String fixture,
    required String agent,
    required String conversation,
    required RequestPhase phase,
  }) {
    final scope = (request.route, model, fixture, agent);
    final opening = (scope, phase);
    final turn = (scope, conversation);
    final follows = switch (phase) {
      RequestPhase.continuation ||
      RequestPhase.retry ||
      RequestPhase.repair => true,
      _ => false,
    };
    final comparison = request.compare(
      follows ? _turns[turn] : _openings[opening],
      phase,
    );
    if (!follows) _openings[opening] = request;
    _turns[turn] = request;
    _samples.add(comparison);
    return comparison;
  }

  Map<String, Object?> toJson() => {
    'skippedWakes': _skipped,
    'requests': _samples.length,
    'matched': _samples.where((s) => s.sharedBytes != null).length,
    'samples': _samples.map((s) => s.toJson()).toList(),
  };
}
