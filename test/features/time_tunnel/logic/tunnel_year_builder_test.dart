import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

import '../test_utils.dart';

final _now = DateTime(2026, 12, 22);
const _blue = Color(0xFF7FA8FF);
const _pink = Color(0xFFF27DB5);
const _mint = Color(0xFF62E0B8);
const _hour = 3600;

List<int> _seconds(Map<int, int> byWeek) => [
  for (var week = 0; week < tunnelWeekCount; week++) byWeek[week] ?? 0,
];

TunnelProjectSource _project(
  String id, {
  Map<int, int> seconds = const {0: _hour},
  DateTime? createdAt,
  DateTime? firstEventAt,
  DateTime? endedAt,
  bool completed = false,
  bool isTrip = false,
  String? categoryId,
  String? oneLiner,
  String? summary,
}) => TunnelProjectSource(
  id: id,
  title: 'Project $id',
  color: _blue,
  createdAt: createdAt ?? DateTime(2026, 6),
  firstEventAt: firstEventAt,
  endedAt: endedAt,
  completed: completed,
  isTrip: isTrip,
  categoryId: categoryId,
  oneLiner: oneLiner,
  summary: summary,
  weekSeconds: _seconds(seconds),
);

TunnelEventSource _event(
  String id,
  DateTime at, {
  String? projectId,
  String? categoryId,
  List<String> personIds = const [],
  int mediaCount = 0,
}) => TunnelEventSource(
  id: id,
  at: at,
  title: 'Event $id',
  projectId: projectId,
  categoryId: categoryId,
  personIds: personIds,
  mediaCount: mediaCount,
);

TunnelPersonSource _person(String id, [List<DateTime> checkIns = const []]) =>
    TunnelPersonSource(
      id: id,
      name: 'Penguin $id',
      color: _mint,
      checkIns: checkIns,
    );

TunnelCategorySource _category(
  String id, {
  int place = 0,
  Map<int, int> seconds = const {},
}) => TunnelCategorySource(
  id: id,
  name: 'Category $id',
  color: _pink,
  place: place,
  weekSeconds: _seconds(seconds),
);

/// Something said on [at]: with a best moment, a summary, own words, or none.
TunnelCheckInSource _said(
  String id,
  DateTime at, {
  String? quote,
  String? summary = 'A summary.',
  String? ownWords,
  String? personId,
  CheckInSentiment? sentiment,
  bool staysLight = false,
}) => TunnelCheckInSource(
  id: id,
  at: at,
  personId: personId,
  sentiment: sentiment,
  staysLight: staysLight,
  checkIn: TunnelCheckIn(
    kind: TunnelCheckInKind.goal,
    name: 'Goal $id',
    path: '/goals/details/coach/entries/$id',
    summary: summary,
    ownWords: ownWords,
    recording: penguinRecording(id, at, ownWords ?? '', quote: quote),
  ),
);

TunnelYear _build({
  List<TunnelCategorySource> categories = const [],
  List<TunnelProjectSource> projects = const [],
  List<TunnelPersonSource> people = const [],
  List<TunnelEventSource> events = const [],
  Map<DateTime, num> goalByDay = const {},
  Map<String, TunnelMark> marks = const {},
  List<TunnelCheckInSource> checkIns = const [],
}) => buildTunnelYear(
  TunnelSources(
    now: _now,
    categories: categories,
    projects: projects,
    people: people,
    events: events,
    goalByDay: goalByDay,
    marks: marks,
    checkIns: checkIns,
  ),
);

TunnelCurrent _current(TunnelYear year, String id) =>
    year.currents.singleWhere((current) => current.id == id);

TunnelMoment _moment(TunnelYear year, String id) =>
    year.moments.singleWhere((moment) => moment.id == id);

