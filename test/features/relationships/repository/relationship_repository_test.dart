import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../database/test_utils.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';

void main() {
  final testDate = DateTime(2026, 8, 13, 10, 30);

  late MockJournalDb mockDb;
  late MockJournalRepository mockJournalRepository;
  late MockPersistenceLogic mockPersistence;
  late MockAgentRepository mockAgentRepository;
  late RelationshipRepository repository;

  Metadata meta(String id, {DateTime? deletedAt, bool? private}) => Metadata(
    id: id,
    createdAt: testDate,
    updatedAt: testDate,
    dateFrom: testDate,
    dateTo: testDate,
    categoryId: 'cat-1',
    deletedAt: deletedAt,
    private: private,
  );

  RelationshipData relationshipData({String title = 'Anna Example'}) =>
      RelationshipData(
        title: title,
        status: RelationshipStatus.active(
          id: 'status-1',
          createdAt: testDate,
          utcOffset: 60,
        ),
      );

  RelationshipEntry relationshipEntry({
    String id = 'rel-001',
    DateTime? deletedAt,
    bool? private,
  }) => RelationshipEntry(
    meta: meta(id, deletedAt: deletedAt, private: private),
    data: relationshipData(),
  );

  CheckInEntry checkInEntry(String id) => CheckInEntry(
    meta: meta(id),
    data: const CheckInData(
      relationshipId: 'rel-001',
      interactionType: CheckInInteractionType.call,
    ),
  );

  Task taskEntry(String id, {DateTime? dateFrom, DateTime? deletedAt}) {
    final date = dateFrom ?? testDate;
    return JournalEntity.task(
      meta: Metadata(
        id: id,
        createdAt: date,
        updatedAt: date,
        dateFrom: date,
        dateTo: date,
        deletedAt: deletedAt,
      ),
      data: TaskData(
        status: TaskStatus.open(
          id: 'ts-$id',
          createdAt: date,
          utcOffset: 0,
        ),
        dateFrom: date,
        dateTo: date,
        statusHistory: const [],
        title: 'Task $id',
      ),
    ) as Task;
  }

  setUpAll(registerAllFallbackValues);

  setUp(() {
    mockDb = MockJournalDb();
    mockJournalRepository = MockJournalRepository();
    mockPersistence = MockPersistenceLogic();
    mockAgentRepository = MockAgentRepository();
    getIt.registerSingleton<DomainLogger>(MockDomainLogger());
    repository = RelationshipRepository(
      journalDb: mockDb,
      journalRepository: mockJournalRepository,
      persistenceLogic: mockPersistence,
      agentRepository: mockAgentRepository,
    );
    // This device holds no agent, and deleted none, unless a test says so:
    // a mark lands past the decisions it holds.
    when(
      () => mockAgentRepository.getEntity(any()),
    ).thenAnswer((_) async => null);
    when(
      () => mockAgentRepository.deletedAgentAt(any()),
    ).thenAnswer((_) async => null);

    // Private entries are hidden unless a test opts in — the main-side
    // default the private-gate tests assume.
    when(() => mockDb.getConfigFlag(any())).thenAnswer((_) async => false);
    // No check-in holds entries unless a test says so.
    when(() => mockDb.linksFromIds(any())).thenReturn(MockSelectable([]));
    // Nothing is on a person's timeline unless a test says so (ADR 0138).
    when(
      () => mockDb.typedLinksForTaskIds(any(), types: any(named: 'types')),
    ).thenAnswer((_) async => []);
    when(
      () => mockDb.journalEntitiesByIdsUnorderedAllPrivate(any()),
    ).thenReturn(MockSelectable([]));
    // No person is stored unless a test says so: an update reads the stored
    // one to own `importantSince`.
    when(() => mockDb.journalEntityById(any())).thenAnswer((_) async => null);

    when(
      () => mockPersistence.createMetadata(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        categoryId: any(named: 'categoryId'),
        private: any(named: 'private'),
        id: any(named: 'id'),
      ),
    ).thenAnswer(
      (invocation) async => Metadata(
        id: invocation.namedArguments[#id] as String? ?? 'generated-id',
        createdAt: testDate,
        updatedAt: testDate,
        dateFrom: invocation.namedArguments[#dateFrom] as DateTime? ?? testDate,
        dateTo: invocation.namedArguments[#dateTo] as DateTime? ?? testDate,
        categoryId: invocation.namedArguments[#categoryId] as String?,
        private: invocation.namedArguments[#private] as bool?,
      ),
    );
    when(
      () => mockPersistence.updateMetadata(
        any(),
        deletedAt: any(named: 'deletedAt'),
      ),
    ).thenAnswer((invocation) async {
      final original = invocation.positionalArguments.first as Metadata;
      final deletedAt = invocation.namedArguments[#deletedAt] as DateTime?;
      return original.copyWith(
        updatedAt: testDate.add(const Duration(minutes: 1)),
        deletedAt: deletedAt ?? original.deletedAt,
      );
    });
  });

  tearDown(() async {
    await getIt.unregister<DomainLogger>();
  });

  group('createRelationship', () {
    test('persists a RelationshipEntry and returns it', () async {
      when(() => mockPersistence.createDbEntity(any())).thenAnswer(
        (_) async => true,
      );

      final result = await withClock(
        Clock.fixed(testDate),
        () => repository.createRelationship(
          data: relationshipData(),
          entryText: const EntryText(plainText: 'met at university'),
          categoryId: 'cat-1',
        ),
      );

      expect(result, isNotNull);
      expect(result!.data.title, 'Anna Example');
      expect(result.meta.dateFrom, testDate);
      expect(result.entryText?.plainText, 'met at university');

      final captured =
          verify(
                () => mockPersistence.createDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(captured, isA<RelationshipEntry>());
    });

    test('returns null when persistence fails', () async {
      when(() => mockPersistence.createDbEntity(any())).thenAnswer(
        (_) async => false,
      );

      final result = await withClock(
        Clock.fixed(testDate),
        () => repository.createRelationship(data: relationshipData()),
      );

      expect(result, isNull);
    });

    test("creates the person under the caller's id when one is given, so the "
        'import review can colour them by the id they will keep', () async {
      when(() => mockPersistence.createDbEntity(any())).thenAnswer(
        (_) async => true,
      );

      final result = await withClock(
        Clock.fixed(testDate),
        () => repository.createRelationship(
          data: relationshipData(),
          id: 'minted-at-review',
        ),
      );

      expect(result!.meta.id, 'minted-at-review');
      // The id goes into createMetadata, which reserves the vector clock
      // naming it. Swapping it in afterwards left the reservation naming the
      // minted id, so crash recovery burned the person's counter.
      verify(
        () => mockPersistence.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          categoryId: any(named: 'categoryId'),
          private: any(named: 'private'),
          id: 'minted-at-review',
        ),
      ).called(1);
      final stored =
          verify(
                () => mockPersistence.createDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(
        stored.meta.id,
        'minted-at-review',
        reason: 'the id must reach storage, not only the returned entry',
      );
      expect(
        result.meta.dateFrom,
        testDate,
        reason:
            'only the id is overridden; the rest of the metadata is still '
            "the service's",
      );
    });

    test('mints the id as usual when none is given', () async {
      when(() => mockPersistence.createDbEntity(any())).thenAnswer(
        (_) async => true,
      );

      final result = await withClock(
        Clock.fixed(testDate),
        () => repository.createRelationship(data: relationshipData()),
      );

      expect(result!.meta.id, 'generated-id');
    });
  });

  group('createCheckIn', () {
    const checkInData = CheckInData(
      relationshipId: 'rel-001',
      interactionType: CheckInInteractionType.call,
      sentiment: CheckInSentiment.good,
    );

    test(
      'inherits the relationship private flag, so a note about a hidden '
      'person is not persisted as a public row',
      () async {
        when(() => mockDb.journalEntityById('rel-001')).thenAnswer(
          (_) async => relationshipEntry(private: true),
        );
        when(() => mockDb.getConfigFlag(privateFlag)).thenAnswer(
          (_) async => true,
        );
        when(() => mockPersistence.createDbEntity(any())).thenAnswer(
          (_) async => true,
        );
        when(
          () => mockPersistence.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenAnswer((_) async => true);

        final result = await repository.createCheckIn(data: checkInData);

        expect(result, isNotNull);
        expect(result!.meta.private, isTrue);
        verify(
          () => mockPersistence.createMetadata(
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            categoryId: any(named: 'categoryId'),
            private: true,
          ),
        ).called(1);
      },
    );

    test(
      'persists a CheckInEntry and links it with a RelationshipLink',
      () async {
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());
        when(() => mockPersistence.createDbEntity(any())).thenAnswer(
          (_) async => true,
        );
        when(
          () => mockPersistence.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenAnswer((_) async => true);

        final result = await repository.createCheckIn(
          data: checkInData,
          entryText: const EntryText(plainText: 'talked about the interview'),
          dateFrom: testDate,
        );

        expect(result, isNotNull);
        expect(result!.data.sentiment, CheckInSentiment.good);
        // Category is inherited from the relationship.
        expect(result.meta.categoryId, 'cat-1');

        verify(
          () => mockPersistence.createLink(
            fromId: 'rel-001',
            toId: result.id,
            linkType: EntryLinkType.relationship,
          ),
        ).called(1);
      },
    );

    test('returns null when the relationship does not exist', () async {
      when(
        () => mockDb.journalEntityById('rel-001'),
      ).thenAnswer((_) async => null);

      final result = await repository.createCheckIn(data: checkInData);

      expect(result, isNull);
      verifyNever(() => mockPersistence.createDbEntity(any()));
    });

    test('returns null when the relationship is soft-deleted', () async {
      when(() => mockDb.journalEntityById('rel-001')).thenAnswer(
        (_) async => relationshipEntry(deletedAt: testDate),
      );

      final result = await repository.createCheckIn(data: checkInData);

      expect(result, isNull);
      verifyNever(() => mockPersistence.createDbEntity(any()));
    });

    test(
      'still returns the check-in when only the link write fails — the '
      'entity is already persisted, so a retry would duplicate it',
      () async {
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());
        when(() => mockPersistence.createDbEntity(any())).thenAnswer(
          (_) async => true,
        );
        when(
          () => mockPersistence.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenThrow(Exception('link table locked'));

        final result = await repository.createCheckIn(data: checkInData);

        expect(result, isNotNull);
      },
    );

    test('returns null and creates no link when persistence fails', () async {
      when(
        () => mockDb.journalEntityById('rel-001'),
      ).thenAnswer((_) async => relationshipEntry());
      when(() => mockPersistence.createDbEntity(any())).thenAnswer(
        (_) async => false,
      );

      final result = await repository.createCheckIn(data: checkInData);

      expect(result, isNull);
      verifyNever(
        () => mockPersistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      );
    });
  });

  group('updateRelationship', () {
    test(
      'persists the update without emitting a manual notification — '
      'updateDbEntity already emits the entity affectedIds',
      () async {
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (_) async => true,
        );

        final result = await repository.updateRelationship(relationshipEntry());

        expect(result, isTrue);
      },
    );

    test('returns false when the update is rejected', () async {
      when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
        (_) async => false,
      );

      expect(
        await repository.updateRelationship(relationshipEntry()),
        isFalse,
      );
    });

    test('returns false when the update throws and is swallowed', () async {
      when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
        (_) async => null,
      );

      expect(
        await repository.updateRelationship(relationshipEntry()),
        isFalse,
      );
    });
  });

  test("the timeline's last change is the newest write to the person's own "
      'links, a removed one included', () async {
    final removed = DateTime(2026, 8, 16, 18);
    when(
      () => mockDb.linksForEntryIdsBidirectionalIncludingRemoved({'rel-001'}),
    ).thenAnswer(
      (_) async => [
        EntryLink.relationship(
          id: 'l-1',
          fromId: 'rel-001',
          toId: 'photo-1',
          createdAt: testDate,
          updatedAt: removed,
          vectorClock: null,
          deletedAt: removed,
        ),
        EntryLink.basic(
          id: 'l-2',
          fromId: 'rel-001',
          toId: 'avatar-1',
          createdAt: testDate,
          updatedAt: DateTime(2026, 9),
          vectorClock: null,
        ),
      ],
    );

    expect(await repository.getTimelineLinksChangedAt('rel-001'), removed);
  });

  group('the maintenance reads (ADR 0111)', () {
    test('isRelationshipDeleted tells a tombstone — purged too — from a '
        'person that has not arrived', () async {
      when(
        () => mockDb.journalEntityByIdIncludingDeleted('rel-001'),
      ).thenAnswer((_) async => null);
      expect(await repository.isRelationshipDeleted('rel-001'), isFalse);

      when(
        () => mockDb.journalEntityByIdIncludingDeleted('rel-001'),
      ).thenAnswer((_) async => relationshipEntry());
      expect(await repository.isRelationshipDeleted('rel-001'), isFalse);

      when(
        () => mockDb.journalEntityByIdIncludingDeleted('rel-001'),
      ).thenAnswer((_) async => relationshipEntry(deletedAt: testDate));
      expect(await repository.isRelationshipDeleted('rel-001'), isTrue);

      // A purge compacts the person to a bare entry that keeps the deletion.
      when(
        () => mockDb.journalEntityByIdIncludingDeleted('rel-001'),
      ).thenAnswer(
        (_) async => JournalEntity.journalEntry(
          meta: meta('rel-001', deletedAt: testDate),
        ),
      );
      expect(await repository.isRelationshipDeleted('rel-001'), isTrue);
    });

    test('openConflictVersions returns the unresolved person versions '
        'only', () async {
      final concurrent = relationshipEntry().copyWith(
        data: relationshipData(title: 'Anna (other device)'),
      );
      Conflict conflict(JournalEntity version, ConflictStatus status) =>
          Conflict(
            id: 'rel-001',
            versionKey: '${status.index}',
            createdAt: testDate,
            updatedAt: testDate,
            serialized: jsonEncode(version),
            schemaVersion: 1,
            status: status.index,
          );
      when(() => mockDb.conflictsForEntry('rel-001')).thenAnswer(
        (_) async => [
          conflict(concurrent, ConflictStatus.unresolved),
          conflict(relationshipEntry(), ConflictStatus.resolved),
        ],
      );

      final versions = await repository.openConflictVersions('rel-001');

      expect(versions.map((v) => v.data.title), ['Anna (other device)']);
    });

    test('getAllRelationshipsUnfiltered reads the unfiltered list', () async {
      when(
        () => mockDb.getAllRelationships(),
      ).thenAnswer((_) async => [relationshipEntry()]);
      expect(
        (await repository.getAllRelationshipsUnfiltered()).single.id,
        'rel-001',
      );
    });
  });

  group('importantSince is owned by the repository (ADR 0111)', () {
    final markedAt = DateTime(2026, 8, 1, 9);
    final later = testDate.add(const Duration(days: 3));

    RelationshipEntry person({required bool important, DateTime? since}) =>
        relationshipEntry().copyWith(
          data: relationshipData().copyWith(
            important: important,
            importantSince: since,
          ),
        );

    Future<RelationshipData> updateOver({
      required RelationshipEntry? stored,
      required RelationshipEntry update,
    }) async {
      when(
        () => mockDb.journalEntityById('rel-001'),
      ).thenAnswer((_) async => stored);
      when(
        () => mockPersistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);
      await withClock(
        Clock.fixed(later),
        () => repository.updateRelationship(update),
      );
      final written =
          verify(
                () => mockPersistence.updateDbEntity(captureAny()),
              ).captured.single
              as RelationshipEntry;
      return written.data;
    }

    test('switching important on stamps the moment it was asked for', () async {
      final data = await updateOver(
        stored: person(important: false),
        update: person(important: true),
      );
      expect(data.importantSince, later);
    });

    test('switching it on again after an unmark stamps the new ask', () async {
      final data = await updateOver(
        stored: person(important: false, since: markedAt),
        update: person(important: true, since: markedAt),
      );
      expect(data.importantSince, later);
    });

    test(
      'an edit of an important person keeps the stored stamp, whatever the '
      'caller carried — a stale form must not move the last ask',
      () async {
        final data = await updateOver(
          stored: person(important: true, since: markedAt),
          update: person(important: true, since: DateTime(2020)),
        );
        expect(data.importantSince, markedAt);
      },
    );

    test('switching important off keeps the stamp of the last ask', () async {
      final data = await updateOver(
        stored: person(important: true, since: markedAt),
        update: person(important: false),
      );
      expect(data.important, isFalse);
      expect(data.importantSince, markedAt);
    });

    test('a person created important is stamped at creation', () async {
      when(
        () => mockPersistence.createDbEntity(any()),
      ).thenAnswer((_) async => true);
      final created = await withClock(
        Clock.fixed(later),
        () => repository.createRelationship(
          data: relationshipData().copyWith(important: true),
        ),
      );
      expect(created!.data.importantSince, later);
    });

    test(
      'a person created unimportant carries no stamp, even one the caller '
      'passed',
      () async {
        when(
          () => mockPersistence.createDbEntity(any()),
        ).thenAnswer((_) async => true);
        final created = await repository.createRelationship(
          data: relationshipData().copyWith(importantSince: markedAt),
        );
        expect(created!.data.importantSince, isNull);
      },
    );

    group('the mark lands past every decision this device holds', () {
      final agentId = relationshipAgentIdFor('rel-001');
      final ahead = later.add(const Duration(minutes: 10));
      const tick = Duration(microseconds: 1);

      test(
        "a stop a peer's clock put ahead of this one, which the user has "
        'seen and is overruling, lands before the new mark — stamped at the '
        'clock, the mark would read as older and the agent would stay stopped',
        () async {
          when(() => mockAgentRepository.getEntity(agentId)).thenAnswer(
            (_) async => makeTestIdentity(
              id: agentId,
              agentId: agentId,
              updatedAt: testDate,
            ).copyWith(userStoppedAt: ahead),
          );
          final data = await updateOver(
            stored: person(important: false),
            update: person(important: true),
          );
          expect(data.importantSince, ahead.add(tick));
        },
      );

      test("this device's deletion of the agent, too", () async {
        when(
          () => mockAgentRepository.deletedAgentAt(agentId),
        ).thenAnswer((_) async => ahead);
        final data = await updateOver(
          stored: person(important: false),
          update: person(important: true),
        );
        expect(data.importantSince, ahead.add(tick));
      });

      test(
        'decisions the clock has passed leave the mark at the clock',
        () async {
          when(() => mockAgentRepository.getEntity(agentId)).thenAnswer(
            (_) async => makeTestIdentity(
              id: agentId,
              agentId: agentId,
              updatedAt: testDate,
            ).copyWith(userStoppedAt: markedAt, userResumedAt: markedAt),
          );
          when(
            () => mockAgentRepository.deletedAgentAt(agentId),
          ).thenAnswer((_) async => markedAt);
          final data = await updateOver(
            stored: person(important: false),
            update: person(important: true),
          );
          expect(data.importantSince, later);
        },
      );

      test(
        'an edit that does not switch important on reads no agent',
        () async {
          await updateOver(
            stored: person(important: true, since: markedAt),
            update: person(important: true, since: markedAt),
          );
          await updateOver(
            stored: person(important: true, since: markedAt),
            update: person(important: false),
          );
          verifyNever(() => mockAgentRepository.getEntity(any()));
          verifyNever(() => mockAgentRepository.deletedAgentAt(any()));
        },
      );

      test(
        'a person created important under an id whose agent this device '
        'holds stopped is stamped past that stop',
        () async {
          when(() => mockAgentRepository.getEntity(agentId)).thenAnswer(
            (_) async => makeTestIdentity(
              id: agentId,
              agentId: agentId,
              updatedAt: testDate,
            ).copyWith(userStoppedAt: ahead),
          );
          when(
            () => mockPersistence.createDbEntity(any()),
          ).thenAnswer((_) async => true);
          final created = await withClock(
            Clock.fixed(later),
            () => repository.createRelationship(
              data: relationshipData().copyWith(important: true),
              id: 'rel-001',
            ),
          );
          expect(created!.data.importantSince, ahead.add(tick));
        },
      );
    });
  });

  group('image framing is clamped on the way to storage', () {
    /// Both write paths funnel through here so the assertion is about what
    /// was persisted, not about what the caller passed.
    RelationshipData persistedData(VerificationResult write) =>
        (write.captured.single as RelationshipEntry).data;

    test(
      'updateRelationship clamps a crop that came out of a bad gesture',
      () async {
        when(
          () => mockPersistence.updateDbEntity(any()),
        ).thenAnswer((_) async => true);

        await repository.updateRelationship(
          relationshipEntry().copyWith(
            data: relationshipData().copyWith(
              avatarImageId: 'img-1',
              avatarCrop: const AvatarCrop(x: -0.4, y: 1.9, scale: 12),
              bannerImageId: 'img-2',
              bannerCropX: -3,
            ),
          ),
        );

        final data = persistedData(
          verify(() => mockPersistence.updateDbEntity(captureAny())),
        );
        expect(data.avatarCrop, const AvatarCrop(x: 0, y: 1, scale: 4));
        expect(data.bannerCropX, 0);
        expect(
          data.avatarImageId,
          'img-1',
          reason: 'clamping the framing must not disturb the ids',
        );
        expect(data.bannerImageId, 'img-2');
      },
    );

    test('createRelationship clamps too, so an import cannot seed a framing '
        'the crop surface could never produce', () async {
      when(
        () => mockPersistence.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer((_) async => meta('rel-new'));
      when(
        () => mockPersistence.createDbEntity(any()),
      ).thenAnswer((_) async => true);

      await repository.createRelationship(
        data: relationshipData().copyWith(
          avatarCrop: const AvatarCrop(x: 5, y: -5, scale: 0.1),
        ),
      );

      final data = persistedData(
        verify(() => mockPersistence.createDbEntity(captureAny())),
      );
      // scale is spelled out even though 1 is the default: the point of the
      // assertion is that the out-of-range 0.1 was clamped up to it.
      expect(data.avatarCrop, const AvatarCrop(x: 1, y: 0, scale: 1));
    });

    test('a person with no images is written unchanged', () async {
      when(
        () => mockPersistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      final entry = relationshipEntry();
      await repository.updateRelationship(entry);

      final data = persistedData(
        verify(() => mockPersistence.updateDbEntity(captureAny())),
      );
      expect(data, entry.data);
    });
  });

  group('deleteRelationship', () {
    test('returns false when the relationship does not exist', () async {
      when(
        () => mockDb.journalEntityById('rel-404'),
      ).thenAnswer((_) async => null);

      expect(await repository.deleteRelationship('rel-404'), isFalse);
      verifyNever(() => mockPersistence.updateDbEntity(any()));
    });

    test('soft-deletes the relationship and cascades to check-ins', () async {
      when(
        () => mockDb.journalEntityById('rel-001'),
      ).thenAnswer((_) async => relationshipEntry());
      when(() => mockDb.getAllCheckInsForRelationship('rel-001')).thenAnswer(
        (_) async => [checkInEntry('check-1'), checkInEntry('check-2')],
      );
      when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
        (_) async => true,
      );

      final result = await repository.deleteRelationship('rel-001');

      expect(result, isTrue);

      final deleted = verify(
        () => mockPersistence.updateDbEntity(captureAny()),
      ).captured.cast<JournalEntity>();
      expect(deleted, hasLength(3));
      expect(
        deleted.map((entity) => entity.id).toSet(),
        {'check-1', 'check-2', 'rel-001'},
      );
      for (final entity in deleted) {
        expect(
          entity.meta.deletedAt,
          isNotNull,
          reason: '${entity.id} must be soft-deleted',
        );
      }

      // The tombstones' own affectedIds carry the relationship id and
      // RELATIONSHIP/CHECK_IN, so no manual notification is needed — the
      // repository takes no notification dependency at all.
    });

    test(
      'deletes a PRIVATE person while private entries are hidden — the '
      'display preference must not scope a deletion, or the generic journal '
      'delete path would answer "gone" and leave them alive and syncing',
      () async {
        when(() => mockDb.journalEntityById('rel-secret')).thenAnswer(
          (_) async => relationshipEntry(id: 'rel-secret', private: true),
        );
        when(
          () => mockDb.getAllCheckInsForRelationship('rel-secret'),
        ).thenAnswer((_) async => [checkInEntry('check-1')]);
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (_) async => true,
        );

        expect(await repository.deleteRelationship('rel-secret'), isTrue);

        final deleted = verify(
          () => mockPersistence.updateDbEntity(captureAny()),
        ).captured.cast<JournalEntity>();
        expect(deleted.map((entity) => entity.id).toSet(), {
          'rel-secret',
          'check-1',
        });
        // `getConfigFlag` is the gate that used to swallow this delete.
        verifyNever(() => mockDb.getConfigFlag(any()));
      },
    );

    test(
      'returns false and skips the cascade when the relationship tombstone '
      'is rejected',
      () async {
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());
        when(() => mockDb.getAllCheckInsForRelationship('rel-001')).thenAnswer(
          (_) async => [checkInEntry('check-1')],
        );
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (_) async => false,
        );

        expect(await repository.deleteRelationship('rel-001'), isFalse);

        // Only the relationship was attempted — reporting success here would
        // navigate the caller away from a person who is still there.
        final attempted = verify(
          () => mockPersistence.updateDbEntity(captureAny()),
        ).captured.cast<JournalEntity>();
        expect(attempted.map((entity) => entity.id), ['rel-001']);
      },
    );

    test(
      'returns false when the relationship tombstone throws and is swallowed',
      () async {
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());
        when(
          () => mockDb.getAllCheckInsForRelationship('rel-001'),
        ).thenAnswer((_) async => []);
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (_) async => null,
        );

        expect(await repository.deleteRelationship('rel-001'), isFalse);
      },
    );

    test(
      'still reports success when only a check-in tombstone is rejected — '
      'the person is already unreachable',
      () async {
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());
        when(() => mockDb.getAllCheckInsForRelationship('rel-001')).thenAnswer(
          (_) async => [checkInEntry('check-1')],
        );
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (invocation) async =>
              (invocation.positionalArguments.first as JournalEntity).id ==
              'rel-001',
        );

        final mockLogger = getIt<DomainLogger>() as MockDomainLogger;
        when(
          () => mockLogger.error(
            any(),
            any(),
            message: any(named: 'message'),
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        ).thenReturn(null);

        expect(await repository.deleteRelationship('rel-001'), isTrue);
        verify(() => mockPersistence.updateDbEntity(any())).called(2);
        verify(
          () => mockLogger.error(
            LogDomain.persistence,
            any(),
            message: 'orphaned check-in left behind by relationship cascade',
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'deleteRelationship',
          ),
        ).called(1);
      },
    );

    test(
      'cascades to private check-ins the display filter hides — a deletion '
      'must not be scoped by "Show private entries"',
      () async {
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());
        // Exactly what the two queries answer with private entries hidden:
        // the display query sees nothing, the cascade query sees the row.
        when(
          () => mockDb.getCheckInsForRelationship('rel-001'),
        ).thenAnswer((_) async => []);
        when(() => mockDb.getAllCheckInsForRelationship('rel-001')).thenAnswer(
          (_) async => [checkInEntry('private-check-1')],
        );
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (_) async => true,
        );

        expect(await repository.deleteRelationship('rel-001'), isTrue);

        final deleted = verify(
          () => mockPersistence.updateDbEntity(captureAny()),
        ).captured.cast<JournalEntity>();
        expect(
          deleted.map((entity) => entity.id).toSet(),
          {'rel-001', 'private-check-1'},
          reason:
              'a private check-in left live would keep syncing the deleted '
              "person's data with no relationship left to reach it from",
        );
        verifyNever(() => mockDb.getCheckInsForRelationship(any()));
      },
    );
  });

  group('getAllCheckInsForRelationship', () {
    test("delegates to the unfiltered query — the agent's cadence must not "
        'depend on the private-display preference', () async {
      when(
        () => mockDb.getAllCheckInsForRelationship('rel-001'),
      ).thenAnswer((_) async => [checkInEntry('check-1')]);
      final checkIns = await repository.getAllCheckInsForRelationship(
        'rel-001',
      );
      expect(checkIns.single.meta.id, 'check-1');
      verifyNever(() => mockDb.getCheckInsForRelationship(any()));
    });
  });

  group('getRelationshipById', () {
    test('returns the relationship when the id resolves to one', () async {
      when(
        () => mockDb.journalEntityById('rel-001'),
      ).thenAnswer((_) async => relationshipEntry());

      final result = await repository.getRelationshipById('rel-001');

      expect(result, isNotNull);
      expect(result!.data.title, 'Anna Example');
    });

    test('returns null when the id resolves to another type', () async {
      when(() => mockDb.journalEntityById('task-1')).thenAnswer(
        (_) async => JournalEntity.task(
          meta: meta('task-1'),
          data: TaskData(
            status: TaskStatus.open(
              id: 'ts-1',
              createdAt: testDate,
              utcOffset: 0,
            ),
            dateFrom: testDate,
            dateTo: testDate,
            statusHistory: const [],
            title: 'not a relationship',
          ),
        ),
      );

      expect(await repository.getRelationshipById('task-1'), isNull);
    });

    test(
      'hides a private relationship while private entries are hidden — a '
      'direct /people/<id> route must not leak past the list filter',
      () async {
        when(() => mockDb.journalEntityById('rel-secret')).thenAnswer(
          (_) async => relationshipEntry(id: 'rel-secret', private: true),
        );

        expect(await repository.getRelationshipById('rel-secret'), isNull);
        verify(() => mockDb.getConfigFlag(privateFlag)).called(1);
      },
    );

    test('returns a private relationship once private mode is on', () async {
      when(() => mockDb.journalEntityById('rel-secret')).thenAnswer(
        (_) async => relationshipEntry(id: 'rel-secret', private: true),
      );
      when(() => mockDb.getConfigFlag(privateFlag)).thenAnswer(
        (_) async => true,
      );

      final result = await repository.getRelationshipById('rel-secret');

      expect(result, isNotNull);
      expect(result!.id, 'rel-secret');
    });

    test(
      'does not consult the private flag for a public relationship',
      () async {
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());

        expect(await repository.getRelationshipById('rel-001'), isNotNull);
        verifyNever(() => mockDb.getConfigFlag(any()));
      },
    );
  });

  group('getRelationshipByIdUnfiltered', () {
    test(
      'returns a private relationship even while private entries are '
      'hidden — the runtime must not derive a different register per '
      'device display preference',
      () async {
        when(() => mockDb.journalEntityById('rel-secret')).thenAnswer(
          (_) async => relationshipEntry(id: 'rel-secret', private: true),
        );

        final result = await repository.getRelationshipByIdUnfiltered(
          'rel-secret',
        );

        expect(result, isNotNull);
        expect(result!.id, 'rel-secret');
        verifyNever(() => mockDb.getConfigFlag(any()));
      },
    );

    test('still returns null for an id that is not a relationship', () async {
      when(() => mockDb.journalEntityById('task-1')).thenAnswer(
        (_) async => JournalEntity.task(
          meta: meta('task-1'),
          data: TaskData(
            status: TaskStatus.open(
              id: 'ts-1',
              createdAt: testDate,
              utcOffset: 0,
            ),
            dateFrom: testDate,
            dateTo: testDate,
            statusHistory: const [],
            title: 'not a relationship',
          ),
        ),
      );

      expect(
        await repository.getRelationshipByIdUnfiltered('task-1'),
        isNull,
      );
    });
  });

  group('getRelationshipsByRecency', () {
    RelationshipEntry trackedSince(String id, DateTime dateFrom) =>
        RelationshipEntry(
          meta: Metadata(
            id: id,
            createdAt: dateFrom,
            updatedAt: dateFrom,
            dateFrom: dateFrom,
            dateTo: dateFrom,
          ),
          data: relationshipData(),
        );

    setUp(() {
      when(
        () => mockDb.typedLinksForTaskIds(any(), types: any(named: 'types')),
      ).thenAnswer((_) async => []);
    });

    // ADR 0200: an event with the person that took place is contact, so it
    // orders the list and dates their last contact as a check-in would.
    test('counts an event that took place as the last contact, read in bulk '
        'from the links, and no event called off or on someone else', () async {
      final anna = trackedSince('anna', DateTime(2026, 8, 1, 9));
      final ben = trackedSince('ben', DateTime(2026, 8, 5));
      when(() => mockDb.getRelationships())
          .thenAnswer((_) async => [anna, ben]);
      when(() => mockDb.latestCheckIns()).thenAnswer(
        (_) async => {
          'anna': CheckInEntry(
            meta: meta('check-anna').copyWith(
              dateFrom: DateTime(2026, 8, 12),
              dateTo: DateTime(2026, 8, 12),
            ),
            data: const CheckInData(
              relationshipId: 'anna',
              interactionType: CheckInInteractionType.call,
            ),
          ),
        },
      );
      EntryLink link(String from, String to) => EntryLink.relationship(
        id: '$from=>$to',
        fromId: from,
        toId: to,
        createdAt: DateTime(2026, 8),
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      );
      JournalEvent event(String id, DateTime at, EventStatus status) =>
          JournalEvent(
            meta: meta(id).copyWith(dateFrom: at, dateTo: at),
            data: EventData(title: id, stars: 0, status: status),
          );
      final dinner = event(
        'dinner',
        DateTime(2026, 8, 14, 19),
        EventStatus.completed,
      );
      final skipped = event(
        'skipped',
        DateTime(2026, 8, 15),
        EventStatus.cancelled,
      );
      when(
        () => mockDb.typedLinksForTaskIds(
          {'anna', 'ben'},
          types: {'RelationshipLink'},
        ),
      ).thenAnswer(
        (_) async => [
          link('ben', 'dinner'),
          link('anna', 'skipped'),
          // A link into a person is not one of theirs.
          link('dinner', 'anna'),
        ],
      );
      when(
        () => mockDb.getLiveEntitiesOfTypesByIds(
          {'dinner', 'skipped'},
          types: {'JournalEvent'},
        ),
      ).thenAnswer((_) async => [dinner, skipped]);

      final items = await withClock(
        Clock.fixed(DateTime(2026, 8, 20)),
        repository.getRelationshipsByRecency,
      );

      expect(items.map((item) => item.relationship.id), ['ben', 'anna']);
      expect(items.first.lastMeeting, dinner);
      expect(items.first.lastContactIsMeeting, isTrue);
      expect(items.first.lastContactAt, DateTime(2026, 8, 14, 19));
      expect(items.last.lastMeeting, isNull);
      expect(items.last.lastContactAt, DateTime(2026, 8, 12));
    });

    test(
      'orders by last check-in, falling back to tracking start',
      () async {
        // Tracking starts: anna (oldest) < ben < cara (newest).
        final anna = trackedSince('anna', DateTime(2026, 8, 1, 9));
        final ben = trackedSince('ben', DateTime(2026, 8, 5));
        final cara = trackedSince('cara', DateTime(2026, 8, 10));
        when(
          () => mockDb.getRelationships(),
        ).thenAnswer((_) async => [cara, ben, anna]);
        // Anna was checked in on yesterday — she outranks everyone; Ben's
        // last check-in predates Cara's tracking start.
        CheckInEntry latest(String relationshipId, DateTime at) => CheckInEntry(
          meta: meta(
            'check-$relationshipId',
          ).copyWith(dateFrom: at, dateTo: at),
          data: CheckInData(
            relationshipId: relationshipId,
            interactionType: CheckInInteractionType.videoCall,
          ),
        );
        when(() => mockDb.latestCheckIns()).thenAnswer(
          (_) async => {
            'anna': latest('anna', DateTime(2026, 8, 12)),
            'ben': latest('ben', DateTime(2026, 8, 7)),
          },
        );

        final items = await repository.getRelationshipsByRecency();

        expect(
          items.map((item) => item.relationship.id),
          ['anna', 'cara', 'ben'],
        );
        expect(items.first.lastContactAt, DateTime(2026, 8, 12));
        // The whole check-in rides along, so the list can say what the last
        // contact was, not only when.
        expect(
          items.first.lastCheckIn?.data.interactionType,
          CheckInInteractionType.videoCall,
        );
        // Cara has no check-in: recency is her tracking start.
        expect(items[1].lastContactAt, isNull);
        expect(items[1].lastCheckIn, isNull);
      },
    );
  });

  group('updateCheckIn', () {
    test(
      'bumps metadata, persists, and keeps the edited interaction time',
      () async {
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (_) async => true,
        );
        final editedTime = DateTime(2026, 8, 9, 18);
        final edited = checkInEntry('check-1').copyWith(
          meta: meta('check-1').copyWith(
            dateFrom: editedTime,
            dateTo: editedTime,
          ),
        );

        expect(await repository.updateCheckIn(edited), isTrue);

        final persisted =
            verify(
                  () => mockPersistence.updateDbEntity(captureAny()),
                ).captured.single
                as CheckInEntry;
        expect(persisted.meta.dateFrom, editedTime);
        expect(persisted.meta.dateTo, editedTime);
        // updateMetadata ran: the clock-bump stub advances updatedAt.
        expect(persisted.meta.updatedAt, isNot(edited.meta.updatedAt));
      },
    );

    test('returns false when persistence fails', () async {
      when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
        (_) async => false,
      );

      expect(await repository.updateCheckIn(checkInEntry('check-1')), isFalse);
    });
  });

  group('deleteCheckIn', () {
    test('soft-deletes a live check-in', () async {
      when(
        () => mockDb.journalEntityById('check-1'),
      ).thenAnswer((_) async => checkInEntry('check-1'));
      when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
        (_) async => true,
      );

      expect(await repository.deleteCheckIn('check-1'), isTrue);

      final persisted =
          verify(
                () => mockPersistence.updateDbEntity(captureAny()),
              ).captured.single
              as CheckInEntry;
      expect(persisted.meta.deletedAt, isNotNull);
    });

    test(
      'returns false for a missing id, a foreign type, or a tombstone',
      () async {
        when(
          () => mockDb.journalEntityById('check-404'),
        ).thenAnswer((_) async => null);
        when(
          () => mockDb.journalEntityById('rel-001'),
        ).thenAnswer((_) async => relationshipEntry());
        final tombstone = checkInEntry('check-gone').copyWith(
          meta: meta('check-gone', deletedAt: testDate),
        );
        when(
          () => mockDb.journalEntityById('check-gone'),
        ).thenAnswer((_) async => tombstone);

        expect(await repository.deleteCheckIn('check-404'), isFalse);
        expect(await repository.deleteCheckIn('rel-001'), isFalse);
        expect(await repository.deleteCheckIn('check-gone'), isFalse);
        verifyNever(() => mockPersistence.updateDbEntity(any()));
      },
    );

    test('returns false when the tombstone write is rejected', () async {
      when(
        () => mockDb.journalEntityById('check-1'),
      ).thenAnswer((_) async => checkInEntry('check-1'));
      when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
        (_) async => false,
      );

      expect(await repository.deleteCheckIn('check-1'), isFalse);
    });

    test('returns false when the tombstone throws and is swallowed', () async {
      when(
        () => mockDb.journalEntityById('check-1'),
      ).thenAnswer((_) async => checkInEntry('check-1'));
      when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
        (_) async => null,
      );

      expect(await repository.deleteCheckIn('check-1'), isFalse);
    });
  });

  group('getLinkedTasks', () {
    EntryLink relationshipLink(
      String id, {
      required String fromId,
      required String toId,
      DateTime? deletedAt,
      bool? hidden,
    }) => EntryLink.relationship(
      id: id,
      fromId: fromId,
      toId: toId,
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
      deletedAt: deletedAt,
      hidden: hidden,
    );

    test(
      'resolves both link directions, dedupes and orders newest task first',
      () async {
        final older = taskEntry('task-older', dateFrom: DateTime(2026, 8, 2));
        final newer = taskEntry('task-newer', dateFrom: DateTime(2026, 8, 9));
        when(
          () => mockDb.typedLinksForTaskIds(
            {'rel-001'},
            types: {'RelationshipLink'},
          ),
        ).thenAnswer(
          (_) async => [
            relationshipLink('l1', fromId: 'rel-001', toId: 'task-older'),
            // The reverse direction repeats `task-older`; it must not double up.
            relationshipLink('l2', fromId: 'task-older', toId: 'rel-001'),
            relationshipLink('l3', fromId: 'task-newer', toId: 'rel-001'),
          ],
        );
        when(
          () => mockDb.getLiveTasksByIds({'task-older', 'task-newer'}),
        ).thenAnswer((_) async => [older, newer]);

        final tasks = await repository.getLinkedTasks('rel-001');

        expect(tasks.map((task) => task.id), ['task-newer', 'task-older']);
      },
    );

    test('excludes link tombstones and hidden links', () async {
      when(
        () => mockDb.typedLinksForTaskIds(
          {'rel-001'},
          types: {'RelationshipLink'},
        ),
      ).thenAnswer(
        (_) async => [
          relationshipLink('l1', fromId: 'rel-001', toId: 'task-live'),
          relationshipLink(
            'l2',
            fromId: 'rel-001',
            toId: 'task-unlinked',
            deletedAt: testDate,
          ),
          relationshipLink(
            'l3',
            fromId: 'rel-001',
            toId: 'task-hidden',
            hidden: true,
          ),
        ],
      );
      when(() => mockDb.getLiveTasksByIds({'task-live'})).thenAnswer(
        (_) async => [taskEntry('task-live', dateFrom: testDate)],
      );

      final tasks = await repository.getLinkedTasks('rel-001');

      expect(tasks.map((task) => task.id), ['task-live']);
      // Nothing but the live endpoint is ever looked up.
      verify(() => mockDb.getLiveTasksByIds({'task-live'})).called(1);
    });

    test(
      'scopes the link query to RelationshipLink, so a task reachable only '
      'through another link type never renders an unlink that would fail',
      () async {
        when(
          () => mockDb.typedLinksForTaskIds(
            {'rel-001'},
            types: {'RelationshipLink'},
          ),
        ).thenAnswer((_) async => []);

        expect(await repository.getLinkedTasks('rel-001'), isEmpty);
        // No entity lookup at all when there is nothing linked.
        verifyNever(() => mockDb.getLiveTasksByIds(any()));
      },
    );
  });

  group('linkTask', () {
    test('writes a RelationshipLink from relationship to task', () async {
      when(
        () => mockPersistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => true);

      final result = await repository.linkTask(
        relationshipId: 'rel-001',
        taskId: 'task-1',
      );

      expect(result, isTrue);
      verify(
        () => mockPersistence.createLink(
          fromId: 'rel-001',
          toId: 'task-1',
          linkType: EntryLinkType.relationship,
        ),
      ).called(1);
    });
  });

  group('unlinkTask', () {
    EntryLink link(
      String id,
      String fromId,
      String toId, {
      DateTime? deletedAt,
    }) => EntryLink.relationship(
      id: id,
      fromId: fromId,
      toId: toId,
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
      deletedAt: deletedAt,
    );

    test('writes synced tombstones for links in either direction', () async {
      when(
        () => mockDb.typedLinksForTaskIds(
          {'rel-001', 'task-1'},
          types: {'RelationshipLink'},
        ),
      ).thenAnswer(
        (_) async => [
          link('forward', 'rel-001', 'task-1'),
          link('reverse', 'task-1', 'rel-001'),
        ],
      );
      when(() => mockJournalRepository.updateLink(any())).thenAnswer(
        (_) async => true,
      );

      expect(
        await repository.unlinkTask(
          relationshipId: 'rel-001',
          taskId: 'task-1',
        ),
        isTrue,
      );

      final tombstones = verify(
        () => mockJournalRepository.updateLink(captureAny()),
      ).captured.cast<EntryLink>();
      expect(tombstones.map((item) => item.id), ['forward', 'reverse']);
      expect(tombstones.every((item) => item.deletedAt != null), isTrue);
      expect(tombstones.every((item) => item.hidden == true), isTrue);
    });

    test(
      'returns false without writing when no live matching link exists',
      () async {
        when(
          () => mockDb.typedLinksForTaskIds(
            {'rel-001', 'task-1'},
            types: {'RelationshipLink'},
          ),
        ).thenAnswer(
          (_) async => [
            link('other', 'rel-001', 'task-2'),
            link('gone', 'rel-001', 'task-1', deletedAt: testDate),
          ],
        );

        expect(
          await repository.unlinkTask(
            relationshipId: 'rel-001',
            taskId: 'task-1',
          ),
          isFalse,
        );
        verifyNever(() => mockJournalRepository.updateLink(any()));
      },
    );

    test('attempts every tombstone and reports a rejected write', () async {
      when(
        () => mockDb.typedLinksForTaskIds(
          {'rel-001', 'task-1'},
          types: {'RelationshipLink'},
        ),
      ).thenAnswer(
        (_) async => [
          link('forward', 'rel-001', 'task-1'),
          link('reverse', 'task-1', 'rel-001'),
        ],
      );
      when(() => mockJournalRepository.updateLink(any())).thenAnswer(
        (invocation) async =>
            (invocation.positionalArguments.first as EntryLink).id == 'reverse',
      );

      expect(
        await repository.unlinkTask(
          relationshipId: 'rel-001',
          taskId: 'task-1',
        ),
        isFalse,
      );
      verify(() => mockJournalRepository.updateLink(any())).called(2);
    });
  });

  group('relationshipRepositoryProvider', () {
    test('wires the repository from the registered singletons', () async {
      getIt
        ..registerSingleton<JournalDb>(mockDb)
        ..registerSingleton<PersistenceLogic>(mockPersistence);
      addTearDown(() async {
        await getIt.unregister<JournalDb>();
        await getIt.unregister<PersistenceLogic>();
      });

      final container = ProviderContainer(
        overrides: withServiceOverrides([
          agentRepositoryProvider.overrideWithValue(mockAgentRepository),
        ]),
      );
      addTearDown(container.dispose);

      final wired = container.read(relationshipRepositoryProvider);

      // Reaching the injected JournalDb proves the wiring, not just that a
      // repository object came back.
      when(
        () => mockDb.journalEntityById('rel-001'),
      ).thenAnswer((_) async => relationshipEntry());
      expect((await wired.getRelationshipById('rel-001'))?.id, 'rel-001');
    });
  });

  group('check-in entries on a real database', () {
    late JournalDb db;
    late RelationshipRepository real;
    late Directory documents;
    final at = DateTime(2026, 8, 14, 20);

    Metadata entryMeta(
      String id,
      DateTime dateFrom, {
      bool private = false,
      DateTime? deletedAt,
    }) => Metadata(
      id: id,
      createdAt: dateFrom,
      updatedAt: dateFrom,
      dateFrom: dateFrom,
      dateTo: dateFrom,
      private: private,
      deletedAt: deletedAt,
    );

    Future<void> link(
      String from,
      String to, {
      bool hidden = false,
      DateTime? addedAt,
    }) => db.upsertEntryLink(
      EntryLink.basic(
        id: '$from->$to',
        fromId: from,
        toId: to,
        createdAt: addedAt ?? at,
        updatedAt: addedAt ?? at,
        vectorClock: null,
        hidden: hidden,
      ),
    );

    setUpAll(() => db = JournalDb(inMemoryDatabase: true));
    tearDownAll(() => db.close());

    setUp(() async {
      documents = Directory.systemTemp.createTempSync('check_in_entries_');
      final notifications = MockUpdateNotifications();
      when(
        () => notifications.updateStream,
      ).thenAnswer((_) => const Stream.empty());
      getIt
        ..registerSingleton<UpdateNotifications>(notifications)
        ..registerSingleton<Directory>(documents);
      await clearAllTables(db);
      await initConfigFlags(db, inMemoryDatabase: true);
      real = RelationshipRepository(
        journalDb: db,
        journalRepository: mockJournalRepository,
        persistenceLogic: mockPersistence,
        agentRepository: mockAgentRepository,
      );

      await db.updateJournalEntity(checkInEntry('c-1'));
      await db.updateJournalEntity(checkInEntry('c-2'));
      final comment = JournalEntity.journalEntry(
        meta: entryMeta('comment', at.add(const Duration(minutes: 2))),
        entryText: const EntryText(plainText: 'Send krill.'),
      );
      final take = testAudioEntry.copyWith(
        meta: entryMeta('take', at.add(const Duration(minutes: 1))),
      );
      final privatePhoto = testImageEntry.copyWith(
        meta: entryMeta(
          'photo',
          at.add(const Duration(minutes: 3)),
          private: true,
        ),
      );
      final gone = JournalEntity.journalEntry(
        meta: entryMeta('gone', at, deletedAt: at),
      );
      final hiddenNote = JournalEntity.journalEntry(
        meta: entryMeta('hidden', at),
      );
      for (final entity in [comment, take, privatePhoto, gone, hiddenNote]) {
        await db.updateJournalEntity(entity);
      }
      await db.updateJournalEntity(taskEntry('task', dateFrom: at));
      // Added in this order, whatever the entries' own dates say.
      for (final (index, child) in [
        'take',
        'comment',
        'photo',
        'gone',
        'task',
      ].indexed) {
        await link('c-1', child, addedAt: at.add(Duration(minutes: index)));
      }
      await link('c-1', 'hidden', hidden: true);
      await link('c-2', 'comment');
    });

    tearDown(() {
      getIt
        ..unregister<UpdateNotifications>()
        ..unregister<Directory>();
      documents.deleteSync(recursive: true);
    });

    // The agent reads this: private entries included (display preference
    // must not change its context), deleted ones, hidden links and anything
    // that is not a comment, recording or photo left out.
    test("groups each check-in's entries, oldest first, unfiltered", () async {
      final entries = await real.getAllEntriesForCheckIns({'c-1', 'c-2', 'x'});

      expect(
        {
          for (final e in entries.entries)
            e.key: [for (final x in e.value) x.id],
        },
        {
          'c-1': ['take', 'comment', 'photo'],
          'c-2': ['comment'],
          'x': <String>[],
        },
      );
    });

    // ADR 0062 Decision 2: a photo's description is its image analysis —
    // written by the skill path as a response of its own, linked from the
    // photo, which the photo's own text never contains.
    test("a photo's description is its newest image analysis, summary "
        'first', () async {
      JournalEntity analysis(
        String id,
        DateTime when, {
        String response = '',
        String? tldr,
        AiResponseType type = AiResponseType.imageAnalysis,
        DateTime? deletedAt,
      }) => JournalEntity.aiResponse(
        meta: entryMeta(id, when, deletedAt: deletedAt),
        data: AiResponseData(
          model: 'm',
          systemMessage: '',
          prompt: '',
          thoughts: '',
          response: response,
          tldr: tldr,
          type: type,
        ),
      );
      final bare = testImageEntry.copyWith(meta: entryMeta('bare', at));
      final other = testImageEntry.copyWith(meta: entryMeta('other', at));
      for (final entity in [
        bare,
        other,
        analysis('old', at, response: 'Pip on the ice.'),
        analysis(
          'new',
          at.add(const Duration(hours: 1)),
          response: 'A long analysis of the launch pad.',
          tldr: 'Pip at the launch pad.',
        ),
        analysis(
          'deleted',
          at.add(const Duration(hours: 2)),
          response: 'Deleted.',
          deletedAt: at,
        ),
        analysis(
          'summary',
          at.add(const Duration(hours: 3)),
          response: 'Not a photo description.',
          type: AiResponseType.audioSummary,
        ),
        analysis('unlinked', at.add(const Duration(hours: 4)), response: 'x'),
        analysis('only-body', at, response: '  Frida waves.  '),
      ]) {
        await db.updateJournalEntity(entity);
      }
      for (final target in ['old', 'new', 'deleted', 'summary']) {
        await link('photo', target);
      }
      await link('other', 'only-body');
      await db.upsertEntryLink(
        EntryLink.basic(
          id: 'photo->unlinked',
          fromId: 'photo',
          toId: 'unlinked',
          createdAt: at,
          updatedAt: at,
          vectorClock: null,
          deletedAt: at,
        ),
      );

      expect(
        await real.getImageDescriptions({'photo', 'other', 'bare'}),
        {'photo': 'Pip at the launch pad.', 'other': 'Frida waves.'},
      );
      expect(await real.getImageDescriptions(const {}), isEmpty);
    });

    // ADR 0037: deleting leaves nothing about the person behind — but an
    // entry that also belongs to something else is not the check-in's to
    // delete.
    test('deleting a check-in tombstones the entries it alone holds', () async {
      await db.updateJournalEntity(taskEntry('task-2', dateFrom: at));
      await link('task-2', 'photo');
      when(
        () => mockPersistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      expect(await real.deleteCheckIn('c-1'), isTrue);

      final tombstoned = verify(
        () => mockPersistence.updateDbEntity(captureAny()),
      ).captured.cast<JournalEntity>();
      expect(
        tombstoned.map((e) => (e.id, e.meta.deletedAt != null)).toSet(),
        {('c-1', true), ('take', true)},
        reason:
            'the comment also belongs to c-2 and the photo to a task; the '
            'hidden note is not an entry',
      );
    });

    // CodeRabbit review on #4347: the comment both check-ins held survived
    // the first delete because c-2 still held it — once c-2 is gone, its
    // stale link must not keep the comment from going with c-1.
    test('a link from a check-in deleted earlier does not keep an entry '
        'alive', () async {
      await db.updateJournalEntity(
        checkInEntry('c-2').copyWith(
          meta: checkInEntry('c-2').meta.copyWith(deletedAt: at),
        ),
      );
      when(
        () => mockPersistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      expect(await real.deleteCheckIn('c-1'), isTrue);

      final tombstoned = verify(
        () => mockPersistence.updateDbEntity(captureAny()),
      ).captured.cast<JournalEntity>();
      expect(
        tombstoned.map((e) => e.id).toSet(),
        {'c-1', 'take', 'comment', 'photo'},
      );
    });

    // Codex review on #4347: a photo taken long ago but attached now is a
    // new addition, and sorts as one.
    test(
      'orders entries by when they were added, not by their own date',
      () async {
        final oldPhoto = testImageEntry.copyWith(
          meta: entryMeta('old-photo', at.subtract(const Duration(days: 30))),
        );
        await db.updateJournalEntity(oldPhoto);
        await link(
          'c-1',
          'old-photo',
          addedAt: at.add(const Duration(hours: 1)),
        );

        expect(
          [
            for (final e in (await real.getAllEntriesForCheckIns({
              'c-1',
            }))['c-1']!)
              e.id,
          ],
          ['take', 'comment', 'photo', 'old-photo'],
        );
      },
    );

    group("the person's timeline (ADR 0138)", () {
      Future<void> onTimeline(String to) => db.upsertEntryLink(
        EntryLink.relationship(
          id: 'rel-001=>$to',
          fromId: 'rel-001',
          toId: to,
          createdAt: at,
          updatedAt: at,
          vectorClock: null,
        ),
      );

      setUp(() async {
        await db.updateJournalEntity(relationshipEntry());
        await db.updateJournalEntity(
          JournalEntity.journalEntry(
            meta: entryMeta('note', at),
            entryText: const EntryText(plainText: 'Met at the ice summit.'),
          ),
        );
        await db.updateJournalEntity(
          testImageEntry.copyWith(meta: entryMeta('timeline-photo', at)),
        );
        await db.updateJournalEntity(
          JournalEntity.event(
            meta: entryMeta('meeting', at),
            data: const EventData(
              title: 'Coffee with Pip',
              stars: 0,
              status: EventStatus.planned,
            ),
          ),
        );
        for (final id in ['note', 'timeline-photo', 'meeting', 'task']) {
          await onTimeline(id);
        }
        when(
          () => mockPersistence.updateDbEntity(any()),
        ).thenAnswer((_) async => true);
      });

      Future<Set<String>> tombstonedIds() async => verify(
        () => mockPersistence.updateDbEntity(captureAny()),
      ).captured.cast<JournalEntity>().map((e) => e.id).toSet();

      test('deleting the person deletes the notes and photos on their '
          'timeline, never a meeting or a task', () async {
        expect(await real.deleteRelationship('rel-001'), isTrue);

        final gone = await tombstonedIds();
        expect(gone, containsAll(['rel-001', 'note', 'timeline-photo']));
        expect(gone, isNot(contains('meeting')));
        expect(gone, isNot(contains('task')));
      });

      test(
        'a timeline photo that a live check-in also holds outlives the '
        'person only through that check-in, not through the person',
        () async {
          await link('c-2', 'timeline-photo');

          await real.deleteRelationship('rel-001');

          // c-2 is tombstoned in the same cascade, so it is no live owner.
          expect(await tombstonedIds(), contains('timeline-photo'));
        },
      );

      test('a photo another live entry holds survives the person', () async {
        await db.updateJournalEntity(taskEntry('other-task', dateFrom: at));
        await link('other-task', 'timeline-photo');

        await real.deleteRelationship('rel-001');

        expect(await tombstonedIds(), isNot(contains('timeline-photo')));
      });

      test('deleting a check-in keeps what is still on the timeline of the '
          'live person', () async {
        await link('c-1', 'note');

        expect(await real.deleteCheckIn('c-1'), isTrue);

        final gone = await tombstonedIds();
        expect(gone, containsAll(['c-1', 'take', 'photo']));
        expect(gone, isNot(contains('note')));
      });
    });

    // Codex review on #4347: a dictation is recorded against the person, so
    // its recording is linked from the person as well as the check-in —
    // that is still the check-in's recording, and goes with it.
    for (final byPerson in [false, true]) {
      test('a recording linked from the person too is deleted with the '
          '${byPerson ? 'person' : 'check-in'}', () async {
        await db.updateJournalEntity(relationshipEntry());
        await link('rel-001', 'take');
        when(
          () => mockPersistence.updateDbEntity(any()),
        ).thenAnswer((_) async => true);

        if (byPerson) {
          await real.deleteRelationship('rel-001');
        } else {
          await real.deleteCheckIn('c-1');
        }

        final tombstoned = verify(
          () => mockPersistence.updateDbEntity(captureAny()),
        ).captured.cast<JournalEntity>();
        expect(tombstoned.map((e) => e.id), contains('take'));
      });
    }

    test(
      'a rejected entry tombstone is logged and the cascade goes on',
      () async {
        when(() => mockPersistence.updateDbEntity(any())).thenAnswer(
          (call) async =>
              (call.positionalArguments.first as JournalEntity).id != 'take',
        );

        expect(await real.deleteCheckIn('c-2'), isTrue);
        expect(await real.deleteCheckIn('c-1'), isTrue);

        verify(
          () => getIt<DomainLogger>().error(
            LogDomain.persistence,
            'check-in entry tombstone rejected for take',
            message: any(named: 'message'),
            subDomain: '_softDeleteEntriesOf',
          ),
        ).called(1);
      },
    );

    for (final (showPrivate, expected) in [
      (false, ['take', 'comment']),
      (true, ['take', 'comment', 'photo']),
    ]) {
      test('the display read shows private entries only when they are shown: '
          '$showPrivate', () async {
        await db.upsertConfigFlag(
          ConfigFlag(
            name: privateFlag,
            description: 'Show private entries?',
            status: showPrivate,
          ),
        );

        expect(
          [for (final e in await real.getCheckInEntries('c-1')) e.id],
          expected,
        );
      });
    }
  });

  group('adding to a check-in', () {
    final checkIn = checkInEntry('c-1');

    setUp(() {
      when(
        () => mockDb.journalEntityById('c-1'),
      ).thenAnswer((_) async => checkIn);
      when(
        () => mockPersistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);
    });

    // Every change to what a check-in holds must re-save the check-in: its
    // updatedAt is the agent's "evidence changed" signal.
    void expectTouched() {
      final saved =
          verify(
                () => mockPersistence.updateDbEntity(captureAny()),
              ).captured.single
              as CheckInEntry;
      expect(saved.id, 'c-1');
      expect(saved.meta.updatedAt, testDate.add(const Duration(minutes: 1)));
    }

    // An empty comment is no evidence: the check-in is saved again once
    // its words are written, not when the card appears.
    test('a comment starts as an empty entry of its own, linked from the '
        'check-in, and the check-in does not change yet', () async {
      when(
        () => mockPersistence.createDbEntity(
          any(),
          linkedId: any(named: 'linkedId'),
        ),
      ).thenAnswer((_) async => true);

      final entry = await repository.startCommentOnCheckIn(checkIn);

      expect(entry, isA<JournalEntry>());
      expect(entry!.entryText?.plainText, isEmpty);
      verify(
        () => mockPersistence.createDbEntity(entry, linkedId: 'c-1'),
      ).called(1);
      verifyNever(() => mockPersistence.updateDbEntity(any()));
    });

    // Codex review on #4354: a stray tap on Comment must leave nothing
    // behind — no phantom comment counted or synced.
    group('discardCommentIfBlank', () {
      JournalEntity comment(String text, {bool deleted = false}) =>
          testTextEntry.copyWith(
            entryText: EntryText(plainText: text),
            meta: testTextEntry.meta.copyWith(
              deletedAt: deleted ? testDate : null,
            ),
          );

      setUp(() {
        when(
          () => mockPersistence.updateDbEntity(any()),
        ).thenAnswer((_) async => true);
      });

      test('removes a comment left blank', () async {
        when(
          () => mockDb.journalEntityById('blank'),
        ).thenAnswer((_) async => comment('  '));

        expect(await repository.discardCommentIfBlank('blank'), isTrue);
        final tombstone =
            verify(
                  () => mockPersistence.updateDbEntity(captureAny()),
                ).captured.single
                as JournalEntity;
        expect(tombstone.meta.deletedAt, isNotNull);
      });

      for (final (label, entity) in [
        ('a comment with words', comment('Send krill.')),
        ('one already gone', comment('', deleted: true)),
        ('anything but a comment', testAudioEntry),
        ('nothing at all', null),
      ]) {
        test('leaves $label alone', () async {
          when(
            () => mockDb.journalEntityById('x'),
          ).thenAnswer((_) async => entity);

          expect(await repository.discardCommentIfBlank('x'), isFalse);
          verifyNever(() => mockPersistence.updateDbEntity(any()));
        });
      }
    });

    test('a comment that could not be written is none', () async {
      when(
        () => mockPersistence.createDbEntity(
          any(),
          linkedId: any(named: 'linkedId'),
        ),
      ).thenAnswer((_) async => false);

      expect(await repository.startCommentOnCheckIn(checkIn), isNull);
    });

    test("the composer's recordings are attached by links, and the "
        'check-in changes once', () async {
      when(
        () => mockPersistence.createLink(
          fromId: 'c-1',
          toId: any(named: 'toId'),
        ),
      ).thenAnswer((_) async => true);

      expect(
        await repository.attachEntriesToCheckIn(
          checkInId: 'c-1',
          entryIds: ['take-1', 'take-2'],
        ),
        isTrue,
      );
      verify(
        () => mockPersistence.createLink(fromId: 'c-1', toId: 'take-1'),
      ).called(1);
      verify(
        () => mockPersistence.createLink(fromId: 'c-1', toId: 'take-2'),
      ).called(1);
      expectTouched();
    });

    // The check-in is already saved: one failed link must not cost the
    // others, and whatever did link is still news for the briefing.
    test('a link that fails is logged, the rest still attach, and the '
        'check-in changes', () async {
      when(
        () => mockPersistence.createLink(fromId: 'c-1', toId: 'take-1'),
      ).thenThrow(StateError('database closed'));
      when(
        () => mockPersistence.createLink(fromId: 'c-1', toId: 'take-2'),
      ).thenAnswer((_) async => true);

      expect(
        await repository.attachEntriesToCheckIn(
          checkInId: 'c-1',
          entryIds: ['take-1', 'take-2'],
        ),
        isFalse,
      );
      verify(
        () => getIt<DomainLogger>().error(
          LogDomain.persistence,
          any(),
          message: 'check-in entry link failed for take-1',
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'attachEntriesToCheckIn',
        ),
      ).called(1);
      expectTouched();
    });

    // Codex review on #4350: the check-in and its links are saved; a touch
    // that throws must not reach the composer as a failed save.
    test('a touch that throws after linking is logged, not thrown', () async {
      when(
        () => mockPersistence.createLink(
          fromId: 'c-1',
          toId: any(named: 'toId'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => mockDb.journalEntityById('c-1'),
      ).thenAnswer((_) async => throw StateError('database closed'));

      expect(
        await repository.attachEntriesToCheckIn(
          checkInId: 'c-1',
          entryIds: ['take-1'],
        ),
        isTrue,
      );
      verify(
        () => getIt<DomainLogger>().error(
          LogDomain.persistence,
          any(),
          message: 'check-in touch failed after attaching entries',
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'attachEntriesToCheckIn',
        ),
      ).called(1);
    });

    test('nothing linked changes nothing', () async {
      when(
        () => mockPersistence.createLink(
          fromId: 'c-1',
          toId: any(named: 'toId'),
        ),
      ).thenAnswer((_) async => false);

      expect(
        await repository.attachEntriesToCheckIn(
          checkInId: 'c-1',
          entryIds: ['take-1'],
        ),
        isFalse,
      );
      verifyNever(() => mockPersistence.updateDbEntity(any()));
    });

    // CodeRabbit review on #4347: a synced edit landing between the read
    // and the save rejects the touch; the briefing must still learn of it.
    test(
      'a rejected touch reads the check-in again and retries once',
      () async {
        var saves = 0;
        when(
          () => mockPersistence.updateDbEntity(any()),
        ).thenAnswer((_) async => ++saves > 1);

        expect(await repository.touchCheckIn('c-1'), isTrue);

        verify(() => mockDb.journalEntityById('c-1')).called(2);
        verifyNever(
          () => getIt<DomainLogger>().error(
            any(),
            any(),
            message: any(named: 'message'),
            subDomain: any(named: 'subDomain'),
          ),
        );
      },
    );

    test('a touch rejected twice is logged and reported', () async {
      when(
        () => mockPersistence.updateDbEntity(any()),
      ).thenAnswer((_) async => false);

      expect(await repository.touchCheckIn('c-1'), isFalse);

      verify(() => mockPersistence.updateDbEntity(any())).called(2);
      verify(
        () => getIt<DomainLogger>().error(
          LogDomain.persistence,
          'check-in touch rejected twice for c-1',
          message: any(named: 'message'),
          subDomain: 'touchCheckIn',
        ),
      ).called(1);
    });

    test('a transcript landing on a held recording changes its check-in, and '
        'only live check-ins are touched', () async {
      when(
        () => mockDb.parentLinkedEntityIds('take'),
      ).thenReturn(MockSelectable(['c-1', 'c-1', 'rel-001']));
      when(
        () => mockDb.journalEntityById('rel-001'),
      ).thenAnswer((_) async => relationshipEntry());

      await repository.touchCheckInsHolding('take');

      expectTouched();
    });
  });
}
