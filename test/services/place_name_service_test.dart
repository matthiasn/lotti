import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/map/place_files.dart';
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

/// Cut from the files of PlaceFiles, around the spots of these tests.
Future<PlaceData> _files(Invocation _) async {
  Uint8List read(String name) =>
      File('test/test_data/places/$name').readAsBytesSync();
  return (towns: read('cities.tsv.gz'), borders: read('borders.bin.gz'));
}

void main() {
  late JournalDb db;
  late StreamController<Set<String>> updates;
  late MockDomainLogger logger;
  late MockPlaceFiles files;
  late StreamController<List<ConnectivityResult>> network;
  late PlaceNameService service;

  setUp(() {
    db = JournalDb(inMemoryDatabase: true);
    updates = StreamController<Set<String>>.broadcast();
    logger = MockDomainLogger();
    files = MockPlaceFiles();
    when(files.load).thenAnswer(_files);
    network = StreamController<List<ConnectivityResult>>.broadcast();
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    service = PlaceNameService(
      journalDb: db,
      placeFiles: files,
      connectivityChanges: network.stream,
      updateNotifications: notifications,
      domainLogger: logger,
    );
  });

  tearDown(() async {
    await service.dispose();
    await updates.close();
    await network.close();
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
        'Kyoto, Kyoto Prefecture, Japan',
      ],
    );
    expect((await stored('munich')).last, startsWith('u281z'));
    expect(await db.entriesWithoutPlace(), isEmpty);
  });

  test('a name that town, region and country share is shown once', () async {
    await save(_entry('monaco', _at(43.7347, 7.4206)));
    await service.start();
    expect(await db.watchPlace('monaco').first, ['Monaco']);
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

  test(
    'an entry far from every town still gets its country and region',
    () async {
      await save(_entry('sahara', _at(26, 3)));
      await service.start();
      expect((await stored('sahara')).take(3), ['', 'In Salah', 'Algeria']);
      expect(await db.watchPlace('sahara').first, ['In Salah', 'Algeria']);
    },
  );

  test('a place far from any land keeps its geohash and is not asked for again, one '
      'without a fix is left alone', () async {
    await save(_entry('ocean', _at(-30, -30)));
    await save(_entry('noFix', _at(0, 0)));

    await service.start();

    expect(await stored('ocean'), ['', '', '', '76dtm6dtm6dt']);
    expect((await stored('noFix')).take(3), [null, null, null]);
    expect(await db.watchPlace('ocean').first, isEmpty);
    clearInteractions(files);
    await service.start();
    verifyNever(files.load);
    verifyNever(
      () => logger.error(
        any(),
        any(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    );
  });

  test(
    'two entries on either side of a border get their own country',
    () async {
      await save(_entry('konstanz', _at(47.6600, 9.1750)));
      await save(_entry('kreuzlingen', _at(47.6500, 9.1750)));
      await service.start();

      expect((await stored('konstanz')).take(3), [
        'Konstanz',
        'Baden-Württemberg',
        'Germany',
      ]);
      expect((await stored('kreuzlingen')).take(3), [
        'Kreuzlingen',
        'Thurgau',
        'Switzerland',
      ]);
    },
  );

  group('without a network', () {
    setUp(() async {
      await save(_entry('munich', _at(48.1374, 11.5755)));
      when(files.load).thenThrow(const SocketException('offline'));
      await withClock(Clock.fixed(_day), service.start);
    });

    Future<void> passAt(Duration later) =>
        withClock(Clock.fixed(_day.add(later)), service.start);

    test('the failure is logged and the entry left for later', () async {
      verify(
        () => logger.error(
          LogDomain.location,
          any(that: isA<SocketException>()),
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'PlaceNameService',
        ),
      ).called(1);
      expect((await stored('munich')).take(3), [null, null, null]);
      expect(await db.entriesWithoutPlace(), hasLength(1));
    });

    test('not every write asks again, only one after a while', () async {
      when(files.load).thenAnswer(_files);
      clearInteractions(files);
      await passAt(const Duration(minutes: 9));
      verifyNever(files.load);
      expect((await stored('munich')).first, isNull);

      await passAt(PlaceNameService.retryAfter);
      expect((await stored('munich')).first, 'Munich');
    });

    test('it is asked again as soon as the network is back', () async {
      when(files.load).thenAnswer(_files);
      final named = db
          .watchPlace('munich')
          .firstWhere((names) => names.isNotEmpty);
      network.add([ConnectivityResult.none]);
      await pumpEventQueue();
      clearInteractions(files);
      network.add([ConnectivityResult.wifi]);

      expect(await named, ['Munich', 'Bavaria', 'Germany']);
      verify(files.load).called(1);
    });

    test('a network that comes and goes is of no interest once the names are '
        'there', () async {
      when(files.load).thenAnswer(_files);
      await passAt(PlaceNameService.retryAfter);
      clearInteractions(files);
      network.add([ConnectivityResult.wifi]);
      await pumpEventQueue();
      verifyNever(files.load);
    });

    test('a system that cannot tell about the network is no failure', () async {
      network.addError(StateError('no NetworkManager'));
      await pumpEventQueue();
      expect(await db.entriesWithoutPlace(), hasLength(1));
    });
  });

  test('nothing is named after it was disposed', () async {
    await save(_entry('munich', _at(48.1374, 11.5755)));
    await service.dispose();
    await service.start();
    expect((await stored('munich')).first, isNull);
  });
}
