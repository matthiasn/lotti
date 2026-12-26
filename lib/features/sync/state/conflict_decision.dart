import 'package:collection/collection.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/sync/state/conflict_passages.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:meta/meta.dart';

/// What the versions of a conflict ask the user.
enum ConflictQuestion {
  /// Live versions differ: which value of every part that differs.
  parts,

  /// Some devices deleted the entry, others edited it: keep it or not.
  deletion,

  /// They are entries of different types: which of them.
  type,

  /// Nothing: all say the same, or all are deleted.
  none,
}

/// A conflict as the user is deciding it: the version they start from, the
/// version picked for each part that differs, and which differences have been
/// on screen. A version is named by its position in [versions].
///
/// [merged] is the one entity the page draws and a save writes, so what the
/// user sees is what is written (ADR 0224).
@immutable
class ConflictDecision {
  new _({
    required this.versions,
    required this.keepsEntry,
    required this.start,
    required this._picks,
    this._passagePicks = const {},
    this.seen = const {},
    this._seenPassages = const {},
    this.usesAllTexts = false,
    this.editedText,
    this.moved,
    this.arrived = const [],
  });

  /// [versions] undecided: every part from the newest live one, nothing seen.
  factory of(ConflictVersions versions) => ConflictDecision._(
    versions: versions,
    keepsEntry: false,
    start: newestVersion(versions, _candidatesOf(versions)),
    picks: const {},
  );

  final ConflictVersions versions;

  /// Whether the user has decided to keep an entry some devices deleted, and
  /// goes on to the parts of the versions that remain.
  final bool keepsEntry;

  /// The version the other details follow.
  final int start;

  /// The versions picked for parts that do not follow [start].
  final Map<EntryField, int> _picks;

  /// The versions picked for passages that do not follow the text's version,
  /// by slot of [passages].
  final Map<int, int> _passagePicks;

  /// The differences that have been on screen in full. The text is one once
  /// every passage that differs has been.
  final Set<EntryField> seen;

  /// The slots of [passages] that have been on screen, while some have not.
  final Set<int> _seenPassages;

  /// Whether every text is kept, the one picked first.
  final bool usesAllTexts;

  /// The text as the user wrote it; `null` while it is that of a version.
  final EntryText? editedText;

  /// What moved in the stored row while the user was deciding, once a save
  /// was refused for it; `null` before.
  final List<FieldDiff>? moved;

  /// The versions that came in while the user was deciding.
  final List<int> arrived;

  /// The versions whose parts can be taken: the live ones, unless every
  /// device deleted the entry.
  late final List<int> candidates = _candidatesOf(versions);

  /// The versions that delete an entry another one keeps.
  late final List<int> deletions = [
    for (final (i, _) in versions.all.indexed)
      if (!candidates.contains(i)) i,
  ];

  /// Every part that differs, with the versions that say the same in it
  /// together, so that each value is offered once. In the order of the
  /// fields.
  late final Map<EntryField, List<List<int>>> values = _valuesOf();

  Map<EntryField, List<List<int>>> _valuesOf() {
    if (versions[start].isDeleted) return const {};
    // Any two versions that differ in a field also differ from a third in it,
    // one of them at least, so one is all the others are compared with.
    final fields = {
      for (final i in candidates)
        for (final field in versions.diffOf(i, start).fields) field.field,
    };
    return {
      for (final field in EntryField.values)
        if (fields.contains(field)) field: _groupsOf(field),
    };
  }

  List<List<int>> _groupsOf(EntryField field) {
    final groups = <List<int>>[];
    for (final i in candidates) {
      final group = groups.firstWhereOrNull(
        (group) => differenceBetween(field, i, group.first) == null,
      );
      group == null ? groups.add([i]) : group.add(i);
    }
    return groups;
  }

  /// The version of every part that differs and can be taken from any.
  late final Map<EntryField, int> picks = {
    for (final field in values.keys)
      if (canPick(field, versions[start])) field: _picks[field] ?? start,
  };

  late final JournalEntity merged = buildMergedEntity(
    versions: versions.all,
    base: start,
    choices: picks,
    text: ownText,
  );

