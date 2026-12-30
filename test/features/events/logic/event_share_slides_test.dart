import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_slides.dart';

import '../event_share_fixtures.dart';

List<EventSummaryPage> _slides(EventSummary summary) =>
    eventSummarySlides(summary, credit: 'Generated with Lotti');

EventSummary _one(EventSummaryStop stop, {EventSummaryPhoto? cover}) =>
    EventSummary(title: 'Gala', when: 'Thu', stops: [stop], cover: cover);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('go from the cover over the map and the report to each stop', () {
    final slides = _slides(
      shareSummary(EventShareChoice.opening(shareSource)),
    );

    expect(slides.every((it) => it.size == eventSlideSize), isTrue);
    expect(wordsOn(slides.take(1)), contains('Waddle Launch Gala'));
    expect(slides.first.photos.single.id, 'quay-1');
    expect(slides[1].maps, hasLength(1));
    expect(wordsOn([slides[1]]), containsAll(['16:05', '17:30', '20:10']));
    expect(wordsOn([slides[2]]), contains('The band was early.'));
    // The stop whose only photo is the cover still tells its note.
    expect(wordsOn([slides[3]]), contains('Crates were late.'));
    expect(slides[4].photos.single.id, 'square-2');
    expect(slides[5].photos.single.id, 'hall-1');
    expect(slides, hasLength(6));
    for (final slide in slides) {
      expect(wordsOn([slide]).last, 'Generated with Lotti');
    }
  });

  test('up to three photos share a slide, and none is left alone', () {
    List<int> perSlide(int count) => [
      for (final slide in _slides(
        _one(
          EventSummaryStop(
            time: '16:05',
            photos: [
              for (var i = 0; i < count; i++) (id: '$i', aspect: 1.0),
            ],
          ),
        ),
      ).skip(1))
        slide.photos.length,
    ];

    expect(perSlide(1), [1]);
    expect(perSlide(2), [2]);
    expect(perSlide(4), [2, 2]);
    expect(perSlide(7), [3, 2, 2]);
  });

  test('the photos of a slide cover it without lying over each other', () {
    for (final count in [1, 2, 3]) {
      final boxes = _slides(
        _one(
          EventSummaryStop(
            photos: [for (var i = 0; i < count; i++) (id: '$i', aspect: 1.0)],
          ),
        ),
      ).last.photos.map((it) => it.box).toList();
      expect(
        boxes.reduce((a, b) => a.expandToInclude(b)),
        Offset.zero & eventSlideSize,
      );
      for (final (index, box) in boxes.indexed) {
        expect(boxes.skip(index + 1).any(box.overlaps), isFalse);
      }
    }
  });

  test('long words go on over more slides', () {
    final text = [for (var i = 0; i < 90; i++) 'Sentence number $i.'];
    final slides = _slides(
      _one(
        EventSummaryStop(name: 'Quay', time: '16:05', texts: [text.join(' ')]),
      ),
    );
    expect(slides.length, greaterThan(2));
    final said = wordsOn(slides).join(' ');
    expect(text.where((it) => !said.contains(it)), isEmpty);
    expect(
      wordsOn(slides).where((it) => it == 'Quay'),
      hasLength(slides.length - 1),
    );
  });

  test('nothing but its number is said of many stops under the map', () {
    final slides = _slides(
      EventSummary(
        title: 'Gala',
        when: 'Thu',
        hasMap: true,
        stops: [
          for (var i = 1; i <= 11; i++)
            EventSummaryStop(
              number: i,
              time: 'at $i',
              texts: const ['Hm.'],
              place: sharePlace(-53 - i / 1000, -70 - i / 500),
            ),
        ],
      ),
    );
    expect(wordsOn([slides[1]]), isNot(contains('at 1')));
    expect(slides[1].marks.whereType<NumberMark>(), hasLength(11));
  });
}
