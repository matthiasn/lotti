import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_threads.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// The most projects and trips, and the most people, drawn as currents. The
/// busiest win, so the scene keeps its open dark areas.
const int tunnelMaxProjectCurrents = 10;
const int tunnelMaxPersonCurrents = 6;

/// The most threads at full strength. The rest stay faint lines.
const int tunnelMaxBrightThreads = 8;

/// The most check-ins of one week that show their words. The rest are lights.
const int tunnelCheckInsPerWeek = 2;

/// The level a week takes when the scene goal has no reading for it.
const double tunnelNeutralGoalLevel = 0.5;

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
  });

  final String id;
  final String name;
  final Color color;
  final List<DateTime> checkIns;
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
    this.color,
    this.photoPath,
  });

  final String id;
  final DateTime at;
  final String title;

  /// The colour of the event's category, for when it hangs on no current.
  final Color? color;

  /// The project one of the event's tasks belongs to.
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

  /// The event's cover photo on this device.
  final String? photoPath;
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
  });

  final String id;

  /// The day it is about, whenever it was said.
  final DateTime at;
  final TunnelCheckIn checkIn;

  /// The person it is about, whose line it sits beside.
  final String? personId;

  /// How the owner said a talk went.
  final CheckInSentiment? sentiment;

  /// The owner's mark as it is stored.
  final TunnelMark mark;

  /// Whether it never shows its words by itself.
  final bool staysLight;

  bool get _wasHard =>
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

  /// These sources lit by another [goal].
  TunnelSources withGoal(TunnelGoal goal, Map<DateTime, num> byDay) =>
      _copy(goal: goal, goalByDay: byDay);

  TunnelSources _copy({
    List<TunnelCheckInSource>? checkIns,
    Map<String, TunnelMark>? marks,
    TunnelGoal? goal,
    Map<DateTime, num>? goalByDay,
  }) => TunnelSources(
    now: now,
    categories: categories,
    projects: projects,
    people: people,
    events: events,
    checkIns: checkIns ?? this.checkIns,
    goal: goal ?? this.goal,
    goalByDay: goalByDay ?? this.goalByDay,
    daySeconds: daySeconds,
    marks: marks ?? this.marks,
  );
}

/// Time recorded per week for the year ending at [now]: each span is split
/// over the weeks it touches. Index 0 is the week ending at [now].
List<int> tunnelWeekSeconds(
  Iterable<({DateTime from, DateTime to})> spans,
  DateTime now, {
  int weekCount = tunnelWeekCount,
}) {
  final seconds = List<int>.filled(weekCount, 0);
  final yearStart = now.subtract(Duration(days: 7 * weekCount));
  for (final span in spans) {
    var from = span.from.isBefore(yearStart) ? yearStart : span.from;
    final to = span.to.isAfter(now) ? now : span.to;
    while (from.isBefore(to)) {
      // A piece that starts exactly on a week boundary runs into the newer
      // week.
      final week =
          (now.difference(from).inMicroseconds - 1) ~/
          (7 * Duration.microsecondsPerDay);
      final index = math.min(weekCount - 1, week);
      final weekEnd = now.subtract(Duration(days: 7 * index));
      final end = to.isBefore(weekEnd) ? to : weekEnd;
      if (!end.isAfter(from)) break;
      seconds[index] += end.difference(from).inSeconds;
      from = end;
    }
  }
  return seconds;
}

/// The room an event gives its week in memory time: how new it was. One the
/// owner has not rated counts as slightly less than a bit different.
double tunnelEventWeight(EventNovelty? novelty) => switch (novelty) {
  EventNovelty.routine => 0.2,
  EventNovelty.different => 0.6,
  EventNovelty.firstTime => 1.0,
  null => 0.5,
};

/// The light of an event: how much the owner liked it, by its [stars].
double tunnelEventGlow(double stars) =>
    stars <= 0 ? tunnelUnratedGlow : 0.5 + 0.5 * stars.clamp(0, 5) / 5;

/// What settles a tie between events that are as new and as liked: people who
/// were there, then recordings and photos.
double tunnelEventEdge({int peopleCount = 0, int mediaCount = 0}) =>
    (peopleCount > 0 ? 0.1 : 0) + 0.03 * mediaCount.clamp(0, 3);

