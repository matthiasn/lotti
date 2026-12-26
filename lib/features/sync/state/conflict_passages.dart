import 'dart:convert';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/title_diff.dart';
import 'package:lotti/utils/text_diff.dart';

/// A paragraph or a list item of a text, with its formatting. Lines of code
/// that follow each other are one passage. Empty lines are none: they are
/// counted on the passages around them.
class TextPassage {
  new _(this._document, {required this.blankBefore});

  /// Whole lines, each with the line break that carries its block format.
  Delta _document;

  final int blankBefore;
  int _blankAfter = 0;

  /// The passage by itself, as a page draws it.
  late final EntryText entryText = EntryText(
    plainText: text,
    quill: jsonEncode(_document.toJson()),
  );

  late final String text = [
    for (final operation in _document.toList())
      if (operation.data case final String data) data,
  ].join().trimRight();

  /// The same for two passages that read and look the same.
  late final String _key = entryTextKey(entryText);

  late final List<String> _words = splitWords(text);

  late final Map<String, int> _wordCounts = _words.groupFoldBy(
    (word) => word,
    (count, _) => (count ?? 0) + 1,
  );

  Map<String, dynamic>? get _blockFormat => _document.last.attributes;

  bool get _isCode => _blockFormat?.containsKey('code-block') ?? false;

  /// How deep in a numbered list; `null` outside one.
  int? get _numberedLevel => _blockFormat?['list'] == 'ordered'
      ? (_blockFormat!['indent'] as int?) ?? 0
      : null;

  /// How much of both [other] has too, from 0 to 1.
  double _likeness(TextPassage other) {
    var shared = 0;
    for (final MapEntry(key: word, value: count) in _wordCounts.entries) {
      shared += math.min(count, other._wordCounts[word] ?? 0);
    }
    final words = _words.length + other._words.length;
    return words == 0 ? 0 : 2 * shared / words;
  }

  /// Whether [other] says the same and only looks different.
  bool hasWordsOf(TextPassage other) =>
      const ListEquality<String>().equals(_words, other._words);
}

/// The passages of [text], in reading order.
List<TextPassage> splitPassages(EntryText text) {
  final passages = <TextPassage>[];
  var line = Delta();
  var blank = 0;
  void close(Map<String, dynamic>? format) {
    final isBlank =
        format == null &&
        line.toList().every(
          (operation) => switch (operation.data) {
            final String data => data.trim().isEmpty,
            _ => false,
          },
        );
    if (isBlank) {
      blank++;
      passages.lastOrNull?._blankAfter = blank;
    } else {
      final passage = TextPassage._(
        line..insert('\n', format),
        blankBefore: blank,
      );
      final last = passages.lastOrNull;
      if (last != null && blank == 0 && last._isCode && passage._isCode) {
        last._document = last._document.concat(passage._document);
      } else {
        passages.add(passage);
      }
      blank = 0;
    }
    line = Delta();
  }

  for (final operation in textDocumentOf(text).toList()) {
    if (operation.data case final String data) {
      final parts = data.split('\n');
      for (final (i, part) in parts.indexed) {
        if (part.isNotEmpty) line.insert(part, operation.attributes);
        if (i < parts.length - 1) close(operation.attributes);
      }
    } else {
      line.push(operation);
    }
  }
  if (line.isNotEmpty) close(null);
  return passages;
}

/// What some of the versions have at one place of the text; no passage where
/// they have none there.
typedef PassageValue = ({TextPassage? passage, List<int> versions});

typedef _Values = Map<String?, PassageValue>;

/// Counts [version] among those that have [passage] in [values].
void _add(_Values values, TextPassage? passage, int version) => values
    .putIfAbsent(passage?._key, () => (passage: passage, versions: []))
    .versions
    .add(version);

/// One place of the text, with each value the versions have there.
class PassageSlot {
  const new(this.values);

  final List<PassageValue> values;

  bool get isShared => values.length == 1;

  PassageValue valueOf(int version) =>
      values.firstWhere((value) => value.versions.contains(version));
}

/// A piece of the text as the page draws it: what all versions share between
/// two differences, or one difference.
typedef PassageStretch = ({
  /// The difference; `null` for what is shared.
  int? slot,

  /// `null` where the text has no passage in a slot.
  EntryText? text,

  /// How far the numbered list has counted that the piece goes on with, by
  /// level.
  Map<int, int> numbers,
});

