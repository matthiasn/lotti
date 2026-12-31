import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/events/state/events_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

JournalEvent _event({
  required String id,
  String? categoryId = 'cat-1',
  String? coverArtId,
  EventStatus status = EventStatus.completed,
}) {
  final now = DateTime(2026, 5, 12);
  return JournalEvent(
    meta: Metadata(
      id: id,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now,
      categoryId: categoryId,
    ),
    data: EventData(
      title: 'Event $id',
      stars: 4,
      status: status,
      coverArtId: coverArtId,
    ),
  );
}

JournalImage _image(String id, {DateTime? dateFrom, DateTime? createdAt}) {
  final now = DateTime(2026, 5, 12);
  final from = dateFrom ?? now;
  return JournalImage(
    meta: Metadata(
      id: id,
      createdAt: createdAt ?? now,
      updatedAt: now,
      dateFrom: from,
      dateTo: from,
    ),
    data: ImageData(
      capturedAt: now,
      imageId: id,
      imageFile: '$id.jpg',
      imageDirectory: '/images/2026/',
    ),
  );
}

LinkedDbEntry _link(
  String id, {
  required String from,
  required String to,
  DateTime? createdAt,
  DateTime? serializedAt,
}) {
  final now = DateTime(2026, 5, 12);
  return LinkedDbEntry(
    id: id,
    fromId: from,
    toId: to,
    type: 'BasicLink',
    serialized: serializedAt == null
        ? '{}'
        : jsonEncode(
            EntryLink.basic(
              id: id,
              fromId: from,
              toId: to,
              createdAt: serializedAt,
              updatedAt: serializedAt,
              vectorClock: null,
            ).toJson(),
          ),
    hidden: false,
    createdAt: createdAt ?? now,
    updatedAt: now,
  );
}

Future<List<ResolvedEvent>> _loadAllResolvedEvents() async =>
    (await loadResolvedEventsPage(limit: 1000, offset: 0)).events;

