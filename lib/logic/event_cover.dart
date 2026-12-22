import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';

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

/// When [link] was made, to the fraction of a second: the serialized
/// `EntryLink` the detail page reads too, so the two order a cover alike —
/// the `created_at` column keeps whole seconds only. A row whose payload
/// does not parse falls back to that column; null without either, so the
/// photo's own `createdAt` stands in ([defaultEventCover]).
DateTime? entryLinkedAt(LinkedDbEntry link) {
  try {
    return entryLinkFromLinkedDbEntry(link).createdAt;
  } on Object {
    return link.createdAt;
  }
}
