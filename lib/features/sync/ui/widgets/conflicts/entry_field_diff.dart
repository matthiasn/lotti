import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:delta_markdown/delta_markdown.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:meta/meta.dart';

/// Stable identity of a comparable field on a [JournalEntity]. The widget
/// layer maps each value to a localized label; this file stays free of
/// l10n so the diff can be unit-tested as pure logic.
///
/// [EntryField.other] is a catch-all: it is emitted when the entities differ
/// in a field that is not individually modelled here (e.g. the file of a
/// photo). It guarantees the diff never silently hides a change — the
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
  labels,
  audioDuration,

  // What single types of entry hold (`entry_details.dart`, ADR 0227).
  checked,
  archived,
  measurement,
  health,
  workout,
  surveyScores,
  habitOutcome,
  eventStatus,
  stars,
  novelty,
  intensity,
  projectStatus,
  targetDate,
  personStatus,
  nickname,
  knownTerms,
  important,
  cadence,
  birthday,
  contactChannels,
  avatar,
  banner,
  interaction,
  sentiment,
  topics,
  payAttentionTo,
  avoid,
  goal,
  dayPlan,
  transcripts,
  ratingAnswers,
  ratingNote,
  coverImage,
  language,
  aiProfile,
  memoryMark,
  place,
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
    this.formattingDiffers = false,
  });

  final EntryField field;
  final FieldDiffKind kind;

  /// Canonical/display string for the local side (`null` when absent). For
  /// free-text fields this is the raw text; enum/scalar fields the UI may
  /// localize.
  final String? localValue;
  final String? remoteValue;

  /// Whether the two texts of [EntryField.body] are also formatted
  /// differently: one bold, or a list, where the other is not.
  final bool formattingDiffers;

  /// Whether both sides hold the same words, so that only the formatting, or
  /// the white space, tells them apart.
  bool get isFormattingOnly =>
      field == EntryField.body &&
      kind == FieldDiffKind.changed &&
      _words(localValue!) == _words(remoteValue!);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldDiff &&
          other.field == field &&
          other.kind == kind &&
          other.localValue == localValue &&
          other.remoteValue == remoteValue &&
          other.formattingDiffers == formattingDiffers;

  @override
  int get hashCode =>
      Object.hash(field, kind, localValue, remoteValue, formattingDiffers);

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
EntryDiff computeEntryDiff(JournalEntity local, JournalEntity remote) {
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
    final formattingDiffers =
        spec.field == EntryField.body &&
        _present(l) &&
        _present(r) &&
        textFormattingDiffers(local.entryText!, remote.entryText!);
    if (!formattingDiffers && (l == r || (!_present(l) && !_present(r)))) {
      if (_present(l) || _present(r)) identical++;
      continue;
    }
    fields.add(
      FieldDiff(
        field: spec.field,
        kind: !_present(l)
            ? FieldDiffKind.onlyRemote
            : !_present(r)
            ? FieldDiffKind.onlyLocal
            : FieldDiffKind.changed,
        localValue: l,
        remoteValue: r,
        formattingDiffers: formattingDiffers,
      ),
    );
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

bool _present(String? value) => value != null && value.isNotEmpty;

String _words(String text) => text.trim().split(RegExp(r'\s+')).join(' ');

// --- Field registry --------------------------------------------------------

class _FieldSpec {
  const new(this.field, this.extract);

  final EntryField field;
  final String? Function(JournalEntity) extract;
}

final List<_FieldSpec> _specs = <_FieldSpec>[
  const _FieldSpec(EntryField.title, _titleOf),
  const _FieldSpec(EntryField.body, _bodyOf),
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
  const _FieldSpec(EntryField.labels, _labelsOf),
  _FieldSpec(EntryField.audioDuration, (e) {
    final d = audioDuration(e);
    return d == null ? null : formatDuration(d);
  }),
  for (final field in EntryField.values)
    if (entryDetailFields.contains(field))
      _FieldSpec(field, (e) => entryDetailValue(field, e)),
];

/// What [entity] holds in [field], in the form [FieldDiff] carries it; `null`
/// when it has nothing there, and for [EntryField.other].
String? entryFieldValue(EntryField field, JournalEntity entity) =>
    _specs.firstWhereOrNull((spec) => spec.field == field)?.extract(entity);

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

/// The ids of the labels, sorted: the order they were assigned in is not a
/// difference to show.
String? _labelsOf(JournalEntity e) {
  final ids = e.meta.labelIds;
  if (ids == null || ids.isEmpty) return null;
  return (ids.toSet().toList()..sort()).join(labelIdSeparator);
}

/// Separates the ids in [EntryField.labels] values.
const labelIdSeparator = ',';

/// Separates a status from its reason in [EntryField.status] values.
const statusReasonSeparator = ': ';

String? _bodyOf(JournalEntity e) {
  final text = e.entryText?.plainText;
  if (text == null || text.trim().isEmpty) return null;
  return text;
}

// --- Formatting ------------------------------------------------------------

/// Whether [a] and [b] are formatted differently. Where their words differ,
/// only what is formatted is compared: a word more or less of plain text does
/// not move a bold one.
bool textFormattingDiffers(EntryText a, EntryText b) {
  if (a.quill == b.quill && a.markdown == b.markdown) return false;
  final sameText = a.plainText.trimRight() == b.plainText.trimRight();
  List<_FormattedRun> runsOf(EntryText text) => sameText
      ? _formattedRuns(text)
      : [
          for (final run in _formattedRuns(text))
            if (run.$2 != null) run,
        ];
  return !const DeepCollectionEquality().equals(runsOf(a), runsOf(b));
}

/// Whether [a] and [b] read and look the same, however they are stored.
bool sameEntryText(EntryText? a, EntryText? b) {
  const none = EntryText(plainText: '');
  return const DeepCollectionEquality().equals(
    _formattedRuns(a ?? none),
    _formattedRuns(b ?? none),
  );
}

/// The same for two texts that read and look the same, however they are stored.
String entryTextKey(EntryText text) => jsonEncode([
  for (final run in _formattedRuns(text)) [run.$1, run.$2, run.isEmbed],
]);

/// What a run inserts — text, or the JSON of an embed, which is a run of its
/// own — with the JSON of its attributes; `null` when it has none.
typedef _FormattedRun = (String insert, String? attributes, {bool isEmbed});

/// [text] as the page draws it — its Quill document, or else its Markdown —
/// in runs of one formatting, so that two documents which look the same are
/// the same however their editors cut them up.
///
/// Read once for each text: while the user writes, every key compares theirs
/// with the versions, and a long Markdown text takes a while to read.
List<_FormattedRun> _formattedRuns(EntryText text) =>
    _runsOf[text] ??= _readRuns(text);

final _runsOf = Expando<List<_FormattedRun>>();

List<_FormattedRun> _readRuns(EntryText text) {
  final List<dynamic> ops;
  try {
    ops = jsonDecode(
      text.quill ?? markdownToDelta(text.markdown ?? text.plainText),
    ) as List<dynamic>;
  } on FormatException {
    return [(text.plainText.trimRight(), null, isEmbed: false)];
  }
  final runs = <_FormattedRun>[];
  for (final op in ops.cast<Map<String, dynamic>>()) {
    final insert = op['insert'];
    final attributes = switch (op['attributes']) {
      final Map<String, dynamic> map when map.isNotEmpty => jsonEncode({
        for (final key in map.keys.toList()..sort()) key: map[key],
      }),
      _ => null,
    };
    final isEmbed = insert is! String;
    final value = isEmbed ? jsonEncode(insert) : insert;
    final last = runs.lastOrNull;
    if (!isEmbed && last != null && !last.isEmbed && last.$2 == attributes) {
      runs.last = (last.$1 + value, attributes, isEmbed: false);
    } else {
      runs.add((value, attributes, isEmbed: isEmbed));
    }
  }
  // Quill closes every document with a line break, Markdown does not.
  final last = runs.lastOrNull;
  if (last != null && !last.isEmbed && last.$2 == null) {
    runs.removeLast();
    final end = last.$1.trimRight();
    if (end.isNotEmpty) runs.add((end, null, isEmbed: false));
  }
  return runs;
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
  'meta.labelIds',
  // Body (and the text entities' title) live in entryText.
  'entryText',
  // Structured-title bearers + audio duration are modelled.
  'data.title',
  // When a checklist item got its title; it comes with it.
  'data.titleSetAt',
  'data.duration',
};

/// A task's paths the registry reports individually, or the resolution
/// joins from both sides whatever the user picks (the status history, the
/// applied agent changes, pull request tracking and the checklist list,
/// `conflict_merge.dart`). Stripped only when both sides are tasks: other
/// types have their own `data.status` (`entry_details.dart`).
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
/// change (the file of a photo, …) is surfaced rather than lost.
bool _hasOtherDifferences(JournalEntity local, JournalEntity remote) {
  final covered = {
    ..._coveredPaths,
    ...entryDetailPaths(local),
    if (local is Task) ..._taskCoveredPaths,
    // Joined like a task's checklists (ADR 0105).
    if (local is Checklist) 'data.linkedChecklistItems',
  };
  // What a resolution joins is a difference only where the join depends on
  // the version kept: one entry of a list that says two things.
  final l = _strip(withGrownListsOf(local, remote), covered);
  final r = _strip(withGrownListsOf(remote, local), covered);
  return !const DeepCollectionEquality().equals(l, r);
}

Map<String, dynamic> _strip(JournalEntity entity, Set<String> paths) {
  final copy = jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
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
