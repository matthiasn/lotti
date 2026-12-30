import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_matching.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_post_event.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_threads.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/utils/date_utils_extension.dart';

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

/// The room an event gives its week: how new it was. One the
/// owner has not rated counts as slightly less than a bit different. What went
/// deep has more room than how new it was gives it.
double tunnelEventWeight(EventNovelty? novelty, [EventIntensity? intensity]) =>
    switch (novelty) {
      EventNovelty.routine => 0.2,
      EventNovelty.different => 0.6,
      EventNovelty.firstTime => 1.0,
      null => 0.5,
    } +
    switch (intensity) {
      null || EventIntensity.light => 0,
      EventIntensity.clear => 0.2,
      EventIntensity.deep => 0.4,
    };

/// The light of an event: how much the owner liked it, by its [stars].
double tunnelEventGlow(double stars) =>
    stars <= 0 ? tunnelUnratedGlow : 0.5 + 0.5 * stars.clamp(0, 5) / 5;

/// What settles a tie between events that are as new and as liked: people who
/// were there, then recordings and photos.
double tunnelEventEdge({int peopleCount = 0, int mediaCount = 0}) =>
    (peopleCount > 0 ? 0.1 : 0) + 0.03 * mediaCount.clamp(0, 3);

/// Builds one year of the tunnel. Pure: the same sources give the same year on
/// every device.
///
/// With [filter] only what matches it is in the scene, and the depth of a week counts
/// nothing else; [around] is what there is about the event it is narrowed to. The
/// chart keeps the whole year. [alsoWeek] brings back all
/// that happened in that one week. [showQuiet] lets the memories the owner keeps
/// quiet speak.
///
/// [after] is what follows this year, already built. A current keeps the place it
/// has there, and one that shows there shows here while it was alive. Nothing in
/// [after] depends on this year, so what was seen stays as it was.
TunnelYear buildTunnelYear(
  TunnelSources sources, {
  int weekCount = tunnelWeekCount,
  TunnelFilter? filter,
  int? alsoWeek,
  bool showQuiet = false,
  TunnelYear? after,
  List<TunnelCheckInSource> around = const [],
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

  final matching = tunnelMatching(
    sources,
    events,
    eventProject,
    filter,
    around,
  );
  final ownCheckIns = matching.checkIns.toSet();
  bool isAlso(DateTime at) =>
      alsoWeek != null && weeksBack(at).floor() == alsoWeek;
  events.retainWhere(
    (event) => matching.events.contains(event) || isAlso(event.at),
  );

  final withEvents = {
    for (final event in matching.events) ?eventProject[event.id],
  };

  // A trip is under way from its first event to its last.
  final tripSpans = <String, ({DateTime from, DateTime to})>{};
  for (final event in matching.events) {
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
              withEvents.contains(project.id))
            project,
      ]..sort((a, b) {
        final byTime = total(b).compareTo(total(a));
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
  final known = {
    for (final current in after?.currents ?? const <TunnelCurrent>[])
      current.id: current,
  };
  final projects = [
    ...shown.take(tunnelMaxProjectCurrents),
    // A line that has begun further on runs on to where the thing began.
    for (final project
        in shown
            .skip(tunnelMaxProjectCurrents)
            .followedBy(
              sources.projects.where((project) => !shown.contains(project)),
            ))
      if (known.containsKey(project.id) && project.start.isBefore(now)) project,
  ];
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
  final homes = _TunnelHomes.after(known.values, weeksBack);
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
    final ended = project.endedAt;
    // Without a place among those that follow, it leaves with this year.
    final end = after != null && (ended == null || ended.isAfter(now))
        ? now
        : ended;
    final near = end == null ? double.negativeInfinity : weeksBack(end);
    final far = weeksBack(project.start);
    final thread = threads[project.categoryId];
    final home = known.containsKey(project.id)
        ? known[project.id]!.home
        : thread == null
        ? homes.assign(project.id, kind, near: near, far: far)
        : homes.beside(thread.home, project.id, near: near, far: far);
    currents.add(
      TunnelCurrent(
        id: project.id,
        name: project.title,
        kind: kind,
        color: project.color,
        start: project.start,
        end: end,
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
        home:
            known[person.id]?.home ??
            homes.assign(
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
  final personById = {for (final p in sources.people) p.id: p};
  final categoryById = {for (final c in sources.categories) c.id: c};
  List<TunnelAbout> about({
    Iterable<String> personIds = const [],
    String? projectId,
    String? categoryId,
  }) => [
    for (final id in personIds)
      if (personById[id] case final person?)
        (
          filter: TunnelFilter(TunnelFilterKind.person, id),
          name: person.name,
          color: person.color,
        ),
    if (projectById[projectId] case final project?)
      (
        filter: TunnelFilter(TunnelFilterKind.project, project.id),
        name: project.title,
        color: project.color,
      ),
    if (categoryById[categoryId] case final category?)
      (
        filter: TunnelFilter(TunnelFilterKind.category, category.id),
        name: category.name,
        color: category.color,
      ),
  ];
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
        weight: tunnelEventWeight(event.novelty, event.intensity),
        report: event.report,
        isBodyByAgent: event.isSummaryByAgent,
        glow: tunnelEventGlow(event.stars),
        edge: tunnelEventEdge(
          peopleCount: event.personIds.length,
          mediaCount: event.mediaCount,
        ),
        color: event.color,
        photoPath: event.photoPath,
        places: event.places,
        mark: sources.marks[event.id] ?? TunnelMark.none,
        showsQuiet: showQuiet,
        about: [
          if (event.hasAround)
            (
              filter: TunnelFilter(TunnelFilterKind.event, event.id),
              name: event.title,
              color: event.color,
            ),
          ...about(
            personIds: event.personIds,
            projectId: host,
            categoryId: event.categoryId ?? projectById[host]?.categoryId,
          ),
        ],
      ),
    );
  }
  final busiestProject = projects.fold(0, (a, p) => math.max(a, total(p)));
  for (final project in [
    for (final project in projects)
      if (summaries.contains(project.id)) project,
    for (final project in sources.projects)
      if (!matching.projects.contains(project) &&
          project.completed &&
          project.endedAt != null &&
          isAlso(project.endedAt!))
        project,
  ]) {
    final start = project.start;
    moments.add(
      TunnelMoment(
        id: project.id,
        at: project.endedAt!,
        currentId: shownProjectIds.contains(project.id)
            ? project.id
            : threads.containsKey(project.categoryId)
            ? project.categoryId
            : null,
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
        showsQuiet: showQuiet,
        about: about(
          personIds: {
            for (final event in events)
              if (eventProject[event.id] == project.id) ...event.personIds,
          },
          projectId: project.id,
          categoryId: project.categoryId,
        ),
      ),
    );
  }

  moments.addAll(
    _checkIns(
      [
        for (final checkIn in {...matching.checkIns, ...sources.checkIns})
          if (inYear(checkIn.at) &&
              (ownCheckIns.contains(checkIn) || isAlso(checkIn.at)))
            checkIn,
      ],
      hosts: sources.events,
      marks: sources.marks,
      eventDays: {for (final event in events) _dayOf(event.at)},
      shownPersonIds: shownPersonIds,
      weekOf: (at) => weeksBack(at).floor(),
      fills: {
        // A month holds what the whole tunnel does.
        if (filter != null && filter.kind != TunnelFilterKind.month)
          for (final checkIn in ownCheckIns)
            // An event can have a hundred photos, and a category as many posts:
            // two of a week show, as ever.
            if (checkIn.checkIn.kind != TunnelCheckInKind.photo &&
                !checkIn.checkIn.isPost)
              checkIn,
      },
      showQuiet: showQuiet,
      aboutPerson: (id) => about(personIds: [?id]),
    ),
  );
  if (filter?.asMonth case final month?) {
    moments.retainWhere((moment) => moment.at.isInMonthOf(month));
  }
  // How things are with them is at now, not at the end of a year long over.
  if (after == null && filter?.kind == TunnelFilterKind.person) {
    if (personById[filter?.id] case final person?) {
      moments.add(
        TunnelMoment(
          id: person.id,
          at: now.subtract(const Duration(seconds: 1)),
          currentId: shownPersonIds.contains(person.id) ? person.id : null,
          title: person.name,
          cue: person.oneLiner ?? '',
          body: person.summary,
          isSummary: true,
          summaryKind: TunnelCurrentKind.person,
          color: person.color,
          weight: tunnelEventWeight(null),
        ),
      );
    }
  }

  // ── Weeks ─────────────────────────────────────────────────────────────
  final goal = _weeklyGoal(
    sources.goalByDay,
    now,
    weekCount,
    sources.goal,
    withToday: after == null,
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
    isNarrowed: filter != null,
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
        yearLight: [
          if (rank < tunnelMaxBrightThreads) 1 else tunnelFaintThread,
        ],
      ),
  };
}

DateTime _dayOf(DateTime at) => DateTime(at.year, at.month, at.day);

/// The check-ins as moments. Up to two of each week show their words: those
/// that mattered first, then the owner's own best moments, then those of a
/// day that also held an event, then the newest. A hard talk never does. So do
/// two imported posts beside them: the day of joining, then those with a photo.
///
/// They weigh nothing: the days they tell of have their events for that. Only
/// a mark gives one room. Those in [fills] are what a narrowed year is about:
/// each has room and shows its words. A post can go into one of [hosts].
List<TunnelMoment> _checkIns(
  List<TunnelCheckInSource> checkIns, {
  required List<TunnelEventSource> hosts,
  required Map<String, TunnelMark> marks,
  required Set<DateTime> eventDays,
  required Set<String> shownPersonIds,
  required int Function(DateTime at) weekOf,
  required Set<TunnelCheckInSource> fills,
  required bool showQuiet,
  required List<TunnelAbout> Function(String? id) aboutPerson,
}) {
  int rank(TunnelCheckInSource it) =>
      (marks[it.id] == TunnelMark.mattered ? 4 : 0) +
      switch (it.checkIn) {
        TunnelCheckIn(kind: TunnelCheckInKind.joined) => 3,
        TunnelCheckIn(isPost: true) when it.photoPath != null => 2,
        TunnelCheckIn(quote: _?) => 2,
        _ => 0,
      } +
      (eventDays.contains(_dayOf(it.at)) ? 1 : 0);
  final ranked = [...checkIns]
    ..sort((a, b) {
      final byRank = rank(b).compareTo(rank(a));
      if (byRank != 0) return byRank;
      final byDate = b.at.compareTo(a.at);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  final shownInWeek = <(int, {bool isPost}), int>{};
  final moments = <TunnelMoment>[];
  for (final it in ranked) {
    final isFull = fills.contains(it);
    final mark = marks[it.id] ?? TunnelMark.none;
    final isHeldBack =
        (it.checkIn.words == null && it.photoPath == null) ||
        it.wasHard ||
        it.staysLight;
    // Posts take no room from what was said to the app.
    final week = (weekOf(it.at), isPost: it.checkIn.isPost);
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
        title: (it.wasHard ? null : it.checkIn.words) ?? it.checkIn.name,
        cue: '',
        weight: isFull ? tunnelEventWeight(null) : 0,
        mark: mark,
        showsQuiet: showQuiet,
        checkIn: it.checkIn,
        photoPath: it.photoPath,
        places: [?it.place],
        isLight: isHeldBack || !isFull && (place ?? 0) >= tunnelCheckInsPerWeek,
        leadsWeek: place == 0 && !it.checkIn.isPost,
        about: aboutPerson(it.personId),
        fitsInto: tunnelEventForPost(it, hosts),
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

/// Weekly average a day of the scene goal, without today ([withToday]), which is not over,
/// and its level against a strong week, the 90th percentile of the year. Where
/// less is more, the level is how far a week stays below the year's highest
/// weeks, on the way to its lowest. What is counted by the week has its real
/// count as the value instead, with today's.
({List<double> levels, List<double?> values}) _weeklyGoal(
  Map<DateTime, num> byDay,
  DateTime now,
  int weekCount,
  TunnelGoal goal, {
  required bool withToday,
}) {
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
    if (withToday && now.difference(noon).inHours < 24) continue;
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
  /// [currents] have theirs already.
  new after(
    Iterable<TunnelCurrent> currents,
    double Function(DateTime at) weeksBack,
  ) : _taken = [
        for (final current in currents)
          // A thread has a stored place.
          if (current.kind != TunnelCurrentKind.thread)
            (
              spot: current.home,
              near: current.end == null
                  ? double.negativeInfinity
                  : weeksBack(current.end!),
              far: current.start == null
                  ? double.infinity
                  : weeksBack(current.start!),
            ),
      ];

  final List<({Offset spot, double near, double far})> _taken;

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
