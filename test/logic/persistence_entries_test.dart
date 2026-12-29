import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/journal_update_result.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/entry_link_creation.dart';
import 'package:lotti/logic/persistence_entries.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fallbacks.dart';
import '../mocks/mocks.dart';
import '../test_data/test_data.dart';
import '../widget_test_utils.dart';

/// Mirror test for [PersistenceEntries].
///
/// Covers the two collaborator responsibilities that the facade-level test
/// can only exercise end-to-end:
///   * `createXxxEntry` wrappers must forward to the facade's `*Impl` builders
///     (so a mocked facade records the call), and
///   * [PersistenceEntries.createDbEntity] must fire the `addGeolocation`
///     cross-collaborator call only when `shouldAddGeolocation` is true.
void main() {
  late MockPersistenceLogic logic;
  late MockVectorClockService vectorClockService;
  late MockOutboxService outboxService;
  late MockNotificationService notificationService;
  late MockFts5Db fts5Db;
  late PersistenceEntries entries;
  late TestGetItMocks mocks;

  setUp(() async {
    registerAllFallbackValues();
    vectorClockService = MockVectorClockService();
    outboxService = MockOutboxService();
    notificationService = MockNotificationService();
    fts5Db = MockFts5Db();
    mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<VectorClockService>(vectorClockService)
          ..registerSingleton<MetadataService>(MockMetadataService())
          ..registerSingleton<OutboxService>(outboxService)
          ..registerSingleton<NotificationService>(notificationService)
          ..registerSingleton<Fts5Db>(fts5Db);
      },
    );
    logic = MockPersistenceLogic();
    entries = PersistenceEntries(logic, buildPersistenceServices());

    when(
      () => mocks.journalDb.updateJournalEntity(
        any(),
        overwrite: any(named: 'overwrite'),
      ),
    ).thenAnswer((_) async => JournalUpdateResult.applied());
    when(() => mocks.updateNotifications.notify(any())).thenReturn(null);
    when(
      () => vectorClockService.getHost(),
    ).thenAnswer((_) async => 'host');
    when(
      () => outboxService.enqueueMessage(any()),
    ).thenAnswer((_) async {});
    when(notificationService.updateBadge).thenAnswer((_) async {});
    when(() => logic.addGeolocation(any())).thenReturn(null);
  });

  tearDown(tearDownTestGetIt);

  test(
    'createWorkoutEntry forwards to the facade createWorkoutEntryImpl',
    () async {
      final workout = testWorkoutRunning;
      when(() => logic.createWorkoutEntryImpl(workout.data)).thenAnswer(
        (_) async => workout,
      );

      final result = await entries.createWorkoutEntry(workout.data);

      expect(result, same(workout));
      verify(() => logic.createWorkoutEntryImpl(workout.data)).called(1);
    },
  );

  test(
    'createDbEntity fires addGeolocation when shouldAddGeolocation is true',
    () async {
      final saved = await entries.createDbEntity(testTextEntry);

      expect(saved, isTrue);
      verify(() => logic.addGeolocation(testTextEntry.meta.id)).called(1);
    },
  );

  test(
    'createDbEntity reports failure when a requested link write throws',
    () async {
      // The verdict is preserved for *ancillary* post-commit work, not
      // for the link itself: a caller that asked for a link did not get
      // what it asked for, and reporting success would have it navigate
      // to an entity whose link does not exist.
      // The parent has to resolve, or createLink is never reached and the
      // test passes for the wrong reason.
      when(
        () => mocks.journalDb.journalEntityById('parent-id'),
      ).thenAnswer((_) async => testTextEntry);
      when(
        () => mocks.journalDb.upsertEntryLink(any()),
      ).thenThrow(StateError('link'));

      final saved = await entries.createDbEntity(
        testTextEntry,
        linkedId: 'parent-id',
      );

      expect(saved, isNull);
    },
  );

  test('a photo created on a parent says so in every batch that names the '
      'parent', () async {
    when(() => mocks.journalDb.journalEntityById('parent-id')).thenAnswer(
      (_) async => testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(id: 'parent-id'),
      ),
    );
    when(
      () => vectorClockService.getNextVectorClock(
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async => const VectorClock({'host': 1}));
    when(
      () => mocks.journalDb.upsertEntryLink(any()),
    ).thenAnswer((_) async => 1);

    await entries.createDbEntity(testImageEntry, linkedId: 'parent-id');

    final batches = verify(
      () => mocks.updateNotifications.notify(captureAny()),
    ).captured.cast<Set<String>>().where((b) => b.contains('parent-id'));
    // The link's own, and the entry's.
    expect(batches, hasLength(2));
    expect(
      batches,
      everyElement(contains(linkedPhotoNotification('parent-id'))),
    );
  });

  test(
    'createDbEntity keeps the applied verdict when a post-commit side '
    'effect throws',
    () async {
      // The row is already in the database by the time the badge update
      // runs. Reporting failure here told the caller nothing was stored,
      // so it left the persisted entity unlinked and invited a retry
      // straight into a duplicate.
      when(notificationService.updateBadge).thenThrow(StateError('badge'));

      final saved = await entries.createDbEntity(testTextEntry);

      expect(saved, isTrue);
    },
  );

  test(
    'createDbEntity skips addGeolocation when shouldAddGeolocation is false',
    () async {
      await entries.createDbEntity(
        testTextEntry,
        shouldAddGeolocation: false,
      );

      verifyNever(() => logic.addGeolocation(any()));
    },
  );

  test(
    'createLink burns nothing and returns false when the upsert is a no-op',
    () async {
      when(
        () => vectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'host': 1}));
      when(
        () => mocks.journalDb.upsertEntryLink(any()),
      ).thenAnswer((_) async => 0);

      final created = await entries.createLink(fromId: 'a', toId: 'b');

      expect(created, isFalse);
      verifyNever(() => outboxService.enqueueMessage(any()));
    },
  );

  group('createLink linkType -', () {
    setUp(() {
      when(
        () => vectorClockService.getNextVectorClock(
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'host': 1}));
      when(
        () => mocks.journalDb.upsertEntryLink(any()),
      ).thenAnswer((_) async => 1);
    });

    test('defaults to a BasicLink and never queries the cycle guard', () async {
      final created = await entries.createLink(fromId: 'a', toId: 'b');

      expect(created, isTrue);
      verifyNever(
        () => mocks.journalDb.typedLinksForTaskIds(
          any(),
          types: any(named: 'types'),
        ),
      );
      final persisted =
          verify(
                () => mocks.journalDb.upsertEntryLink(captureAny()),
              ).captured.single
              as EntryLink;
      expect(persisted, isA<BasicLink>());
    });

    test(
      'hidden: true persists a hidden link; the default stays visible',
      () async {
        // The demo copier recreates links carried across the demo→real
        // crossing and must be able to preserve a hidden flag the user set.
        await entries.createLink(fromId: 'a', toId: 'b', hidden: true);
        await entries.createLink(fromId: 'a', toId: 'c');

        final persisted = verify(
          () => mocks.journalDb.upsertEntryLink(captureAny()),
        ).captured.cast<EntryLink>();
        expect(persisted[0].hidden, isTrue);
        expect(
          persisted[1].hidden,
          isFalse,
          reason: 'omitting the flag must keep the pre-existing default',
        );
      },
    );

    test(
      'a non-blocks linkType skips the cycle guard and persists that variant',
      () async {
        final created = await entries.createLink(
          fromId: 'a',
          toId: 'b',
          linkType: EntryLinkType.followsUp,
        );

        expect(created, isTrue);
        verifyNever(
          () => mocks.journalDb.typedLinksForTaskIds(
            any(),
            types: any(named: 'types'),
          ),
        );
        final persisted =
            verify(
                  () => mocks.journalDb.upsertEntryLink(captureAny()),
                ).captured.single
                as EntryLink;
        expect(persisted, isA<FollowsUpLink>());
      },
    );

    test(
      'rejects a direct self-block without querying the database',
      () async {
        final created = await entries.createLink(
          fromId: 'same',
          toId: 'same',
          linkType: EntryLinkType.blocks,
        );

        expect(created, isFalse);
        verifyNever(
          () => mocks.journalDb.typedLinksForTaskIds(
            any(),
            types: any(named: 'types'),
          ),
        );
        verifyNever(() => mocks.journalDb.upsertEntryLink(any()));
      },
    );

    test(
      'creates a BlocksLink when no existing chain closes a cycle',
      () async {
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            any(),
            types: any(named: 'types'),
          ),
        ).thenAnswer((_) async => <EntryLink>[]);

        final created = await entries.createLink(
          fromId: 'a',
          toId: 'b',
          linkType: EntryLinkType.blocks,
        );

        expect(created, isTrue);
        final persisted =
            verify(
                  () => mocks.journalDb.upsertEntryLink(captureAny()),
                ).captured.single
                as EntryLink;
        expect(persisted, isA<BlocksLink>());
      },
    );

    test(
      'rejects a blocks edge that would immediately close a 1-hop cycle',
      () async {
        // b already blocks a, so creating a-blocks-b would close the loop.
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'b'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer(
          (_) async => [
            EntryLink.blocks(
              id: 'existing',
              fromId: 'b',
              toId: 'a',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
          ],
        );

        final created = await entries.createLink(
          fromId: 'a',
          toId: 'b',
          linkType: EntryLinkType.blocks,
        );

        expect(created, isFalse);
        verifyNever(() => mocks.journalDb.upsertEntryLink(any()));
      },
    );

    test(
      'checks the cycle again inside the write: a link stored after the '
      'first check refuses the new one (ADR 0106)',
      () async {
        // The first check finds nothing; by the write, another writer on
        // this device -- the user or the agent's link tool -- has stored
        // b -> a.
        var reads = 0;
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'b'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer(
          (_) async => [
            if (++reads > 1)
              EntryLink.blocks(
                id: 'raced-in',
                fromId: 'b',
                toId: 'a',
                createdAt: DateTime(2024),
                updatedAt: DateTime(2024),
                vectorClock: null,
              ),
          ],
        );

        final created = await entries.createLink(
          fromId: 'a',
          toId: 'b',
          linkType: EntryLinkType.blocks,
        );

        expect(created, isFalse);
        expect(reads, 2);
        verifyNever(() => mocks.journalDb.upsertEntryLink(any()));
        verifyNever(() => outboxService.enqueueMessage(any()));
      },
    );

    test(
      'rejects a blocks edge that would close a transitive 2-hop cycle',
      () async {
        // b blocks c, and c already blocks a, so a-blocks-b would close the
        // loop two hops out.
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'b'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer(
          (_) async => [
            EntryLink.blocks(
              id: 'hop-1',
              fromId: 'b',
              toId: 'c',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
          ],
        );
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'c'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer(
          (_) async => [
            EntryLink.blocks(
              id: 'hop-2',
              fromId: 'c',
              toId: 'a',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
          ],
        );

        final created = await entries.createLink(
          fromId: 'a',
          toId: 'b',
          linkType: EntryLinkType.blocks,
        );

        expect(created, isFalse);
        verifyNever(() => mocks.journalDb.upsertEntryLink(any()));
      },
    );

    test(
      'ignores an inbound link where the frontier task is only the target, '
      'not the source of the blocks edge',
      () async {
        // 'x' blocks 'b' -- 'b' is the target here, not the source, so the
        // outward-only traversal from 'b' must skip it rather than treating
        // 'x' as something 'b' blocks.
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'b'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer(
          (_) async => [
            EntryLink.blocks(
              id: 'irrelevant-inbound',
              fromId: 'x',
              toId: 'b',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
          ],
        );

        final created = await entries.createLink(
          fromId: 'a',
          toId: 'b',
          linkType: EntryLinkType.blocks,
        );

        expect(created, isTrue);
      },
    );

    test(
      'deduplicates a target reached from two frontier nodes in the same '
      'hop instead of re-querying it twice',
      () async {
        // b blocks both c and d; c and d both block e -- e must be queried
        // once per traversal as the next frontier, not once per node.
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'b'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer(
          (_) async => [
            EntryLink.blocks(
              id: 'b-blocks-c',
              fromId: 'b',
              toId: 'c',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
            EntryLink.blocks(
              id: 'b-blocks-d',
              fromId: 'b',
              toId: 'd',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
          ],
        );
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'c', 'd'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer(
          (_) async => [
            EntryLink.blocks(
              id: 'c-blocks-e',
              fromId: 'c',
              toId: 'e',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
            EntryLink.blocks(
              id: 'd-blocks-e',
              fromId: 'd',
              toId: 'e',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              vectorClock: null,
            ),
          ],
        );
        when(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'e'},
            types: {'BlocksLink'},
          ),
        ).thenAnswer((_) async => <EntryLink>[]);

        final created = await entries.createLink(
          fromId: 'a',
          toId: 'b',
          linkType: EntryLinkType.blocks,
        );

        expect(created, isTrue);
        // Once per traversal -- the pre-check and the check again inside the
        // write's transaction (ADR 0106) -- not once per frontier node.
        verify(
          () => mocks.journalDb.typedLinksForTaskIds(
            {'e'},
            types: {'BlocksLink'},
          ),
        ).called(2);
      },
    );
  });

  group('createLink after a removal -', () {
    // Removed on another device, whose wall clock ran ahead of this one.
    final removed = EntryLink.basic(
      id: 'removed-link',
      fromId: 'a',
      toId: 'b',
      createdAt: DateTime(2024),
      updatedAt: DateTime(2100),
      vectorClock: const VectorClock({'peer': 3}),
      hidden: true,
      deletedAt: DateTime(2100),
    );

    setUp(() {
      when(
        () => vectorClockService.getNextVectorClock(
          previous: any(named: 'previous'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const VectorClock({'peer': 3, 'host': 1}));
      when(
        () => mocks.journalDb.upsertEntryLink(any()),
      ).thenAnswer((_) async => 1);
    });

    test(
      'revives the tombstone as its next version instead of minting a '
      'second link for the same relationship',
      () async {
        when(
          () => mocks.journalDb.linksBetween('a', 'b', type: 'BasicLink'),
        ).thenAnswer((_) async => [removed]);

        expect(await entries.createLink(fromId: 'a', toId: 'b'), isTrue);

        final revived =
            verify(
                  () => mocks.journalDb.upsertEntryLink(captureAny()),
                ).captured.single
                as EntryLink;
        expect(revived.id, 'removed-link');
        expect(revived.deletedAt, isNull);
        expect(revived.hidden, isFalse);
        // Succeeds the tombstone: extends its clock, never stamped earlier.
        expect(revived.updatedAt, DateTime(2100));
        verify(
          () => vectorClockService.getNextVectorClock(
            previous: const VectorClock({'peer': 3}),
            payload: (
              id: 'removed-link',
              type: SyncSequencePayloadType.entryLink,
            ),
          ),
        ).called(1);
        final sent =
            verify(
                  () => outboxService.enqueueMessage(captureAny()),
                ).captured.single
                as SyncEntryLink;
        expect(sent.entryLink, revived);
        expect(sent.status, SyncEntryStatus.update);
      },
    );

    test(
      'a live link of the same type is not written again, and reserves no '
      'clock',
      () async {
        when(
          () => mocks.journalDb.linksBetween('a', 'b', type: 'BasicLink'),
        ).thenAnswer(
          (_) async => [removed.copyWith(deletedAt: null, hidden: false)],
        );

        expect(await entries.createLink(fromId: 'a', toId: 'b'), isFalse);

        verifyNever(() => mocks.journalDb.upsertEntryLink(any()));
        verifyNever(
          () => vectorClockService.getNextVectorClock(
            previous: any(named: 'previous'),
            payload: any(named: 'payload'),
          ),
        );
        verifyNever(() => outboxService.enqueueMessage(any()));
      },
    );

    test(
      'a link never stored here takes the id derived from its triple, so '
      'the same link created on another device is the same link',
      () async {
        expect(
          await entries.createLink(
            fromId: 'a',
            toId: 'b',
            linkType: EntryLinkType.followsUp,
          ),
          isTrue,
        );

        final written =
            verify(
                  () => mocks.journalDb.upsertEntryLink(captureAny()),
                ).captured.single
                as EntryLink;
        expect(
          written.id,
          entryLinkId(fromId: 'a', toId: 'b', type: 'FollowsUpLink'),
        );
        verify(
          () => vectorClockService.getNextVectorClock(
            payload: (id: written.id, type: SyncSequencePayloadType.entryLink),
          ),
        ).called(1);
        final sent =
            verify(
                  () => outboxService.enqueueMessage(captureAny()),
                ).captured.single
                as SyncEntryLink;
        expect(sent.status, SyncEntryStatus.initial);
      },
    );
  });
}
