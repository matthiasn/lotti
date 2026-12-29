import 'package:collection/collection.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/daily_os_next/logic/day_tracked_work.dart';
import 'package:lotti/utils/entry_tools.dart';

enum DayLogKind { recording, time, photo, video, note, listening }

enum DayPart { morning, afternoon, evening }

/// Something recorded on a day, and the task it is on, if any.
class DayLogEntry {
  const new(
    this.entity, {
    this.task,
    this.isTooRough = false,
    this.listens = const [],
  });

  /// What was listened to in one go. [listens] are in the order they were
  /// played, and at least one.
  new listening(List<ListenEntry> listens)
    : this(listens.first, listens: listens);

  final JournalEntity entity;

  /// Of the kind [DayLogKind.listening]: all of it, [entity] the first.
  final List<ListenEntry> listens;
  final Task? task;

  /// Whether its saved place is kept off the map; see [withoutRoughPlaces].
  final bool isTooRough;

  String get id => entity.meta.id;
  DateTime get at => entity.meta.dateFrom;
  String? get categoryId => entity.meta.categoryId ?? task?.meta.categoryId;

  DayLogKind get kind => switch (entity) {
    JournalAudio() => .recording,
    JournalImage() => .photo,
    JournalVideo() => .video,
    ListenEntry() => .listening,
    _ when isTimeRecordingSpan(entity.meta.dateTo.difference(at)) => .time,
    _ => .note,
  };

  /// How long the time ran: nothing for the other kinds.
  Duration get tracked =>
      kind == .time ? entity.meta.dateTo.difference(at) : .zero;

  String get words => listens.isEmpty
      ? entity.entryText?.plainText.trim() ?? ''
      : [
          for (final ListenEntry(:data) in listens)
            [data.title, ?data.artist].join(' · '),
        ].join('\n');

  /// Where it is on the map. Null when no place was saved with it, or one that
  /// [isTooRough]. It is never guessed from the others.
  Geolocation? get place => isTooRough ? null : savedPlace;

  Geolocation? get savedPlace => switch (entity.geolocation) {
    final place? when place.isPlottable => place,
    _ => null,
  };

  DayPart get part => at.hour < 12
      ? .morning
      : at.hour < 18
      ? .afternoon
      : .evening;
}

/// The recordings, tracked time, photos, videos and notes that began on [day], in the
/// order they happened.
Future<List<DayLogEntry>> loadDayLog(
  JournalDb db,
  DateTime day, {
  required bool showPrivate,
}) async {
  final from = DateTime(day.year, day.month, day.day);
  final entities = [
    for (final type in [
      'JournalAudio',
      'JournalEntry',
      'JournalImage',
      'JournalVideo',
    ])
      ...await db.getEntriesMadeBetween(
        type: type,
        from: from,
        to: DateTime(day.year, day.month, day.day + 1),
        showPrivate: showPrivate,
      ),
  ];
  final listens = await db.getEntriesMadeBetween(
    type: 'Listen',
    from: from,
    to: DateTime(day.year, day.month, day.day + 1),
    showPrivate: showPrivate,
  );
  if (entities.isEmpty && listens.isEmpty) return const [];
  final tasks = await taskOfEach(db, {
    for (final entity in entities) entity.meta.id,
  });
  return [
    for (final entity in entities)
      if (DayLogEntry(entity, task: tasks[entity.meta.id]) case final entry
          // A note that was opened and never written.
          when entry.kind != .note || entry.words.isNotEmpty)
        entry,
    for (final sitting in sittingsOf(listens.whereType<ListenEntry>()))
      DayLogEntry.listening(sitting),
  ]..sort((a, b) {
    final byTime = a.at.compareTo(b.at);
    if (byTime != 0) return byTime;
    // What was recorded while time ran comes under it.
    final byKind = (a.kind == .time ? 0 : 1) - (b.kind == .time ? 0 : 1);
    return byKind != 0 ? byKind : a.id.compareTo(b.id);
  });
}

/// A silence longer than this ends a sitting.
const _silence = Duration(minutes: 30);

/// The [listens] in the order they were played, those with little silence between
/// them together. Not across categories, as a lockdown hides by them.
List<List<ListenEntry>> sittingsOf(Iterable<ListenEntry> listens) {
  final sittings = <List<ListenEntry>>[];
  // Of the sitting, not of its last song: a long episode can outlast that.
  var end = DateTime(0);
  for (final listen in listens.sortedBy((it) => it.meta.dateFrom)) {
    final Metadata(:dateFrom, :dateTo, :categoryId) = listen.meta;
    if (sittings.lastOrNull case final sitting?
        when sitting.last.meta.categoryId == categoryId &&
            dateFrom.difference(end) <= _silence) {
      sitting.add(listen);
      if (dateTo.isAfter(end)) end = dateTo;
    } else {
      sittings.add([listen]);
      end = dateTo;
    }
  }
  return sittings;
}

/// How far off a precise place can be, in metres.
const double _preciseWithin = 100;

/// Null where it is not known: photos and videos carry a place without its accuracy, and
/// zero or less is how a platform says that it has none.
bool? _isPrecise(DayLogEntry entry) => switch (entry.savedPlace?.accuracy) {
  final accuracy? when accuracy > 0 => accuracy <= _preciseWithin,
  _ => null,
};

/// The [entries] of a day with those places off the map that are known to be rough, as one
/// looked up from the IP address is, if any other is known to be precise. Without one the
/// rough ones are all there is, and stay.
List<DayLogEntry> withoutRoughPlaces(List<DayLogEntry> entries) {
  if (!entries.any((it) => _isPrecise(it) ?? false)) return entries;
  return [
    for (final entry in entries)
      if (_isPrecise(entry) ?? true)
        entry
      else
        DayLogEntry(entry.entity, task: entry.task, isTooRough: true),
  ];
}

/// The tracked time that ran as each of the [entries] was made, itself for a time
/// entry: the one that began last, if there were several.
Map<String, DayLogEntry> trackedDuring(List<DayLogEntry> entries) => {
  for (final entry in entries)
    entry.id: ?entries
        .where(
          (it) =>
              it.kind == .time &&
              (it.id == entry.id ||
                  entry.kind != .time &&
                      !it.at.isAfter(entry.at) &&
                      it.entity.meta.dateTo.isAfter(entry.at)),
        )
        .lastOrNull,
};
