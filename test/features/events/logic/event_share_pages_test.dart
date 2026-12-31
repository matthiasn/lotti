import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart' hide expect, group, setUp, test;
import 'package:glados/glados.dart' as glados show any;
import 'package:glados/glados.dart' hide any;
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_pages.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

import '../event_share_fixtures.dart';

EventSummary _summary(
  List<EventSummaryStop> stops, {
  String? report,
  bool hasCredit = true,
  bool hasCover = true,
}) => EventSummary(
  title: 'Waddle Launch Gala',
  when: 'Thu, 16 Jul 2026',
  stops: stops,
  report: report,
  cover: hasCover ? stops.expand((stop) => stop.photos).firstOrNull : null,
  hasMap: stops.any((stop) => stop.place != null),
  hasCredit: hasCredit,
);

List<EventSummaryPhoto> _photos(
  String name,
  int count, [
  double aspect = 1.5,
]) => [
  for (var i = 0; i < count; i++) EventSummaryPhoto('$name-$i', aspect: aspect),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('opens with a front, and closes with the last photo', () {
    final pages = EventSummaryPaper(
      shareSummary(EventShareChoice.opening(shareSource)),
      shareLabels,
    ).pages;

    expect(pages.map((it) => it.size).toSet(), {EventSummaryPaper.size});
    // The cover, and then one of each stop to look forward to.
    expect(
      photosOn(pages.take(1)),
      ['quay-1', 'quay-2', 'square-2', 'hall-1'],
    );
    expect(
      wordsOn(pages.take(1)),
      containsAll([
        'Waddle Launch Gala',
        'Thu, 16 Jul 2026',
        'The band was early.',
      ]),
    );
    // Neither a number nor the credit there.
    expect(wordsOn(pages.take(1)), isNot(contains('1 of ${pages.length}')));
    expect(wordsOn(pages), contains('2 of ${pages.length}'));

    final inside = pages.sublist(1, pages.length - 1);
    expect(wordsOn(inside), contains('Crates were late.'));
    expect(inside.first.maps, hasLength(1));
    expect(photosOn(inside), ['quay-2', 'square-2']);

    expect(photosOn([pages.last]), ['hall-1']);
    expect(pages.last.photos.single.box.width, EventSummaryPaper.size.width);
    expect(wordsOn([pages.last]).last, isNot(contains('Lotti')));
    expect(wordsOn([pages.last]).join(), contains('Generated with Lotti'));
    expect(
      pages
          .expand((it) => it.marks)
          .whereType<NumberMark>()
          .map(
            (it) => it.words.plainText,
          ),
      containsAll(['1', '2', '3']),
    );
  });

  group('the front', () {
    List<String> front(List<EventSummaryStop> stops) =>
        wordsOn(EventSummaryPaper(_summary(stops), shareLabels).pages.take(1));

    test('shows one photo of each stop', () {
      final page = EventSummaryPaper(
        _summary([
          for (final name in ['a', 'b', 'c'])
            EventSummaryStop(
              name: 'At $name',
              time: '16:05',
              photos: _photos(name, 4),
            ),
        ]),
        shareLabels,
      ).pages.first;
      // The cover is not one of them.
      expect(photosOn([page]), ['a-0', 'a-1', 'b-0', 'c-0']);
      expect(wordsOn([page]), containsAll(['At a', 'At b', 'At c']));
    });

    test('of a few lists where it went, if that has a name', () {
      final stop = EventSummaryStop(time: '16:05', photos: _photos('a', 2));
      expect(front([stop]), isNot(contains('16:05')));
      expect(
        front([
          stop,
          EventSummaryStop(
            name: 'The quay',
            time: '17:30',
            photos: _photos('b', 1),
          ),
        ]),
        containsAllInOrder(['16:05', '17:30  The quay']),
      );
    });
  });

  test('a front that is all there is says who made it', () {
    List<String> words({required bool hasCredit}) => wordsOn(
      EventSummaryPaper(
        _summary([
          EventSummaryStop(photos: _photos('a', 1)),
        ], hasCredit: hasCredit),
        shareLabels,
      ).pages,
    );
    expect(words(hasCredit: true), contains('Generated with Lotti'));
    expect(words(hasCredit: false), isNot(contains('Generated with Lotti')));
  });

  test('a stop whose only photo is the cover still says when it was', () {
    List<String> inside({required bool hasMap}) => wordsOn(
      EventSummaryPaper(
        _summary([
          for (final (index, place) in [quay, square].indexed)
            EventSummaryStop(
              time: '1$index:05',
              number: index + 1,
              photos: _photos('$index', 1),
              place: hasMap ? place : null,
            ),
        ]),
        shareLabels,
      ).pages.skip(1),
    );
    expect(inside(hasMap: true), containsAllInOrder(['10:05', '11:05']));
    expect(inside(hasMap: false), isNot(contains('10:05')));
  });

  test('a long caption of a photo by itself ends before what comes next', () {
    final pages = EventSummaryPaper(
      _summary([
        EventSummaryStop(
          time: '16:05',
          photos: [
            const EventSummaryPhoto('cover', aspect: 1.5),
            EventSummaryPhoto(
              'wide',
              aspect: 2.2,
              caption: 'A band on a floe, ' * 13,
            ),
          ],
        ),
        const EventSummaryStop(
          time: '17:30',
          name: 'The square',
          texts: ['Two cakes.'],
        ),
      ]),
      shareLabels,
    ).pages;
    final page = pages
        .skip(1)
        .firstWhere((it) => it.photos.any((it) => it.id == 'wide'));
    final photo = page.photos.firstWhere((it) => it.id == 'wide').box;
    expect(photo.width, EventSummaryPaper.size.width);
    final words = page.marks.whereType<WordsMark>().toList();
    final caption = words
        .firstWhere((it) => it.words.plainText.startsWith('A band'))
        .box;
    final next = words
        .firstWhere((it) => it.words.plainText == 'The square')
        .box;
    expect(caption.top, greaterThan(photo.bottom));
    expect(next.top, greaterThan(caption.bottom));
  });

  test('a caption is under its photo and no wider', () {
    final pages = EventSummaryPaper(
      _summary([
        EventSummaryStop(
          time: '16:05',
          photos: [
            ..._photos('a', 1),
            const EventSummaryPhoto(
              'b',
              aspect: 1.5,
              time: '16:20',
              caption: 'A band on a floe.',
            ),
            ..._photos('c', 2),
          ],
        ),
      ]),
      shareLabels,
    ).pages;
    final marks = pages.expand((page) => page.marks);
    final photo = marks.whereType<PhotoMark>().firstWhere((it) => it.id == 'b');
    final words = marks.whereType<WordsMark>().firstWhere(
      (it) => it.words.plainText == '16:20 · A band on a floe.',
    );
    expect(words.box.top, greaterThan(photo.box.bottom));
    expect(words.box.top - photo.box.bottom, lessThan(12));
    expect(words.box.right, lessThanOrEqualTo(photo.box.right + 1));
  });

  test('the credit is only there if it is wanted', () {
    final paper = EventSummaryPaper(
      _summary([
        EventSummaryStop(photos: _photos('a', 2)),
      ], hasCredit: false),
      shareLabels,
    );
    expect(wordsOn(paper.pages), isNot(contains('Generated with Lotti')));
  });

  test('without photos the title is on the paper itself', () {
    final pages = EventSummaryPaper(
      _summary([
        const EventSummaryStop(time: '16:05', number: 1, texts: ['Crates.']),
      ]),
      shareLabels,
    ).pages;
    expect(photosOn(pages), isEmpty);
    expect(wordsOn(pages), containsAll(['Waddle Launch Gala', 'Crates.']));
  });

  test('a long report opens the pages after the front, in full', () {
    final report = [for (var i = 0; i < 400; i++) 'Sentence number $i.'];
    final pages = EventSummaryPaper(
      _summary([
        EventSummaryStop(photos: _photos('a', 3)),
      ], report: report.join(' ')),
      shareLabels,
    ).pages;

    expect(pages.length, greaterThan(1));
    expect(wordsOn(pages.skip(1).take(1)).join(' '), contains(report.first));
    expect(
      wordsOn(pages).join(' ').replaceAll(RegExp(r'\s+'), ' '),
      contains(report[200]),
    );
    final said = wordsOn(pages).join(' ');
    expect(report.where((it) => !said.contains(it)), isEmpty);
  });

  void checkLayout(List<int> counts, int sentences, double aspect) {
    final stops = [
      for (final (index, count) in counts.indexed)
        EventSummaryStop(
          time: '16:05',
          number: index + 1,
          name: index.isOdd ? 'The $index. quay of the penguins' : null,
          place: index % 3 == 0 ? quay : null,
          texts: ['Note $index. ${'It was loud. ' * (sentences % 9)}'.trim()],
          photos: [
            for (var i = 0; i < count; i++)
              EventSummaryPhoto(
                '$index-$i',
                aspect: i.isEven ? aspect : 1 / aspect,
                time: '16:0$index',
                caption: (i + sentences) % 3 == 0
                    ? 'A crate of fish on a quay in the snow.'
                    : null,
              ),
          ],
        ),
    ];
    final pages = EventSummaryPaper(
      _summary(
        stops,
        report: sentences == 0 ? null : 'Good cake. ' * sentences,
      ),
      shareLabels,
    ).pages;

    // Those on the front are there to look forward to, but for the cover.
    final all = [for (final stop in stops) ...stop.photos.map((it) => it.id)];
    expect(all, containsAll(photosOn(pages.take(1))));
    expect(photosOn(pages.skip(1))..sort(), all.skip(1).toList()..sort());
    final words = wordsOn(pages);
    for (var i = 0; i < stops.length; i++) {
      expect(words.where((it) => it.startsWith('Note $i.')), hasLength(1));
    }
    expect(
      words.where((it) => it.endsWith('in the snow.')),
      hasLength(
        stops
            .expand((stop) => stop.photos)
            .where((it) => it.caption != null)
            .length,
      ),
    );
    expect(
      'cake'.allMatches(words.join()),
      hasLength(sentences),
    );
    for (final page in pages) {
      final whole = (Offset.zero & page.size).inflate(0.01);
      final boxes = [for (final box in boxesOn(page)) box.deflate(0.01)];
      for (final (index, box) in boxes.indexed) {
        expect(whole.contains(box.topLeft), isTrue);
        expect(whole.contains(box.bottomRight), isTrue);
        for (final other in boxes.skip(index + 1)) {
          expect(box.overlaps(other), isFalse, reason: '$box and $other');
        }
      }
    }
  }

  test('three stops whose words need more than their share of a page', () {
    checkLayout([3, 1, 3], 33, 1);
  });

  test('a long report alone', () => checkLayout([], 150, 1));

  test('two stops with a photo each can share a row', () {
    final pages = EventSummaryPaper(
      _summary([
        for (var i = 0; i < 6; i++)
          EventSummaryStop(
            time: '1$i:05',
            name: 'Quay $i',
            texts: ['Note $i.'],
            photos: [EventSummaryPhoto('$i', aspect: 1, time: '1$i:20')],
          ),
      ]),
      shareLabels,
    ).pages;

    final row = pages
        .skip(1)
        .map((it) => it.photos.toList())
        .firstWhere((it) => it.length > 1);
    expect(row[0].box.top, row[1].box.top);
    expect(row[0].box.right, lessThan(row[1].box.left));
    // Each under its own name, and over what was said there.
    final page = pages.firstWhere((it) => it.photos.contains(row[0]));
    for (final photo in row.take(2)) {
      WordsMark words(String text) => page.marks
          .whereType<WordsMark>()
          .firstWhere((it) => it.words.text!.toPlainText() == text);
      expect(words('Quay ${photo.id}').box.bottom, lessThan(photo.box.top));
      final note = words('Note ${photo.id}.').box;
      expect(note.top, greaterThan(photo.box.bottom));
      expect(note.left, photo.box.left);
    }
  });

  test('a very long title gets smaller, not shorter', () {
    final title = 'The launch of the waddle at the old quay in the snow ' * 3;
    final pages = EventSummaryPaper(
      EventSummary(title: title, when: 'Thu', stops: const []),
      shareLabels,
    ).pages;
    final words = pages.first.marks
        .whereType<WordsMark>()
        .firstWhere((it) => it.words.plainText == title)
        .words;
    expect(words.didExceedMaxLines, isFalse);
    double sizeOf(String title) =>
        EventSummaryPaper(
              EventSummary(title: title, when: 'Thu', stops: const []),
              shareLabels,
            ).pages.first.marks
            .whereType<WordsMark>()
            .first
            .words
            .text!
            .style!
            .fontSize!;
    expect(sizeOf(title), lessThan(sizeOf('The launch')));
  });

  Glados3(
    glados.any.listWithLengthInRange(0, 7, glados.any.intInRange(0, 16)),
    glados.any.intInRange(0, 60),
    glados.any.doubleInRange(0.4, 3),
    ExploreConfig(numRuns: 60),
  ).test(
    'nothing is lost, doubled, cut off or laid over another',
    checkLayout,
    tags: 'glados',
  );

  group('a photo that is looked at closely', () {
    const detail = Rect.fromLTWH(0.6, 0.2, 0.2, 0.3);

    /// The pairs of a photo and its detail, by their boxes.
    List<(PhotoMark, PhotoMark)> pairsOn(
      List<EventSummaryPage> pages,
      String id,
    ) => [
      for (final page in pages.skip(1))
        if (page.photos.where((it) => it.id == id).toList() case [
          final whole,
          final close,
        ])
          (whole, close),
    ];

    test('is there whole, with the detail smaller beside it', () {
      final choice = EventShareChoice.opening(shareSource);
      // The first is the cover, and the last closes the document otherwise.
      for (final id in ['quay-1', 'square-2', 'hall-1']) {
        final pages = EventSummaryPaper(
          shareSummary(choice.zoomed(id, detail)),
          shareLabels,
        ).pages;
        final (whole, close) = pairsOn(pages, id).single;
        expect(whole.part, wholePhoto);
        expect(isWindowIn(detail, close.part), isTrue);
        expect(close.box.left, greaterThan(whole.box.right));
        expect(close.box.width, lessThan(whole.box.width));
        expect(close.box.bottom, closeTo(whole.box.bottom, 0.01));
        // It is not stretched.
        expect(
          close.part.width * 1.5 / close.part.height,
          closeTo(close.box.size.aspectRatio, 0.01),
        );
      }
    });

    test('a long one is as wide as there is room for, and lower', () {
      const banner = Rect.fromLTWH(0.05, 0.4, 0.9, 0.2);
      final pages = EventSummaryPaper(
        shareSummary(
          EventShareChoice.opening(shareSource).zoomed('square-2', banner),
        ),
        shareLabels,
      ).pages;
      final (whole, close) = pairsOn(pages, 'square-2').single;
      expect(isWindowIn(banner, close.part), isTrue);
      expect(close.box.height, lessThan(whole.box.height));
      expect(close.box.bottom, closeTo(whole.box.bottom, 0.01));
    });

    test('cropped as well, nothing of the rest is on any page', () {
      const crop = Rect.fromLTWH(0.5, 0, 0.5, 0.6);
      final pages = EventSummaryPaper(
        shareSummary(
          EventShareChoice.opening(
            shareSource,
          ).cropped('quay-1', crop).zoomed('quay-1', detail),
        ),
        shareLabels,
      ).pages;
      final parts = [
        for (final page in pages)
          for (final mark in page.photos)
            if (mark.id == 'quay-1') mark.part,
      ];
      expect(parts, hasLength(3));
      expect(parts.every((it) => isWindowIn(it, crop)), isTrue);
    });
  });

  test('a stop that closes the document is not announced before', () {
    final pages = EventSummaryPaper(
      shareSummary(
        EventShareChoice.opening(
          shareSource,
        ).copyWith(names: {'hall-1': 'The hall'}),
      ),
      shareLabels,
    ).pages;
    expect(
      wordsOn(pages.skip(1)).where((it) => it == 'The hall'),
      hasLength(2),
      reason: 'on the map, and where it is',
    );
    expect(wordsOn([pages.last]), contains('The hall'));
  });
}