  /// The text of [merged] where it is that of no version.
  late final EntryText? ownText =
      editedText ??
      (usesAllTexts
          ? _texts.map(_textOf).reduce(joinEntryTexts)
          : _passagePicks.isEmpty
          ? null
          : passages
                ?.textOf(passageSideOf)
                .copyWith(
                  geolocation: _textOf(sideOf(EntryField.body)).geolocation,
                ));

  /// The text passage by passage, each version compared with [start]; `null`
  /// where the choice is between whole texts.
  late final TextPassages? passages =
      usesAllTexts || editedText != null || !picks.containsKey(EntryField.body)
      ? null
      : versions.passagesFrom(start, positions: candidates);

  /// The version the passage in [slot] comes from.
  int passageSideOf(int slot) => _passagePicks[slot] ?? sideOf(EntryField.body);

  /// How many texts there are to keep: the same words formatted differently
  /// are one, and an empty text is none.
  int get textCount => _texts.length;

  /// The versions of those texts, the one picked first.
  late final List<int> _texts = () {
    const field = EntryField.body;
    final texts = <int>[];
    if (!picks.containsKey(field)) return texts;
    for (final i in [
      sideOf(field),
      for (final group in otherValuesOf(field)) group.first,
    ]) {
      if (_textOf(i).plainText.trim().isEmpty) continue;
      final isKnown = texts.any(
        (known) => differenceBetween(field, i, known)?.isFormattingOnly ?? true,
      );
      if (!isKnown) texts.add(i);
    }
    return texts;
  }();

  EntryText _textOf(int version) =>
      versions[version].entryText ?? const EntryText(plainText: '');

  late final ConflictQuestion question = switch (null) {
    // Deletions alone leave nothing to choose between, whatever the rows
    // still hold or a purge has left of them (ADR 0095).
    _ when versions[start].isDeleted => ConflictQuestion.none,
    _ when deletions.isNotEmpty && !keepsEntry => ConflictQuestion.deletion,
    _ => _liveQuestion,
  };

  /// What the live versions ask once the entry is kept.
  late final ConflictQuestion _liveQuestion =
      candidates.any(
        (i) => versions.diffOf(i, start).shape == ConflictShape.typeChanged,
      )
      ? ConflictQuestion.type
      : values.isEmpty
      ? ConflictQuestion.none
      : ConflictQuestion.parts;

  /// Whether keeping an entry of a [ConflictQuestion.deletion] leaves
  /// something to decide.
  bool get keepingAsks =>
      question == ConflictQuestion.deletion &&
      _liveQuestion != ConflictQuestion.none;

  /// Whether the versions list different members, all of which are kept.
  /// Also those of a deleted one.
  late final bool joinsLists = versions.all.any(
    (version) => listDifferentMembers(version, versions[start]),
  );

  /// Whether they differ in what the coach of a goal decides.
  late final bool leavesPartsToCoach = values.keys.any(
    (field) => isKeptByCoach(field, versions[start]),
  );

  /// Every difference the user has to have seen before saving. A deletion is
  /// one the page's first line states.
  late final List<EntryField> differences = switch (question) {
    ConflictQuestion.parts => values.keys.toList(),
    ConflictQuestion.type => const [EntryField.other],
    ConflictQuestion.deletion || ConflictQuestion.none => const [],
  };

  late final List<EntryField> unseen = [
    for (final field in differences)
      if (!seen.contains(field)) field,
  ];

  /// The slots of [passages] that differ and have not been on screen.
  late final List<int> unseenPassages = [
    for (final slot in passages?.differing ?? const <int>[])
      if (!isPassageSeen(slot)) slot,
  ];

  bool isPassageSeen(int slot) =>
      seen.contains(EntryField.body) || _seenPassages.contains(slot);

  /// How many differences are [unseen], every passage one of them.
  int get unseenCount =>
      unseen.length +
      (passages != null && unseen.contains(EntryField.body)
          ? unseenPassages.length - 1
          : 0);

  /// How many modelled details all candidates have and agree on.
  late final int sameCount = EntryField.values
      .where((field) => !values.containsKey(field))
      .where(
        (field) => entryFieldValue(field, versions[start])?.isNotEmpty ?? false,
      )
      .length;

  /// The version [field] comes from in [merged].
  int sideOf(EntryField field) => picks[field] ?? start;

