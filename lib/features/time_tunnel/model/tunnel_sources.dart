import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// When the first entry was made, and the calendar years that hold any, the
/// newest first.
typedef TunnelLife = ({DateTime? first, List<int> years});

/// All there is about one event, each at its own date; see `TunnelAroundReader`.
typedef TunnelAround = ({
  String eventId,
  String title,
  List<TunnelCheckInSource> sources,
});

/// A category, with all the time tracked in it.
@immutable
class TunnelCategorySource {
  const new({
    required this.id,
    required this.name,
    required this.color,
    required this.place,
    this.weekSeconds = const [],
  });

  final String id;
  final String name;
  final Color color;

  /// Its stored place around the path; see `tunnelThreadHome`.
  final int place;

  /// Time recorded per week, on a project or not.
  final List<int> weekSeconds;
}

/// A project or trip as the database holds it.
@immutable
class TunnelProjectSource {
  const new({
    required this.id,
    required this.title,
    required this.color,
    required this.createdAt,
    required this.weekSeconds,
    this.firstEventAt,
    this.isTrip = false,
    this.categoryId,
    this.endedAt,
    this.completed = false,
    this.oneLiner,
    this.summary,
  });

  final String id;
  final String title;
  final Color color;
  final bool isTrip;
  final String? categoryId;
  final DateTime createdAt;

  /// When the first event that is linked with it took place, in any year.
  final DateTime? firstEventAt;

  /// Where it begins: one added afterwards, with its first event.
  DateTime get start => switch (firstEventAt) {
    final first? when first.isBefore(createdAt) => first,
    _ => createdAt,
  };

  /// When the project was completed or archived. Null while it is open.
  final DateTime? endedAt;

  /// Whether it ended by being completed; only then does it get a summary.
  final bool completed;

  /// Time recorded per week, indexed like [TunnelYear.weeks].
  final List<int> weekSeconds;
  final String? oneLiner;
  final String? summary;
}

/// A person from relationship tracking, with their dated check-ins.
@immutable
class TunnelPersonSource {
  const new({
    required this.id,
    required this.name,
    required this.color,
    this.checkIns = const [],
    this.oneLiner,
    this.summary,
  });

  final String id;
  final String name;
  final Color color;
  final List<DateTime> checkIns;

  /// How things are with them, as their agent keeps it.
  final String? oneLiner;
  final String? summary;
}

/// An event that took place.
@immutable
class TunnelEventSource {
  const new({
    required this.id,
    required this.at,
    required this.title,
    this.projectId,
    this.categoryId,
    this.personIds = const [],
    this.oneLiner,
    this.summary,
    this.mediaCount = 0,
    this.stars = 0,
    this.novelty,
    this.intensity,
    this.color,
    this.photoPath,
    this.awaitedPhoto,
    this.places = const [],
    this.report,
    this.isSummaryByAgent = false,
    this.hasAround = false,
    this.until,
    this.postPlaces,
  });

  final String id;
  final DateTime at;

  /// When it ended, where that is known.
  final DateTime? until;

  /// Where the imported posts in it were posted from, as far as they say. Null
  /// when there are none in it.
  final List<Geolocation>? postPlaces;
  final String title;

  /// The colour of the event's category, for when it hangs on no current.
  final Color? color;

  /// The project the event is linked with, or else the one a task of it is in.
  final String? projectId;
  final String? categoryId;
  final List<String> personIds;
  final String? oneLiner;
  final String? summary;

  /// Recordings and photos linked to the event.
  final int mediaCount;

  /// The owner's own rating, 1 to 5. 0 without one.
  final double stars;

  /// How new it was, in the owner's word.
  final EventNovelty? novelty;

  /// How strongly the owner felt it, in their word.
  final EventIntensity? intensity;

  /// Its report, once the owner has closed it.
  final TunnelReport? report;

  /// Whether [summary] is the agent's and not the owner's own words.
  final bool isSummaryByAgent;

  /// Whether there is anything around it to go to: a report, a recording, a note, a
  /// photo or a post.
  final bool hasAround;

  /// The event's cover photo on this device.
  final String? photoPath;

  /// The cover whose file is not on this device yet, and where it will be.
  final ({String id, String path})? awaitedPhoto;

  /// Where it was, as far as something was recorded there; see `eventPlaces`.
  final List<Geolocation> places;

  /// This event with its awaited cover, which has arrived.
  TunnelEventSource withArrivedPhoto() => TunnelEventSource(
    id: id,
    at: at,
    title: title,
    projectId: projectId,
    categoryId: categoryId,
    personIds: personIds,
    oneLiner: oneLiner,
    summary: summary,
    mediaCount: mediaCount,
    stars: stars,
    novelty: novelty,
    intensity: intensity,
    color: color,
    photoPath: awaitedPhoto?.path ?? photoPath,
    places: places,
    report: report,
    isSummaryByAgent: isSummaryByAgent,
    hasAround: hasAround,
    until: until,
    postPlaces: postPlaces,
  );
}

