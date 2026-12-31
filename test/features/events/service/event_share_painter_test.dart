import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_slides.dart';
import 'package:lotti/features/events/service/event_share_painter.dart';
import 'package:lotti/widgets/map/map_tiles.dart';

import '../../../mocks/mocks.dart';
import '../event_share_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MapTiles tiles;
  setUp(() => tiles = MapTiles((_) async => Uint8List(0), MockDomainLogger()));
  tearDown(() => tiles.dispose());

  EventSummaryPainter painter(
    EventSummaryPage page, {
    Map<String, ui.Image> photos = const {},
  }) => EventSummaryPainter(
    page: page,
    photos: photos,
    tiles: tiles,
    outline: null,
  );

  /// The colour at a place of a page of 100 by 200, drawn twice as large.
  Future<Color Function(int x, int y)> drawn(
    EventSummaryPainter painter,
  ) async {
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), const Size(200, 400));
    final image = await recorder.endRecording().toImage(200, 400);
    addTearDown(image.dispose);
    final data = (await image.toByteData())!;
    return (int x, int y) {
      final offset = 4 * (2 * y * 200 + 2 * x);
      return Color.fromARGB(
        data.getUint8(offset + 3),
        data.getUint8(offset),
        data.getUint8(offset + 1),
        data.getUint8(offset + 2),
      );
    };
  }

  /// Red above and blue below.
  Future<ui.Image> tallPhoto() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawRect(
        const Rect.fromLTWH(0, 0, 10, 20),
        Paint()..color = const Color(0xFFFF0000),
      )
      ..drawRect(
        const Rect.fromLTWH(0, 20, 10, 20),
        Paint()..color = const Color(0xFF0000FF),
      );
    return recorder.endRecording().toImage(10, 40);
  }

  test('a photo fills its box from the side it is aligned to', () async {
    final photo = await tallPhoto();
    addTearDown(photo.dispose);
    EventSummaryPage page(Alignment alignment) => EventSummaryPage(
      size: const Size(100, 200),
      ground: const Color(0xFF00FF00),
      marks: [
        PhotoMark(
          'a',
          const Rect.fromLTWH(0, 0, 100, 100),
          alignment: alignment,
        ),
      ],
    );

    final top = await drawn(
      painter(page(Alignment.topCenter), photos: {'a': photo}),
    );
    expect(top(50, 50), const Color(0xFFFF0000));
    expect(top(50, 150), const Color(0xFF00FF00), reason: 'under the box');
    final low = await drawn(
      painter(page(Alignment.bottomCenter), photos: {'a': photo}),
    );
    expect(low(50, 50), const Color(0xFF0000FF));
  });

  test('a photo that was not read leaves the page as it is', () async {
    final at = await drawn(
      painter(
        const EventSummaryPage(
          size: Size(100, 200),
          ground: Color(0xFF00FF00),
          marks: [PhotoMark('a', Rect.fromLTWH(0, 0, 100, 100))],
        ),
      ),
    );
    expect(at(50, 50), const Color(0xFF00FF00));
  });

  test('a map is drawn in its box only, with the numbers over it', () async {
    final teal = dsTokensLight.colors.interactive.enabled;
    final at = await drawn(
      painter(
        EventSummaryPage(
          size: const Size(100, 200),
          ground: const Color(0xFFFF00FF),
          marks: eventSummaryMap(
            [EventSummaryStop(number: 1, place: quay)],
            box: const Rect.fromLTWH(0, 100, 100, 100),
            words: EventSummaryWords(dsTokensLight),
            brightness: Brightness.light,
          ),
        ),
      ),
    );
    expect(at(50, 50), const Color(0xFFFF00FF));
    expect(at(10, 110), isNot(const Color(0xFFFF00FF)));
    // Beside the figure in the circle.
    expect(at(42, 150), teal);
  });

  test('the tiles are those of the maps', () {
    final words = EventSummaryWords(dsTokensLight);
    EventSummaryPage page(List<EventSummaryMark> marks) => EventSummaryPage(
      size: const Size(300, 300),
      ground: const Color(0xFFFFFFFF),
      marks: marks,
    );
    expect(eventSummaryTiles([page(const [])]), isEmpty);
    final tiles = eventSummaryTiles([
      page(
        eventSummaryMap(
          [
            EventSummaryStop(number: 1, place: quay),
            EventSummaryStop(number: 2, place: hall),
          ],
          box: const Rect.fromLTWH(0, 0, 300, 200),
          words: words,
          brightness: Brightness.light,
        ),
      ),
    ]);
    expect(tiles, isNotEmpty);
    expect(tiles.map((it) => it.z).toSet(), hasLength(1));
  });

  test('the tiles of a flight are those of its whole way', () {
    final slides = eventSummarySlides(
      shareSummary(EventShareChoice.opening(shareSource)),
      credit: '',
    );
    final flown = eventSummaryTiles([slides[1]]);
    final standing = eventSummaryTiles([slides[1].back]);
    expect(flown, containsAll(standing));
    expect(flown.length, greaterThan(standing.length));
    // From further out to closer up.
    expect(flown.map((it) => it.z).toSet().length, greaterThan(1));
  });

  test(
    'a number that is not reached is not painted, one half is small',
    () async {
      Future<Color> at(double shown, int x) async => (await drawn(
        painter(
          EventSummaryPage(
            size: const Size(100, 200),
            ground: const Color(0xFFFFFFFF),
            marks: [
              NumberMark(
                EventSummaryWords(dsTokensLight)('', const TextStyle()),
                const Offset(50, 100),
                const Color(0xFF00FF00),
                shown: shown,
              ),
            ],
          ),
        ),
      ))(x, 100);

      expect(await at(1, 41), const Color(0xFF00FF00));
      expect(await at(0.5, 41), const Color(0xFFFFFFFF));
      expect(await at(0.5, 50), const Color(0xFF00FF00));
      expect(await at(0, 50), const Color(0xFFFFFFFF));
    },
  );

  test('it is painted again for another page or other photos', () async {
    final photo = await tallPhoto();
    addTearDown(photo.dispose);
    const page = EventSummaryPage(
      size: Size(1, 1),
      ground: Color(0xFFFFFFFF),
      marks: [],
    );
    const other = EventSummaryPage(
      size: Size(2, 2),
      ground: Color(0xFFFFFFFF),
      marks: [],
    );
    expect(painter(page).shouldRepaint(painter(page)), isFalse);
    expect(painter(other).shouldRepaint(painter(page)), isTrue);
    expect(
      painter(page, photos: {'a': photo}).shouldRepaint(painter(page)),
      isTrue,
    );
  });

  test('of a photo only its part is drawn, in any size', () async {
    final photo = await tallPhoto();
    addTearDown(photo.dispose);
    Future<Color Function(int, int)> part(Rect part) async => drawn(
      painter(
        EventSummaryPage(
          size: const Size(100, 200),
          ground: const Color(0xFF00FF00),
          marks: [
            PhotoMark('a', const Rect.fromLTWH(0, 0, 100, 100), part: part),
          ],
        ),
        photos: {'a': photo},
      ),
    );
    // Its upper half is red. Nothing of the blue one is seen, whatever the
    // shape of the box.
    final above = await part(const Rect.fromLTWH(0, 0, 1, 0.45));
    final below = await part(const Rect.fromLTWH(0, 0.55, 1, 0.2));
    for (final y in [1, 50, 98]) {
      expect(above(50, y), const Color(0xFFFF0000));
      expect(below(50, y), const Color(0xFF0000FF));
    }
  });

  test('words that go are half there, and then not at all', () async {
    Future<Color> at(double shown) async => (await drawn(
      painter(
        EventSummaryPage(
          size: const Size(100, 200),
          ground: const Color(0xFFFFFFFF),
          marks: [
            WordsMark(
              // A block, in the font of the tests.
              EventSummaryWords(dsTokensLight)(
                'x',
                const TextStyle(
                  fontFamily: 'FlutterTest',
                  fontSize: 60,
                  color: Color(0xFF000000),
                ),
              ),
              Offset.zero,
              shown: shown,
            ),
          ],
        ),
      ),
    ))(30, 30);
    expect((await at(1)).r, 0);
    expect((await at(0.5)).r, closeTo(0.5, 0.02));
    expect((await at(0)).r, 1);
  });
}