/// The texts of several versions cut into passages and laid next to each
/// other: every passage of every version is in exactly one slot.
class TextPassages {
  new _(this.slots, this._texts, this._passages);

  /// Compares each of [texts], by version, with the one at [start]. `null`
  /// where a choice by passage would not help: a text of one passage, texts
  /// that have less than a third of the shorter one in common, or that differ
  /// in empty lines alone, or that would take too long to compare.
  static TextPassages? of(Map<int, EntryText> texts, {required int start}) {
    final passages = texts.map(
      (version, text) => MapEntry(version, splitPassages(text)),
    );
    final own = passages[start]!;
    final atOwn = [
      for (final passage in own)
        <String?, PassageValue>{
          passage._key: (passage: passage, versions: [start]),
        },
    ];
    // What the others have before each of the start's passages, and at the end.
    final between = [
      for (var i = 0; i <= own.length; i++) <_Values>[],
    ];
    for (final MapEntry(key: version, value: others) in passages.entries) {
      if (version == start) continue;
      final pairs = _align(own, others);
      if (pairs == null) return null;
      final added = [for (var i = 0; i <= own.length; i++) <TextPassage>[]];
      var place = 0;
      for (final (mine, other) in pairs) {
        if (mine == null) {
          added[place].add(other!);
          continue;
        }
        _add(atOwn[place++], other, version);
      }
      // What two versions add is compared with each other, not with the start.
      if (!isDiffable(between.flattened.toList(), added.flattened.toList())) {
        return null;
      }
      for (final (i, passages) in added.indexed) {
        between[i] = _joinAdded(between[i], passages, version);
      }
    }
    final slots = [
      for (var i = 0; i <= own.length; i++) ...[
        for (final values in between[i])
          PassageSlot([
            (
              passage: null,
              versions: [
                for (final version in texts.keys)
                  if (!values.values.any((v) => v.versions.contains(version)))
                    version,
              ],
            ),
            ...values.values,
          ]),
        if (i < own.length) PassageSlot(atOwn[i].values.toList()),
      ],
    ];
    if (slots.every((slot) => slot.isShared)) return null;
    return TextPassages._(slots, texts, passages);
  }

  final List<PassageSlot> slots;
  final Map<int, EntryText> _texts;
  final Map<int, List<TextPassage>> _passages;

  late final Map<int, Set<String>> _keys = _passages.map(
    (version, list) => MapEntry(version, {for (final p in list) p._key}),
  );

  /// The places at which the versions differ.
  late final List<int> differing = [
    for (final (i, slot) in slots.indexed)
      if (!slot.isShared) i,
  ];

  /// Whether a version that does not have [value] at its place has it at
  /// another one.
  bool isElsewhere(PassageValue value) => _keys.entries.any(
    (entry) =>
        !value.versions.contains(entry.key) &&
        entry.value.contains(value.passage?._key),
  );

  final _marks = <(TextPassage, TextPassage), List<TitleDiffSegment>?>{};

  /// The words of [passage], told apart into those [against] shares and those
  /// it does not.
  List<TitleDiffSegment>? wordsOf(
    TextPassage passage, {
    required TextPassage against,
  }) => _marks.putIfAbsent(
    (passage, against),
    () => compareWords(passage.text, against.text),
  );

  /// The text with every slot from the version [versionAt] names: that of a
  /// version as it is, where all come from one.
  EntryText textOf(int Function(int slot) versionAt) {
    final values = _valuesOf(versionAt);
    // Texts with the same passages can differ in empty lines: one that was
    // named goes first.
    final whole =
        {
          for (var i = 0; i < slots.length; i++) versionAt(i),
          ..._texts.keys,
        }.firstWhereOrNull(
          (version) =>
              values.every((value) => value.versions.contains(version)),
        );
    if (whole != null) return _texts[whole]!;
    final passages = [for (final value in values) ?value.passage];
    final document = _join(passages);
    if (passages.isEmpty) return entryTextOf(document);
    // The empty lines a text starts and ends with. Those of a passage from
    // the middle of one were between two.
    final (first, last) = (passages.first, passages.last);
    final before = _passages.values.any((list) => list.firstOrNull == first)
        ? first.blankBefore
        : 0;
    final after = _passages.values.any((list) => list.lastOrNull == last)
        ? last._blankAfter
        : 0;
    if (after > 0) document.insert('\n' * after);
    return entryTextOf(
      before == 0
          ? document
          : (Delta()..insert('\n' * before)).concat(document),
    );
  }

