import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';

/// End of week 0 of the penguin year: the start of 22 December 2026.
final DateTime penguinTunnelNow = DateTime(2026, 12, 22);

DateTime _d(int year, int month, int day, [int hour = 12]) =>
    DateTime(year, month, day, hour);

double _weeksBack(DateTime at) =>
    penguinTunnelNow.difference(at).inMicroseconds /
    Duration.microsecondsPerDay /
    7;

/// Recorded seconds per week from a few `(date, share of a full week)` keys,
/// interpolated between them and zero outside. A full week is forty hours.
List<int> _weekSeconds(List<(DateTime, double)> keys) {
  final points = [
    for (final (at, value) in keys) (_weeksBack(at), value),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return List.generate(tunnelWeekCount, (week) {
    final t = week + 0.5;
    if (t < points.first.$1 || t > points.last.$1) return 0;
    for (var i = 1; i < points.length; i++) {
      if (t > points[i].$1) continue;
      final span = points[i].$1 - points[i - 1].$1;
      final f = span == 0 ? 0.0 : (t - points[i - 1].$1) / span;
      final value = points[i - 1].$2 + (points[i].$2 - points[i - 1].$2) * f;
      return (value * 40 * 3600).round();
    }
    return 0;
  });
}

const _work = Color(0xFF7FA8FF);
const _life = Color(0xFFF27DB5);
const _mint = Color(0xFF62E0B8);
const _lagoon = Color(0xFF5DC3C9);
const _citron = Color(0xFFBFB36A);

const List<(String, String, Color, double)> _everyday = [
  ('swimming', 'Swimming', _mint, 0.09),
  ('kitchen', 'Kitchen', Color(0xFFE6A15C), 0.12),
  ('choir', 'Choir', Color(0xFFB48CF2), 0.06),
  ('family', 'Family', Color(0xFFEF7F70), 0.16),
  ('reading', 'Reading', Color(0xFF9FB4C7), 0.08),
  ('radio', 'Radio club', Color(0xFF8FCB6B), 0.05),
];

/// A steady part of every week that comes and goes a little.
List<int> _everyWeek(int index, double share) => List.generate(
  tunnelWeekCount,
  (week) => (share * 40 * 3600 * (1 + 0.5 * math.sin(week / 3 + 2.0 * index)))
      .round(),
);

/// Spreads the seconds of each week over its days: more on some than on
/// others, and not every category on every day.
Map<DateTime, Map<String?, int>> tunnelDaysOf(
  Map<String?, List<int>> weekSeconds,
) {
  final days = <DateTime, Map<String?, int>>{};
  for (var back = 1; back <= 7 * tunnelWeekCount; back++) {
    final day = DateTime(2026, 12, 22 - back);
    for (final (index, MapEntry(key: id, value: weeks))
        in weekSeconds.entries.indexed) {
      const parts = [3, 4, 2, 5, 4, 1, 0];
      final part = parts[(back + 3 * index) % 7];
      final seconds = weeks.elementAtOrNull((back - 1) ~/ 7) ?? 0;
      if (seconds == 0 || part == 0) continue;
      days.putIfAbsent(day, () => {})[id] = (seconds * part / 19).round();
    }
  }
  return days;
}

/// One invented year of the penguin colony, shaped like the design sketch:
/// a launch that swells and ends, a steady supply run, a habitat rebuild,
/// two expeditions, and three penguins who come and go.
TunnelSources penguinTunnelSources({
  Map<String, TunnelMark> marks = const {},
  List<TunnelCheckInSource> checkIns = const [],
}) {
  final steps = <DateTime, num>{};
  var seed = 7;
  double next() {
    seed = seed * 16807 % 2147483647;
    return seed / 2147483647;
  }

  bool between(DateTime day, DateTime from, DateTime to) =>
      !day.isBefore(from) && !day.isAfter(to);
  for (var back = 1; back <= 7 * tunnelWeekCount; back++) {
    final day = DateTime(2026, 12, 22 - back);
    var level = 0.32 + next() * 0.16;
    if (between(day, _d(2026, 10, 26, 0), _d(2026, 11, 16))) {
      level = 0.96;
    } else if (between(day, _d(2026, 6, 15, 0), _d(2026, 6, 22))) {
      level = 0.86;
    } else if (between(day, _d(2026, 6, 29, 0), _d(2026, 8, 13))) {
      level = 0.12 + next() * 0.06;
    } else if (between(day, _d(2026, 4, 20, 0), _d(2026, 5, 15))) {
      level = 0.16;
    }
    steps[DateTime(day.year, day.month, day.day)] = (3200 + level * 9800)
        .round();
  }

  final categories = [
    // All the time of the colony: its projects, and a little outside them.
    TunnelCategorySource(
      id: 'colony',
      name: 'Colony',
      color: _work,
      place: 0,
      weekSeconds: _weekSeconds([
        (_d(2025, 12, 1), 0.36),
        (_d(2026, 2, 2), 0.55),
        (_d(2026, 3, 15), 0.85),
        (_d(2026, 4, 20), 1.2),
        (_d(2026, 5, 14), 1.4),
        (_d(2026, 5, 24), 0.4),
        (_d(2026, 8, 23), 0.36),
        (_d(2026, 9, 28), 0.9),
        (_d(2026, 10, 10), 1.4),
        (_d(2026, 10, 20), 0.36),
        (_d(2026, 12, 21), 0.4),
      ]),
    ),
    TunnelCategorySource(
      id: 'habitat',
      name: 'Habitat',
      color: _life,
      place: 1,
      weekSeconds: _weekSeconds([
        (_d(2026, 1, 12), 0.55),
        (_d(2026, 1, 17), 0.95),
        (_d(2026, 2, 10), 0.4),
        (_d(2026, 3, 7), 0.85),
        (_d(2026, 3, 20), 0.1),
        (_d(2026, 12, 21), 0.06),
      ]),
    ),
    TunnelCategorySource(
      id: 'expeditions',
      name: 'Expeditions',
      color: _lagoon,
      place: 2,
      weekSeconds: _weekSeconds([
        (_d(2026, 9, 28), 0.12),
        (_d(2026, 10, 25), 0.35),
      ]),
    ),
    const TunnelCategorySource(
      id: 'weekends',
      name: 'Weekends',
      color: _citron,
      place: 4,
    ),
    // What fills most days besides.
    for (final (index, (id, name, color, share)) in _everyday.indexed)
      TunnelCategorySource(
        id: id,
        name: name,
        color: color,
        place: 5 + index,
        weekSeconds: _everyWeek(index, share),
      ),
  ];
  return TunnelSources(
    now: penguinTunnelNow,
    goalByDay: steps,
    marks: marks,
    checkIns: checkIns,
    categories: categories,
    daySeconds: tunnelDaysOf({
      for (final category in categories) category.id: category.weekSeconds,
    }),
    projects: [
      TunnelProjectSource(
        id: 'sardine-run',
        title: 'Sardine supply run',
        color: _work,
        categoryId: 'colony',
        createdAt: _d(2025, 3, 1),
        weekSeconds: List.filled(tunnelWeekCount, (0.28 * 40 * 3600).round()),
      ),
      TunnelProjectSource(
        id: 'waddle',
        title: 'Project Waddle',
        color: _work,
        categoryId: 'colony',
        createdAt: _d(2026, 2, 2),
        endedAt: _d(2026, 5, 14),
        completed: true,
        oneLiner: 'Hatch sequence rewritten twice, launched a week late.',
        summary:
            'Fifteen weeks from the first rehearsal script to lift-off, the '
            'last four flat out. The hatch sequence was rewritten twice and '
            'the launch slipped a week, but every pod reached the cold ring.',
        weekSeconds: _weekSeconds([
          (_d(2026, 2, 2), 0.2),
          (_d(2026, 3, 15), 0.45),
          (_d(2026, 4, 20), 0.8),
          (_d(2026, 5, 14), 1),
        ]),
      ),
      TunnelProjectSource(
        id: 'colony-talk',
        title: 'Colony briefing',
        color: _work,
        categoryId: 'colony',
        createdAt: _d(2026, 8, 24),
        endedAt: _d(2026, 10, 10),
        completed: true,
        oneLiner: 'The intercom died at minute three.',
        summary:
            'Seven weeks of evenings for forty minutes in front of the whole '
            'colony. The intercom died at minute three, so the briefing was '
            'given from memory.',
        weekSeconds: _weekSeconds([
          (_d(2026, 8, 24), 0.15),
          (_d(2026, 9, 28), 0.5),
          (_d(2026, 10, 10), 1),
        ]),
      ),
      TunnelProjectSource(
        id: 'scrubber',
        title: 'Scrubber swap',
        color: _life,
        categoryId: 'habitat',
        createdAt: _d(2026, 1, 12),
        endedAt: _d(2026, 3, 7),
        completed: true,
        oneLiner: 'New filter delivered four centimetres short.',
        summary:
            'Eight weeks of weekends in Vent Bay A. The new filter came four '
            'centimetres short, and the bay ran on the spare for three weeks.',
        weekSeconds: _weekSeconds([
          (_d(2026, 1, 12), 0.5),
          (_d(2026, 1, 17), 0.9),
          (_d(2026, 2, 10), 0.35),
          (_d(2026, 3, 7), 0.8),
        ]),
      ),
      TunnelProjectSource(
        id: 'ice-shelf',
        title: 'Ice shelf expedition',
        color: _lagoon,
        isTrip: true,
        categoryId: 'expeditions',
        createdAt: _d(2026, 9, 28),
        endedAt: _d(2026, 11, 15),
        completed: true,
        oneLiner: 'A day lost at the cold ring, eleven seals at the shelf.',
        summary:
            'Three weeks on the ice after four weeks of planning: the cold '
            'ring, the long ridge and the far shelf. A missed sled cost a '
            'day, and a runner broke outside the ridge camp.',
        weekSeconds: _weekSeconds([
          (_d(2026, 9, 28), 0.12),
          (_d(2026, 10, 25), 0.35),
        ]),
      ),
      TunnelProjectSource(
        id: 'iceberg',
        title: 'Iceberg weekend',
        color: _citron,
        isTrip: true,
        categoryId: 'weekends',
        createdAt: _d(2026, 6, 14),
        endedAt: _d(2026, 6, 21),
        completed: true,
        oneLiner: 'The tent pole snapped on the first night.',
        summary:
            'Four days on a drifting berg. The tent pole snapped on the '
            'first night, so everyone slept in the sled.',
        weekSeconds: List.filled(tunnelWeekCount, 0),
      ),
    ],
    people: [
      TunnelPersonSource(
        id: 'pebble',
        name: 'Pebble',
        color: _mint,
        oneLiner: 'Sings with you every week.',
        summary: 'You sing together. The far floe is next.',
        checkIns: [
          _d(2026, 8, 15),
          _d(2026, 6, 6),
          _d(2026, 3, 14),
          _d(2026, 1, 24),
        ],
      ),
      TunnelPersonSource(
        id: 'flaps',
        name: 'Sir Flaps-a-Lot',
        color: _lagoon,
        checkIns: [_d(2026, 12, 2), _d(2026, 9, 5)],
      ),
      TunnelPersonSource(
        id: 'krill',
        name: 'Captain Krill',
        color: _citron,
        checkIns: [_d(2026, 6, 6), _d(2026, 4, 18)],
      ),
    ],
    events: [
      TunnelEventSource(
        id: 'market',
        at: _d(2026, 12, 12, 18),
        title: 'Winter market with Pebble',
        personIds: const ['pebble'],
        oneLiner: 'Both radios froze in the cold.',
        summary:
            'Three hours at the ice market. Both radios froze, and we found '
            'each other again at the carousel.',
        mediaCount: 1,
      ),
      TunnelEventSource(
        id: 'snow',
        at: _d(2026, 11, 29),
        title: 'First snow, ridge walk',
        oneLiner: 'Wrong boots, again.',
        color: _life,
      ),
      TunnelEventSource(
        id: 'feast',
        at: _d(2026, 11, 11, 19),
        title: 'Last evening, feast at the camp',
        categoryId: 'expeditions',
        personIds: const ['pebble'],
        oneLiner: 'The hosts would not let us leave before midnight.',
        mediaCount: 2,
      ),
      TunnelEventSource(
        id: 'seals',
        at: _d(2026, 11, 5, 6),
        title: 'The far shelf at sunrise',
        categoryId: 'expeditions',
        personIds: const ['pebble'],
        oneLiner: 'Eleven seals at the waterhole before breakfast.',
        summary:
            'Four hours at the far shelf from first light. Eleven seals at '
            'the waterhole, and the camera battery was still in the tent.',
        mediaCount: 6,
      ),
      TunnelEventSource(
        id: 'ridge',
        at: _d(2026, 10, 31),
        title: 'The long ridge, day two',
        categoryId: 'expeditions',
        personIds: const ['pebble'],
        oneLiner: 'A sled runner broke outside the ridge camp.',
        mediaCount: 3,
      ),
      TunnelEventSource(
        id: 'summit',
        at: _d(2026, 10, 28),
        title: 'The ice dome on foot',
        categoryId: 'expeditions',
        personIds: const ['pebble'],
        oneLiner: 'The lift was closed for wind, so we walked up.',
        mediaCount: 5,
      ),
      TunnelEventSource(
        id: 'stuck',
        at: _d(2026, 10, 26),
        title: 'Stuck at the cold ring',
        categoryId: 'expeditions',
        personIds: const ['pebble'],
        oneLiner: 'Missed sled, fourteen hours on the dock.',
        mediaCount: 1,
      ),
      TunnelEventSource(
        id: 'wedding',
        at: _d(2026, 9, 19),
        title: 'Pebble’s wedding',
        personIds: const ['pebble'],
        oneLiner: 'The speech went fine. The snow did not hold off.',
        mediaCount: 7,
      ),
      TunnelEventSource(
        id: 'rehearsal',
        at: _d(2026, 9, 30, 18),
        title: 'Briefing rehearsal',
        projectId: 'colony-talk',
        personIds: const ['flaps'],
        oneLiner: 'Twice through, both too long.',
      ),
      TunnelEventSource(
        id: 'concert',
        at: _d(2026, 8, 15, 19),
        title: 'Open-air concert on the floe',
        personIds: const ['pebble'],
        oneLiner: 'Stayed for the second encore.',
        mediaCount: 1,
        color: _life,
      ),
      TunnelEventSource(
        id: 'swim',
        at: _d(2026, 6, 20, 5),
        title: 'Sunrise swim',
        categoryId: 'weekends',
        personIds: const ['flaps'],
        oneLiner: 'Minus one degree. Worth it.',
        mediaCount: 3,
      ),
      TunnelEventSource(
        id: 'berg-camp',
        at: _d(2026, 6, 18, 20),
        title: 'First night on the berg',
        categoryId: 'weekends',
        personIds: const ['flaps'],
        oneLiner: 'The tent pole snapped before dark.',
        mediaCount: 2,
      ),
      TunnelEventSource(
        id: 'dinner',
        at: _d(2026, 5, 16, 19),
        title: 'Launch dinner with Sir Flaps-a-Lot',
        personIds: const ['flaps'],
        oneLiner: 'Radios face down for the first time in weeks.',
      ),
      TunnelEventSource(
        id: 'liftoff',
        at: _d(2026, 5, 13),
        title: 'Lift-off',
        projectId: 'waddle',
        personIds: const ['flaps'],
        oneLiner: 'Every pod reached the cold ring.',
        mediaCount: 4,
      ),
      TunnelEventSource(
        id: 'clearance',
        at: _d(2026, 3, 20),
        title: 'Mission Control clearance',
        projectId: 'waddle',
        personIds: const ['flaps'],
        oneLiner: 'Cleared on the third request.',
      ),
      TunnelEventSource(
        id: 'picnic',
        at: _d(2026, 4, 4),
        title: 'Spring picnic with the colony',
        personIds: const ['pebble'],
        oneLiner: 'Hail at two, sunshine at three.',
        mediaCount: 2,
        color: _life,
      ),
      TunnelEventSource(
        id: 'krill40',
        at: _d(2026, 2, 1, 20),
        title: 'Captain Krill’s fortieth',
        personIds: const ['krill'],
        oneLiner: 'Karaoke until two.',
        mediaCount: 3,
      ),
      TunnelEventSource(
        id: 'tearout',
        at: _d(2026, 1, 17),
        title: 'Tore out the old scrubber',
        projectId: 'scrubber',
        personIds: const ['krill'],
        oneLiner: 'A pipe nobody knew about.',
        mediaCount: 1,
      ),
      TunnelEventSource(
        id: 'refit',
        at: _d(2026, 2, 21),
        title: 'Fitted the spare filter',
        projectId: 'scrubber',
        personIds: const ['krill'],
        oneLiner: 'Held with two clamps and hope.',
      ),
      TunnelEventSource(
        id: 'newyear',
        at: _d(2026, 1, 1),
        title: 'New Year’s Day walk',
        oneLiner: 'Frost on everything.',
        color: _life,
      ),
    ],
  );
}

/// [penguinTunnelSources] built into the year the tunnel draws.
TunnelYear penguinTunnelYear({
  Map<String, TunnelMark> marks = const {},
  List<TunnelCheckInSource> checkIns = const [],
}) => buildTunnelYear(penguinTunnelSources(marks: marks, checkIns: checkIns));

/// Month and current names for a painter test, laid out without a locale.
TunnelLabels tunnelTestLabels(TunnelScene scene, TunnelStyle style) =>
    TunnelLabels(
      scene: scene,
      style: style,
      formatMonth: (month) => 'M${month.month}',
      formatStripMonth: (month) => 'm${month.month}',
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );

/// Records what a tunnel painter draws, with the paint values as they were
/// at the call (painters reuse their `Paint`).
class TunnelRecordingCanvas implements Canvas {
  /// The blend mode of each mesh of light: walls, strands, month rings and
  /// one ribbon per lit stretch of a current.
  final List<BlendMode> meshes = [];
  final List<({Offset centre, double radius, BlendMode blendMode, Color color})>
  circles = [];
  final List<({Rect rect, Color color, bool shaded})> rects = [];

  /// Where each image was painted.
  final List<Rect> images = [];
  final List<({Offset from, Offset to, Color color, double width})> lines = [];

  /// Where each piece of text was painted, as moved by [translate].
  final List<Offset> texts = [];
  int layers = 0;
  final List<Offset> _origins = [Offset.zero];

  @override
  void save() => _origins.add(_origins.last);

  @override
  void restore() => _origins.removeLast();

  @override
  void translate(double dx, double dy) => _origins.last += Offset(dx, dy);

  @override
  void drawVertices(Vertices vertices, BlendMode blendMode, Paint paint) =>
      meshes.add(paint.blendMode);

  @override
  void drawCircle(Offset c, double radius, Paint paint) => circles.add((
    centre: c,
    radius: radius,
    blendMode: paint.blendMode,
    color: paint.color,
  ));

  @override
  void drawRect(Rect rect, Paint paint) => rects.add((
    rect: rect,
    color: paint.color,
    shaded: paint.shader != null,
  ));

  @override
  void drawImageRect(Image image, Rect src, Rect dst, Paint paint) =>
      images.add(dst);

  /// A bar of the year strip counts as its rectangle.
  @override
  void drawRRect(RRect rrect, Paint paint) => drawRect(rrect.outerRect, paint);

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) => lines.add((
    from: p1,
    to: p2,
    color: paint.color,
    width: paint.strokeWidth,
  ));

  @override
  void drawParagraph(Paragraph paragraph, Offset offset) =>
      texts.add(_origins.last + offset);

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    layers++;
    save();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A recording a penguin made, with its [words] and maybe a [quote].
JournalAudio penguinRecording(
  String id,
  DateTime at,
  String words, {
  String? quote,
  bool timed = true,
}) => JournalEntity.journalAudio(
  meta: Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at.add(const Duration(minutes: 2)),
  ),
  data: AudioData(
    dateFrom: at,
    dateTo: at.add(const Duration(minutes: 2)),
    audioFile: '$id.m4a',
    audioDirectory: '/audio/2026/',
    duration: const Duration(minutes: 2),
    highlight: quote == null
        ? null
        : AudioHighlight(
            source: AudioHighlightSource.agent,
            quote: quote,
            startMilliseconds: timed ? 20000 : null,
            endMilliseconds: timed ? 30000 : null,
          ),
  ),
  entryText: EntryText(plainText: words),
) as JournalAudio;

