import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show GeneratedDatabase;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/common.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/dev_logger.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

// Test constants
const String _testDirectoryPrefix = 'lotti_common_test_';
const String _backupDirectoryName = 'backup';
const int _testBinaryDataSize = 256;
const int _testLargeFileSizeBytes = 1024 * 1024; // 1MB

/// Setup a temp directory for testing
Directory setupTestDirectory() {
  final directory = Directory.systemTemp.createTempSync(_testDirectoryPrefix);
  return directory;
}

/// Helper to setup test directory with GetIt registration
void setupTestDirectoryWithGetIt(Directory testDir) {
  if (getIt.isRegistered<Directory>()) {
    getIt.unregister<Directory>();
  }
  getIt.registerSingleton<Directory>(testDir);
}

/// Helper to cleanup test directory and GetIt registration
Future<void> cleanupTestDirectoryWithGetIt(Directory testDir) async {
  if (testDir.existsSync()) {
    await testDir.delete(recursive: true);
  }
  if (getIt.isRegistered<Directory>()) {
    await getIt.unregister<Directory>();
  }
}

/// A database whose `PRAGMA optimize` never completes, standing in for one
/// waiting on a lock held elsewhere.
class _HangingOptimizeDb extends Fake implements GeneratedDatabase {
  bool closed = false;

  @override
  Future<void> customStatement(String statement, [List<Object?>? args]) =>
      Completer<void>().future;

  @override
  Future<void> close() async {
    closed = true;
  }
}

/// A connection that records the statements it is asked to execute, in
/// order.
class _RecordingDatabase extends Fake implements Database {
  final statements = <String>[];

  @override
  void execute(String sql, [List<Object?> parameters = const []]) =>
      statements.add(sql);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('setupDatabase', () {
    test(
      'sets the busy timeout before switching to WAL, so a second connection '
      'opening the file at the same moment waits instead of failing locked',
      () {
        final database = _RecordingDatabase();

        setupDatabase(database);

        expect(database.statements, [
          'PRAGMA busy_timeout = 5000;',
          'PRAGMA journal_mode = WAL;',
          'PRAGMA synchronous = NORMAL;',
          'PRAGMA wal_autocheckpoint = 200;',
        ]);
      },
    );
  });