  /// The same text in pieces, in reading order.
  List<PassageStretch> stretchesOf(int Function(int slot) versionAt) {
    final stretches = <PassageStretch>[];
    var shared = <TextPassage>[];
    var numbers = <int, int>{};
    var numbersBefore = <int, int>{};
    TextPassage? last;
    void flush() {
      if (shared.isEmpty) return;
      final document = _join(shared);
      stretches.add(
        (
          slot: null,
          text: EntryText(
            plainText: shared.map((passage) => passage.text).join('\n'),
            quill: jsonEncode(document.toJson()),
          ),
          numbers: numbersBefore,
        ),
      );
      shared = [];
    }

    for (final (i, value) in _valuesOf(versionAt).indexed) {
      final passage = value.passage;
      final isShared = slots[i].isShared;
      final before = passage == null
          ? const <int, int>{}
          : last == null || _blankBetween(last, passage) > 0
          ? <int, int>{}
          : numbers;
      if (passage != null) {
        numbers = _numbersAfter(passage, before);
        last = passage;
      }
      if (isShared) {
        if (shared.isEmpty) numbersBefore = before;
        shared.add(passage!);
      } else {
        flush();
        stretches.add((slot: i, text: passage?.entryText, numbers: before));
      }
    }
    flush();
    return stretches;
  }

  List<PassageValue> _valuesOf(int Function(int slot) versionAt) => [
    for (final (i, slot) in slots.indexed) slot.valueOf(versionAt(i)),
  ];

  /// Which slot of [other], the same texts read again, is at the place of
  /// each slot of this: the one with the same first wording, or else, between
  /// two of those, with any of the same.
  Map<int, int> slotsIn(TextPassages other) {
    List<Set<String>> wordings(TextPassages passages) => [
      for (final slot in passages.slots)
        {for (final value in slot.values) ?value.passage?._key},
    ];
    final (mine, theirs) = (wordings(this), wordings(other));
    if (!isDiffable(mine, theirs)) return const {};
    final same = <int, int>{};
    var gone = <int>[];
    var come = <int>[];
    void flush() {
      for (final i in gone) {
        final at = come.indexWhere(
          (j) => theirs[j].any(mine[i].contains),
        );
        if (at < 0) continue;
        same[i] = come[at];
        come = come.sublist(at + 1);
      }
      gone = [];
      come = [];
    }

    var (i, j) = (0, 0);
    for (final edit in diffTokens(
      [for (final keys in mine) keys.first],
      [for (final keys in theirs) keys.first],
    )) {
      switch (edit.op) {
        case TextDiffOp.deleted:
          gone.add(i++);
        case TextDiffOp.inserted:
          come.add(j++);
        case TextDiffOp.equal:
          flush();
          same[i++] = j++;
      }
    }
    flush();
    return same;
  }
}

/// How far a numbered list has counted after [passage], by level, as Quill
/// counts it.
Map<int, int> _numbersAfter(TextPassage passage, Map<int, int> before) {
  final level = passage._numberedLevel;
  if (level == null) return const {};
  return {...before, level: (before[level] ?? 0) + 1}..remove(level + 1);
}

int _blankBetween(TextPassage first, TextPassage second) =>
    math.max(first._blankAfter, second.blankBefore);

/// [passages] as one document, with the empty lines each had around it.
Delta _join(List<TextPassage> passages) {
  final document = Delta();
  for (final (i, passage) in passages.indexed) {
    final blank = i == 0 ? 0 : _blankBetween(passages[i - 1], passage);
    if (blank > 0) document.insert('\n' * blank);
    passage._document.toList().forEach(document.push);
  }
  return document;
}

/// [known] and what [version] has [added] at the same place. What is in both
/// is there once, and passages that are alike are one that was changed.
List<_Values> _joinAdded(
  List<_Values> known,
  List<TextPassage> added,
  int version,
) {
  if (added.isEmpty) return known;
  final first = [for (final values in known) values.values.first.passage!];
  final joined = <_Values>[];
  var i = 0;
  for (final (one, other) in _pair(first, added, _editsOf(first, added))) {
    final values = one == null ? _Values() : known[i++];
    if (other != null) _add(values, other, version);
    joined.add(values);
  }
  return joined;
}

