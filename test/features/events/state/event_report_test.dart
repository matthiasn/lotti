import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fake_entry_controller.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';

void main() {
  const eventId = 'event';

  TaskDocumentEntry report(String id, {bool text = true}) => taskDocumentEntry(
    clock: const {'a': 1},
    id: id,
    current: text ? taskDocumentRef(1, id: '$id-1') : null,
  );

  test('the report of an event is its newest document with a text', () {
    for (final (documents, expected) in [
      ([report('empty', text: false)], null),
      ([report('one'), report('empty', text: false)], 'one'),
      ([report('one'), report('two')], 'two'),
    ]) {
      final container = ProviderContainer(
        overrides: [
          taskDocumentsProvider(eventId).overrideWith((ref) => documents),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(eventReportProvider(eventId))?.id, expected);
    }
  });

  test('what there is to write from is read again when an analysis of one of '
      'its photos lands, and for nothing else', () async {
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
        ..registerSingleton<EditorStateService>(MockEditorStateService()),
    );
    addTearDown(tearDownTestGetIt);
    final writer = MockEventReportWriter();
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    final event = testRehearsalEvent;
    final id = event.meta.id;
    registerFallbackValue(event);
    when(
      () => writer.materialOf(any()),
    ).thenAnswer(
      (_) async => (
        entries: const <EventReportMaterial>[],
        withheld: 0,
        hasReport: false,
      ),
    );
    final container = ProviderContainer(
      overrides: [
        eventReportWriterProvider.overrideWithValue(writer),
        updateNotificationsProvider.overrideWithValue(notifications),
        entryControllerProvider(
          id,
        ).overrideWith(() => FakeEntryController(event)),
        resolvedOutgoingLinkedEntriesProvider(
          id,
        ).overrideWithValue([testImageEntry]),
      ],
    );
    addTearDown(container.dispose);
    container.listen(eventMaterialProvider(id), (_, _) {});
    await container.read(entryControllerProvider(id).future);
    await container.read(eventMaterialProvider(id).future);
    clearInteractions(writer);

    updates.add({'another-entry'});
    await pumpEventQueue();
    verifyNever(() => writer.materialOf(any()));

    updates.add({'an-analysis', testImageEntry.meta.id});
    await pumpEventQueue();
    verify(() => writer.materialOf(event)).called(1);
  });

  test('what the report does not tell is known once it is read', () async {
    EventReportMaterial entry(String id) => (
      id: id,
      at: taskDocFixtureEpoch,
      text: id,
    );
    TaskDocumentVersionEntry version(String id, List<String> sourceIds) {
      final version = taskDocumentVersionEntry(id: '$id-1', documentId: id);
      return version.copyWith(
        data: version.data.copyWith(sourceIds: sourceIds),
      );
    }

    final draft = Completer<TaskDocumentVersionEntry?>();
    final container = ProviderContainer(
      overrides: [
        taskDocumentsProvider(eventId).overrideWith(
          (ref) => [report('draft')],
        ),
        taskDocumentCurrentVersionProvider((
          taskId: eventId,
          documentId: 'draft',
        )).overrideWith((ref) => draft.future),
        eventMaterialProvider(eventId).overrideWith(
          (ref) async => (
            entries: [entry('a'), entry('b'), entry('c')],
            withheld: 0,
            hasReport: true,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(eventUntoldProvider(eventId), (_, _) {});
    await pumpEventQueue();
    expect(container.read(eventUntoldProvider(eventId)), isNull);

    draft.complete(version('draft', ['a', 'b']));
    await pumpEventQueue();

    expect(
      container.read(eventUntoldProvider(eventId))?.map((it) => it.id),
      ['c'],
    );
  });

  test('nothing counts as untold while the report is on its way', () async {
    for (final hasReport in [true, false]) {
      final container = ProviderContainer(
        overrides: [
          taskDocumentsProvider(eventId).overrideWith((ref) => const []),
          eventMaterialProvider(eventId).overrideWith(
            (ref) async => (
              entries: [(id: 'a', at: taskDocFixtureEpoch, text: 'a')],
              withheld: 0,
              hasReport: hasReport,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(eventUntoldProvider(eventId), (_, _) {});
      await pumpEventQueue();
      expect(
        container.read(eventUntoldProvider(eventId))?.length,
        hasReport ? null : 1,
      );
    }
  });

  group('writing', () {
    late MockEventReportWriter writer;
    late ProviderContainer container;

    setUp(() {
      writer = MockEventReportWriter();
      container = ProviderContainer(
        overrides: [
          eventReportWriterProvider.overrideWithValue(writer),
        ],
      );
      addTearDown(container.dispose);
    });

    EventReportWriting state() =>
        container.read(eventReportWritingProvider(eventId));
    EventReportWritingController controller() =>
        container.read(eventReportWritingProvider(eventId).notifier);

    test('happens once at a time, and returns the report', () async {
      container.listen(eventReportWritingProvider(eventId), (_, _) {});
      final written = Completer<EventReportWriteResult>();
      when(() => writer.write(eventId)).thenAnswer((_) => written.future);

      final first = controller().write();
      expect(state().isWriting, isTrue);
      expect(await controller().write(), isNull);
      written.complete((documentId: 'two', problem: null, detail: null));

      expect(await first, 'two');
      expect(state(), (isWriting: false, problem: null, detail: null));
      verify(() => writer.write(eventId)).called(1);
    });

    test('goes on when its page is left, and tells the next one what went '
        'wrong', () async {
      final written = Completer<EventReportWriteResult>();
      when(
        () => writer.addTo(eventId, 'one'),
      ).thenAnswer((_) => written.future);
      final page = container.listen(
        eventReportWritingProvider(eventId),
        (_, _) {},
      );
      final adding = controller().addTo('one');
      page.close();
      await container.pump();
      expect(state().isWriting, isTrue);

      container.listen(eventReportWritingProvider(eventId), (_, _) {});
      written.complete((
        documentId: null,
        problem: EventReportWriteProblem.failed,
        detail: 'Out of credit',
      ));
      await adding;

      expect(state(), (
        isWriting: false,
        problem: EventReportWriteProblem.failed,
        detail: 'Out of credit',
      ));
    });
  });
}
