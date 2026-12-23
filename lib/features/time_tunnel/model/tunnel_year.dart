import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';

/// Number of weeks the tunnel shows: the last year, ending with this week.
const int tunnelWeekCount = 52;

/// One year of a life, ready to draw. Immutable, and a pure function of the
/// query results (see `buildTunnelYear`), so the scene can be tested without
/// a database or a widget.
@immutable
class TunnelYear {
  const new({
    required this.now,
    required this.weeks,
    required this.currents,
    required this.moments,
    List<TunnelCurrent>? categories,
    this.daySeconds = const {},
    this.litWeeks,
    this.goal = const TunnelGoal(),
  }) : categories = categories ?? currents;

  /// End of week 0. Week `i` covers the seven days ending `i` weeks before
  /// this instant.
  final DateTime now;

  /// Index 0 is this week, the last index a year ago.
  final List<TunnelWeek> weeks;
  final List<TunnelCurrent> currents;
  final List<TunnelMoment> moments;

  /// What the time of a day went to: all of the year's categories, also while
  /// [currents] is narrowed.
  final List<TunnelCurrent> categories;

  /// The time tracked on each day, by category. Null is time without one.
  final Map<DateTime, Map<String?, int>> daySeconds;

  /// The weeks that hold something of what the year is narrowed to. Null while
  /// it is not.
  final Set<int>? litWeeks;

  /// The goal that lights the scene.
  final TunnelGoal goal;

  /// Weeks back from [now] to [at]; fractional, negative in the future.
  double weeksBack(DateTime at) =>
      now.difference(at).inMicroseconds / Duration.microsecondsPerDay / 7;

  /// The instant [tau] weeks before [now].
  DateTime dateAt(double tau) => now.subtract(
    Duration(microseconds: (tau * 7 * Duration.microsecondsPerDay).round()),
  );

  /// The day [tau] weeks before [now]. [now] itself is already tomorrow, so
  /// the newest day is the one it ends.
  DateTime dayAt(double tau) {
    // Rounding must not put something at midnight on the day before.
    final at = dateAt(tau).add(const Duration(seconds: 1));
    final inside = at.isBefore(now)
        ? at
        : now.subtract(const Duration(microseconds: 1));
    return DateTime(inside.year, inside.month, inside.day);
  }
}

@immutable
class TunnelWeek {
  const new({
    required this.weight,
    required this.unmarkedWeight,
    required this.goalLevel,
    required this.goalValue,
  });

  /// Memory-time weight with the owner's marks applied, 0.18 to 3.6.
  final double weight;

  /// The same weight before any mark. The memory-time scale is taken from
  /// these, so marking a moment stretches its week instead of squeezing every
  /// other one.
  final double unmarkedWeight;

  /// How strong the week was against the scene goal, 0 to 1.
  final double goalLevel;

  /// The plain value for the readout, such as steps a day or times that week.
  /// Null when the week has no reading.
  final double? goalValue;
}

/// A thread is a category. Projects and trips are the streams that branch off
/// it.
enum TunnelCurrentKind { thread, project, trip, person }

/// The line of light of one lasting thing.
@immutable
class TunnelCurrent {
  const new({
    required this.id,
    required this.name,
    required this.kind,
    required this.color,
    required this.home,
    this.intensity = const [],
    this.weekSeconds = const [],
    this.start,
    this.end,
    this.contacts = const [],
    this.joins = const [],
    this.threadId,
    this.branch = Offset.zero,
    this.isFaint = false,
  });

  final String id;
  final String name;
  final TunnelCurrentKind kind;
  final Color color;

  /// Home spot in design units, relative to the scene origin.
  final Offset home;

  /// Threads, projects and trips: light and width per week, 0 to 1, indexed
  /// like [TunnelYear.weeks].
  final List<double> intensity;

