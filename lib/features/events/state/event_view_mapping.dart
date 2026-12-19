import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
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
    final JournalAudio audio => EventTimelineEntry(
      timeLabel: timeLabel,
      kind: EventTimelineKind.audio,
      entryId: audio.meta.id,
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

/// Maps a person whose timeline holds the event to the [EventPerson] its
/// people row shows.
EventPerson eventPersonFor(RelationshipEntry person) => EventPerson(
  id: person.meta.id,
  name: person.data.title,
  avatarImageId: person.data.avatarImageId,
  avatarCrop: person.data.avatarCrop,
);

/// The cover an event shows while the user has not chosen one: the photo
/// linked to it first, or null without photos.
///
/// [linkedAt] maps a photo's id to when it was linked to *this* event (its
/// link's `createdAt`); a photo without an entry falls back to its own
/// `createdAt`, and the id breaks a tie. The link, not the photo, is what
/// counts: a camera-roll photo Lotti imported once before reuses that older
/// entry, so its own `createdAt` can predate the cover the event shows.
///
/// Never the newest: a photo pasted or picked from the camera roll later
/// must not replace the cover the event already shows. Not the earliest
/// capture either, since a camera-roll photo can carry an older capture date
/// than the cover already showing. Only the user's pick (`coverArtId`)
/// changes it.
JournalImage? defaultEventCover(
  Iterable<JournalImage> images, {
  Map<String, DateTime> linkedAt = const {},
}) {
  DateTime added(JournalImage image) =>
      linkedAt[image.meta.id] ?? image.meta.createdAt;
  JournalImage? first;
  for (final image in images) {
    if (first == null) {
      first = image;
      continue;
    }
    final byTime = added(image).compareTo(added(first));
    if (byTime < 0 ||
        (byTime == 0 && image.meta.id.compareTo(first.meta.id) < 0)) {
      first = image;
    }
  }
  return first;
}

/// When each entry was first linked from an event, by the linked id, from
/// the event's `(toId, createdAt)` link pairs — the `linkedAt` that orders
/// [defaultEventCover]. An entry linked twice counts from its earliest link.
Map<String, DateTime> earliestLinkTimes(
  Iterable<(String toId, DateTime createdAt)> links,
) {
  final linkedAt = <String, DateTime>{};
  for (final (toId, createdAt) in links) {
    final earlier = linkedAt[toId];
    if (earlier == null || createdAt.isBefore(earlier)) {
      linkedAt[toId] = createdAt;
    }
  }
  return linkedAt;
}

/// Builds the full [EventDetailData] for the detail page from a resolved event
/// and its outgoing linked entries. Pure: the documents-directory-dependent
/// image resolution is injected via [imageProviderFor].
///
/// - **Cover**: the linked image whose id matches the event's `coverArtId`
///   (the chosen cover — that photo's [EventPhoto.isCover]), else
///   [defaultEventCover] (ordered by [linkedAt]) as an unmarked default,
///   else none.
/// - **Timeline**: linked photos/notes/audio, oldest first; a photo captioned
///   by [imageSummaryFor] when it answers, else by its note; a voice memo
///   summarized by [audioSummaryFor] when it answers.
/// - **Tasks**: linked tasks.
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
      timeLabel: formatTime(entity.meta.dateFrom.toLocal()),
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

  // One local instant for both halves of the header. `dateFrom` round-trips
  // through `toIso8601String()`/`DateTime.parse`, so an entity synced from a
  // device that stored UTC comes back `isUtc`-flagged — and both `DateFormat`
  // and `TimeOfDay.fromDateTime` read that DateTime's own fields. Formatting
  // it unconverted would print the UTC wall clock in the header while the
  // timeline rows directly beneath it print the local one.
  final eventStart = event.meta.dateFrom.toLocal();

  return EventDetailData(
    card: card,
    // Date and clock are formatted separately: the clock half has to go
    // through [formatTime] so it follows the device's 24-hour setting, which
    // a single combined `HH:mm` pattern could never do.
    whenLabel:
        '${DateFormat('EEE, d MMM yyyy', locale).format(eventStart)}'
        ' · ${formatTime(eventStart)}',
    summary: summary,
    timeline: timeline,
    tasks: tasks,
    photos: photos,
  );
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
  int photoCount = 0,
  int taskCount = 0,
}) {
  final title = event.data.title.trim();
  final note = event.entryText?.plainText.trim();
  return EventCardData(
    id: event.meta.id,
    title: title.isEmpty ? fallbackTitle : title,
    dateLabel: dateLabel,
    sortDate: event.meta.dateFrom,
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
  );
}

/// Pure logic that turns a flat list of resolved [EventCardData] into the
/// overview's time-ordered sections: a featured **Upcoming** section (events
/// still ahead of [now]) followed by past events grouped by calendar year,
/// newest year first and newest event first within a year.
///
/// Label text is injected so this stays locale-agnostic and trivially testable:
/// [upcomingTitle] for the featured section and [yearTitle] for each year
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
      EventSection(title: upcomingTitle, featured: true, events: upcoming),
    );
  }

  final years = byYear.keys.toList()..sort((a, b) => b.compareTo(a));
  for (final year in years) {
    final events = byYear[year]!
      ..sort((a, b) => b.sortDate!.compareTo(a.sortDate!));
    sections.add(EventSection(title: yearTitle(year), events: events));
  }

  if (undated.isNotEmpty && undatedTitle != null) {
    sections.add(EventSection(title: undatedTitle, events: undated));
  }

  return sections;
}
