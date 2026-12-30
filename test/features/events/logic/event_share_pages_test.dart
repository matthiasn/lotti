import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart' hide expect, group, setUp, test;
import 'package:glados/glados.dart' hide any;
import 'package:glados/glados.dart' as glados show any;
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_pages.dart';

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
]) => [for (var i = 0; i < count; i++) (id: '$name-$i', aspect: aspect)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a day with a few photos is one page, without a page number', () {
    final paper = EventSummaryPaper(
      shareSummary(EventShareChoice.opening(shareSource)),
      shareLabels,
    );

    final page = paper.pages.single;
    expect(page.size, EventSummaryPaper.size);
    expect(paper.photosTooMany, isNull);
    expect(photosOn([page]), {'quay-1', 'square-2', 'hall-1'});
    expect(
      wordsOn([page]),
      containsAll([
        'Waddle Launch Gala',
        'Thu, 16 Jul 2026',
        'The band was early.',
        'Crates were late.',
        '© OpenStreetMap',
        'Generated with Lotti',
      ]),
    );
    expect(wordsOn([page]), isNot(contains('1 of 1')));
    expect(
      page.marks.whereType<NumberMark>().map((it) => it.words.plainText),
      containsAll(['1', '2', '3']),
    );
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
    final page = EventSummaryPaper(
      _summary([
        const EventSummaryStop(time: '16:05', number: 1, texts: ['Crates.']),
      ]),
      shareLabels,
    ).pages.single;
    expect(page.photos, isEmpty);
    expect(page.marks.whereType<ShadeMark>(), isEmpty);
    expect(wordsOn([page]), containsAll(['Waddle Launch Gala', 'Crates.']));
  });

  test('too many photos take more pages, and it says how many too many', () {
    final summary = _summary([
      for (final stop in ['a', 'b', 'c'])
        EventSummaryStop(time: '16:05', number: 1, photos: _photos(stop, 14)),
    ]);
    final paper = EventSummaryPaper(summary, shareLabels);

    expect(paper.pages.length, greaterThan(1));
    expect(wordsOn(paper.pages), contains('2 of ${paper.pages.length}'));
    // Without that many it is one page, and with one more it is not.
    final tooMany = paper.photosTooMany!;
    int pagesWithout(int fewer) {
      final stops = [...summary.stops];
      for (var i = 0; i < fewer; i++) {
        stops.sort((a, b) => b.photos.length.compareTo(a.photos.length));
        stops[0] = stops[0].copyWith(
          photos: stops[0].photos.sublist(0, stops[0].photos.length - 1),
        );
      }
      return EventSummaryPaper(
        summary.withStops(stops),
        shareLabels,
      ).pages.length;
    }

    expect(pagesWithout(tooMany), 1);
    expect(pagesWithout(tooMany - 1), greaterThan(1));
  });

  test('a long report begins on the first page and is there in full', () {
    final report = [for (var i = 0; i < 400; i++) 'Sentence number $i.'];
    final pages = EventSummaryPaper(
      _summary([
        EventSummaryStop(photos: _photos('a', 3)),
      ], report: report.join(' ')),
      shareLabels,
    ).pages;

    expect(pages.length, greaterThan(1));
    expect(wordsOn(pages.take(1)).join(' '), contains(report.first));
    expect(
      wordsOn(pages).join(' ').replaceAll(RegExp(r'\s+'), ' '),
      contains(report[200]),
    );
    final said = wordsOn(pages).join(' ');
    expect(report.where((it) => !said.contains(it)), isEmpty);
  });

  group('rows of photos', () {
    test('are as many as asked for, about as high as each other', () {
      final photos = [
        for (final (index, aspect) in [3.0, 1.0, 1.0, 1.5].indexed)
          (id: '$index', aspect: aspect),
      ];
      expect(
        [
          for (final rows in photoRows(photos))
            [for (final row in rows) row.length],
        ],
        [
          [4],
          [1, 3],
          [1, 2, 1],
          [1, 1, 1, 1],
        ],
      );
    });
  });

  Glados3(
    glados.any.listWithLengthInRange(0, 7, glados.any.intInRange(0, 16)),
    glados.any.intInRange(0, 60),
    glados.any.doubleInRange(0.4, 3),
    ExploreConfig(numRuns: 60),
  ).test('nothing is lost, doubled, cut off or laid over another', (
    counts,
    sentences,
    aspect,
  ) {
    final stops = [
      for (final (index, count) in counts.indexed)
        EventSummaryStop(
          time: '16:05',
          number: index + 1,
          texts: ['Note $index. ${'It was loud. ' * (sentences % 9)}'.trim()],
          photos: _photos('$index', count, aspect),
        ),
    ];
    final pages = EventSummaryPaper(
      _summary(
        stops,
        report: sentences == 0 ? null : 'Good cake. ' * sentences,
      ),
      shareLabels,
    ).pages;

    expect(
      photosOn(pages)..sort(),
      [for (final stop in stops) ...stop.photos.map((it) => it.id)]..sort(),
    );
    final words = wordsOn(pages);
    for (var i = 0; i < stops.length; i++) {
      expect(words.where((it) => it.startsWith('Note $i.')), hasLength(1));
    }
    for (final page in pages) {
      final whole = (Offset.zero & page.size).inflate(0.01);
      // The title lies on the cover on purpose.
      final cover = pages.first == page && page.photos.isNotEmpty
          ? page.photos.first.box
          : Rect.zero;
      final boxes = [
        for (final box in boxesOn(page))
          if (box != cover && !cover.overlaps(box)) box.deflate(0.01),
      ];
      for (final (index, box) in boxes.indexed) {
        expect(whole.contains(box.topLeft), isTrue);
        expect(whole.contains(box.bottomRight), isTrue);
        for (final other in boxes.skip(index + 1)) {
          expect(box.overlaps(other), isFalse, reason: '$box and $other');
        }
      }
    }
  }, tags: 'glados');
}
