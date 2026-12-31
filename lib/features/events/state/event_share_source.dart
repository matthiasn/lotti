import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/state/event_view_mapping.dart';
import 'package:lotti/logic/event_cover.dart';

/// Everything of an [event] that its page shows and that can be shared.
///
/// [said] answers what a recording says, [captionOf] what is on a photo, and [reportText] is what the [report]
/// says now.
EventShareSource eventShareSourceOf({
  required JournalEvent event,
  required List<JournalEntity> linked,
  required List<RelationshipEntry> people,
  required TaskDocumentEntry? report,
  required String? reportText,
  required String fallbackTitle,
  required String locale,
  required String Function(DateTime time) formatTime,
  required String Function(JournalImage photo) photoPath,
  required String? Function(JournalAudio recording) said,
  required String? Function(JournalImage photo) captionOf,
  Map<String, DateTime> linkedAt = const {},
}) {
  final photos = linked.whereType<JournalImage>();
  final chosen = event.data.coverArtId;
  final hasChosen = photos.any((photo) => photo.meta.id == chosen);
  final start = event.meta.dateFrom.toLocal();
  final title = event.data.title.trim();
  final words = eventShareReport(reportText);
  return EventShareSource(
    title: title.isEmpty ? fallbackTitle : title,
    when: eventDaysLabel(start, event.meta.dateTo.toLocal(), locale: locale),
    stops: eventShareStops(
      event: event,
      linked: linked,
      timeLabel: (at) => eventTimeLabel(
        at,
        eventStart: start,
        locale: locale,
        formatTime: formatTime,
      ),
      photoPath: photoPath,
      said: said,
      captionOf: captionOf,
    ),
    coverId: hasChosen
        ? chosen
        : defaultEventCover(photos, linkedAt: linkedAt)?.meta.id,
    coverCropX: hasChosen ? event.data.coverArtCropX : 0.5,
    report: words,
    isReportTicked:
        report != null &&
        report.data.isClosed &&
        !(report.meta.private ?? false),
    people: people.isEmpty
        ? null
        : people.map((person) => person.data.title).join(', '),
  );
}
