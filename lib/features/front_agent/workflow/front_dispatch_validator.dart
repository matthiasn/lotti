import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:lotti/features/front_agent/model/front_dispatch.dart';
import 'package:lotti/features/front_agent/model/front_inbox_way.dart';
import 'package:lotti/features/front_agent/model/front_task_draft.dart';

/// Whether a destination the model named exists in the index or in a
/// lookup result this turn.
typedef FrontDestinationCheck = bool Function(
  FrontDestinationKind kind,
  String id,
);

/// What validating a `dispatch` call yields: the normalised dispatch with
/// `say`, her line about it when the call carried one, or the one error
/// string the model reads back.
typedef FrontDispatchValidation = ({
  FrontDispatch? dispatch,
  String? say,
  String? error,
});

/// Validates a `dispatch` tool call's arguments against the input it claims
/// to cover.
///
/// The rules the plan states in code, not prompt: at most
/// [frontMaxSegments] segments; each one's `text` the user's words verbatim,
/// placed where it stands after the previous segment — the tool asks for no
/// offsets, since a model copies text far better than it counts characters —
/// so spans are ordered and never overlap, and a repeated or overlapping
/// phrase can never stand in for words the model skipped; offsets a model
/// sends anyway are taken when they agree with the words, so a phrase said
/// twice is the occurrence it meant; a destination id only where
/// [destinationExists] says so; a `new` segment names what it would become;
/// a routed destination at or above [frontLowConfidence] — a segment sent
/// without a `confidence` counts as a strong match
/// ([frontStrongConfidence]): the model chose to route it, and a missing
/// self-estimate is no reason to lose a routing that is right; a `new` task
/// carries a `task` object with a title — one the user asked for — else it is
/// sent back. That object is read leniently ([FrontTaskDraft.fromModel]): a field the
/// model got wrong, or a category [categoryExists] does not know, is left
/// out, never fatal, and so is a `followsUpTaskId` [followUpExists] does not
/// know; its start counts back from [now], the routing turn's
/// clock the model saw. The spans and the gaps between them partition the
/// input, and any gap holding at least
/// [frontUnroutedGapShare] of its non-whitespace characters becomes an
/// `unrouted` segment of its own, so the words the model left out are kept
/// and shown, never dropped.
FrontDispatchValidation validateFrontDispatch({
  required Map<String, dynamic> args,
  required String input,
  required FrontDestinationCheck destinationExists,
  bool Function(String categoryId)? categoryExists,
  bool Function(String taskId)? followUpExists,
  DateTime? now,
}) {
  FrontDispatchValidation refused(String error) =>
      (dispatch: null, say: null, error: error);
  final whole = _whole(args);
  final raw = _segments(whole);
  if (raw == null || raw.isEmpty) {
    return refused('Error: dispatch needs a non-empty segments array.');
  }
  if (raw.length > frontMaxSegments) {
    return refused(
      'Error: at most $frontMaxSegments segments; merge parts that '
      'go to the same destination.',
    );
  }

  final segments = <FrontDispatchSegment>[];
  var cursor = 0;
  for (var i = 0; i < raw.length; i++) {
    final item = raw[i];
    if (item is! Map) {
      return refused('Error: segment $i is not an object.');
    }
    final segment = Map<String, dynamic>.from(item);
    final text = segment['text'];
    final anchored = _anchored(input, cursor, text);
    var start = segment['start'];
    var end = segment['end'];
    if (start is int &&
        end is int &&
        start >= cursor &&
        end > start &&
        end <= input.length &&
        input.substring(start, end) == text) {
      // The offsets and the words agree: taken as given, so a phrase said
      // twice is the occurrence the model meant.
    } else if (anchored != null) {
      // The words are the user's, verbatim, where the count is not: a model
      // copies text far better than it counts characters (Mistral Large 4
      // put a 63-character message at [0, 54), then at [0, 64)). The words
      // are placed where they stand after the previous segment.
      (start, end) = anchored;
    } else if (start is! int || end is! int) {
      return refused(
        'Error: segment $i text must be a part of the pending message, '
        'word for word as the user said it, after the previous '
        'segment.',
      );
    } else if (start < cursor || end <= start || end > input.length) {
      return refused(
        'Error: segment $i span [$start, $end) must lie inside the '
        'pending message (length ${input.length}), after the previous '
        'segment, and must not overlap it.',
      );
    } else {
      return refused(
        'Error: segment $i text must equal the pending message '
        'between $start and $end verbatim: '
        '"${input.substring(start, end)}".',
      );
    }
    final expected = input.substring(start, end);
    final intent = FrontSegmentIntent.fromName(segment['intent']);
    if (intent == null) {
      return refused(
        'Error: segment $i intent must be one of '
        '${FrontSegmentIntent.values.map((FrontSegmentIntent v) => v.name).join('|')}.',
      );
    }
    final destinationMap = _object(segment['destination']);
    final kind = FrontDestinationKind.fromWireName(
      // GLM 5.3 Flash now and then names the kind `type`.
      destinationMap['kind'] ?? destinationMap['type'],
    );
    if (kind == null) {
      return refused(
        'Error: segment $i destination.kind must be one of '
        '${FrontDestinationKind.values.map((FrontDestinationKind v) => v.wireName).join('|')}.',
      );
    }
    final confidence = switch (segment['confidence']) {
      null => frontStrongConfidence,
      final String sent => num.tryParse(sent),
      final sent => sent,
    };
    if (confidence is! num || !(confidence >= 0 && confidence <= 1)) {
      return refused(
        'Error: segment $i confidence must be a number from 0 to 1.',
      );
    }
    String? id;
    FrontNewKind? newKind;
    if (kind.needsId) {
      final rawId = destinationMap['id'];
      // An id copied with its `kind:` as the index lists it is that id.
      id = rawId is String
          ? rawId.trim().replaceFirst(RegExp('^${kind.wireName}:'), '')
          : '';
      if (id.isEmpty) {
        return refused(
          'Error: segment $i destination ${kind.wireName} needs an id.',
        );
      }
      if (!destinationExists(kind, id)) {
        return refused(
          'Error: segment $i names ${kind.wireName}:$id, which is not '
          'in <routing_index> or a lookup result this turn. Use only '
          'listed ids, look the name up, or ask the user.',
        );
      }
      if (confidence < frontLowConfidence) {
        return refused(
          'Error: segment $i routes to ${kind.wireName}:$id at '
          'confidence $confidence, below $frontLowConfidence. Below that '
          'a destination is not a match: ask the user, or mark the '
          'segment new, journal or unrouted.',
        );
      }
    } else if (kind == FrontDestinationKind.newThing) {
      newKind = FrontNewKind.fromName(destinationMap['newKind']);
      if (newKind == null) {
        return refused(
          'Error: segment $i destination "new" needs newKind, one of '
          '${FrontNewKind.values.map((FrontNewKind v) => v.name).join('|')}.',
        );
      }
    }
    final note = segment['note'];
    // Mistral Large 4 now and then puts the task inside the destination.
    final task = _object(segment['task'] ?? destinationMap['task']);
    final draft = newKind == FrontNewKind.task && task.isNotEmpty
        ? FrontTaskDraft.fromModel(
            task,
            categoryExists: categoryExists ?? (_) => false,
            followUpExists: followUpExists,
            now: now ?? clock.now(),
          )
        : null;
    // A task nobody asked for is a guess, not a draft: only a task the user
    // asked for carries one, so a draftless one is sent back to be asked.
    if (newKind == FrontNewKind.task && draft == null) {
      return refused(
        'Error: segment $i is a new task without a `task` and its '
        'title. Dispatch a new task only when the user asked for one, '
        'with the task read from their words; otherwise end the turn '
        'with your answer alone, asking whether they want it as a task.',
      );
    }
    segments.add(
      FrontDispatchSegment(
        start: start,
        end: end,
        text: expected,
        intent: intent,
        kind: kind,
        confidence: confidence.toDouble(),
        destinationId: id,
        newKind: newKind,
        note: note is String && note.trim().isNotEmpty ? note.trim() : null,
        task: draft,
        // Ways are for a part that waits for the tap; a routed one has
        // none, whatever the schema's required field was filled with.
        ways: kind.needsId
            ? null
            : FrontInboxWay.listFromJson(_list(segment['ways'])),
      ),
    );
    cursor = end;
  }

  final say = whole['say'];
  return (
    dispatch: FrontDispatch(segments: _withUnroutedGaps(segments, input)),
    say: say is String && say.trim().isNotEmpty ? say.trim() : null,
    error: null,
  );
}

