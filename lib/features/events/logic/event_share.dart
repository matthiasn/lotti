import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Rect;
import 'package:latlong2/latlong.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/logic/photo_window.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';
import 'package:lotti/logic/event_places.dart';
import 'package:lotti/utils/date_utils_extension.dart';

/// One entry of an event that the user can put into its shared summary: a
/// photo, words, or both.
@immutable
class EventShareItem {
  const new({
    required this.id,
    required this.at,
    required this.timeLabel,
    this.photoPath,
    this.text,
    this.caption,
    this.isNote = false,
    this.isPrivate = false,
    this.place,
  });

  final String id;
  final DateTime at;
  final String timeLabel;
  final String? photoPath;

  /// What the user wrote or said.
  final String? text;

  /// What a model saw in the photo, in a line. It is in only where the user
  /// asks for it, photo by photo.
  final String? caption;

  /// Whether the user wrote [text]: said and imported words start unticked.
  final bool isNote;
  final bool isPrivate;

  /// Only a place where the entry was recorded while the event ran. One from
  /// later can be the user's home, and never gets this far.
  final Geolocation? place;
}

/// Entries of an event that belong together: recorded at one place, one after
/// the other.
@immutable
class EventShareStop {
  const new(this.items, {this.isAfterEvent = false});

  final List<EventShareItem> items;

  /// Recorded once the event was over. It is offered apart from the rest and
  /// gets no number.
  final bool isAfterEvent;

  String get id => items.first.id;
  String get timeLabel => items.first.timeLabel;

  Iterable<EventShareItem> get photos =>
      items.where((item) => item.photoPath != null);

  /// Those that are not private, which are ticked together.
  Iterable<EventShareItem> get openPhotos =>
      photos.where((item) => !item.isPrivate);
}

/// Everything of an event that can be shared, before the user picks.
@immutable
class EventShareSource {
  const new({
    required this.title,
    required this.when,
    required this.stops,
    this.coverId,
    this.coverCropX = 0.5,
    this.report,
    this.isReportTicked = false,
    this.people,
  });

  final String title;

  /// The day of the event, or its first and last one.
  final String when;
  final List<EventShareStop> stops;
  final String? coverId;
  final double coverCropX;

  /// The user's report on the event as plain text.
  final String? report;

  /// Whether the report is in from the start: only one the user has confirmed.
  final bool isReportTicked;

  /// Who was there, as it would be printed.
  final String? people;

  Iterable<EventShareItem> get items => stops.expand((stop) => stop.items);
}

/// How far apart two entries can be and still be at one place, in metres.
const _samePlace = 100.0;

/// After so long without an entry a new stop begins, where no places tell.
const _newStopAfter = Duration(hours: 1);

/// The stops of an [event], from its [linked] entries in the order they were
/// recorded.
///
/// [said] answers what a recording says, and [photoPath] where a photo is.
List<EventShareStop> eventShareStops({
  required JournalEvent event,
  required Iterable<JournalEntity> linked,
  required String Function(DateTime at) timeLabel,
  required String Function(JournalImage photo) photoPath,
  required String? Function(JournalAudio recording) said,
  String? Function(JournalImage photo)? captionOf,
}) {
  final hasSpan = event.meta.dateTo.isAfter(event.meta.dateFrom);
  final groups = <({List<EventShareItem> items, bool isAfter})>[];
  LatLng? here;
  final sorted = [...linked]
    ..sort((a, b) => a.meta.dateFrom.compareTo(b.meta.dateFrom));
  for (final entity in sorted) {
    final text = _wordsOf(entity, said)?.trim();
    final item = EventShareItem(
      id: entity.meta.id,
      at: entity.meta.dateFrom.toLocal(),
      timeLabel: timeLabel(entity.meta.dateFrom.toLocal()),
      photoPath: entity is JournalImage ? photoPath(entity) : null,
      text: text == null || text.isEmpty ? null : text,
      caption: entity is JournalImage ? captionOf?.call(entity) : null,
      isNote: entity is JournalEntry || entity is JournalImage,
      isPrivate: entity.meta.private ?? false,
      place: _placeOf(event, entity),
    );
    if (item.photoPath == null && item.text == null) continue;
    final isAfter = hasSpan && entity.meta.dateFrom.isAfter(event.meta.dateTo);
    final place = switch (item.place) {
      final place? => LatLng(place.latitude, place.longitude),
      null => null,
    };
    final group = groups.lastOrNull;
    if (group == null ||
        group.isAfter != isAfter ||
        !_isSameStop(group.items.last, item, here, place)) {
      groups.add((items: [item], isAfter: isAfter));
      here = place;
    } else {
      group.items.add(item);
      here ??= place;
    }
  }
  return [
    for (final (:items, :isAfter) in groups)
      EventShareStop(List.unmodifiable(items), isAfterEvent: isAfter),
  ];
}

