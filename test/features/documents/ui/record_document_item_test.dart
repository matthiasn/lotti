import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/documents/service/task_document_dictation.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/record_document_item.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';

/// A [TaskDocumentDictation] that answers with [outcome], and keeps what it
/// was asked.
class _FakeDictation implements TaskDocumentDictation {
  _FakeDictation(this.outcome);

  final TaskDocumentDictationOutcome outcome;
  final asked = <({String taskId, String audioId, String title})>[];

  @override
  Future<TaskDocumentDictationOutcome> start({
    required String taskId,
    required String audioId,
    required String title,
  }) async {
    asked.add((taskId: taskId, audioId: audioId, title: title));
    return outcome;
  }
}

void main() {
  final taskId = testTask.meta.id;
  const audioId = 'audio-1';
  late MockJournalDb db;
  late MockDomainLogger logger;
  late ValueNotifier<({String taskId, String documentId})?> desktopDocument;

  setUp(() async {
    db = MockJournalDb();
    logger = MockDomainLogger();
    when(() => db.journalEntityById(taskId)).thenAnswer((_) async => testTask);
    when(
      () => db.journalEntityById('not-a-task'),
    ).thenAnswer((_) async => testTextEntry);
    desktopDocument = ValueNotifier(null);
    final nav = MockNavService();
    when(() => nav.desktopTaskDocument).thenReturn(desktopDocument);
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<NavService>(nav),
    );
  });

  tearDown(() async {
    desktopDocument.dispose();
    await tearDownTestGetIt();
  });

  group('recordTaskDocument', () {
    /// The takes the recorder was asked for, as (taskId, categoryId).
    late List<(String, String?)> takes;

    /// Pumps a button that records a document for [forTask], the recorder
    /// answering [take], and taps it.
    Future<void> record(
      WidgetTester tester, {
      required TaskDocumentDictation dictation,
      String? forTask,
      String? take = audioId,
    }) async {
      takes = [];
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => recordTaskDocument(
                context,
                taskId: forTask ?? taskId,
                recordAudio: (context, {required taskId, categoryId}) async {
                  takes.add((taskId, categoryId));
                  return take;
                },
              ),
              child: const Text('record'),
            ),
          ),
          mediaQueryData: desktopLayoutMediaQueryData,
          overrides: [
            journalDbProvider.overrideWithValue(db),
            domainLoggerProvider.overrideWithValue(logger),
            taskDocumentDictationProvider.overrideWithValue(dictation),
          ],
        ),
      );
      await tester.tap(find.text('record'));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('records a take on the task, in its category, and turns it '
        'into a document titled as dictated', (tester) async {
      final dictation = _FakeDictation(
        const TaskDocumentDictated(documentId: 'doc-1', agentWriting: true),
      );

      await record(tester, dictation: dictation);

      expect(takes, [(taskId, testTask.meta.categoryId)]);
      expect(dictation.asked.single, (
        taskId: taskId,
        audioId: audioId,
        title: 'Dictated document',
      ));
    });

    testWidgets('says the agent is writing it up, and Open opens it over the '
        'task', (tester) async {
      await record(
        tester,
        dictation: _FakeDictation(
          const TaskDocumentDictated(documentId: 'doc-1', agentWriting: true),
        ),
      );

      expect(
        find.text(
          'Document created from your recording. The agent was asked to write it '
          'up.',
        ),
        findsOneWidget,
      );
      // The toast slides in before its action takes a tap.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Open'));
      await tester.pump();

      expect(desktopDocument.value, (taskId: taskId, documentId: 'doc-1'));
    });

    testWidgets('with no agent, says only that the document was created', (
      tester,
    ) async {
      await record(
        tester,
        dictation: _FakeDictation(
          const TaskDocumentDictated(documentId: 'doc-1', agentWriting: false),
        ),
      );

      expect(
        find.text('Document created from your recording'),
        findsOneWidget,
      );
    });

    for (final (label, outcome, message)
        in <(String, TaskDocumentDictationOutcome, String)>[
          (
            'no words',
            const TaskDocumentNotTranscribed(),
            "The recording couldn't be transcribed. It's kept on the task.",
          ),
          (
            'no document',
            const TaskDocumentDictationFailed(),
            "The document couldn't be created. The recording is kept on the "
                'task.',
          ),
        ]) {
      testWidgets('says when the recording became $label, offering nothing '
          'to open', (tester) async {
        await record(tester, dictation: _FakeDictation(outcome));

        expect(find.text(message), findsOneWidget);
        expect(find.text('Open'), findsNothing);
      });
    }

    testWidgets('says the recording is on its way to a document while it is '
        'transcribed', (tester) async {
      final answer = Completer<void>();
      await record(
        tester,
        dictation: _SlowDictation(
          _FakeDictation(
            const TaskDocumentDictated(documentId: 'doc-1', agentWriting: true),
          ),
          answer.future,
        ),
      );

      expect(
        find.text('Recording saved. Making a document from it…'),
        findsOneWidget,
      );

      answer.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('Recording saved. Making a document from it…'),
        findsNothing,
      );
      expect(
        find.text(
          'Document created from your recording. The agent was asked to write it '
          'up.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a document that throws on its way is logged and said as '
        'one that could not be created', (tester) async {
      await record(tester, dictation: _ThrowingDictation());

      expect(
        find.text(
          "The document couldn't be created. The recording is kept on the "
          'task.',
        ),
        findsOneWidget,
      );
      verify(
        () => logger.error(
          LogDomain.general,
          any<Object>(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'recordTaskDocument',
          message: 'Failed to record a document',
        ),
      ).called(1);
    });

    testWidgets('a recording that fails to start says nothing was saved, and '
        'starts no document', (tester) async {
      final dictation = _FakeDictation(const TaskDocumentDictationFailed());
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => recordTaskDocument(
                context,
                taskId: taskId,
                recordAudio: (context, {required taskId, categoryId}) =>
                    Future.error(Exception('microphone')),
              ),
              child: const Text('record'),
            ),
          ),
          overrides: [
            journalDbProvider.overrideWithValue(db),
            domainLoggerProvider.overrideWithValue(logger),
            taskDocumentDictationProvider.overrideWithValue(dictation),
          ],
        ),
      );
      await tester.tap(find.text('record'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text("Couldn't record a document. Nothing was saved."),
        findsOneWidget,
      );
      expect(find.textContaining('kept on the task'), findsNothing);
      expect(dictation.asked, isEmpty);
    });

    testWidgets('a take discarded or undone starts no document', (
      tester,
    ) async {
      final dictation = _FakeDictation(const TaskDocumentDictationFailed());

      await record(tester, dictation: dictation, take: null);

      expect(dictation.asked, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('records nothing for an entry that is not a task', (
      tester,
    ) async {
      final dictation = _FakeDictation(const TaskDocumentDictationFailed());

      await record(tester, dictation: dictation, forTask: 'not-a-task');

      expect(takes, isEmpty);
      expect(dictation.asked, isEmpty);
    });

    testWidgets('says nothing once the page it was started from is gone', (
      tester,
    ) async {
      final dictation = _FakeDictation(const TaskDocumentDictationFailed());
      final answer = Completer<void>();
      final slow = _SlowDictation(dictation, answer.future);

      takes = [];
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => recordTaskDocument(
                context,
                taskId: taskId,
                recordAudio: (context, {required taskId, categoryId}) async =>
                    audioId,
              ),
              child: const Text('record'),
            ),
          ),
          overrides: [
            journalDbProvider.overrideWithValue(db),
            taskDocumentDictationProvider.overrideWithValue(slow),
          ],
        ),
      );
      await tester.tap(find.text('record'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      answer.complete();
      await tester.pump();

      expect(dictation.asked, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('RecordDocumentItem', () {
    testWidgets('closes the Add sheet and starts a take on the task that the '
        'caller transcribes', (tester) async {
      final session = MockRecordingSession();
      when(
        () => session.start(
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
          transcriptionHandledByCaller: any(
            named: 'transcriptionHandledByCaller',
          ),
        ),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => unawaited(
                ModalUtils.showSinglePageModal<void>(
                  context: context,
                  title: 'Add',
                  builder: (_) => RecordDocumentItem(taskId),
                ),
              ),
              child: const Text('open'),
            ),
          ),
          overrides: [
            journalDbProvider.overrideWithValue(db),
            recordingSessionProvider.overrideWithValue(session),
          ],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Record a document'), findsOneWidget);
      expect(
        find.text('Speak it, and it becomes a document.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Record a document'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(RecordDocumentItem), findsNothing);
      verify(
        () => session.start(
          linkedId: taskId,
          categoryId: testTask.meta.categoryId,
          transcriptionHandledByCaller: true,
        ),
      ).called(1);
    });
  });

  group('recordDocumentAction', () {
    Future<void> pumpAction(WidgetTester tester, {required bool enabled}) =>
        tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            Consumer(
              builder: (context, ref, _) =>
                  recordDocumentAction(ref, taskId) ?? const Text('no row'),
            ),
            overrides: [
              taskDocumentsEnabledProvider.overrideWithValue(enabled),
            ],
          ),
        );

    testWidgets('offers the row for the task while task documents are on', (
      tester,
    ) async {
      await pumpAction(tester, enabled: true);

      expect(
        tester
            .widget<RecordDocumentItem>(find.byType(RecordDocumentItem))
            .taskId,
        taskId,
      );
    });

    testWidgets('offers no row while task documents are off', (tester) async {
      await pumpAction(tester, enabled: false);

      expect(find.byType(RecordDocumentItem), findsNothing);
      expect(find.text('no row'), findsOneWidget);
    });
  });
}

/// [inner], answering only once [until] completes.
class _SlowDictation implements TaskDocumentDictation {
  _SlowDictation(this.inner, this.until);

  final _FakeDictation inner;
  final Future<void> until;

  @override
  Future<TaskDocumentDictationOutcome> start({
    required String taskId,
    required String audioId,
    required String title,
  }) async {
    final outcome = await inner.start(
      taskId: taskId,
      audioId: audioId,
      title: title,
    );
    await until;
    return outcome;
  }
}

/// A [TaskDocumentDictation] that throws, as a store that fails outright.
class _ThrowingDictation implements TaskDocumentDictation {
  @override
  Future<TaskDocumentDictationOutcome> start({
    required String taskId,
    required String audioId,
    required String title,
  }) => Future.error(Exception('disk full'));
}
