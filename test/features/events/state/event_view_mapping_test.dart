import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/state/event_view_mapping.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_video.dart';
import '../../../test_data/test_data.dart';
import '../../relationships/helpers/test_people.dart';
import '../post_event_fixtures.dart';
import '../test_utils.dart';

/// Stands in for the real `TimeOfDay.format(context)` the widgets inject.
///
/// Deliberately 24-hour and marked, so an assertion can tell a label that came
/// through the injected formatter from one the mapping formatted behind its
/// caller's back.
String fakeClock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

JournalEvent _event({
  String id = 'e1',
  String title = 'Anna',
  double stars = 5,
  EventStatus status = EventStatus.completed,
  double coverArtCropX = 0.5,
  String? note,
  String? coverArtId,
}) {
  final now = DateTime(2026, 5, 12);
  return JournalEvent(
    meta: Metadata(
      id: id,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now,
    ),
    data: EventData(
      title: title,
      stars: stars,
      status: status,
      coverArtCropX: coverArtCropX,
      coverArtId: coverArtId,
    ),
    entryText: note == null ? null : EntryText(plainText: note),
  );
}

AiResponseEntry _aiResponse(
  String response, {
  String id = 'ai-1',
  DateTime? dateFrom,
}) {
  final now = dateFrom ?? DateTime(2026, 5, 12);
  return AiResponseEntry(
    meta: Metadata(
      id: id,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now,
    ),
    data: AiResponseData(
      model: 'm',
      systemMessage: '',
      prompt: '',
      thoughts: '',
      response: response,
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('cs');
    await initializeDateFormatting('de');
    await initializeDateFormatting('en');
  });

  final now = DateTime(2026, 6, 19);
  String yearTitle(int year) => year == now.year ? 'Earlier in $year' : '$year';

  EventCardData card(
    String id, {
    DateTime? date,
    EventStatus status = EventStatus.completed,
  }) => buildEventCardData(id: id, sortDate: date, status: status);

  List<EventSection> sectionsFor(
    List<EventCardData> cards, {
    String? undatedTitle,
  }) => groupEventsIntoSections(
    cards,
    now: now,
    upcomingTitle: 'Upcoming',
    yearTitle: yearTitle,
    undatedTitle: undatedTitle,
  );

  group('groupEventsIntoSections', () {
    test('returns empty for no cards', () {
      expect(sectionsFor([]), isEmpty);
    });

    test(
      'future-dated events form an Upcoming section, soonest first',
      () {
        final sections = sectionsFor([
          card('a', date: DateTime(2026, 9)),
          card('b', date: DateTime(2026, 7)),
        ]);
        expect(sections.single.title, 'Upcoming');
        expect(sections.single.upcoming, isTrue);
        expect(sections.single.events.map((e) => e.id), ['b', 'a']);
      },
    );

    test('past events group by year, newest year and event first', () {
      final sections = sectionsFor([
        card('2025a', date: DateTime(2025, 3)),
        card('2026a', date: DateTime(2026, 5)),
        card('2026b', date: DateTime(2026, 2)),
      ]);
      expect(sections.map((s) => s.title), ['Earlier in 2026', '2025']);
      expect(sections.first.upcoming, isFalse);
      expect(sections.first.events.map((e) => e.id), ['2026a', '2026b']);
      expect(sections.last.events.single.id, '2025a');
    });

    test('undated upcoming-status events go to Upcoming', () {
      final sections = sectionsFor([card('plan', status: EventStatus.planned)]);
      expect(sections.single.title, 'Upcoming');
      expect(sections.single.events.single.id, 'plan');
    });

    test('undated past events go to the undated section when titled', () {
      final sections = sectionsFor([card('done')], undatedTitle: 'Undated');
      expect(sections.single.title, 'Undated');
      expect(sections.single.upcoming, isFalse);
    });

    test('drops undated past events when no undated title is given', () {
      expect(sectionsFor([card('done')]), isEmpty);
    });

    test('undated upcoming sorts after dated upcoming', () {
      final sections = sectionsFor([
        card('plan', status: EventStatus.planned),
        card('soon', date: DateTime(2026, 7)),
      ]);
      expect(sections.single.events.map((e) => e.id), ['soon', 'plan']);
    });

    test('keeps a dated upcoming ahead of an undated one listed first', () {
      // Dated card first exercises the comparator's `bd == null` arm (the
      // mirror of the case above, where the undated card leads).
      final sections = sectionsFor([
        card('soon', date: DateTime(2026, 7)),
        card('plan', status: EventStatus.planned),
      ]);
      expect(sections.single.events.map((e) => e.id), ['soon', 'plan']);
    });

    test('mixes upcoming and past sections in order', () {
      final sections = sectionsFor([
        card('future', date: DateTime(2026, 12)),
        card('thisYear', date: DateTime(2026)),
        card('lastYear', date: DateTime(2025, 6)),
      ]);
      expect(
        sections.map((s) => s.title),
        ['Upcoming', 'Earlier in 2026', '2025'],
      );
      expect(sections.first.upcoming, isTrue);
    });
  });

  group('eventWhenLabel', () {
    test('names weekday, date, year and the clock the page formats', () {
      expect(
        eventWhenLabel(
          DateTime(2026, 8, 3, 14),
          formatTime: DateFormat('HH:mm').format,
        ),
        'Mon, 3 Aug 2026 · 14:00',
      );
    });

    test('leaves the current year unsaid, and names any other', () {
      String label(DateTime now) => eventWhenLabel(
        DateTime(2026, 8, 3, 14),
        now: now,
        formatTime: DateFormat('HH:mm').format,
      );
      expect(label(DateTime(2026, 7, 17)), 'Mon, 3 Aug · 14:00');
      expect(label(DateTime(2025, 12, 31)), 'Mon, 3 Aug 2026 · 14:00');
    });

    test('an instant stored in UTC reads in local time in both halves', () {
      final start = DateTime(2026, 8, 3, 14);
      expect(
        eventWhenLabel(
          start.toUtc(),
          formatTime: DateFormat('HH:mm').format,
        ),
        'Mon, 3 Aug 2026 · 14:00',
      );
    });
  });

  group('eventDateLabel', () {
    test('uses day + month within the current year', () {
      expect(
        eventDateLabel(DateTime(2026, 5, 12), DateTime(2026, 6)),
        '12 May',
      );
    });

    test('uses month + year for other years', () {
      expect(
        eventDateLabel(DateTime(2025, 8), DateTime(2026, 6)),
        'Aug 2025',
      );
    });

    test('uses the supplied locale for Czech and German dates', () {
      final date = DateTime(2026, 5, 12);
      final now = DateTime(2026, 6);

      for (final locale in ['cs', 'de']) {
        expect(
          eventDateLabel(date, now, locale: locale),
          DateFormat('d MMM', locale).format(date),
        );
      }
    });
  });

  group('eventCardDataFromEvent', () {
    test('maps core fields and uses the note as a summary', () {
      final data = eventCardDataFromEvent(
        _event(note: 'Surprise party!', coverArtCropX: 0.3),
        dateLabel: '12 May',
        categoryColor: const Color(0xFF112233),
        categoryName: 'Friends',
        fallbackTitle: 'Untitled event',
        photoCount: 4,
        taskCount: 2,
      );
      expect(data.id, 'e1');
      expect(data.title, 'Anna');
      expect(data.dateLabel, '12 May');
      expect(data.sortDate, DateTime(2026, 5, 12));
      expect(data.stars, 5);
      expect(data.categoryName, 'Friends');
      expect(data.categoryColor, const Color(0xFF112233));
      expect(data.coverCropX, 0.3);
      expect(data.summary, 'Surprise party!');
      expect(data.photoCount, 4);
      expect(data.taskCount, 2);
    });

    test('falls back to the localized title when the event has no title', () {
      final data = eventCardDataFromEvent(
        _event(title: '   '),
        dateLabel: '12 May',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
      );
      expect(data.title, 'Untitled event');
    });

    test('carries how new it was', () {
      final event = _event();
      expect(
        eventCardDataFromEvent(
          event.copyWith(
            data: event.data.copyWith(novelty: EventNovelty.different),
          ),
          dateLabel: '12 May',
          categoryColor: const Color(0xFF112233),
          fallbackTitle: 'Untitled event',
        ).novelty,
        EventNovelty.different,
      );
    });

    test("carries the event's language, for the hero to name", () {
      final event = _event();
      final data = eventCardDataFromEvent(
        event.copyWith(data: event.data.copyWith(languageCode: 'de')),
        dateLabel: '12 May',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
      );
      expect(data.languageCode, 'de');
      expect(
        eventCardDataFromEvent(
          event,
          dateLabel: '12 May',
          categoryColor: const Color(0xFF112233),
          fallbackTitle: 'Untitled event',
        ).languageCode,
        isNull,
      );
    });

    test('leaves summary null when there is no note', () {
      final data = eventCardDataFromEvent(
        _event(),
        dateLabel: '12 May',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
      );
      expect(data.summary, isNull);
    });
  });

  group('eventTimelineEntryFor', () {
    ImageProvider fakeImage(JournalImage image) => const AssetImage('x');

    test('maps an image entry to a photo timeline entry', () {
      final image = testImageEntry.copyWith(
        data: testImageEntry.data.copyWith(imageFile: 'test.jpg'),
      );
      final entry = eventTimelineEntryFor(
        image,
        timeLabel: '20:15',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
        imagePathFor: (image) => '/photos/${image.data.imageFile}',
      );
      expect(entry, isNotNull);
      expect(entry!.kind, EventTimelineKind.photo);
      expect(entry.photos, hasLength(1));
      // Carries the source id so the detail view can open the entry.
      expect(entry.entryId, image.meta.id);
      expect(entry.photos.single.filePath, '/photos/test.jpg');
      expect(entry.photos.single.capturedAt, image.data.capturedAt);
      expect(entry.photos.single.fileDate, image.meta.dateFrom);
      expect(entry.photos.single.displayDate, image.data.capturedAt);
      // The photo knows which image it is, so a cover action can name it.
      expect(entry.photos.single.id, image.meta.id);
    });

    group('photo caption', () {
      String? captionWith({
        String? note,
        String? Function(JournalImage image)? imageSummaryFor,
      }) {
        final image = testImageEntry.copyWith(
          entryText: note == null ? null : EntryText(plainText: note),
        );
        return eventTimelineEntryFor(
          image,
          timeLabel: '20:15',
          formatTime: fakeClock,
          imageProviderFor: fakeImage,
          imageSummaryFor: imageSummaryFor,
        )!.text;
      }

      test("prefers the analysis one-liner over the user's note", () {
        expect(
          captionWith(
            note: 'Cake time',
            imageSummaryFor: (image) => ' Friends around a candlelit cake. ',
          ),
          'Friends around a candlelit cake.',
        );
      });

      test('asks for the summary of this exact photo', () {
        final asked = <String>[];
        captionWith(
          imageSummaryFor: (image) {
            asked.add(image.meta.id);
            return null;
          },
        );
        expect(asked, [testImageEntry.meta.id]);
      });

      test('falls back to the note when there is no summary', () {
        expect(
          captionWith(note: ' Cake time ', imageSummaryFor: (_) => null),
          'Cake time',
        );
        expect(captionWith(note: 'Cake time'), 'Cake time');
      });

      test('a blank summary does not hide the note', () {
        expect(
          captionWith(note: 'Cake time', imageSummaryFor: (_) => '   '),
          'Cake time',
        );
      });

      test('no summary and no note leaves the photo uncaptioned', () {
        expect(captionWith(imageSummaryFor: (_) => null), isNull);
      });
    });

    test('maps a point-in-time text entry to a note timeline entry', () {
      final instant = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(dateTo: testTextEntry.meta.dateFrom),
      );
      final entry = eventTimelineEntryFor(
        instant,
        timeLabel: '20:40',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
      );
      expect(entry!.kind, EventTimelineKind.note);
      expect(entry.text, 'test entry text');
    });

    test('maps a spanning text entry to a time-recording timeline entry', () {
      // testTextEntry spans 13:00–14:00, so it reads as a tracked interval.
      final entry = eventTimelineEntryFor(
        testTextEntry,
        timeLabel: '13:00',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
      );
      expect(entry!.kind, EventTimelineKind.timeRecording);
      expect(entry.endTimeLabel, '14:00');
      expect(entry.durationLabel, '1h');
      expect(entry.text, 'test entry text');
    });

    test('maps a video to a video timeline entry with its caption', () {
      final video = testVideo('fjord').copyWith(
        entryText: const EntryText(plainText: ' First ferry of the day '),
      );
      final entry = eventTimelineEntryFor(
        video,
        timeLabel: '21:30',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
      );
      expect(entry!.kind, EventTimelineKind.video);
      expect(entry.video, video);
      expect(entry.entryId, 'fjord');
      expect(entry.text, 'First ferry of the day');
    });

    test('maps an audio entry to an audio timeline entry with a duration', () {
      final entry = eventTimelineEntryFor(
        testAudioEntry,
        timeLabel: '21:30',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
      );
      expect(entry!.kind, EventTimelineKind.audio);
      expect(entry.durationLabel, isNotNull);
      expect(entry.entryId, testAudioEntry.meta.id);
    });

    test("carries a voice memo's summary, trimmed, from audioSummaryFor", () {
      JournalAudio? resolvedFor;
      final entry = eventTimelineEntryFor(
        testAudioEntry,
        timeLabel: '21:30',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
        audioSummaryFor: (audio) {
          resolvedFor = audio;
          return '  A toast to the skaters.  ';
        },
      );
      expect(entry!.summary, 'A toast to the skaters.');
      expect(resolvedFor, same(testAudioEntry));
    });

    test('a voice memo without a summary, or a blank one, has none', () {
      for (final answer in [null, '   ']) {
        final entry = eventTimelineEntryFor(
          testAudioEntry,
          timeLabel: '21:30',
          formatTime: fakeClock,
          imageProviderFor: fakeImage,
          audioSummaryFor: (_) => answer,
        );
        expect(entry!.summary, isNull);
      }
    });

    test('clamps a reversed audio range to a 0:00 duration', () {
      final reversed = testAudioEntry.copyWith(
        data: testAudioEntry.data.copyWith(
          dateFrom: DateTime(2026, 1, 1, 10, 0, 30),
          dateTo: DateTime(2026, 1, 1, 10),
        ),
      );
      final entry = eventTimelineEntryFor(
        reversed,
        timeLabel: '21:30',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
      );
      expect(entry!.durationLabel, '0:00');
    });

    test('returns null for non-timeline entries such as tasks', () {
      expect(
        eventTimelineEntryFor(
          testTask,
          timeLabel: '21:30',
          formatTime: fakeClock,
          imageProviderFor: fakeImage,
        ),
        isNull,
      );
    });

    test("a recording's end label comes from the injected formatter", () {
      // The bug: the end of a span was formatted in-place with a hard-wired
      // `DateFormat('HH:mm')`, so it stayed 24-hour on a 12-hour device even
      // though the start label beside it honoured the caller's format.
      final entry = eventTimelineEntryFor(
        testTextEntry,
        timeLabel: '1:00 PM',
        formatTime: (t) =>
            '${t.hour % 12}:'
            '${t.minute.toString().padLeft(2, '0')} PM',
        imageProviderFor: fakeImage,
      );

      expect(entry!.endTimeLabel, '2:00 PM');
    });
  });

  group('eventPersonFor', () {
    test('carries the name and the face the chip draws', () {
      final person = makeTestPerson(
        id: 'pip',
        title: 'Pip Penguin',
        nickname: 'Pip',
        avatarImageId: 'avatar-1',
      );

      final mapped = eventPersonFor(person);

      expect(mapped.id, 'pip');
      expect(mapped.name, 'Pip Penguin');
      expect(mapped.avatarImageId, 'avatar-1');
      expect(mapped.avatarCrop, isNull);
    });
  });

  group('eventDetailDataFromEntities', () {
    ImageProvider fakeImage(JournalImage image) => NetworkImage(image.meta.id);

    EventDetailData detail(JournalEvent event, List<JournalEntity> linked) =>
        eventDetailDataFromEntities(
          event: event,
          linked: linked,
          now: now,
          locale: 'en',
          categoryColor: const Color(0xFF112233),
          categoryName: 'Friends',
          fallbackTitle: 'Untitled event',
          formatTime: fakeClock,
          imageProviderFor: fakeImage,
        );

    test('threads the photo summaries through to the timeline', () {
      final data = eventDetailDataFromEntities(
        event: _event(),
        linked: [testImageEntry, testTextEntry],
        now: now,
        locale: 'en',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
        imageSummaryFor: (image) => 'Seen: ${image.meta.id}',
      );
      final photo = data.timeline.singleWhere(
        (entry) => entry.kind == EventTimelineKind.photo,
      );
      expect(photo.text, 'Seen: ${testImageEntry.meta.id}');
      // A text beat is not a photo: it keeps its own text.
      final note = data.timeline.singleWhere(
        (entry) => entry.kind != EventTimelineKind.photo,
      );
      expect(note.text, testTextEntry.entryText!.plainText.trim());
    });

    test('builds card, timeline, tasks and a when label from links', () {
      final data = detail(_event(note: 'A lovely night.'), [
        testTextEntry,
        testImageEntry,
        testAudioEntry,
        testTask,
      ]);
      expect(data.card.title, 'Anna');
      expect(data.whenLabel, isNotNull);
      // photo + note + audio map to the timeline; the task does not.
      expect(data.timeline, hasLength(3));
      // The linked task itself, for the task page's own linked-task row.
      expect(data.tasks.single, same(testTask));
      // No coverArtId → the first linked image is the cover.
      expect(
        (data.card.coverImage! as NetworkImage).url,
        testImageEntry.meta.id,
      );
      // No AI response → the event note is the summary.
      expect(data.summary, 'A lovely night.');
    });

    test('the when label and timeline clocks use the injected formatter', () {
      // Both the header's "date · time" and every timeline row used to carry
      // a hard-wired `HH:mm`, so an event at 20:15 read "20:15" for a user on
      // a 12-hour device. Feeding a marked formatter proves neither builds a
      // clock label of its own any more.
      final data = eventDetailDataFromEntities(
        event: _event(),
        linked: [testTextEntry],
        now: now,
        locale: 'en',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
        formatTime: (_) => '<clock>',
        imageProviderFor: fakeImage,
      );

      expect(data.whenLabel, endsWith(' · <clock>'));
      // The note was written on another day.
      expect(data.timeline.single.timeLabel, '7 Jul 2022, <clock>');
      expect(data.timeline.single.startTimeLabel, '<clock>');
      expect(data.timeline.single.endTimeLabel, '<clock>');
    });

    test('the when label reads one local instant for date and clock', () {
      // `dateFrom` round-trips through toIso8601String/DateTime.parse, so an
      // entity synced from a device that stored UTC comes back isUtc-flagged.
      // Both DateFormat and TimeOfDay.fromDateTime read that DateTime's own
      // fields, so an unconverted value printed the UTC wall clock in the
      // header while the timeline rows below it printed the local one.
      final utcEvent = _event().copyWith(
        meta: _event().meta.copyWith(
          dateFrom: DateTime.utc(2026, 5, 12, 22, 30),
        ),
      );
      final local = DateTime.utc(2026, 5, 12, 22, 30).toLocal();

      final data = eventDetailDataFromEntities(
        event: utcEvent,
        linked: const [],
        now: now,
        locale: 'en',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
      );

      // Both halves must describe the same local moment as the timeline does.
      expect(data.whenLabel, endsWith(' · ${fakeClock(local)}'));
      expect(
        data.whenLabel,
        startsWith(DateFormat('EEE, d MMM yyyy', 'en').format(local)),
      );
    });

    group('of several days', () {
      final first = DateTime(2019, 9, 17, 9, 5);
      JournalEvent trip({DateTime? from, DateTime? to}) => _event().copyWith(
        meta: _event().meta.copyWith(
          dateFrom: from ?? first,
          dateTo: to ?? DateTime(2019, 9, 21, 12),
        ),
      );

      test('the when label has the first and the last day, and no time', () {
        expect(
          detail(trip(), const []).whenLabel,
          'Tue, 17 Sep – Sat, 21 Sep 2019',
        );
        expect(
          detail(
            trip(
              from: DateTime(2018, 12, 30),
              to: DateTime(2019, 1, 2),
            ),
            const [],
          ).whenLabel,
          'Sun, 30 Dec 2018 – Wed, 2 Jan 2019',
        );
        // Later the same day is one day.
        expect(
          detail(trip(to: DateTime(2019, 9, 17, 23)), const []).whenLabel,
          'Tue, 17 Sep 2019 · 09:05',
        );
      });

      test('a row says its day where that is not the first', () {
        JournalEntity at(String id, DateTime date) => testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            id: id,
            dateFrom: date,
            dateTo: date,
          ),
        );
        final rows = detail(trip(), [
          at('first', DateTime(2019, 9, 17, 18)),
          at('next', DateTime(2019, 9, 18, 10, 30)),
          at('years on', DateTime(2026, 5, 2, 21)),
        ]).timeline;
        expect(rows.map((it) => it.timeLabel), [
          '18:00',
          '18 Sep, 10:30',
          '2 May 2026, 21:00',
        ]);
      });
    });

    test('an imported post is a row with its words', () {
      EventTimelineEntry row(SocialPostEntry post) =>
          detail(_event(), [post]).timeline.single;
      final post = nuukPost();
      expect(row(post).kind, EventTimelineKind.post);
      expect(row(post).entryId, post.meta.id);
      expect(row(post).post, post.data);
      expect(row(post).text, 'The whole harbour came out to wave.');
      final mute = post.copyWith(
        entryText: null,
        data: post.data.copyWith(place: 'Nuuk harbour'),
      );
      expect(row(mute).text, 'Nuuk harbour');
      expect(
        row(mute.copyWith(data: mute.data.copyWith(title: 'Greenland'))).text,
        'Greenland',
      );
    });

    test('the when label keeps its locale-formatted date half', () {
      final data = eventDetailDataFromEntities(
        event: _event(),
        linked: const [],
        now: now,
        locale: 'en',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
        formatTime: (_) => '<clock>',
        imageProviderFor: fakeImage,
      );

      // Splitting the combined pattern must not lose the date half.
      expect(data.whenLabel, 'Tue, 12 May 2026 · <clock>');
    });

    test('uses the image matching coverArtId as the cover', () {
      final data = detail(_event(coverArtId: testImageEntry.meta.id), [
        testImageEntry,
      ]);
      expect(
        (data.card.coverImage! as NetworkImage).url,
        testImageEntry.meta.id,
      );
    });

    test('collects all linked photos oldest-first for the gallery', () {
      final later = testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(
          id: 'img-later',
          dateFrom: DateTime(2026, 5, 12, 21),
        ),
      );
      // Out-of-order input with a non-image mixed in; only images appear,
      // oldest first.
      final data = detail(_event(), [later, testTextEntry, testImageEntry]);
      expect(
        data.photos.map((p) => (p.image as NetworkImage).url).toList(),
        [testImageEntry.meta.id, 'img-later'],
      );
    });

    test('has no cover when there are no linked images', () {
      final data = detail(_event(), [testTextEntry]);
      expect(data.card.coverImage, isNull);
    });

    // The gallery badges the chosen cover, and only it.
    test('a resolvable coverArtId is the cover and badges exactly that '
        'photo', () {
      final later = testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(
          id: 'img-later',
          dateFrom: DateTime(2026, 5, 12, 21),
        ),
      );
      final data = detail(_event(coverArtId: testImageEntry.meta.id), [
        later,
        testImageEntry,
      ]);

      expect(
        (data.card.coverImage! as NetworkImage).url,
        testImageEntry.meta.id,
      );
      expect(data.photos.map((p) => p.id), [
        testImageEntry.meta.id,
        'img-later',
      ]);
      expect(data.photos.map((p) => p.isCover), [true, false]);
    });

    test('the default is the first photo added, and not a choice: nothing '
        'is badged', () {
      // Added later, whatever its capture date: pasted now, or picked from
      // the camera roll with a capture older than the cover's.
      for (final capture in [DateTime(2026, 5, 12, 21), DateTime(2020)]) {
        final later = testImageEntry.copyWith(
          meta: testImageEntry.meta.copyWith(
            id: 'img-later',
            dateFrom: capture,
            createdAt: testImageEntry.meta.createdAt.add(
              const Duration(days: 1),
            ),
          ),
        );
        final data = detail(_event(), [later, testImageEntry]);

        expect(
          (data.card.coverImage! as NetworkImage).url,
          testImageEntry.meta.id,
        );
        expect(data.photos.map((p) => p.isCover), [false, false]);
      }
    });

    test('the default follows when each photo was linked to the event, not '
        'how old its entry is', () {
      // Imported long before the cover, linked to this event after it.
      final reused = testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(
          id: 'img-reused',
          createdAt: DateTime(2020),
        ),
      );
      final data = eventDetailDataFromEntities(
        event: _event(),
        linked: [reused, testImageEntry],
        linkedAt: {
          testImageEntry.meta.id: DateTime(2026, 5),
          'img-reused': DateTime(2026, 6),
        },
        now: now,
        locale: 'en',
        categoryColor: const Color(0xFF112233),
        fallbackTitle: 'Untitled event',
        formatTime: fakeClock,
        imageProviderFor: fakeImage,
      );

      expect(
        (data.card.coverImage! as NetworkImage).url,
        testImageEntry.meta.id,
      );
    });

    test('a coverArtId that no longer resolves counts as no choice', () {
      final data = detail(_event(coverArtId: 'img-gone'), [testImageEntry]);

      expect(
        (data.card.coverImage! as NetworkImage).url,
        testImageEntry.meta.id,
      );
      expect(data.photos.single.isCover, isFalse);
    });

    test('prefers a linked AI response over the note for the summary', () {
      final data = detail(_event(note: 'note'), [
        _aiResponse('AI generated recap'),
      ]);
      expect(data.summary, 'AI generated recap');
    });

    test('selects the newest AI response when several are linked', () {
      // Pass them out of timestamp order to prove the selection sorts rather
      // than relying on link/iteration order.
      final data = detail(_event(note: 'note'), [
        _aiResponse(
          'Newest recap',
          id: 'ai-new',
          dateFrom: DateTime(2026, 5, 12),
        ),
        _aiResponse(
          'Oldest recap',
          id: 'ai-old',
          dateFrom: DateTime(2026, 5, 10),
        ),
        _aiResponse(
          'Middle recap',
          id: 'ai-mid',
          dateFrom: DateTime(2026, 5, 11),
        ),
      ]);
      expect(data.summary, 'Newest recap');
    });

    test('summary is null with no note and no AI response', () {
      final data = detail(_event(), const []);
      expect(data.summary, isNull);
    });

    group('places', () {
      final start = DateTime(2026, 5, 12, 19);
      final end = DateTime(2026, 5, 12, 23);
      final gala = _event().copyWith(
        meta: _event().meta.copyWith(dateFrom: start, dateTo: end),
      );

      /// A note recorded at [at]; [locatedAt] is when its location was taken,
      /// which only a note dated by hand keeps apart from its own time.
      JournalEntity note(
        DateTime at, {
        double latitude = 52.5,
        DateTime? locatedAt,
      }) => testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(dateFrom: at, dateTo: at),
        geolocation: Geolocation(
          createdAt: locatedAt ?? at,
          latitude: latitude,
          longitude: 13.4,
          geohashString: '',
        ),
      );

      List<double> latitudes(List<Geolocation> places) => [
        for (final place in places) place.latitude,
      ];

      test('only entries recorded between start and end count as during', () {
        const tick = Duration(milliseconds: 1);
        final data = detail(gala, [
          note(start.subtract(tick), latitude: 1),
          note(start, latitude: 2),
          note(DateTime(2026, 5, 12, 21), latitude: 3),
          // The same instant as the end, as another device stores it.
          note(end.toUtc(), latitude: 4),
          note(end.add(tick), latitude: 5),
          note(DateTime(2026, 5, 13, 9), latitude: 6),
        ]);

        expect(latitudes(data.placesDuringEvent), [2, 3, 4]);
        expect(latitudes(data.places), [1, 2, 3, 4, 5, 6]);
      });

      test('places come in the order they were recorded, not that of the '
          'entries', () {
        final entries = [
          note(
            DateTime(2026, 5, 12, 20),
            latitude: 2,
            locatedAt: DateTime(2026, 5, 12, 22),
          ),
          note(DateTime(2026, 5, 12, 21), latitude: 1),
        ];
        final data = detail(gala, entries);
        expect(latitudes(data.placesDuringEvent), [1, 2]);
        expect(latitudes(data.places), [1, 2]);
      });

      test('a note dated back into the event keeps where it was typed out', () {
        final data = detail(gala, [
          note(
            DateTime(2026, 5, 12, 21),
            locatedAt: DateTime(2026, 5, 13, 9),
          ),
        ]);

        expect(data.placesDuringEvent, isEmpty);
        expect(data.places, hasLength(1));
      });

      test('an event without a span places nothing during it', () {
        for (final dateTo in [
          start,
          start.subtract(const Duration(hours: 1)),
        ]) {
          final data = detail(
            gala.copyWith(meta: gala.meta.copyWith(dateTo: dateTo)),
            [note(start), note(dateTo)],
          );
          expect(data.placesDuringEvent, isEmpty);
          expect(data.places, hasLength(2));
        }
      });

      test('entries without a usable location are left out of both', () {
        final at = DateTime(2026, 5, 12, 21);
        final data = detail(gala, [
          note(at).copyWith(geolocation: null),
          note(at, latitude: double.nan),
          note(at, latitude: 0),
        ]);

        expect(data.places, isEmpty);
        expect(data.placesDuringEvent, isEmpty);
      });
    });
  });
}