String? _wordsOf(
  JournalEntity entity,
  String? Function(JournalAudio recording) said,
) => switch (entity) {
  final JournalAudio recording => said(recording),
  JournalEntry() ||
  JournalImage() ||
  SocialPostEntry() => entity.entryText?.plainText,
  _ => null,
};

/// A place known only by its town would put a wrong dot on the map.
Geolocation? _placeOf(JournalEvent event, JournalEntity entity) =>
    switch (entity.geolocation) {
      final place?
          when place.isPlottable &&
              place.reach == null &&
              wasRecordedDuring(event, entity) =>
        place,
      _ => null,
    };

bool _isSameStop(
  EventShareItem before,
  EventShareItem next,
  LatLng? here,
  LatLng? place,
) {
  if (before.at.dayAtMidnight != next.at.dayAtMidnight) return false;
  if (here != null && place != null) {
    return const Distance()(here, place) <= _samePlace;
  }
  return next.at.difference(before.at) <= _newStopAfter;
}

/// A report as it can be printed: its words without their Markdown.
String? eventShareReport(String? markdown) {
  if (markdown == null) return null;
  final words = withoutMarkdown(
    markdown,
  ).replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  return words.isEmpty ? null : words;
}

enum EventShareFormat { pdf, story }

/// What the user has picked to share. Only this leaves the device.
@immutable
class EventShareChoice {
  const new({
    this.photos = const {},
    this.texts = const {},
    this.captions = const {},
    this.names = const {},
    this.crops = const {},
    this.details = const {},
    this.order = const [],
    this.hasReport = false,
    this.hasMap = true,
    this.hasPeople = false,
    this.hasCredit = true,
    this.format = EventShareFormat.pdf,
  });

  /// What is ticked at the start: the cover and one photo of each stop, so that
  /// the first pages are worth sending as they are, and what the user wrote. Of
  /// the last stop it is the last one, for that is how it ended. Nothing
  /// private, nothing said, nobody's name, and nothing from after the event.
  factory opening(EventShareSource source) {
    final during = [
      for (final stop in source.stops)
        if (!stop.isAfterEvent)
          stop.items.where((item) => !item.isPrivate).toList(),
    ];
    final photos = [
      for (final items in during)
        [
          for (final item in items)
            if (item.photoPath != null) item.id,
        ],
    ].where((photos) => photos.isNotEmpty).toList();
    final cover =
        photos.flattened.firstWhereOrNull((id) => id == source.coverId) ??
        photos.firstOrNull?.first;
    return EventShareChoice(
      photos: {
        ?cover,
        for (final (index, ids) in photos.indexed)
          if (ids.where((id) => id != cover) case final others
              when others.isNotEmpty)
            if (index == photos.length - 1) others.last else others.first,
      },
      texts: {
        for (final item in during.flattened)
          if (item.text != null && item.isNote) item.id,
      },
      hasReport: source.isReportTicked,
    );
  }

  /// The photos and the words that are in, by the ids of their entries.
  final Set<String> photos;
  final Set<String> texts;

  /// The photos that say what is on them, by their ids.
  final Set<String> captions;

  /// What the user calls the stops, by their ids. Lotti does not know the
  /// names of places.
  final Map<String, String> names;

  /// What there is to see of a photo, by its id: the rest is cut off, and is
  /// not in what is shared.
  final Map<String, Rect> crops;

  /// What of a photo is looked at closely, by its id. The whole of it is there
  /// as well.
  final Map<String, Rect> details;

