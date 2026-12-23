import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/accent_hue_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

final _now = DateTime(2026, 12, 22);
const _blue = Color(0xFF7FA8FF);
const _pink = Color(0xFFF27DB5);
const _white = Color(0xFFFFFFFF);

TunnelWeek _week() => const TunnelWeek(
  weight: 1,
  unmarkedWeight: 1,
  goalLevel: 0.5,
  goalValue: null,
);

TunnelMoment _moment(
  String id,
  DateTime at, {
  String? currentId,
  bool isSummary = false,
  Color? color,
  String? photoPath,
}) => TunnelMoment(
  id: id,
  at: at,
  title: id,
  cue: '',
  weight: 0.5,
  currentId: currentId,
  isSummary: isSummary,
  color: color,
  photoPath: photoPath,
);

const _checkIn = TunnelCheckIn(
  kind: TunnelCheckInKind.goal,
  name: 'Ice journal',
  path: '/goals/details/coach/entries/said',
  summary: 'The choir stayed on.',
);

TunnelMoment _said(
  String id,
  DateTime at, {
  String? currentId,
  bool isLight = false,
  bool leadsWeek = false,
}) => TunnelMoment(
  id: id,
  at: at,
  title: id,
  cue: '',
  weight: 0,
  currentId: currentId,
  checkIn: _checkIn,
  isLight: isLight,
  leadsWeek: leadsWeek,
);

List<TunnelPlacedMoment> _place(List<TunnelMoment> moments) {
  final year = TunnelYear(
    now: _now,
    weeks: List.filled(52, _week()),
    currents: const [
      TunnelCurrent(
        id: 'waddle',
        name: 'Project Waddle',
        kind: TunnelCurrentKind.project,
        color: _blue,
        home: Offset(40, -150),
      ),
    ],
    moments: moments,
  );
  return placeTunnelMoments(
    year,
    TunnelCurrentPath.forYear(year),
    freeColor: _white,
  );
}

