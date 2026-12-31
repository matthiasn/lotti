import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/state/event_share_source.dart';

import '../../relationships/helpers/test_people.dart';
import '../event_report_fixtures.dart';
import '../event_share_fixtures.dart';

EventShareSource _source({
  JournalEvent? event,
  List<JournalEntity> linked = const [],
  List<RelationshipEntry> people = const [],
  TaskDocumentEntry? report,
  String? reportText,
}) => eventShareSourceOf(
  event: event ?? shareGala,
  linked: linked,
  people: people,
  report: report,
  reportText: reportText,
  fallbackTitle: 'Event',
  locale: 'en',
  formatTime: (time) => '${time.hour}h',
  photoPath: (photo) => '/photos/${photo.meta.id}.jpg',
  said: (_) => 'Said.',
  captionOf: (photo) => 'On ${photo.meta.id}.',
);

void main() {
  setUpAll(initializeDateFormatting);

  test('says what the event was called and when it was', () {
    final source = _source();
    expect(source.title, 'Waddle Launch Gala');
    expect(source.when, 'Thu, 16 Jul 2026');
    expect(
      _source(
        event: shareGala.copyWith(data: shareGala.data.copyWith(title: ' ')),
      ).title,
      'Event',
    );
  });

  test('has the time of each entry, and its day if that is another', () {
    final source = _source(
      linked: [
        sharePhoto('a', galaTime(17)),
        shareMemo('b', galaTime(9, 0, 17)),
      ],
    );
    expect(
      [for (final item in source.items) item.timeLabel],
      ['17h', '17 Jul, 9h'],
    );
    expect(source.items.last.text, 'Said.');
  });

  test('the cover is the chosen photo as it was cropped, or the default', () {
    final photos = [
      sharePhoto('a', galaTime(17)),
      sharePhoto('b', galaTime(18)),
    ];
    JournalEvent covered(String? id) => shareGala.copyWith(
      data: shareGala.data.copyWith(coverArtId: id, coverArtCropX: 0.2),
    );

    final chosen = _source(event: covered('b'), linked: photos);
    expect((chosen.coverId, chosen.coverCropX), ('b', 0.2));
    final gone = _source(event: covered('unlinked'), linked: photos);
    expect((gone.coverId, gone.coverCropX), ('a', 0.5));
    expect(_source().coverId, isNull);
  });

  group('the report is ticked', () {
    TaskDocumentEntry report({bool closed = true, bool? private}) {
      final entry = eventReportDocument(
        eventReportVersion(),
        closedNumber: closed ? 1 : null,
      );
      return entry.copyWith(meta: entry.meta.copyWith(private: private));
    }

    bool isTicked(TaskDocumentEntry? report) =>
        _source(report: report, reportText: 'It was *loud*.').isReportTicked;

    test('only once the user confirmed it, and never a private one', () {
      expect(isTicked(report()), isTrue);
      expect(isTicked(report(closed: false)), isFalse);
      expect(isTicked(report(private: true)), isFalse);
      expect(isTicked(null), isFalse);
    });

    test('and is plain text', () {
      expect(
        _source(report: report(), reportText: 'It was *loud*.').report,
        'It was loud.',
      );
    });
  });

  test('a photo knows what is on it', () {
    final source = _source(linked: [sharePhoto('a', galaTime(17))]);
    expect(source.items.single.caption, 'On a.');
  });

  test('people are named one after the other', () {
    expect(_source().people, isNull);
    final people = [
      makeTestPerson(id: 'p1', title: 'Pip'),
      makeTestPerson(id: 'p2', title: 'Oona'),
    ];
    expect(_source(people: people).people, 'Pip, Oona');
  });
}