/// The segments with every large gap between them made an `unrouted`
/// segment, so the result partitions the input and the user sees what
/// the model skipped.
List<FrontDispatchSegment> _withUnroutedGaps(
  List<FrontDispatchSegment> segments,
  String input,
) {
  final totalNonWhitespace = _nonWhitespace(input);
  if (totalNonWhitespace == 0) return segments;
  final threshold = frontUnroutedGapShare * totalNonWhitespace;

  // Several small omissions must not add up to uncovered text: when the
  // gaps together reach the share, every gap that holds a word is kept,
  // not only the ones that reach it alone.
  var gapsTogether = 0;
  var previousEnd = 0;
  for (final segment in segments) {
    gapsTogether += _nonWhitespace(input.substring(previousEnd, segment.start));
    previousEnd = segment.end;
  }
  gapsTogether += _nonWhitespace(input.substring(previousEnd));
  final keepEveryWordedGap = gapsTogether >= threshold;

  final result = <FrontDispatchSegment>[];
  var cursor = 0;
  void gap(int from, int to) {
    if (to <= from) return;
    final slice = input.substring(from, to);
    final keep =
        _nonWhitespace(slice) >= threshold ||
        (keepEveryWordedGap && _hasWord(slice));
    if (!keep) return;
    result.add(
      FrontDispatchSegment(
        start: from,
        end: to,
        text: slice,
        intent: FrontSegmentIntent.statement,
        kind: FrontDestinationKind.unrouted,
        confidence: 0,
      ),
    );
  }

  for (final segment in segments) {
    gap(cursor, segment.start);
    result.add(segment);
    cursor = segment.end;
  }
  gap(cursor, input.length);
  return result;
}

