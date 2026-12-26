import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:lotti/classes/concurrent_content_key.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

/// What one type of entry holds beside the fields every entry has: where its
/// JSON has it. One table says what is compared, what is shown and what a
/// resolution takes over, so that none of the three can miss a part.
class _Detail {
  const new(this.shown, {this.along = const [], this.read});

  /// The paths that are compared and shown. The entry has nothing here where
  /// the first is empty.
  final List<String> shown;

  /// The paths that say who set it and when: they come with it and are no
  /// difference by themselves.
  final List<String> along;

  /// What of the first path counts, where not all of it does.
  final Object? Function(Object? value)? read;

  Iterable<String> get paths => [...shown, ...along];
}

/// A status without its id and time: two devices that set the same one agree.
/// With its reason, which is a difference.
Object? _statusName(Object? value) {
  if (value is! Map) return null;
  final reason = value['reason'];
  return reason is String && reason.isNotEmpty
      ? '${value['runtimeType']}$statusReasonSeparator$reason'
      : value['runtimeType'];
}

/// Where an entry was written, without how exactly it was measured.
Object? _coordinates(Object? value) => value is Map
    ? {'latitude': value['latitude'], 'longitude': value['longitude']}
    : null;

const _everyType = <EntryField, _Detail>{
  EntryField.memoryMark: _Detail(['meta.memoryMark']),
  EntryField.place: _Detail(['geolocation'], read: _coordinates),
};

const _cover = _Detail(['data.coverArtId', 'data.coverArtCropX']);
const _language = _Detail(
  ['data.languageCode'],
  along: ['data.languageSource'],
);
const _profile = _Detail(['data.profileId']);

/// By the name of the type in the JSON of an entry.
const _details = <String, Map<EntryField, _Detail>>{
  'task': {
    EntryField.coverImage: _cover,
    EntryField.language: _language,
    EntryField.aiProfile: _profile,
  },
  'event': {
    EntryField.eventStatus: _Detail(['data.status']),
    EntryField.stars: _Detail(['data.stars']),
    EntryField.novelty: _Detail(['data.novelty']),
    EntryField.intensity: _Detail(['data.intensity']),
    EntryField.coverImage: _cover,
    EntryField.language: _language,
  },
  'journalAudio': {
    EntryField.language: _Detail(['data.language']),
  },
  'project': {
    EntryField.projectStatus: _Detail(['data.status'], read: _statusName),
    EntryField.targetDate: _Detail(['data.targetDate']),
    EntryField.coverImage: _cover,
    EntryField.aiProfile: _profile,
  },
  'checklistItem': {
    EntryField.checked: _Detail(
      ['data.isChecked'],
      along: ['data.checkedBy', 'data.checkedAt'],
    ),
    EntryField.archived: _Detail(
      ['data.isArchived'],
      along: ['data.archivedSetAt'],
    ),
  },
  'measurement': {
    EntryField.measurement: _Detail(['data']),
  },
  'quantitative': {
    EntryField.health: _Detail(['data']),
  },
  'workout': {
    EntryField.workout: _Detail(['data']),
  },
  'survey': {
    EntryField.surveyScores: _Detail(['data']),
  },
  'habitCompletion': {
    EntryField.habitOutcome: _Detail(['data'], read: _habitOutcome),
  },
  'relationship': {
    EntryField.personStatus: _Detail(['data.status'], read: _statusName),
    EntryField.nickname: _Detail(['data.nickname']),
    EntryField.knownTerms: _Detail(['data.knownTerms']),
    EntryField.important: _Detail(
      ['data.important'],
      along: ['data.importantSince'],
    ),
    EntryField.cadence: _Detail(['data.checkInCadenceDays']),
    EntryField.birthday: _Detail(['data.birthday']),
    EntryField.contactChannels: _Detail(['data.contactChannels']),
    EntryField.avatar: _Detail(['data.avatarImageId', 'data.avatarCrop']),
    EntryField.banner: _Detail(['data.bannerImageId', 'data.bannerCropX']),
    EntryField.language: _Detail(['data.languageCode']),
    EntryField.aiProfile: _profile,
  },
  'checkIn': {
    EntryField.interaction: _Detail(['data.interactionType']),
    EntryField.sentiment: _Detail(['data.sentiment']),
    EntryField.topics: _Detail(['data.topics']),
    EntryField.payAttentionTo: _Detail(['data.payAttentionTo']),
    EntryField.avoid: _Detail(['data.avoid']),
  },
  // One part: a goal points to the stored version of this very definition.
  'goal': {
    EntryField.goal: _Detail(
      [
        'data.criteria',
        'data.statement',
        'data.startDate',
        'data.targetDate',
        'data.rationale',
      ],
      along: ['data.specVersion', 'data.specVersionId'],
    ),
  },
  'dayPlan': {
    EntryField.dayPlan: _Detail([
      'data.status',
      'data.agreedAt',
      'data.completedAt',
      'data.plannedBlocks',
      'data.pinnedTasks',
      'data.dayLabel',
    ]),
  },
  'rating': {
    EntryField.ratingAnswers: _Detail(
      ['data.dimensions'],
      along: ['data.schemaVersion'],
    ),
    EntryField.ratingNote: _Detail(['data.note']),
  },
};

