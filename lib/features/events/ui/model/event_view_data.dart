import 'package:flutter/widgets.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/social_post_data.dart';

/// Presentation-only view models for the Events surfaces.
///
/// These deliberately carry no persistence dependency: a provider resolves a
/// `JournalEvent` plus its linked entries/tasks/cover image into these plain,
/// immutable shapes, and the widgets render them. That keeps the visual layer
/// fully deterministic and trivially testable (and lets screenshot harnesses
/// feed real photos via [ImageProvider] without touching the database).

/// Everything an `EventCard` needs to render one event in the overview, and
/// the essentials the detail hero reuses.
@immutable
class EventCardData {
  const new({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.status,
    required this.stars,
    required this.categoryColor,
    this.sortDate,
    this.categoryName,
    this.coverImage,
    this.coverCropX = 0.5,
    this.summary,
    this.location,
    this.photoCount = 0,
    this.taskCount = 0,
    this.languageCode,
    this.novelty,
  });

  final String id;
  final String title;

  /// Pre-formatted, glanceable date (e.g. `Sat, 12 May` or `in 3 weeks`).
  final String dateLabel;

  /// Underlying instant, used by providers for grouping/sorting only.
  final DateTime? sortDate;

  final EventStatus status;
  final double stars;

  /// How new it was, in the user's word. Null while they have not said.
  final EventNovelty? novelty;

  final String? categoryName;
  final Color categoryColor;

  /// Cover photo. `null` falls back to a category-tinted gradient + glyph.
  final ImageProvider? coverImage;
  final double coverCropX;

  /// One-line AI/manual summary shown beneath the cover.
  final String? summary;
  final String? location;

  final int photoCount;
  final int taskCount;

  /// The language the event's record is kept in (`EventData.languageCode`),
  /// named in the reader's locale where it is shown.
  final String? languageCode;

  /// Whether to ask how it was. That only makes sense once an event has
  /// happened, so a fresh or tentative one is not pushed gold stars.
  bool get canBeRated => status == EventStatus.completed || stars > 0;

  bool get isUpcoming =>
      status == EventStatus.planned || status == EventStatus.tentative;
}

/// A titled group of events in the overview (e.g. `Upcoming`, `2026`).
///
/// A [featured] section renders its events as full-width hero cards (used for
/// Upcoming), so a single item never strands empty grid columns on desktop.
@immutable
class EventSection {
  const new({
    required this.title,
    required this.events,
    this.featured = false,
  });

  final String title;
  final List<EventCardData> events;
  final bool featured;
}

/// One thing narrowing the overview besides the search, shown as a removable
/// chip under the header.
@immutable
class EventsActiveFilter {
  const new({
    required this.label,
    required this.color,
    required this.onRemove,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final VoidCallback onRemove;
}

enum EventTimelineKind { photo, video, note, audio, timeRecording, post }

@immutable
class EventPhoto {
  const new(
    this.image, {
    this.id,
    this.isCover = false,
    this.cropX = 0.5,
    this.filePath,
    this.capturedAt,
    this.fileDate,
  });

  final ImageProvider image;
  final double cropX;

  /// The linked image's entity id — what a "set cover" action reports back.
  /// Null only for fixtures that never drive that action.
  final String? id;

  /// Whether this photo is the event's *chosen* cover (`coverArtId`). False
  /// for every photo while the hero shows the automatic fallback, so the
  /// gallery's "Cover" badge means chosen, never default.
  final bool isCover;

  /// Original file used by the full-screen viewer's download action.
  final String? filePath;

  /// Embedded capture timestamp when the source photo supplied one.
  final DateTime? capturedAt;

  /// Journal/file timestamp used when capture metadata is unavailable.
  final DateTime? fileDate;

  DateTime? get displayDate => capturedAt ?? fileDate;
}

/// One item on an event's vertical timeline of linked entries.
@immutable
class EventTimelineEntry {
  const new({
    required this.timeLabel,
    required this.kind,
    this.entryId,
    this.text,
    this.photos = const [],
    this.durationLabel,
    this.startTimeLabel,
    this.endTimeLabel,
    this.summary,
    this.recording,
    this.video,
    this.post,
  });

  final String timeLabel;
  final EventTimelineKind kind;

  /// Start and end of the span for a [EventTimelineKind.timeRecording] beat,
  /// without the day [timeLabel] can have; null for point-in-time beats.
  final String? startTimeLabel;
  final String? endTimeLabel;

  /// Id of the linked journal entry this beat was built from, so the detail
  /// view can open its source. `null` when the source isn't navigable.
  final String? entryId;

  final String? text;
  final List<EventPhoto> photos;
  final String? durationLabel;

  /// An [EventTimelineKind.audio] beat's one-line summary — the one-liner of
  /// its newest audio summary — shown in place of its transcript until the
  /// reader asks for the whole of it; null when it has none.
  final String? summary;

  /// The recording behind an [EventTimelineKind.audio] beat, whose transcript
  /// corrections the row asks about.
  final JournalAudio? recording;

  /// The video behind an [EventTimelineKind.video] beat.
  final JournalVideo? video;

  /// The imported post behind an [EventTimelineKind.post] beat.
  final SocialPostData? post;
}

/// The project the event belongs to.
typedef EventProject = ({String id, String title});

/// A person the event was with: someone on the People page whose timeline
/// holds the event. Carries what the face and the chip need, nothing more —
/// the page maps it from the relationship entry.
@immutable
class EventPerson {
  const new({
    required this.id,
    required this.name,
    this.avatarImageId,
    this.avatarCrop,
  });

  /// The person's relationship id, which opens their page.
  final String id;
  final String name;
  final String? avatarImageId;
  final AvatarCrop? avatarCrop;
}

/// Everything the detail view renders for one event.
@immutable
class EventDetailData {
  const new({
    required this.card,
    this.whenLabel,
    this.summary,
    this.timeline = const [],
    this.tasks = const [],
    this.photos = const [],
    this.places = const [],
    this.placesDuringEvent = const [],
  });

  final EventCardData card;

  /// Full date/time line for the facts row (e.g. `Sat, 12 May 2026 · 19:30`).
  final String? whenLabel;
  final String? summary;
  final List<EventTimelineEntry> timeline;

  /// The tasks linked to the event, shown as the task page shows its own
  /// linked tasks.
  final List<Task> tasks;

  /// Every linked photo, oldest first — the source for the Photos gallery
  /// (a flat grid, distinct from the narrative [timeline]).
  final List<EventPhoto> photos;

  /// Where every linked entry with a usable location was recorded.
  final List<Geolocation> places;

  /// The [places] recorded between the event's start and end — the only ones
  /// shown unasked when there are any, since a later one can be the user's home.
  final List<Geolocation> placesDuringEvent;
}
