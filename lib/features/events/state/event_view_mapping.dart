import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/logic/event_cover.dart';
import 'package:lotti/logic/event_places.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/entry_tools.dart';

String? _trimmedNote(JournalEntity entity) {
  final text = entity.entryText?.plainText.trim();
  return (text == null || text.isEmpty) ? null : text;
}

String _formatDuration(Duration duration) {
  // A reversed audio range (dateTo before dateFrom) would otherwise format as a
  // misleading negative `m:ss`; clamp to zero.
  final safe = duration.isNegative ? Duration.zero : duration;
  final minutes = safe.inMinutes;
  final seconds = (safe.inSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Maps a resolved linked entry to a timeline entry, or `null` when the entry
/// isn't a timeline kind (tasks and AI responses are surfaced elsewhere). The
/// [imageProviderFor] callback resolves an image entry to a displayable
/// [ImageProvider] (it needs the documents directory, which lives outside pure
/// code), and [timeLabel] is the already-formatted timestamp.
///
/// [formatTime] renders a clock label for the *end* of a time recording, whose
/// timestamp this function derives rather than receives. It is injected for
/// the same reason [imageProviderFor] is: honouring the device's 24-hour
/// setting needs a [BuildContext], which this pure mapping does not have.
///
/// [imageSummaryFor] answers a photo's one-line summary — the one-liner of its
/// newest image analysis — which captions the photo in preference to the
/// user's own note, as the collapsed image row in the journal does. A photo
/// without one keeps its note as the caption. [audioSummaryFor] answers a
/// voice memo's the same way, from its newest audio summary.
EventTimelineEntry? eventTimelineEntryFor(
  JournalEntity entity, {
  required String timeLabel,
  required String Function(DateTime) formatTime,
  required ImageProvider Function(JournalImage image) imageProviderFor,
  String Function(JournalImage image)? imagePathFor,
  String? Function(JournalAudio audio)? audioSummaryFor,
  String? Function(JournalImage image)? imageSummaryFor,
}) {
  return switch (entity) {
    final JournalImage image => EventTimelineEntry(
      timeLabel: timeLabel,
      kind: EventTimelineKind.photo,
      entryId: image.meta.id,
      text: _imageCaption(image, imageSummaryFor),
      photos: [
        EventPhoto(
          imageProviderFor(image),
          id: image.meta.id,
          filePath: imagePathFor?.call(image),
          capturedAt: image.data.capturedAt,
          fileDate: image.meta.dateFrom,
        ),
      ],
    ),
    final JournalVideo video => EventTimelineEntry(
      timeLabel: timeLabel,
      kind: EventTimelineKind.video,
      entryId: video.meta.id,
      text: _trimmedNote(video),
      video: video,
    ),
    final JournalAudio audio => EventTimelineEntry(
      timeLabel: timeLabel,
      kind: EventTimelineKind.audio,
      entryId: audio.meta.id,
      recording: audio,
      durationLabel: _formatDuration(
        audio.data.dateTo.difference(audio.data.dateFrom),
      ),
      text: _trimmedNote(audio),
      summary: switch (audioSummaryFor?.call(audio)?.trim()) {
        final summary? when summary.isNotEmpty => summary,
        _ => null,
      },
    ),
    final JournalEntry entry => _journalEntryBeat(entry, timeLabel, formatTime),
    final SocialPostEntry post => EventTimelineEntry(
      timeLabel: timeLabel,
      kind: EventTimelineKind.post,
      entryId: post.meta.id,
      text: _trimmedNote(post) ?? post.data.title ?? post.data.place,
      post: post.data,
    ),
    _ => null,
  };
}

/// A photo's caption: its analysis one-liner when [imageSummaryFor] has one,
/// else the user's own note, else none.
String? _imageCaption(
  JournalImage image,
  String? Function(JournalImage image)? imageSummaryFor,
) {
  final summary = imageSummaryFor?.call(image)?.trim();
  if (summary != null && summary.isNotEmpty) return summary;
  return _trimmedNote(image);
}

/// A plain note becomes a [EventTimelineKind.note]; one whose `dateTo` is after
/// its `dateFrom` (a time recording) becomes a [EventTimelineKind.timeRecording]
/// carrying its end time and elapsed duration, so it reads as a span rather than
/// a point-in-time observation.
EventTimelineEntry _journalEntryBeat(
  JournalEntry entry,
  String timeLabel,
  String Function(DateTime) formatTime,
) {
  final span = entry.meta.dateTo.difference(entry.meta.dateFrom);
  if (isTimeRecordingSpan(span)) {
    return EventTimelineEntry(
      timeLabel: timeLabel,
      kind: EventTimelineKind.timeRecording,
      entryId: entry.meta.id,
      startTimeLabel: formatTime(entry.meta.dateFrom.toLocal()),
      endTimeLabel: formatTime(entry.meta.dateTo.toLocal()),
      durationLabel: formatRangeDuration(span),
      text: _trimmedNote(entry),
    );
  }
  return EventTimelineEntry(
    timeLabel: timeLabel,
    kind: EventTimelineKind.note,
    entryId: entry.meta.id,
    text: _trimmedNote(entry),
  );
}

bool _isLaterDay(DateTime first, DateTime last) =>
    last.dayAtMidnight.isAfter(first.dayAtMidnight);

/// The day of an event, or its first and last one: "Thu, 19 Sep 2019",
/// "Thu, 19 Sep – Sat, 21 Sep 2019".
String eventDaysLabel(DateTime start, DateTime end, {String? locale}) {
  final whole = DateFormat('EEE, d MMM yyyy', locale);
  if (!_isLaterDay(start, end)) return whole.format(start);
  final first = start.year == end.year
      ? DateFormat('EEE, d MMM', locale)
      : whole;
  return '${first.format(start)} – ${whole.format(end)}';
}

/// The time of an entry [at], after its day where that is not the first one of
/// the event: a voice note can be years later.
String eventTimeLabel(
  DateTime at, {
  required DateTime eventStart,
  required String locale,
  required String Function(DateTime) formatTime,
}) {
  final time = formatTime(at);
  if (at.dayAtMidnight == eventStart.dayAtMidnight) return time;
  final day = DateFormat(
    at.year == eventStart.year ? 'd MMM' : 'd MMM yyyy',
    locale,
  ).format(at);
  return '$day, $time';
}

/// Maps a person whose timeline holds the event to the [EventPerson] its
/// people row shows.
EventPerson eventPersonFor(RelationshipEntry person) => EventPerson(
  id: person.meta.id,
  name: person.data.title,
  avatarImageId: person.data.avatarImageId,
  avatarCrop: person.data.avatarCrop,
);

/// Builds the full [EventDetailData] for the detail page from a resolved event
/// and its outgoing linked entries. Pure: the documents-directory-dependent
/// image resolution is injected via [imageProviderFor].
///
/// - **Cover**: the linked image whose id matches the event's `coverArtId`
///   (the chosen cover — that photo's [EventPhoto.isCover]), else
///   [defaultEventCover] (ordered by [linkedAt]) as an unmarked default,
///   else none.
/// - **Timeline**: linked photos/notes/audio/imported posts, oldest first; a
///   photo captioned
///   by [imageSummaryFor] when it answers, else by its note; a voice memo
///   summarized by [audioSummaryFor] when it answers.
/// - **Tasks**: linked tasks.
/// - **Places**: where linked entries of any kind were recorded, and which of
///   those while the event ran.
/// - **Summary**: the latest linked AI response, falling back to the event's
///   own note.
EventDetailData eventDetailDataFromEntities({
  required JournalEvent event,
  required List<JournalEntity> linked,
  required DateTime now,
  required String locale,
  required Color categoryColor,
  required String fallbackTitle,
  required String Function(DateTime) formatTime,
  required ImageProvider Function(JournalImage image) imageProviderFor,
  String Function(JournalImage image)? imagePathFor,
  String? Function(JournalAudio audio)? audioSummaryFor,
  String? Function(JournalImage image)? imageSummaryFor,
  String? categoryName,
  Map<String, DateTime> linkedAt = const {},
}) {
  final images = linked.whereType<JournalImage>().toList();
  JournalImage? cover;
  for (final image in images) {
    if (image.meta.id == event.data.coverArtId) {
      cover = image;
      break;
    }
  }
  // The chosen cover is the one the user picked and that still resolves; a
  // `coverArtId` pointing at an unlinked or deleted photo is no choice.
  final chosenCoverId = cover?.meta.id;
  // The same default as the overview card (`loadResolvedEventsPage`), so the
  // card and the detail never disagree about an event's cover.
  cover ??= defaultEventCover(images, linkedAt: linkedAt);

  final card = eventCardDataFromEvent(
    event,
    dateLabel: eventDateLabel(event.meta.dateFrom, now, locale: locale),
    categoryColor: categoryColor,
    categoryName: categoryName,
    fallbackTitle: fallbackTitle,
    coverImage: cover == null ? null : imageProviderFor(cover),
  );

  // Sort the linked entries once; the timeline, photo gallery and AI summary
  // all read from this single ordering (oldest first).
  final sorted = [...linked]
    ..sort((a, b) => a.meta.dateFrom.compareTo(b.meta.dateFrom));

  final timeline = <EventTimelineEntry>[];
  for (final entity in sorted) {
    final timelineEntry = eventTimelineEntryFor(
      entity,
      timeLabel: eventTimeLabel(
        entity.meta.dateFrom.toLocal(),
        eventStart: event.meta.dateFrom.toLocal(),
        locale: locale,
        formatTime: formatTime,
      ),
      formatTime: formatTime,
      imageProviderFor: imageProviderFor,
      imagePathFor: imagePathFor,
      audioSummaryFor: audioSummaryFor,
      imageSummaryFor: imageSummaryFor,
    );
    if (timelineEntry != null) timeline.add(timelineEntry);
  }

  final tasks = linked.whereType<Task>().toList();

  // All linked photos, oldest first, for the gallery grid; the chosen cover
  // (never the default) is flagged so the grid can badge it.
  final photos = [
    for (final image in sorted.whereType<JournalImage>())
      EventPhoto(
        imageProviderFor(image),
        id: image.meta.id,
        isCover: image.meta.id == chosenCoverId,
        filePath: imagePathFor?.call(image),
        capturedAt: image.data.capturedAt,
        fileDate: image.meta.dateFrom,
      ),
  ];

  final note = event.entryText?.plainText.trim();
  // `sorted` is oldest-first, so the last AI response is the newest regardless
  // of the order the linked entries arrived in.
  final aiResponses = sorted.whereType<AiResponseEntry>();
  final summary = aiResponses.isNotEmpty
      ? aiResponses.last.data.response.trim()
      : (note != null && note.isNotEmpty ? note : null);

  return EventDetailData(
    card: card,
    whenLabel: eventWhenLabel(
      event.meta.dateFrom,
      end: event.meta.dateTo,
      locale: locale,
      formatTime: formatTime,
    ),
    summary: summary,
    timeline: timeline,
    tasks: tasks,
    photos: photos,
    places: [
      for (final entity in sorted)
        if (entity.geolocation case final place? when place.isPlottable) place,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
    placesDuringEvent: eventPlaces(event, sorted),
  );
}

/// When an event starts, in full: `Thu, 16 Jul 2026 · 6:30 PM`. For the
/// event's own page and for the cards of events still to come, where the
/// weekday and the hour are the question. With [now], the year goes unsaid when it
/// is the current one. With an [end] on a later day, its first and last day
/// instead ([eventDaysLabel]).
String eventWhenLabel(
  DateTime start, {
  required String Function(DateTime time) formatTime,
  DateTime? end,
  DateTime? now,
  String? locale,
}) {
  // One local instant for both halves. `dateFrom` round-trips through
  // `toIso8601String()`/`DateTime.parse`, so an entity synced from a device
  // that stored UTC comes back `isUtc`-flagged — and both `DateFormat` and
  // `TimeOfDay.fromDateTime` read that DateTime's own fields. Formatting it
  // unconverted would print the UTC wall clock in the header while the
  // timeline rows beneath it print the local one.
  final local = start.toLocal();
  final last = end?.toLocal();
  if (last != null && _isLaterDay(local, last)) {
    return eventDaysLabel(local, last, locale: locale);
  }
  // The clock half goes through [formatTime] so it follows the device's
  // 24-hour setting, which a single combined `HH:mm` pattern could never do.
  final day = local.year == now?.year ? 'EEE, d MMM' : 'EEE, d MMM yyyy';
  return '${DateFormat(day, locale).format(local)}'
      ' · ${formatTime(local)}';
}

/// A glanceable, locale-formatted date for an event card: `12 May` when the
/// event falls in the current year, otherwise `MMM yyyy` (e.g. `Aug 2025`).
/// Absolute (not relative) so it needs no plural localization while staying
/// correct in every locale via [DateFormat].
String eventDateLabel(DateTime date, DateTime now, {String? locale}) {
  if (date.year == now.year) {
    return DateFormat('d MMM', locale).format(date);
  }
  return DateFormat('MMM yyyy', locale).format(date);
}

/// Maps a resolved [JournalEvent] to the presentational [EventCardData] the
/// overview/detail surfaces render. Derived/linked data (cover image, category
/// styling, date label) is injected so this stays pure and testable; the note
/// text doubles as a one-line summary when present.
EventCardData eventCardDataFromEvent(
  JournalEvent event, {
  required String dateLabel,
  required Color categoryColor,
  required String fallbackTitle,
  String? categoryName,
  ImageProvider? coverImage,
  String? soonLabel,
  int photoCount = 0,
  int taskCount = 0,
}) {
  final title = event.data.title.trim();
  final note = event.entryText?.plainText.trim();
  return EventCardData(
    id: event.meta.id,
    title: title.isEmpty ? fallbackTitle : title,
    dateLabel: dateLabel,
    soonLabel: soonLabel,
    sortDate: event.meta.dateFrom.toLocal(),
    status: event.data.status,
    stars: event.data.stars,
    categoryName: categoryName,
    categoryColor: categoryColor,
    coverImage: coverImage,
    coverCropX: event.data.coverArtCropX,
    summary: (note != null && note.isNotEmpty) ? note : null,
    photoCount: photoCount,
    taskCount: taskCount,
    languageCode: event.data.languageCode,
    novelty: event.data.novelty,
  );
}

/// Pure logic that turns a flat list of resolved [EventCardData] into the
/// overview's time-ordered sections: an **Upcoming** section (events
/// still ahead of [now]) followed by past events grouped by calendar year,
/// newest year first and newest event first within a year.
///
/// Label text is injected so this stays locale-agnostic and trivially testable:
/// [upcomingTitle] for the first section and [yearTitle] for each year
/// bucket (the provider can render the current year as "Earlier in {year}").
///
/// An event counts as upcoming when its [EventCardData.sortDate] is after [now],
/// or — when it has no date — when its status is upcoming
/// ([EventCardData.isUpcoming]). Undated, non-upcoming events fall into a final
/// "undated" bucket whose title is built with [yearTitle]`(null-year)` via
/// [undatedTitle].
List<EventSection> groupEventsIntoSections(
  List<EventCardData> cards, {
  required DateTime now,
  required String upcomingTitle,
  required String Function(int year) yearTitle,
  String? undatedTitle,
}) {
  final upcoming = <EventCardData>[];
  final byYear = <int, List<EventCardData>>{};
  final undated = <EventCardData>[];

  for (final card in cards) {
    final date = card.sortDate;
    if (date != null && date.isAfter(now)) {
      upcoming.add(card);
    } else if (date != null) {
      byYear.putIfAbsent(date.year, () => <EventCardData>[]).add(card);
    } else if (card.isUpcoming) {
      upcoming.add(card);
    } else {
      undated.add(card);
    }
  }

  // Soonest-first for upcoming; an undated upcoming sorts last.
  upcoming.sort((a, b) {
    final ad = a.sortDate;
    final bd = b.sortDate;
    if (ad == null && bd == null) return 0;
    if (ad == null) return 1;
    if (bd == null) return -1;
    return ad.compareTo(bd);
  });

  final sections = <EventSection>[];
  if (upcoming.isNotEmpty) {
    sections.add(
      EventSection(
        title: upcomingTitle,
        upcoming: true,
        events: upcoming,
      ),
    );
  }

  final years = byYear.keys.toList()..sort((a, b) => b.compareTo(a));
  for (final year in years) {
    final events = byYear[year]!
      ..sort((a, b) => b.sortDate!.compareTo(a.sortDate!));
    sections.add(
      EventSection(
        title: yearTitle(year),
        events: events,
      ),
    );
  }

  if (undated.isNotEmpty && undatedTitle != null) {
    sections.add(EventSection(title: undatedTitle, events: undated));
  }

  return sections;
}
