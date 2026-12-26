import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:meta/meta.dart';

/// What the two versions of a conflict ask the user.
enum ConflictQuestion {
  /// Both are live and differ: which value of every part that differs.
  parts,

  /// One device deleted the entry, the other edited it: keep it or not.
  deletion,

  /// They are entries of different types: which of the two.
  type,

  /// Nothing: both say the same, or both are deleted.
  none,
}

/// A conflict as the user is deciding it: the version they start from, the
/// side picked for each part that differs, and which differences have been on
/// screen.
///
/// [merged] is the one entity the page draws and a save writes, so what the
/// user sees is what is written (ADR 0224).
@immutable
class ConflictDecision {
  new _({
    required this.pair,
    required this.diff,
    required this.start,
    required this.picks,
    this.seen = const {},
    this.usesBothTexts = false,
    this.editedText,
    this.moved,
  });

  /// [pair] undecided: every part from the newest version, or the live one of
  /// a deletion, nothing seen.
  factory of(ConflictPair pair) {
    final diff = pair.diff;
    final start = _startOf(pair, _questionOf(pair, diff));
    return ConflictDecision._(
      pair: pair,
      diff: diff,
      start: start,
      picks: _allFrom(start, diff),
    );
  }

  final ConflictPair pair;
  final EntryDiff diff;

  /// The version the other details follow.
  final ConflictSide start;

  /// The side of every part that differs and can be taken from either.
  final Map<EntryField, ConflictSide> picks;

  /// The differences that have been on screen in full.
  final Set<EntryField> seen;

  /// Whether both texts are kept, the one picked first.
  final bool usesBothTexts;

  /// The text as the user wrote it; `null` while it is that of a version.
  final EntryText? editedText;

  /// What moved in the stored row while the user was deciding, once a save
  /// was refused for it; `null` before.
  final List<FieldDiff>? moved;

  late final JournalEntity merged = buildMergedEntity(
    local: pair.local,
    remote: pair.remote,
    baseSide: start,
    choices: picks,
    text: ownText,
  );

  /// The text of [merged] where it is that of neither version.
  late final EntryText? ownText =
      editedText ??
      (usesBothTexts
          ? joinEntryTexts(
              _textOf(sideOf(EntryField.body)),
              _textOf(_otherOf(sideOf(EntryField.body))),
            )
          : null);

  /// Whether there are two texts to keep: the same words formatted
  /// differently are one.
  bool get canUseBothTexts =>
      picks.containsKey(EntryField.body) &&
      !diff.fields.any(
        (d) => d.field == EntryField.body && d.isFormattingOnly,
      ) &&
      ConflictSide.values.every(
        (side) => _textOf(side).plainText.trim().isNotEmpty,
      );

  EntryText _textOf(ConflictSide side) =>
      pair.sideOf(side).entryText ?? const EntryText(plainText: '');

  late final ConflictQuestion question = _questionOf(pair, diff);

  /// Every difference the user has to have seen before saving. A deletion is
  /// one the page's first line states.
  late final List<EntryField> differences = switch (question) {
    ConflictQuestion.parts => [for (final field in diff.fields) field.field],
    ConflictQuestion.type => const [EntryField.other],
    ConflictQuestion.deletion || ConflictQuestion.none => const [],
  };

  late final List<EntryField> unseen = [
    for (final field in differences)
      if (!seen.contains(field)) field,
  ];

  /// The side [field] comes from in [merged].
  ConflictSide sideOf(EntryField field) => picks[field] ?? start;

  /// How many differences [merged] takes from [side].
  int countFrom(ConflictSide side) => differences
      .where((field) => field != EntryField.body || ownText == null)
      .where((field) => sideOf(field) == side)
      .length;

  /// The live version of a [ConflictQuestion.deletion].
  ConflictSide get liveSide => _liveSideOf(pair);

  /// Puts every part on [side].
  ConflictDecision startFrom(ConflictSide side) =>
      _copy(start: side, picks: _allFrom(side, diff), text: _versionText);

  /// Takes [field] from [side].
  ConflictDecision pick(EntryField field, ConflictSide side) => _copy(
    picks: {...picks, field: side},
    text: field == EntryField.body ? _versionText : null,
  );

  /// Keeps both texts, or only the one picked.
  ConflictDecision useBothTexts({required bool useBoth}) =>
      _copy(text: (both: useBoth, edited: null));