  /// The stops as the user has put them, by their ids. Empty as long as they
  /// are in the order they were recorded.
  final List<String> order;
  final bool hasReport;
  final bool hasMap;
  final bool hasPeople;
  final bool hasCredit;
  final EventShareFormat format;

  EventShareChoice copyWith({
    Set<String>? photos,
    Set<String>? texts,
    Set<String>? captions,
    Map<String, String>? names,
    Map<String, Rect>? crops,
    Map<String, Rect>? details,
    List<String>? order,
    bool? hasReport,
    bool? hasMap,
    bool? hasPeople,
    bool? hasCredit,
    EventShareFormat? format,
  }) => EventShareChoice(
    photos: photos ?? this.photos,
    texts: texts ?? this.texts,
    captions: captions ?? this.captions,
    names: names ?? this.names,
    crops: crops ?? this.crops,
    details: details ?? this.details,
    order: order ?? this.order,
    hasReport: hasReport ?? this.hasReport,
    hasMap: hasMap ?? this.hasMap,
    hasPeople: hasPeople ?? this.hasPeople,
    hasCredit: hasCredit ?? this.hasCredit,
    format: format ?? this.format,
  );

  /// Shows only [window] of a photo, or all of it again without one.
  ///
  /// Its caption may tell of what is cut off, so that has to be ticked again,
  /// and so may what was looked at closely.
  EventShareChoice cropped(String id, Rect? window) => copyWith(
    crops: {
      for (final MapEntry(:key, :value) in crops.entries)
        if (key != id) key: value,
      id: ?window,
    },
    details: {
      for (final MapEntry(:key, :value) in details.entries)
        if (key != id || window == null || isWindowIn(value, window))
          key: value,
    },
    captions: window == null ? captions : captions.difference({id}),
  );

  /// Looks at [window] of a photo closely, or no longer without one.
  EventShareChoice zoomed(String id, Rect? window) => copyWith(
    details: {
      for (final MapEntry(:key, :value) in details.entries)
        if (key != id) key: value,
      id: ?window,
    },
  );

  /// [stops] as the user has put them. What came after the event stays there.
  List<EventShareStop> ordered(Iterable<EventShareStop> stops) {
    int placeOf(EventShareStop stop) => switch (order.indexOf(stop.id)) {
      -1 => order.length,
      final place => place,
    };
    return [
      for (final isAfter in [false, true])
        ...stops
            .where((stop) => stop.isAfterEvent == isAfter)
            .sortedBy<num>(placeOf),
    ];
  }
}

/// What is ticked of a [stop], by [choice].
Iterable<EventShareItem> _tickedOf(
  EventShareStop stop,
  EventShareChoice choice,
) => stop.items.where(
  (item) =>
      item.photoPath != null && choice.photos.contains(item.id) ||
      item.text != null && choice.texts.contains(item.id),
);

/// The numbers of the stops something is ticked of, by their ids. What came
/// after the event has none. With a map, neither has what is not on it, for
/// there it would look as if one had been forgotten.
Map<String, int> eventStopNumbers(
  Iterable<EventShareStop> stops,
  EventShareChoice choice, {
  bool canMap = true,
}) {
  final isPlaced = {
    for (final stop in choice.ordered(stops))
      if (!stop.isAfterEvent)
        if (_tickedOf(stop, choice) case final items when items.isNotEmpty)
          stop.id: items.any((item) => item.place != null),
  };
  final hasMap = canMap && choice.hasMap && isPlaced.values.contains(true);
  var number = 0;
  return {
    for (final MapEntry(key: id, value: isPlaced) in isPlaced.entries)
      if (!hasMap || isPlaced) id: ++number,
  };
}

/// A photo in the summary.
@immutable
class EventSummaryPhoto {
  const new(
    this.id, {
    required this.aspect,
    this.time = '',
    this.caption,
    this.part = wholePhoto,
    this.detail,
  });

  final String id;

  /// The width by the height of what there is to see of it.
  final double aspect;

  /// What there is to see of it, and what of that is looked at closely.
  final Rect part;
  final Rect? detail;

  /// The width by the height of the photo itself.
  double get wholeAspect => aspect * part.height / part.width;
  final String time;
  final String? caption;
}

