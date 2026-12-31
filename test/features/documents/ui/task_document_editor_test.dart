import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  const taskId = 'task-1';
  late MockTaskDocumentRepository repository;

  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: 'doc-brief',
    title: 'Launch brief',
    current: taskDocumentRef(3, id: 'version-3'),
  );
  final version3 = taskDocumentVersionEntry(
    number: 3,
    id: 'version-3',
    documentId: 'doc-brief',
    markdown: 'Old text',
  );

  TaskDocumentWriteResult result(
    TaskDocumentWriteStatus status, {
    TaskDocumentVersionEntry? version,
  }) => (status: status, version: version);

  void stubWrite(TaskDocumentWriteResult outcome) => when(
    () => repository.writeVersion(
      documentId: any(named: 'documentId'),
      markdown: any(named: 'markdown'),
      author: any(named: 'author'),
      baseVersionId: any(named: 'baseVersionId'),
      title: any(named: 'title'),
    ),
  ).thenAnswer((_) async => outcome);

  setUp(() {
    repository = MockTaskDocumentRepository();
    when(() => repository.document('doc-brief')).thenAnswer(
      (_) async => document,
    );
    when(() => repository.currentVersion(document)).thenAnswer(
      (_) async => version3,
    );
    when(
      () => repository.rename(any(), any()),
    ).thenAnswer((_) async => TaskDocumentWriteStatus.written);
    stubWrite(
      result(TaskDocumentWriteStatus.written, version: version3),
    );
  });

  /// Pumps a button that opens the editor for [editing], opens it, and
  /// returns the provider container.
  Future<ProviderContainer> open(
    WidgetTester tester, {
    required TaskDocumentEntry? editing,
    Future<TaskDocumentEntry?> Function()? create,
    MockDomainLogger? logger,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => unawaited(
              showTaskDocumentEditor(
                context,
                taskId: taskId,
                document: editing,
                create: create,
              ),
            ),
            child: const Text('open'),
          ),
        ),
        overrides: [
          taskDocumentRepositoryProvider.overrideWithValue(repository),
          domainLoggerProvider.overrideWithValue(logger ?? MockDomainLogger()),
        ],
      ),
    );
    // Keep the focus intent alive past the editor, as the page would.
    final container = ProviderScope.containerOf(
      tester.element(find.text('open')),
    )..listen(taskFocusControllerProvider(taskId), (_, _) {});
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    return container;
  }

  Finder field(Key key) => find.descendant(
    of: find.byKey(key),
    matching: find.byType(EditableText),
  );

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(TaskDocumentEditorKeys.save));
    await tester.pump();
    await tester.tap(find.byKey(TaskDocumentEditorKeys.save));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('one that could not be made keeps its text, to be saved '
      'again', (tester) async {
    final logger = MockDomainLogger();
    final error = StateError('disk full');
    var tries = 0;
    // A document that was only just made has no version yet.
    final made = taskDocumentEntry(
      clock: {'a': 1},
      id: 'doc-brief',
      title: '',
    );
    when(
      () => repository.document('doc-brief'),
    ).thenAnswer((_) async => made);
    when(
      () => repository.currentVersion(made),
    ).thenAnswer((_) async => null);
    await open(
      tester,
      editing: null,
      logger: logger,
      create: () async => tries++ == 0 ? throw error : made,
    );
    await tester.enterText(field(TaskDocumentEditorKeys.titleField), 'Brief');
    await tester.enterText(field(TaskDocumentEditorKeys.textField), 'My text');
    await tester.pump();

    await save(tester);
    expect(find.text('My text'), findsOneWidget);
    expect(find.text("That didn't save — please try again."), findsOneWidget);
    verify(
      () => logger.error(
        LogDomain.persistence,
        error,
        message: any(named: 'message'),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'TaskDocumentEditor',
      ),
    ).called(1);

    // Made now, but its text cannot be written: made once all the same.
    final writes = <Future<TaskDocumentWriteResult> Function()>[
      () async => throw error,
      () async => result(TaskDocumentWriteStatus.written, version: version3),
    ];
    when(
      () => repository.writeVersion(
        documentId: 'doc-brief',
        markdown: 'My text',
        author: TaskDocumentAuthor.user,
        baseVersionId: null,
        title: 'Brief',
      ),
    ).thenAnswer((_) => writes.removeAt(0)());
    await save(tester);
    expect(find.text('My text'), findsOneWidget);
    expect(find.text("That didn't save — please try again."), findsOneWidget);

    await save(tester);
    expect(tries, 2);
    expect(writes, isEmpty);
    expect(find.byType(TaskDocumentEditor), findsNothing);
  });

  group('an existing document', () {
    testWidgets('opens on its current text', (tester) async {
      await open(tester, editing: document);

      expect(find.text('Edit document'), findsOneWidget);
      expect(find.text('Launch brief'), findsOneWidget);
      expect(find.text('Old text'), findsOneWidget);
    });

    testWidgets('with only a new title is renamed, and no version is written', (
      tester,
    ) async {
      await open(tester, editing: document);

      await tester.enterText(
        field(TaskDocumentEditorKeys.titleField),
        'Launch brief, final',
      );
      await tester.pump();
      await save(tester);

      verify(
        () => repository.rename('doc-brief', 'Launch brief, final'),
      ).called(1);
      verifyNever(
        () => repository.writeVersion(
          documentId: any(named: 'documentId'),
          markdown: any(named: 'markdown'),
          author: any(named: 'author'),
          baseVersionId: any(named: 'baseVersionId'),
          title: any(named: 'title'),
        ),
      );
      expect(find.byType(TaskDocumentEditor), findsNothing);
    });

    testWidgets('a rename that does not store says to try again and stays '
        'open', (tester) async {
      when(
        () => repository.rename(any(), any()),
      ).thenAnswer((_) async => TaskDocumentWriteStatus.failed);
      await open(tester, editing: document);

      await tester.enterText(
        field(TaskDocumentEditorKeys.titleField),
        'Launch brief, final',
      );
      await tester.pump();
      await save(tester);

      expect(find.text("That didn't save — please try again."), findsWidgets);
      expect(find.byType(TaskDocumentEditor), findsOneWidget);
    });

    testWidgets(
      'with new text writes a version over the one it opened on, by the user',
      (tester) async {
        await open(tester, editing: document);

        await tester.enterText(
          field(TaskDocumentEditorKeys.textField),
          'New text',
        );
        await tester.pump();
        await save(tester);

        verify(
          () => repository.writeVersion(
            documentId: 'doc-brief',
            markdown: 'New text',
            author: TaskDocumentAuthor.user,
            baseVersionId: 'version-3',
          ),
        ).called(1);
        expect(find.byType(TaskDocumentEditor), findsNothing);
      },
    );

    testWidgets(
      'that moved on meanwhile refuses the save and keeps the typed text',
      (tester) async {
        stubWrite(result(TaskDocumentWriteStatus.stale));
        await open(tester, editing: document);

        await tester.enterText(
          field(TaskDocumentEditorKeys.textField),
          'My edit',
        );
        await tester.pump();
        await save(tester);

        expect(
          find.text(
            'This document changed while you were editing. Save again to '
            'keep your text; the other version stays in Versions.',
          ),
          findsOneWidget,
        );
        expect(find.text('My edit'), findsOneWidget);
        expect(find.byType(TaskDocumentEditor), findsOneWidget);
      },
    );

    testWidgets(
      'that moved on meanwhile is saved by saving again, over the version '
      'that landed meanwhile',
      (tester) async {
        stubWrite(result(TaskDocumentWriteStatus.stale));
        await open(tester, editing: document);
        await tester.enterText(
          field(TaskDocumentEditorKeys.textField),
          'My edit',
        );
        await tester.pump();
        // The agent's v4 landed while the form was open.
        final version4 = taskDocumentVersionEntry(
          number: 4,
          id: 'version-4',
          documentId: 'doc-brief',
          markdown: 'Agent text',
          author: TaskDocumentAuthor.agent,
        );
        when(() => repository.document('doc-brief')).thenAnswer(
          (_) async => document.copyWith(
            data: document.data.copyWith(current: version4.ref),
          ),
        );
        await save(tester);
        expect(find.byType(TaskDocumentEditor), findsOneWidget);

        stubWrite(result(TaskDocumentWriteStatus.written, version: version3));
        await save(tester);

        verifyInOrder([
          () => repository.writeVersion(
            documentId: 'doc-brief',
            markdown: 'My edit',
            author: TaskDocumentAuthor.user,
            baseVersionId: 'version-3',
          ),
          () => repository.writeVersion(
            documentId: 'doc-brief',
            markdown: 'My edit',
            author: TaskDocumentAuthor.user,
            baseVersionId: 'version-4',
          ),
        ]);
        expect(find.byType(TaskDocumentEditor), findsNothing);
      },
    );
  });
}