  /// Takes [text] as the user wrote it. One that equals a version is that
  /// version.
  ConflictDecision edit(EntryText text) {
    final from = sideOf(EntryField.body);
    for (final side in [from, _otherOf(from)]) {
      if (sameEntryText(text, _textOf(side))) {
        return pick(EntryField.body, side);
      }
    }
    return _copy(
      text: (
        both: false,
        edited: text.copyWith(geolocation: _textOf(from).geolocation),
      ),
    );
  }

  /// Records that [fields] have been on screen in full.
  ConflictDecision see(Iterable<EntryField> fields) =>
      _copy(seen: {...seen, ...fields});

  /// The same decision against [stored], the row a refused save found in
  /// place of the one shown. Choices that still apply stay; a difference that
  /// is new, or whose value moved, has to be seen again.
  ConflictDecision rebasedOn(JournalEntity stored) {
    final next = ConflictPair(local: stored, remote: pair.remote);
    final nextDiff = next.diff;
    final moved = computeEntryDiff(pair.local, stored, wordDiffs: false).fields;
    final settled = {
      for (final field in differences)
        if (seen.contains(field) && moved.every((m) => m.field != field)) field,
    };
    final nextQuestion = _questionOf(next, nextDiff);
    // Keeping an entry or its deletion is no choice between parts.
    final startsOver =
        question == ConflictQuestion.deletion ||
        nextQuestion == ConflictQuestion.deletion;
    final nextStart = startsOver ? _startOf(next, nextQuestion) : start;
    final all = _allFrom(nextStart, nextDiff);
    final rebased = ConflictDecision._(
      pair: next,
      diff: nextDiff,
      start: nextStart,
      picks: startsOver
          ? all
          : {for (final field in all.keys) field: sideOf(field)},
      seen: nextQuestion == question ? settled : const {},
      usesBothTexts: usesBothTexts,
      // What the user wrote is nowhere else.
      editedText: editedText,
      moved: moved,
    );
    return usesBothTexts && (startsOver || !rebased.canUseBothTexts)
        ? rebased.useBothTexts(useBoth: false)
        : rebased;
  }

  ConflictDecision _copy({
    ConflictSide? start,
    Map<EntryField, ConflictSide>? picks,
    Set<EntryField>? seen,
    ({bool both, EntryText? edited})? text,
  }) => ConflictDecision._(
    pair: pair,
    diff: diff,
    start: start ?? this.start,
    picks: picks ?? this.picks,
    seen: seen ?? this.seen,
    usesBothTexts: text == null ? usesBothTexts : text.both,
    editedText: text == null ? editedText : text.edited,
    moved: moved,
  );

  static const ({bool both, EntryText? edited}) _versionText = (
    both: false,
    edited: null,
  );
}

ConflictSide _otherOf(ConflictSide side) =>
    side == ConflictSide.local ? ConflictSide.remote : ConflictSide.local;

Map<EntryField, ConflictSide> _allFrom(ConflictSide side, EntryDiff diff) => {
  for (final field in diff.fields)
    if (mergeableFields.contains(field.field)) field.field: side,
};

ConflictSide _liveSideOf(ConflictPair pair) =>
    pair.local.isDeleted ? ConflictSide.remote : ConflictSide.local;

ConflictSide _startOf(ConflictPair pair, ConflictQuestion question) =>
    question == ConflictQuestion.deletion
    ? _liveSideOf(pair)
    : newestSide(pair);

ConflictQuestion _questionOf(ConflictPair pair, EntryDiff diff) {
  // Two deletions leave nothing to choose between, whatever the rows still
  // hold or a purge has left of them (ADR 0095).
  if (pair.local.isDeleted && pair.remote.isDeleted) {
    return ConflictQuestion.none;
  }
  return switch (diff.shape) {
    ConflictShape.deletedOnLocal ||
    ConflictShape.deletedOnRemote => ConflictQuestion.deletion,
    ConflictShape.typeChanged => ConflictQuestion.type,
    ConflictShape.identical => ConflictQuestion.none,
    ConflictShape.edited => ConflictQuestion.parts,
  };
}

/// The side edited last. Edits of the same moment are ordered by their clocks,
/// so that every device starts from the same version.
@visibleForTesting
ConflictSide newestSide(ConflictPair pair) {
  final local = pair.local.meta;
  final remote = pair.remote.meta;
  final byTime = local.updatedAt.compareTo(remote.updatedAt);
  final order = byTime != 0
      ? byTime
      : VectorClock.compareCanonically(
          local.vectorClock ?? const VectorClock({}),
          remote.vectorClock ?? const VectorClock({}),
        );
  return order < 0 ? ConflictSide.remote : ConflictSide.local;
}