/// What there is about the launch of the penguin year: a plan on the way to it, its
/// report the day after, and a recording months later.
TunnelAround penguinAround() {
  TunnelCheckInSource told(
    TunnelCheckInKind kind,
    String id,
    DateTime at,
    String words, {
    String? summary,
    JournalAudio? recording,
  }) => TunnelCheckInSource(
    id: id,
    at: at,
    checkIn: TunnelCheckIn(
      kind: kind,
      name: 'Liftoff',
      path: kind == TunnelCheckInKind.report
          ? '/events/liftoff/report/$id'
          : '/events/liftoff/entries/$id',
      summary: summary,
      ownWords: words,
      recording: recording,
      canMark: false,
    ),
  );
  const years = 'Half a year on, I still hear Pebble count.';
  return (
    eventId: 'liftoff',
    title: 'Liftoff',
    sources: [
      told(
        TunnelCheckInKind.note,
        'plan',
        _d(2026, 4, 2),
        'Pack the good fish, and a flag for Pebble.',
      ),
      told(
        TunnelCheckInKind.report,
        'report',
        _d(2026, 5, 14, 21),
        'We lined up on the ice pad at nine, all 37 of us. Nobody waddled.',
      ),
      told(
        TunnelCheckInKind.recording,
        'memo',
        _d(2026, 11, 13, 21),
        years,
        recording: penguinRecording('memo', _d(2026, 11, 13, 21), years),
      ),
    ],
  );
}

