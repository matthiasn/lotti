import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_pages.dart';
import 'package:lotti/features/events/service/event_share_instructor.dart';

import '../../test_data/test_data.dart';

/// The gala of the penguins, from half past four to ten.
final shareGala = JournalEvent(
  meta: testTextEntry.meta.copyWith(
    id: 'gala',
    dateFrom: DateTime(2026, 7, 16, 16),
    dateTo: DateTime(2026, 7, 16, 22),
  ),
  data: const EventData(
    title: 'Waddle Launch Gala',
    stars: 5,
    status: EventStatus.completed,
  ),
);

/// Recorded during the gala, unless [at] says otherwise.
Geolocation sharePlace(
  double latitude,
  double longitude, {
  double? accuracy,
  DateTime? at,
}) => Geolocation(
  createdAt: at ?? DateTime(2026, 7, 16, 17),
  latitude: latitude,
  longitude: longitude,
  geohashString: '',
  accuracy: accuracy,
);

final Geolocation quay = sharePlace(-53.17, -70.906);
final Geolocation square = sharePlace(-53.1625, -70.9081);
final Geolocation hall = sharePlace(-53.1548, -70.899);

Metadata _meta(String id, DateTime at, {bool? private}) =>
    testTextEntry.meta.copyWith(
      id: id,
      createdAt: at,
      dateFrom: at,
      dateTo: at,
      private: private,
    );

DateTime galaTime(int hour, [int minute = 0, int day = 16]) =>
    DateTime(2026, 7, day, hour, minute);

JournalImage sharePhoto(
  String id,
  DateTime at, {
  Geolocation? place,
  String? note,
  bool? private,
}) => testImageEntry.copyWith(
  meta: _meta(id, at, private: private),
  geolocation: place,
  entryText: note == null ? null : EntryText(plainText: note),
);

JournalEntry shareNote(
  String id,
  DateTime at,
  String text, {
  Geolocation? place,
  bool? private,
}) => testTextEntry.copyWith(
  meta: _meta(id, at, private: private),
  geolocation: place,
  entryText: EntryText(plainText: text),
);

JournalAudio shareMemo(String id, DateTime at, {Geolocation? place}) =>
    testAudioEntry.copyWith(meta: _meta(id, at), geolocation: place);

EventShareItem shareItem(
  String id, {
  bool photo = false,
  String? text,
  bool isNote = false,
  bool isPrivate = false,
  Geolocation? place,
  String time = '16:05',
  String? caption,
}) => EventShareItem(
  id: id,
  at: galaTime(16, 5),
  timeLabel: time,
  photoPath: photo ? '/photos/$id.jpg' : null,
  text: text,
  isNote: isNote,
  isPrivate: isPrivate,
  place: place,
  caption: caption,
);

/// Three stops, one private photo, words said, and a note from the day after.
final shareSource = EventShareSource(
  title: 'Waddle Launch Gala',
  when: 'Thu, 16 Jul 2026',
  report: 'The band was early.',
  isReportTicked: true,
  people: 'Pip, Oona',
  stops: [
    EventShareStop([
      shareItem('quay-1', photo: true, place: quay),
      shareItem('quay-2', photo: true, place: quay),
      shareItem('quay-note', text: 'Crates were late.', isNote: true),
    ]),
    EventShareStop([
      shareItem(
        'square-1',
        time: '17:30',
        photo: true,
        isPrivate: true,
        place: square,
      ),
      shareItem('square-2', photo: true, place: square, time: '17:30'),
      shareItem('square-said', text: 'What a band.', place: square),
    ]),
    EventShareStop([
      shareItem('hall-1', time: '20:10', photo: true, place: hall),
    ]),
    EventShareStop([
      shareItem('later-1', photo: true),
      shareItem('later-note', text: 'Two cakes next time.', isNote: true),
    ], isAfterEvent: true),
  ],
);

const EventSummaryLabels shareLabels = (
  credit: 'Generated with Lotti',
  pageOf: _pageOf,
);
String _pageOf(int page, int pages) => '$page of $pages';

EventSummary shareSummary(
  EventShareChoice choice, {
  EventShareSource? source,
  Map<String, double>? aspects,
  bool canMap = true,
}) => EventSummary.of(
  source ?? shareSource,
  choice,
  aspects:
      aspects ??
      {for (final item in (source ?? shareSource).items) item.id: 1.5},
  withPeople: (people) => 'with $people',
  canMap: canMap,
);

/// Everything the pages say, in the order it is painted.
List<String> wordsOn(Iterable<EventSummaryPage> pages) => [
  for (final mark in pages.expand((page) => page.marks))
    if (mark is WordsMark) mark.words.text!.toPlainText(),
];

List<String> photosOn(Iterable<EventSummaryPage> pages) => [
  for (final page in pages)
    for (final photo in page.photos) photo.id,
];

/// The boxes of the marks that must not lie over each other.
List<Rect> boxesOn(EventSummaryPage page) => [
  for (final mark in page.marks)
    if (mark case PhotoMark(:final box) || WordsMark(:final box)) box,
];

/// Answers what the user says about a summary with [answer].
class FakeEventShareInstructor extends Fake implements EventShareInstructor {
  Future<List<EventShareEdit>?> Function() answer = () async => null;
  final said = <String>[];

  @override
  Future<List<EventShareEdit>?> editsFor(
    String said, {
    required String eventId,
    required EventShareSource source,
    required EventShareChoice choice,
  }) {
    this.said.add(said);
    return answer();
  }
}