/// How much of the shorter text two texts share at least to be compared by
/// passage. Unrelated texts stay below it, two versions of one text rarely do.
const double _sharedAtLeast = 1 / 3;

/// How alike two passages are at least to be one that was changed. Other
/// passages of a text stay below it.
const double _alikeAtLeast = 0.5;

/// [a] and [b] in one reading order: both sides where they say the same or one
/// changed the other, else one of them. `null` when they are too different.
List<(TextPassage?, TextPassage?)>? _align(
  List<TextPassage> a,
  List<TextPassage> b,
) {
  final shorter = math.min(a.length, b.length);
  if (shorter < 2) return null;
  var head = 0;
  while (head < shorter && a[head]._key == b[head]._key) {
    head++;
  }
  var tail = 0;
  while (tail < shorter - head &&
      a[a.length - 1 - tail]._key == b[b.length - 1 - tail]._key) {
    tail++;
  }
  final restA = a.sublist(head, a.length - tail);
  final restB = b.sublist(head, b.length - tail);
  if (!isDiffable(restA, restB)) return null;
  final edits = _editsOf(restA, restB);
  final shared =
      head + tail + edits.where((edit) => edit.op == TextDiffOp.equal).length;
  if (shared < shorter * _sharedAtLeast) return null;

  return [
    for (var i = 0; i < head; i++) (a[i], b[i]),
    ..._pair(restA, restB, edits),
    for (var i = tail; i > 0; i--) (a[a.length - i], b[b.length - i]),
  ];
}

List<TextDiffEdit> _editsOf(List<TextPassage> a, List<TextPassage> b) =>
    diffTokens(
      [for (final passage in a) passage._key],
      [for (final passage in b) passage._key],
    );

/// [a] and [b], which differ by [edits], in one reading order.
List<(TextPassage?, TextPassage?)> _pair(
  List<TextPassage> a,
  List<TextPassage> b,
  List<TextDiffEdit> edits,
) {
  final pairs = <(TextPassage?, TextPassage?)>[];
  var onlyA = <TextPassage>[];
  var onlyB = <TextPassage>[];
  void flush() {
    pairs.addAll(_pairAlike(onlyA, onlyB));
    onlyA = [];
    onlyB = [];
  }

  var (i, j) = (0, 0);
  for (final edit in edits) {
    switch (edit.op) {
      case TextDiffOp.deleted:
        onlyA.add(a[i++]);
      case TextDiffOp.inserted:
        onlyB.add(b[j++]);
      case TextDiffOp.equal:
        flush();
        pairs.add((a[i++], b[j++]));
    }
  }
  flush();
  return pairs;
}

/// Pairs the passages of [a] and [b] that are alike, in order, so that they
/// are as alike as possible in all.
List<(TextPassage?, TextPassage?)> _pairAlike(
  List<TextPassage> a,
  List<TextPassage> b,
) {
  double? likeness(int i, int j) {
    final value = a[i]._likeness(b[j]);
    return value < _alikeAtLeast ? null : value;
  }

  final best = [
    for (var i = 0; i <= a.length; i++) List<double>.filled(b.length + 1, 0),
  ];
  final isPair = [
    for (var i = 0; i < a.length; i++) List<bool>.filled(b.length, false),
  ];
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = b.length - 1; j >= 0; j--) {
      final apart = math.max(best[i + 1][j], best[i][j + 1]);
      final alike = likeness(i, j);
      final together = alike == null ? 0.0 : alike + best[i + 1][j + 1];
      isPair[i][j] = together > apart;
      best[i][j] = math.max(apart, together);
    }
  }
  final pairs = <(TextPassage?, TextPassage?)>[];
  var (i, j) = (0, 0);
  while (i < a.length || j < b.length) {
    if (i < a.length && j < b.length && isPair[i][j]) {
      pairs.add((a[i++], b[j++]));
    } else if (j == b.length ||
        i < a.length && best[i + 1][j] >= best[i][j + 1]) {
      pairs.add((a[i++], null));
    } else {
      pairs.add((null, b[j++]));
    }
  }
  return pairs;
}