/// Check-ins of the penguin year: on a goal, with people and about the day.
List<TunnelCheckInSource> penguinCheckIns() {
  TunnelCheckInSource goal(
    String id,
    DateTime at,
    String words, {
    String? summary,
    String? quote,
  }) => TunnelCheckInSource(
    id: id,
    at: at,
    checkIn: TunnelCheckIn(
      kind: TunnelCheckInKind.goal,
      name: 'Ice journal',
      path: '/goals/details/coach/entries/$id',
      summary: summary,
      ownWords: words,
      recording: penguinRecording(id, at, words, quote: quote),
    ),
  );
  return [
    goal(
      'said-choir',
      _d(2026, 12, 19, 21),
      'Choir went late again. We finally got the third verse, and nobody '
          'wanted to leave the hall. I should go to bed earlier though.',
      summary: 'The choir got the third verse and stayed on.',
      quote:
          'We finally got the third verse, and nobody wanted to leave '
          'the hall.',
    ),
    goal(
      'said-heating',
      _d(2026, 12, 16, 21),
      'Spent the day under the floor with the heating. Dry and warm now.',
      summary: 'A day under the floor: the heating works again.',
    ),
    goal(
      'said-krill',
      _d(2026, 12, 14, 21),
      'Too much krill, too little sleep.',
      summary: 'Too much krill and too little sleep.',
    ),
    goal(
      'said-market',
      _d(2026, 12, 12, 22),
      'The carousel was lit from below. Pebble laughed so hard that the '
          'radio fell in the snow.',
      summary: 'An evening at the market that ended in laughter.',
      quote: 'Pebble laughed so hard that the radio fell in the snow.',
    ),
    TunnelCheckInSource(
      id: 'call-flaps',
      at: _d(2026, 12, 2, 18),
      personId: 'flaps',
      checkIn: const TunnelCheckIn(
        kind: TunnelCheckInKind.person,
        name: 'Sir Flaps-a-Lot',
        path: '/people/flaps/check-ins/call-flaps',
        ownWords: 'He is learning the accordion. Loudly.',
      ),
    ),
    TunnelCheckInSource(
      id: 'call-krill',
      at: _d(2026, 11, 26, 18),
      personId: 'krill',
      sentiment: CheckInSentiment.strained,
      checkIn: const TunnelCheckIn(
        kind: TunnelCheckInKind.person,
        name: 'Captain Krill',
        path: '/people/krill/check-ins/call-krill',
        ownWords: 'We did not agree about the shuttle.',
      ),
    ),
    TunnelCheckInSource(
      id: 'day_agent_summary:dayplan-2026-12-18',
      at: _d(2026, 12, 18, 20),
      staysLight: true,
      checkIn: const TunnelCheckIn(
        kind: TunnelCheckInKind.day,
        name: '',
        path: '/calendar/plan/2026-12-18',
        summary: 'Airlock drill in the morning, soup for twelve at night.',
        canMark: false,
      ),
    ),
  ];
}