void main() {
  late MockJournalDb db;
  late MockEntitiesCacheService cache;
  late MockUpdateNotifications updateNotifications;
  late Directory docDir;

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(<bool>[]);
    registerFallbackValue(<int>[]);
  });

  setUp(() async {
    await getIt.reset();
    db = MockJournalDb();
    cache = MockEntitiesCacheService();
    updateNotifications = MockUpdateNotifications();
    docDir = Directory.systemTemp;

    when(
      () => updateNotifications.updateStream,
    ).thenAnswer((_) => const Stream<Set<String>>.empty());

    // No linked photos by default; individual tests override for the fallback.
    when(
      () => db.linksFromIds(any()),
    ).thenReturn(MockSelectable<LinkedDbEntry>([]));

    when(() => cache.showPrivateEntries).thenReturn(true);
    when(() => cache.getCategoryById(any())).thenReturn(
      CategoryDefinition(
        id: 'cat-1',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        name: 'Friends',
        vectorClock: null,
        private: false,
        active: true,
        color: '#E91E63',
      ),
    );

    getIt
      ..registerSingleton<JournalDb>(db)
      ..registerSingleton<EntitiesCacheService>(cache)
      ..registerSingleton<UpdateNotifications>(updateNotifications)
      ..registerSingleton<Directory>(docDir);
  });

  tearDown(() async => getIt.reset());

  void stubEvents(List<JournalEntity> events) {
    when(
      () => db.getJournalEntities(
        types: any(named: 'types'),
        ids: any(named: 'ids'),
        starredStatuses: any(named: 'starredStatuses'),
        privateStatuses: any(named: 'privateStatuses'),
        flaggedStatuses: any(named: 'flaggedStatuses'),
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => events);
  }

  test('queries JournalEvent entities and resolves category styling', () async {
    stubEvents([_event(id: 'e1')]);
    when(() => db.getJournalEntitiesForIds(any())).thenAnswer((_) async => []);

    final resolved = await _loadAllResolvedEvents();

    expect(resolved, hasLength(1));
    expect(resolved.single.event.meta.id, 'e1');
    expect(resolved.single.categoryName, 'Friends');
    expect(resolved.single.categoryColor, const Color(0xFFE91E63));
    expect(resolved.single.coverImage, isNull);

    final captured = verify(
      () => db.getJournalEntities(
        types: captureAny(named: 'types'),
        ids: any(named: 'ids'),
        starredStatuses: any(named: 'starredStatuses'),
        privateStatuses: any(named: 'privateStatuses'),
        flaggedStatuses: any(named: 'flaggedStatuses'),
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).captured.single;
    expect(captured, const ['JournalEvent']);
  });

  test('resolves a cover image from coverArtId', () async {
    stubEvents([_event(id: 'e1', coverArtId: 'img-1')]);
    when(
      () => db.getJournalEntitiesForIds(any()),
    ).thenAnswer((_) async => [_image('img-1')]);

    final resolved = await _loadAllResolvedEvents();

    final cover = resolved.single.coverImage;
    expect(cover, isA<FileImage>());
    expect(
      (cover! as FileImage).file.path,
      getFullImagePath(_image('img-1'), documentsDirectory: docDir.path),
    );
  });

  test(
    'resolves no cover when the event has neither cover art nor photos',
    () async {
      stubEvents([_event(id: 'e1')]);

      final resolved = await _loadAllResolvedEvents();

      expect(resolved.single.coverImage, isNull);
      // No cover-art ids → the by-id fetch is skipped; the fallback queries
      // links, finds none, and resolves no image.
      verify(() => db.linksFromIds(any())).called(1);
      verifyNever(() => db.getJournalEntitiesForIds(any()));
    },
  );

  test('falls back to a linked photo when no cover art is set', () async {
    stubEvents([_event(id: 'e1')]);
    when(
      () => db.linksFromIds(any()),
    ).thenReturn(
      MockSelectable<LinkedDbEntry>([_link('l1', from: 'e1', to: 'img-1')]),
    );
    when(
      () => db.getJournalEntitiesForIds(any()),
    ).thenAnswer((_) async => [_image('img-1')]);

    final resolved = await _loadAllResolvedEvents();

    final cover = resolved.single.coverImage;
    expect(cover, isA<FileImage>());
    expect(
      (cover! as FileImage).file.path,
      getFullImagePath(_image('img-1'), documentsDirectory: docDir.path),
    );
  });

  test(
    'reports linked ids whose rows have not synced as pending cover ids',
    () async {
      // Sync applied the event→photo link before the photo: the link points
      // at a row that does not exist yet, beside a note that does.
      stubEvents([_event(id: 'e1')]);
      when(() => db.linksFromIds(any())).thenReturn(
        MockSelectable<LinkedDbEntry>([
          _link('l1', from: 'e1', to: 'img-pending'),
          _link('l2', from: 'e1', to: 'img-1'),
        ]),
      );
      when(
        () => db.getJournalEntitiesForIds(any()),
      ).thenAnswer((_) async => [_image('img-1')]);

      final resolved = await _loadAllResolvedEvents();

      expect(resolved.single.pendingCoverIds, {'img-pending'});
      expect(
        (resolved.single.coverImage! as FileImage).file.path,
        getFullImagePath(_image('img-1'), documentsDirectory: docDir.path),
      );
    },
  );

  test('reports an unsynced coverArtId as a pending cover id', () async {
    stubEvents([
      _event(id: 'e1', coverArtId: 'img-pending'),
      _event(id: 'e2', coverArtId: 'img-1'),
    ]);
    when(
      () => db.getJournalEntitiesForIds(any()),
    ).thenAnswer((_) async => [_image('img-1')]);

    final resolved = await _loadAllResolvedEvents();

    expect(resolved.first.pendingCoverIds, {'img-pending'});
    expect(resolved.first.coverImage, isNull);
    expect(resolved.last.pendingCoverIds, isEmpty);
    expect(resolved.last.coverImage, isA<FileImage>());
  });

  // A photo pasted or picked from the camera roll later — newer or older
  // capture — never takes the cover from the one the event shows.
  for (final (label, laterCapture) in [
    ('pasted (a newer capture)', DateTime(2026, 6)),
    ('from the camera roll (an older capture)', DateTime(2020)),
  ]) {
    test('fallback keeps the first photo added against one $label', () async {
      final first = _image(
        'img-first',
        dateFrom: DateTime(2026, 5, 10),
        createdAt: DateTime(2026, 5, 10),
      );
      final later = _image(
        'img-later',
        dateFrom: laterCapture,
        createdAt: DateTime(2026, 5, 20),
      );
      stubEvents([_event(id: 'e1')]);
      when(() => db.linksFromIds(any())).thenReturn(
        MockSelectable<LinkedDbEntry>([
          _link(
            'l2',
            from: 'e1',
            to: 'img-later',
            createdAt: DateTime(2026, 5, 20),
          ),
          _link(
            'l1',
            from: 'e1',
            to: 'img-first',
            createdAt: DateTime(2026, 5, 10),
          ),
        ]),
      );
      when(
        () => db.getJournalEntitiesForIds(any()),
      ).thenAnswer((_) async => [later, first]);

      final resolved = await _loadAllResolvedEvents();

      expect(
        (resolved.single.coverImage! as FileImage).file.path,
        getFullImagePath(first, documentsDirectory: docDir.path),
      );
    });
  }

  test('fallback orders by the link, not the photo: a photo imported long '
      'ago and linked later keeps the cover where it is', () async {
    final cover = _image('img-cover', createdAt: DateTime(2026, 5, 10));
    // Imported into Lotti years ago, reused when picked for this event now.
    final reused = _image('img-reused', createdAt: DateTime(2020));
    stubEvents([_event(id: 'e1')]);
    when(() => db.linksFromIds(any())).thenReturn(
      MockSelectable<LinkedDbEntry>([
        _link(
          'l1',
          from: 'e1',
          to: 'img-cover',
          createdAt: DateTime(2026, 5, 10),
        ),
        _link(
          'l2',
          from: 'e1',
          to: 'img-reused',
          createdAt: DateTime(2026, 5, 20),
        ),
      ]),
    );
    when(
      () => db.getJournalEntitiesForIds(any()),
    ).thenAnswer((_) async => [reused, cover]);

    final resolved = await _loadAllResolvedEvents();

    expect(
      (resolved.single.coverImage! as FileImage).file.path,
      getFullImagePath(cover, documentsDirectory: docDir.path),
    );
  });

  test('fallback reads the serialized link time: two photos linked within '
      'one second keep their real order', () async {
    // Ids sort against the link order, and the column holds whole seconds.
    final first = _image('img-z', createdAt: DateTime(2026, 5, 10));
    final second = _image('img-a', createdAt: DateTime(2026, 5, 10));
    final second12 = DateTime(2026, 5, 12, 12);
    stubEvents([_event(id: 'e1')]);
    when(() => db.linksFromIds(any())).thenReturn(
      MockSelectable<LinkedDbEntry>([
        _link(
          'l2',
          from: 'e1',
          to: 'img-a',
          createdAt: second12,
          serializedAt: second12.add(const Duration(milliseconds: 900)),
        ),
        _link(
          'l1',
          from: 'e1',
          to: 'img-z',
          createdAt: second12,
          serializedAt: second12.add(const Duration(milliseconds: 100)),
        ),
      ]),
    );
    when(
      () => db.getJournalEntitiesForIds(any()),
    ).thenAnswer((_) async => [second, first]);

    final resolved = await _loadAllResolvedEvents();

    expect(
      (resolved.single.coverImage! as FileImage).file.path,
      getFullImagePath(first, documentsDirectory: docDir.path),
    );
  });

  test(
    'passes private filter through when private entries are hidden',
    () async {
      when(() => cache.showPrivateEntries).thenReturn(false);
      stubEvents([]);

      await _loadAllResolvedEvents();

      final captured = verify(
        () => db.getJournalEntities(
          types: any(named: 'types'),
          ids: any(named: 'ids'),
          starredStatuses: any(named: 'starredStatuses'),
          privateStatuses: captureAny(named: 'privateStatuses'),
          flaggedStatuses: any(named: 'flaggedStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        ),
      ).captured.single;
      expect(captured, const [false]);
    },
  );

  group('search', () {
    ({int limit, Set<String>? categoryIds}) capturedQuery() {
      final call = verify(
        () => db.getJournalEntities(
          types: any(named: 'types'),
          ids: any(named: 'ids'),
          starredStatuses: any(named: 'starredStatuses'),
          privateStatuses: any(named: 'privateStatuses'),
          flaggedStatuses: any(named: 'flaggedStatuses'),
          categoryIds: captureAny(named: 'categoryIds'),
          limit: captureAny(named: 'limit'),
          offset: any(named: 'offset'),
        ),
      ).captured;
      // mocktail records captures in argument-name order, so pick by type.
      return (
        categoryIds: call.whereType<Set<String>>().firstOrNull,
        limit: call.whereType<int>().single,
      );
    }

    test(
      'without a filter, a page is filled past the cancelled ones',
      () async {
        stubEvents([
          _event(id: 'e1'),
          _event(id: 'off-1', status: EventStatus.cancelled),
          _event(id: 'e2'),
          _event(id: 'off-2', status: EventStatus.cancelled),
          _event(id: 'e3'),
        ]);

        Future<List<String>> page(int offset) async {
          final page = await loadResolvedEventsPage(limit: 2, offset: offset);
          // Counted over the whole archive, whatever the page.
          expect(page.cancelled, 2);
          return [for (final it in page.events) it.event.meta.id];
        }

        expect(await page(0), ['e1', 'e2']);
        // No selection means every category, not an empty IN list.
        expect(capturedQuery().categoryIds, isNull);
        expect(await page(2), ['e3']);
      },
    );

    test('a picked status answers for itself, and one filtered out by its '
        'report is not among the cancelled', () async {
      stubEvents([
        _event(id: 'e1'),
        _event(id: 'off', status: EventStatus.cancelled),
      ]);
      when(
        db.getHolderIdsOfClosedDocuments,
      ).thenAnswer((_) async => {'off'});

      Future<int> cancelled(EventsFilter filter) async =>
          (await loadResolvedEventsPage(
            limit: 9,
            offset: 0,
            filter: filter,
          )).cancelled;

      expect(await cancelled(const EventsFilter()), 1);
      expect(await cancelled(const EventsFilter(statusIds: {'completed'})), 0);
      expect(await cancelled(const EventsFilter(withoutFinalReport: true)), 0);
    });

    test(
      'with a query, scans the whole category scope and pages the matches',
      () async {
        stubEvents([
          _event(id: 'gala-1'),
          _event(id: 'other'),
          _event(id: 'gala-2'),
          _event(id: 'gala-3'),
        ]);

        final (events: resolved, :cancelled) = await loadResolvedEventsPage(
          limit: 1,
          offset: 1,
          filter: const EventsFilter(categoryIds: {'cat-1', ''}, query: 'GALA'),
        );

        // Titles are "Event <id>": three match, and the page after the first
        // is the second match — paging applies to matches, not raw rows.
        expect(resolved.map((r) => r.event.meta.id), ['gala-2']);
        expect(cancelled, 0);
        final query = capturedQuery();
        expect(query.limit, greaterThan(1000));
        expect(query.categoryIds, {'cat-1', ''});
      },
    );
  });

  group('EventsFilter', () {
    test('what is still to be completed leaves out what was called off', () {
      const filter = EventsFilter(statusIds: {EventsFilter.toCompleteId});
      expect(EventStatus.values.where(filter.matchesStatus), [
        EventStatus.tentative,
        EventStatus.planned,
        EventStatus.ongoing,
        EventStatus.rescheduled,
      ]);
    });

    test('cancelled events are listed only when asked for', () {
      bool cancelled(EventsFilter filter) =>
          filter.matchesStatus(EventStatus.cancelled);

      expect(cancelled(const EventsFilter()), isFalse);
      expect(cancelled(const EventsFilter(query: '  ')), isFalse);
      expect(cancelled(const EventsFilter(withoutFinalReport: true)), isFalse);
      expect(cancelled(const EventsFilter(statusIds: {'cancelled'})), isTrue);
      // Searched for by name, it must not seem to be gone. A status that was
      // picked still decides.
      expect(cancelled(const EventsFilter(query: 'gala')), isTrue);
      expect(
        cancelled(const EventsFilter(query: 'gala', statusIds: {'missed'})),
        isFalse,
      );
    });

    test('no status selected means all but cancelled, and several add up', () {
      expect(
        EventStatus.values.where(const EventsFilter().matchesStatus),
        EventStatus.values.where((it) => it != EventStatus.cancelled),
      );
      const both = EventsFilter(
        statusIds: {EventsFilter.toCompleteId, 'missed'},
      );
      expect(both.matchesStatus(EventStatus.missed), isTrue);
      expect(both.matchesStatus(EventStatus.planned), isTrue);
      expect(both.matchesStatus(EventStatus.completed), isFalse);
    });

    test('equals another that narrows the same way', () {
      EventsFilter filter({bool withoutFinalReport = true}) => EventsFilter(
        query: 'gala',
        categoryIds: const {'b', 'a'},
        statusIds: const {'missed'},
        withoutFinalReport: withoutFinalReport,
      );
      final reordered = filter().copyWith(categoryIds: {'a', 'b'});
      expect(filter(), reordered);
      expect(filter().hashCode, reordered.hashCode);
      expect(filter(), isNot(filter(withoutFinalReport: false)));
      expect(filter(), isNot(filter().copyWith(statusIds: {})));
    });
  });

  group('eventMatchesQuery', () {
    final event = _event(id: 'launch').copyWith(
      entryText: const EntryText(plainText: 'Ceremonial Sardines served'),
    );

    test('matches a title substring regardless of case', () {
      expect(eventMatchesQuery(event, 'LAUN'), isTrue);
    });

    test('matches the note text', () {
      expect(eventMatchesQuery(event, 'sardines'), isTrue);
    });

    test('ignores surrounding whitespace', () {
      expect(eventMatchesQuery(event, '  launch '), isTrue);
    });

    test('a blank query matches everything', () {
      expect(eventMatchesQuery(event, '  '), isTrue);
    });

    test('rejects text found in neither title nor note', () {
      expect(eventMatchesQuery(event, 'wedding'), isFalse);
      expect(eventMatchesQuery(_event(id: 'plain'), 'sardines'), isFalse);
    });
  });
}
