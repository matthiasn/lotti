import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/logic/event_share.dart';

import '../event_share_fixtures.dart';

List<EventShareStop> _stops(
  List<JournalEntity> linked, {
  JournalEvent? event,
  String? said,
}) => eventShareStops(
  event: event ?? shareGala,
  linked: linked,
  timeLabel: (at) => '${at.hour}:${at.minute}',
  photoPath: (photo) => '/photos/${photo.meta.id}.jpg',
  said: (_) => said,
);

List<List<String>> _ids(List<EventShareStop> stops) => [
  for (final stop in stops) [for (final item in stop.items) item.id],
];

void main() {
  group('stops', () {
    test('are in the order things were recorded, one for each place', () {
      final stops = _stops([
        sharePhoto('c', galaTime(17, 30), place: square),
        sharePhoto('a', galaTime(16, 5), place: quay),
        shareNote('b', galaTime(16, 20), 'Crates.', place: quay),
      ]);

      expect(_ids(stops), [
        ['a', 'b'],
        ['c'],
      ]);
      expect(stops.first.id, 'a');
      expect(stops.first.timeLabel, '16:5');
    });

    test('hold an hour together where the place is not known', () {
      final stops = _stops([
        sharePhoto('a', galaTime(16), place: quay),
        shareNote('b', galaTime(16, 50), 'Still here.'),
        shareNote('c', galaTime(18), 'Elsewhere.'),
      ]);

      expect(_ids(stops), [
        ['a', 'b'],
        ['c'],
      ]);
    });

    test('begin anew on another day and once the event is over', () {
      final event = shareGala.copyWith(
        meta: shareGala.meta.copyWith(dateTo: galaTime(0, 30, 17)),
      );
      final stops = _stops([
        sharePhoto('a', galaTime(23, 50), place: hall),
        sharePhoto('b', galaTime(0, 10, 17), place: hall),
        sharePhoto('c', galaTime(0, 40, 17), place: hall),
      ], event: event);

      expect(_ids(stops), [
        ['a'],
        ['b'],
        ['c'],
      ]);
      expect(
        [for (final stop in stops) stop.isAfterEvent],
        [
          false,
          false,
          true,
        ],
      );
    });

    test('leave out what has neither a photo nor words', () {
      expect(_stops([shareMemo('memo', galaTime(17))]), isEmpty);
      expect(_stops([shareNote('blank', galaTime(17), '  ')]), isEmpty);
    });

    test('know a photo, a note and words that were said apart', () {
      final items = _stops([
        sharePhoto('photo', galaTime(17), note: 'Cake!'),
        shareNote('note', galaTime(17, 1), 'Good cake.', private: true),
        shareMemo('memo', galaTime(17, 2)),
      ], said: 'More cake.').single.items;

      expect(
        [for (final it in items) (it.text, it.isNote, it.isPrivate)],
        [
          ('Cake!', true, false),
          ('Good cake.', true, true),
          ('More cake.', false, false),
        ],
      );
      expect(items.first.photoPath, '/photos/photo.jpg');
      expect(items.last.photoPath, isNull);
    });
  });

  group('a place', () {
    test('counts only if recorded while the event ran', () {
      final items = _stops([
        sharePhoto('during', galaTime(17), place: quay),
        sharePhoto('home', galaTime(23), place: hall),
      ]).expand((stop) => stop.items);

      expect([for (final it in items) it.place], [quay, null]);
    });

    test('of a note dated back into the event is where it was typed', () {
      final home = sharePlace(-53.2, -70.95, at: galaTime(23));
      expect(
        _stops([
          shareNote('a', galaTime(17), 'Good cake.', place: home),
        ]).single.items.single.place,
        isNull,
      );
    });

    test('that is only roughly known gets no dot', () {
      final rough = sharePlace(-53.17, -70.906, accuracy: 5000);
      expect(rough.reach, isNotNull, reason: 'it is known as rough');

      expect(
        _stops([
          sharePhoto('a', galaTime(17), place: rough),
        ]).single.items.single.place,
        isNull,
      );
    });
  });

  test('a report is printed without its Markdown', () {
    expect(
      eventShareReport('# The gala\n\nIt was **loud**.\n\n\n\n- cake'),
      allOf(contains('It was loud.'), isNot(contains('*')), isNot('#')),
    );
    expect(eventShareReport(' \n'), isNull);
    expect(eventShareReport(null), isNull);
  });

  group('at the start', () {
    final choice = EventShareChoice.opening(shareSource);

    test('one open photo of each stop is ticked, and the notes', () {
      expect(choice.photos, {'quay-1', 'square-2', 'hall-1'});
      expect(choice.texts, {'quay-note'});
    });

    test('the cover stands in for its stop', () {
      final source = EventShareSource(
        title: '',
        when: '',
        coverId: 'quay-2',
        stops: shareSource.stops,
      );
      expect(
        EventShareChoice.opening(source).photos,
        {'quay-2', 'square-2', 'hall-1'},
      );
    });

    test('nobody is named, and only a confirmed report is in', () {
      expect(choice.hasPeople, isFalse);
      expect(choice.hasReport, isTrue);
      expect(
        EventShareChoice.opening(
          EventShareSource(
            title: '',
            when: '',
            report: 'A draft.',
            stops: shareSource.stops,
          ),
        ).hasReport,
        isFalse,
      );
    });

    test('a private note is not ticked', () {
      final source = EventShareSource(
        title: '',
        when: '',
        stops: [
          EventShareStop([
            shareItem('n', text: 'Secret.', isNote: true, isPrivate: true),
          ]),
        ],
      );
      expect(EventShareChoice.opening(source).texts, isEmpty);
    });
  });

  test('the numbers skip what is not in and what came after', () {
    expect(
      eventStopNumbers(
        shareSource.stops,
        const EventShareChoice(
          photos: {'quay-1', 'hall-1', 'later-1'},
        ),
      ),
      {'quay-1': 1, 'hall-1': 2},
    );
  });

  group('the summary', () {
    test('holds what is ticked and nothing else', () {
      final summary = shareSummary(
        const EventShareChoice(
          photos: {'quay-2', 'later-1'},
          texts: {'square-said'},
          names: {'quay-1': ' The quay ', 'square-1': '  '},
        ),
      );

      expect(
        [
          for (final stop in summary.stops)
            (
              stop.number,
              stop.name,
              [for (final photo in stop.photos) photo.id],
              stop.texts,
            ),
        ].toString(),
        [
          (1, 'The quay', ['quay-2'], <String>[]),
          (2, null, <String>[], ['What a band.']),
          (null, null, ['later-1'], <String>[]),
        ].toString(),
      );
      expect(summary.report, isNull);
      expect(summary.when, 'Thu, 16 Jul 2026');
      expect(summary.cover?.id, 'quay-2');
    });

    test('names people and has the report only when asked to', () {
      final summary = shareSummary(
        const EventShareChoice(
          photos: {'quay-1'},
          hasPeople: true,
          hasReport: true,
        ),
      );
      expect(summary.when, 'Thu, 16 Jul 2026 · with Pip, Oona');
      expect(summary.report, 'The band was early.');
    });

    test('puts a dot only where something ticked was recorded', () {
      final source = EventShareSource(
        title: '',
        when: '',
        stops: [
          EventShareStop([
            shareItem('here', photo: true, place: quay),
            shareItem('nowhere', photo: true),
          ]),
        ],
      );
      List<EventSummaryStop> placed(Set<String> photos) => shareSummary(
        EventShareChoice(photos: photos),
        source: source,
      ).placed;

      expect(placed({'here'}).single.place, quay);
      expect(placed({'nowhere'}), isEmpty);
    });

    test('has a map only with a dot on it, if wanted and if there is one', () {
      const photos = {'quay-1'};
      bool hasMap(EventShareChoice choice, {bool canMap = true}) =>
          shareSummary(choice, canMap: canMap).hasMap;

      expect(hasMap(const EventShareChoice(photos: photos)), isTrue);
      expect(hasMap(const EventShareChoice(photos: {'later-1'})), isFalse);
      expect(
        hasMap(const EventShareChoice(photos: photos, hasMap: false)),
        isFalse,
      );
      expect(
        hasMap(const EventShareChoice(photos: photos), canMap: false),
        isFalse,
      );
    });

    test('leaves out a photo the device cannot read', () {
      final summary = shareSummary(
        const EventShareChoice(photos: {'quay-1', 'quay-2'}),
        aspects: {'quay-2': 1},
      );
      expect(summary.stops.single.photos.single.id, 'quay-2');
    });

    test('is empty without a stop and without a report', () {
      expect(shareSummary(const EventShareChoice()).isEmpty, isTrue);
      expect(
        shareSummary(const EventShareChoice(hasReport: true)).isEmpty,
        isFalse,
      );
    });
  });
}