  group('getDatabaseFile Tests', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
      setupTestDirectoryWithGetIt(testDir);
    });

    tearDown(() async {
      await cleanupTestDirectoryWithGetIt(testDir);
    });

    test('returns correct file path', () async {
      const dbFileName = 'test_db.sqlite';
      final file = await getDatabaseFile(dbFileName);

      expect(file.path, equals(p.join(testDir.path, dbFileName)));
    });

    test('file name is properly joined to path', () async {
      const dbFileName = 'my_database.db';
      final file = await getDatabaseFile(dbFileName);

      expect(file.path, contains(testDir.path));
      expect(file.path, contains(dbFileName));
      expect(p.basename(file.path), equals(dbFileName));
    });

    test('works with different file names', () async {
      final fileNames = [
        'test1.sqlite',
        'test2.db',
        'my_custom_db.sqlite3',
      ];

      for (final fileName in fileNames) {
        final file = await getDatabaseFile(fileName);
        expect(p.basename(file.path), equals(fileName));
      }
    });

    test('returns File object', () async {
      final file = await getDatabaseFile('test.db');
      expect(file, isA<File>());
    });
  });

  group('createDbBackup Tests', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
      setupTestDirectoryWithGetIt(testDir);
    });

    tearDown(() async {
      await cleanupTestDirectoryWithGetIt(testDir);
    });

    /// A real WAL-mode database with one row checkpointed into the main file
    /// and, while the returned connection stays open, a second row that only
    /// exists in the WAL.
    Database seedWalDatabase(String fileName) {
      final source = sqlite3.open(p.join(testDir.path, fileName));
      addTearDown(source.close);
      source
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('CREATE TABLE rows (id INTEGER PRIMARY KEY, label TEXT)')
        ..execute("INSERT INTO rows (label) VALUES ('checkpointed')")
        ..execute('PRAGMA wal_checkpoint(TRUNCATE)')
        ..execute("INSERT INTO rows (label) VALUES ('still in the wal')");
      return source;
    }

    List<String> labelsIn(File backup) {
      final copy = sqlite3.open(backup.path);
      addTearDown(copy.close);
      return copy
          .select('SELECT label FROM rows ORDER BY id')
          .map((row) => row['label'] as String)
          .toList();
    }

    test('the backup holds commits that are still in the WAL', () async {
      const fileName = 'test_db.sqlite';
      seedWalDatabase(fileName);
      final wal = File(p.join(testDir.path, '$fileName-wal'));
      expect(wal.lengthSync(), greaterThan(0), reason: 'row must be in WAL');

      final backup = await createDbBackup(fileName);

      // A plain copy of the main file would only carry 'checkpointed'.
      expect(labelsIn(backup), ['checkpointed', 'still in the wal']);
      expect(File('${backup.path}-wal').existsSync(), isFalse);
    });

    test('backups are named after their source and the clock', () async {
      seedWalDatabase('agent.sqlite');

      final backup = await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 10, 30, 15)),
        () => createDbBackup('agent.sqlite'),
      );

      expect(backup.parent.path, p.join(testDir.path, _backupDirectoryName));
      expect(
        p.basename(backup.path),
        matches(RegExp(r'^agent\.2026-09-05_10-30-15-\d+\.sqlite$')),
      );
    });

    test('successive backups never collide', () async {
      const fileName = 'test_db.sqlite';
      seedWalDatabase(fileName);

      final first = await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 10, 30, 15)),
        () => createDbBackup(fileName),
      );
      final second = await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 10, 30, 16)),
        () => createDbBackup(fileName),
      );

      expect(first.path, isNot(second.path));
      final backupDir = Directory(p.join(testDir.path, _backupDirectoryName));
      expect(backupDir.listSync(), hasLength(2));
    });

    test('two backups in the same instant get distinct files', () async {
      const fileName = 'test_db.sqlite';
      seedWalDatabase(fileName);
      final sameInstant = Clock.fixed(DateTime(2026, 9, 5, 10, 30, 15));

      final first = await withClock(
        sameInstant,
        () => createDbBackup(fileName),
      );
      final second = await withClock(
        sameInstant,
        () => createDbBackup(fileName),
      );

      expect(first.path, isNot(second.path));
      expect(p.basename(second.path), endsWith('-2.sqlite'));
      // Both are real snapshots — the second did not overwrite the first.
      expect(labelsIn(first), ['checkpointed', 'still in the wal']);
      expect(labelsIn(second), ['checkpointed', 'still in the wal']);
    });

    test(
      'a failure that is not an unreadable source propagates instead of '
      'being papered over with a raw copy',
      () async {
        const fileName = 'test_db.sqlite';
        seedWalDatabase(fileName);
        // Occupy the exact target with a directory so VACUUM INTO cannot
        // write there: the source is fine, the backup is what failed.
        final backupDir = Directory(p.join(testDir.path, _backupDirectoryName))
          ..createSync();
        Directory(
          p.join(backupDir.path, 'test_db.2026-09-05_10-30-15-000.sqlite'),
        ).createSync();

        await expectLater(
          withClock(
            Clock.fixed(DateTime(2026, 9, 5, 10, 30, 15)),
            () => createDbBackup(fileName),
          ),
          throwsA(isA<SqliteException>()),
        );

        expect(
          backupDir.listSync().whereType<File>().where(
            (f) => f.path.endsWith('.sqlite'),
          ),
          isEmpty,
          reason: 'no raw copy may stand in for a failed snapshot',
        );
      },
    );

    test(
      'keeps only the newest snapshots of a database and takes a pruned '
      "raw copy's WAL with it",
      () async {
        const fileName = 'test_db.sqlite';
        seedWalDatabase(fileName);
        final backupDir = Directory(p.join(testDir.path, _backupDirectoryName))
          ..createSync();
        // A legacy raw-copy snapshot from before VACUUM INTO, with its WAL:
        // it sorts oldest and must be the first to go, sidecar included.
        File(
          p.join(backupDir.path, 'test_db.2026-01-01_00-00-00-000.sqlite'),
        ).writeAsStringSync('old');
        File(
          p.join(backupDir.path, 'test_db.2026-01-01_00-00-00-000.sqlite-wal'),
        ).writeAsStringSync('old wal');

        final kept = <String>[];
        for (final second in [10, 11, 12]) {
          final backup = await withClock(
            Clock.fixed(DateTime(2026, 9, 5, 10, 30, second)),
            () => createDbBackup(fileName),
          );
          kept.add(p.basename(backup.path));
        }

        final remaining =
            backupDir
                .listSync()
                .map((entity) => p.basename(entity.path))
                .toList()
              ..sort();
        expect(remaining, kept..sort());
        expect(remaining, hasLength(backupsKeptPerDatabase));
      },
    );

    test(
      'a snapshot taken after the clock moved backwards still counts as the '
      'newest, so three copies remain',
      () async {
        const fileName = 'test_db.sqlite';
        seedWalDatabase(fileName);
        for (final second in [10, 11, 12]) {
          await withClock(
            Clock.fixed(DateTime(2026, 9, 5, 10, 30, second)),
            () => createDbBackup(fileName),
          );
        }

        // The device clock was corrected backwards: the new file sorts
        // below all three existing ones.
        final latest = await withClock(
          Clock.fixed(DateTime(2026, 9, 5, 10, 30, 5)),
          () => createDbBackup(fileName),
        );

        final remaining = Directory(
          p.join(testDir.path, _backupDirectoryName),
        ).listSync().map((entity) => p.basename(entity.path)).toList()..sort();
        expect(remaining, hasLength(backupsKeptPerDatabase));
        expect(remaining, contains(p.basename(latest.path)));
        expect(
          remaining,
          isNot(contains('test_db.2026-09-05_10-30-10-000.sqlite')),
        );
      },
    );

    test('prunes each database separately', () async {
      seedWalDatabase('db.sqlite');
      seedWalDatabase('agent.sqlite');
      for (final second in [10, 11, 12, 13]) {
        await withClock(
          Clock.fixed(DateTime(2026, 9, 5, 10, 30, second)),
          () => createDbBackup('db.sqlite'),
        );
      }
      await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 10, 30, 10)),
        () => createDbBackup('agent.sqlite'),
      );

      final names = Directory(
        p.join(testDir.path, _backupDirectoryName),
      ).listSync().map((entity) => p.basename(entity.path)).toList();
      expect(names.where((n) => n.startsWith('db.')), hasLength(3));
      expect(
        names.where((n) => n.startsWith('db.')),
        isNot(contains('db.2026-09-05_10-30-10-000.sqlite')),
      );
      expect(names.where((n) => n.startsWith('agent.')), hasLength(1));
    });

    test('a failed snapshot leaves the existing backups untouched', () async {
      const fileName = 'test_db.sqlite';
      seedWalDatabase(fileName);
      final earlier = await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 10, 30, 10)),
        () => createDbBackup(fileName),
      );
      final backupDir = Directory(p.join(testDir.path, _backupDirectoryName));
      Directory(
        p.join(backupDir.path, 'test_db.2026-09-05_10-30-15-000.sqlite'),
      ).createSync();

      await expectLater(
        withClock(
          Clock.fixed(DateTime(2026, 9, 5, 10, 30, 15)),
          () => createDbBackup(fileName),
        ),
        throwsA(isA<SqliteException>()),
      );

      expect(earlier.existsSync(), isTrue);
    });

    test('throws when the source file does not exist', () async {
      await expectLater(
        createDbBackup('missing.sqlite'),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        Directory(p.join(testDir.path, _backupDirectoryName)).existsSync(),
        isFalse,
      );
    });

    test(
      'a source SQLite cannot read is copied byte for byte with its WAL',
      () async {
        const fileName = 'broken.sqlite';
        final garbage = List<int>.generate(_testBinaryDataSize, (i) => i);
        final walGarbage = List<int>.generate(
          _testBinaryDataSize,
          (i) => 255 - i,
        );
        File(p.join(testDir.path, fileName)).writeAsBytesSync(garbage);
        File(
          p.join(testDir.path, '$fileName-wal'),
        ).writeAsBytesSync(walGarbage);

        final backup = await createDbBackup(fileName);

        expect(backup.readAsBytesSync(), garbage);
        expect(File('${backup.path}-wal').readAsBytesSync(), walGarbage);
      },
    );

    test('backs up from an explicit documents directory', () async {
      final otherWorld = Directory(p.join(testDir.path, 'other-world'))
        ..createSync();
      final source = sqlite3.open(p.join(otherWorld.path, 'db.sqlite'));
      addTearDown(source.close);
      source
        ..execute('CREATE TABLE rows (id INTEGER PRIMARY KEY, label TEXT)')
        ..execute("INSERT INTO rows (label) VALUES ('elsewhere')");

      final backup = await createDbBackup(
        'db.sqlite',
        documentsDirectoryProvider: () async => otherWorld,
      );

      expect(p.isWithin(otherWorld.path, backup.path), isTrue);
      expect(labelsIn(backup), ['elsewhere']);
    });
  });

  group('backupBeforeMigration', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
      setupTestDirectoryWithGetIt(testDir);
      DevLogger.capturedLogs.clear();
    });

    tearDown(() async {
      await cleanupTestDirectoryWithGetIt(testDir);
    });

    test('writes the backup and logs where it went', () async {
      final source = sqlite3.open(p.join(testDir.path, 'sync.sqlite'));
      addTearDown(source.close);
      source.execute('CREATE TABLE rows (id INTEGER PRIMARY KEY)');

      await backupBeforeMigration('sync.sqlite', from: 3, to: 4);

      final backups = Directory(
        p.join(testDir.path, _backupDirectoryName),
      ).listSync();
      expect(backups, hasLength(1));
      expect(
        DevLogger.capturedLogs.any(
          (line) =>
              line.contains('Backed up sync.sqlite') &&
              line.contains('before migrating v3 to v4'),
        ),
        isTrue,
        reason: DevLogger.capturedLogs.join('\n'),
      );
    });

    test(
      'a failed backup is logged and never stops the migration',
      () async {
        // No such file: the backup throws, the migration must still run.
        await expectLater(
          backupBeforeMigration('missing.sqlite', from: 3, to: 4),
          completes,
        );

        expect(
          Directory(p.join(testDir.path, _backupDirectoryName)).existsSync(),
          isFalse,
        );
        expect(
          DevLogger.capturedLogs.any(
            (line) => line.contains(
              'Failed to back up missing.sqlite before migrating v3 to v4',
            ),
          ),
          isTrue,
          reason: DevLogger.capturedLogs.join('\n'),
        );
      },
    );
  });

  group('openDbConnection Tests', () {
    // Constructor smoke tests were removed: behavioral coverage for
    // openDbConnection (WAL mode, pragmas, directory creation) lives in
    // open_db_connection_test.dart.
    test('in-memory database does not create file', () async {
      final testDir = setupTestDirectory();

      try {
        const fileName = 'memory_test.db';
        final db = openDbConnection(fileName, inMemoryDatabase: true);

        expect(db, isNotNull);

        // Verify no file was created in the test directory
        final possibleFile = File(p.join(testDir.path, fileName));
        expect(possibleFile.existsSync(), isFalse);
      } finally {
        if (testDir.existsSync()) {
          await testDir.delete(recursive: true);
        }
      }
    });
  });

  group('openDbConnection File-based Tests', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
    });

    tearDown(() async {
      if (testDir.existsSync()) {
        await testDir.delete(recursive: true);
      }
    });

    test('initializes database file on first use', () async {
      final db = EditorDb(
        documentsDirectoryProvider: () async => testDir,
        tempDirectoryProvider: () async => testDir,
      );

      // Perform a simple operation to trigger database initialization
      await db.allDrafts().get();
      await db.close();

      // Verify file was created
      final dbFile = File(p.join(testDir.path, editorDbFileName));
      expect(dbFile.existsSync(), isTrue);
    });

    test('sets correct file path for database', () async {
      final db = EditorDb(
        documentsDirectoryProvider: () async => testDir,
        tempDirectoryProvider: () async => testDir,
      );

      await db.allDrafts().get();
      await db.close();

      final expectedPath = p.join(testDir.path, editorDbFileName);
      final dbFile = File(expectedPath);
      expect(dbFile.existsSync(), isTrue);
    });

    test('creates file in correct directory structure', () async {
      final db = EditorDb(
        documentsDirectoryProvider: () async => testDir,
        tempDirectoryProvider: () async => testDir,
      );

      await db.allDrafts().get();
      await db.close();

      // Verify file exists in test directory
      final files = testDir.listSync();
      expect(files.any((f) => f.path.contains(editorDbFileName)), isTrue);
    });

    test('handles multiple database instances with same directory', () async {
      final db1 = EditorDb(
        documentsDirectoryProvider: () async => testDir,
        tempDirectoryProvider: () async => testDir,
      );

      // Trigger initialization
      await db1.allDrafts().get();
      await db1.close();

      // Create another instance
      final db2 = EditorDb(
        documentsDirectoryProvider: () async => testDir,
        tempDirectoryProvider: () async => testDir,
      );

      await db2.allDrafts().get();
      await db2.close();

      // Verify file exists
      expect(File(p.join(testDir.path, editorDbFileName)).existsSync(), isTrue);
    });
  });

  group('openDbConnection profile-root fallback', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
      setupTestDirectoryWithGetIt(testDir);
      // Any path_provider hit means a database bypassed the registered
      // profile root — make that a hard failure, not a silent fallback.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (MethodCall methodCall) async {
              throw PlatformException(
                code: 'forbidden',
                message:
                    'path_provider must not be consulted '
                    'when a profile root is registered',
              );
            },
          );
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
      await cleanupTestDirectoryWithGetIt(testDir);
    });

    test('EditorDb without provider opens under the registered root', () async {
      final db = EditorDb();
      await db.allDrafts().get();
      await db.close();

      expect(File(p.join(testDir.path, editorDbFileName)).existsSync(), isTrue);
    });

    test('Fts5Db without provider opens under the registered root', () async {
      final db = Fts5Db();
      await db.customSelect('SELECT 1').get();
      await db.close();

      expect(File(p.join(testDir.path, fts5DbFileName)).existsSync(), isTrue);
    });

    test(
      'AiConfigDb without provider opens under the registered root',
      () async {
        final db = AiConfigDb();
        await db.customSelect('SELECT 1').get();
        await db.close();

        expect(
          File(p.join(testDir.path, aiConfigDbFileName)).existsSync(),
          isTrue,
        );
      },
    );

    test(
      'explicit documentsDirectoryProvider overrides the registered root',
      () async {
        final otherDir = setupTestDirectory();
        try {
          final db = Fts5Db(
            documentsDirectoryProvider: () async => otherDir,
            tempDirectoryProvider: () async => otherDir,
          );
          await db.customSelect('SELECT 1').get();
          await db.close();

          expect(
            File(p.join(otherDir.path, fts5DbFileName)).existsSync(),
            isTrue,
          );
          expect(
            File(p.join(testDir.path, fts5DbFileName)).existsSync(),
            isFalse,
          );
        } finally {
          if (otherDir.existsSync()) {
            await otherDir.delete(recursive: true);
          }
        }
      },
    );
  });

  group('File Path Construction Tests', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
      setupTestDirectoryWithGetIt(testDir);
    });

    tearDown(() async {
      await cleanupTestDirectoryWithGetIt(testDir);
    });

    test('handles paths with spaces', () async {
      // This tests that path joining works correctly
      const fileName = 'my database.sqlite';
      final file = await getDatabaseFile(fileName);

      expect(p.basename(file.path), equals(fileName));
    });

    test('handles relative path components correctly', () async {
      const fileName = 'test.db';
      final file = await getDatabaseFile(fileName);

      // Should be an absolute path
      expect(p.isAbsolute(file.path), isTrue);
    });

    test('uses correct path separator for platform', () async {
      const fileName = 'test.db';
      final file = await getDatabaseFile(fileName);

      // The path should use the platform's separator
      expect(file.path, contains(Platform.pathSeparator));
    });
  });

  group('DevLogger error handling', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
      DevLogger.capturedLogs.clear();
    });

    tearDown(() async {
      if (testDir.existsSync()) {
        await testDir.delete(recursive: true);
      }
    });

    test('logs warning when temp directory resolution fails', () async {
      final db = EditorDb(
        documentsDirectoryProvider: () async => testDir,
        tempDirectoryProvider: () async => throw Exception('Temp dir failed'),
      );

      // Trigger initialization
      await db.allDrafts().get();
      await db.close();

      // Verify DevLogger.warning was called
      expect(
        DevLogger.capturedLogs.any(
          (log) =>
              log.contains('Database') &&
              log.contains('Failed to resolve temp directory') &&
              log.contains('Temp dir failed'),
        ),
        isTrue,
        reason: 'Temp directory resolution failure should be logged',
      );
    });

    test(
      'logs a warning and surfaces the open failure when the DB directory '
      'cannot be created',
      () async {
        // A regular file where the database folder should be: creating the
        // directory fails, and so does opening the database beneath it.
        final blocker = File(p.join(testDir.path, 'waddle_blocker'))
          ..writeAsStringSync('not a directory');
        final db = EditorDb(
          documentsDirectoryProvider: () async => Directory(blocker.path),
          tempDirectoryProvider: () async => testDir,
        );

        await expectLater(db.allDrafts().get(), throwsA(anything));
        await db.close();

        expect(
          DevLogger.capturedLogs.any(
            (log) =>
                log.contains('Failed to create DB directory at') &&
                log.contains(blocker.path),
          ),
          isTrue,
          reason: DevLogger.capturedLogs.join('\n'),
        );
      },
    );
  });

  group('Edge Cases and Error Handling', () {
    late Directory testDir;

    setUp(() {
      testDir = setupTestDirectory();
      setupTestDirectoryWithGetIt(testDir);
    });

    tearDown(() async {
      await cleanupTestDirectoryWithGetIt(testDir);
    });

    test('getDatabaseFile handles empty filename', () async {
      final file = await getDatabaseFile('');
      expect(file.path, equals(testDir.path));
    });

    test('an empty source file backs up as a valid empty database', () async {
      const fileName = 'empty_db.sqlite';
      // SQLite treats a zero-length file as an empty database, so the
      // snapshot is a real (header-only) database rather than an empty file.
      final sourceFile = File(p.join(testDir.path, fileName));
      await sourceFile.writeAsString('');

      final backup = await createDbBackup(fileName);

      final backupDir = Directory(p.join(testDir.path, _backupDirectoryName));
      expect(backupDir.listSync(), hasLength(1));
      final snapshot = sqlite3.open(backup.path);
      addTearDown(snapshot.close);
      expect(snapshot.select('SELECT name FROM sqlite_master'), isEmpty);
    });

    test('a large source SQLite cannot read is copied in full', () async {
      const fileName = 'large_db.sqlite';

      // Create large source file (1MB)
      final largeData = List.generate(
        _testLargeFileSizeBytes,
        (i) => i % _testBinaryDataSize,
      );
      final sourceFile = File(p.join(testDir.path, fileName));
      await sourceFile.writeAsBytes(largeData);

      // Create backup
      await createDbBackup(fileName);

      // Verify backup size matches
      final backupDir = Directory(p.join(testDir.path, _backupDirectoryName));
      final backupFiles = backupDir.listSync();
      final backupFile = backupFiles.first as File;
      final backupSize = await backupFile.length();
      final sourceSize = await sourceFile.length();

      expect(backupSize, equals(sourceSize));
    });
  });

  group('isReadableDatabaseFile', () {
    late Directory testDirectory;

    setUp(() => testDirectory = setupTestDirectory());
    tearDown(() => testDirectory.deleteSync(recursive: true));

    /// The paths this process still holds open, read from `/proc/self/fd`.
    Set<String> openPaths() {
      final paths = <String>{};
      for (final link in Directory(
        '/proc/self/fd',
      ).listSync(followLinks: false)) {
        try {
          if (link is Link) paths.add(link.targetSync());
        } on FileSystemException {
          // The listing's own descriptor is gone by the time it is read.
        }
      }
      return paths;
    }

    test(
      'an unreadable file keeps its -wal and -shm, and no handle outlives '
      'the probe',
      () {
        final file = File(p.join(testDirectory.path, 'db.sqlite'))
          ..writeAsStringSync('this is not a database');
        final wal = File('${file.path}-wal')..writeAsStringSync('stale wal');
        final shm = File('${file.path}-shm')..writeAsStringSync('stale shm');

        expect(isReadableDatabaseFile(file), isFalse);

        // Closing an ordinary connection beside a file that is not a
        // database deletes both companions, and the WAL holds exactly the
        // commits a restore keeps beside the damaged file. The confirming
        // read-only look may rebuild the -shm, an index of the WAL, but
        // never removes it.
        expect(wal.readAsStringSync(), 'stale wal');
        expect(shm.existsSync(), isTrue);
        // A connection left to the garbage collector deletes them later, at
        // whatever moment its finalizer runs — in CI, mid-restore.
        if (Platform.isLinux) {
          expect(
            openPaths().where(
              (path) => path.startsWith(testDirectory.path),
            ),
            isEmpty,
          );
        }
      },
    );

    /// A live WAL database whose main file header is torn, as a read of the
    /// main file in the middle of another connection's checkpoint can see
    /// it. The writer keeps the connection open, and every commit — page 1
    /// included — is still in its WAL, so SQLite's own readers read it whole.
    Database liveDatabaseWithTornMainFile(String path) {
      final writer = sqlite3.open(path)
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('PRAGMA wal_autocheckpoint = 0')
        ..execute('CREATE TABLE t (v TEXT)')
        ..execute("INSERT INTO t VALUES ('live')");
      File(path).openSync(mode: FileMode.append)
        ..setPositionSync(0)
        ..writeFromSync(List.filled(100, 0x41))
        ..closeSync();
      return writer;
    }

    test('a live database whose main file reads torn is readable: the '
        'locking look sees it whole', () {
      final path = p.join(testDirectory.path, 'db.sqlite');
      final writer = liveDatabaseWithTornMainFile(path);
      addTearDown(writer.close);

      // The immutable look alone reads only the torn main file.
      final immutable = sqlite3.open(
        Uri.file(
          path,
        ).replace(queryParameters: const {'immutable': '1'}).toString(),
        uri: true,
      );
      addTearDown(immutable.close);
      expect(
        () => immutable.select('PRAGMA schema_version'),
        throwsA(isA<SqliteException>()),
      );

      expect(isReadableDatabaseFile(File(path)), isTrue);
      expect(writer.select('SELECT v FROM t').single['v'], 'live');
    });

    test('a WAL database whose rows are only in the WAL is readable, and the '
        'probe leaves the WAL as it found it', () {
      final path = p.join(testDirectory.path, 'live.sqlite');
      final writer = sqlite3.open(path)
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('CREATE TABLE t (v TEXT)')
        ..execute("INSERT INTO t VALUES ('x')");
      addTearDown(writer.close);
      final wal = File('$path-wal');
      final before = wal.readAsBytesSync();

      expect(isReadableDatabaseFile(File(path)), isTrue);
      expect(wal.readAsBytesSync(), before);
      expect(writer.select('SELECT v FROM t').single['v'], 'x');
    });
  });

  group('recoverDatabaseIfUnreadable', () {
    late Directory testDirectory;

    setUp(() {
      testDirectory = setupTestDirectory();
      setupTestDirectoryWithGetIt(testDirectory);
      DevLogger.capturedLogs.clear();
    });

    tearDown(() => cleanupTestDirectoryWithGetIt(testDirectory));

    /// A real SQLite file holding one row, so a restore can be told apart
    /// from an empty file by its contents.
    void writeDatabase(String path, String marker) {
      sqlite3.open(path)
        ..execute('CREATE TABLE t (v TEXT)')
        ..execute("INSERT INTO t (v) VALUES ('$marker')")
        ..close();
    }

    String markerOf(String path) {
      final db = sqlite3.open(path);
      try {
        return db.select('SELECT v FROM t').single['v'] as String;
      } finally {
        db.close();
      }
    }

    File backupOf(String stem, String timestamp, String marker) {
      final dir = Directory(p.join(testDirectory.path, _backupDirectoryName))
        ..createSync(recursive: true);
      final file = File(p.join(dir.path, '$stem.$timestamp.sqlite'));
      writeDatabase(file.path, marker);
      return file;
    }

    test('a readable database is left exactly as it is', () async {
      final file = File(p.join(testDirectory.path, 'db.sqlite'));
      writeDatabase(file.path, 'live');
      backupOf('db', '2026-09-05_10-00-00-000', 'backup');

      await recoverDatabaseIfUnreadable(file);

      expect(markerOf(file.path), 'live');
      expect(
        Directory(
          testDirectory.path,
        ).listSync().whereType<File>().map((f) => p.basename(f.path)),
        ['db.sqlite'],
        reason: 'nothing should have been moved aside',
      );
    });

    test('a live database another connection is checkpointing is never '
        'replaced by a backup', () async {
      final file = File(p.join(testDirectory.path, 'db.sqlite'));
      final writer = sqlite3.open(file.path)
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('PRAGMA wal_autocheckpoint = 0')
        ..execute('CREATE TABLE t (v TEXT)')
        ..execute("INSERT INTO t VALUES ('live')");
      addTearDown(writer.close);
      backupOf('db', '2026-09-05_11-00-00-000', 'older backup');
      // The main file as a read in the middle of a checkpoint can see it.
      file.openSync(mode: FileMode.append)
        ..setPositionSync(0)
        ..writeFromSync(List.filled(100, 0x41))
        ..closeSync();

      await recoverDatabaseIfUnreadable(file);

      expect(writer.select('SELECT v FROM t').single['v'], 'live');
      expect(
        Directory(testDirectory.path)
            .listSync()
            .map((f) => p.basename(f.path))
            .where(
              (name) =>
                  name.contains('.corrupt-') || name.contains('restore-tmp'),
            ),
        isEmpty,
        reason: 'nothing may be moved aside or staged for a live database',
      );
    });

    test('a file that reads again by the time the snapshot is staged is left '
        'in place', () async {
      // restoreDatabaseFromBackup is only called on a file judged unreadable;
      // handing it a readable one stands in for a file that recovered while
      // the snapshot was being copied.
      final file = File(p.join(testDirectory.path, 'db.sqlite'));
      writeDatabase(file.path, 'live');
      backupOf('db', '2026-09-05_11-00-00-000', 'older backup');

      final restored = await restoreDatabaseFromBackup(file);

      expect(restored, isNull);
      expect(markerOf(file.path), 'live');
      expect(
        Directory(
          testDirectory.path,
        ).listSync().whereType<File>().map((f) => p.basename(f.path)),
        ['db.sqlite'],
        reason: 'the staged copy is removed and nothing is moved aside',
      );
    });

    test('a raw-copy snapshot that reads only through its own -wal is '
        'skipped: the restore installs the main file alone', () async {
      final file = File(p.join(testDirectory.path, 'db.sqlite'))
        ..writeAsStringSync('this is not a database');
      backupOf('db', '2026-09-05_09-00-00-000', 'older');
      // The newest snapshot, as createDbBackup's raw-copy fallback leaves
      // it: a main file whose header is torn, beside a WAL that holds every
      // page, page 1 included.
      final source = p.join(testDirectory.path, 'source.sqlite');
      final writer = sqlite3.open(source)
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('PRAGMA wal_autocheckpoint = 0')
        ..execute('CREATE TABLE t (v TEXT)')
        ..execute("INSERT INTO t VALUES ('only in the wal')");
      final backupDir = Directory(
        p.join(testDirectory.path, _backupDirectoryName),
      );
      final rawCopy = p.join(
        backupDir.path,
        'db.2026-09-05_11-00-00-000.sqlite',
      );
      File(source).copySync(rawCopy);
      File('$source-wal').copySync('$rawCopy-wal');
      writer.close();
      File(rawCopy).openSync(mode: FileMode.append)
        ..setPositionSync(0)
        ..writeFromSync(List.filled(100, 0x41))
        ..closeSync();

      await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 12)),
        () => recoverDatabaseIfUnreadable(file),
      );

      // The WAL-backed snapshot would install as an unreadable main file.
      expect(markerOf(file.path), 'older');
    });

    test('two recoverers of the same file restore it once', () async {
      final file = File(p.join(testDirectory.path, 'db.sqlite'))
        ..writeAsStringSync('this is not a database');
      backupOf('db', '2026-09-05_09-00-00-000', 'older');
      backupOf('db', '2026-09-05_11-00-00-000', 'newest');

      await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 12)),
        () => Future.wait([
          recoverDatabaseIfUnreadable(file),
          recoverDatabaseIfUnreadable(file),
        ]),
      );

      expect(markerOf(file.path), 'newest');
      final names = Directory(
        testDirectory.path,
      ).listSync().whereType<File>().map((f) => p.basename(f.path)).toList();
      // The second recoverer waits its turn, then finds the file readable:
      // it neither moves the first one's restored file aside nor leaves a
      // staged copy behind.
      expect(names.where((name) => name.contains('.corrupt-')), hasLength(1));
      expect(names.where((name) => name.contains('restore-tmp')), isEmpty);
      // A lasting record of the restore, which the purged-entry guard reads
      // even after the corrupt copy is cleared away.
      expect(names, contains('db.sqlite.restored'));
    });

    test(
      'a recoverer in another process waits for the lock: its restore is '
      'not moved aside by one that judged the file first',
      () async {
        final file = File(p.join(testDirectory.path, 'db.sqlite'))
          ..writeAsStringSync('this is not a database');
        backupOf('db', '2026-09-05_11-00-00-000', 'newest');
        final lockPath = p.join(
          testDirectory.path,
          _backupDirectoryName,
          'db.sqlite.recovery-lock',
        );
        // The other instance, as a separate process: it takes the same
        // recovery lock (fcntl, like dart:io's RandomAccessFile.lock), then
        // installs a readable database it has since written to. It reports
        // `wrote` if it got the lock at once and `busy` if it had to wait.
        const otherInstance = """
import fcntl, os, sqlite3, sys
lock_path, db_path = sys.argv[1], sys.argv[2]
fd = os.open(lock_path, os.O_RDWR | os.O_CREAT)
try:
    fcntl.lockf(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    got = True
except OSError:
    print('busy', flush=True)
    fcntl.lockf(fd, fcntl.LOCK_EX)
    got = False
tmp = db_path + '.other'
db = sqlite3.connect(tmp)
db.execute('CREATE TABLE t (v TEXT)')
db.execute("INSERT INTO t VALUES ('the other instance')")
db.commit()
db.close()
os.replace(tmp, db_path)
if got:
    print('wrote', flush=True)
""";
        Process? other;
        final lines = <String>[];
        final firstLine = Completer<String>();
        debugBeforeRecoveryRename = () async {
          debugBeforeRecoveryRename = null;
          other = await Process.start('python3', [
            '-c',
            otherInstance,
            lockPath,
            file.path,
          ]);
          other!.stdout
              .transform(const SystemEncoding().decoder)
              .expand((chunk) => chunk.split('\n'))
              .where((line) => line.isNotEmpty)
              .listen((line) {
                lines.add(line);
                if (!firstLine.isCompleted) firstLine.complete(line);
              });
          // Either it is blocked on the lock, or it has already replaced
          // the file this recoverer is about to move aside.
          await firstLine.future;
        };
        addTearDown(() => debugBeforeRecoveryRename = null);

        await withClock(
          Clock.fixed(DateTime(2026, 9, 5, 12)),
          () => recoverDatabaseIfUnreadable(file),
        );
        expect(await other!.exitCode, 0);

        expect(lines.first, 'busy', reason: 'the lock must hold it off');
        // It restored after this recoverer finished, so its database — not
        // an older backup over it — is what the next open finds.
        expect(markerOf(file.path), 'the other instance');
        // Only the damaged original was moved aside.
        final keptAside = Directory(testDirectory.path)
            .listSync()
            .whereType<File>()
            .map((f) => p.basename(f.path))
            .where((name) => name.contains('.corrupt-'));
        expect(keptAside, hasLength(1));
        expect(
          File(p.join(testDirectory.path, keptAside.single)).readAsStringSync(),
          'this is not a database',
        );
      },
      skip: Platform.isLinux || Platform.isMacOS
          ? false
          : 'relies on fcntl locks shared with python3',
    );

    test('a corrupt database is replaced by the newest backup', () async {
      final file = File(p.join(testDirectory.path, 'db.sqlite'))
        ..writeAsStringSync('this is not a database');
      File('${file.path}-wal').writeAsStringSync('stale wal');
      File('${file.path}-shm').writeAsStringSync('stale shm');
      backupOf('db', '2026-09-05_09-00-00-000', 'older');
      backupOf('db', '2026-09-05_11-00-00-000', 'newest');

      await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 12)),
        () => recoverDatabaseIfUnreadable(file),
      );

      expect(markerOf(file.path), 'newest');
      // The damaged file is kept: it holds whatever the backup does not.
      final kept = Directory(testDirectory.path)
          .listSync()
          .whereType<File>()
          .map((f) => p.basename(f.path))
          .where(
            (name) =>
                name.contains('.corrupt-') &&
                !name.endsWith('-wal') &&
                !name.endsWith('-shm'),
          )
          .toList();
      expect(kept, hasLength(1));
      // A WAL belonging to the replaced file would be replayed into the
      // restored one, so it leaves the live path — with the corrupt file
      // rather than into the bin, because it holds the commits the snapshot
      // is missing.
      final corrupt = kept.single;
      for (final suffix in const ['-wal', '-shm']) {
        expect(
          File('${file.path}$suffix').existsSync(),
          isFalse,
          reason: suffix,
        );
        // Kept, not deleted: an unreadable file's WAL holds exactly the
        // commits the snapshot is missing. The bytes are whatever SQLite
        // last wrote there, so presence is what the assertion can state.
        expect(
          File(p.join(testDirectory.path, '$corrupt$suffix')).existsSync(),
          isTrue,
          reason: suffix,
        );
      }
      expect(
        File(p.join(testDirectory.path, '$corrupt-wal')).readAsStringSync(),
        'stale wal',
      );
    });

    test(
      'falls back to an older backup when the newest is damaged too',
      () async {
        final file = File(p.join(testDirectory.path, 'db.sqlite'))
          ..writeAsStringSync('not a database');
        backupOf('db', '2026-09-05_09-00-00-000', 'older');
        backupOf(
          'db',
          '2026-09-05_11-00-00-000',
          'newest',
        ).writeAsStringSync('also not a database');

        await withClock(
          Clock.fixed(DateTime(2026, 9, 5, 12)),
          () => recoverDatabaseIfUnreadable(file),
        );

        expect(markerOf(file.path), 'older');
      },
    );

    test('keeps the damaged database when the restore copy fails', () async {
      final file = File(p.join(testDirectory.path, 'db.sqlite'))
        ..writeAsStringSync('not a database');
      final backup = backupOf('db', '2026-09-05_11-00-00-000', 'backup');
      // A scratch path that already exists as a *directory* makes the copy
      // fail the way a full disk would, after the snapshot passed its probe.
      Directory('${file.path}.restore-tmp').createSync();

      await withClock(
        Clock.fixed(DateTime(2026, 9, 5, 12)),
        () => recoverDatabaseIfUnreadable(file),
      );

      // Nothing may be left half-done: an empty live path would be filled
      // with a fresh blank database by the open that follows, and the
      // corruption would never surface.
      expect(file.readAsStringSync(), 'not a database');
      expect(backup.existsSync(), isTrue);
    });

    test('leaves the file alone when there is no backup to restore', () async {
      final file = File(p.join(testDirectory.path, 'db.sqlite'))
        ..writeAsStringSync('not a database');

      await recoverDatabaseIfUnreadable(file);

      expect(file.readAsStringSync(), 'not a database');
      expect(
        DevLogger.capturedLogs.any((line) => line.contains('No usable backup')),
        isTrue,
        reason: DevLogger.capturedLogs.join('\n'),
      );
    });

    test('a missing file is not a corruption verdict', () async {
      final file = File(p.join(testDirectory.path, 'absent.sqlite'));
      backupOf('absent', '2026-09-05_11-00-00-000', 'backup');

      await recoverDatabaseIfUnreadable(file);

      expect(
        file.existsSync(),
        isFalse,
        reason: 'a first launch must not be handed an old backup',
      );
    });
  });

  group('optimizeAndClose', () {
    test('closes the database even when optimize never finishes', () async {
      final db = _HangingOptimizeDb();

      await optimizeAndClose(db, timeout: const Duration(milliseconds: 20));

      // The disposer closes on shutdown precisely so no native handle
      // outlives the engine; an optimize stuck on a lock must not take the
      // close down with it.
      expect(db.closed, isTrue);
    });

    test('refreshes planner statistics and closes the database', () async {
      final directory = setupTestDirectory();
      addTearDown(() => directory.deleteSync(recursive: true));
      final db = AiConfigDb(
        documentsDirectoryProvider: () async => directory,
        tempDirectoryProvider: () async => directory,
      );
      // Give the planner something worth analysing, then a query that makes
      // the stale-statistics estimate worth refreshing.
      await db.customStatement(
        'CREATE TABLE t (id INTEGER PRIMARY KEY, k TEXT)',
      );
      await db.customStatement('CREATE INDEX i ON t(k)');
      for (var i = 0; i < 400; i++) {
        await db.customStatement(
          "INSERT INTO t (k) VALUES ('k' || ${i % 5})",
        );
      }
      await db.customSelect("SELECT * FROM t WHERE k = 'k3'").get();

      await optimizeAndClose(db);

      final raw = sqlite3.open(p.join(directory.path, aiConfigDbFileName));
      addTearDown(raw.close);
      expect(
        raw
            .select(
              "SELECT name FROM sqlite_master WHERE name = 'sqlite_stat1'",
            )
            .length,
        1,
        reason: 'PRAGMA optimize should have left statistics behind',
      );
    });
  });
}