/// A check-in with a goal, a person or the day.
@immutable
class TunnelCheckInSource {
  const new({
    required this.id,
    required this.at,
    required this.checkIn,
    this.personId,
    this.sentiment,
    this.mark = TunnelMark.none,
    this.staysLight = false,
    this.photoPath,
    this.isPictured = false,
    this.place,
    this.categoryId,
  });

  final String id;

  /// The day it is about, whenever it was said.
  final DateTime at;
  final TunnelCheckIn checkIn;

  /// The photo it is, or the first one of a post, on this device.
  final String? photoPath;

  /// Whether a post has a photo or a video, on this device or not yet.
  final bool isPictured;

  /// The category of a post.
  final String? categoryId;

  /// Where it was recorded, if that was on the day it is about.
  final Geolocation? place;

  /// The person it is about, whose line it sits beside.
  final String? personId;

  /// How the owner said a talk went.
  final CheckInSentiment? sentiment;

  /// The owner's mark as it is stored.
  final TunnelMark mark;

  /// Whether it never shows its words by itself.
  final bool staysLight;

  /// Whether the owner called it a hard one.
  bool get wasHard =>
      sentiment == CheckInSentiment.strained ||
      sentiment == CheckInSentiment.difficult;

  /// This check-in with [highlight] on its recording.
  TunnelCheckInSource withHighlight(AudioHighlight highlight) {
    final recording = checkIn.recording;
    if (recording == null) return this;
    return TunnelCheckInSource(
      id: id,
      at: at,
      checkIn: checkIn.withRecording(
        recording.copyWith(data: recording.data.copyWith(highlight: highlight)),
      ),
      personId: personId,
      sentiment: sentiment,
      mark: mark,
      staysLight: staysLight,
      photoPath: photoPath,
      isPictured: isPictured,
      place: place,
      categoryId: categoryId,
    );
  }
}

/// Everything read from the device for one year.
@immutable
class TunnelSources {
  const new({
    required this.now,
    this.categories = const [],
    this.projects = const [],
    this.people = const [],
    this.events = const [],
    this.checkIns = const [],
    this.goal = const TunnelGoal(),
    this.goalByDay = const {},
    this.daySeconds = const {},
    this.marks = const {},
  });

  /// End of week 0: the start of tomorrow, local time.
  final DateTime now;
  final List<TunnelCategorySource> categories;
  final List<TunnelProjectSource> projects;
  final List<TunnelPersonSource> people;
  final List<TunnelEventSource> events;
  final List<TunnelCheckInSource> checkIns;

  /// The goal that lights the scene.
  final TunnelGoal goal;

  /// Its value on each day that has one.
  final Map<DateTime, num> goalByDay;

  /// The time tracked on each day, by category. Null is time without one.
  final Map<DateTime, Map<String?, int>> daySeconds;

  /// The owner's marks, by the id of the entry they sit on.
  final Map<String, TunnelMark> marks;

  /// These sources with [mark] on the entry [id].
  TunnelSources withMark(String id, TunnelMark mark) =>
      _copy(marks: {...marks, id: mark});

  /// These sources with [highlight] on the recording of the check-in [id].
  TunnelSources withHighlight(String id, AudioHighlight highlight) => _copy(
    checkIns: [
      for (final checkIn in checkIns)
        if (checkIn.id == id) checkIn.withHighlight(highlight) else checkIn,
    ],
  );

  /// These sources with the awaited covers that [hasArrived], or the very same
  /// where none has.
  TunnelSources withArrivedPhotos(
    bool Function(({String id, String path}) photo) hasArrived,
  ) {
    final arrived = {
      for (final event in events)
        if (event.awaitedPhoto case final photo? when hasArrived(photo))
          event.id,
    };
    if (arrived.isEmpty) return this;
    return _copy(
      events: [
        for (final event in events)
          if (arrived.contains(event.id)) event.withArrivedPhoto() else event,
      ],
    );
  }

  /// These sources with only the [wanted] ones of what was imported from social
  /// media.
  TunnelSources withPosts(TunnelPosts wanted) => _copy(
    checkIns: [
      for (final source in checkIns)
        if (!source.checkIn.isPost ||
            switch (wanted) {
              TunnelPosts.all => true,
              TunnelPosts.pictured =>
                source.isPictured ||
                    source.checkIn.kind == TunnelCheckInKind.joined,
              TunnelPosts.none => false,
            })
          source,
    ],
  );

  /// These sources lit by another [goal].
  TunnelSources withGoal(TunnelGoal goal, Map<DateTime, num> byDay) =>
      _copy(goal: goal, goalByDay: byDay);

  TunnelSources _copy({
    List<TunnelEventSource>? events,
    List<TunnelCheckInSource>? checkIns,
    Map<String, TunnelMark>? marks,
    TunnelGoal? goal,
    Map<DateTime, num>? goalByDay,
  }) => TunnelSources(
    now: now,
    categories: categories,
    projects: projects,
    people: people,
    events: events ?? this.events,
    checkIns: checkIns ?? this.checkIns,
    goal: goal ?? this.goal,
    goalByDay: goalByDay ?? this.goalByDay,
    daySeconds: daySeconds,
    marks: marks ?? this.marks,
  );
}