  /// Threads, projects and trips: the time tracked per week, in seconds. A
  /// thread counts all the time of its category, on a project or not.
  final List<int> weekSeconds;

  /// Projects and trips: when the thing was alive. Null means open on that
  /// side of the year.
  final DateTime? start;
  final DateTime? end;

  /// People: the dated contacts.
  final List<DateTime> contacts;

  /// People: the spans spent alongside a project or trip.
  final List<TunnelJoin> joins;

  /// Projects and trips: the thread this branches off and merges back into.
  /// Null when its category has none.
  final String? threadId;

  /// Where it runs beside its thread, in design units.
  final Offset branch;

  /// Threads: whether busier ones take the light, so this stays a faint line.
  final bool isFaint;
}

@immutable
class TunnelJoin {
  const new({
    required this.hostId,
    required this.from,
    required this.to,
    this.strength = 1,
  });

  /// The project or trip the person ran alongside.
  final String hostId;
  final DateTime from;
  final DateTime to;

  /// How closely the two currents run, 0 to 1.
  final double strength;
}

/// What the owner said about a memory. A quiet one keeps its time but never
/// comes up by itself: it stays a point of light until it is tapped.
enum TunnelMark { none, mattered, quiet }

/// The light of a moment the owner has not rated.
const double tunnelUnratedGlow = 0.7;

/// A person, project or category a memory is about, which the tunnel can be
/// narrowed to.
typedef TunnelAbout = ({TunnelFilter filter, String name, Color color});

/// One thing worth remembering: an event, the summary of a finished project
/// or trip, or something the owner said.
@immutable
class TunnelMoment {
  const new({
    required this.id,
    required this.at,
    required this.title,
    required this.cue,
    required this.weight,
    this.currentId,
    this.body,
    this.isSummary = false,
    this.summaryKind,
    this.span,
    this.color,
    this.photoPath,
    this.glow = tunnelUnratedGlow,
    this.edge = 0,
    this.mark = TunnelMark.none,
    this.checkIn,
    this.isLight = false,
    this.leadsWeek = false,
    this.about = const [],
  });

  final String id;
  final DateTime at;

  /// The current the moment hangs on. Null floats free.
  final String? currentId;
  final String title;

  /// One line, shown on the card face.
  final String cue;

  /// Full text, shown on the opened card.
  final String? body;
  final bool isSummary;

  /// Summaries only: whether a project or a trip ended here, and how long
  /// it ran, which the card face says instead of a date. For a person it is
  /// how things are with them now, at the near end of the year with them.
  final TunnelCurrentKind? summaryKind;
  final Duration? span;

  /// The colour of a moment that hangs on no current. Null takes the
  /// scene's neutral light.
  final Color? color;

  /// The event's cover photo on this device. Null without one.
  final String? photoPath;

  /// The room it gives its week before the owner's mark, 0.2 to 1: how new
  /// it was.
  final double weight;

  /// How bright it is far away, 0.5 to 1: how much the owner liked it.
  final double glow;

  /// What puts it before or after its equals where only one can show.
  final double edge;
  final TunnelMark mark;

  /// What the owner said, when this is a check-in.
  final TunnelCheckIn? checkIn;

  /// Whether a check-in stays a point of light until it is tapped: its week
  /// already has two with words, or the talk was a hard one.
  final bool isLight;

  /// Whether this is the check-in of its week that has a place before the
  /// events do.
  final bool leadsWeek;

  /// Who and what it is about.
  final List<TunnelAbout> about;

  bool get isPerson => summaryKind == TunnelCurrentKind.person;

  /// Whether a mark can sit on it.
  bool get canMark => checkIn?.canMark ?? !isPerson;

  bool get isQuiet => mark == TunnelMark.quiet;

  /// Whether it never becomes a card by itself.
  bool get staysLight => isQuiet || isLight;

  /// An event is what a ride stops at and what grows into the frame.
  bool get isEvent => !isSummary && checkIn == null;
}
