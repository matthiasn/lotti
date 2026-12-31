import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/dev_logger.dart';
import 'package:path/path.dart' as path;
import 'package:sqlite3/sqlite3.dart';

import '../widget_test_utils.dart';
import 'schema_fixtures.dart';
import 'test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDirectory;

  setUp(() async {
    testDirectory = Directory.systemTemp.createTempSync(
      'lotti_v45_day_audio_',
    );
    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<Directory>(testDirectory);
      },
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => switch (call.method) {
            'getApplicationDocumentsDirectory' ||
            'getApplicationSupportDirectory' ||
            'getTemporaryDirectory' => testDirectory.path,
            _ => null,
          },
        );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await tearDownTestGetIt();
    if (testDirectory.existsSync()) {
      testDirectory.deleteSync(recursive: true);
    }
  });

  test(
    'v49 preserves flags and gives later edits durable version storage',
    () async {
      final file = File(path.join(testDirectory.path, 'flags_v48.db'));
      final sqlite = sqlite3.open(file.path);
      createJournalSchema(sqlite, 48);
      sqlite
        ..execute(
          "INSERT INTO config_flags (name, description, status) VALUES ('private', 'Private', 1)",
        )
        ..close();
      final db = JournalDb(overriddenFilename: 'flags_v48.db');
      addTearDown(db.close);
      final flag = await db.getConfigFlagByName('private');
      expect(flag?.status, isTrue);
      expect(
        await db.customSelect('SELECT * FROM config_flag_versions').get(),
        isEmpty,
      );
      final result = await db.saveLocalConfigFlag(
        flag!.copyWith(status: false),
        timestamp: 200,
      );
      expect(result.updatedAt, 200);
      expect(result.statusChanged, isTrue);
      final stamp = await db
          .customSelect('SELECT updated_at FROM config_flag_versions')
          .getSingle();
      expect(stamp.read<int>('updated_at'), 200);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), JournalDb.currentSchemaVersion);
    },
  );

  test(
    'an install a pre-v48 app left mid-v45 finishes the step instead of '
    'failing on the column it already added',
    () async {
      final dbFile = File(path.join(testDirectory.path, 'half_v45.db'));
      final sqlite = sqlite3.open(dbFile.path);
      createJournalSchema(sqlite, 44);
      // Killed after the first ADD COLUMN, before the second and before
      // user_version advanced: what a release without the upgrade
      // transaction could leave behind.
      sqlite
        ..execute('ALTER TABLE journal ADD COLUMN day_id TEXT')
        ..close();
      DevLogger.capturedLogs.clear();

      final db = JournalDb(overriddenFilename: 'half_v45.db');
      addTearDown(db.close);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), JournalDb.currentSchemaVersion);

      final columns =
          (await db.customSelect('PRAGMA table_info(journal)').get())
              .map((row) => row.read<String>('name'))
              .toSet();
      expect(columns, containsAll(['day_id', 'recording_session_id']));
      expect(
        DevLogger.capturedLogs.where(
          (line) => line.contains('already present from an interrupted'),
        ),
        hasLength(1),
        reason: DevLogger.capturedLogs.join('\n'),
      );
    },
  );

  test(
    'v50 keeps every conflict, keyed by the clock of the version it holds, '
    'and a second concurrent version then stands beside the first',
    () async {
      final file = File(path.join(testDirectory.path, 'conflicts_v49.db'));
      final sqlite = sqlite3.open(file.path);
      createJournalSchema(sqlite, 49);
      const insert =
          'INSERT INTO conflicts (id, created_at, updated_at, serialized, '
          'schema_version, status) VALUES (?, 0, 0, ?, 49, ?)';
      sqlite
        ..execute(insert, [
          'entry',
          jsonEncode(
            createJournalEntryWithVclock(
              const VectorClock({'b': 1, 'a': 1}),
              id: 'entry',
            ),
          ),
          ConflictStatus.unresolved.index,
        ])
        ..execute(insert, [
          'unreadable',
          'not json',
          ConflictStatus.resolved.index,
        ])
        ..close();

      final db = JournalDb(overriddenFilename: 'conflicts_v49.db');
      addTearDown(db.close);
      final keys = {
        for (final row
            in await db
                .customSelect('SELECT id, version_key, status FROM conflicts')
                .get())
          row.read<String>('id'): (
            row.read<String>('version_key'),
            row.read<int>('status'),
          ),
      };
      expect(keys, {
        'entry': ('a:1,b:1', ConflictStatus.unresolved.index),
        'unreadable': ('', ConflictStatus.resolved.index),
      });

      await db.updateJournalEntity(
        createJournalEntryWithVclock(const VectorClock({'a': 2}), id: 'entry'),
      );
      await db.updateJournalEntity(
        createJournalEntryWithVclock(const VectorClock({'c': 1}), id: 'entry'),
      );
      expect(
        (await db.conflictsForEntry('entry')).map((c) => c.versionKey).toSet(),
        {'a:1,b:1', 'c:1'},
      );
    },
  );

  test('v45 backfills and indexes Daily OS audio lookup identity', () async {
    final databaseFile = File(path.join(testDirectory.path, 'v45.db'));
    final sqlite = sqlite3.open(databaseFile.path);
    createJournalSchema(sqlite, 44);
    const insert =
        'INSERT INTO journal (id, serialized, created_at, updated_at, '
        'date_from, date_to, deleted, type, subtype) '
        'VALUES (?, ?, 0, 0, ?, ?, FALSE, ?, NULL)';
    sqlite
      ..execute(insert, [
        'audio-owner-a',
        _serializedDayAudio(
          dayId: 'dayplan-2026-07-18',
          sessionId: 'duplicate-session',
        ),
        0,
        60,
        'JournalAudio',
      ])
      ..execute(insert, [
        'audio-owner-b',
        _serializedDayAudio(
          dayId: 'dayplan-2026-07-18',
          sessionId: 'duplicate-session',
        ),
        60,
        120,
        'JournalAudio',
      ])
      ..execute(insert, [
        'ordinary-entry',
        '{"data":{}}',
        0,
        60,
        'JournalEntry',
      ])
      ..close();

    final db = JournalDb(overriddenFilename: 'v45.db');
    addTearDown(db.close);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), JournalDb.currentSchemaVersion);
    final rows = await db
        .customSelect(
          'SELECT id, day_id, recording_session_id FROM journal ORDER BY id',
        )
        .get();
    final byId = {for (final row in rows) row.read<String>('id'): row};
    expect(byId['audio-owner-a']!.read<String>('day_id'), 'dayplan-2026-07-18');
    expect(
      byId['audio-owner-a']!.read<String>('recording_session_id'),
      'duplicate-session',
    );
    expect(
      byId['audio-owner-b']!.read<String?>('recording_session_id'),
      isNull,
    );
    expect(byId['ordinary-entry']!.read<String?>('day_id'), isNull);

    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND name IN ('idx_journal_day_audio', "
          "'idx_journal_recording_session') ORDER BY name",
        )
        .get();
    expect(indexes.map((row) => row.read<String>('name')), [
      'idx_journal_day_audio',
      'idx_journal_recording_session',
    ]);
  });

  test('v55 finds coordinates that were in the payload only, and leaves every '
      'place to be named', () async {
    final sqlite = sqlite3.open(path.join(testDirectory.path, 'v54.db'));
    createJournalSchema(sqlite, 54);
    const insert =
        'INSERT INTO journal (id, created_at, updated_at, date_from, date_to, '
        'type, serialized, latitude, longitude, geohash_string) '
        'VALUES (?, 0, 0, 0, 0, ?, ?, ?, ?, ?)';
    const payload =
        '{"geolocation":{"latitude":48.1,"longitude":11.5,'
        '"geohashString":"u281"}}';
    sqlite
      ..execute(insert, ['event', 'JournalEvent', payload, null, null, null])
      ..execute(insert, ['text', 'JournalEntry', payload, 48.1, 11.5, 'u281'])
      ..execute(insert, [
        'nowhere',
        'JournalEvent',
        '{"geolocation":null}',
        null,
        null,
        null,
      ])
      // Cut off: it must not keep the journal from opening.
      ..execute(insert, [
        'corrupt',
        'JournalEvent',
        payload.substring(0, payload.length - 1),
        null,
        null,
        null,
      ])
      ..close();

    final db = JournalDb(overriddenFilename: 'v54.db');
    addTearDown(db.close);

    expect(await db.entriesWithoutPlace(), [
      (id: 'event', latitude: 48.1, longitude: 11.5),
      (id: 'text', latitude: 48.1, longitude: 11.5),
    ]);
    final hash = await db
        .customSelect("SELECT geohash_string FROM journal WHERE id = 'event'")
        .getSingle();
    expect(hash.read<String>('geohash_string'), 'u281');
  });
}

String _serializedDayAudio({
  required String dayId,
  required String sessionId,
}) =>
    '{"data":{"dayContext":{"dayId":"$dayId",'
    '"recordingSessionId":"$sessionId"}}}';