void main() {
  group('placeTunnelMoments', () {
    test('orders newest first and drops what lies outside the year', () {
      final placed = _place([
        _moment('old', DateTime(2026, 3)),
        _moment('b', DateTime(2026, 11)),
        _moment('a', DateTime(2026, 11)),
        _moment('new', DateTime(2026, 12, 20)),
        _moment('future', DateTime(2027)),
        _moment('ancient', DateTime(2025, 6)),
      ]);
      expect(placed.map((p) => p.moment.id), ['new', 'a', 'b', 'old']);
      expect(placed.first.tau, closeTo(2 / 7, 1e-9));
    });

    test('a free moment floats on its own, tinted by its category', () {
      final placed = _place([
        _moment('plain', DateTime(2026, 11)),
        _moment('tinted', DateTime(2026, 10), color: _pink),
        _moment('lost', DateTime(2026, 9), currentId: 'gone'),
      ]);
      expect(placed[0].color, _white);
      expect(placed[1].color, _pink);
      for (final moment in placed) {
        expect(moment.current, isNull);
        expect(moment.threadEnd, isNull);
        expect(moment.anchor.dx.abs(), lessThanOrEqualTo(95));
        expect(moment.anchor.dy, inInclusiveRange(-217, 232));
      }
      // The same id lands in the same place on every visit.
      expect(
        _place([_moment('plain', DateTime(2026, 11))]).single.anchor,
        placed[0].anchor,
      );
    });

    test('moments on a current hang beside it on alternating sides', () {
      final placed = _place([
        _moment('first', DateTime(2026, 11, 20), currentId: 'waddle'),
        _moment('second', DateTime(2026, 11, 10), currentId: 'waddle'),
      ]);
      for (final moment in placed) {
        expect(moment.current!.id, 'waddle');
        expect(moment.color, _blue);
        expect(moment.threadEnd, isNotNull);
        expect(moment.anchor.dy, inInclusiveRange(-217, 232));
      }
      // One to the right of the line, the next to the left.
      expect(placed[0].anchor.dx, greaterThan(placed[0].threadEnd!.dx));
      expect(placed[1].anchor.dx, lessThan(placed[1].threadEnd!.dx));
    });

    test('a summary card is wider and stays inside the frame', () {
      final placed = _place([
        for (var i = 0; i < 7; i++)
          _moment(
            'summary$i',
            DateTime(2026, 11, 20 - i),
            currentId: 'waddle',
            isSummary: i.isEven,
          ),
      ]);
      for (final moment in placed.where((p) => !p.isPoint)) {
        final half = moment.cardSize.width / 2;
        expect(moment.cardSize.width, moment.moment.isSummary ? 212 : 184);
        expect(moment.anchor.dx - half, greaterThanOrEqualTo(-195 + 8));
        expect(moment.anchor.dx + half, lessThanOrEqualTo(195 - 8));
      }
    });
  });

  test('a card with a photo has room for it', () {
    final placed = _place([
      _moment('plain', DateTime(2026, 11)),
      _moment('photo', DateTime(2026, 10), photoPath: '/a.jpg'),
    ]);
    expect(placed.map((p) => p.cardSize), [
      tunnelCardSize,
      tunnelPhotoCardSize,
    ]);
  });

  test('every memory lies at its own date, however full the days are', () {
    // Regression: one that found no room was moved up to half a year along
    // the path, so September turned up in May.
    final moments = [
      for (var i = 0; i < 300; i++)
        _moment(
          'm$i',
          _now.subtract(Duration(hours: 3 + i * 29)),
          photoPath: i % 3 == 0 ? '/a.jpg' : null,
        ),
      for (var i = 0; i < 40; i++)
        _moment('day$i', DateTime(2026, 5, 20, 12), photoPath: '/a.jpg'),
    ];
    final placed = _place(moments);
    expect(placed, hasLength(340));
    final depths = TunnelDepths(List.filled(52, 0.75));
    for (final it in placed) {
      expect(
        it.depthIn(depths) / 0.75,
        closeTo(_now.difference(it.moment.at).inMinutes / (7 * 24 * 60), 1e-9),
      );
    }
    final dates = placed.map((p) => p.moment.at).toList();
    expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
  });

  test('where the days are full the strongest get the cards, clear of each '
      'other, and the rest stay points', () {
    TunnelMoment photo(int i, {TunnelMark mark = TunnelMark.none}) =>
        TunnelMoment(
          id: 'm$i',
          at: DateTime(2026, 5, 20, 12),
          title: 'm$i',
          cue: '',
          weight: 0.3 + i / 100,
          photoPath: '/a.jpg',
          mark: mark,
        );
    final placed = _place([
      for (var i = 0; i < 20; i++) photo(i),
      photo(90, mark: TunnelMark.quiet),
    ]);
    final cards = placed.where((p) => !p.isPoint).toList();
    expect(cards.length, inInclusiveRange(2, tunnelMostCards));
    final weakest = cards.map((p) => p.moment.weight).reduce(math.min);
    final points = placed.where((p) => p.isCrowded);
    expect(points, hasLength(20 - cards.length));
    // A quiet one takes no room, and is not one that found none.
    expect(points.where((p) => p.moment.isQuiet), isEmpty);
    for (final point in points) {
      expect(point.moment.weight, lessThan(weakest));
    }
    for (final a in cards) {
      for (final b in cards) {
        if (identical(a, b)) continue;
        Rect rect(TunnelPlacedMoment p) => Rect.fromCenter(
          center: p.anchor,
          width: p.cardSize.width,
          height: p.cardSize.height,
        );
        expect(tunnelOverlap(rect(a), rect(b)), 0);
      }
    }
    // It never turns into a card, but takes a tap when near.
    final depths = TunnelDepths(List.filled(52, 0.75));
    final point = points.first;
    final at = tunnelLayout(
      placed,
      TunnelProjection(
        size: const Size(390, 844),
        cameraZ: point.depthIn(depths) - 0.3,
      ),
      depths,
    )[point.moment.id];
    expect(tunnelIsCard(at), isFalse);
    expect(tunnelIsOpenPoint(point, at), isTrue);
  });

  test('a finished project keeps its card among the events', () {
    final placed = _place([
      TunnelMoment(
        id: 'project',
        at: DateTime(2026, 5, 20),
        title: 'project',
        cue: '',
        weight: 0.6,
        isSummary: true,
      ),
      for (var i = 0; i < 12; i++)
        _moment('m$i', DateTime(2026, 5, 20), photoPath: '/a.jpg'),
    ]);
    expect(
      placed.singleWhere((p) => p.moment.isSummary).isCrowded,
      isFalse,
    );
  });

  group('a check-in', () {
    test('is a warm light beside the line it is about, however strong the '
        "line's own colour is", () {
      final placed = _place([
        _said('call', DateTime(2026, 11, 20), currentId: 'waddle'),
      ]).single;
      expect(placed.color, TunnelSceneHues.warm);
      expect(placed.current!.id, 'waddle');
      expect(placed.threadEnd, isNotNull);
      expect(placed.cardSize, tunnelCheckInCardSize);
      expect(placed.isPoint, isFalse);
    });

    test('that stays a light takes no room and is not one that found none', () {
      final placed = _place([
        _said('hard', DateTime(2026, 11, 20), isLight: true),
      ]).single;
      expect(placed.isPoint, isTrue);
      expect(placed.isCrowded, isFalse);
    });

    test('has a place before the plain events of a full day when it leads its '
        'week, and never before their photos', () {
      final day = DateTime(2026, 5, 20, 12);
      List<TunnelPlacedMoment> among({required bool leads, String? photo}) =>
          _place([
            for (var i = 0; i < 30; i++) _moment('m$i', day, photoPath: photo),
            _said('said', day, leadsWeek: leads),
          ]);
      bool hasCard(List<TunnelPlacedMoment> placed) =>
          !placed.singleWhere((p) => p.moment.id == 'said').isPoint;

      expect(hasCard(among(leads: true)), isTrue);
      expect(hasCard(among(leads: false)), isFalse);

      int photoCards(List<TunnelPlacedMoment> placed) =>
          placed.where((p) => p.moment.isEvent && !p.isPoint).length;
      expect(
        photoCards(among(leads: true, photo: '/a.jpg')),
        photoCards(among(leads: false, photo: '/a.jpg')),
      );
    });
  });

  test('a moment turns from a point into a card as it comes near', () {
    expect(tunnelCardNearness(0.2), 0);
    expect(tunnelCardNearness(0.44), 0);
    expect(tunnelCardNearness(0.51), closeTo(0.5, 1e-9));
    expect(tunnelCardNearness(0.58), closeTo(1, 1e-9));
    expect(tunnelCardNearness(1), 1);
  });

  final depths = TunnelDepths(List.filled(52, 0.75));

  group('tunnelLayout', () {
    final placed = _place([
      _moment('m', DateTime(2026, 12, 8), currentId: 'waddle'),
    ]);
    final z = depths.zOf(placed.single.tau);

    TunnelPlacement? at(double cameraZ, {Size size = tunnelDesignSize}) =>
        tunnelLayout(
          placed,
          TunnelProjection(size: size, cameraZ: cameraZ),
          depths,
        )['m'];

    test('in focus the card is full size and opaque', () {
      final card = at(z)!;
      // Words alone grow a little, into the middle of the free space.
      expect(card.scale, closeTo(1.4, 1e-9));
      expect(card.takeover, 1);
      expect(
        card.centre,
        const Offset(195, (780 + tunnelTopBand - tunnelBottomBand) / 2),
      );
      expect(card.card, 1);
      expect(card.opacity, 1);
      expect(card.depth, 0);
      expect(tunnelIsCard(card), isTrue);
    });

    test('scales with the screen', () {
      expect(
        at(z, size: const Size(780, 1560))!.scale,
        closeTo(2.8, 1e-9),
      );
    });

    test('is only a point of light, at its own place, while far away', () {
      final far = at(z - 5)!;
      expect(far.card, 0);
      expect(tunnelIsCard(far), isFalse);
      final q = TunnelProjection(
        size: tunnelDesignSize,
        cameraZ: z - 5,
      ).project(placed.single.anchor.dx, placed.single.anchor.dy, z);
      expect(far.centre, Offset(q.x, q.y));
      final appearing = at(z - 2.4)!;
      expect(appearing.opacity, inExclusiveRange(0, 1));
      expect(appearing.card, inExclusiveRange(0, 1));
    });

    test('leaves quickly once it has passed', () {
      expect(at(z + 0.1)!.opacity, 1);
      expect(at(z + 0.5)!.opacity, inExclusiveRange(0, 1));
      expect(at(z + 0.75), isNull);
    });

    test('is out of view past the far end', () {
      expect(
        tunnelLayout(
          _place([_moment('m', DateTime(2026, 6))]),
          TunnelProjection(size: tunnelDesignSize, cameraZ: 0),
          TunnelDepths(List.filled(52, 3)),
        ),
        isEmpty,
      );
    });

    test('keeps a card whole between the controls until it passes', () {
      const phone = Size(390, 844);
      for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g']) {
        final moments = _place([
          _moment(id, DateTime(2026, 12), photoPath: '/a.jpg'),
        ]);
        final card = tunnelLayout(
          moments,
          TunnelProjection(
            size: phone,
            cameraZ: depths.zOf(moments.single.tau) - 0.2,
          ),
          depths,
        )[id]!;
        final rect = Rect.fromCenter(
          center: card.centre,
          width: tunnelPhotoCardSize.width * card.scale,
          height: tunnelPhotoCardSize.height * card.scale,
        );
        expect(rect.left, greaterThanOrEqualTo(10 - 1e-9));
        expect(rect.right, lessThanOrEqualTo(380 + 1e-9));
        expect(rect.top, greaterThanOrEqualTo(tunnelTopBand - 1e-9));
        expect(rect.bottom, lessThanOrEqualTo(844 - tunnelBottomBand + 1e-9));
      }
    });

    test('even a tiny screen has room for the card', () {
      for (final size in const [Size(120, 80), Size(60, 500), Size.zero]) {
        final card = at(z, size: size)!;
        final half = tunnelCardSize.height * card.scale / 2;
        expect(card.centre.dy - half, greaterThanOrEqualTo(0));
        expect(card.centre.dy + half, lessThanOrEqualTo(size.height));
      }
    });

    test('a card under a nearer one waits as a point until it has gone', () {
      final pair = [
        for (final (id, tau) in [('near', 2.0), ('behind', 2.6)])
          TunnelPlacedMoment(
            moment: _moment(id, DateTime(2026, 12, 8)),
            tau: tau,
            anchor: Offset.zero,
            color: _pink,
          ),
      ];
      Map<String, TunnelPlacement> from(double cameraZ) => tunnelLayout(
        pair,
        TunnelProjection(size: tunnelDesignSize, cameraZ: cameraZ),
        depths,
      );
      final near = depths.zOf(2);
      final before = from(near);
      expect(before['near']!.opacity, 1);
      expect(tunnelIsCard(before['behind']), isFalse);
      expect(before['behind']!.card, 0);

      final after = from(near + 0.73);
      expect(after['near'], isNull);
      expect(after['behind']!.opacity, greaterThan(0.5));

      // Travelling through the hand-over, no card jumps.
      var previous = before;
      for (var step = 1; step <= 300; step++) {
        final now = from(near + step * 0.0025);
        for (final id in ['near', 'behind']) {
          expect(
            ((now[id]?.opacity ?? 0) - (previous[id]?.opacity ?? 0)).abs(),
            lessThan(0.05),
            reason: '$id at step $step',
          );
        }
        previous = now;
      }
    });
  });

  group('coming into focus', () {
    TunnelPlacedMoment memory(
      String id,
      double z, {
      double weight = 0.5,
      String? photo = '/a.jpg',
      TunnelMark mark = TunnelMark.none,
      bool isSummary = false,
      bool isPerson = false,
      TunnelCheckIn? checkIn,
      bool isLight = false,
      Offset anchor = Offset.zero,
    }) => TunnelPlacedMoment(
      moment: TunnelMoment(
        id: id,
        at: DateTime(2026, 12).subtract(Duration(hours: (z * 100).round())),
        title: id,
        cue: '',
        weight: weight,
        photoPath: photo,
        mark: mark,
        checkIn: checkIn,
        isLight: isLight,
        isSummary: isSummary || isPerson,
        summaryKind: isPerson ? TunnelCurrentKind.person : null,
      ),
      tau: z / 0.75,
      anchor: anchor,
      color: _pink,
    );
    Map<String, TunnelPlacement> from(
      List<TunnelPlacedMoment> moments,
      double cameraZ, {
      Size size = const Size(390, 844),
    }) => tunnelLayout(
      moments,
      TunnelProjection(size: size, cameraZ: cameraZ),
      depths,
    );

    test(
      'a photo grows until it has the screen, and leaves past its edges',
      () {
        final photo = memory('photo', 5, anchor: const Offset(80, 100));
        double width(double cameraZ, {Size size = const Size(390, 844)}) {
          final at = from([photo], cameraZ, size: size)['photo']!;
          return tunnelCardRect(photo, at).width;
        }

        expect(width(5), closeTo(0.92 * 390, 0.01));
        expect(width(3.5), lessThan(212));
        expect(width(5.3), greaterThan(390));
        // On a wide window the height is what it fills.
        const wide = Size(1280, 800);
        final at = from([photo], 5, size: wide)['photo']!;
        final rect = tunnelCardRect(photo, at);
        expect(rect.height, closeTo(0.66 * 800, 0.01));
        expect(rect.center.dx, 640);
        // Wider than the screen while it passes, and still in its middle.
        expect(from([photo], 5.3)['photo']!.centre.dx, 195);
      },
    );

    test('a weaker memory next to it gives way; equals stay side by side', () {
      const left = Offset(-80, -100);
      const right = Offset(80, 100);
      final strong = from([
        memory('best', 5, weight: 1, anchor: left),
        memory('other', 5, anchor: right),
      ], 5);
      expect(strong['best']!.takeover, 1);
      expect(strong['other']!.takeover, 0);
      expect(tunnelIsCard(strong['other']), isFalse);

      final equal = from([
        memory('one', 5, anchor: left),
        memory('two', 5.05, anchor: right),
      ], 5);
      for (final id in ['one', 'two']) {
        expect(equal[id]!.takeover, 0, reason: id);
        expect(equal[id]!.opacity, greaterThan(0.95), reason: id);
      }
      // Far enough apart, each has the frame in its turn.
      final pair = [memory('first', 5), memory('second', 6.5)];
      expect(from(pair, 5)['first']!.takeover, 1);
      expect(from(pair, 6.5)['second']!.takeover, 1);
    });

    test('a finished project neither takes the frame nor covers a memory', () {
      final pair = [
        memory('project', 5, isSummary: true, weight: 0.6, photo: null),
        memory('memory', 5.2, photo: null),
      ];
      final focused = from(pair, 5.2);
      expect(focused['project']!.takeover, 0);
      expect(focused['memory']!.opacity, greaterThan(0.95));
      expect(tunnelIsCard(focused['project']), isFalse);
    });

    test('how things are with someone is read at now, whatever happened just '
        'before', () {
      for (final photo in ['/a.jpg', null]) {
        final year = [
          memory('today', 0, isPerson: true, photo: null),
          memory('memory', 0.05, weight: 1, photo: photo),
        ];
        final now = from(year, 0);
        expect(now['today']!.opacity, greaterThan(0.95));
        expect(tunnelIsCard(now['memory']), isFalse);
        // It comes into its own on the way back.
        expect(from(year, 0.6)['memory']!.opacity, greaterThan(0));
      }
    });

    test('words are read before the photo behind them grows over them', () {
      final said = memory('said', 5, photo: null, checkIn: _checkIn);
      final photo = memory('photo', 6);
      // Without the words, the photo already grows by now.
      expect(from([photo], 5)['photo']!.takeover, greaterThan(0));

      final reading = from([said, photo], 5);
      expect(reading['said']!.takeover, 0);
      expect(reading['said']!.opacity, greaterThan(0.95));
      expect(reading['photo']!.takeover, 0);
      // And it has the frame when it is reached.
      expect(from([said, photo], 6)['photo']!.takeover, 1);
      // A light has no words to wait for.
      final light = memory(
        'said',
        5,
        photo: null,
        checkIn: _checkIn,
        isLight: true,
      );
      expect(from([light, photo], 5)['photo']!.takeover, greaterThan(0));
    });

    void expectSmooth(
      List<TunnelPlacedMoment> moments, {
      double most = 0.05,
    }) {
      var before = from(moments, 0);
      for (var step = 1; step <= 3000; step++) {
        final now = from(moments, step * 0.002);
        for (final MapEntry(:key, :value) in now.entries) {
          final last = before[key];
          if (last == null) continue;
          expect(
            (value.opacity - last.opacity).abs(),
            lessThan(most),
            reason: '$key at $step',
          );
          expect(
            (value.centre - last.centre).distance,
            lessThan(6),
            reason: '$key at $step',
          );
        }
        before = now;
      }
    }

    test('words make way for the photo behind them without a jump, however '
        'close the two are', () {
      for (final apart in [0.05, 0.3, 0.7, 1.2]) {
        expectSmooth([
          memory('said', 4 - apart, photo: null, checkIn: _checkIn),
          memory('a', 4, weight: 0.9),
          memory('c', 5.3, anchor: const Offset(-60, -120)),
        ], most: 0.06);
      }
    });

    test('nothing jumps on the way', () {
      expectSmooth([
        memory('a', 4, weight: 0.9),
        memory('b', 4.4, photo: null, anchor: const Offset(60, 120)),
        memory('project', 4.6, isSummary: true, photo: null),
        memory('c', 5.3, anchor: const Offset(-60, -120)),
      ]);
    });

    test('with a focus only its memories are cards; the others ease away', () {
      final stop = memory('stop', 5);
      final other = memory('other', 5.2, weight: 1);
      Map<String, TunnelPlacement> at(TunnelFocus? focus) => tunnelLayout(
        [stop, other],
        TunnelProjection(size: const Size(390, 844), cameraZ: 5),
        depths,
        focus: focus,
      );
      // The stronger one next to it has the screen, but not on a ride.
      expect(at(null)['stop']!.takeover, lessThan(0.01));
      expect(at(null)['other']!.takeover, greaterThan(0.5));
      final ride = at((ids: {'stop'}, others: 0));
      expect(ride['stop']!.takeover, 1);
      expect(ride['stop']!.opacity, 1);
      expect(ride['other']!.card, 0);
      expect(ride['other']!.takeover, 0);
      final half = at((ids: {'stop'}, others: 0.5))['other']!.takeover;
      expect(half, closeTo(at(null)['other']!.takeover / 2, 1e-9));
    });

    test('a quiet memory stays a point of light and moves nobody', () {
      final quiet = memory('quiet', 5, weight: 5, mark: TunnelMark.quiet);
      final other = memory('other', 5.4);
      for (var z = 3.0; z < 5.7; z += 0.1) {
        final at = from([quiet, other], z)['quiet'];
        expect(at?.card ?? 0, 0);
        expect(at?.takeover ?? 0, 0);
        expect(tunnelIsCard(at), isFalse);
      }
      final focused = from([quiet, other], 5.4);
      expect(focused['other']!.takeover, 1);
      // Near enough it takes a tap; from afar it does not.
      expect(tunnelIsOpenPoint(quiet, from([quiet], 4.5)['quiet']), isTrue);
      expect(tunnelIsOpenPoint(quiet, from([quiet], 0)['quiet']), isFalse);
      expect(tunnelIsOpenPoint(quiet, null), isFalse);
      expect(tunnelIsOpenPoint(other, focused['other']), isFalse);
    });
  });

  test('overlap counts from nothing to a tenth of the covered card', () {
    const card = Rect.fromLTWH(0, 0, 10, 10);
    expect(tunnelOverlap(card, const Rect.fromLTWH(20, 0, 10, 10)), 0);
    expect(tunnelOverlap(card, const Rect.fromLTWH(9.5, 0, 10, 10)), 0.5);
    expect(tunnelOverlap(card, const Rect.fromLTWH(5, 0, 10, 10)), 1);
    expect(tunnelOverlap(Rect.zero, card), 0);
    // What lies under a card is dark until the card is nearly gone.
    const over = Rect.fromLTWH(5, 0, 10, 10);
    expect(tunnelFree(card, over, 1), 0);
    expect(tunnelFree(card, over, 0.4), 0);
    expect(tunnelFree(card, over, 0.2), 0.5);
    expect(tunnelFree(card, over, 0), 1);
  });

  group('tunnelFrontCard', () {
    TunnelPlacedMoment card(String id, double tau, double y) =>
        TunnelPlacedMoment(
          // A finished project keeps its place and size in focus.
          moment: _moment(id, DateTime(2026, 12), isSummary: true),
          tau: tau,
          anchor: Offset(0, y),
          color: _pink,
        );
    final moments = [
      card('near', 1, -140),
      card('middle', 3, 120),
      card('twin', 3, -10),
      card('far', 29, 0),
    ];
    Map<String, TunnelPlacement> layout(double tau) => tunnelLayout(
      moments,
      TunnelProjection(size: tunnelDesignSize, cameraZ: depths.zOf(tau)),
      depths,
    );
    List<String> drawn(double tau) => [
      for (final placed in tunnelDrawnCards(moments, layout(tau)))
        placed.moment.id,
    ];

    test('of the cards drawn, is the most legible, then the nearer', () {
      expect(drawn(0.5), ['near', 'middle', 'twin']);
      expect(tunnelFrontCard(moments, layout(0.5))?.moment.id, 'near');
      expect(drawn(3), ['middle', 'twin']);
      expect(tunnelFrontCard(moments, layout(3))?.moment.id, 'middle');
      expect(tunnelFrontCard(moments, layout(29))?.moment.id, 'far');
    });

    test('is none where no card is drawn', () {
      expect(drawn(52), isEmpty);
      expect(tunnelFrontCard(moments, layout(52)), isNull);
      expect(tunnelFrontCard(const [], const {}), isNull);
    });
  });
}
