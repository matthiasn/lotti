import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_ride.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_cards.dart';

TunnelPlacedMoment _placed(
  String id,
  double tau, {
  double weight = 0.5,
  TunnelMark mark = TunnelMark.none,
  String title = 'Ice rink opening',
  String? photoPath,
  bool isCrowded = false,
  TunnelCheckIn? checkIn,
  bool isLight = false,
}) => TunnelPlacedMoment(
  isCrowded: isCrowded,
  moment: TunnelMoment(
    id: id,
    at: DateTime(2026, 6, 15),
    title: title,
    cue: 'The penguins skated until dusk',
    weight: weight,
    mark: mark,
    photoPath: photoPath,
    checkIn: checkIn,
    isLight: isLight,
  ),
  tau: tau,
  anchor: Offset.zero,
  color: const Color(0xFFFFFFFF),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final depths = TunnelDepths(List.filled(52, 1));

  List<String> kept(List<TunnelPlacedMoment> moments) => [
    for (final placed in yearSpaceMemories(moments, depths)) placed.moment.id,
  ];

  test('of memories in one place the strongest gets the pane', () {
    expect(
      kept([
        _placed('weak', 10, weight: 0.3),
        _placed('strong', 10.01, weight: 0.9),
        _placed('elsewhere', 30, weight: 0.2),
      ]),
      ['strong', 'elsewhere'],
    );
  });

  test('a memory the user kept quiet gets no pane, however strong', () {
    expect(
      kept([
        _placed('quiet', 10, weight: 1.2, mark: TunnelMark.quiet),
        _placed('beside', 10.01, weight: 0.2),
      ]),
      ['beside'],
    );
  });

  test('what was said has a pane where no event is, unless it is to stay a '
      'light', () {
    const said = TunnelCheckIn(
      kind: TunnelCheckInKind.goal,
      name: 'Ice journal',
      path: '/goals/details/coach/entries/said',
      summary: 'The choir stayed on.',
    );
    expect(
      kept([
        _placed('event', 10, weight: 0.2),
        _placed('beside it', 10.01, weight: 1.2, checkIn: said),
        _placed('alone', 20, checkIn: said),
        _placed('hard talk', 30, checkIn: said, isLight: true),
      ]),
      ['event', 'alone'],
    );
  });

  test('a memory with a pane is a stop, however crowded the canvas is', () {
    final panes = yearSpaceMemories([
      _placed('busy', 10, weight: 0.9, isCrowded: true),
      _placed('later', 30),
    ], depths);
    expect(
      [
        for (final stop in tunnelRideStops(panes, depths, limit: 50))
          stop.moment.id,
      ],
      ['busy', 'later'],
    );
    expect(panes.first.tau, 10);
  });

  test(
    'a year of 300 memories keeps room between its panes, in date order',
    () {
      final panes = yearSpaceMemories([
        for (var i = 0; i < 300; i++)
          _placed('$i', i * 52 / 300, weight: 0.2 + (i * 37 % 100) / 100),
      ], depths);
      expect(panes.length, greaterThan(20));
      for (var i = 1; i < panes.length; i++) {
        expect(panes[i].tau, greaterThan(panes[i - 1].tau));
        expect(
          panes[i].depthIn(depths) - panes[i - 1].depthIn(depths),
          greaterThanOrEqualTo(0.6),
        );
      }
    },
  );

  test('a pane with a photo is taller than one with words', () {
    expect(
      yearSpaceCardSize(_placed('photo', 1, photoPath: '/a.jpg')),
      yearSpacePhotoSize,
    );
    expect(yearSpaceCardSize(_placed('words', 1)), yearSpaceWordsSize);
  });

  test('a face is painted again only when it reads differently', () {
    final face = _placed('a', 10);
    expect(
      yearSpaceSaysTheSame(face, _placed('a', 12, mark: TunnelMark.mattered)),
      isTrue,
    );
    expect(
      yearSpaceSaysTheSame(face, _placed('a', 10, title: 'Rink closing')),
      isFalse,
    );
    expect(
      yearSpaceSaysTheSame(face, _placed('a', 10, photoPath: '/a.jpg')),
      isFalse,
    );
  });

  group('the memory at hand', () {
    final memories = [_placed('june', 10), _placed('may', 14)];

    test('is the nearest one, and none between two', () {
      String? at(double z) => yearSpaceAtHand(memories, depths, z)?.moment.id;
      expect(at(10.4), 'june');
      expect(at(13.2), 'may');
      expect(at(12), isNull);
    });

    test('is only ever one of those asked for', () {
      expect(
        yearSpaceAtHand(memories, depths, 10, among: {'may'}),
        isNull,
      );
      expect(
        yearSpaceAtHand(memories, depths, 14, among: {'may'})?.moment.id,
        'may',
      );
    });
  });

  group('faces', () {
    late Directory dir;
    setUpAll(() async {
      dir = Directory.systemTemp.createTempSync('year_space');
      final recorder = PictureRecorder();
      Canvas(recorder).drawColor(const Color(0xFF20C040), BlendMode.src);
      final image = await recorder.endRecording().toImage(400, 300);
      final png = await image.toByteData(format: ImageByteFormat.png);
      File('${dir.path}/rink.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    tearDownAll(() => dir.deleteSync(recursive: true));

    /// Red, green, blue and alpha at a place given in shares of the size.
    Future<List<int>> pixel(Image image, double x, double y) async {
      final data = (await image.toByteData())!;
      final at =
          4 *
          ((image.height * y).floor() * image.width +
              (image.width * x).floor());
      return [for (var i = 0; i < 4; i++) data.getUint8(at + i)];
    }

    Future<int> inked(Image image) async {
      final bytes = (await image.toByteData())!.buffer.asUint8List();
      var count = 0;
      for (var i = 3; i < bytes.length; i += 4) {
        if (bytes[i] > 0) count++;
      }
      return count;
    }

    test('a photo fills its pane, darker below for the words', () async {
      final face = await yearSpaceCardFace(
        _placed('a', 1, photoPath: '${dir.path}/rink.png'),
        'Jun 15',
      );
      expect(await pixel(face, 0.5, 0.05), [0x20, 0xC0, 0x40, 255]);
      final below = await pixel(face, 0.98, 0.98);
      expect(below[1], lessThan(0x80));
      expect(below[3], 255);
    });

    test('words leave the glass clear around them', () async {
      final face = await yearSpaceCardFace(_placed('a', 1), 'Jun 15');
      expect((await pixel(face, 0.99, 0.5))[3], 0);
      expect(await inked(face), greaterThan(500));
    });

    test('a photo that is not on this device leaves the words', () async {
      final face = await yearSpaceCardFace(
        _placed('a', 1, photoPath: '${dir.path}/gone.png'),
        'Jun 15',
      );
      expect((await pixel(face, 0.99, 0.05))[3], 0);
      expect(await inked(face), greaterThan(500));
    });

    test('a month name is painted in the middle of its plate', () async {
      final plate = await yearSpaceMonthName('June');
      expect((await pixel(plate, 0.02, 0.5))[3], 0);
      expect(await inked(plate), greaterThan(500));
    });
  });
}