/// A stop as it is printed.
@immutable
class EventSummaryStop {
  const new({
    this.time = '',
    this.number,
    this.name,
    this.texts = const [],
    this.photos = const [],
    this.place,
  });

  final String time;

  /// Null for what was recorded after the event or is missing on the map.
  final int? number;
  final String? name;
  final List<String> texts;
  final List<EventSummaryPhoto> photos;

  /// Of an entry that is in: a stop whose entries are all left out, or have no
  /// place, has no dot.
  final Geolocation? place;
}

/// What the user picked, and nothing else: both formats are drawn from this.
@immutable
class EventSummary {
  const new({
    required this.title,
    required this.when,
    required this.stops,
    this.report,
    this.cover,
    this.coverCropX = 0.5,
    this.hasMap = false,
    this.hasCredit = false,
  });

  /// [aspects] holds the photos that can be drawn; one that cannot is left out.
  /// Without [canMap] there is no map to draw. [withPeople] sets the names in
  /// a sentence.
  factory of(
    EventShareSource source,
    EventShareChoice choice, {
    required Map<String, double> aspects,
    required String Function(String people) withPeople,
    bool canMap = true,
  }) {
    final drawable = choice.copyWith(
      photos: choice.photos.where(aspects.containsKey).toSet(),
    );
    final numbers = eventStopNumbers(source.stops, drawable, canMap: canMap);
    String? captionOf(EventShareItem item, {required bool isLong}) =>
        switch (item.caption) {
          final caption?
              when drawable.photos.contains(item.id) &&
                  choice.captions.contains(item.id) &&
                  caption.length > _mostCaption == isLong =>
            caption,
          _ => null,
        };
    final stops = <EventSummaryStop>[];
    for (final stop in choice.ordered(source.stops)) {
      final photos = [
        for (final item in stop.items)
          if (item.photoPath != null && choice.photos.contains(item.id))
            if (aspects[item.id] case final aspect?)
              EventSummaryPhoto(
                item.id,
                aspect: aspect * (choice.crops[item.id]?.size.aspectRatio ?? 1),
                part: choice.crops[item.id] ?? wholePhoto,
                detail: choice.details[item.id],
                time: item.timeLabel,
                caption: captionOf(item, isLong: false),
              ),
      ];
      final texts = [
        for (final item in stop.items) ...[
          if (choice.texts.contains(item.id)) ?item.text,
          ?captionOf(item, isLong: true),
        ],
      ];
      if (photos.isEmpty && texts.isEmpty) continue;
      final name = choice.names[stop.id]?.trim();
      stops.add(
        EventSummaryStop(
          time: stop.timeLabel,
          number: numbers[stop.id],
          name: name == null || name.isEmpty ? null : name,
          texts: texts,
          photos: photos,
          place: _tickedOf(
            stop,
            drawable,
          ).map((item) => item.place).nonNulls.firstOrNull,
        ),
      );
    }
    final photos = stops.expand((stop) => stop.photos);
    final cover =
        photos.firstWhereOrNull((photo) => photo.id == source.coverId) ??
        photos.firstOrNull;
    final people = choice.hasPeople ? source.people : null;
    return EventSummary(
      title: source.title,
      when: people == null
          ? source.when
          : '${source.when} · ${withPeople(people)}',
      stops: stops,
      report: choice.hasReport ? source.report : null,
      cover: cover,
      coverCropX: cover?.id == source.coverId && cover?.part == wholePhoto
          ? source.coverCropX
          : 0.5,
      hasMap:
          canMap && choice.hasMap && stops.any((stop) => stop.place != null),
      hasCredit: choice.hasCredit,
    );
  }

  /// What is longer than this is no caption: it goes with what was said.
  static const _mostCaption = 240;

  final String title;

  /// When it was, and with whom if that is in.
  final String when;
  final String? report;
  final List<EventSummaryStop> stops;
  final EventSummaryPhoto? cover;
  final double coverCropX;
  final bool hasMap;
  final bool hasCredit;

  bool get isEmpty => stops.isEmpty && report == null;

  /// The stops with a dot on the map.
  List<EventSummaryStop> get placed => [
    for (final stop in stops)
      if (stop.place != null) stop,
  ];
}