  /// What the versions say in [field] that [merged] does not take: the
  /// versions of each value.
  List<List<int>> otherValuesOf(EntryField field) => [
    for (final group in values[field] ?? const <List<int>>[])
      if (!group.contains(sideOf(field))) group,
  ];

  /// How the version at [version] differs in [field] from the one at
  /// [against].
  FieldDiff? differenceBetween(EntryField field, int version, int against) =>
      versions
          .diffOf(version, against)
          .fields
          .firstWhereOrNull((diff) => diff.field == field);

  /// How many differences [merged] takes from [version].
  int countFrom(int version) =>
      differences
          .where(
            (field) =>
                field != EntryField.body || ownText == null && passages == null,
          )
          .where((field) => sideOf(field) == version)
          .length +
      (passages?.differing ?? const <int>[])
          .where((slot) => _sourceOf(slot) == version)
          .length;

  /// The version named for the passage in [slot] among those that say the
  /// same.
  int _sourceOf(int slot) => _nameOf(
    passages!.slots[slot].valueOf(passageSideOf(slot)).versions,
  );

  /// The one of [group], which say the same, that stands for it: the one
  /// started from, else the newest.
  int _nameOf(List<int> group) =>
      group.contains(start) ? start : newestVersion(versions, group);

  /// Puts every part on [version].
  ConflictDecision startFrom(int version) =>
      _copy(start: version, picks: const {}, text: _versionText);

  /// Takes [field] from [version], or from another one that says the same.
  ConflictDecision pick(EntryField field, int version) {
    final group =
        values[field]?.firstWhereOrNull((g) => g.contains(version)) ??
        [version];
    return _copy(
      picks: {
        ..._picks,
        field: _nameOf(group),
      },
      text: field == EntryField.body ? _versionText : null,
    );
  }

  /// Takes what [version] has at [slot] of [passages], or leaves out what it
  /// has not. Like [pick] from the one that stands for all that say the same.
  ConflictDecision pickPassage(int slot, int version) => _copy(
    passagePicks: {
      ..._passagePicks,
      slot: _nameOf(passages!.slots[slot].valueOf(version).versions),
    },
  );

  /// Keeps every text, or only the one picked.
  ConflictDecision useAllTexts({required bool useAll}) =>
      _copy(text: (all: useAll, edited: null));

  /// Takes [text] as the user wrote it. One that equals a version is that
  /// version.
  ConflictDecision edit(EntryText text) {
    final from = sideOf(EntryField.body);
    for (final version in [from, ...candidates]) {
      if (sameEntryText(text, _textOf(version))) {
        return pick(EntryField.body, version);
      }
    }
    return _copy(
      text: (
        all: false,
        edited: text.copyWith(geolocation: _textOf(from).geolocation),
      ),
    );
  }

  /// Records that [fields] have been on screen in full.
  ConflictDecision see(Iterable<EntryField> fields) =>
      _copy(seen: {...seen, ...fields});

  /// Records that the passage in [slot] has been on screen in full.
  ConflictDecision seePassage(int slot) {
    final next = _copy(seenPassages: {..._seenPassages, slot});
    return next.unseenPassages.isEmpty ? next.see([EntryField.body]) : next;
  }

  /// Keeps the entry of a [ConflictQuestion.deletion], and goes on to its
  /// parts.
  ConflictDecision keepEntry() => _copy(keepsEntry: true);

