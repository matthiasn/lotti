import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/utils/stored_instant.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../mocks/mocks.dart';
import 'metadata_service_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MetadataService', () {
    late MetadataService metadataService;
    late MockVectorClockService mockVectorClockService;

    setUp(() {
      mockVectorClockService = MockVectorClockService();

      // Setup default mock behavior
      when(
        () => mockVectorClockService.getNextVectorClock(
          previous: any(named: 'previous'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'test-host': 1}));
      when(
        () => mockVectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'test-host': 1}));
      when(
        () => mockVectorClockService.getHost(),
      ).thenAnswer((_) async => 'test-host');

      metadataService = MetadataService(
        vectorClockService: mockVectorClockService,
      );
    });

    group('generateId', () {
      test('generates unique UUID v1 when uuidV5Input is null', () {
        final id1 = metadataService.generateId();
        final id2 = metadataService.generateId();
        final id3 = metadataService.generateId();

        expect(id1, isNot(id2));
        expect(id2, isNot(id3));
        expect(id1, isNot(id3));

        // UUID v1 format validation
        expect(id1, matches(RegExp(r'^[0-9a-f-]{36}$')));
        expect(id2, matches(RegExp(r'^[0-9a-f-]{36}$')));
        expect(id3, matches(RegExp(r'^[0-9a-f-]{36}$')));
      });

      test('generates deterministic UUID v5 when uuidV5Input is provided', () {
        const input = 'unique-input-string';
        final id1 = metadataService.generateId(uuidV5Input: input);
        final id2 = metadataService.generateId(uuidV5Input: input);
        final id3 = metadataService.generateId(uuidV5Input: input);

        expect(id1, equals(id2));
        expect(id2, equals(id3));

        // UUID format validation
        expect(id1, matches(RegExp(r'^[0-9a-f-]{36}$')));
        // The same id a caller can derive up front, to look the entity up
        // before creating it.
        expect(MetadataService.deterministicId(input), id1);
      });

      test('generates different UUIDs for different v5 inputs', () {
        final id1 = metadataService.generateId(uuidV5Input: 'input-a');
        final id2 = metadataService.generateId(uuidV5Input: 'input-b');
        final id3 = metadataService.generateId(uuidV5Input: 'input-c');

        expect(id1, isNot(id2));
        expect(id2, isNot(id3));
        expect(id1, isNot(id3));
      });

      test('handles empty string as v5 input', () {
        final id1 = metadataService.generateId(uuidV5Input: '');
        final id2 = metadataService.generateId(uuidV5Input: '');

        expect(id1, equals(id2));
        expect(id1, matches(RegExp(r'^[0-9a-f-]{36}$')));
      });

      test('handles special characters in v5 input', () {
        const specialInput = 'special!@#\$%^&*()_+{}|:"<>?[]\\;\',./`~';
        final id1 = metadataService.generateId(uuidV5Input: specialInput);
        final id2 = metadataService.generateId(uuidV5Input: specialInput);

        expect(id1, equals(id2));
        expect(id1, matches(RegExp(r'^[0-9a-f-]{36}$')));
      });
    });

    group('createMetadata', () {
      test('creates metadata with vector clock from service', () async {
        const expectedVectorClock = VectorClock({'test-host': 42});
        when(
          () => mockVectorClockService.getNextVectorClock(
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => expectedVectorClock);

        final metadata = await metadataService.createMetadata();

        expect(metadata.vectorClock, equals(expectedVectorClock));
        // The reservation names the entry it is for — the id minted for it —
        // so a crash before the outbox binds the counter stays recoverable.
        verify(
          () => mockVectorClockService.getNextVectorClock(
            payload: (
              id: metadata.id,
              type: SyncSequencePayloadType.journalEntity,
            ),
          ),
        ).called(1);
      });

      test('creates metadata with default timestamps (now)', () async {
        final testDate = DateTime(2024, 3, 15, 10, 30);
        final metadata = await metadataService.createMetadata();

        // Verify timestamps are consistent with each other
        expect(metadata.createdAt, equals(metadata.updatedAt));
        expect(metadata.dateFrom, equals(metadata.createdAt));
        expect(metadata.dateTo, equals(metadata.createdAt));
        // Verify the timestamp is a reasonable date (not epoch or null)
        expect(metadata.createdAt.isAfter(testDate), isTrue);
      });

      test('creates metadata with custom dateFrom and dateTo', () async {
        final dateFrom = DateTime(2024, 1, 15, 10, 30);
        final dateTo = DateTime(2024, 1, 15, 11, 30);

        final metadata = await metadataService.createMetadata(
          dateFrom: dateFrom,
          dateTo: dateTo,
        );

        expect(metadata.dateFrom, equals(dateFrom));
        expect(metadata.dateTo, equals(dateTo));
      });

      test(
        'creates metadata with dateFrom only (dateTo defaults to now)',
        () async {
          final dateFrom = DateTime(2024, 1, 15, 10, 30);

          final metadata = await metadataService.createMetadata(
            dateFrom: dateFrom,
          );

          expect(metadata.dateFrom, equals(dateFrom));
          // dateTo should be after the provided dateFrom (set to now by the service)
          expect(metadata.dateTo.isAfter(dateFrom), isTrue);
        },
      );

      test(
        'an explicit id is the entry id and the one its reservation names',
        () async {
          final metadata = await metadataService.createMetadata(
            uuidV5Input: 'payload-hash-input',
            id: 'caller-chosen-id',
          );

          // The explicit id wins over the payload-derived one, and it is the
          // id the reservation names: settlement after a crash looks the
          // written entry up by this name. Naming the uuidV5 id instead let
          // settlement burn a counter whose entry was on disk.
          expect(metadata.id, 'caller-chosen-id');
          verify(
            () => mockVectorClockService.getNextVectorClock(
              payload: (
                id: 'caller-chosen-id',
                type: SyncSequencePayloadType.journalEntity,
              ),
            ),
          ).called(1);
        },
      );

      test('creates metadata with UUID v5 when uuidV5Input provided', () async {
        const input = 'health-data-unique-id';

        final metadata1 = await metadataService.createMetadata(
          uuidV5Input: input,
        );
        final metadata2 = await metadataService.createMetadata(
          uuidV5Input: input,
        );

        expect(metadata1.id, equals(metadata2.id));
      });

      test(
        'creates metadata with UUID v1 when uuidV5Input not provided',
        () async {
          final metadata1 = await metadataService.createMetadata();
          final metadata2 = await metadataService.createMetadata();

          expect(metadata1.id, isNot(metadata2.id));
        },
      );

      test('creates metadata with all optional parameters', () async {
        final dateFrom = DateTime(2024, 6, 1, 9);
        final dateTo = DateTime(2024, 6, 1, 10);
        const labelIds = ['label1', 'label2'];
        const categoryId = 'category-123';

        final metadata = await metadataService.createMetadata(
          dateFrom: dateFrom,
          dateTo: dateTo,
          uuidV5Input: 'unique-input',
          private: true,
          labelIds: labelIds,
          categoryId: categoryId,
          starred: true,
          flag: EntryFlag.import,
        );

        expect(metadata.dateFrom, equals(dateFrom));
        expect(metadata.dateTo, equals(dateTo));
        expect(metadata.private, isTrue);
        expect(metadata.labelIds, equals(labelIds));
        expect(metadata.categoryId, equals(categoryId));
        expect(metadata.starred, isTrue);
        expect(metadata.flag, equals(EntryFlag.import));
      });

      test('creates metadata with timezone and utcOffset', () async {
        final metadata = await metadataService.createMetadata();

        expect(metadata.timezone, isNotNull);
        expect(metadata.utcOffset, isNotNull);
        expect(
          metadata.utcOffset,
          equals(metadata.createdAt.timeZoneOffset.inMinutes),
        );
      });

      test('reads the ambient clock, so a test or a trace can set the '
          'instant and the zone it stamps', () async {
        final at = DateTime(2024, 3, 15, 10, 30);
        final metadata = await withClock(
          Clock.fixed(at),
          metadataService.createMetadata,
        );

        expect(metadata.createdAt, at);
        expect(metadata.updatedAt, at);
        expect(metadata.dateFrom, at);
        expect(metadata.utcOffset, at.timeZoneOffset.inMinutes);
        expect(metadata.timezone, at.timeZoneName);
      });

      test(
        'creates metadata with null optional parameters by default',
        () async {
          final metadata = await metadataService.createMetadata();

          expect(metadata.private, isNull);
          expect(metadata.labelIds, isNull);
          expect(metadata.categoryId, isNull);
          expect(metadata.starred, isNull);
          expect(metadata.flag, isNull);
          expect(metadata.deletedAt, isNull);
        },
      );

      test('creates metadata with starred=false explicitly', () async {
        final metadata = await metadataService.createMetadata(starred: false);

        expect(metadata.starred, isFalse);
      });

      test('creates metadata with private=false explicitly', () async {
        final metadata = await metadataService.createMetadata(private: false);

        expect(metadata.private, isFalse);
      });
    });

    group('updateMetadata', () {
      late Metadata originalMetadata;

      setUp(() {
        originalMetadata = Metadata(
          id: 'original-id',
          createdAt: DateTime(2024, 1, 1, 10),
          updatedAt: DateTime(2024, 1, 1, 10),
          dateFrom: DateTime(2024, 1, 1, 9),
          dateTo: DateTime(2024, 1, 1, 10),
          categoryId: 'original-category',
          labelIds: ['label1', 'label2'],
          vectorClock: const VectorClock({'old-host': 5}),
        );
      });

      test('updates vectorClock using service', () async {
        const newVectorClock = VectorClock({'test-host': 10, 'old-host': 5});
        when(
          () => mockVectorClockService.getNextVectorClock(
            previous: any(named: 'previous'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => newVectorClock);

        final updated = await metadataService.updateMetadata(originalMetadata);

        expect(updated.vectorClock, equals(newVectorClock));
        verify(
          () => mockVectorClockService.getNextVectorClock(
            previous: originalMetadata.vectorClock,
            payload: (
              id: 'original-id',
              type: SyncSequencePayloadType.journalEntity,
            ),
          ),
        ).called(1);
      });

      test('updates updatedAt to current time', () async {
        final updated = await metadataService.updateMetadata(originalMetadata);

        // updatedAt should be after the original createdAt
        expect(
          updated.updatedAt.isAfter(originalMetadata.createdAt),
          isTrue,
        );
        // updatedAt should differ from the original updatedAt
        expect(
          updated.updatedAt.isAfter(originalMetadata.updatedAt),
          isTrue,
        );
      });

      test('preserves original id', () async {
        final updated = await metadataService.updateMetadata(originalMetadata);

        expect(updated.id, equals(originalMetadata.id));
      });

      group('an edit is stamped after what it edits', () {
        final now = DateTime(2024, 1, 15, 12);
        final offset = now.timeZoneOffset.inMinutes;

        Future<Metadata> editAt(Metadata previous) => withClock(
          Clock.fixed(now),
          () => metadataService.updateMetadata(previous),
        );

        test('just after the previous stamp, when this clock is behind the '
            'device that wrote it', () async {
          // Written by a peer in this zone whose clock runs ten minutes ahead.
          final ahead = originalMetadata.copyWith(
            updatedAt: DateTime(2024, 1, 15, 12, 10),
            utcOffset: offset,
          );

          final updated = await editAt(ahead);

          expect(
            updated.updatedAt.isAtSameMomentAs(
              ahead.updatedAt.add(const Duration(microseconds: 1)),
            ),
            isTrue,
          );
        });

        test('with the offset of the stamp it writes, so a clamp across the '
            'end of daylight saving still names a later instant', () async {
          tz_data.initializeTimeZones();
          final berlin = tz.getLocation('Europe/Berlin');
          // 00:55Z is 02:55 summer time; at 01:00Z Berlin falls back.
          final beforeFallBack = tz.TZDateTime.from(
            DateTime.utc(2026, 10, 25, 0, 55),
            berlin,
          );
          // Written by a peer at 01:05Z: 02:05 winter time, offset +01:00.
          final previous = originalMetadata.copyWith(
            updatedAt: DateTime(2026, 10, 25, 2, 5),
            utcOffset: 60,
          );

          final updated = await withClock(
            Clock.fixed(beforeFallBack),
            () => metadataService.updateMetadata(previous),
          );

          expect(updated.utcOffset, 60);
          expect(
            editInstant(
              updated.updatedAt,
              updated.utcOffset,
            ).isAfter(DateTime.utc(2026, 10, 25, 1, 5)),
            isTrue,
          );
        });

        test('at now, when the previous stamp only looks later: written in a '
            'zone ahead, its components name an earlier instant', () async {
          // 14:00 on a clock three hours ahead is 11:00 here.
          final fromEast = originalMetadata.copyWith(
            updatedAt: DateTime(2024, 1, 15, 14),
            utcOffset: offset + 180,
          );

          final updated = await editAt(fromEast);

          expect(updated.updatedAt, now);
        });
      });

      test('preserves original createdAt', () async {
        final updated = await metadataService.updateMetadata(originalMetadata);

        expect(updated.createdAt, equals(originalMetadata.createdAt));
      });

      test("stamps this device's offset and zone beside the new updatedAt, "
          "replacing the creation's", () async {
        // Created by a device nine hours ahead of UTC; updated here. The
        // offset describes the stamp beside it: kept from creation, a
        // check-in touched from another zone named an instant hours off on
        // every device (ADR 0114).
        final created = originalMetadata.copyWith(
          utcOffset: 540,
          timezone: 'Asia/Tokyo',
        );
        // Mid-winter, so on a host with DST the fixed clock's zone name
        // differs from the wall clock's for half the year, and reading the
        // zone off the wall clock would show.
        final at = DateTime(2024, 1, 15, 12);

        final updated = await withClock(
          Clock.fixed(at),
          () => metadataService.updateMetadata(created),
        );

        expect(updated.updatedAt, at);
        expect(updated.utcOffset, at.timeZoneOffset.inMinutes);
        // The zone, too, is read off the ambient clock the test holds, not
        // off the wall clock.
        expect(updated.timezone, at.timeZoneName);
      });

      test('preserves original values when not specified', () async {
        final updated = await metadataService.updateMetadata(originalMetadata);

        expect(updated.dateFrom, equals(originalMetadata.dateFrom));
        expect(updated.dateTo, equals(originalMetadata.dateTo));
        expect(updated.categoryId, equals(originalMetadata.categoryId));
        expect(updated.labelIds, equals(originalMetadata.labelIds));
      });

      test('updates dateFrom when specified', () async {
        final newDateFrom = DateTime(2024, 2, 1, 8);

        final updated = await metadataService.updateMetadata(
          originalMetadata,
          dateFrom: newDateFrom,
        );

        expect(updated.dateFrom, equals(newDateFrom));
        expect(updated.dateTo, equals(originalMetadata.dateTo));
      });

      test('updates dateTo when specified', () async {
        final newDateTo = DateTime(2024, 2, 1, 11);

        final updated = await metadataService.updateMetadata(
          originalMetadata,
          dateTo: newDateTo,
        );

        expect(updated.dateTo, equals(newDateTo));
        expect(updated.dateFrom, equals(originalMetadata.dateFrom));
      });

      test('updates categoryId when specified', () async {
        const newCategoryId = 'new-category';

        final updated = await metadataService.updateMetadata(
          originalMetadata,
          categoryId: newCategoryId,
        );

        expect(updated.categoryId, equals(newCategoryId));
      });

      test('clears categoryId when clearCategoryId is true', () async {
        final updated = await metadataService.updateMetadata(
          originalMetadata,
          clearCategoryId: true,
        );

        expect(updated.categoryId, isNull);
      });

      test('clearCategoryId takes precedence over categoryId', () async {
        final updated = await metadataService.updateMetadata(
          originalMetadata,
          categoryId: 'should-be-ignored',
          clearCategoryId: true,
        );

        expect(updated.categoryId, isNull);
      });

      test('updates labelIds when specified', () async {
        const newLabelIds = ['new-label1', 'new-label2'];

        final updated = await metadataService.updateMetadata(
          originalMetadata,
          labelIds: newLabelIds,
        );

        expect(updated.labelIds, equals(newLabelIds));
      });

      test('clears labelIds when clearLabelIds is true', () async {
        final updated = await metadataService.updateMetadata(
          originalMetadata,
          clearLabelIds: true,
        );

        expect(updated.labelIds, isNull);
      });

      test('clearLabelIds takes precedence over labelIds', () async {
        final updated = await metadataService.updateMetadata(
          originalMetadata,
          labelIds: ['should-be-ignored'],
          clearLabelIds: true,
        );

        expect(updated.labelIds, isNull);
      });

      test('sets deletedAt when specified', () async {
        final deletedAt = DateTime(2024, 3);

        final updated = await metadataService.updateMetadata(
          originalMetadata,
          deletedAt: deletedAt,
        );

        expect(updated.deletedAt, equals(deletedAt));
      });

      test('preserves existing deletedAt when not specified', () async {
        final metadataWithDeletedAt = originalMetadata.copyWith(
          deletedAt: DateTime(2024, 2, 15),
        );

        final updated = await metadataService.updateMetadata(
          metadataWithDeletedAt,
        );

        expect(updated.deletedAt, equals(metadataWithDeletedAt.deletedAt));
      });

      test('updates multiple fields at once', () async {
        final newDateFrom = DateTime(2024, 2, 1, 8);
        final newDateTo = DateTime(2024, 2, 1, 9);
        const newCategoryId = 'new-category';
        const newLabelIds = ['new-label'];
        final deletedAt = DateTime(2024, 3);

        final updated = await metadataService.updateMetadata(
          originalMetadata,
          dateFrom: newDateFrom,
          dateTo: newDateTo,
          categoryId: newCategoryId,
          labelIds: newLabelIds,
          deletedAt: deletedAt,
        );

        expect(updated.dateFrom, equals(newDateFrom));
        expect(updated.dateTo, equals(newDateTo));
        expect(updated.categoryId, equals(newCategoryId));
        expect(updated.labelIds, equals(newLabelIds));
        expect(updated.deletedAt, equals(deletedAt));
      });

      glados.Glados(
        glados.any.metadataUpdateScenario,
        glados.ExploreConfig(numRuns: 160),
      ).test(
        'matches generated field precedence and preservation semantics',
        (
          scenario,
        ) async {
          const newVectorClock = VectorClock({'generated-host': 99});
          when(
            () => mockVectorClockService.getNextVectorClock(
              previous: any(named: 'previous'),
              payload: any(named: 'payload'),
            ),
          ).thenAnswer((_) async => newVectorClock);

          final original = originalMetadata.copyWith(
            deletedAt: scenario.originalDeletedAt,
          );
          final updated = await metadataService.updateMetadata(
            original,
            dateFrom: scenario.dateFrom,
            dateTo: scenario.dateTo,
            categoryId: scenario.categoryId,
            clearCategoryId: scenario.clearCategoryId,
            deletedAt: scenario.deletedAt,
            labelIds: scenario.labelIds,
            clearLabelIds: scenario.clearLabelIds,
          );

          expect(updated.id, original.id, reason: '$scenario');
          expect(updated.createdAt, original.createdAt, reason: '$scenario');
          expect(updated.dateFrom, scenario.expectedDateFrom(original));
          expect(updated.dateTo, scenario.expectedDateTo(original));
          expect(updated.categoryId, scenario.expectedCategoryId(original));
          expect(updated.labelIds, scenario.expectedLabelIds(original));
          expect(updated.deletedAt, scenario.expectedDeletedAt(original));
          expect(updated.vectorClock, newVectorClock);
        },
        tags: 'glados',
      );
    });
  });

  group('MetadataService integration with real VectorClockService', () {
    late MetadataService metadataService;
    late VectorClockService vectorClockService;
    late SettingsDb settingsDb;

    setUp(() async {
      await getIt.reset();
      settingsDb = SettingsDb(inMemoryDatabase: true);
      getIt.registerSingleton<SettingsDb>(settingsDb);

      vectorClockService = buildVectorClockService();
      // Await initialization to complete instead of using arbitrary delay
      await vectorClockService.initialized;

      metadataService = MetadataService(
        vectorClockService: vectorClockService,
      );
    });

    tearDown(() async {
      await settingsDb.close();
      await getIt.reset();
    });

    test('creates metadata with incrementing vector clocks', () async {
      final host = await vectorClockService.getHost();

      final meta1 = await metadataService.createMetadata();
      final meta2 = await metadataService.createMetadata();
      final meta3 = await metadataService.createMetadata();

      // Each metadata should have an incrementing counter for our host
      expect(meta1.vectorClock?.vclock[host], isNotNull);
      expect(meta2.vectorClock?.vclock[host], isNotNull);
      expect(meta3.vectorClock?.vclock[host], isNotNull);

      final counter1 = meta1.vectorClock!.vclock[host]!;
      final counter2 = meta2.vectorClock!.vclock[host]!;
      final counter3 = meta3.vectorClock!.vclock[host]!;

      expect(counter2, equals(counter1 + 1));
      expect(counter3, equals(counter2 + 1));
    });

    test('updateMetadata merges vector clocks', () async {
      final host = await vectorClockService.getHost();

      final original = await metadataService.createMetadata();
      final updated = await metadataService.updateMetadata(original);

      // Updated should have higher counter for our host
      final originalCounter = original.vectorClock!.vclock[host]!;
      final updatedCounter = updated.vectorClock!.vclock[host]!;

      expect(updatedCounter, greaterThan(originalCounter));
    });
  });
}
