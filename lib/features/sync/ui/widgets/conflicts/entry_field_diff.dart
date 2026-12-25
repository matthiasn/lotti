import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/title_diff.dart';
import 'package:meta/meta.dart';

/// Stable identity of a comparable field on a [JournalEntity]. The widget
/// layer maps each value to a localized label; this file stays free of
/// l10n so the diff can be unit-tested as pure logic.
///
/// [EntryField.other] is a catch-all: it is emitted when the entities differ
/// in a field that is not individually modelled here (e.g. a measurement's
/// value). It guarantees the diff never silently hides a change — the
/// resolution UI can always tell the user "there is more here".
///
/// A task's [status], [priority], [estimate] and [dueDate] are modelled, so a
/// conflict shows them and "Combine" can take each from either side
/// (`specs/tla/TaskFieldWrites.tla`, NoSilentFieldLoss; ADR 0107).
enum EntryField {
  title,
  body,
  category,
  dateFrom,
  dateTo,
  starred,
  private,
  flag,
  status,
  priority,
  estimate,
  dueDate,
  audioDuration,
  other,
}

/// Whether a differing field is present on both sides (and changed), or
/// only on one side (added on one, absent on the other).
enum FieldDiffKind {
  /// Present on both sides with different values.
  changed,

  /// Present on the local side only (remote is null/empty).
  onlyLocal,

  /// Present on the remote side only (local is null/empty).
  onlyRemote,
}

/// The overall relationship between the two conflicting versions. Drives
/// which resolution affordance the UI shows: a normal field picker for
/// [edited], a safe binary for the delete-vs-edit cases, etc.
enum ConflictShape {
  /// No user-meaningful field differs. The picker can auto-resolve.
  identical,

  /// Both sides are live and at least one field differs.
  edited,

  /// The local side was soft-deleted while the remote side was edited.
  deletedOnLocal,

  /// The remote side was soft-deleted while the local side was edited.
  deletedOnRemote,

  /// The two versions are different entity types (should be rare; same id
  /// reused for a different kind). Surfaced as a binary choice.
  typeChanged,
}

/// A single field that differs between the two versions.
@immutable
class FieldDiff {
  const new({
    required this.field,
    required this.kind,
    this.localValue,
    this.remoteValue,
    this.wordDiff,
  });

  final EntryField field;
  final FieldDiffKind kind;

  /// Canonical/display string for the local side (`null` when absent). For
  /// free-text fields this is the raw text and [wordDiff] carries the
  /// token-level highlighting; for enum/scalar fields the UI may localize it.
  final String? localValue;
  final String? remoteValue;

  /// Word-level diff, present only for text fields ([EntryField.title],
  /// [EntryField.body]) when both sides are present and differ.
  final TitleDiff? wordDiff;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldDiff &&
          other.field == field &&
          other.kind == kind &&
          other.localValue == localValue &&
          other.remoteValue == remoteValue &&
          _wordDiffEquals(other.wordDiff, wordDiff);

  @override
  int get hashCode => Object.hash(field, kind, localValue, remoteValue);

  @override
  String toString() =>
      'FieldDiff(${field.name}, ${kind.name}, local: $localValue, '
      'remote: $remoteValue)';
}

/// The full result of comparing two conflicting versions of an entry.
@immutable
class EntryDiff {
  const new({
    required this.shape,
    required this.fields,
    required this.identicalFieldCount,
  });

  final ConflictShape shape;

  /// Differing fields in stable display order ([EntryField.other] last).
  final List<FieldDiff> fields;

  /// How many modelled fields are present and equal on both sides. Powers
  /// the "N fields identical" affordance that lets the user collapse the
  /// noise and focus on what actually diverged.
  final int identicalFieldCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EntryDiff &&
          other.shape == shape &&
          other.identicalFieldCount == identicalFieldCount &&
          const ListEquality<FieldDiff>().equals(other.fields, fields);

  @override
  int get hashCode =>
      Object.hash(shape, identicalFieldCount, Object.hashAll(fields));
}