  /// The same decision about [next], what a refused save found in place of
  /// the versions shown. Choices that still apply stay; a difference with a
  /// value that was not there before has to be seen.
  ConflictDecision rebasedOn(ConflictVersions next) {
    final live = _candidatesOf(next);
    int? moved(int version) {
      final clock = versions[version].meta.vectorClock;
      // One that is gone was replaced by a later one of its device, or else is
      // included in the row stored now.
      final position = version == 0
          ? 0
          : next.positionOfOpen(clock) ?? next.positionOfSuccessor(clock) ?? 0;
      return live.contains(position) ? position : null;
    }

    bool isDeletionKnown(JournalEntity version) => deletions.any(
      (i) => versions[i].meta.vectorClock == version.meta.vectorClock,
    );
    // Nothing was picked while the question was whether to keep the entry,
    // unless the deletion came in after the picks and left a choice.
    final startsOver =
        question == ConflictQuestion.deletion &&
        (this.moved == null || candidates.length < 2);
    final newest = newestVersion(next, live);
    bool says(EntryField field, int position, int version) => computeEntryDiff(
      next[position],
      versions[version],
    ).fields.every((d) => d.field != field);
    // A pick is one of a value: it stays with a version that still says it,
    // should the one it was taken from say something else now.
    int? pickOf(EntryField field, int version) {
      final position = moved(version);
      if (position != null && says(field, position, version)) return position;
      return live.firstWhereOrNull((i) => says(field, i, version)) ?? position;
    }

    final newStart = startsOver ? newest : moved(start) ?? newest;
    final newPicks = {
      if (!startsOver)
        for (final MapEntry(key: field, value: version) in _picks.entries)
          field: ?pickOf(field, version),
    };
    final rebased = ConflictDecision._(
      versions: next,
      keepsEntry:
          keepsEntry &&
          next.all.where((v) => v.isDeleted).every(isDeletionKnown),
      start: newStart,
      picks: newPicks,
      seen: {
        for (final field in seen)
          if (live.every((i) => _offered(field, next[i])) &&
              // Another value than the one picked has to be looked at.
              (!_picks.containsKey(field) ||
                  says(field, newPicks[field] ?? newStart, _picks[field]!)))
            field,
      },
      usesAllTexts: usesAllTexts,
      // What the user wrote is nowhere else.
      editedText: editedText,
      moved: computeEntryDiff(versions.stored, next.stored).fields,
      arrived: [
        for (var i = 1; i < next.all.length; i++)
          if (versions.positionOfOpen(next[i].meta.vectorClock) == null) i,
      ],
    );
    if (usesAllTexts && rebased.textCount < 2) {
      return rebased.useAllTexts(useAll: false);
    }
    final (was, now) = (passages, rebased.passages);
    if (startsOver || _passagePicks.isEmpty || was == null || now == null) {
      return rebased;
    }
    final places = was.slotsIn(now);
    return rebased._copy(
      passagePicks: {
        for (final MapEntry(key: slot, value: version) in _passagePicks.entries)
          if ((places[slot], moved(version)) case (final slot?, final version?))
            slot: version,
      },
    );
  }

  /// Whether what [version] says in [field] was among what could be taken.
  bool _offered(EntryField field, JournalEntity version) => candidates.any((i) {
    final diff = computeEntryDiff(version, versions[i]);
    return diff.shape != ConflictShape.typeChanged &&
        diff.fields.every((d) => d.field != field);
  });

  ConflictDecision _copy({
    bool? keepsEntry,
    int? start,
    Map<EntryField, int>? picks,
    Map<int, int>? passagePicks,
    Set<EntryField>? seen,
    Set<int>? seenPassages,
    ({bool all, EntryText? edited})? text,
  }) => ConflictDecision._(
    versions: versions,
    keepsEntry: keepsEntry ?? this.keepsEntry,
    start: start ?? this.start,
    picks: picks ?? _picks,
    // Another text, or another one to compare with, is cut anew.
    passagePicks: text == null ? passagePicks ?? _passagePicks : const {},
    seen: seen ?? this.seen,
    seenPassages: start == null ? seenPassages ?? _seenPassages : const {},
    usesAllTexts: text == null ? usesAllTexts : text.all,
    editedText: text == null ? editedText : text.edited,
    moved: moved,
    arrived: arrived,
  );

  static const ({bool all, EntryText? edited}) _versionText = (
    all: false,
    edited: null,
  );
}

List<int> _candidatesOf(ConflictVersions versions) {
  final live = [
    for (final (i, version) in versions.all.indexed)
      if (!version.isDeleted) i,
  ];
  return live.isEmpty ? [for (final (i, _) in versions.all.indexed) i] : live;
}

/// The one of [positions] edited last. Edits of the same moment are ordered by
/// their clocks, so that every device starts from the same version.
int newestVersion(ConflictVersions versions, List<int> positions) =>
    positions.reduce((a, b) {
      final (first, second) = (versions[a].meta, versions[b].meta);
      final byTime = first.updatedAt.compareTo(second.updatedAt);
      final order = byTime != 0
          ? byTime
          : VectorClock.compareCanonically(
              first.vectorClock ?? const VectorClock({}),
              second.vectorClock ?? const VectorClock({}),
            );
      return order < 0 ? b : a;
    });
