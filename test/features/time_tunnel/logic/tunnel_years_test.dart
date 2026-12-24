import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

final _now = DateTime(2026, 12, 22);
const _blue = Color(0xFF7FA8FF);

/// The end of the year [back] years before the last one.
DateTime _endOf(int back) => _now.subtract(Duration(days: 364 * back));

List<int> _seconds(Map<int, int> byWeek) => [
  for (var week = 0; week < tunnelWeekCount; week++) byWeek[week] ?? 0,
];

TunnelProjectSource _project(
  String id, {
  required DateTime createdAt,
  DateTime? firstEventAt,
  Map<int, int> seconds = const {},
  DateTime? endedAt,
  String? categoryId,
}) => TunnelProjectSource(
  id: id,
  title: id,
  color: _blue,
  createdAt: createdAt,
  firstEventAt: firstEventAt,
  endedAt: endedAt,
  completed: endedAt != null,
  categoryId: categoryId,
  weekSeconds: _seconds(seconds),
);

TunnelCategorySource _category(String id, int place, Map<int, int> seconds) =>
    TunnelCategorySource(
      id: id,
      name: id,
      color: _blue,
      place: place,
      weekSeconds: _seconds(seconds),
    );

TunnelEventSource _event(String id, DateTime at, {String? projectId}) =>
    TunnelEventSource(id: id, at: at, title: id, projectId: projectId);

/// A busy year: 40 events, more projects and categories than there is room for.
TunnelSources _busy(int back, {List<TunnelPersonSource> people = const []}) {
  final now = _endOf(back);
  return TunnelSources(
    now: now,
    categories: [
      for (var i = 0; i < 12; i++)
        _category('category-$i', i, {
          for (var week = i; week < 52; week += 3)
            week: 3600 * (1 + (i * 7 + back * 5 + week) % 11),
        }),
    ],
    projects: [
      for (var i = 0; i < 14; i++)
        _project(
          'project-$i',
          createdAt: _now.subtract(Duration(days: 100 * i + 30)),
          endedAt: i.isEven
              ? _now.subtract(Duration(days: 100 * i - 30))
              : null,
          categoryId: i % 3 == 0 ? 'category-$i' : null,
          seconds: {
            for (var week = i % 5; week < 52; week += 4)
              week: 1800 * (1 + (i * 3 + back * 7) % 13),
          },
        ),
    ],
    people: people,
    events: [
      // The first midnight of the year.
      _event('first-$back', _endOf(back + 1)),
      for (var i = 1; i < 40; i++)
        _event(
          'event-$back-$i',
          now.subtract(Duration(days: i * 9 + 1, hours: i % 12)),
          projectId: 'project-${i % 14}',
        ),
    ],
    goalByDay: {
      for (var day = 1; day <= 364; day++)
        DateTime(now.year, now.month, now.day - day): 4000 + (day * 37) % 6000,
    },
    daySeconds: {
      for (var day = 1; day <= 364; day++)
        DateTime(now.year, now.month, now.day - day): {'category-1': day * 10},
    },
  );
}

TunnelCurrent _current(TunnelYear year, String id) =>
    year.currents.singleWhere((it) => it.id == id);