/// Computes a field-by-field diff between two conflicting versions of the
/// same entry. The result is pure data; the resolution UI renders it.
///
/// Guarantees:
/// * Every modelled field that differs becomes a [FieldDiff].
/// * Any *unmodelled* difference (after stripping sync noise) surfaces as a
///   single [EntryField.other] entry, so a change can never be hidden.
/// * Soft-delete-vs-edit collisions are classified via [ConflictShape]
///   rather than as a confusing diff against a tombstone.
///
/// The word diff costs the product of both texts' lengths; the conflicts list,
/// which only needs to know *that* a text differs, turns [wordDiffs] off.
EntryDiff computeEntryDiff(
  JournalEntity local,
  JournalEntity remote, {
  bool wordDiffs = true,
}) {
  // A purge's tombstone is a JournalEntry whatever the entry was (ADR 0095).
  // Against an edit it is still a deletion, and the user keeps the edit or
  // confirms the deletion; it has no fields to compare.
  if (local.isPurgedTombstone || remote.isPurgedTombstone) {
    final shape = _shapeOf(local, remote, const <FieldDiff>[]);
    if (shape == ConflictShape.deletedOnLocal ||
        shape == ConflictShape.deletedOnRemote) {
      return EntryDiff(
        shape: shape,
        fields: const <FieldDiff>[],
        identicalFieldCount: 0,
      );
    }
  }
  if (local.runtimeType != remote.runtimeType) {
    return const EntryDiff(
      shape: ConflictShape.typeChanged,
      fields: <FieldDiff>[],
      identicalFieldCount: 0,
    );
  }

  final fields = <FieldDiff>[];
  var identical = 0;
  for (final spec in _specs) {
    final l = spec.extract(local);
    final r = spec.extract(remote);
    // `null` and `''` are both "absent", so don't report a field as changed
    // when one side is null and the other is empty.
    if (l == r || (!_present(l) && !_present(r))) {
      if (_present(l) || _present(r)) identical++;
      continue;
    }
    fields.add(_buildFieldDiff(spec, l, r, wordDiffs: wordDiffs));
  }

  if (_hasOtherDifferences(local, remote)) {
    fields.add(
      const FieldDiff(field: EntryField.other, kind: FieldDiffKind.changed),
    );
  }

  return EntryDiff(
    shape: _shapeOf(local, remote, fields),
    fields: fields,
    identicalFieldCount: identical,
  );
}

ConflictShape _shapeOf(
  JournalEntity local,
  JournalEntity remote,
  List<FieldDiff> fields,
) {
  final localDeleted = local.meta.deletedAt != null;
  final remoteDeleted = remote.meta.deletedAt != null;
  if (localDeleted != remoteDeleted) {
    return localDeleted
        ? ConflictShape.deletedOnLocal
        : ConflictShape.deletedOnRemote;
  }
  return fields.isEmpty ? ConflictShape.identical : ConflictShape.edited;
}

FieldDiff _buildFieldDiff(
  _FieldSpec spec,
  String? l,
  String? r, {
  required bool wordDiffs,
}) {
  final kind = !_present(l)
      ? FieldDiffKind.onlyRemote
      : !_present(r)
      ? FieldDiffKind.onlyLocal
      : FieldDiffKind.changed;
  final wordDiff = wordDiffs && spec.isText && kind == FieldDiffKind.changed
      ? computeTitleDiff(l!, r!)
      : null;
  return FieldDiff(
    field: spec.field,
    kind: kind,
    localValue: l,
    remoteValue: r,
    wordDiff: wordDiff,
  );
}

bool _present(String? value) => value != null && value.isNotEmpty;

bool _wordDiffEquals(TitleDiff? a, TitleDiff? b) {
  if (a == null && b == null) return true;
  if (a == null || b == null) return false;
  const eq = ListEquality<TitleDiffSegment>();
  return eq.equals(a.local, b.local) && eq.equals(a.remote, b.remote);
}

// --- Field registry --------------------------------------------------------

class _FieldSpec {
  const new(this.field, this.extract, {this.isText = false});

  final EntryField field;
  final String? Function(JournalEntity) extract;
  final bool isText;
}

final List<_FieldSpec> _specs = <_FieldSpec>[
  const _FieldSpec(EntryField.title, _titleOf, isText: true),
  const _FieldSpec(EntryField.body, _bodyOf, isText: true),
  _FieldSpec(EntryField.category, (e) => e.meta.categoryId),
  _FieldSpec(EntryField.dateFrom, (e) => e.meta.dateFrom.toIso8601String()),
  _FieldSpec(EntryField.dateTo, (e) => e.meta.dateTo.toIso8601String()),
  _FieldSpec(EntryField.starred, (e) => e.meta.starred?.toString()),
  _FieldSpec(EntryField.private, (e) => e.meta.private?.toString()),
  _FieldSpec(EntryField.flag, (e) => e.meta.flag?.name),
  const _FieldSpec(EntryField.status, _statusOf),
  _FieldSpec(
    EntryField.priority,
    (e) => e is Task ? e.data.priority.short : null,
  ),
  // Exact, in microseconds as stored: an estimate that differs below the
  // minute is still a difference (the view shows it to the second).
  _FieldSpec(
    EntryField.estimate,
    (e) => e is Task ? e.data.estimate?.inMicroseconds.toString() : null,
  ),
  const _FieldSpec(EntryField.dueDate, _dueDayOf),
  _FieldSpec(EntryField.audioDuration, (e) {
    final d = audioDuration(e);
    return d == null ? null : formatDuration(d);
  }),
];

