import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/place_name_service.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks/mocks.dart';

final _day = DateTime(2026, 7, 17, 8);

Geolocation _at(double latitude, double longitude) => Geolocation(
  createdAt: _day,
  latitude: latitude,
  longitude: longitude,
  geohashString: '',
);

Metadata _meta(String id) => Metadata(
  id: id,
  createdAt: _day,
  updatedAt: _day,
  dateFrom: _day,
  dateTo: _day,
);

JournalEntity _entry(String id, Geolocation? place) =>
    JournalEntity.journalEntry(meta: _meta(id), geolocation: place);

/// The bundled list, read from the disk: nothing here can use a network.
Future<String> _bundled() async =>
    File('assets/map/cities.tsv').readAsStringSync();

void main() {
  late JournalDb db;
  late StreamController<Set<String>> updates;
  late MockDomainLogger logger;
  late Future<String> Function() citiesSource;
  late PlaceNameService service;

  setUp(() {
    db = JournalDb(inMemoryDatabase: true);
    updates = StreamController<Set<String>>.broadcast();
    logger = MockDomainLogger();
    citiesSource = _bundled;
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    service = PlaceNameService(
      journalDb: db,
      citiesSource: () => citiesSource(),
      updateNotifications: notifications,
      domainLogger: logger,
    );
  });

  tearDown(() async {
    await service.dispose();
    await updates.close();
    await db.close();
  });

  Future<void> save(JournalEntity entity) =>
      db.upsertJournalDbEntity(toDbEntity(entity));

  Future<List<String?>> stored(String id) async {
    final row = (await db.entityById(id))!;
    return [row.city, row.region, row.country, row.geohashString];
  }

  test('entries from before get their town, region, country and geohash, '
      'whatever kind they are', () async {
    await save(_entry('ushuaia', _at(-54.8069, -68.3073)));
    await save(_entry('munich', _at(48.1374, 11.5755)));
    await save(_entry('edinburgh', _at(55.9533, -3.1883)));
    await save(_entry('austin', _at(30.2672, -97.7431)));
    await save(
      JournalEntity.event(
        meta: _meta('event'),
        data: const EventData(
          title: 'Launch',
          stars: 0,
          status: EventStatus.completed,
        ),
        geolocation: _at(35.0116, 135.7681),
      ),
    );
    // As from a version that had no geohash for them.
    await db.customStatement('UPDATE journal SET geohash_string = NULL');

    await service.start();

    expect(await stored('ushuaia'), [
      'Ushuaia',
      'Tierra del Fuego',
      'Argentina',
      '4qr2jwsnst36',
    ]);
    expect(
      [
        for (final id in ['munich', 'edinburgh', 'austin', 'event'])
          (await stored(id)).take(3).join(', '),
      ],
      [
        'Munich, Bavaria, Germany',
        'Edinburgh, Scotland, United Kingdom',
        'Austin, Texas, United States',
        'Kyoto, Kyoto, Japan',
      ],
    );
    expect((await stored('munich')).last, startsWith('u281z'));
    expect(await db.entriesWithoutPlace(), isEmpty);
  });

  test('a new entry is named once its coordinates are in', () async {
    await service.start();
    await save(_entry('new', null));
    updates.add({'new'});
    await service.start();
    expect(await stored('new'), [null, null, null, null]);

    final named = db.watchPlace('new').firstWhere((names) => names.isNotEmpty);
    await save(_entry('new', _at(48.1374, 11.5755)));
    updates.add({'new'});

    expect(await named, ['Munich', 'Bavaria', 'Germany']);
  });

  test('a place near no town keeps its geohash and is not asked for again, one '
      'without a fix is left alone', () async {
    await save(_entry('ocean', _at(-30, -30)));
    await save(_entry('noFix', _at(0, 0)));

    await service.start();

    expect(await stored('ocean'), ['', '', '', '76dtm6dtm6dt']);
    expect((await stored('noFix')).take(3), [null, null, null]);
    expect(await db.watchPlace('ocean').first, isEmpty);
    citiesSource = () => fail('there was nothing left to name');
    await service.start();
    verifyNever(
      () => logger.error(
        any(),
        any(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    );
  });

  test('two entries some metres apart get the same place, whichever comes '
      'first', () async {
    // The 50 km around Ushuaia end between them.
    await save(_entry('outside', _at(-54.360314748201446, -68.32)));
    await service.start();
    await save(_entry('inside', _at(-54.360404676258995, -68.32)));
    await service.start();

    expect(
      (await stored('inside')).take(3),
      (await stored('outside')).take(3),
    );
  });

  test('a failure is logged, and the next change names what is left', () async {
    await save(_entry('munich', _at(48.1374, 11.5755)));
    citiesSource = () async => throw StateError('no list');

    await service.start();

    verify(
      () => logger.error(
        LogDomain.location,
        any(that: isStateError),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'PlaceNameService',
      ),
    ).called(1);
    citiesSource = _bundled;
    await service.start();
    expect((await stored('munich')).first, 'Munich');
  });

  test('nothing is named after it was disposed', () async {
    await save(_entry('munich', _at(48.1374, 11.5755)));
    await service.dispose();
    await service.start();
    expect((await stored('munich')).first, isNull);
  });
}