/// What was recorded of which habit, without what recorded it.
Object? _habitOutcome(Object? value) => value is Map
    ? {
        'habitId': value['habitId'],
        'completionType': value['completionType'],
      }
    : null;

/// Every field of the table.
final Set<EntryField> entryDetailFields = {
  ..._everyType.keys,
  for (final details in _details.values) ...details.keys,
};

_Detail? _detailOf(EntryField field, String type) =>
    _everyType[field] ?? _details[type]?[field];

/// The paths of [entity]'s type the table covers.
Set<String> entryDetailPaths(JournalEntity entity) => {
  for (final details in [_everyType, ?_details[_typeOf(entityJson(entity))]])
    for (final detail in details.values) ...detail.paths,
};

/// What [entity] holds in [field]: a text as it is, anything else as JSON, and
/// `null` for nothing, which is also a switch that is off.
String? entryDetailValue(EntryField field, JournalEntity entity) {
  final json = entityJson(entity);
  final detail = _detailOf(field, _typeOf(json));
  if (detail == null) return null;
  final first = _at(json, detail.shown.first);
  final value = detail.read == null ? first : detail.read!(first);
  if (_isNothing(value)) return null;
  if (detail.shown.length == 1) {
    return value is String ? value : sortedJsonEncode(value);
  }
  return sortedJsonEncode({
    for (final path in detail.shown)
      path.split('.').last: path == detail.shown.first
          ? value
          : _at(json, path),
  });
}

/// [entity] with what each version of [fields], of the same type, holds in the
/// field it is given for.
JournalEntity withEntryDetails(
  JournalEntity entity,
  Map<EntryField, JournalEntity> fields,
) {
  if (fields.isEmpty) return entity;
  final json = _decoded(entity);
  for (final MapEntry(key: field, value: source) in fields.entries) {
    final from = entityJson(source);
    for (final path
        in _detailOf(field, _typeOf(json))?.paths ?? const <String>[]) {
      _put(json, path, _at(from, path));
    }
  }
  return JournalEntity.fromJson(json);
}

bool _isNothing(Object? value) => switch (value) {
  null || false || '' || 0 || 0.0 => true,
  final Iterable<Object?> list => list.isEmpty,
  final Map<Object?, Object?> map => map.isEmpty,
  _ => false,
};

final _jsonOf = Expando<Map<String, dynamic>>();

/// [entity] as JSON, all the way down. Kept: every part of a page reads it.
Map<String, dynamic> entityJson(JournalEntity entity) =>
    _jsonOf[entity] ??= _decoded(entity);

