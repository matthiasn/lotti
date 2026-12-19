import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/state/relationships_providers.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

void main() {
  final testDate = DateTime(2026, 8, 13, 10, 30);

  late MockRelationshipRepository mockRepository;
  late MockPersonTimelineRepository mockTimeline;
  late MockUpdateNotifications mockNotifications;
  late StreamController<Set<String>> updateStreamController;
  late ProviderContainer container;

  Metadata meta(String id) => Metadata(
    id: id,
    createdAt: testDate,
    updatedAt: testDate,
    dateFrom: testDate,
    dateTo: testDate,
  );

  RelationshipEntry relationship(String id, {String title = 'Anna'}) =>
      RelationshipEntry(
        meta: meta(id),
        data: RelationshipData(
          title: title,
          status: RelationshipStatus.active(
            id: 'status-$id',
            createdAt: testDate,
            utcOffset: 0,
          ),
        ),
      );

  RelationshipListItem item(String id, {DateTime? lastCheckInAt}) => (
    relationship: relationship(id),
    lastMeeting: null,
    lastCheckIn: lastCheckInAt == null
        ? null
        : CheckInEntry(
            meta: meta('check-$id').copyWith(
              dateFrom: lastCheckInAt,
              dateTo: lastCheckInAt,
            ),
            data: CheckInData(
              relationshipId: id,
              interactionType: CheckInInteractionType.call,
            ),
          ),
  );

  CheckInEntry checkIn(String id, String relationshipId) => CheckInEntry(
    meta: meta(id),
    data: CheckInData(
      relationshipId: relationshipId,
      interactionType: CheckInInteractionType.call,
    ),
  );

  Task task(String id) => JournalEntity.task(
    meta: meta(id),
    data: TaskData(
      status: TaskStatus.open(
        id: 'ts-$id',
        createdAt: testDate,
        utcOffset: 0,
      ),
      dateFrom: testDate,
      dateTo: testDate,
      statusHistory: const [],
      title: 'Task $id',
    ),
  ) as Task;

  setUp(() {
    mockRepository = MockRelationshipRepository();
    mockTimeline = MockPersonTimelineRepository();
    // Nothing on anyone's timeline unless a test says so.
    when(
      () => mockTimeline.getTimelineEntries(any()),
    ).thenAnswer((_) async => []);
    when(() => mockTimeline.getRecordingSummaries(any())).thenAnswer(
      (_) async =>
          (oneLiners: const <String, String>{}, summaryIds: const <String>{}),
    );
    mockNotifications = MockUpdateNotifications();
    // Synchronous delivery: `add` runs the controllers' listeners (and their
    // `invalidateSelf`) before it returns, so a refetch assertion needs no
    // wait at all — no `Future.delayed`, no dependence on event-loop
    // ordering under the batched test runner.
    updateStreamController = StreamController<Set<String>>.broadcast(
      sync: true,
    );
    when(
      () => mockNotifications.updateStream,
    ).thenAnswer((_) => updateStreamController.stream);
    when(
      () => mockRepository.getLinkedTasks(any()),
    ).thenAnswer((_) async => []);
    when(
      () => mockRepository.getEntriesForCheckIns(any()),
    ).thenAnswer((_) async => const {});
    getIt.registerSingleton<UpdateNotifications>(mockNotifications);
    container = ProviderContainer(
      overrides: withServiceOverrides([
        relationshipRepositoryProvider.overrideWithValue(mockRepository),
        personTimelineRepositoryProvider.overrideWithValue(mockTimeline),
      ]),
    );
  });

  tearDown(() async {
    container.dispose();
    await updateStreamController.close();
    await getIt.unregister<UpdateNotifications>();
  });

  group('relationshipNameProvider', () {
    test("reads the person's name for a row outside the People tab", () async {
      when(
        () => mockRepository.getRelationshipById('rel-1'),
      ).thenAnswer((_) async => relationship('rel-1', title: 'Wanja'));

      expect(
        await container.read(relationshipNameProvider('rel-1').future),
        'Wanja',
      );
    });

    // Codex review on #4373: a row already on screen must follow a rename,
    // and a private person going out of view.
    for (final token in [
      'rel-1',
      privateToggleNotification,
      relationshipEntityUpdateNotification('rel-1'),
    ]) {
      test('re-reads on a "$token" notification', () async {
        when(
          () => mockRepository.getRelationshipById('rel-1'),
        ).thenAnswer((_) async => relationship('rel-1', title: 'Wanja'));
        final subscription = container.listen(
          relationshipNameProvider('rel-1'),
          (_, _) {},
        );
        addTearDown(subscription.close);
        expect(
          await container.read(relationshipNameProvider('rel-1').future),
          'Wanja',
        );

        when(
          () => mockRepository.getRelationshipById('rel-1'),
        ).thenAnswer((_) async => null);
        updateStreamController.add({token});

        expect(
          await container.read(relationshipNameProvider('rel-1').future),
          isNull,
        );
      });
    }

    test('is null for a person who is gone or hidden', () async {
      when(
        () => mockRepository.getRelationshipById('hidden'),
      ).thenAnswer((_) async => null);
      final deleted = relationship('gone');
      when(() => mockRepository.getRelationshipById('gone')).thenAnswer(
        (_) async => deleted.copyWith(
          meta: deleted.meta.copyWith(deletedAt: testDate),
        ),
      );

      expect(
        await container.read(relationshipNameProvider('hidden').future),
        isNull,
      );
      expect(
        await container.read(relationshipNameProvider('gone').future),
        isNull,
      );
    });
  });

  group('relationshipsListControllerProvider', () {
    test('loads relationships from the repository', () async {
      when(() => mockRepository.getRelationshipsByRecency()).thenAnswer(
        (_) async => [item('rel-1', lastCheckInAt: testDate), item('rel-2')],
      );

      final result = await container.read(
        relationshipsListControllerProvider.future,
      );

      expect(result.map((i) => i.relationship.id), ['rel-1', 'rel-2']);
      expect(result.first.lastContactAt, testDate);
      expect(result.last.lastContactAt, isNull);
    });

    test('refetches when a relationship notification arrives', () async {
      var calls = 0;
      when(() => mockRepository.getRelationshipsByRecency()).thenAnswer((
        _,
      ) async {
        calls++;
        return calls == 1 ? [item('rel-1')] : [item('rel-1'), item('rel-2')];
      });

      // Keep the provider alive across the invalidation.
      final subscription = container.listen(
        relationshipsListControllerProvider,
        (_, _) {},
      );

      expect(
        (await container.read(
          relationshipsListControllerProvider.future,
        )).length,
        1,
      );

      updateStreamController.add({relationshipNotification});

      expect(
        (await container.read(
          relationshipsListControllerProvider.future,
        )).length,
        2,
      );
      expect(calls, 2);
      subscription.close();
    });

    test('refetches when a check-in notification arrives', () async {
      var calls = 0;
      when(() => mockRepository.getRelationshipsByRecency()).thenAnswer((
        _,
      ) async {
        calls++;
        return [item('rel-1')];
      });

      final subscription = container.listen(
        relationshipsListControllerProvider,
        (_, _) {},
      );
      await container.read(relationshipsListControllerProvider.future);

      updateStreamController.add({checkInNotification});
      await container.read(relationshipsListControllerProvider.future);

      expect(calls, 2);
      subscription.close();
    });

    test('refetches when the private-entries flag is toggled', () async {
      var calls = 0;
      when(() => mockRepository.getRelationshipsByRecency()).thenAnswer((
        _,
      ) async {
        calls++;
        return calls == 1 ? [item('rel-private'), item('rel-public')] : [];
      });

      final subscription = container.listen(
        relationshipsListControllerProvider,
        (_, _) {},
      );
      expect(
        (await container.read(
          relationshipsListControllerProvider.future,
        )).length,
        2,
      );

      // Hiding private entries changes what the private-filtered read
      // returns, with no relationship or check-in write involved.
      updateStreamController.add({privateToggleNotification});

      expect(
        await container.read(relationshipsListControllerProvider.future),
        isEmpty,
      );
      expect(calls, 2);
      subscription.close();
    });

    // ADR 0200: an event or a person's link to one can move a row's last
    // contact.
    for (final token in [eventNotification, linkNotification]) {
      test('refetches on $token', () async {
        var calls = 0;
        when(() => mockRepository.getRelationshipsByRecency()).thenAnswer((
          _,
        ) async {
          calls++;
          return [item('rel-1')];
        });

        final subscription = container.listen(
          relationshipsListControllerProvider,
          (_, _) {},
        );
        await container.read(relationshipsListControllerProvider.future);

        updateStreamController.add({token});
        await container.read(relationshipsListControllerProvider.future);

        expect(calls, 2);
        subscription.close();
      });
    }

    test('ignores unrelated notifications', () async {
      var calls = 0;
      when(() => mockRepository.getRelationshipsByRecency()).thenAnswer((
        _,
      ) async {
        calls++;
        return [item('rel-1')];
      });

      final subscription = container.listen(
        relationshipsListControllerProvider,
        (_, _) {},
      );
      await container.read(relationshipsListControllerProvider.future);

      updateStreamController.add({'TASK'});
      await container.read(relationshipsListControllerProvider.future);

      expect(calls, 1);
      subscription.close();
    });
  });

  group('relationshipDetailControllerProvider', () {
    test(
      'resolves the relationship with its check-ins and linked tasks',
      () async {
        when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
          (_) async => relationship('rel-1'),
        );
        when(
          () => mockRepository.getCheckInsForRelationship('rel-1'),
        ).thenAnswer(
          (_) async => [checkIn('check-1', 'rel-1')],
        );
        when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
          (_) async => [task('task-1')],
        );

        final detail = await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );

        expect(detail, isNotNull);
        expect(detail!.relationship.id, 'rel-1');
        expect(detail.checkIns.map((c) => c.id), ['check-1']);
        expect(detail.linkedTasks.map((t) => t.id), ['task-1']);
      },
    );

    test('resolves null when the relationship does not exist', () async {
      when(() => mockRepository.getRelationshipById('rel-404')).thenAnswer(
        (_) async => null,
      );

      final detail = await container.read(
        relationshipDetailControllerProvider('rel-404').future,
      );

      expect(detail, isNull);
      verifyNever(() => mockRepository.getCheckInsForRelationship(any()));
    });

    test('refetches when the relationship id appears in a notification — '
        'the denormalized check-in wake token', () async {
      var calls = 0;
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
        _,
      ) async {
        calls++;
        return relationship('rel-1');
      });
      when(() => mockRepository.getCheckInsForRelationship('rel-1')).thenAnswer(
        (_) async => [],
      );
      when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
        (_) async => [],
      );

      final subscription = container.listen(
        relationshipDetailControllerProvider('rel-1'),
        (_, _) {},
      );
      await container.read(
        relationshipDetailControllerProvider('rel-1').future,
      );

      // A saved check-in notifies its relationship id via affectedIds.
      updateStreamController.add({'rel-1', checkInNotification});
      await container.read(
        relationshipDetailControllerProvider('rel-1').future,
      );

      expect(calls, 2);
      subscription.close();
    });

    test(
      'refetches on the prefixed entity-update token alone — a person edit '
      'emits that, not the bare id',
      () async {
        var calls = 0;
        when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
          _,
        ) async {
          calls++;
          return relationship('rel-1', title: calls == 1 ? 'Anna' : 'Annika');
        });
        when(
          () => mockRepository.getCheckInsForRelationship('rel-1'),
        ).thenAnswer((_) async => []);

        final subscription = container.listen(
          relationshipDetailControllerProvider('rel-1'),
          (_, _) {},
        );
        expect(
          (await container.read(
            relationshipDetailControllerProvider('rel-1').future,
          ))?.relationship.data.title,
          'Anna',
        );

        updateStreamController.add({
          relationshipEntityUpdateNotification('rel-1'),
        });

        expect(
          (await container.read(
            relationshipDetailControllerProvider('rel-1').future,
          ))?.relationship.data.title,
          'Annika',
        );
        subscription.close();
      },
    );

    test(
      'refetches when the private-entries flag is toggled — an open private '
      'person must resolve to "no longer tracked"',
      () async {
        var calls = 0;
        when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
          _,
        ) async {
          calls++;
          return calls == 1 ? relationship('rel-1') : null;
        });
        when(
          () => mockRepository.getCheckInsForRelationship('rel-1'),
        ).thenAnswer((_) async => []);

        final subscription = container.listen(
          relationshipDetailControllerProvider('rel-1'),
          (_, _) {},
        );
        expect(
          await container.read(
            relationshipDetailControllerProvider('rel-1').future,
          ),
          isNotNull,
        );

        updateStreamController.add({privateToggleNotification});

        expect(
          await container.read(
            relationshipDetailControllerProvider('rel-1').future,
          ),
          isNull,
        );
        subscription.close();
      },
    );

    // ADR 0062: the rows lead with what a check-in holds, so its entries
    // come with the detail, and a transcript landing on one refreshes it.
    test(
      "carries each check-in's entries and refetches when one changes",
      () async {
        var calls = 0;
        when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
          _,
        ) async {
          calls++;
          return relationship('rel-1');
        });
        when(
          () => mockRepository.getCheckInsForRelationship('rel-1'),
        ).thenAnswer(
          (_) async => [checkIn('check-1', 'rel-1')],
        );
        when(
          () => mockRepository.getEntriesForCheckIns({'check-1'}),
        ).thenAnswer(
          (_) async => {
            'check-1': [testAudioEntry],
          },
        );

        final subscription = container.listen(
          relationshipDetailControllerProvider('rel-1'),
          (_, _) {},
        );
        final detail = await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );
        expect(detail!.checkInEntries['check-1']!.single.id, testAudioEntry.id);

        updateStreamController.add({testAudioEntry.id});
        await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );

        expect(calls, 2);
        subscription.close();
      },
    );

    // An entry added through the logbook's Add sheet is linked by the
    // generic link write, which notifies the check-in's id and the new
    // entry's — never the person's — so the check-in's id must refresh it.
    test('refetches when an entry is linked from one of its check-ins, and '
        'carries the new entry', () async {
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer(
        (_) async => relationship('rel-1'),
      );
      when(() => mockRepository.getCheckInsForRelationship('rel-1')).thenAnswer(
        (_) async => [checkIn('check-1', 'rel-1')],
      );
      var held = <JournalEntity>[];
      when(() => mockRepository.getEntriesForCheckIns({'check-1'})).thenAnswer(
        (_) async => {'check-1': held},
      );

      final subscription = container.listen(
        relationshipDetailControllerProvider('rel-1'),
        (_, _) {},
      );
      final before = await container.read(
        relationshipDetailControllerProvider('rel-1').future,
      );
      expect(before!.checkInEntries['check-1'], isEmpty);

      held = [testImageEntry];
      updateStreamController.add({
        'check-1',
        testImageEntry.id,
        linkNotification,
      });
      final after = await container.read(
        relationshipDetailControllerProvider('rel-1').future,
      );

      expect(
        after!.checkInEntries['check-1']!.map((e) => e.id),
        [testImageEntry.id],
      );
      subscription.close();
    });

    test('refetches when a currently linked task changes', () async {
      var calls = 0;
      when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
        _,
      ) async {
        calls++;
        return relationship('rel-1');
      });
      when(() => mockRepository.getCheckInsForRelationship('rel-1')).thenAnswer(
        (_) async => [],
      );
      when(() => mockRepository.getLinkedTasks('rel-1')).thenAnswer(
        (_) async => [task('task-9')],
      );

      final subscription = container.listen(
        relationshipDetailControllerProvider('rel-1'),
        (_, _) {},
      );
      await container.read(
        relationshipDetailControllerProvider('rel-1').future,
      );

      // A status edit on the task side notifies the task's own id.
      updateStreamController.add({'task-9'});
      await container.read(
        relationshipDetailControllerProvider('rel-1').future,
      );

      expect(calls, 2);
      subscription.close();
    });

    test(
      'carries the timeline entries and refetches when one of them '
      'changes — a note edited, a transcript landing on a voice note',
      () async {
        var calls = 0;
        final note = JournalEntity.journalEntry(meta: meta('note-1'));
        when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
          _,
        ) async {
          calls++;
          return relationship('rel-1');
        });
        when(
          () => mockRepository.getCheckInsForRelationship('rel-1'),
        ).thenAnswer((_) async => []);
        when(
          () => mockTimeline.getTimelineEntries('rel-1'),
        ).thenAnswer((_) async => [note]);

        final subscription = container.listen(
          relationshipDetailControllerProvider('rel-1'),
          (_, _) {},
        );
        final detail = await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );
        expect(detail?.timelineEntries, [note]);

        updateStreamController.add({'note-1'});
        await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );

        expect(calls, 2);
        subscription.close();
      },
    );

    test(
      'refetches on a relationship edit, local or synced — every entity write '
      'emits its own id, so no feature-specific token is needed',
      () async {
        var calls = 0;
        when(() => mockRepository.getRelationshipById('rel-1')).thenAnswer((
          _,
        ) async {
          calls++;
          return relationship('rel-1');
        });
        when(
          () => mockRepository.getCheckInsForRelationship('rel-1'),
        ).thenAnswer((_) async => []);
        when(
          () => mockRepository.getLinkedTasks('rel-1'),
        ).thenAnswer((_) async => []);

        final subscription = container.listen(
          relationshipDetailControllerProvider('rel-1'),
          (_, _) {},
        );
        await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );

        // Exactly what updateDbEntity emits for a RelationshipEntry write.
        updateStreamController.add({'rel-1', relationshipNotification});
        await pumpEventQueue();
        await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );

        expect(calls, 2);

        // Another person's write must not reload this one.
        updateStreamController.add({'rel-2', relationshipNotification});
        await pumpEventQueue();
        await container.read(
          relationshipDetailControllerProvider('rel-1').future,
        );

        expect(calls, 2);
        subscription.close();
      },
    );
  });
}