/// The headline title for entities that carry a structured title. Text
/// entities (journal entries, audio, images) have no separate title — their
/// first line lives in [EntryField.body], so this returns null for them and
/// the body diff carries the change. Every type with a `data.title` belongs
/// here: [_coveredPaths] keeps it out of the catch-all comparison.
String? _titleOf(JournalEntity e) => switch (e) {
  Task(:final data) => data.title,
  JournalEvent(:final data) => data.title,
  ProjectEntry(:final data) => data.title,
  Checklist(:final data) => data.title,
  ChecklistItem(:final data) => data.title,
  RelationshipEntry(:final data) => data.title,
  GoalEntry(:final data) => data.title,
  TaskDocumentEntry(:final data) => data.title,
  _ => null,
};

/// A task's status as its database string, with the reason a blocked or
/// on-hold status carries: two different reasons are a difference to show.
String? _statusOf(JournalEntity e) {
  if (e is! Task) return null;
  final status = e.data.status;
  final reason = switch (status) {
    TaskBlocked(:final reason) || TaskOnHold(:final reason) => reason,
    _ => null,
  };
  return reason == null || reason.isEmpty
      ? status.toDbString
      : '${status.toDbString}$statusReasonSeparator$reason';
}

/// A task's due date as its calendar day (`YYYY-MM-DD`): a due date is a day
/// — the date picker stores its midnight, the day agent's triage its end —
/// so two times on one day are not a difference to show.
String? _dueDayOf(JournalEntity e) {
  if (e is! Task) return null;
  final due = e.data.due;
  if (due == null) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${due.year.toString().padLeft(4, '0')}-${two(due.month)}-'
      '${two(due.day)}';
}

/// Separates a status from its reason in [EntryField.status] values.
const statusReasonSeparator = ': ';

String? _bodyOf(JournalEntity e) {
  final text = e.entryText?.plainText;
  if (text == null || text.trim().isEmpty) return null;
  return text;
}

// --- Completeness guard ----------------------------------------------------

/// Paths removed before the catch-all comparison. The first group is pure
/// sync noise that always differs in a conflict; the rest are the fields the
/// registry above already reports individually, so they must not also trip
/// the generic "other differences" signal.
const Set<String> _coveredPaths = <String>{
  // Sync noise — never user-meaningful for a diff.
  'meta.vectorClock',
  'meta.updatedAt',
  // Delete-vs-edit is classified via ConflictShape, not as a field.
  'meta.deletedAt',
  // Modelled meta fields.
  'meta.categoryId',
  'meta.starred',
  'meta.private',
  'meta.flag',
  'meta.dateFrom',
  'meta.dateTo',
  // Body (and the text entities' title) live in entryText.
  'entryText',
  // Structured-title bearers + audio duration are modelled.
  'data.title',
  'data.duration',
};

/// A task's paths the registry reports individually, or the resolution
/// joins from both sides whatever the user picks (the status history, the
/// applied agent changes, pull request tracking and the checklist list,
/// `conflict_merge.dart`). Stripped only when both sides are tasks: an
/// event's or a project's `data.status` stays unmodelled.
const Set<String> _taskCoveredPaths = <String>{
  'data.status',
  'data.statusHistory',
  'data.priority',
  'data.estimate',
  'data.due',
  'data.appliedChangeEffects',
  'data.tracksPullRequests',
  // Joined too (ADR 0105): the kept side's order, with every checklist the
  // other side lists appended.
  'data.checklistIds',
};

/// True when the two entities differ in a field the registry does not model,
/// once sync noise and already-covered fields are stripped. This is the
/// safety net behind "never a blind choice": even an unmodelled field
/// change (a measurement's value, …) is surfaced rather than lost.
bool _hasOtherDifferences(JournalEntity local, JournalEntity remote) {
  final covered = local is Task && remote is Task
      ? {..._coveredPaths, ..._taskCoveredPaths}
      : _coveredPaths;
  final l = _strip(local.toJson(), covered);
  final r = _strip(remote.toJson(), covered);
  return !const DeepCollectionEquality().equals(l, r);
}

Map<String, dynamic> _strip(Map<String, dynamic> json, Set<String> paths) {
  final copy = jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
  for (final path in paths) {
    final dot = path.indexOf('.');
    if (dot < 0) {
      copy.remove(path);
    } else {
      final parent = copy[path.substring(0, dot)];
      if (parent is Map) parent.remove(path.substring(dot + 1));
    }
  }
  return copy;
}
