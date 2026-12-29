import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';

/// The weeks of one year in the tunnel. It opens with the last 52; those before
/// follow in steps of as many, each read once the traveller comes near.
const int tunnelWeekCount = 52;

/// The years of a life that have been read, ready to draw. Immutable, and a pure
/// function of the query results (see `buildTunnelYears`), so the scene can be
/// tested without a database or a widget.
@immutable
class TunnelYear {
  const new({
    required this.now,
    required this.weeks,
    required this.currents,
    required this.moments,
    List<TunnelCurrent>? categories,
    this.daySeconds = const {},
    this.isNarrowed = false,
    this.goal = const TunnelGoal(),
    int? lifeWeeks,
    this.lifeYears = const [],
    this.firstEntry,
  }) : categories = categories ?? currents,
       lifeWeeks = lifeWeeks ?? weeks.length;

  /// End of week 0. Week `i` covers the seven days ending `i` weeks before
  /// this instant.
  final DateTime now;

  /// Index 0 is this week, the last index the oldest one read so far.
  final List<TunnelWeek> weeks;
  final List<TunnelCurrent> currents;
  final List<TunnelMoment> moments;

  /// What the time of a day went to: all of the year's categories, also while
  /// [currents] is narrowed.
  final List<TunnelCurrent> categories;

  /// The time tracked on each day, by category. Null is time without one.
  final Map<DateTime, Map<String?, int>> daySeconds;

  /// Whether it holds only what belongs to a view.
  final bool isNarrowed;

  /// The goal that lights the scene.
  final TunnelGoal goal;

  /// The weeks back to the first entry, read or not.
  final int lifeWeeks;

  /// The calendar years that hold something, the newest first.
  final List<int> lifeYears;

  /// The day of the first entry of all, which need not be a memory. Null without
  /// one, and where the tunnel ends before it.
  final DateTime? firstEntry;

  /// Whether years are left that have not been read.
  bool get hasOlder => lifeWeeks > weeks.length;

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

  /// The weight of the week with the owner's marks applied, 0.18 to 3.6.
  final double weight;

  /// The same weight before any mark. The scale of a year is taken from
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
    this.yearLight = const [1],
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
  /// side. In a year where busier ones took its place it is not drawn, so it
  /// can end before it did.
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

  /// Threads: how strong it is in each year, the last one first. 1 is full
  /// light, [tunnelFaintThread] a faint line where busier ones take the light,
  /// 0 a year its category has nothing in.
  final List<double> yearLight;
}

/// The light of a thread that others outshine.
const double tunnelFaintThread = 0.25;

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

/// A person, project or category a memory is about, or itself, which the tunnel
/// can be narrowed to.
typedef TunnelAbout = ({TunnelFilter filter, String name, Color? color});

/// The report on an event, and its title and text as the user confirmed them
/// last. The title is empty where it is the event's own.
typedef TunnelReport = ({
  TaskDocumentEntry document,
  String title,
  String text,
});

/// An event something can be added to.
typedef TunnelHost = ({String id, String title});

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
    this.places = const [],
    this.glow = tunnelUnratedGlow,
    this.edge = 0,
    this.mark = TunnelMark.none,
    this.checkIn,
    this.isLight = false,
    this.leadsWeek = false,
    this.about = const [],
    this.showsQuiet = false,
    this.report,
    this.isBodyByAgent = false,
    this.fitsInto,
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

  /// Events only: whether [body] is the agent's account and not the owner's own
  /// words, which the opened card says.
  final bool isBodyByAgent;

  /// Events only: its report, once the owner has closed it.
  final TunnelReport? report;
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

  /// Where it was, for the map, the first place first. Empty when that is not known.
  final List<Geolocation> places;

  /// The room it gives its week before the owner's mark, 0.2 to 1.4: how new
  /// it was, and how strongly the owner felt it.
  final double weight;

  /// How bright it is far away, 0.5 to 1: how much the owner liked it.
  final double glow;

  /// What puts it before or after its equals where only one can show.
  final double edge;
  final TunnelMark mark;

  /// What the owner said, when this is a check-in.
  final TunnelCheckIn? checkIn;

  /// Posts only: the event it can be added to; see `tunnelEventForPost`.
  final TunnelHost? fitsInto;

  /// Whether a check-in stays a point of light until it is tapped: its week
  /// already has two with words, or the talk was a hard one.
  final bool isLight;

  /// Whether this is the check-in of its week that has a place before the
  /// events do.
  final bool leadsWeek;

  /// Who and what it is about.
  final List<TunnelAbout> about;

  bool get isPerson => summaryKind == TunnelCurrentKind.person;

  /// Whether an event can be made of it: a post or a story that is in none yet.
  bool get canBecomeEvent => checkIn?.kind == TunnelCheckInKind.post && canMark;

  /// Whether a mark can sit on it.
  bool get canMark => checkIn?.canMark ?? !isPerson;

  /// Whether the traveller asked to see the quiet ones too.
  final bool showsQuiet;

  bool get isQuiet => mark == TunnelMark.quiet;

  /// Whether it is kept quiet and nobody asked for it.
  bool get isHushed => isQuiet && !showsQuiet;

  /// Whether it never becomes a card by itself.
  bool get staysLight => isHushed || isLight;

  /// An event is what a ride stops at and what grows into the frame.
  bool get isEvent => !isSummary && checkIn == null;
}
