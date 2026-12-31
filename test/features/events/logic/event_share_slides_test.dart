import 'package:flutter/painting.dart' show Rect;
import 'package:flutter/painting.dart' show Alignment;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_slides.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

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
    // Also of a photo as wide as a phone takes them.
    final widest = slides(16 / 9).single;
    expect(
      widest.photos.single.box.width + widest.spare,
      closeTo(eventSlideSize.height * 16 / 9, 1),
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

  test('the map is flown over, from stop to stop', () {
    final slide = _slides(
      shareSummary(EventShareChoice.opening(shareSource)),
    )[1];
    final (:seconds, :at) = slide.flight!;
    // And then it stands for long enough to be looked at.
    expect(slide.seconds, greaterThan(seconds + 2));

    Iterable<double> numbers(EventSummaryPage page) => [
      for (final mark in page.marks)
        if (mark is NumberMark) mark.shown,
    ];
    final first = at(0);
    // Three on the map that are not there yet, and three in the list.
    expect(numbers(first), [0, 0, 0, 1, 1, 1]);
    expect(first.maps.single.names, 0);
    expect(
      first.maps.single.view.span,
      greaterThan(slide.maps.single.view.span),
    );

    // It ends as the slide then stands, or that would be a jump.
    final last = at(seconds);
    expect(numbers(last), numbers(slide));
    expect(last.maps.single.names, 1);
    final (view, end) = (last.maps.single.view, slide.maps.single.view);
    expect((view.centre - end.centre).distance, lessThan(1e-12));
    expect(view.span, closeTo(end.span, 1e-12));
    expect(wordsOn([last]), wordsOn([slide]));

    // On the way no number lies over the list.
    for (var time = 0.0; time < seconds; time += 0.1) {
      final marks = at(time).marks;
      final list = marks.whereType<NumberMark>().skip(3).first.box.top;
      for (final mark in marks.whereType<NumberMark>().take(3)) {
        if (mark.shown > 0) expect(mark.centre.dy, lessThan(list));
      }
    }
  });

  test('a panorama is cut where the user cut the cover', () {
    const cover = EventSummaryPhoto('a', aspect: 4);
    final slide = eventSummarySlides(
      const EventSummary(
        title: 'Gala',
        when: 'Thu',
        cover: cover,
        coverCropX: 0.2,
        stops: [
          EventSummaryStop(photos: [cover]),
        ],
      ),
      credit: '',
    ).first;
    expect(slide.spare, greaterThan(0));
    expect(slide.back.photos.single.alignment, const Alignment(-0.6, 0));
  });

  test('words are apart from what they stand on, also where nothing moves', () {
    final slides = _slides(
      shareSummary(EventShareChoice.opening(shareSource)),
    );
    for (final slide in slides) {
      expect(wordsOn([slide.back]), isEmpty);
      expect(slide.back.photos.length, slide.photos.length);
      expect(slide.back.maps.length, slide.maps.length);
      expect(wordsOn([slide.front!]), wordsOn([slide]));
      expect(slide.front!.ground.a, 0);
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

  test('goes into a detail and out again before the photo moves past', () {
    const detail = Rect.fromLTWH(0.7, 0.1, 0.2, 0.2);
    final choice = EventShareChoice.opening(shareSource);
    List<EventSummaryPage> slides(EventShareChoice choice) =>
        eventSummarySlides(shareSummary(choice), credit: 'Lotti');
    EventSummaryPage of(EventShareChoice choice, String id) =>
        slides(choice).lastWhere((it) => it.photos.firstOrNull?.id == id);

    // The cover too: it has no other slide.
    for (final id in ['quay-1', 'hall-1']) {
      final before = of(choice, id);
      final slide = of(choice.zoomed(id, detail), id);
      final (:seconds, :at) = slide.flight!;
      expect(slide.seconds, closeTo(before.seconds + seconds, 1e-6));
      expect(slide.spare, before.spare);
      // What it stands with goes on where the way ends, and began.
      final start = at(0).photos.single;
      expect(start.part, at(seconds).photos.single.part);
      final whole = partInBox(
        wholePhoto,
        aspect: 1.5,
        box: slide.back.size,
      );
      expect(
        slide.isLeftwards ? start.part.right : start.part.left,
        closeTo(slide.isLeftwards ? whole.right : whole.left, 1e-6),
      );
      // The words make room for the detail.
      final close = at(seconds / 2);
      expect(isWindowIn(detail, close.photos.single.part), isTrue);
      expect(close.marks.whereType<WordsMark>().map((it) => it.shown), [
        for (final _ in slide.marks.whereType<WordsMark>()) 0,
      ]);
      expect(
        at(0).marks.whereType<WordsMark>().every((it) => it.shown == 1),
        isTrue,
      );
    }
  });

  test('a crop is all there is, also on the way into it', () {
    const crop = Rect.fromLTWH(0.5, 0, 0.5, 1);
    final slides = eventSummarySlides(
      shareSummary(
        EventShareChoice.opening(shareSource)
            .cropped('hall-1', crop)
            .zoomed('hall-1', const Rect.fromLTWH(0.5, 0.1, 0.2, 0.2)),
      ),
      credit: '',
    );
    final slide = slides.last;
    expect(slide.photos.single.part, crop);
    for (var time = 0.0; time < slide.flight!.seconds; time += 0.1) {
      expect(
        isWindowIn(slide.flight!.at(time).photos.single.part, crop),
        isTrue,
      );
    }
  });
}
