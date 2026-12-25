import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_updates.dart';
import 'package:lotti/logic/services/geolocation_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fallbacks.dart';
import '../mocks/mocks.dart';
import '../test_data/test_data.dart';
import '../widget_test_utils.dart';

/// Mirror test for [PersistenceUpdates].
///
/// Confirms the cross-collaborator wiring that the facade owns:
///   * `updateXxx`/`upsertXxx` wrappers forward to the facade's `*Impl`,
///   * [PersistenceUpdates.updateJournalEntity] runs the metadata refresh and
///     the DB write through the (overridable) facade methods, and
///   * geolocation persists through the facade's `updateDbEntity`, so the
///     [GeolocationService] receives exactly that callback.
void main() {
  late MockPersistenceLogic logic;
  late MockVectorClockService vectorClockService;
  late MockGeolocationService geolocationService;
  late PersistenceUpdates updates;
  late TestGetItMocks mocks;

  setUp(() async {
    registerAllFallbackValues();
    vectorClockService = MockVectorClockService();
    geolocationService = MockGeolocationService();
    mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<VectorClockService>(vectorClockService)
          ..registerSingleton<GeolocationService>(geolocationService);
      },
    );
    logic = MockPersistenceLogic();
    updates = PersistenceUpdates(logic, buildPersistenceServices());
  });

  tearDown(tearDownTestGetIt);

  test(
    'updateJournalEntry forwards to the facade updateJournalEntryImpl',
    () async {
      when(
        () => logic.updateJournalEntryImpl(
          journalEntityId: any(named: 'journalEntityId'),
          entryText: any(named: 'entryText'),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
        ),
      ).thenAnswer((_) async => true);

      final ok = await updates.updateJournalEntry(journalEntityId: 'e1');

      expect(ok, isTrue);
      verify(
        () => logic.updateJournalEntryImpl(journalEntityId: 'e1'),
      ).called(1);
    },
  );

  test('upsertDashboardDefinition forwards to the facade impl', () async {
    final dashboard = testDashboardConfig;
    when(
      () => logic.upsertDashboardDefinitionImpl(dashboard),
    ).thenAnswer((_) async => 1);

    final affected = await updates.upsertDashboardDefinition(dashboard);

    expect(affected, 1);
    verify(() => logic.upsertDashboardDefinitionImpl(dashboard)).called(1);
  });

  test(
    'updateJournalEntity routes metadata and write through the facade',
    () async {
      when(
        () => mocks.journalDb.journalEntityById(any()),
      ).thenAnswer((_) async => null);
      when(() => logic.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => logic.updateDbEntity(
          any(),
          linkedId: any(named: 'linkedId'),
          enqueueSync: any(named: 'enqueueSync'),
          beforeNotify: any(named: 'beforeNotify'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => mocks.journalDb.addLabeled(any()),
      ).thenAnswer((_) async => 1);

      final ok = await updates.updateJournalEntity(
        testTextEntry,
        testTextEntry.meta,
      );

      expect(ok, isTrue);
      verify(() => logic.updateMetadata(testTextEntry.meta)).called(1);
      verify(
        () => logic.updateDbEntity(
          any(),
          beforeNotify: any(named: 'beforeNotify'),
        ),
      ).called(1);
      // The write applied, so the label index must be refreshed.
      verify(() => mocks.journalDb.addLabeled(any())).called(1);
    },
  );

  test(
    "updateJournalEntity hands the caller's precondition to the write",
    () async {
      when(
        () => mocks.journalDb.journalEntityById(any()),
      ).thenAnswer((_) async => null);
      when(() => logic.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => logic.updateDbEntity(
          any(),
          beforeNotify: any(named: 'beforeNotify'),
          precondition: any(named: 'precondition'),
        ),
      ).thenAnswer((_) async => false);
      Future<bool> precondition() async => false;

      final ok = await updates.updateJournalEntity(
        testTextEntry,
        testTextEntry.meta,
        precondition: precondition,
      );

      // A write refused by its precondition is reported as not applied, and
      // the label index is left alone.
      expect(ok, isFalse);
      expect(
        verify(
          () => logic.updateDbEntity(
            any(),
            beforeNotify: any(named: 'beforeNotify'),
            precondition: captureAny(named: 'precondition'),
          ),
        ).captured.single,
        same(precondition),
      );
      verifyNever(() => mocks.journalDb.addLabeled(any()));
    },
  );

  test(
    "updateJournalEntity keeps the stored task's applied agent changes — a "
    'star or flag toggled from a copy read before a change landed must not '
    'let it apply again (ADR 0098)',
    () async {
      final stored = testTask.copyWith(
        data: testTask.data.copyWith(appliedChangeEffects: {'set-1:0'}),
      );
      when(
        () => mocks.journalDb.journalEntityByIdIncludingDeleted(testTask.id),
      ).thenAnswer((_) async => stored);
      when(() => logic.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => logic.updateDbEntity(
          any(),
          beforeNotify: any(named: 'beforeNotify'),
        ),
      ).thenAnswer((_) async => true);
      when(() => mocks.journalDb.addLabeled(any())).thenAnswer((_) async => 1);

      final toggled = testTask.copyWith(
        meta: testTask.meta.copyWith(starred: true),
      );
      await updates.updateJournalEntity(toggled, toggled.meta);

      final written =
          verify(
                () => logic.updateDbEntity(
                  captureAny(),
                  beforeNotify: any(named: 'beforeNotify'),
                ),
              ).captured.single
              as Task;
      expect(written.meta.starred, isTrue);
      expect(written.data.appliedChangeEffects, {'set-1:0'});
    },
  );

  test(
    "updateJournalEntity keeps the stored task's pull request tracking — a "
    'star toggled from a copy read before tracking was turned on must not '
    'take the Pull requests section away',
    () async {
      final stored = testTask.copyWith(
        data: testTask.data.copyWith(tracksPullRequests: true),
      );
      when(
        () => mocks.journalDb.journalEntityByIdIncludingDeleted(testTask.id),
      ).thenAnswer((_) async => stored);
      when(() => logic.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => logic.updateDbEntity(
          any(),
          beforeNotify: any(named: 'beforeNotify'),
        ),
      ).thenAnswer((_) async => true);
      when(() => mocks.journalDb.addLabeled(any())).thenAnswer((_) async => 1);

      final toggled = testTask.copyWith(
        meta: testTask.meta.copyWith(starred: true),
      );
      await updates.updateJournalEntity(toggled, toggled.meta);

      final written =
          verify(
                () => logic.updateDbEntity(
                  captureAny(),
                  beforeNotify: any(named: 'beforeNotify'),
                ),
              ).captured.single
              as Task;
      expect(written.meta.starred, isTrue);
      expect(written.data.tracksPullRequests, isTrue);
    },
  );

  // The user chose among the labels of two versions (ADR 0224); any other
  // write keeps the ones the stored row has, also of a row deleted here.
  for (final keepStoredLabels in [true, false]) {
    test('updateJournalEntity, keepStoredLabels: $keepStoredLabels', () async {
      final deleted = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(
          labelIds: const ['label-a'],
          deletedAt: DateTime(2024, 3, 15),
        ),
      );
      when(
        () => mocks.journalDb.journalEntityById(testTextEntry.id),
      ).thenAnswer((_) async => null);
      when(
        () =>
            mocks.journalDb.journalEntityByIdIncludingDeleted(testTextEntry.id),
      ).thenAnswer((_) async => deleted);
      when(() => logic.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => logic.updateDbEntity(
          any(),
          beforeNotify: any(named: 'beforeNotify'),
        ),
      ).thenAnswer((_) async => true);
      when(() => mocks.journalDb.addLabeled(any())).thenAnswer((_) async => 1);

      final edited = testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(labelIds: ['label-b']),
      );
      await updates.updateJournalEntity(
        edited,
        edited.meta,
        keepStoredLabels: keepStoredLabels,
      );

      final written =
          verify(
                () => logic.updateDbEntity(
                  captureAny(),
                  beforeNotify: any(named: 'beforeNotify'),
                ),
              ).captured.single
              as JournalEntity;
      expect(written.meta.labelIds, [
        if (keepStoredLabels) 'label-a' else 'label-b',
      ]);
    });
  }

  test(
    'addGeolocation persists through the facade updateEntity callback',
    () async {
      when(
        () => geolocationService.addGeolocation(any(), any()),
      ).thenReturn(null);
      when(
        () => logic.updateEntity(any(), any()),
      ).thenAnswer((_) async => true);

      updates.addGeolocation('entry-1');

      final captured =
          verify(
                () =>
                    geolocationService.addGeolocation('entry-1', captureAny()),
              ).captured.single
              as EntityChange;
      // The callback handed to the geolocation service must be the facade's
      // overridable updateEntity, which builds the change on the stored row,
      // not the collaborator's local method. Invoke it and assert the call
      // lands on the facade.
      JournalEntity? change(JournalEntity stored) => null;
      final result = await captured('entry-1', change);
      expect(result, isTrue);
      verify(() => logic.updateEntity('entry-1', change)).called(1);
    },
  );
}