void main() {
  group('tunnelWeekSeconds', () {
    test('files a span under the week it falls in', () {
      final seconds = tunnelWeekSeconds([
        (from: DateTime(2026, 12, 21, 10), to: DateTime(2026, 12, 21, 12)),
        (from: DateTime(2026, 12, 9, 9), to: DateTime(2026, 12, 9, 10)),
      ], _now);
      expect(seconds, hasLength(52));
      expect(seconds[0], 2 * _hour);
      expect(seconds[1], _hour);
      expect(seconds.skip(2), everyElement(0));
    });

    test('splits a span over the weeks it touches', () {
      // Regression: the part after a week boundary used to be dropped.
      final overnight = tunnelWeekSeconds([
        (from: DateTime(2026, 12, 14, 23), to: DateTime(2026, 12, 15, 1)),
      ], _now);
      expect(overnight[1], _hour);
      expect(overnight[0], _hour);

      final threeWeeks = tunnelWeekSeconds([
        (from: DateTime(2026, 12), to: DateTime(2026, 12, 22)),
      ], _now);
      expect(threeWeeks.take(3), everyElement(7 * 24 * _hour));
      expect(threeWeeks.skip(3), everyElement(0));
    });

    test('clips a span to the year', () {
      final seconds = tunnelWeekSeconds([
        (from: DateTime(2025, 12, 22, 12), to: DateTime(2025, 12, 23, 12)),
        (from: DateTime(2026, 12, 21, 23), to: DateTime(2026, 12, 22, 5)),
        (from: DateTime(2025), to: DateTime(2025, 1, 2)),
        (from: DateTime(2027), to: DateTime(2027, 1, 2)),
      ], _now);
      expect(seconds[51], 12 * _hour);
      expect(seconds[0], _hour);
      expect(seconds.fold(0, (a, b) => a + b), 13 * _hour);
    });

    test('counts as many weeks as asked for', () {
      final seconds = tunnelWeekSeconds(
        [(from: DateTime(2026, 11), to: DateTime(2026, 12, 22))],
        _now,
        weekCount: 4,
      );
      expect(seconds, List.filled(4, 7 * 24 * _hour));
    });
  });

  test('how new it was decides the room an event gives its week', () {
    expect(
      [for (final novelty in EventNovelty.values) tunnelEventWeight(novelty)],
      [0.2, 0.6, 1.0],
    );
    // Not rated is a little less than a bit different.
    expect(tunnelEventWeight(null), 0.5);
  });

  test('what went deep has more room, and a light one no less', () {
    expect(
      [
        for (final intensity in [null, ...EventIntensity.values])
          tunnelEventWeight(EventNovelty.different, intensity),
      ],
      [
        for (final weight in [0.6, 0.6, 0.8, 1.0]) closeTo(weight, 1e-12),
      ],
    );
  });

  test('how much it was liked decides its light', () {
    expect(tunnelEventGlow(0), 0.7);
    expect(
      [
        for (final stars in [0.5, 1.0, 2.5, 5.0]) tunnelEventGlow(stars),
      ],
      [
        for (final glow in [0.55, 0.6, 0.75, 1.0]) closeTo(glow, 1e-12),
      ],
    );
    // Out of range counts as the nearest rating, below nothing as none.
    expect(tunnelEventGlow(9), 1);
    expect(tunnelEventGlow(-1), 0.7);
  });

  test('company settles a tie, then recordings and photos', () {
    expect(tunnelEventEdge(), 0);
    expect(tunnelEventEdge(peopleCount: 1), tunnelEventEdge(peopleCount: 9));
    expect(tunnelEventEdge(mediaCount: 1), closeTo(0.03, 1e-12));
    expect(
      tunnelEventEdge(mediaCount: 50),
      lessThan(tunnelEventEdge(peopleCount: 1)),
    );
    expect(tunnelEventEdge(mediaCount: -2), 0);
  });

  test('withMark sets one mark and keeps everything else', () {
    final sources = penguinTunnelSources(marks: {'snow': TunnelMark.quiet});
    final marked = sources
        .withMark('liftoff', TunnelMark.mattered)
        .withMark('snow', TunnelMark.none);
    expect(marked.marks, {
      'snow': TunnelMark.none,
      'liftoff': TunnelMark.mattered,
    });
    expect(sources.marks, {'snow': TunnelMark.quiet});
    expect(marked.now, sources.now);
    expect(marked.projects, same(sources.projects));
    expect(marked.people, same(sources.people));
    expect(marked.events, same(sources.events));
    expect(marked.goalByDay, same(sources.goalByDay));
  });

  group('buildTunnelYear', () {
    test('an empty year is fifty-two routine weeks of open space', () {
      final year = _build();
      expect(year.now, _now);
      expect(year.weeks, hasLength(52));
      expect(year.currents, isEmpty);
      expect(year.moments, isEmpty);
      for (final week in year.weeks) {
        expect(week.weight, 0.18);
        expect(week.unmarkedWeight, 0.18);
        expect(week.goalLevel, tunnelNeutralGoalLevel);
        expect(week.goalValue, isNull);
      }
    });

    test('builds the same year from the same sources', () {
      final a = penguinTunnelYear();
      final b = penguinTunnelYear();
      expect(a.currents.map((c) => c.id), [
        // The threads, the busiest first, then what runs beside them.
        'colony',
        'habitat',
        'family',
        'kitchen',
        'swimming',
        'reading',
        'choir',
        'radio',
        'expeditions',
        'weekends',
        'sardine-run',
        'scrubber',
        'waddle',
        'iceberg',
        'colony-talk',
        'ice-shelf',
        'pebble',
        'flaps',
        'krill',
      ]);
      expect(b.currents.map((c) => c.home), a.currents.map((c) => c.home));
      expect(
        a.moments.where((m) => m.isSummary).map((m) => m.id),
        unorderedEquals([
          'waddle',
          'colony-talk',
          'scrubber',
          'ice-shelf',
          'iceberg',
        ]),
      );
    });

    test('keeps only the events of the year, oldest first', () {
      final year = _build(
        events: [
          _event('recent', DateTime(2026, 12, 20)),
          _event('tomorrow', DateTime(2026, 12, 23)),
          _event('long-ago', DateTime(2025, 6)),
          _event('spring', DateTime(2026, 4, 4)),
        ],
      );
      expect(year.moments.map((m) => m.id), ['spring', 'recent']);
    });

    test('carries an event over as a moment', () {
      final year = _build(
        events: [
          TunnelEventSource(
            id: 'seals',
            at: DateTime(2026, 11, 5, 6),
            title: 'The far shelf at sunrise',
            oneLiner: 'Eleven seals before breakfast.',
            summary: 'Four hours at the far shelf.',
            mediaCount: 6,
            color: _pink,
          ),
          _event('bare', DateTime(2026, 11, 6)),
        ],
      );
      final seals = _moment(year, 'seals');
      expect(seals.title, 'The far shelf at sunrise');
      expect(seals.cue, 'Eleven seals before breakfast.');
      expect(seals.body, 'Four hours at the far shelf.');
      expect(seals.weight, 0.5);
      expect(seals.edge, closeTo(0.09, 1e-12));
      expect(seals.color, _pink);
      expect(seals.isSummary, isFalse);
      expect(seals.currentId, isNull);
      expect(_moment(year, 'bare').cue, '');
      expect(_moment(year, 'bare').body, isNull);
    });

    group('projects', () {
      test('an event hangs on the project of its linked task', () {
        final year = _build(
          projects: [_project('waddle')],
          events: [
            _event('liftoff', DateTime(2026, 12, 10), projectId: 'waddle'),
            _event('stray', DateTime(2026, 12, 11), projectId: 'unknown'),
          ],
        );
        expect(_moment(year, 'liftoff').currentId, 'waddle');
        expect(_moment(year, 'stray').currentId, isNull);
      });

      test('lights each week relative to its own busiest week', () {
        final year = _build(
          projects: [
            _project('big', seconds: {0: 20 * _hour, 1: 40 * _hour}),
            _project('small', seconds: {0: 2 * _hour, 1: _hour}),
          ],
        );
        expect(_current(year, 'big').intensity.take(3), [0.5, 1, 0]);
        expect(_current(year, 'small').intensity.take(3), [1, 0.5, 0]);
        expect(_current(year, 'big').kind, TunnelCurrentKind.project);
        expect(_current(year, 'big').name, 'Project big');
        expect(_current(year, 'big').color, _blue);
      });

      test('begins when it did, also before the year', () {
        final year = _build(
          projects: [
            _project('old', createdAt: DateTime(2024, 3)),
            _project(
              'new',
              createdAt: DateTime(2026, 9),
              endedAt: DateTime(2026, 11),
            ),
          ],
        );
        expect(_current(year, 'old').start, DateTime(2024, 3));
        expect(_current(year, 'old').end, isNull);
        expect(_current(year, 'new').start, DateTime(2026, 9));
        expect(_current(year, 'new').end, DateTime(2026, 11));
      });

      test('leaves out a project with nothing to show', () {
        final year = _build(
          projects: [
            _project('idle', seconds: const {}),
            _project(
              'done-long-ago',
              seconds: const {},
              endedAt: DateTime(2025, 2),
              completed: true,
            ),
          ],
        );
        expect(year.currents, isEmpty);
      });

      test('an event is enough to draw one', () {
        final year = _build(
          projects: [_project('idle', seconds: const {})],
          people: [_person('pebble')],
          events: [
            _event(
              'meeting',
              DateTime(2026, 12, 10),
              projectId: 'idle',
              personIds: ['pebble'],
            ),
          ],
        );
        expect(year.currents.map((c) => c.id), ['idle', 'pebble']);
        expect(_moment(year, 'meeting').currentId, 'idle');
        expect(_current(year, 'pebble').joins.single.hostId, 'idle');
      });

      test('an event whose project is not drawn hangs on the person', () {
        final year = _build(
          projects: [
            for (var i = 0; i < tunnelMaxProjectCurrents; i++) _project('p$i'),
            _project('idle', seconds: const {}),
          ],
          people: [_person('pebble')],
          events: [
            _event(
              'meeting',
              DateTime(2026, 12, 10),
              projectId: 'idle',
              personIds: ['pebble'],
            ),
          ],
        );
        expect(_moment(year, 'meeting').currentId, 'pebble');
        expect(_current(year, 'pebble').joins, isEmpty);
      });

      test('draws the ten with the most time, in order of their start', () {
        final year = _build(
          projects: [
            for (var i = 1; i <= 12; i++)
              _project(
                'p${i.toString().padLeft(2, '0')}',
                seconds: {0: i * _hour},
                createdAt: DateTime(2026, 6, 13 - i),
              ),
          ],
        );
        expect(year.currents, hasLength(tunnelMaxProjectCurrents));
        expect(year.currents.map((c) => c.id), [
          for (var i = 12; i >= 3; i--) 'p${i.toString().padLeft(2, '0')}',
        ]);
      });

      test('a finished project leaves a summary where it ended', () {
        final year = _build(
          projects: [
            _project(
              'waddle',
              seconds: {40: 10 * _hour},
              createdAt: DateTime(2026, 2, 2),
              endedAt: DateTime(2026, 5, 14),
              completed: true,
              oneLiner: 'Launched a week late.',
              summary: 'Fifteen weeks to lift-off.',
            ),
            _project(
              'sardine-run',
              seconds: {0: 30 * _hour, 1: 10 * _hour},
            ),
            _project(
              'shelved',
              endedAt: DateTime(2026, 8),
            ),
          ],
        );
        final summary = _moment(year, 'waddle');
        expect(summary.isSummary, isTrue);
        expect(summary.summaryKind, TunnelCurrentKind.project);
        expect(summary.at, DateTime(2026, 5, 14));
        expect(summary.currentId, 'waddle');
        expect(summary.title, 'Project waddle');
        expect(summary.cue, 'Launched a week late.');
        expect(summary.body, 'Fifteen weeks to lift-off.');
        expect(
          summary.span,
          DateTime(2026, 5, 14).difference(DateTime(2026, 2, 2)),
        );
        // A quarter of the busiest project's time: 0.5 + 0.1 * 10 / 40.
        expect(summary.weight, closeTo(0.85, 1e-12));
        // Archived without being completed: its current ends, no summary.
        expect(year.moments, hasLength(1));
        expect(_current(year, 'shelved').end, DateTime(2026, 8));
      });

      test('a finished project with no recorded time still gets one', () {
        final year = _build(
          projects: [
            _project(
              'quiet',
              seconds: const {},
              createdAt: DateTime(2026, 3),
              endedAt: DateTime(2026, 4),
              completed: true,
            ),
          ],
        );
        expect(_moment(year, 'quiet').weight, 0.8);
        expect(_moment(year, 'quiet').cue, '');
        expect(_current(year, 'quiet').intensity, everyElement(0));
      });
    });

    group('trips', () {
      TunnelProjectSource trip(
        String id, {
        DateTime? createdAt,
        DateTime? endedAt,
      }) => _project(
        id,
        seconds: const {},
        isTrip: true,
        categoryId: 'expeditions',
        createdAt: createdAt ?? DateTime(2026, 10),
        endedAt: endedAt,
        completed: endedAt != null,
      );

      test('take the events of their category while they are open', () {
        final year = _build(
          projects: [trip('ice-shelf', endedAt: DateTime(2026, 11, 20))],
          events: [
            _event('early', DateTime(2026, 9, 20), categoryId: 'expeditions'),
            _event(
              'ridge',
              DateTime(2026, 10, 28, 12),
              categoryId: 'expeditions',
            ),
            _event(
              'seals',
              DateTime(2026, 11, 5, 12),
              categoryId: 'expeditions',
            ),
            _event('late', DateTime(2026, 11, 25), categoryId: 'expeditions'),
            _event('other', DateTime(2026, 10, 30), categoryId: 'colony'),
            _event('filed-nowhere', DateTime(2026, 10, 30)),
          ],
        );
        expect(_moment(year, 'ridge').currentId, 'ice-shelf');
        expect(_moment(year, 'seals').currentId, 'ice-shelf');
        for (final id in ['early', 'late', 'other', 'filed-nowhere']) {
          expect(_moment(year, id).currentId, isNull, reason: id);
        }
        expect(_current(year, 'ice-shelf').kind, TunnelCurrentKind.trip);
        expect(_moment(year, 'ice-shelf').summaryKind, TunnelCurrentKind.trip);
      });

      test('the project of an event wins over the trip', () {
        final year = _build(
          projects: [trip('ice-shelf'), _project('waddle')],
          events: [
            _event(
              'ridge',
              DateTime(2026, 10, 28),
              categoryId: 'expeditions',
              projectId: 'waddle',
            ),
          ],
        );
        expect(_moment(year, 'ridge').currentId, 'waddle');
      });

      test('one added afterwards begins with its first event', () {
        final first = DateTime(2026, 7, 10);
        final year = _build(
          projects: [
            _project(
              'ice-shelf',
              seconds: const {},
              isTrip: true,
              createdAt: DateTime(2026, 12, 20),
              firstEventAt: first,
            ),
          ],
          events: [
            _event('last', DateTime(2026, 7, 24), projectId: 'ice-shelf'),
            _event('first', first, projectId: 'ice-shelf'),
          ],
        );
        for (final id in ['first', 'last']) {
          expect(_moment(year, id).currentId, 'ice-shelf', reason: id);
        }
        final current = _current(year, 'ice-shelf');
        expect(current.start, first);
        // The stream is lit where the memory hangs on it.
        final tau = year.weeksBack(DateTime(2026, 7, 24));
        expect(
          TunnelCurrentPath.forYear(year)['ice-shelf']!.presenceAt(tau),
          1,
        );
      });

      test('are under way from their first event to their last', () {
        final year = _build(
          projects: [trip('ice-shelf')],
          events: [
            _event(
              'ridge',
              DateTime(2026, 10, 28, 12),
              categoryId: 'expeditions',
            ),
            _event(
              'seals',
              DateTime(2026, 11, 5, 12),
              categoryId: 'expeditions',
            ),
          ],
        );
        // 28 October is in week 7, 5 November in week 6.
        final intensity = _current(year, 'ice-shelf').intensity;
        expect(intensity[5], 0);
        expect(intensity[6], 1);
        expect(intensity[7], 1);
        expect(intensity[8], 0);
        // Base 0.18, one bare event 0.5, trip under way 0.25.
        expect(year.weeks[6].weight, closeTo(0.93, 1e-12));
        expect(year.weeks[7].weight, closeTo(0.93, 1e-12));
        expect(year.weeks[5].weight, 0.18);
        expect(year.weeks[8].weight, 0.18);
      });

      test('the trip created last wins an event two could take', () {
        final year = _build(
          projects: [
            trip('first', createdAt: DateTime(2026, 10)),
            trip('second', createdAt: DateTime(2026, 10, 15)),
            // A project in the same category is not a trip.
            _project('plain', categoryId: 'expeditions'),
          ],
          events: [
            _event('before', DateTime(2026, 10, 10), categoryId: 'expeditions'),
            _event('after', DateTime(2026, 10, 20), categoryId: 'expeditions'),
          ],
        );
        expect(_moment(year, 'before').currentId, 'first');
        expect(_moment(year, 'after').currentId, 'second');
      });
    });

    group('people', () {
      test('are in contact through check-ins and shared events', () {
        final year = _build(
          people: [
            _person('pebble', [DateTime(2026, 8, 15), DateTime(2025, 3)]),
            _person('flaps'),
            _person('krill'),
          ],
          events: [
            _event(
              'dinner',
              DateTime(2026, 5, 16),
              personIds: ['flaps', 'stranger'],
            ),
          ],
        );
        expect(year.currents.map((c) => c.id), ['flaps', 'pebble']);
        expect(_current(year, 'pebble').contacts, [DateTime(2026, 8, 15)]);
        expect(_current(year, 'flaps').contacts, [DateTime(2026, 5, 16)]);
        expect(_current(year, 'flaps').kind, TunnelCurrentKind.person);
        expect(_current(year, 'flaps').name, 'Penguin flaps');
        expect(_current(year, 'flaps').color, _mint);
        expect(_moment(year, 'dinner').currentId, 'flaps');
      });

      test('contacts are listed oldest first', () {
        final year = _build(
          people: [
            _person('pebble', [DateTime(2026, 8, 15), DateTime(2026, 2)]),
          ],
          events: [
            _event('picnic', DateTime(2026, 4, 4), personIds: ['pebble']),
          ],
        );
        expect(_current(year, 'pebble').contacts, [
          DateTime(2026, 2),
          DateTime(2026, 4, 4),
          DateTime(2026, 8, 15),
        ]);
      });

      test('draws the six with the most contact', () {
        final year = _build(
          people: [
            for (var i = 1; i <= 8; i++)
              _person('p$i', [
                for (var n = 0; n < i; n++) DateTime(2026, 6, 1 + n),
              ]),
          ],
          events: [
            _event('with-p1', DateTime(2026, 7), personIds: ['p1', 'p8']),
          ],
        );
        expect(year.currents.map((c) => c.id), [
          'p8',
          'p7',
          'p6',
          'p5',
          'p4',
          'p3',
        ]);
        // The first tagged person with a current takes the moment.
        expect(_moment(year, 'with-p1').currentId, 'p8');
      });

      test('run alongside a project between their shared events', () {
        final year = _build(
          projects: [_project('waddle')],
          people: [_person('flaps')],
          events: [
            _event(
              'liftoff',
              DateTime(2026, 5, 13),
              projectId: 'waddle',
              personIds: ['flaps'],
            ),
            _event(
              'clearance',
              DateTime(2026, 3, 20),
              projectId: 'waddle',
              personIds: ['flaps'],
            ),
            _event('dinner', DateTime(2026, 5, 16), personIds: ['flaps']),
          ],
        );
        final join = _current(year, 'flaps').joins.single;
        expect(join.hostId, 'waddle');
        expect(join.from, DateTime(2026, 3, 20));
        expect(join.to, DateTime(2026, 5, 13));
        expect(join.strength, 1);
        // The project takes the moment before the person does.
        expect(_moment(year, 'liftoff').currentId, 'waddle');
      });

      test('run alongside a trip for all of it', () {
        final year = _build(
          projects: [
            _project(
              'ice-shelf',
              seconds: const {},
              isTrip: true,
              categoryId: 'expeditions',
              createdAt: DateTime(2026, 10),
            ),
          ],
          people: [_person('pebble')],
          events: [
            _event('ridge', DateTime(2026, 10, 28), categoryId: 'expeditions'),
            _event(
              'seals',
              DateTime(2026, 11, 5),
              categoryId: 'expeditions',
              personIds: ['pebble'],
            ),
            _event('feast', DateTime(2026, 11, 11), categoryId: 'expeditions'),
          ],
        );
        final join = _current(year, 'pebble').joins.single;
        expect(join.hostId, 'ice-shelf');
        expect(join.from, DateTime(2026, 10, 28));
        expect(join.to, DateTime(2026, 11, 11));
      });
    });

    group('marks', () {
      final sources = TunnelSources(
        now: _now,
        projects: [
          _project(
            'waddle',
            createdAt: DateTime(2026, 2, 2),
            endedAt: DateTime(2026, 5, 14),
            completed: true,
          ),
        ],
        events: [
          _event('snow', DateTime(2026, 12, 18)),
          _event('market', DateTime(2026, 12, 19), mediaCount: 1),
        ],
      );

      test('"This one mattered" deepens the week of its moment', () {
        final year = buildTunnelYear(
          sources.withMark('snow', TunnelMark.mattered),
        );
        expect(_moment(year, 'snow').mark, TunnelMark.mattered);
        expect(_moment(year, 'market').mark, TunnelMark.none);
        // 0.18, the first of the two in full and the other half.
        expect(year.weeks[0].unmarkedWeight, closeTo(0.93, 1e-12));
        expect(year.weeks[0].weight, closeTo(2.13, 1e-12));
        expect(year.weeks[1].weight, year.weeks[1].unmarkedWeight);
      });

      test('"Keep this quiet" leaves the week its room', () {
        final year = buildTunnelYear(
          sources.withMark('market', TunnelMark.quiet),
        );
        expect(_moment(year, 'market').isQuiet, isTrue);
        expect(year.weeks[0].weight, year.weeks[0].unmarkedWeight);
      });

      test('a summary takes the mark set on its project', () {
        final year = buildTunnelYear(
          sources.withMark('waddle', TunnelMark.mattered),
        );
        expect(_moment(year, 'waddle').mark, TunnelMark.mattered);
        final week = year.weeksBack(DateTime(2026, 5, 14)).floor();
        expect(
          year.weeks[week].weight,
          closeTo(year.weeks[week].unmarkedWeight + 1.2, 1e-12),
        );
      });
    });

    group('ratings', () {
      TunnelYear yearOf(List<TunnelEventSource> events) =>
          buildTunnelYear(TunnelSources(now: _now, events: events));
      TunnelEventSource rated(
        String id, {
        EventNovelty? novelty,
        double stars = 0,
        int day = 18,
      }) => TunnelEventSource(
        id: id,
        at: DateTime(2026, 12, day),
        title: id,
        novelty: novelty,
        stars: stars,
      );

      test('novelty gives room and stars give light, each on its own', () {
        final year = yearOf([
          rated('dinner', novelty: EventNovelty.routine, stars: 5),
          rated('trip', novelty: EventNovelty.firstTime, stars: 1, day: 5),
        ]);
        final dinner = _moment(year, 'dinner');
        final trip = _moment(year, 'trip');
        expect((dinner.weight, dinner.glow), (0.2, 1.0));
        expect((trip.weight, trip.glow), (1.0, 0.6));
      });

      test('one first time outweighs a week full of routine', () {
        final routine = yearOf([
          for (var i = 0; i < 40; i++)
            rated('r$i', novelty: EventNovelty.routine),
        ]);
        final first = yearOf([rated('f', novelty: EventNovelty.firstTime)]);
        expect(first.weeks[0].weight, closeTo(1.18, 1e-12));
        expect(routine.weeks[0].weight, lessThan(0.6));
      });

      test('a finished project takes more room than most events, and still '
          'lets one with a photo come up first', () {
        final year = buildTunnelYear(
          TunnelSources(
            now: _now,
            projects: [
              _project(
                'waddle',
                createdAt: DateTime(2026, 2, 2),
                endedAt: DateTime(2026, 5, 14),
                completed: true,
              ),
            ],
            events: [
              TunnelEventSource(
                id: 'snow',
                at: DateTime(2026, 5, 13),
                title: 'snow',
                photoPath: '/snow.jpg',
              ),
            ],
          ),
        );
        final summary = _moment(year, 'waddle');
        expect(summary.weight, inInclusiveRange(0.8, 1.0));
        expect(
          tunnelMomentRank(summary),
          lessThan(tunnelMomentRank(_moment(year, 'snow'))),
        );
      });
    });

    group('the scene goal', () {
      Map<DateTime, num> days(Map<int, num> byWeek) => {
        for (final entry in byWeek.entries)
          for (var day = 1; day <= 7; day++)
            DateTime(2026, 12, 22 - 7 * entry.key - day): entry.value,
      };

      test('reads each week against a strong week of the year', () {
        final year = _build(goalByDay: days({0: 10000, 1: 5000, 2: 2000}));
        expect(year.weeks[0].goalValue, 10000);
        expect(year.weeks[1].goalValue, 5000);
        expect(year.weeks[2].goalValue, 2000);
        expect(year.weeks[0].goalLevel, 1);
        expect(year.weeks[1].goalLevel, 0.5);
        expect(year.weeks[2].goalLevel, 0.2);
        // A week with no reading takes the year's middle, and says so.
        expect(year.weeks[3].goalValue, isNull);
        expect(year.weeks[3].goalLevel, 0.5);
      });

      test('a week above the strong week is simply full', () {
        final year = _build(
          goalByDay: days({
            for (var week = 0; week < 20; week++) week: 4000,
            20: 30000,
          }),
        );
        expect(year.weeks[20].goalLevel, 1);
        expect(year.weeks[0].goalLevel, 1);
      });

      test('averages the days it has and ignores days outside the year', () {
        final year = _build(
          goalByDay: {
            // The first instant of week 0 still belongs to its day.
            DateTime(2026, 12, 15): 6000,
            DateTime(2026, 12, 16, 23, 59): 8000,
            DateTime(2026, 12, 25): 99999,
            DateTime(2025, 6): 99999,
          },
        );
        expect(year.weeks[0].goalValue, 7000);
        expect(year.weeks[0].goalLevel, 1);
        expect(
          year.weeks.skip(1).map((w) => w.goalValue),
          everyElement(isNull),
        );
      });

      test('leaves today out of the average: it is not over yet', () {
        final year = buildTunnelYear(
          TunnelSources(
            // As the repository has it: the start of tomorrow, and days
            // keyed as midnight UTC.
            now: DateTime(2026, 12, 23),
            goalByDay: {
              DateTime.utc(2026, 12, 20): 8000,
              DateTime.utc(2026, 12, 21): 6000,
              DateTime.utc(2026, 12, 22): 400,
            },
          ),
        );
        expect(year.weeks.first.goalValue, 7000);
      });

      test('counts a habit as often as it was done, today included', () {
        TunnelYear habit(Map<DateTime, num> byDay) => buildTunnelYear(
          TunnelSources(
            now: DateTime(2026, 12, 23),
            goal: const TunnelGoal(id: 'g', unit: TunnelGoalUnit.timesAWeek),
            goalByDay: byDay,
          ),
        );
        final year = habit({
          // The first week it was done in has only three days.
          for (final day in [12, 13, 14]) DateTime.utc(2026, 12, day): 1,
          for (final day in [16, 17, 18, 19, 20, 21])
            DateTime.utc(2026, 12, day): 1,
          DateTime.utc(2026, 12, 22): 0,
        });
        expect(year.weeks[0].goalValue, 6);
        expect(year.weeks[1].goalValue, 3);
        expect(year.weeks[2].goalValue, isNull);
        // The light still compares days: both weeks missed none.
        expect(year.weeks[0].goalLevel, 1);
        expect(year.weeks[1].goalLevel, 1);
        final begunToday = habit({DateTime.utc(2026, 12, 22): 1});
        expect(begunToday.weeks[0].goalValue, 1);
        expect(begunToday.weeks[0].goalLevel, 0.5);
      });

      test('compares readings below zero where less is more', () {
        final year = buildTunnelYear(
          TunnelSources(
            now: _now,
            goal: const TunnelGoal(id: 'g', lessIsMore: true),
            goalByDay: days({0: -10, 1: -5}),
          ),
        );
        expect(year.weeks[0].goalLevel, 1);
        expect(year.weeks[1].goalLevel, 0);
        expect(year.weeks[2].goalLevel, 0.5);
      });

      test('stays neutral when every reading is zero', () {
        final year = _build(goalByDay: days({0: 0, 1: 0}));
        expect(year.weeks[0].goalValue, 0);
        expect(year.weeks.map((w) => w.goalLevel), everyElement(0.5));
      });
    });

    group('threads', () {
      test('all of a category’s time sets its width, on one scale', () {
        final year = _build(
          categories: [
            _category('work', seconds: {0: 40 * _hour, 1: 10 * _hour}),
            _category('garden', place: 1, seconds: {1: 4 * _hour}),
          ],
          projects: [
            _project('p', categoryId: 'work', seconds: {0: 5 * _hour}),
          ],
        );
        final work = _current(year, 'work');
        expect(work.kind, TunnelCurrentKind.thread);
        expect(work.intensity.take(3), [1, 0.25, 0]);
        // Against the busiest week of any thread, so the two compare.
        expect(_current(year, 'garden').intensity[1], 0.1);
      });

      test('a category that held nothing this year is not drawn', () {
        final year = _build(
          categories: [
            _category('empty'),
            _category('events', place: 1),
            _category('projects', place: 2),
          ],
          projects: [_project('p', categoryId: 'projects')],
          events: [
            _event('e', DateTime(2026, 12), categoryId: 'events'),
          ],
        );
        expect(
          [
            for (final current in year.currents)
              if (current.kind == TunnelCurrentKind.thread) current.id,
          ],
          ['events', 'projects'],
        );
        expect(_current(year, 'events').intensity, everyElement(0));
      });

      test('the busiest take the light, and the rest stay faint', () {
        final year = _build(
          categories: [
            for (var i = 0; i < tunnelMaxBrightThreads + 2; i++)
              _category('c$i', place: i, seconds: {0: (i + 1) * _hour}),
          ],
        );
        expect(
          [
            for (final current in year.currents)
              if (current.yearLight.single < 1) current.id,
          ],
          ['c1', 'c0'],
        );
      });

      test('its place alone decides where it runs', () {
        final alone = _build(
          categories: [
            _category('work', place: 3, seconds: {0: _hour}),
          ],
        );
        final among = _build(
          categories: [
            for (var i = 0; i < 6; i++)
              _category(i == 3 ? 'work' : 'c$i', place: i, seconds: {0: 60}),
          ],
        );
        expect(_current(among, 'work').home, _current(alone, 'work').home);
      });

      test(
        'an event sits by its project, else its category, else a person',
        () {
          final year = _build(
            categories: [
              _category('work', seconds: {0: _hour}),
            ],
            projects: [_project('p', categoryId: 'work')],
            people: [_person('pebble')],
            events: [
              for (final (id, project, category) in [
                ('on project', 'p', 'work'),
                ('in category', null, 'work'),
                ('with person', null, null),
              ])
                _event(
                  id,
                  DateTime(2026, 12),
                  projectId: project,
                  categoryId: category,
                  personIds: const ['pebble'],
                ),
            ],
          );
          expect(_moment(year, 'on project').currentId, 'p');
          expect(_moment(year, 'in category').currentId, 'work');
          expect(_moment(year, 'with person').currentId, 'pebble');
        },
      );

      test('a project never lies on its thread, wherever that runs', () {
        for (var place = 0; place < 48; place++) {
          final year = _build(
            categories: [_category('work', place: place)],
            projects: [
              for (final id in [
                // None of the derived spots fits beside place 11.
                '00000000-0000-4000-8000-000000000c31',
                for (var i = 0; i < 9; i++) 'p$i',
              ])
                _project(id, categoryId: 'work'),
            ],
          );
          for (final current in year.currents) {
            if (current.kind == TunnelCurrentKind.thread) continue;
            final reason = '${current.id} at place $place';
            expect(
              current.branch.distance,
              inInclusiveRange(20, 60),
              reason: reason,
            );
            expect(
              current.home.distance,
              inInclusiveRange(60, 230),
              reason: reason,
            );
          }
        }
      });

      test('a project without a category runs on its own', () {
        final current = _current(_build(projects: [_project('p')]), 'p');
        expect(current.threadId, isNull);
        expect(current.branch, Offset.zero);
      });
    });

    test('streams run beside their thread, and people have a region', () {
      final year = penguinTunnelYear();
      final byId = {for (final c in year.currents) c.id: c};
      for (final current in year.currents) {
        expect(current.home.distance, inInclusiveRange(60, 230));
        switch (current.kind) {
          case TunnelCurrentKind.thread:
            expect(current.threadId, isNull);
          case TunnelCurrentKind.project:
          case TunnelCurrentKind.trip:
            final thread = byId[current.threadId]!;
            expect(thread.kind, TunnelCurrentKind.thread);
            expect(current.home, thread.home + current.branch);
            expect(
              current.branch.distance,
              inInclusiveRange(20, 60),
              reason: current.id,
            );
          case TunnelCurrentKind.person:
            expect(current.home.dx, greaterThan(0), reason: current.id);
            expect(current.home.dy, greaterThan(0), reason: current.id);
        }
      }
      expect({
        for (final c in year.currents) c.home,
      }, hasLength(year.currents.length));
    });

    group('check-ins', () {
      // The days of one week of the tunnel.
      DateTime day(int i) => DateTime(2026, 12, 15 + i, 20);

      Map<String, TunnelMoment> moments(
        List<TunnelCheckInSource> checkIns, {
        List<TunnelEventSource> events = const [],
        List<TunnelPersonSource> people = const [],
        Map<String, TunnelMark> marks = const {},
      }) => {
        for (final moment in _build(
          checkIns: checkIns,
          events: events,
          people: people,
          marks: marks,
        ).moments)
          moment.id: moment,
      };
      Set<String> shown(Map<String, TunnelMoment> moments) => {
        for (final moment in moments.values)
          if (moment.checkIn != null && !moment.staysLight) moment.id,
      };

      test('two of a week show their words: the newest, unless one has more to '
          'say', () {
        final plain = [for (var i = 0; i < 4; i++) _said('d$i', day(i))];
        final newest = moments(plain);
        expect(newest, hasLength(4));
        expect(shown(newest), {'d3', 'd2'});
        expect(newest['d3']!.leadsWeek, isTrue);
        expect(newest['d2']!.leadsWeek, isFalse);

        // A day that also held an event, then a best moment, then a mark.
        final event = [_event('party', day(0))];
        expect(shown(moments(plain, events: event)), {'d0', 'd3'});
        final quoted = [
          ...plain.take(1),
          _said('d1', day(1), quote: 'It snowed.'),
          ...plain.skip(2),
        ];
        final best = moments(quoted, events: event);
        expect(shown(best), {'d1', 'd0'});
        expect(best['d1']!.leadsWeek, isTrue);
        final marked = moments(
          quoted,
          events: event,
          marks: {'d2': TunnelMark.mattered},
        );
        expect(shown(marked), {'d2', 'd1'});
        expect(marked['d2']!.leadsWeek, isTrue);
      });

      test('a quiet one, a hard talk, the planner on its own and one nobody '
          'wrote down stay lights and take no place', () {
        final all = moments(
          [
            _said('plain', day(0)),
            _said('quiet', day(5)),
            _said('strained', day(4), sentiment: CheckInSentiment.strained),
            _said('difficult', day(3), sentiment: CheckInSentiment.difficult),
            _said('planner', day(2), staysLight: true),
            _said('unheard', day(1), summary: null),
          ],
          marks: {'quiet': TunnelMark.quiet},
        );
        expect(all, hasLength(6));
        expect(shown(all), {'plain'});
        expect(all['plain']!.leadsWeek, isTrue);
        expect(all['unheard']!.title, 'Goal unheard');
        // The list of its day names it, and does not repeat what was said.
        expect(all['strained']!.title, 'Goal strained');
        expect(all['difficult']!.title, 'Goal difficult');
        // A talk that went well is no different from any other.
        expect(
          shown(
            moments([
              _said('warm', day(0), sentiment: CheckInSentiment.delightful),
            ]),
          ),
          {'warm'},
        );
      });

      test('two posts of a week show beside them, those with a photo first, '
          'and none before the day of joining', () {
        final own = [for (var i = 0; i < 4; i++) _said('d$i', day(i))];
        final posts = [
          for (var i = 0; i < 4; i++) penguinPost('p$i', day(i)),
        ];
        final all = moments([...own, ...posts]);
        expect(all, hasLength(8));
        expect(shown(all), {'d3', 'd2', 'p3', 'p2'});
        // A post never has a place before an event.
        expect(all['p3']!.leadsWeek, isFalse);
        expect(all['d3']!.leadsWeek, isTrue);

        final photos = [
          penguinPost('one', day(0), photoPath: '/1.jpg'),
          ...posts,
          penguinPost('two', day(1), photoPath: '/2.jpg'),
        ];
        expect(shown(moments(photos)), {'one', 'two'});
        final joined = penguinPost(
          'joined',
          day(0),
          kind: TunnelCheckInKind.joined,
        );
        expect(shown(moments([...photos, joined])), {'joined', 'two'});
      });

      test('of a category it shows its posts, two of a week as ever', () {
        final year = buildTunnelYear(
          TunnelSources(
            now: _now,
            categories: [_category('ice')],
            checkIns: [
              for (var i = 0; i < 4; i++)
                penguinPost('p$i', day(i), categoryId: 'ice'),
              penguinPost('other', day(5)),
              _said('own', day(5)),
            ],
          ),
          filter: const TunnelFilter(TunnelFilterKind.category, 'ice'),
        );
        final all = {for (final it in year.moments) it.id: it};
        expect(all.keys, unorderedEquals(['p0', 'p1', 'p2', 'p3']));
        expect(shown(all), {'p3', 'p2'});
      });

      test('ten years with 300 posts each leave all else as it is', () {
        final said = [
          for (var week = 0; week < 520; week++)
            _said(
              'own$week',
              _now.subtract(Duration(days: 7 * week + 3)),
            ),
        ];
        final posts = [
          for (var i = 0; i < 3000; i++)
            penguinPost(
              'p$i',
              _now.subtract(Duration(hours: 29 * i + 5)),
              photoPath: i.isEven ? '/$i.jpg' : null,
            ),
        ];
        TunnelYear build(List<TunnelCheckInSource> checkIns) =>
            buildTunnelYears(
              [
                for (var back = 0; back < 10; back++)
                  if (_now.subtract(Duration(days: 364 * back)) case final end)
                    TunnelSources(
                      now: end,
                      checkIns: [
                        for (final it in checkIns)
                          if (it.at.isBefore(end) &&
                              !it.at.isBefore(
                                end.subtract(const Duration(days: 364)),
                              ))
                            it,
                      ],
                    ),
              ],
              lifeWeeks: 520,
            );
        final all = {
          for (final it in build([...said, ...posts]).moments) it.id: it,
        };
        expect(all, hasLength(3520));
        final cards = shown(all);
        expect(cards.where((id) => id.startsWith('own')), hasLength(520));
        expect(
          cards.where((id) => id.startsWith('p')).length,
          inInclusiveRange(1000, 2 * 521),
        );
      });

      test('says the best moment, or the summary, or how it begins', () {
        final all = moments([
          _said('best', day(0), quote: 'It snowed.', ownWords: 'It snowed.'),
          _said('summary', day(1), ownWords: 'All of it.'),
          _said('typed', day(2), summary: null, ownWords: 'All of it.'),
        ]);
        expect(all['best']!.title, 'It snowed.');
        expect(all['summary']!.title, 'A summary.');
        expect(all['typed']!.title, 'All of it.');
      });

      test('sits beside the line of its person, and weighs nothing until it '
          'is marked', () {
        final said = [_said('call', day(1), personId: 'flaps')];
        final people = [
          _person('flaps', [day(1)]),
        ];
        TunnelYear year([Map<String, TunnelMark> marks = const {}]) =>
            _build(checkIns: said, people: people, marks: marks);
        expect(year().moments.single.currentId, 'flaps');
        expect(
          year().weeks.map((w) => w.weight),
          _build(people: people).weeks.map((w) => w.weight),
        );
        expect(
          year({'call': TunnelMark.mattered}).weeks[0].weight,
          greaterThan(year().weeks[0].weight),
        );
        // Without a line of theirs it floats on its own.
        expect(
          _build(checkIns: said).moments.single.currentId,
          isNull,
        );
      });

      test('outside the year is not there', () {
        expect(
          moments([
            _said('before', DateTime(2025, 11)),
            _said('after', DateTime(2027)),
          ]),
          isEmpty,
        );
      });

      test('shows another best moment once it is chosen, and only there', () {
        const chosen = AudioHighlight(
          source: AudioHighlightSource.user,
          quote: 'We stayed.',
        );
        final sources = TunnelSources(
          now: _now,
          checkIns: [
            _said('one', day(0), quote: 'It snowed.'),
            _said('two', day(1), quote: 'It snowed.'),
          ],
          marks: const {'one': TunnelMark.mattered},
        ).withHighlight('one', chosen);
        final all = {
          for (final m in buildTunnelYear(sources).moments) m.id: m,
        };
        expect(all['one']!.title, 'We stayed.');
        expect(all['one']!.mark, TunnelMark.mattered);
        expect(all['two']!.title, 'It snowed.');
      });
    });

    test(
      'a memory keeps its place, also once another best moment is chosen',
      () {
        final place = Geolocation(
          createdAt: DateTime(2026),
          latitude: 20,
          longitude: 30,
          geohashString: '',
        );
        final elsewhere = place.copyWith(latitude: 21);
        final said = _said('said', DateTime(2026, 12, 19));
        final year = buildTunnelYear(
          TunnelSources(
            now: _now,
            events: [
              TunnelEventSource(
                id: 'event',
                at: DateTime(2026, 12, 20),
                title: 'Snow',
                places: [place, elsewhere],
              ),
            ],
            checkIns: [
              TunnelCheckInSource(
                id: said.id,
                at: said.at,
                checkIn: said.checkIn,
                place: place,
              ),
            ],
          ).withHighlight(
            'said',
            const AudioHighlight(
              source: AudioHighlightSource.user,
              quote: 'We stayed.',
            ),
          ),
        );
        expect(_moment(year, 'event').places, [place, elsewhere]);
        expect(_moment(year, 'said').title, 'We stayed.');
        expect(_moment(year, 'said').places, [place]);
      },
    );

    test('builds a shorter year when asked', () {
      final year = buildTunnelYear(
        TunnelSources(
          now: _now,
          events: [
            _event('recent', DateTime(2026, 12, 20)),
            _event('autumn', DateTime(2026, 10)),
          ],
        ),
        weekCount: 4,
      );
      expect(year.weeks, hasLength(4));
      expect(year.moments.map((m) => m.id), ['recent']);
    });
  });

  group('narrowed', () {
    List<String> kept(TunnelFilterKind kind, String id) {
      final year = buildTunnelYear(
        penguinTunnelSources(checkIns: penguinCheckIns()),
        filter: TunnelFilter(kind, id),
      );
      return [
        for (final moment in year.moments)
          if (moment.checkIn == null && !moment.isSummary) moment.id,
      ];
    }

    test('to a person: what they were at, and what was said about them', () {
      final year = buildTunnelYear(
        penguinTunnelSources(checkIns: penguinCheckIns()),
        filter: const TunnelFilter(TunnelFilterKind.person, 'flaps'),
      );
      final checkIns = [
        for (final moment in year.moments)
          if (moment.checkIn case final checkIn?) (moment, checkIn),
      ];
      expect(checkIns, isNotEmpty);
      for (final (moment, checkIn) in checkIns) {
        expect(checkIn.name, 'Sir Flaps-a-Lot');
        // It is what the view is about, so it has words and room.
        expect(moment.staysLight, isFalse);
        expect(moment.weight, greaterThan(0));
      }
      // Nobody else runs along, also where others were at the same event.
      for (final id in ['flaps', 'pebble', 'krill']) {
        final year = buildTunnelYear(
          penguinTunnelSources(),
          filter: TunnelFilter(TunnelFilterKind.person, id),
        );
        expect(
          {
            for (final current in year.currents)
              if (current.kind == TunnelCurrentKind.person) current.id,
          },
          {id},
        );
      }
      expect(kept(TunnelFilterKind.person, 'pebble'), contains('feast'));
      expect(kept(TunnelFilterKind.person, 'pebble'), isNot(contains('snow')));
    });

    test('to a project: its own moments and its own stream, on the thread it '
        'branches off', () {
      expect(kept(TunnelFilterKind.project, 'colony-talk'), ['rehearsal']);
      final year = buildTunnelYear(
        penguinTunnelSources(checkIns: penguinCheckIns()),
        filter: const TunnelFilter(TunnelFilterKind.project, 'colony-talk'),
      );
      final ids = {for (final current in year.currents) current.id};
      expect(ids, containsAll(['colony-talk', 'colony', 'flaps']));
      expect(ids, isNot(contains('waddle')));
      expect(year.moments.where((it) => it.checkIn != null), isEmpty);
    });

    test('to a category: what is filed in it, or in one of its projects', () {
      final colony = kept(TunnelFilterKind.category, 'colony');
      expect(colony, contains('rehearsal'));
      expect(colony, isNot(contains('feast')));
      final expeditions = kept(TunnelFilterKind.category, 'expeditions');
      expect(expeditions, contains('feast'));
      expect(expeditions, isNot(contains('rehearsal')));
    });

    test('to a month: what the whole year holds of it, and no more', () {
      final sources = penguinTunnelSources(checkIns: penguinCheckIns());
      final all = buildTunnelYear(sources);
      for (final month in [DateTime(2026, 11), DateTime(2026, 12)]) {
        final year = buildTunnelYear(
          sources,
          filter: TunnelFilter.month(month),
        );
        String look(TunnelMoment it) =>
            '${it.id} ${it.staysLight} ${it.weight} ${it.leadsWeek}';
        expect(year.moments, isNotEmpty);
        expect(year.moments.map(look), [
          for (final it in all.moments)
            if (it.at.month == month.month && it.at.year == month.year)
              look(it),
        ]);
      }
    });

    test('keeps the chart and the light of the whole year', () {
      final sources = penguinTunnelSources();
      final all = buildTunnelYear(sources);
      final one = buildTunnelYear(
        sources,
        filter: const TunnelFilter(TunnelFilterKind.person, 'krill'),
      );
      expect(one.daySeconds, all.daySeconds);
      expect(one.currents.map((it) => it.id), isNot(contains('colony')));
      expect(
        [for (final category in one.categories) (category.id, category.color)],
        [
          for (final it in all.currents)
            if (it.kind == TunnelCurrentKind.thread &&
                it.weekSeconds.any((seconds) => seconds > 0))
              (it.id, it.color),
        ],
      );
      expect(
        [for (final week in one.weeks) week.goalLevel],
        [for (final week in all.weeks) week.goalLevel],
      );
    });

    test('to a person: ends in how things are with them now', () {
      final sources = penguinTunnelSources();
      TunnelMoment? present(TunnelFilter? filter) => buildTunnelYear(
        sources,
        filter: filter,
      ).moments.where((it) => it.isPerson).firstOrNull;
      final pebble = present(
        const TunnelFilter(TunnelFilterKind.person, 'pebble'),
      )!;
      expect(pebble.id, 'pebble');
      expect(pebble.title, 'Pebble');
      expect(pebble.cue, 'Sings with you every week.');
      expect(pebble.body, 'You sing together. The far floe is next.');
      // The last thing of today, with room of its own, and nothing to mark.
      expect(sources.now.difference(pebble.at), const Duration(seconds: 1));
      expect(pebble.weight, greaterThan(0));
      expect(pebble.canMark, isFalse);
      expect(present(null), isNull);
      expect(
        present(const TunnelFilter(TunnelFilterKind.project, 'ice-shelf')),
        isNull,
      );
    });

    test('and one week with all that happened in it', () {
      final sources = penguinTunnelSources(checkIns: penguinCheckIns());
      final all = buildTunnelYear(sources);
      int weekOf(TunnelMoment moment) => all.weeksBack(moment.at).floor();
      const filter = TunnelFilter(TunnelFilterKind.person, 'krill');
      final snow = weekOf(all.moments.singleWhere((it) => it.id == 'snow'));
      final alone = buildTunnelYear(sources, filter: filter);
      final wider = buildTunnelYear(sources, filter: filter, alsoWeek: snow);
      Set<String> ids(TunnelYear year) => {
        for (final it in year.moments) it.id,
      };
      expect(ids(alone), isNot(contains('snow')));
      expect(ids(wider), {
        ...ids(alone),
        for (final it in all.moments)
          if (weekOf(it) == snow) it.id,
      });
      expect(all.isNarrowed, isFalse);
      expect(wider.isNarrowed, isTrue);
      // What was finished that week comes back as well.
      final done = weekOf(
        all.moments.singleWhere((it) => it.id == 'colony-talk'),
      );
      expect(ids(alone), isNot(contains('colony-talk')));
      expect(
        ids(buildTunnelYear(sources, filter: filter, alsoWeek: done)),
        contains('colony-talk'),
      );
      expect(wider.weeks[snow].weight, greaterThan(alone.weeks[snow].weight));

      // The check-ins that come back are lights and lines as in the year.
      final talk = weekOf(
        all.moments.firstWhere((it) => it.checkIn?.name == 'Ice journal'),
      );
      final back = buildTunnelYear(
        sources,
        filter: filter,
        alsoWeek: talk,
      ).moments.where((it) => it.checkIn?.name == 'Ice journal');
      expect(back, isNotEmpty);
      expect(back.map((it) => it.weight), everyElement(0));
    });

    test('memories say who and what they are about', () {
      final year = buildTunnelYear(
        penguinTunnelSources(checkIns: penguinCheckIns()),
      );
      List<(TunnelFilterKind, String)> about(TunnelMoment moment) => [
        for (final it in moment.about) (it.filter.kind, it.name),
      ];
      TunnelMoment of(String id) =>
          year.moments.singleWhere((it) => it.id == id);
      expect(about(of('market')), [(TunnelFilterKind.person, 'Pebble')]);
      expect(about(of('rehearsal')), [
        (TunnelFilterKind.person, 'Sir Flaps-a-Lot'),
        (TunnelFilterKind.project, 'Colony briefing'),
        (TunnelFilterKind.category, 'Colony'),
      ]);
      // A finished project: also who took part.
      expect(about(of('colony-talk')), about(of('rehearsal')));
      final said = year.moments.firstWhere(
        (it) => it.checkIn?.name == 'Sir Flaps-a-Lot',
      );
      expect(about(said), [(TunnelFilterKind.person, 'Sir Flaps-a-Lot')]);
    });

    test('to something it does not know leaves an empty year', () {
      expect(kept(TunnelFilterKind.person, 'nobody'), isEmpty);
    });
  });

  test('where less is more, the weeks with less are the bright ones', () {
    TunnelYear lit({required bool lessIsMore}) => buildTunnelYear(
      penguinTunnelSources().withGoal(
        TunnelGoal(id: 'g', title: 'Snacks', lessIsMore: lessIsMore),
        {
          for (var back = 1; back <= 70; back++)
            DateTime.utc(2026, 12, 22 - back): (back - 1) ~/ 7,
        },
      ),
    );
    final less = lit(lessIsMore: true);
    final more = lit(lessIsMore: false);
    expect(less.goal.title, 'Snacks');
    expect(less.weeks[0].goalLevel, 1);
    expect(less.weeks[9].goalLevel, 0);
    expect(less.weeks[2].goalLevel, greaterThan(less.weeks[6].goalLevel));
    expect(more.weeks[2].goalLevel, lessThan(more.weeks[6].goalLevel));
    // A week without a value is neither.
    expect(less.weeks[20].goalLevel, tunnelNeutralGoalLevel);
    expect(less.weeks[2].goalValue, 2);
  });
}