Map<String, dynamic> _decoded(JournalEntity entity) =>
    jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;

String _typeOf(Map<String, dynamic> json) => json['runtimeType'] as String;

Object? _at(Map<String, dynamic> json, String path) {
  Object? value = json;
  for (final key in path.split('.')) {
    value = value is Map ? value[key] : null;
  }
  return value;
}

void _put(Map<String, dynamic> json, String path, Object? value) {
  final keys = path.split('.');
  final parent = keys.length == 1
      ? json
      : json[keys.first] as Map<String, dynamic>;
  parent[keys.last] = value;
}

/// Whether [a] and [b] list different checklists, or items of one: a
/// resolution keeps those of both (ADR 0105), so there is nothing to choose.
bool listDifferentMembers(JournalEntity a, JournalEntity b) {
  Set<String>? membersOf(JournalEntity entity) => switch (entity) {
    Task(:final data) => {...?data.checklistIds},
    Checklist(:final data) => data.linkedChecklistItems.toSet(),
    _ => null,
  };
  return !const SetEquality<String>().equals(membersOf(a), membersOf(b));
}

/// [entity] with everything [other] has in the lists that only grow, whichever
/// of the two is kept: what was set, approved or transcribed on either device
/// was. Of two entries with one key that of [entity] stays.
JournalEntity withGrownListsOf(JournalEntity entity, JournalEntity other) =>
    switch ((entity, other)) {
      (final ProjectEntry e, final ProjectEntry o) => e.copyWith(
        data: e.data.copyWith(
          statusHistory: _joined(
            e.data.statusHistory,
            o.data.statusHistory,
            (status) => (status.createdAt, status.id),
          ),
        ),
      ),
      (final RelationshipEntry e, final RelationshipEntry o) => e.copyWith(
        data: e.data.copyWith(
          statusHistory: _joined(
            e.data.statusHistory,
            o.data.statusHistory,
            (status) => (status.createdAt, status.id),
          ),
          // Every device keeps its own link to its address book here.
          contactRefs: {...o.data.contactRefs, ...e.data.contactRefs},
        ),
      ),
      (final ChecklistItem e, final ChecklistItem o) => e.copyWith(
        data: e.data.copyWith(
          approvalHistory: _joined(
            e.data.approvalHistory,
            o.data.approvalHistory,
            (approval) => (approval.approvedAt, approval.decisionId),
          ),
        ),
      ),
      (final JournalAudio e, final JournalAudio o)
          when o.data.transcripts != null =>
        e.copyWith(
          data: e.data.copyWith(
            transcripts: _joined(
              e.data.transcripts ?? const [],
              o.data.transcripts!,
              (transcript) => (transcript.created, transcript.id ?? ''),
            ),
            transcriptTimings: {
              ...o.data.transcriptTimings,
              ...e.data.transcriptTimings,
            },
          ),
        ),
      // The labels the user took off, which the agent is not to set again.
      (final Task e, final Task o)
          when o.data.aiSuppressedLabelIds?.isNotEmpty ?? false =>
        e.copyWith(
          data: e.data.copyWith(
            aiSuppressedLabelIds: {
              ...?e.data.aiSuppressedLabelIds,
              ...o.data.aiSuppressedLabelIds!,
            }.sorted((a, b) => a.compareTo(b)).toSet(),
          ),
        ),
      _ => entity,
    };

List<T> _joined<T>(
  List<T> own,
  List<T> other,
  (DateTime, String) Function(T entry) keyOf,
) {
  final known = {for (final entry in own) keyOf(entry)};
  return [
    ...own,
    ...other.where((entry) => known.add(keyOf(entry))),
  ]..sort((a, b) {
    final ((timeA, idA), (timeB, idB)) = (keyOf(a), keyOf(b));
    final byTime = timeA.compareTo(timeB);
    return byTime != 0 ? byTime : idA.compareTo(idB);
  });
}