/// Builds the year the tunnel draws. Pure: the same sources give the same
/// year on every device.
///
/// With [filter] only what matches it is in the scene, and memory time counts
/// nothing else. The chart keeps the whole year.
TunnelYear buildTunnelYear(
  TunnelSources sources, {
  int weekCount = tunnelWeekCount,
  TunnelFilter? filter,
}) {
  final now = sources.now;
  final yearStart = now.subtract(Duration(days: 7 * weekCount));
  double weeksBack(DateTime at) =>
      now.difference(at).inMicroseconds / Duration.microsecondsPerDay / 7;
  bool inYear(DateTime at) => !at.isBefore(yearStart) && at.isBefore(now);

  final events = [
    for (final event in sources.events)
      if (inYear(event.at)) event,
  ]..sort((a, b) => a.at.compareTo(b.at));

  // ── Which project or trip each event hangs on ─────────────────────────
  final projectById = {for (final p in sources.projects) p.id: p};
  final eventProject = <String, String>{};
  for (final event in events) {
    final linked = event.projectId;
    if (linked != null && projectById.containsKey(linked)) {
      eventProject[event.id] = linked;
      continue;
    }
    // An event filed under a trip's category while that trip is open is
    // part of the trip; the trip created last wins.
    TunnelProjectSource? trip;
    for (final project in sources.projects) {
      if (!project.isTrip || project.categoryId == null) continue;
      if (project.categoryId != event.categoryId) continue;
      if (project.createdAt.isAfter(event.at)) continue;
      final ended = project.endedAt;
      if (ended != null && ended.isBefore(event.at)) continue;
      if (trip == null || project.createdAt.isAfter(trip.createdAt)) {
        trip = project;
      }
    }
    if (trip != null) eventProject[event.id] = trip.id;
  }

  final matching = _matching(sources, events, eventProject, filter);
  events.retainWhere(matching.events.contains);

  // A trip is under way from its first event to its last.
  final tripSpans = <String, ({DateTime from, DateTime to})>{};
  for (final event in events) {
    final project = projectById[eventProject[event.id]];
    if (project == null || !project.isTrip) continue;
    final span = tripSpans[project.id];
    tripSpans[project.id] = span == null
        ? (from: event.at, to: event.at)
        : (from: span.from, to: event.at);
  }
  bool tripUnderWay(String id, int week) {
    final span = tripSpans[id];
    if (span == null) return false;
    return weeksBack(span.to) < week + 1 && weeksBack(span.from) >= week;
  }

  // ── Projects and trips ────────────────────────────────────────────────
  final summaries = {
    for (final project in matching.projects)
      if (project.completed &&
          project.endedAt != null &&
          inYear(project.endedAt!))
        project.id,
  };
  int total(TunnelProjectSource p) => p.weekSeconds.fold(0, (a, b) => a + b);
  final shown =
      [
        for (final project in matching.projects)
          if (total(project) > 0 ||
              summaries.contains(project.id) ||
              tripSpans.containsKey(project.id))
            project,
      ]..sort((a, b) {
        final byTime = total(b).compareTo(total(a));
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
  final projects = shown.take(tunnelMaxProjectCurrents).toList();
  final shownProjectIds = {for (final p in projects) p.id};

  // ── People: check-ins and shared events are contact ───────────────────
  final contacts = <String, List<DateTime>>{};
  final shared = <String, Map<String, List<DateTime>>>{};
  for (final person in matching.people) {
    contacts[person.id] = [
      for (final at in person.checkIns)
        if (inYear(at)) at,
    ];
  }
  for (final event in events) {
    final host = eventProject[event.id];
    for (final personId in event.personIds) {
      final list = contacts[personId];
      if (list == null) continue;
      list.add(event.at);
      if (host != null && shownProjectIds.contains(host)) {
        shared
            .putIfAbsent(personId, () => {})
            .putIfAbsent(host, () => [])
            .add(event.at);
      }
    }
  }
  final people =
      [
        for (final person in matching.people)
          if (contacts[person.id]!.isNotEmpty) person,
      ]..sort((a, b) {
        final byContact = contacts[b.id]!.length.compareTo(
          contacts[a.id]!.length,
        );
        return byContact != 0 ? byContact : a.id.compareTo(b.id);
      });
  final shownPeople = people.take(tunnelMaxPersonCurrents).toList();
  final shownPersonIds = {for (final p in shownPeople) p.id};

  // ── Threads: every category that held something this year ─────────────
  final usedCategories = {
    for (final project in projects) project.categoryId,
    for (final event in events) event.categoryId,
  };
  final threads = _threads(matching.categories, usedCategories);

  // ── Currents ──────────────────────────────────────────────────────────
  final homes = _TunnelHomes();
  final currents = <TunnelCurrent>[...threads.values];
  final byStart = [...projects]
    ..sort((a, b) {
      final byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  for (final project in byStart) {
    final busiest = project.weekSeconds.fold(0, math.max);
    final kind = project.isTrip
        ? TunnelCurrentKind.trip
        : TunnelCurrentKind.project;
    final start = project.createdAt.isBefore(yearStart)
        ? null
        : project.createdAt;
    final near = project.endedAt == null
        ? double.negativeInfinity
        : weeksBack(project.endedAt!);
    final far = start == null ? double.infinity : weeksBack(start);
    final thread = threads[project.categoryId];
    final home = thread == null
        ? homes.assign(project.id, kind, near: near, far: far)
        : homes.beside(thread.home, project.id, near: near, far: far);
    currents.add(
      TunnelCurrent(
        id: project.id,
        name: project.title,
        kind: kind,
        color: project.color,
        start: start,
        end: project.endedAt,
        home: home,
        threadId: thread?.id,
        branch: thread == null ? Offset.zero : home - thread.home,
        weekSeconds: project.weekSeconds,
        intensity: [
          for (var week = 0; week < weekCount; week++)
            if (tripUnderWay(project.id, week))
              1.0
            else if (busiest > 0 && week < project.weekSeconds.length)
              project.weekSeconds[week] / busiest
            else
              0.0,
        ],
      ),
    );
  }
  for (final person in shownPeople) {
    final hosts = shared[person.id] ?? const <String, List<DateTime>>{};
    currents.add(
      TunnelCurrent(
        id: person.id,
        name: person.name,
        kind: TunnelCurrentKind.person,
        color: person.color,
        home: homes.assign(
          person.id,
          TunnelCurrentKind.person,
          near: double.negativeInfinity,
          far: double.infinity,
        ),
        contacts: contacts[person.id]!..sort(),
        joins: [
          for (final host in hosts.entries)
            _join(host.key, host.value, tripSpans[host.key]),
        ],
      ),
    );
  }

  // ── Moments ───────────────────────────────────────────────────────────
  final moments = <TunnelMoment>[];
  for (final event in events) {
    final host = eventProject[event.id];
    String? currentId;
    if (host != null && shownProjectIds.contains(host)) {
      currentId = host;
    } else if (threads.containsKey(event.categoryId)) {
      currentId = event.categoryId;
    } else {
      for (final personId in event.personIds) {
        if (shownPersonIds.contains(personId)) {
          currentId = personId;
          break;
        }
      }
    }
    moments.add(
      TunnelMoment(
        id: event.id,
        at: event.at,
        currentId: currentId,
        title: event.title,
        cue: event.oneLiner ?? '',
        body: event.summary,
        weight: tunnelEventWeight(event.novelty),
        glow: tunnelEventGlow(event.stars),
        edge: tunnelEventEdge(
          peopleCount: event.personIds.length,
          mediaCount: event.mediaCount,
        ),
        color: event.color,
        photoPath: event.photoPath,
        mark: sources.marks[event.id] ?? TunnelMark.none,
      ),
    );
  }
  final busiestProject = projects.fold(0, (a, p) => math.max(a, total(p)));
  for (final project in projects) {
    if (!summaries.contains(project.id)) continue;
    final start = project.createdAt;
    moments.add(
      TunnelMoment(
        id: project.id,
        at: project.endedAt!,
        currentId: project.id,
        title: project.title,
        cue: project.oneLiner ?? '',
        body: project.summary,
        isSummary: true,
        summaryKind: project.isTrip
            ? TunnelCurrentKind.trip
            : TunnelCurrentKind.project,
        span: project.endedAt!.difference(start),
        weight: busiestProject == 0
            ? 0.8
            : 0.8 + 0.2 * total(project) / busiestProject,
        // It takes the room, and still lets an event come up before it.
        edge: -0.3,
        mark: sources.marks[project.id] ?? TunnelMark.none,
      ),
    );
  }

  moments.addAll(
    _checkIns(
      [
        for (final checkIn in matching.checkIns)
          if (inYear(checkIn.at)) checkIn,
      ],
      marks: sources.marks,
      eventDays: {for (final event in events) _dayOf(event.at)},
      shownPersonIds: shownPersonIds,
      weekOf: (at) => weeksBack(at).floor(),
      isFiltered: filter != null,
    ),
  );

  // ── Weeks ─────────────────────────────────────────────────────────────
  final goal = _weeklyGoal(
    sources.goalByDay,
    now,
    weekCount,
    sources.goal,
  );
  final weeks = <TunnelWeek>[];
  for (var week = 0; week < weekCount; week++) {
    final inWeek = [
      for (final moment in moments)
        if (weeksBack(moment.at).floor() == week) moment,
    ];
    final trip = tripSpans.keys.any((id) => tripUnderWay(id, week));
    weeks.add(
      TunnelWeek(
        weight: tunnelWeekWeight(
          momentWeights: inWeek.map((m) => m.weight),
          matteredCount: inWeek
              .where((m) => m.mark == TunnelMark.mattered)
              .length,
          tripUnderWay: trip,
        ),
        unmarkedWeight: tunnelWeekWeight(
          momentWeights: inWeek.map((m) => m.weight),
          tripUnderWay: trip,
        ),
        goalLevel: goal.levels[week],
        goalValue: goal.values[week],
      ),
    );
  }

  return TunnelYear(
    now: now,
    weeks: weeks,
    currents: currents,
    moments: moments,
    categories: filter == null
        ? null
        : _threads(sources.categories).values.toList(),
    goal: sources.goal,
    daySeconds: sources.daySeconds,
  );
}

/// The threads of those [categories] that held something this year, tracked
/// time or one of [used], the busiest first.
Map<String, TunnelCurrent> _threads(
  List<TunnelCategorySource> categories, [
  Set<String?> used = const {},
]) {
  int tracked(TunnelCategorySource c) => c.weekSeconds.fold(0, (a, b) => a + b);
  final shown =
      [
        for (final category in categories)
          if (tracked(category) > 0 || used.contains(category.id)) category,
      ]..sort((a, b) {
        final byTime = tracked(b).compareTo(tracked(a));
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
  // One scale for all of them, so threads compare: the busiest week of any.
  final busiestWeek = shown.fold(
    0,
    (most, category) => category.weekSeconds.fold(most, math.max),
  );
  return {
    for (final (rank, category) in shown.indexed)
      category.id: TunnelCurrent(
        id: category.id,
        name: category.name,
        kind: TunnelCurrentKind.thread,
        color: category.color,
        home: tunnelThreadHome(category.place),
        weekSeconds: category.weekSeconds,
        intensity: [
          for (final seconds in category.weekSeconds)
            seconds / math.max(1, busiestWeek),
        ],
        isFaint: rank >= tunnelMaxBrightThreads,
      ),
  };
}

/// What [filter] leaves of [sources]: all of it without one.
({
  Set<TunnelEventSource> events,
  List<TunnelProjectSource> projects,
  List<TunnelPersonSource> people,
  List<TunnelCategorySource> categories,
  List<TunnelCheckInSource> checkIns,
})
_matching(
  TunnelSources sources,
  List<TunnelEventSource> events,
  Map<String, String> eventProject,
  TunnelFilter? filter,
) {
  if (filter == null) {
    return (
      events: events.toSet(),
      projects: sources.projects,
      people: sources.people,
      categories: sources.categories,
      checkIns: sources.checkIns,
    );
  }
  final id = filter.id;
  final categoryOf = {for (final p in sources.projects) p.id: p.categoryId};
  final kept = {
    for (final event in events)
      if (switch (filter.kind) {
        TunnelFilterKind.person => event.personIds.contains(id),
        TunnelFilterKind.project => eventProject[event.id] == id,
        TunnelFilterKind.category =>
          event.categoryId == id || categoryOf[eventProject[event.id]] == id,
      })
        event,
  };
  final hosts = {for (final event in kept) eventProject[event.id]};
  final projects = [
    for (final project in sources.projects)
      if (switch (filter.kind) {
        TunnelFilterKind.person => hosts.contains(project.id),
        TunnelFilterKind.project => project.id == id,
        TunnelFilterKind.category => project.categoryId == id,
      })
        project,
  ];
  // A stream keeps the thread it branches off, and with it its place.
  final threads = {for (final project in projects) project.categoryId};
  final isPerson = filter.kind == TunnelFilterKind.person;
  final companions = {for (final event in kept) ...event.personIds};
  return (
    events: kept,
    projects: projects,
    people: [
      for (final person in sources.people)
        if (isPerson && person.id == id)
          person
        // Who took part in something is lit where they did.
        else if (!isPerson && companions.contains(person.id))
          TunnelPersonSource(
            id: person.id,
            name: person.name,
            color: person.color,
          ),
    ],
    categories: [
      for (final category in sources.categories)
        if (category.id == id || threads.contains(category.id)) category,
    ],
    checkIns: [
      for (final checkIn in sources.checkIns)
        if (isPerson && checkIn.personId == id) checkIn,
    ],
  );
}

DateTime _dayOf(DateTime at) => DateTime(at.year, at.month, at.day);

/// The check-ins as moments. Up to two of each week show their words: those
/// that mattered first, then the owner's own best moments, then those of a
/// day that also held an event, then the newest. A hard talk never does.
///
/// They weigh nothing: the days they tell of have their events for that. Only
/// a mark gives one room. In a filtered year they are what it is about: each
/// has room and shows its words.
List<TunnelMoment> _checkIns(
  List<TunnelCheckInSource> checkIns, {
  required Map<String, TunnelMark> marks,
  required Set<DateTime> eventDays,
  required Set<String> shownPersonIds,
  required int Function(DateTime at) weekOf,
  required bool isFiltered,
}) {
  int rank(TunnelCheckInSource it) =>
      (marks[it.id] == TunnelMark.mattered ? 4 : 0) +
      (it.checkIn.quote != null ? 2 : 0) +
      (eventDays.contains(_dayOf(it.at)) ? 1 : 0);
  final ranked = [...checkIns]
    ..sort((a, b) {
      final byRank = rank(b).compareTo(rank(a));
      if (byRank != 0) return byRank;
      final byDate = b.at.compareTo(a.at);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  final shownInWeek = <int, int>{};
  final moments = <TunnelMoment>[];
  for (final it in ranked) {
    final mark = marks[it.id] ?? TunnelMark.none;
    final isHeldBack = it.checkIn.words == null || it._wasHard || it.staysLight;
    final week = weekOf(it.at);
    // Its place among those of its week that show their words.
    final place = isHeldBack || mark == TunnelMark.quiet
        ? null
        : shownInWeek[week] ?? 0;
    if (place != null) shownInWeek[week] = place + 1;
    moments.add(
      TunnelMoment(
        id: it.id,
        at: it.at,
        currentId: shownPersonIds.contains(it.personId) ? it.personId : null,
        // The words of a hard talk show nowhere before it is tapped.
        title: (it._wasHard ? null : it.checkIn.words) ?? it.checkIn.name,
        cue: '',
        weight: isFiltered ? tunnelEventWeight(null) : 0,
        mark: mark,
        checkIn: it.checkIn,
        isLight:
            isHeldBack || !isFiltered && (place ?? 0) >= tunnelCheckInsPerWeek,
        leadsWeek: place == 0,
      ),
    );
  }
  return moments;
}

/// The span a person runs alongside a host: from the first shared event to
/// the last, or the whole trip when the host is one.
TunnelJoin _join(
  String hostId,
  List<DateTime> sharedEvents,
  ({DateTime from, DateTime to})? trip,
) {
  var from = sharedEvents.first;
  var to = sharedEvents.first;
  for (final at in sharedEvents) {
    if (at.isBefore(from)) from = at;
    if (at.isAfter(to)) to = at;
  }
  return TunnelJoin(
    hostId: hostId,
    from: trip?.from ?? from,
    to: trip?.to ?? to,
  );
}

/// Weekly average a day of the scene goal, without today, which is not over,
/// and its level against a strong week, the 90th percentile of the year. Where
/// less is more, the level is how far a week stays below the year's highest
/// weeks, on the way to its lowest. What is counted by the week has its real
/// count as the value instead, with today's.
({List<double> levels, List<double?> values}) _weeklyGoal(
  Map<DateTime, num> byDay,
  DateTime now,
  int weekCount,
  TunnelGoal goal,
) {
  final sums = List<double>.filled(weekCount, 0);
  final days = List<int>.filled(weekCount, 0);
  final counts = List<double?>.filled(weekCount, null);
  for (final entry in byDay.entries) {
    final day = entry.key;
    // Noon of the calendar day, so a day never straddles two weeks.
    final noon = DateTime(day.year, day.month, day.day, 12);
    final week =
        (now.difference(noon).inMicroseconds /
                (7 * Duration.microsecondsPerDay))
            .floor();
    if (week < 0 || week >= weekCount) continue;
    counts[week] = (counts[week] ?? 0) + entry.value;
    // [now] is the start of tomorrow, so this is today.
    if (now.difference(noon).inHours < 24) continue;
    sums[week] += entry.value;
    days[week]++;
  }
  final values = List<double?>.generate(
    weekCount,
    (week) => days[week] == 0 ? null : sums[week] / days[week],
  );
  final shown = goal.unit == TunnelGoalUnit.timesAWeek ? counts : values;
  final known = values.whereType<double>().toList()..sort();
  if (known.isEmpty || (known.last <= 0 && !goal.lessIsMore)) {
    return (
      levels: List.filled(weekCount, tunnelNeutralGoalLevel),
      values: shown,
    );
  }
  if (goal.lessIsMore) {
    final low = known[((known.length - 1) * 0.1).round()];
    final high = known[((known.length - 1) * 0.9).round()];
    return (
      levels: [
        for (final value in values)
          if (value == null || high == low)
            tunnelNeutralGoalLevel
          else
            ((high - value) / (high - low)).clamp(0.0, 1.0),
      ],
      values: shown,
    );
  }
  final strong = math.max(
    known[((known.length - 1) * 0.9).round()],
    double.minPositive,
  );
  final median = (known[known.length ~/ 2] / strong).clamp(0.0, 1.0);
  return (
    levels: values
        .map((value) => ((value ?? median * strong) / strong).clamp(0.0, 1.0))
        .toList(),
    values: shown,
  );
}

/// Hands out home spots: each derives from the thing's id, inside the region
/// of its kind, and keeps clear of every current alive at the same time.
class _TunnelHomes {
  final List<({Offset spot, double near, double far})> _taken = [];

  static const double _clearance = 46;
  static const double _minRadius = 60;
  static const double _maxRadius = 230;
  static const int _tries = 12;

  /// Loose regions: work above, trips to the left, people lower right.
  static Rect _region(TunnelCurrentKind kind) => switch (kind) {
    // A thread has a stored place and never asks for one here.
    TunnelCurrentKind.thread ||
    TunnelCurrentKind.project => const Rect.fromLTRB(-150, -225, 150, -95),
    TunnelCurrentKind.trip => const Rect.fromLTRB(-150, -70, -45, 175),
    TunnelCurrentKind.person => const Rect.fromLTRB(25, 35, 150, 235),
  };

  Offset assign(
    String id,
    TunnelCurrentKind kind, {
    required double near,
    required double far,
  }) {
    final region = _region(kind);
    var best = Offset.zero;
    var bestGap = -1.0;
    for (var attempt = 0; attempt < _tries; attempt++) {
      final raw = Offset(
        region.left + region.width * tunnelUnit(id, 20 + 2 * attempt),
        region.top + region.height * tunnelUnit(id, 21 + 2 * attempt),
      );
      // No region holds the centre, so the direction is always defined.
      final spot =
          raw / raw.distance * raw.distance.clamp(_minRadius, _maxRadius);
      var gap = double.infinity;
      for (final other in _taken) {
        if (other.near > far || other.far < near) continue;
        gap = math.min(gap, (other.spot - spot).distance);
      }
      if (gap > bestGap) {
        best = spot;
        bestGap = gap;
      }
      if (gap >= _clearance) break;
    }
    _taken.add((spot: best, near: near, far: far));
    return best;
  }

  /// Where a stream may run and still be on a phone.
  static const Rect _frame = Rect.fromLTRB(-165, -240, 165, 240);

  /// A spot 20 to 60 units beside [thread], clear of the other streams.
  Offset beside(
    Offset thread,
    String id, {
    required double near,
    required double far,
  }) {
    // Straight in from the thread, or out where it is close in already, in
    // case no candidate fits.
    final inward = thread.distance - 40 >= _minRadius;
    var best = thread * (1 + (inward ? -40 : 40) / thread.distance);
    var bestGap = double.negativeInfinity;
    for (var attempt = 0; attempt < _tries; attempt++) {
      final angle = 2 * math.pi * tunnelUnit(id, 20 + 2 * attempt);
      final spot =
          thread +
          Offset.fromDirection(
            angle,
            20 + 40 * tunnelUnit(id, 21 + 2 * attempt),
          );
      // Off the screen, or in the way of what is in focus.
      if (!_frame.contains(spot)) continue;
      if (spot.distance < _minRadius || spot.distance > _maxRadius) continue;
      // Clear of the thread as well, or it would hide inside a wide week.
      var gap = (spot - thread).distance;
      for (final other in _taken) {
        if (other.near > far || other.far < near) continue;
        gap = math.min(gap, (other.spot - spot).distance);
      }
      if (gap > bestGap) {
        best = spot;
        bestGap = gap;
      }
    }
    _taken.add((spot: best, near: near, far: far));
    return best;
  }
}