void main() {
  test('an older year moves nothing that is there already', () {
    const life = 52 * 4;
    TunnelYear upTo(int years) => buildTunnelYears([
      for (var back = 0; back < years; back++) _busy(back),
    ], lifeWeeks: life);

    for (var years = 1; years < 4; years++) {
      final before = upTo(years);
      final after = upTo(years + 1);
      final loaded = before.weeks.length;
      expect(after.weeks, hasLength(loaded + 52));

      // The weeks, how deep they are, and what goes on in them.
      for (final mode in TunnelTimeMode.values) {
        expect(
          tunnelWeekDepths(after.weeks, mode).take(loaded),
          tunnelWeekDepths(before.weeks, mode),
        );
      }
      expect(
        [for (final week in after.weeks.take(loaded)) week.goalLevel],
        [for (final week in before.weeks) week.goalLevel],
      );

      final sceneBefore = TunnelScene(before, freeMomentColor: _blue);
      final sceneAfter = TunnelScene(after, freeMomentColor: _blue);
      // Every card stays in its place.
      final placed = {
        for (final it in sceneAfter.moments) it.moment.id: it,
      };
      expect(sceneBefore.moments, isNotEmpty);
      for (final it in sceneBefore.moments) {
        final now = placed[it.moment.id]!;
        expect(now.anchor, it.anchor, reason: it.moment.id);
        expect(now.tau, it.tau);
        expect(now.isPoint, it.isPoint);
      }

      // Every line runs where it ran, as wide and as bright. The half week
      // before the end belongs to both years: there it eases over.
      final paths = sceneAfter.paths;
      for (final path in sceneBefore.paths.values) {
        final now = paths[path.current.id]!;
        for (var tau = 0.0; tau < loaded - 1; tau += 0.5) {
          final at = '${path.current.id} at $tau';
          expect(now.positionAt(tau), path.positionAt(tau), reason: at);
          expect(now.presenceAt(tau), path.presenceAt(tau), reason: at);
          expect(now.intensityAt(tau), path.intensityAt(tau), reason: at);
          expect(now.opacityGainAt(tau), path.opacityGainAt(tau), reason: at);
        }
      }
      // A line that only shows further back keeps out of what was seen.
      for (final path in sceneAfter.paths.values) {
        if (sceneBefore.paths.containsKey(path.current.id)) continue;
        for (var tau = 0.0; tau < loaded - 1; tau += 0.5) {
          expect(
            path.presenceAt(tau),
            lessThan(tunnelDarkThreshold),
            reason: '${path.current.id} at $tau',
          );
        }
      }
    }
  });

  test(
    'somebody who joins a project in an older year does not move after it',
    () {
      const pip = [TunnelPersonSource(id: 'pip', name: 'Pip', color: _blue)];
      TunnelSources with_(int back, int hours) => TunnelSources(
        now: _endOf(back),
        people: pip,
        projects: [
          _project(
            'rocket',
            createdAt: _endOf(2),
            seconds: {for (var week = 0; week < 52; week++) week: 3600},
          ),
        ],
        events: [
          for (final at in [hours, hours + 24 * 60])
            TunnelEventSource(
              id: 'event-$back-$at',
              at: _endOf(back).subtract(Duration(hours: at)),
              title: 'event',
              projectId: 'rocket',
              personIds: const ['pip'],
            ),
        ],
      );
      TunnelCurrentPath path(List<TunnelSources> years) => TunnelScene(
        buildTunnelYears(years, lifeWeeks: 104),
        freeMomentColor: _blue,
      ).paths['pip']!;
      final newer = with_(0, 24 * 100);
      final before = path([newer]);
      // The older year ends with an evening together.
      final after = path([newer, with_(1, 4)]);
      for (var tau = 0.0; tau <= 52; tau += 0.1) {
        expect(after.positionAt(tau), before.positionAt(tau), reason: '$tau');
        expect(after.joinedAt(tau), before.joinedAt(tau), reason: '$tau');
      }
      expect(after.joinedAt(55), greaterThan(0));
    },
  );

  test('a frame that looks only at what is in sight shows the same', () {
    final scene = TunnelScene(
      buildTunnelYears([
        for (var back = 0; back < 4; back++) _busy(back),
      ], lifeWeeks: 208),
      freeMomentColor: _blue,
    );
    for (final mode in TunnelTimeMode.values) {
      final depths = TunnelDepths(tunnelWeekDepths(scene.year.weeks, mode));
      for (var tau = 0.0; tau < 208; tau += 1.3) {
        final cameraZ = depths.zOf(tau);
        final projection = TunnelProjection(
          size: const Size(390, 844),
          cameraZ: cameraZ,
        );
        final near = scene.momentsInSight(depths, cameraZ);
        expect(near.length, lessThan(scene.moments.length / 2));
        expect(
          tunnelLayout(near, projection, depths),
          tunnelLayout(scene.moments, projection, depths),
          reason: '$mode at $tau',
        );
      }
    }
  });

  test('every week, day and memory has its place, across leap years', () {
    final year = buildTunnelYears([
      for (var back = 0; back < 4; back++) _busy(back),
    ], lifeWeeks: 208);
    expect(year.weeks, hasLength(208));
    expect({
      for (final it in year.moments)
        if (it.isEvent) it.id,
    }, hasLength(160));
    // 364 days a year, none of them twice.
    expect(year.daySeconds, hasLength(4 * 364));
    // 29 February 2024 lies in the third year back.
    final leap = year.weeksBack(DateTime(2024, 2, 29, 12));
    expect(year.dayAt(leap), DateTime(2024, 2, 29));
    expect(leap ~/ 52, 2);
  });

  test('a line runs on into the year before, and one that is new to the scene '
      'leaves with that year', () {
    final year = buildTunnelYears([
      TunnelSources(
        now: _now,
        projects: [
          _project('long', createdAt: DateTime(2024, 3), seconds: {2: 3600}),
        ],
      ),
      TunnelSources(
        now: _endOf(1),
        projects: [
          // Nothing was tracked on it here, but it was going on.
          _project('long', createdAt: DateTime(2024, 3)),
          _project('older', createdAt: DateTime(2024, 6), seconds: {4: 3600}),
        ],
      ),
    ], lifeWeeks: 104);
    final long = _current(year, 'long');
    expect(long.start, DateTime(2024, 3));
    expect(long.end, isNull);
    expect(long.weekSeconds, hasLength(104));
    expect(long.weekSeconds[2], 3600);
    // It is still going on, but has nothing to show in the last year.
    final older = _current(year, 'older');
    expect(older.end, _endOf(1));
    expect(older.weekSeconds[56], 3600);
    expect(older.weekSeconds.take(52).toSet(), {0});
    expect(older.home, isNot(long.home));
  });

  test('a line whose first event is older than the project runs on to it, '
      'through a year with nothing on it', () {
    final at = _endOf(2).subtract(const Duration(days: 70));
    TunnelProjectSource trip([Map<int, int> seconds = const {}]) => _project(
      'trip',
      createdAt: DateTime(2026, 12),
      firstEventAt: at,
      seconds: seconds,
    );
    final year = buildTunnelYears([
      TunnelSources(
        now: _now,
        projects: [
          trip({1: 3600}),
        ],
      ),
      TunnelSources(now: _endOf(1), projects: [trip()]),
      TunnelSources(
        now: _endOf(2),
        projects: [
          trip(),
          // A year full of others that took time does not push it out.
          for (var i = 0; i < tunnelMaxProjectCurrents; i++)
            _project('p$i', createdAt: DateTime(2020), seconds: {1: 3600}),
        ],
        events: [_event('summit', at, projectId: 'trip')],
      ),
    ], lifeWeeks: 156);
    expect(year.moments.single.currentId, 'trip');
    expect(_current(year, 'trip').start, at);
    expect(_current(year, 'trip').end, isNull);
    final path = TunnelCurrentPath.forYear(year)['trip']!;
    expect(path.presenceAt(80), 1);
    expect(path.presenceAt(year.weeksBack(at) - 1), greaterThan(0));
  });

  test('a category is dark in a year it has nothing in, and faint in one where '
      'others outshine it', () {
    final loud = {for (var i = 0; i < tunnelMaxBrightThreads; i++) i: 90000};
    final year = buildTunnelYears([
      TunnelSources(
        now: _now,
        categories: [
          _category('steady', 0, {1: 7200}),
        ],
      ),
      TunnelSources(
        now: _endOf(1),
        categories: [
          _category('steady', 0, {1: 60}),
          for (final i in loud.keys) _category('loud-$i', i + 1, {2: 90000}),
        ],
      ),
      TunnelSources(
        now: _endOf(2),
        categories: [
          _category('loud-0', 1, {2: 90000}),
        ],
      ),
    ], lifeWeeks: 156);
    String threadOf(String name) =>
        year.currents.singleWhere((it) => it.name == name).id;
    final steady = _current(year, threadOf('steady'));
    final loudest = _current(year, threadOf('loud-0'));
    expect(steady.yearLight, [1, tunnelFaintThread, 0]);
    expect(loudest.yearLight, [0, 1, 1]);

    final path = TunnelScene(year, freeMomentColor: _blue).paths[steady.id]!;
    expect(path.opacityGainAt(20), closeTo(0.4, 1e-9));
    expect(path.opacityGainAt(80), closeTo(0.1, 1e-9));
    // It eases over within a week.
    expect(path.opacityGainAt(52), closeTo(0.25, 1e-9));
    expect(path.presenceAt(80), 1);
    expect(path.presenceAt(130), 0);
  });

  test('a filter, a week in full and the quiet ones reach all years', () {
    List<TunnelSources> years() => [
      for (var back = 0; back < 2; back++)
        TunnelSources(
          now: _endOf(back),
          projects: [_project('kept', createdAt: DateTime(2024))],
          events: [
            _event(
              'in-$back',
              _endOf(back).subtract(const Duration(days: 10)),
              projectId: 'kept',
            ),
            _event('out-$back', _endOf(back).subtract(const Duration(days: 9))),
          ],
          marks: {'in-$back': TunnelMark.quiet},
        ),
    ];
    const filter = TunnelFilter(TunnelFilterKind.project, 'kept');
    final only = buildTunnelYears(years(), lifeWeeks: 104, filter: filter);
    expect([for (final it in only.moments) it.id], ['in-0', 'in-1']);
    expect(only.litWeeks, {1, 53});
    expect([for (final it in only.moments) it.staysLight], [true, true]);

    final week = buildTunnelYears(
      years(),
      lifeWeeks: 104,
      filter: filter,
      alsoWeek: 53,
      showQuiet: true,
    );
    expect({for (final it in week.moments) it.id}, {'in-0', 'out-1', 'in-1'});
    expect([for (final it in week.moments) it.staysLight], everyElement(false));
  });

  test('today is only left out of the goal in the year it is in', () {
    TunnelSources lit(int back) => TunnelSources(
      now: _endOf(back),
      goalByDay: {
        _endOf(back).subtract(const Duration(days: 1)): 9000,
        _endOf(back).subtract(const Duration(days: 2)): 3000,
      },
    );
    final year = buildTunnelYears([lit(0), lit(1)], lifeWeeks: 104);
    expect(year.weeks[0].goalValue, 3000);
    expect(year.weeks[52].goalValue, 6000);
  });

  test('the last year read ends just before the first entry', () {
    expect(tunnelLifeWeeks(null, _now), 52);
    expect(tunnelLifeWeeks(DateTime(2026, 10), _now), 52);
    // In the last week of the year still, and the day before it.
    expect(tunnelLifeWeeks(_now.subtract(const Duration(days: 363)), _now), 52);
    expect(tunnelLifeWeeks(_now.subtract(const Duration(days: 364)), _now), 54);
    final first = DateTime(2024, 11, 4, 9);
    final weeks = tunnelLifeWeeks(first, _now);
    expect(weeks, 113);
    final year = buildTunnelYears(
      [_busy(0), _busy(1), TunnelSources(now: _endOf(2))],
      lifeWeeks: weeks,
      lifeYears: [2026, 2025, 2024, 2023],
    );
    expect(year.weeks, hasLength(113));
    expect(year.hasOlder, isFalse);
    // A year that could not be read has no label.
    expect(year.lifeYears, [2026, 2025, 2024]);
    expect(buildTunnelYears([_busy(0)], lifeWeeks: weeks).hasOlder, isTrue);
  });

  group('the years of the strip', () {
    TunnelYear until(int lifeWeeks, [DateTime? now]) => buildTunnelYears([
      TunnelSources(now: now ?? _now),
    ], lifeWeeks: lifeWeeks);

    List<DateTime> daysOf(TunnelYear year) => [
      for (final edge in tunnelYearEdges(year)) year.dayAt(edge),
    ];

    test('are the last 52 weeks, then the calendar years', () {
      expect(daysOf(until(200)), [
        DateTime(2026, 12, 21),
        DateTime(2025, 12, 23),
        DateTime(2025),
        DateTime(2024),
        DateTime(2023, 2, 21),
      ]);
      expect(tunnelYearEdges(until(52)), [0, 52]);
    });

    test('leave no scrap of a year on its own', () {
      // A few weeks of 2024 before the last 52 go with 2023.
      expect(daysOf(until(130, DateTime(2025, 2, 10))), [
        DateTime(2025, 2, 9),
        DateTime(2024, 2, 12),
        DateTime(2023),
        DateTime(2022, 8, 15),
      ]);
      // And so do the first weeks of a life, with the year after.
      expect(daysOf(until(112)), [
        DateTime(2026, 12, 21),
        DateTime(2025, 12, 23),
        DateTime(2024, 10, 29),
      ]);
      // A few weeks more than the last 52 go with them.
      expect(tunnelYearEdges(until(60)), [0, 60]);
      expect(tunnelYearEdges(until(65)), [0, 52, 65]);
    });

    test('begin where their label leads', () {
      final year = until(200);
      final edges = tunnelYearEdges(year);
      DateTime day(int of) => year.dayAt(tunnelYearStart(year, edges, of));
      expect(tunnelYearStart(year, edges, 2026), 0);
      expect(day(2024), DateTime(2024, 12, 31));
      // Its last week is on the strip of the last 52: that is not the year.
      expect(day(2025), DateTime(2025, 12, 22));
      // Half of it is, which is a place to start.
      final june = until(200, DateTime(2027, 6, 21));
      expect(
        june.dayAt(tunnelYearStart(june, tunnelYearEdges(june), 2026)),
        DateTime(2026, 12, 31),
      );
      expect(tunnelJustInside(0), 0);
    });
  });
}