/// Several `dispatch` calls of one round as the one dispatch they are: a
/// call per part, which is how GLM 5.3 Flash sends a message with two
/// owners now and then. Their segments in call order, their lines joined.
/// Taken one by one, the second is a second dispatch and refused, and its
/// part an unrouted gap of the first.
///
/// Empty — no dispatch at all — when a call's segments cannot be read: its
/// line would otherwise speak of a part the dispatch does not hold.
Map<String, dynamic> mergeFrontDispatchArgs(List<Map<String, dynamic>> calls) {
  final wholes = calls.map(_whole).toList();
  final parts = wholes.map(_segments).toList();
  if (parts.any((part) => part == null || part.isEmpty)) return {};
  return {
    'segments': [for (final part in parts) ...part!],
    'say': wholes.map((whole) => whole['say']).whereType<String>().join(' '),
  };
}

/// [args] as sent, or whole again when their tail arrived inside
/// `segments` as a string — `"[…], \"say\": \"…\"}"`, the array and every
/// argument after it — as DeepSeek V4.1 Flash sends them on Mistral's API
/// about one call in forty (live runs, 2026-12-04), and again when told so.
Map<String, dynamic> _whole(Map<String, dynamic> args) {
  final sent = args['segments'];
  if (sent is! String) return args;
  try {
    final tail = jsonDecode('{"segments":$sent');
    if (tail is Map) return {...args, ...Map<String, dynamic>.from(tail)};
  } on FormatException {
    // Not a tail: a list sent as a string is read by [_list].
  }
  return args;
}

/// What a segment is made of, in the `dispatch` tool's arguments.
const _segmentFields = [
  'text',
  'intent',
  'destination',
  'confidence',
  'note',
  'task',
  'ways',
  'start',
  'end',
];

/// The segments [args] name, as sent or as evidently meant.
///
/// GLM 5.3 Flash flattens the nesting about one call in eight (live runs,
/// 2026-12-04): a single segment's fields sent as the arguments themselves,
/// or `segments` holding the one segment's words and the rest beside it.
/// Both say one thing unmistakably, so they are read as that one segment
/// rather than sent back — the repair call repeated the shape more often
/// than it fixed it. Fields beside two or more segments belong to none of
/// them and are left alone.
List<Object?>? _segments(Map<String, dynamic> args) {
  final beside = {
    for (final field in _segmentFields)
      if (args[field] != null) field: args[field],
  };
  final sent = _list(args['segments']);
  if (sent == null || sent.isEmpty) {
    return beside.containsKey('text') ? [beside] : null;
  }
  final only = sent.length == 1 ? sent.single : null;
  return only is Map && beside.isNotEmpty
      ? [
          {...beside, ...only},
        ]
      : sent;
}

/// [value] as a JSON object: itself, or decoded when a model sent the
/// object as a string (GLM 5.3 Flash does, now and then); empty otherwise.
Map<String, dynamic> _object(Object? value) => switch (_decoded(value)) {
  final Map<Object?, Object?> object => Map<String, dynamic>.from(object),
  _ => const {},
};

/// [value] as a JSON list, likewise; null otherwise.
List<Object?>? _list(Object? value) => switch (_decoded(value)) {
  final List<Object?> list => list,
  _ => null,
};

/// [value], or what it holds when it is JSON sent as a string.
Object? _decoded(Object? value) {
  if (value is! String) return value;
  try {
    return jsonDecode(value);
  } on FormatException {
    return null;
  }
}

/// Where [text] stands in [input] at or after [cursor], its first
/// occurrence there; null when it is not a non-empty string found there.
(int, int)? _anchored(String input, int cursor, Object? text) {
  if (text is! String || text.isEmpty) return null;
  final at = input.indexOf(text, cursor);
  return at < 0 ? null : (at, at + text.length);
}

int _nonWhitespace(String text) =>
    text.runes.where((rune) => !_isWhitespace(rune)).length;

/// Whether [text] holds a letter or a digit — punctuation alone is not a
/// word the user said and is absorbed.
bool _hasWord(String text) => _word.hasMatch(text);

final RegExp _word = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool _isWhitespace(int rune) =>
    rune == 0x20 || rune == 0x09 || rune == 0x0A || rune == 0x0D;
