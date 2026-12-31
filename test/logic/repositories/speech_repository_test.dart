import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_note.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mocks.dart';
import '../../test_data/test_data.dart';
import '../../widget_test_utils.dart';

/// Stubs [MockPersistenceLogic.createMetadata] for the `createAudioEntry`
/// tests. Pass [returns] to resolve with a [Metadata], or [throws] to throw.
void _stubCreateMetadata(
  MockPersistenceLogic logic, {
  Metadata? returns,
  Object? throws,
}) {
  final stub = when(
    () => logic.createMetadata(
      dateFrom: any(named: 'dateFrom'),
      dateTo: any(named: 'dateTo'),
      uuidV5Input: any(named: 'uuidV5Input'),
      flag: any(named: 'flag'),
      categoryId: any(named: 'categoryId'),
    ),
  );
  if (throws != null) {
    stub.thenThrow(throws);
  } else {
    stub.thenAnswer((_) async => returns!);
  }
}

/// Stubs [MockPersistenceLogic.createDbEntity] for the `createAudioEntry`
/// tests. Resolves with [returns] (default true), or throws [throws].
void _stubCreateDbEntity(
  MockPersistenceLogic logic, {
  bool? returns = true,
  Object? throws,
}) {
  final stub = when(
    () => logic.createDbEntity(
      any(that: isA<JournalAudio>()),
      linkedId: any(named: 'linkedId'),
    ),
  );
  if (throws != null) {
    stub.thenThrow(throws);
  } else {
    stub.thenAnswer((_) async => returns);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPersistenceLogic mockPersistenceLogic;
  late MockJournalDb mockJournalDb;
  late MockDomainLogger mockDomainLogger;
  late SpeechRepository repository;

  setUpAll(() {
    // Register fakes for any() matchers if needed for complex objects
    registerFallbackValue(FakeJournalAudio());
    registerFallbackValue(FakeMetadata());
    registerFallbackValue(DateTime(2024, 3, 15)); // For date matching
  });

  setUp(() async {
    mockPersistenceLogic = MockPersistenceLogic();
    mockDomainLogger = MockDomainLogger();

    final mocks = await setUpTestGetIt();
    mockJournalDb = mocks.journalDb;
    repository = SpeechRepository(
      persistenceLogic: mockPersistenceLogic,
      journalDb: mockJournalDb,
      domainLogger: mockDomainLogger,
    );

    // Default stub for logging to avoid errors in tests not focused on logging
    when(
      () => mockDomainLogger.error(
        any<LogDomain>(),
        any(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(tearDownTestGetIt);

  group('SpeechRepository', () {
    group('createAudioEntry', () {
      final testAudioNote = AudioNote(
        audioDirectory: '/test/dir',
        audioFile: 'test.aac',
        duration: const Duration(seconds: 30),
        createdAt: DateTime(2023, 1, 1, 10),
      );
      const testLanguage = 'en-US';
      const testLinkedId = 'linked_entry_123';
      const testCategoryId = 'category_abc';
      final expectedAudioData = AudioData(
        audioDirectory: testAudioNote.audioDirectory,
        duration: testAudioNote.duration,
        audioFile: testAudioNote.audioFile,
        dateTo: testAudioNote.createdAt.add(testAudioNote.duration),
        dateFrom: testAudioNote.createdAt,
        language: testLanguage,
      );
      final testMetadata = Metadata(
        id: 'new_audio_id',
        createdAt: DateTime(2023, 1, 1, 10),
        updatedAt: DateTime(2023, 1, 1, 10),
        dateFrom: expectedAudioData.dateFrom,
        dateTo: expectedAudioData.dateTo,
        flag: EntryFlag.import,
      );

      test('successfully creates audio entry', () async {
        // Arrange
        _stubCreateMetadata(mockPersistenceLogic, returns: testMetadata);
        _stubCreateDbEntity(mockPersistenceLogic);

        // Act
        final result = await repository.createAudioEntry(testAudioNote);

        // Assert
        expect(result, isA<JournalAudio>());
        expect(result?.data.autoTranscribeWasActive, isFalse);
        // An ordinary recording is about its own day and waits for nobody.
        expect(result?.data.referencedDay, isNull);
        expect(result?.data.unconfirmed, isNull);
      });

      test('a goal check-in is filed under its day by the date, waiting to be '
          'confirmed', () async {
        _stubCreateMetadata(mockPersistenceLogic, returns: testMetadata);
        _stubCreateDbEntity(mockPersistenceLogic);

        final result = await repository.createAudioEntry(
          testAudioNote.copyWith(checkInDay: DateTime(2022, 12, 31)),
        );

        expect(result?.data.referencedDay, DateTime.utc(2022, 12, 31));
        expect(result?.data.unconfirmed, isTrue);
        // Made when it was made, whatever day it is about.
        verify(
          () => mockPersistenceLogic.createMetadata(
            dateFrom: testAudioNote.createdAt,
            dateTo: any(named: 'dateTo'),
            uuidV5Input: any(named: 'uuidV5Input'),
            flag: any(named: 'flag'),
            categoryId: any(named: 'categoryId'),
          ),
        ).called(1);
      });

      test(
        'successfully creates audio entry with linkedId and categoryId',
        () async {
          // Arrange
          _stubCreateMetadata(
            mockPersistenceLogic,
            returns: testMetadata.copyWith(categoryId: testCategoryId),
          );
          _stubCreateDbEntity(mockPersistenceLogic);

          // Act
          final result = await repository.createAudioEntry(
            testAudioNote,
            linkedId: testLinkedId,
            categoryId: testCategoryId,
          );

          // Assert
          expect(result, isA<JournalAudio>());
          expect(result?.meta.categoryId, testCategoryId);

          final capturedEntity =
              verify(
                    () => mockPersistenceLogic.createDbEntity(
                      captureAny(that: isA<JournalAudio>()),
                      linkedId: testLinkedId,
                    ),
                  ).captured.single
                  as JournalAudio;
          expect(capturedEntity.meta.categoryId, testCategoryId);

          verify(
            () => mockPersistenceLogic.createMetadata(
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
              uuidV5Input: any(named: 'uuidV5Input'),
              flag: EntryFlag.import,
              categoryId: testCategoryId,
            ),
          ).called(1);
        },
      );

      test(
        'returns null and logs exception when createMetadata throws',
        () async {
          // Arrange
          final exception = Exception('Metadata creation error');
          _stubCreateMetadata(mockPersistenceLogic, throws: exception);

          // Act
          final result = await repository.createAudioEntry(testAudioNote);

          // Assert
          expect(result, isNull);
          verify(
            () => mockDomainLogger.error(
              LogDomain.persistence,
              exception,
              stackTrace: any(named: 'stackTrace'),
              subDomain: 'createAudioEntry',
            ),
          ).called(1);
          verifyNever(
            () => mockPersistenceLogic.createDbEntity(
              any(),
              linkedId: any(named: 'linkedId'),
            ),
          );
        },
      );

      test(
        'returns null and logs exception when createDbEntity throws',
        () async {
          // Arrange
          final exception = Exception('DB entity creation error');
          _stubCreateMetadata(mockPersistenceLogic, returns: testMetadata);
          _stubCreateDbEntity(mockPersistenceLogic, throws: exception);

          // Act
          final result = await repository.createAudioEntry(testAudioNote);

          // Assert
          expect(result, isNull);
          verify(
            () => mockDomainLogger.error(
              LogDomain.persistence,
              exception,
              stackTrace: any(named: 'stackTrace'),
              subDomain: 'createAudioEntry',
            ),
          ).called(1);
        },
      );

      for (final rejectedResult in <bool?>[false, null]) {
        test(
          'returns null when createDbEntity returns $rejectedResult',
          () async {
            _stubCreateMetadata(mockPersistenceLogic, returns: testMetadata);
            _stubCreateDbEntity(
              mockPersistenceLogic,
              returns: rejectedResult,
            );

            final result = await repository.createAudioEntry(
              testAudioNote,
            );

            expect(result, isNull);
            verify(
              () => mockDomainLogger.error(
                LogDomain.persistence,
                any(that: isA<StateError>()),
                subDomain: 'createAudioEntry.rejected',
              ),
            ).called(1);
          },
        );
      }
    });

    group('updateLanguage', () {
      const testEntryId = 'audio_entry_123';
      const newLanguage = 'es-ES';
      final initialAudioData = AudioData(
        audioDirectory: '/test/dir',
        audioFile: 'test.aac',
        duration: const Duration(seconds: 30),
        dateFrom: DateTime(2023, 1, 1, 10),
        dateTo: DateTime(2023, 1, 1, 10, 0, 30),
        language: 'en-US',
      );
      final initialMetadata = Metadata(
        id: testEntryId,
        createdAt: DateTime(2023, 1, 1, 9),
        updatedAt: DateTime(2023, 1, 1, 9, 30),
        dateFrom: initialAudioData.dateFrom,
        dateTo: initialAudioData.dateTo,
      );
      final testJournalAudioEntry = JournalAudio(
        meta: initialMetadata,
        data: initialAudioData,
      );

      test('successfully updates language for a JournalAudio entry', () async {
        // Arrange
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => testJournalAudioEntry);
        when(
          () => mockPersistenceLogic.updateMetadata(initialMetadata),
        ).thenAnswer(
          (_) async => initialMetadata.copyWith(
            updatedAt: DateTime(2024, 3, 15, 12),
          ),
        ); // Simulate updatedAt change
        when(
          () => mockPersistenceLogic.updateDbEntity(
            any(that: isA<JournalAudio>()),
          ),
        ).thenAnswer((_) async => true);

        // Act
        await repository.updateLanguage(
          journalEntityId: testEntryId,
          language: newLanguage,
        );

        // Assert
        verify(() => mockJournalDb.journalEntityById(testEntryId)).called(1);
        verify(
          () => mockPersistenceLogic.updateMetadata(initialMetadata),
        ).called(1);
        final captured = verify(
          () => mockPersistenceLogic.updateDbEntity(
            captureAny(that: isA<JournalAudio>()),
          ),
        ).captured;
        expect(captured.length, 1);
        final updatedEntry = captured.first as JournalAudio;
        expect(updatedEntry.data.language, newLanguage);
        expect(updatedEntry.meta.id, testEntryId);
      });

      test('does nothing and logs if entry is not JournalAudio', () async {
        // Arrange
        final notAudioEntry = JournalEntry(
          meta: initialMetadata,
          entryText: const EntryText(plainText: 'text'),
        );
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => notAudioEntry);

        // Act
        await repository.updateLanguage(
          journalEntityId: testEntryId,
          language: newLanguage,
        );

        // Assert
        verify(() => mockJournalDb.journalEntityById(testEntryId)).called(1);
        verify(
          () => mockDomainLogger.error(
            LogDomain.persistence,
            'not an audio entry',
            subDomain: 'updateLanguage',
          ),
        ).called(1);
        verifyNever(() => mockPersistenceLogic.updateMetadata(any()));
        verifyNever(() => mockPersistenceLogic.updateDbEntity(any()));
      });

      test('does nothing if journal entity is not found', () async {
        // Arrange
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => null);

        // Act
        await repository.updateLanguage(
          journalEntityId: testEntryId,
          language: newLanguage,
        );

        // Assert
        verify(() => mockJournalDb.journalEntityById(testEntryId)).called(1);
        verifyNever(
          () => mockDomainLogger.error(
            any<LogDomain>(),
            any(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        );
        verifyNever(() => mockPersistenceLogic.updateMetadata(any()));
        verifyNever(() => mockPersistenceLogic.updateDbEntity(any()));
      });

      test('logs exception if journalEntityById throws', () async {
        // Arrange
        final exception = Exception('DB fetch error');
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenThrow(exception);

        // Act
        await repository.updateLanguage(
          journalEntityId: testEntryId,
          language: newLanguage,
        );

        // Assert
        verify(() => mockJournalDb.journalEntityById(testEntryId)).called(1);
        verify(
          () => mockDomainLogger.error(
            LogDomain.persistence,
            exception,
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'updateLanguage',
          ),
        ).called(1);
        verifyNever(() => mockPersistenceLogic.updateMetadata(any()));
        verifyNever(() => mockPersistenceLogic.updateDbEntity(any()));
      });

      test('logs exception if updateMetadata throws', () async {
        // Arrange
        final exception = Exception('Metadata update error');
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => testJournalAudioEntry);
        when(
          () => mockPersistenceLogic.updateMetadata(initialMetadata),
        ).thenThrow(exception);

        // Act
        await repository.updateLanguage(
          journalEntityId: testEntryId,
          language: newLanguage,
        );

        // Assert
        verify(
          () => mockDomainLogger.error(
            LogDomain.persistence,
            exception,
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'updateLanguage',
          ),
        ).called(1);
        verifyNever(() => mockPersistenceLogic.updateDbEntity(any()));
      });

      test('logs exception if updateDbEntity throws', () async {
        // Arrange
        final exception = Exception('DB entity update error');
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => testJournalAudioEntry);
        when(
          () => mockPersistenceLogic.updateMetadata(initialMetadata),
        ).thenAnswer(
          (_) async =>
              initialMetadata.copyWith(updatedAt: DateTime(2024, 3, 15, 12)),
        );
        when(
          () => mockPersistenceLogic.updateDbEntity(
            any(that: isA<JournalAudio>()),
          ),
        ).thenThrow(exception);

        // Act
        await repository.updateLanguage(
          journalEntityId: testEntryId,
          language: newLanguage,
        );

        // Assert
        verify(
          () => mockDomainLogger.error(
            LogDomain.persistence,
            exception,
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'updateLanguage',
          ),
        ).called(1);
      });
    });

    group('removeAudioTranscript', () {
      const testEntryId = 'audio_entry_remove_transcript_123';
      final transcript1 = AudioTranscript(
        created: DateTime(2023, 1, 3, 10),
        library: 'lib1',
        model: 'mod1',
        detectedLanguage: 'en',
        transcript: 'Transcript 1',
      );
      final transcript2 = AudioTranscript(
        created: DateTime(2023, 1, 3, 11),
        library: 'lib2',
        model: 'mod2',
        detectedLanguage: 'es',
        transcript: 'Transcript 2',
      );
      final transcriptToRemove = transcript1; // The one we intend to remove
      final transcriptToKeep = transcript2; // The one that should remain
      final nonExistingTranscript = AudioTranscript(
        created: DateTime(2023, 1, 3, 12), // Different created time
        library: 'lib_other',
        model: 'mod_other',
        detectedLanguage: 'fr',
        transcript: 'Non-existing',
      );

      final initialAudioDataWithTwoTranscripts = AudioData(
        audioDirectory: '/test/dir',
        audioFile: 'test_remove.aac',
        duration: const Duration(seconds: 120),
        dateFrom: DateTime(2023, 1, 3, 9),
        dateTo: DateTime(2023, 1, 3, 9, 2),
        language: 'en-US',
        transcripts: [transcriptToRemove, transcriptToKeep],
      );
      final initialMetadata = Metadata(
        id: testEntryId,
        createdAt: DateTime(2023, 1, 3, 8),
        updatedAt: DateTime(2023, 1, 3, 8, 30),
        dateFrom: initialAudioDataWithTwoTranscripts.dateFrom,
        dateTo: initialAudioDataWithTwoTranscripts.dateTo,
      );
      final testJournalAudioEntryWithTranscripts = JournalAudio(
        meta: initialMetadata,
        data: initialAudioDataWithTwoTranscripts,
        entryText: const EntryText(plainText: 'Some audio text'),
      );

      setUp(() {
        // Common stubs for this group
        when(
          () => mockPersistenceLogic.updateMetadata(any<Metadata>()),
        ).thenAnswer((invocation) async {
          final originalMeta = invocation.positionalArguments[0] as Metadata;
          return originalMeta.copyWith(
            updatedAt: DateTime(2024, 3, 15, 12),
          );
        });
        when(
          () => mockPersistenceLogic.updateDbEntity(
            any(that: isA<JournalAudio>()),
          ),
        ).thenAnswer((_) async => true);
      });

      test('successfully removes an existing transcript', () async {
        // Arrange
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => testJournalAudioEntryWithTranscripts);

        // Act
        final result = await repository.removeAudioTranscript(
          journalEntityId: testEntryId,
          transcript: transcriptToRemove,
        );

        // Assert
        expect(result, isTrue);
        final captured = verify(
          () => mockPersistenceLogic.updateDbEntity(
            captureAny(that: isA<JournalAudio>()),
          ),
        ).captured;
        expect(captured.length, 1);
        final updatedEntry = captured.first as JournalAudio;
        expect(updatedEntry.data.transcripts, isNotNull);
        expect(
          updatedEntry.data.transcripts,
          isNot(contains(transcriptToRemove)),
        );
        expect(updatedEntry.data.transcripts, contains(transcriptToKeep));
        expect(updatedEntry.data.transcripts?.length, 1);
      });

      test(
        'does nothing if transcript to remove does not exist (based on created time)',
        () async {
          // Arrange
          when(
            () => mockJournalDb.journalEntityById(testEntryId),
          ).thenAnswer((_) async => testJournalAudioEntryWithTranscripts);

          // Act
          final result = await repository.removeAudioTranscript(
            journalEntityId: testEntryId,
            transcript: nonExistingTranscript,
          );

          // Assert
          expect(result, isTrue);
          final captured = verify(
            () => mockPersistenceLogic.updateDbEntity(
              captureAny(that: isA<JournalAudio>()),
            ),
          ).captured;
          expect(captured.length, 1);
          final updatedEntry = captured.first as JournalAudio;
          expect(
            updatedEntry.data.transcripts?.length,
            2,
          ); // Should remain unchanged
          expect(updatedEntry.data.transcripts, contains(transcriptToRemove));
          expect(updatedEntry.data.transcripts, contains(transcriptToKeep));
        },
      );

      test('returns false if journal entity is not found', () async {
        // Arrange
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => null);

        // Act
        final result = await repository.removeAudioTranscript(
          journalEntityId: testEntryId,
          transcript: transcriptToRemove,
        );

        // Assert
        expect(result, isFalse);
        verifyNever(() => mockPersistenceLogic.updateDbEntity(any()));
      });

      test('does nothing and logs if entry is not JournalAudio', () async {
        // Arrange
        final notAudioEntry = JournalEntry(
          meta: initialMetadata,
          entryText: const EntryText(plainText: 'text'),
        );
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => notAudioEntry);

        // Act
        final result = await repository.removeAudioTranscript(
          journalEntityId: testEntryId,
          transcript: transcriptToRemove,
        );

        // Assert
        expect(
          result,
          isTrue,
        ); // Original method returns true even in orElse/catch
        verify(
          () => mockDomainLogger.error(
            LogDomain.persistence,
            'not an audio entry',
            subDomain: 'removeAudioTranscript',
          ),
        ).called(1);
        verifyNever(() => mockPersistenceLogic.updateDbEntity(any()));
      });

      test('logs exception if journalEntityById throws', () async {
        // Arrange
        final exception = Exception('DB fetch error for transcript removal');
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenThrow(exception);

        // Act
        final result = await repository.removeAudioTranscript(
          journalEntityId: testEntryId,
          transcript: transcriptToRemove,
        );

        // Assert
        expect(result, isTrue);
        verify(
          () => mockDomainLogger.error(
            LogDomain.persistence,
            exception,
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'removeAudioTranscript',
          ),
        ).called(1);
        verifyNever(() => mockPersistenceLogic.updateDbEntity(any()));
      });

      test('logs exception if updateDbEntity throws', () async {
        // Arrange
        final exception = Exception(
          'DB entity update error for transcript removal',
        );
        when(
          () => mockJournalDb.journalEntityById(testEntryId),
        ).thenAnswer((_) async => testJournalAudioEntryWithTranscripts);
        when(
          () => mockPersistenceLogic.updateDbEntity(
            any(that: isA<JournalAudio>()),
          ),
        ).thenThrow(exception);

        // Act
        final result = await repository.removeAudioTranscript(
          journalEntityId: testEntryId,
          transcript: transcriptToRemove,
        );

        // Assert
        expect(result, isTrue);
        verify(
          () => mockDomainLogger.error(
            LogDomain.persistence,
            exception,
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'removeAudioTranscript',
          ),
        ).called(1);
      });
    });
  });

  group('setBestMoment', () {
    JournalEntity? changedOn(String id, JournalEntity stored) {
      final change =
          verify(
                () => mockPersistenceLogic.updateEntity(id, captureAny()),
              ).captured.single
              as JournalEntity? Function(JournalEntity);
      return change(stored);
    }

    final said = testAudioEntry.copyWith(
      entryText: const EntryText(
        plainText: 'It snowed. Nobody wanted to leave the hall.',
      ),
    );
    const quote = 'nobody wanted to leave the hall';

    void stubStored(JournalEntity stored, {bool written = true}) =>
        when(
          () => mockPersistenceLogic.updateEntity(stored.id, any()),
        ).thenAnswer((invocation) async {
          (invocation.positionalArguments[1]
              as JournalEntity? Function(JournalEntity))(stored);
          return written;
        });

    test('keeps the words as the recording has them, and nothing else '
        'changes', () async {
      stubStored(said);

      expect(await repository.setBestMoment(said.id, quote), isTrue);
      final written = changedOn(said.id, said)! as JournalAudio;
      expect(
        written.data.highlight,
        const AudioHighlight(
          source: AudioHighlightSource.agent,
          quote: 'Nobody wanted to leave the hall.',
        ),
      );
      expect(
        written.copyWith(data: written.data.copyWith(highlight: null)),
        said,
      );
    });

    test('leaves what the owner chose, their wish for none, words nobody '
        'said, and an entry that is no recording', () async {
      JournalAudio having(AudioHighlight highlight) => said.copyWith(
        data: said.data.copyWith(highlight: highlight),
      );
      for (final (stored, words) in <(JournalEntity, String)>[
        (
          having(
            const AudioHighlight(
              source: AudioHighlightSource.user,
              quote: 'It snowed.',
            ),
          ),
          quote,
        ),
        (
          having(const AudioHighlight(source: AudioHighlightSource.user)),
          quote,
        ),
        (said, 'We all cried.'),
        (testTask, quote),
      ]) {
        clearInteractions(mockPersistenceLogic);
        stubStored(stored);
        expect(
          await repository.setBestMoment(stored.id, words),
          isFalse,
        );
        expect(changedOn(stored.id, stored), isNull);
      }
    });

    test('answers false for a write that did not land, or threw', () async {
      stubStored(said, written: false);
      expect(await repository.setBestMoment(said.id, quote), isFalse);

      when(
        () => mockPersistenceLogic.updateEntity(said.id, any()),
      ).thenThrow(StateError('closed'));
      expect(await repository.setBestMoment(said.id, quote), isFalse);
    });
  });
}
