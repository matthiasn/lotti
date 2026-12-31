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

  test('each photo has a slide, which moves past as far as it is wide', () {
    List<EventSummaryPage> slides(double aspect, [int count = 1]) => _slides(
      _one(
        EventSummaryStop(
          time: '16:05',
          photos: [
            for (var i = 0; i < count; i++)
              EventSummaryPhoto('$i', aspect: aspect),
          ],
        ),
      ),
    ).skip(1).toList();

    expect([for (final it in slides(1, 4)) it.photos.length], [1, 1, 1, 1]);
    // As high as the slide, and all of its width is seen.
    final wide = slides(1).single;
    expect(wide.photos.single.box.height, eventSlideSize.height);
    expect(
      wide.photos.single.box.width + wide.spare,
      closeTo(eventSlideSize.height, 1),
    );
    expect(slides(9 / 16).single.spare, 0);
    // One to the left, the next to the right.
    expect(
      {for (final it in slides(1, 2)) it.isLeftwards},
      {true, false},
    );
  });

  test('a slide is up long enough to be read, and shorter among many', () {
    double seconds(String text, [int photos = 1]) => _slides(
      _one(
        EventSummaryStop(
          texts: [text],
          photos: [
            for (var i = 0; i < photos; i++)
              EventSummaryPhoto('$i', aspect: 1.5),
          ],
        ),
      ),
    )[1].seconds;

    expect(seconds('Loud. ' * 30), greaterThan(seconds('Loud.')));
    expect(seconds('Loud.', 30), lessThan(seconds('Loud.')));
  });

  test('what is on a photo stands under what was said', () {
    final slide = _slides(
      _one(
        const EventSummaryStop(
          name: 'Quay',
          time: '16:05',
          texts: ['Late.'],
          photos: [
            EventSummaryPhoto('a', aspect: 1, caption: 'Crates on a quay.'),
          ],
        ),
      ),
    ).last;
    expect(
      wordsOn([slide]),
      containsAllInOrder(['Quay', '16:05', 'Late.', 'Crates on a quay.']),
    );
  });

  test('what is on the cover stands on its slide, over nothing', () {
    const caption = 'Crates of fish on a snowy quay.';
    const cover = EventSummaryPhoto('a', aspect: 1.5, caption: caption);
    final slide = _slides(
      _one(
        const EventSummaryStop(time: '16:05', photos: [cover]),
        cover: cover,
      ),
    ).first;

    expect(wordsOn([slide]), contains(caption));
    final boxes = [
      for (final mark in slide.marks)
        if (mark is WordsMark) mark.box,
    ];
    for (final (index, box) in boxes.indexed) {
      for (final other in boxes.skip(index + 1)) {
        expect(box.overlaps(other), isFalse);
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
