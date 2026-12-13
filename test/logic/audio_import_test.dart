import 'dart:async';
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/audio_import.dart';
import 'package:lotti/logic/media/audio_metadata_extractor.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../helpers/fallbacks.dart';
import '../helpers/test_get_it.dart';
import '../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockDomainLogger mockDomainLogger;
  late MockPersistenceLogic mockPersistenceLogic;
  late MockJournalDb mockJournalDb;
  late AudioMetadataReader reader;
  late Directory tempDir;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    mockDomainLogger = MockDomainLogger();
    mockPersistenceLogic = MockPersistenceLogic();
    tempDir = await Directory.systemTemp.createTemp('audio_import_test_');
    final mocks = await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(tempDir),
    );
    mockJournalDb = mocks.journalDb;
    reader = (_) async => Duration.zero;

    when(
      () => mockPersistenceLogic.createMetadata(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        uuidV5Input: any(named: 'uuidV5Input'),
        flag: any(named: 'flag'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer(
      (_) async => Metadata(
        id: 'test-id',
        createdAt: DateTime(2024, 3, 15, 10, 30),
        updatedAt: DateTime(2024, 3, 15, 10, 30),
        dateFrom: DateTime(2024, 3, 15, 10, 30),
        dateTo: DateTime(2024, 3, 15, 10, 30),
      ),
    );

    when(
      () => mockPersistenceLogic.createDbEntity(
        any(that: isA<JournalAudio>()),
        linkedId: any(named: 'linkedId'),
        shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        enqueueSync: any(named: 'enqueueSync'),
      ),
    ).thenAnswer((_) async => true);
  });

  tearDown(() async {
    await tearDownTestGetIt();
    await tempDir.delete(recursive: true);
  });

  /// Imports [files] through the mocks, reading durations with [reader].
  Future<int> importAudio(
    List<XFile> files, {
    String? linkedId,
    String? categoryId,
  }) => importAudioXFiles(
    files,
    speechRepository: SpeechRepository(
      persistenceLogic: mockPersistenceLogic,
      journalDb: mockJournalDb,
      domainLogger: mockDomainLogger,
    ),
    domainLogger: mockDomainLogger,
    linkedId: linkedId,
    categoryId: categoryId,
    metadataReader: reader,
  );

  Future<File> createTestAudioFile(String filename, int sizeBytes) async {
    final file = File(path.join(tempDir.path, filename));
    await file.create(recursive: true);
    if (sizeBytes > 1024 * 1024) {
      final raf = await file.open(mode: FileMode.write);
      try {
        await raf.setPosition(sizeBytes - 1);
        await raf.writeFrom(<int>[0]);
      } finally {
        await raf.close();
      }
      return file;
    }
    await file.writeAsBytes(List<int>.filled(sizeBytes, 0));
    return file;
  }

  List<JournalAudio> capturedEntries() => verify(
    () => mockPersistenceLogic.createDbEntity(
      captureAny(that: isA<JournalAudio>()),
      linkedId: any(named: 'linkedId'),
      shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
      enqueueSync: any(named: 'enqueueSync'),
    ),
  ).captured.cast<JournalAudio>();

  File storedFileFor(JournalAudio entry) => File(
    path.join(
      tempDir.path,
      entry.data.audioDirectory.replaceFirst('/', ''),
      entry.data.audioFile,
    ),
  );

  group('AudioImportConstants', () {
    test('defines supported extensions', () {
      expect(AudioImportConstants.supportedExtensions, contains('m4a'));
      expect(AudioImportConstants.supportedExtensions, hasLength(1));
    });

    test('defines reasonable file size limit', () {
      expect(AudioImportConstants.maxFileSizeBytes, equals(500 * 1024 * 1024));
    });
  });

  group('importDroppedAudio', () {
    test('reads duration from the stored copy and preserves the recording interval', () async {
      final source = await createTestAudioFile('Voice.M4A', 1024);
      final recorded = DateTime(2025, 6, 12, 14, 30);
      await source.setLastModified(recorded);
      const duration = Duration(minutes: 2, milliseconds: 345);
      final reads = <String>[];
      reader = (filePath) async {
        reads.add(filePath);
        return duration;
      };

      expect(await importAudio([XFile(source.path)]), 1);

      final entry = capturedEntries().single;
      final copy = storedFileFor(entry);
      expect(reads, [copy.path]);
      expect(copy.path, isNot(source.path));
      expect(
        await copy.readAsBytes(),
        orderedEquals(await source.readAsBytes()),
      );
      expect(entry.data.audioDirectory, '/audio/2025-06-12/');
      expect(entry.data.audioFile, endsWith('.m4a'));
      expect(entry.data.duration, duration);
      expect(entry.data.dateFrom, recorded);
      expect(entry.data.dateTo, recorded.add(duration));
    });

    Future<void> expectSkipped(File source) async {
      expect(await importAudio([XFile(source.path)]), 0);
      verifyZeroInteractions(mockPersistenceLogic);
      expect(tempDir.listSync().single.path, source.path);
    }

    test('skips non-audio file silently', () async {
      await expectSkipped(await createTestAudioFile('test.txt', 1024));
      verifyZeroInteractions(mockDomainLogger);
    });

    test('logs error for file without extension', () async {
      final testFile = await createTestAudioFile('test', 1024);
      await expectSkipped(testFile);

      verify(
        () => mockDomainLogger.error(
          LogDomain.speech,
          any<Object>(that: contains('no extension')),
          subDomain: 'importDroppedAudio',
        ),
      ).called(1);
    });

    test('logs error for file exceeding size limit', () async {
      const largeSize = AudioImportConstants.maxFileSizeBytes + 1;
      final testFile = await createTestAudioFile('large.m4a', largeSize);
      await expectSkipped(testFile);

      verify(
        () => mockDomainLogger.error(
          LogDomain.speech,
          any<Object>(that: contains('too large')),
          subDomain: 'importDroppedAudio',
        ),
      ).called(1);
    });

    test(
      'forwards the parent link and imports in the specified category',
      () async {
        final source = await createTestAudioFile('test.m4a', 1024);

        expect(
          await importAudio(
            [XFile(source.path)],
            linkedId: 'parent-123',
            categoryId: 'cat-456',
          ),
          1,
        );

        verify(
          () => mockPersistenceLogic.createMetadata(
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            uuidV5Input: any(named: 'uuidV5Input'),
            flag: EntryFlag.import,
            categoryId: 'cat-456',
          ),
        ).called(1);
        verify(
          () => mockPersistenceLogic.createDbEntity(
            any(that: isA<JournalAudio>()),
            linkedId: 'parent-123',
          ),
        ).called(1);
      },
    );

    test('cleans up copied file when entry creation fails', () async {
      // Override createDbEntity to throw (simulates creation failure),
      // which causes SpeechRepository.createAudioEntry to catch and
      // return null, triggering the cleanup path in importDroppedAudio.
      when(
        () => mockPersistenceLogic.createDbEntity(
          any(that: isA<JournalAudio>()),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          enqueueSync: any(named: 'enqueueSync'),
        ),
      ).thenAnswer((_) async => throw Exception('DB creation failed'));

      final testFile = await createTestAudioFile('cleanup-test.m4a', 1024);
      final dropDetails = [XFile(testFile.path)];

      // Nothing was filed, and it says so.
      expect(await importAudio(dropDetails), 0);

      // Entry creation was attempted (and failed)
      verify(
        () => mockPersistenceLogic.createDbEntity(
          any(that: isA<JournalAudio>()),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          enqueueSync: any(named: 'enqueueSync'),
        ),
      ).called(1);

      // Verify cleanup: only the original source file should remain;
      // the copied target file should have been deleted.
      final remainingFiles = tempDir
          .listSync(recursive: true)
          .whereType<File>();
      expect(
        remainingFiles.length,
        1,
        reason: 'The copied file should have been deleted',
      );
      expect(path.basename(remainingFiles.first.path), 'cleanup-test.m4a');
    });

    test(
      'skips a missing file and counts the recording that follows it',
      () async {
        final source = await createTestAudioFile('good.m4a', 1024);
        final missing = path.join(tempDir.path, 'missing.m4a');
        final count = await importAudio([XFile(missing), XFile(source.path)]);

        expect(count, 1);
        verify(
          () => mockDomainLogger.error(
            LogDomain.speech,
            any(that: isA<FileSystemException>()),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'importDroppedAudio',
          ),
        ).called(1);
        final entry = capturedEntries().single;
        expect(
          await storedFileFor(entry).readAsBytes(),
          orderedEquals(await source.readAsBytes()),
        );
      },
    );

    test('logs duration error but still imports with zero duration', () async {
      final failure = Exception('duration extraction failed');
      reader = (_) async => throw failure;
      final source = await createTestAudioFile('duration-fail.m4a', 1024);

      expect(await importAudio([XFile(source.path)]), 1);
      verify(
        () => mockDomainLogger.error(
          LogDomain.speech,
          failure,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'importDroppedAudio_duration',
        ),
      ).called(1);

      final audio = capturedEntries().single.data;
      expect(audio.duration, Duration.zero);
      expect(audio.dateTo, audio.dateFrom);
    });

    group('when copying the source fails', () {
      /// Imports [source] with its copy failing after the target name has
      /// been claimed. [beforeFailing] may tamper with the claimed target.
      Future<void> importWithFailingCopy(
        File source, {
        Future<void> Function(String targetPath)? beforeFailing,
      }) {
        final xFile = XFile(source.path);
        return IOOverrides.runZoned(
          () => importAudio([xFile]),
          createFile: (filePath) => filePath == source.path
              ? _UncopyableFile(
                  Zone.root.run(() => File(filePath)),
                  beforeFailing,
                )
              : Zone.root.run(() => File(filePath)),
        );
      }

      test('the claimed target is removed and no entry is created', () async {
        final source = await createTestAudioFile('copy-fail.m4a', 1024);

        await importWithFailingCopy(source);

        verify(
          () => mockDomainLogger.error(
            LogDomain.speech,
            any<Object>(that: isA<FileSystemException>()),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'importDroppedAudio',
          ),
        ).called(1);
        verifyNever(
          () => mockPersistenceLogic.createDbEntity(
            any(that: isA<JournalAudio>()),
            linkedId: any(named: 'linkedId'),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
            enqueueSync: any(named: 'enqueueSync'),
          ),
        );
        final remaining = tempDir.listSync(recursive: true).whereType<File>();
        expect(remaining.map((f) => path.basename(f.path)), ['copy-fail.m4a']);
      });

      test('a failing cleanup is logged and does not escape', () async {
        final source = await createTestAudioFile('copy-clean-fail.m4a', 1024);

        await importWithFailingCopy(
          source,
          // A non-empty directory where the placeholder was makes the
          // cleanup's File.delete() fail.
          beforeFailing: (targetPath) async {
            await File(targetPath).delete();
            await File(
              path.join(targetPath, 'inner.txt'),
            ).create(recursive: true);
          },
        );

        verify(
          () => mockDomainLogger.error(
            LogDomain.speech,
            any<Object>(that: isA<FileSystemException>()),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'importDroppedAudio_cleanup',
          ),
        ).called(1);
      });
    });

    test('logs cleanup error when deleting copied file fails', () async {
      // Make entry creation fail so the result==null cleanup branch runs.
      when(
        () => mockPersistenceLogic.createDbEntity(
          any(that: isA<JournalAudio>()),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          enqueueSync: any(named: 'enqueueSync'),
        ),
      ).thenAnswer((_) async => throw Exception('DB creation failed'));

      // The reader runs after the copy and before the delete. Use it as a
      // seam: replace the just-copied file with a NON-EMPTY directory at the
      // exact target path so the later File(...).delete() throws and the
      // nested cleanup catch (and its error log) is exercised.
      reader = (filePath) async {
        await File(filePath).delete();
        await Directory(filePath).create();
        await File(path.join(filePath, 'inner.txt')).writeAsString('x');
        return Duration.zero;
      };

      final testFile = await createTestAudioFile('cleanup-fail.m4a', 1024);
      final dropDetails = [XFile(testFile.path)];

      expect(await importAudio(dropDetails), 0);

      // The failed delete is logged under the cleanup subdomain.
      verify(
        () => mockDomainLogger.error(
          LogDomain.speech,
          any<Object>(),
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'importDroppedAudio_cleanup',
        ),
      ).called(1);
    });

    test('parses timestamp from Lotti filename format', () async {
      final testFile = await createTestAudioFile(
        '2025-10-20_16-49-32-203.m4a',
        1024,
      );
      final dropDetails = [XFile(testFile.path)];

      expect(await importAudio(dropDetails), 1);

      final captured =
          verify(
                () => mockPersistenceLogic.createDbEntity(
                  captureAny(that: isA<JournalAudio>()),
                  linkedId: any(named: 'linkedId'),
                ),
              ).captured.single
              as JournalAudio;

      final expectedTimestamp = DateTime.utc(
        2025,
        10,
        20,
        16,
        49,
        32,
        203,
      ).toLocal();
      expect(captured.data.dateFrom, equals(expectedTimestamp));
    });
  });

  group('importDroppedAudio target-name collisions', () {
    /// Writes [content] into `<tempDir>/<sourceDir>/<name>` and returns it as
    /// a droppable [XFile]. Two sources sharing [name] compute the same
    /// timestamp, and therefore the same storage path.
    Future<XFile> sourceNamed({
      required String sourceDir,
      required String name,
      required String content,
    }) async {
      final file = File(path.join(tempDir.path, sourceDir, name));
      await file.create(recursive: true);
      await file.writeAsString(content);
      return XFile(file.path);
    }

    const sharedName = '2025-10-20_16-49-32-203.m4a';

    test(
      'a rejected middle write removes only its copy and counts both successes',
      () async {
        final sources = [
          for (final content in ['first', 'rejected', 'last'])
            await sourceNamed(
              sourceDir: content,
              name: sharedName,
              content: content,
            ),
        ];
        final attempts = <String>[];
        when(
          () => mockPersistenceLogic.createDbEntity(
            any(that: isA<JournalAudio>()),
            linkedId: any(named: 'linkedId'),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
            enqueueSync: any(named: 'enqueueSync'),
          ),
        ).thenAnswer((call) async {
          final entry = call.positionalArguments.single as JournalAudio;
          final content = await storedFileFor(entry).readAsString();
          attempts.add(content);
          return content != 'rejected';
        });

        expect(await importAudio(sources), 2);
        expect(attempts, ['first', 'rejected', 'last']);
        final entries = capturedEntries();
        final first = storedFileFor(entries.first);
        final last = storedFileFor(entries.last);
        expect(await first.readAsString(), 'first');
        expect(await last.readAsString(), 'last');
        expect(
          first.parent.listSync().whereType<File>().map((file) => file.path),
          unorderedEquals([first.path, last.path]),
        );
        expect(
          await Future.wait(sources.map((file) => file.readAsString())),
          attempts,
        );
      },
    );

    test('the first recording survives a colliding second import', () async {
      await importAudio([
        await sourceNamed(
          sourceDir: 'first',
          name: sharedName,
          content: 'audio-one',
        ),
      ]);
      await importAudio([
        await sourceNamed(
          sourceDir: 'second',
          name: sharedName,
          content: 'audio-two',
        ),
      ]);

      // The reported symptom, at the storage layer: before the fix the copy
      // overwrote the first file, so entry one played (and transcribed) the
      // second recording's audio.
      final entries = capturedEntries();
      expect(storedFileFor(entries[0]).readAsStringSync(), 'audio-one');
      expect(storedFileFor(entries[1]).readAsStringSync(), 'audio-two');
    });

    test(
      'a third colliding import is distinct from both earlier ones',
      () async {
        for (final content in ['audio-one', 'audio-two', 'audio-three']) {
          await importAudio([
            await sourceNamed(
              sourceDir: content,
              name: sharedName,
              content: content,
            ),
          ]);
        }

        final entries = capturedEntries();
        expect(entries.map((e) => e.data.audioFile).toSet(), hasLength(3));
        expect(
          entries.map((e) => storedFileFor(e).readAsStringSync()),
          ['audio-one', 'audio-two', 'audio-three'],
        );
      },
    );

    test('a claimed name is cleaned up when the import fails', () async {
      // The claim creates the file before the copy runs, so a failure between
      // the two must not leave a zero-byte squatter blocking that name.
      when(
        () => mockPersistenceLogic.createDbEntity(
          any(that: isA<JournalAudio>()),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          enqueueSync: any(named: 'enqueueSync'),
        ),
      ).thenAnswer((_) async => throw Exception('DB creation failed'));

      await importAudio([
        await sourceNamed(
          sourceDir: 'first',
          name: sharedName,
          content: 'audio-one',
        ),
      ]);

      final audioDir = Directory(path.join(tempDir.path, 'audio'));
      expect(
        audioDir.existsSync()
            ? audioDir.listSync(recursive: true).whereType<File>().toList()
            : <File>[],
        isEmpty,
      );
    });

    test('an uncontested import keeps the plain timestamp name', () async {
      await importAudio([
        await sourceNamed(
          sourceDir: 'only',
          name: sharedName,
          content: 'audio-one',
        ),
      ]);

      final entry = capturedEntries().single;
      final timestamp = AudioMetadataExtractor.parseFilenameTimestamp(
        sharedName,
      )!;
      expect(
        entry.data.audioFile,
        AudioMetadataExtractor.computeTargetFileName(timestamp, 'm4a'),
      );
    });
  });
}

/// A source whose size can be read but whose bytes can no longer be copied,
/// as when a dropped file vanishes or loses permissions mid-import.
class _UncopyableFile extends Fake implements File {
  new(this._real, this._beforeFailing);

  final File _real;
  final Future<void> Function(String targetPath)? _beforeFailing;

  @override
  String get path => _real.path;

  @override
  Future<int> length() => _real.length();

  @override
  Future<File> copy(String newPath) async {
    await _beforeFailing?.call(newPath);
    throw FileSystemException('Cannot copy', _real.path);
  }
}
