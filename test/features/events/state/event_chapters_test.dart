import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/state/event_chapters.dart';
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

  TaskDocumentEntry chapter(String id, {int? sealedSecond, bool text = true}) =>
      taskDocumentEntry(
        clock: const {'a': 1},
        id: id,
        current: text ? taskDocumentRef(1, id: '$id-1') : null,
        seal: sealedSecond == null
            ? null
            : TaskDocumentSeal(
                versionId: '$id-1',
                sealedAt: taskDocFixtureEpoch.add(
                  Duration(seconds: sealedSecond),
                ),
              ),
      );

  test('chapters come in the order they were sealed, the draft last, and an '
      'empty one is none', () {
    expect(
      inChapterOrder([
        chapter('draft'),
        chapter('later', sealedSecond: 20),
        chapter('empty', text: false),
        chapter('b', sealedSecond: 10),
        chapter('a', sealedSecond: 10),
      ]).map((it) => it.id),
      ['a', 'b', 'later', 'draft'],
    );
  });

  test('what there is to write from is read again when an analysis of one of '
      'its photos lands, and for nothing else', () async {
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
        ..registerSingleton<EditorStateService>(MockEditorStateService()),
    );
    addTearDown(tearDownTestGetIt);
    final writer = MockChapterWriter();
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
      (_) async => (entries: const <ChapterMaterial>[], withheld: 0),
    );
    final container = ProviderContainer(
      overrides: [
        chapterWriterProvider.overrideWithValue(writer),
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

  test('what no chapter tells is known once all of them are read', () async {
    ChapterMaterial entry(String id) => (
      id: id,
      at: taskDocFixtureEpoch,
      createdAt: taskDocFixtureEpoch,
      isSpoken: true,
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
          (ref) => [chapter('sealed', sealedSecond: 1), chapter('draft')],
        ),
        taskDocumentCurrentVersionProvider((
          taskId: eventId,
          documentId: 'sealed',
        )).overrideWith((ref) async => version('sealed', ['a'])),
        taskDocumentCurrentVersionProvider((
          taskId: eventId,
          documentId: 'draft',
        )).overrideWith((ref) => draft.future),
        eventMaterialProvider(eventId).overrideWith(
          (ref) async =>
              (entries: [entry('a'), entry('b'), entry('c')], withheld: 0),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(eventUntoldProvider(eventId), (_, _) {});
    await pumpEventQueue();
    expect(container.read(eventUntoldProvider(eventId)), isNull);

    draft.complete(version('draft', ['b']));
    await pumpEventQueue();

    expect(
      container.read(eventUntoldProvider(eventId))?.map((it) => it.id),
      ['c'],
    );
  });

  group('writing', () {
    late MockChapterWriter writer;
    late ProviderContainer container;

    setUp(() {
      writer = MockChapterWriter();
      container = ProviderContainer(
        overrides: [
          chapterWriterProvider.overrideWithValue(writer),
          taskDocumentsProvider(
            eventId,
          ).overrideWith((ref) => [chapter('one', sealedSecond: 1)]),
        ],
      );
      addTearDown(container.dispose);
    });

    ChapterWriting state() => container.read(chapterWritingProvider(eventId));
    ChapterWritingController controller() =>
        container.read(chapterWritingProvider(eventId).notifier);

    test('hands the earlier chapters over, once at a time, and returns the '
        'new one', () async {
      container.listen(chapterWritingProvider(eventId), (_, _) {});
      final written = Completer<ChapterWriteResult>();
      when(
        () => writer.write(eventId, earlier: any(named: 'earlier')),
      ).thenAnswer((_) => written.future);

      final first = controller().write();
      expect(state().isWriting, isTrue);
      expect(await controller().write(), isNull);
      written.complete((documentId: 'two', problem: null, detail: null));

      expect(await first, 'two');
      expect(state(), (isWriting: false, problem: null, detail: null));
      final earlier =
          verify(
                () => writer.write(
                  eventId,
                  earlier: captureAny(named: 'earlier'),
                ),
              ).captured.single
              as List<TaskDocumentEntry>;
      expect(earlier.map((it) => it.id), ['one']);
    });

    test('goes on when its page is left, and tells the next one what went '
        'wrong', () async {
      final written = Completer<ChapterWriteResult>();
      when(
        () => writer.addTo(eventId, 'one'),
      ).thenAnswer((_) => written.future);
      final page = container.listen(chapterWritingProvider(eventId), (_, _) {});
      final adding = controller().addTo('one');
      page.close();
      await container.pump();
      expect(state().isWriting, isTrue);

      container.listen(chapterWritingProvider(eventId), (_, _) {});
      written.complete((
        documentId: null,
        problem: ChapterWriteProblem.failed,
        detail: 'Out of credit',
      ));
      await adding;

      expect(state(), (
        isWriting: false,
        problem: ChapterWriteProblem.failed,
        detail: 'Out of credit',
      ));
    });
  });
}
