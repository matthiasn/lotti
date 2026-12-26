import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/history/state/history_title_resolver.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:meta/meta.dart';

/// One row of the conflicts list: an entry with everything that is open about
/// it, or one conflict that was resolved.
class ConflictGroup {
  new({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.stored,
    required this._conflicts,
    this.ownHost,
  });

  /// The entry's id.
  final String id;
  final ConflictStatus status;

  /// When the newest conflict of the row was recorded.
  final DateTime createdAt;

  /// The entry as this device holds it, deleted or not.
  final JournalEntity? stored;

  /// This device's host in the vector clocks.
  final String? ownHost;

  final List<Conflict> _conflicts;

  /// The stored row and the version of every conflict of the row. Decoded on
  /// first use: a list row that never scrolls into view costs nothing.
  late final List<JournalEntity> versions = [
    ?stored,
    for (final conflict in _conflicts) fromSerialized(conflict.serialized),
  ];

  /// Whether any version is private, so that nothing of the entry may show
  /// while private entries are hidden.
  late final bool isPrivate = versions.any((v) => v.meta.private ?? false);

  /// What the versions say, compared.
  late final ConflictSummary summary = summarizeConflict(
    versions,
    ownHost: ownHost,
  );
}

/// The rows of the list for [conflicts], newest first: the open versions of
/// one entry are one row, however many devices edited it, and a resolved
/// conflict is a row of its own.
List<ConflictGroup> groupConflicts(
  List<Conflict> conflicts, {
  required Map<String, JournalEntity> stored,
  String? ownHost,
}) {
  ConflictGroup groupOf(List<Conflict> rows) => ConflictGroup(
    id: rows.first.id,
    status: ConflictStatus.values[rows.first.status],
    createdAt: rows
        .map((row) => row.createdAt)
        .reduce((a, b) => a.isAfter(b) ? a : b),
    stored: stored[rows.first.id],
    ownHost: ownHost,
    conflicts: rows,
  );

  final open = <String, List<Conflict>>{};
  final resolved = <Conflict>[];
  for (final conflict in conflicts) {
    if (conflict.status == ConflictStatus.unresolved.index) {
      open.putIfAbsent(conflict.id, () => []).add(conflict);
    } else {
      resolved.add(conflict);
    }
  }
  return [
    for (final rows in open.values) groupOf(rows),
    for (final conflict in resolved) groupOf([conflict]),
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

/// What one version of an entry in conflict says.
@immutable
class ConflictVersion {
  const new({
    required this.entity,
    required this.host,
    this.values = const [],
    this.passage,
  });

  final JournalEntity entity;

  /// The host of the device this version comes from; `null` when the clocks
  /// do not single one out.
  final String? host;

  /// Up to two short fields that differ, with this version's raw value.
  final List<(EntryField, String?)> values;

  /// Where only text differs, the first passage that does — empty when this
  /// version has nothing in that place.
  final String? passage;

  bool get isDeleted => entity.meta.deletedAt != null;
}

/// The versions of an entry in conflict, reduced to what a list row shows.
@immutable
class ConflictSummary {
  const new({
    required this.versions,
    required this.name,
    required this.rest,
    required this.isIdentical,
    required this.joinsLists,
    required this.typesDiffer,
  });

  /// This device's version first, then the newest.
  final List<ConflictVersion> versions;

  /// The entry's title, or the first line of its text; empty for an entry
  /// with neither.
  final String name;

  /// The fields that differ beyond the ones [ConflictVersion] shows.
  final List<EntryField> rest;

  /// Whether every version says the same, as when two devices resolved one
  /// conflict alike.
  final bool isIdentical;

  /// Whether they list different members, all of which a resolution keeps.
  final bool joinsLists;

  /// Whether the versions are entries of different types.
  final bool typesDiffer;

  /// The version the row's name comes from: the first that is not deleted.
  JournalEntity get named => _namedOf([for (final v in versions) v.entity]);
}

/// The fields a row can show the values of, in the order it prefers them.
const List<EntryField> _shortFields = [
  EntryField.status,
  EntryField.eventStatus,
  EntryField.projectStatus,
  EntryField.personStatus,
  EntryField.checked,
  EntryField.archived,
  EntryField.measurement,
  EntryField.health,
  EntryField.habitOutcome,
  EntryField.interaction,
  EntryField.sentiment,
  EntryField.stars,
  EntryField.targetDate,
  EntryField.important,
  EntryField.cadence,
  EntryField.priority,
  EntryField.dueDate,
  EntryField.estimate,
  EntryField.category,
  EntryField.starred,
  EntryField.private,
  EntryField.flag,
  EntryField.dateFrom,
  EntryField.dateTo,
  EntryField.audioDuration,
];

/// Compares [versions] — the stored row and every open version — for a row of
/// the conflicts list. [ownHost]'s version leads.
ConflictSummary summarizeConflict(
  List<JournalEntity> versions, {
  String? ownHost,
}) {
  final ordered = [
    for (final v in versions) (entity: v, host: conflictHost(v, versions)),
  ];
  bool isOwn(String? host) => ownHost != null && host == ownHost;
  ordered.sort((a, b) {
    if (isOwn(a.host) != isOwn(b.host)) return isOwn(a.host) ? -1 : 1;
    return b.entity.meta.updatedAt.compareTo(a.entity.meta.updatedAt);
  });

  // Deletions have nothing to compare: the row says "deleted".
  final live = [
    for (final v in ordered)
      if (v.entity.meta.deletedAt == null) v.entity,
  ];
  // Per field that differs, its raw value in each of [live].
  final byField = <EntryField, List<String?>>{};
  var typesDiffer = false;
  // Any two versions that differ in a field also differ from the first in it,
  // one of them at least, so the first is all the others are compared with.
  for (var i = 1; i < live.length; i++) {
    final diff = computeEntryDiff(live.first, live[i]);
    typesDiffer |= diff.shape == ConflictShape.typeChanged;
    for (final field in diff.fields) {
      (byField[field.field] ??= List.filled(
        live.length,
        field.localValue,
      ))[i] = field.remoteValue;
    }
  }

  final short = _shortFields.where(byField.containsKey).take(2).toList();
  final (textField, passages) = short.isEmpty
      ? _firstPassages(byField)
      : (null, const <String>[]);

  ConflictVersion summaryOf(JournalEntity entity, String? host) {
    final i = live.indexWhere((v) => identical(v, entity));
    return ConflictVersion(
      entity: entity,
      host: host,
      values: [
        if (i >= 0)
          for (final field in short) (field, byField[field]![i]),
      ],
      passage: i >= 0 && textField != null ? passages[i] : null,
    );
  }

  return ConflictSummary(
    versions: [for (final v in ordered) summaryOf(v.entity, v.host)],
    name: historyTitleOf(_namedOf([for (final v in ordered) v.entity])),
    rest: [
      for (final field in EntryField.values)
        if (byField.containsKey(field) &&
            !short.contains(field) &&
            field != textField)
          field,
    ],
    isIdentical:
        live.length == ordered.length && byField.isEmpty && !typesDiffer,
    joinsLists: live.any((v) => listDifferentMembers(v, live.first)),
    typesDiffer: typesDiffer,
  );
}

JournalEntity _namedOf(List<JournalEntity> versions) => versions.firstWhere(
  (v) => v.meta.deletedAt == null,
  // A purge keeps no title (ADR 0095); a plain deletion does.
  orElse: () => versions.firstWhere(
    (v) => !v.isPurgedTombstone,
    orElse: () => versions.first,
  ),
);

/// The device [version] comes from: the one host whose counter in its clock is
/// ahead of every other of [versions]. `null` when none or several are ahead,
/// as for a version that already joined the edits of two devices.
String? conflictHost(JournalEntity version, List<JournalEntity> versions) {
  int counter(VectorClock? clock, String host) => clock?.vclock[host] ?? -1;

  final others = [
    for (final v in versions)
      if (!identical(v, version)) v.meta.vectorClock,
  ];
  final ahead = [
    for (final MapEntry(key: host, value: count)
        in version.meta.vectorClock?.vclock.entries ??
            const <MapEntry<String, int>>[])
      if (others.every((clock) => count > counter(clock, host))) host,
  ];
  return ahead.length == 1 ? ahead.single : null;
}

final _word = RegExp(r'\S+');

/// The first text field that differs, with the passage of each version from
/// the first word that is not shared to the end of its line. No field when the
/// texts differ in white space alone, which no passage could show.
(EntryField?, List<String>) _firstPassages(
  Map<EntryField, List<String?>> byField,
) {
  for (final field in const [EntryField.title, EntryField.body]) {
    final texts = byField[field];
    if (texts == null) continue;
    final words = [
      for (final text in texts) _word.allMatches(text ?? '').toList(),
    ];
    var shared = 0;
    while (words.every((matches) => shared < matches.length) &&
        {for (final matches in words) matches[shared][0]}.length == 1) {
      shared++;
    }
    final passages = [
      for (final (i, text) in texts.indexed)
        if (shared < words[i].length)
          text!.substring(words[i][shared].start).split('\n').first
        else
          '',
    ];
    if (passages.any((passage) => passage.isNotEmpty)) return (field, passages);
  }
  return (null, const []);
}
