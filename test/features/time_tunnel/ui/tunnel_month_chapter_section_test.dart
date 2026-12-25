import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/time_tunnel/state/month_biographer_providers.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_chapter_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../biographer_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  late MockTaskDocumentRepository documents;
  late int talks;
  MonthChapter? chapter;

  setUp(() async {
    documents = MockTaskDocumentRepository();
    talks = 0;
    chapter = null;
    await setUpTestGetIt();
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(
    WidgetTester tester, {
    List<AgentChatMessage> chat = const [],
    bool isTalking = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            child: TunnelMonthChapterSection(
              month: biographerMonth,
              onTalk: isTalking ? null : () => talks++,
            ),
          ),
        ),
        overrides: biographerOverrides(
          biographer: MockMonthBiographer(),
          documents: documents,
          chapter: () => chapter,
          chat: chat,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Finder at(String key) => find.byKey(ValueKey(key));
  void closes(TaskDocumentWriteStatus status) => when(
    () => documents.close(
      documentId: any(named: 'documentId'),
      versionId: any(named: 'versionId'),
    ),
  ).thenAnswer((_) async => status);

  testWidgets('offers to talk about the month, or to go on with that', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Your November'), findsOneWidget);
    expect(find.textContaining('What was November like'), findsOneWidget);
    await tester.tap(find.text('Talk about it'));
    expect(talks, 1);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, chat: [biographerTurn('one', 'What about the seals?')]);
    expect(find.text('Go on talking'), findsOneWidget);
  });

  testWidgets('can be written by hand, without talking', (tester) async {
    final written = penguinChapter('Eleven seals.');
    when(
      () => documents.createChapter(
        monthId: any(named: 'monthId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) async => written.document);
    when(
      () => documents.writeVersion(
        documentId: any(named: 'documentId'),
        markdown: any(named: 'markdown'),
        author: any(named: 'author'),
        baseVersionId: any(named: 'baseVersionId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer(
      (_) async => (
        status: TaskDocumentWriteStatus.written,
        version: written.version,
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Write it yourself'));
    await tester.pumpAndSettle();
    verifyNever(
      () => documents.createChapter(
        monthId: any(named: 'monthId'),
        title: any(named: 'title'),
      ),
    );
    await tester.enterText(
      find.byKey(TaskDocumentEditorKeys.textField),
      'Eleven seals.',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(TaskDocumentEditorKeys.save));
    await tester.pump();
    await tester.tap(find.byKey(TaskDocumentEditorKeys.save));
    await tester.pumpAndSettle();
    verify(
      () => documents.createChapter(
        monthId: tunnelMonthNotesId(biographerMonth),
        title: 'November 2026',
      ),
    ).called(1);
    expect(find.byType(TaskDocumentEditor), findsNothing);
  });

  testWidgets('shows a draft in full, which the user confirms', (tester) async {
    chapter = penguinChapter('Eleven seals.');
    closes(TaskDocumentWriteStatus.written);
    await pump(tester);
    expect(find.text('Eleven seals.'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    await tester.tap(at('monthChapterTalk'));
    expect(talks, 1);
    await tester.tap(at('monthChapterConfirm'));
    await tester.pump();
    verify(
      () => documents.close(documentId: 'chapter', versionId: 'version-2'),
    ).called(1);
  });

  for (final (status, message) in [
    (
      TaskDocumentWriteStatus.stale,
      'Something changed in the meantime. Try again.',
    ),
    (TaskDocumentWriteStatus.failed, "That didn't work. Try again."),
  ]) {
    testWidgets('says so when confirming is ${status.name}', (tester) async {
      chapter = penguinChapter('Eleven seals.');
      closes(status);
      await pump(tester);
      await tester.tap(at('monthChapterConfirm'));
      await tester.pump();
      expect(find.text(message), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });
  }

  testWidgets('says when it was confirmed, and whether that still holds', (
    tester,
  ) async {
    chapter = penguinChapter('Eleven seals.', confirmed: 2);
    await pump(tester);
    expect(find.text('Confirmed on Dec 3, 2026'), findsOneWidget);
    expect(at('monthChapterConfirm'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    chapter = penguinChapter('Ten seals.', confirmed: 1);
    await pump(tester, isTalking: true);
    expect(
      find.text('Confirmed on Dec 3, 2026, changed since'),
      findsOneWidget,
    );
    expect(at('monthChapterConfirm'), findsOneWidget);
    // The conversation is open already.
    expect(at('monthChapterTalk'), findsNothing);
  });

  testWidgets('can be edited, and looked back on', (tester) async {
    chapter = penguinChapter('Eleven seals.');
    when(
      () => documents.document('chapter'),
    ).thenAnswer((_) async => chapter!.document);
    when(
      () => documents.currentVersion(chapter!.document),
    ).thenAnswer((_) async => chapter!.version);
    when(
      () => documents.versions('chapter'),
    ).thenAnswer((_) async => [chapter!.version]);
    await pump(tester);
    await tester.tap(at('monthChapterEdit'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(TaskDocumentEditorKeys.textField),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      'Eleven seals.',
    );
    Navigator.of(tester.element(find.byType(TaskDocumentEditor))).pop();
    await tester.pumpAndSettle();
    await tester.tap(at('monthChapterHistory'));
    await tester.pumpAndSettle();
    expect(find.byType(TaskDocumentHistory), findsOneWidget);
  });

  testWidgets('is deleted only once the user said so', (tester) async {
    chapter = penguinChapter('Eleven seals.');
    when(() => documents.delete('chapter')).thenAnswer((_) async => false);
    await pump(tester);
    await tester.tap(at('monthChapterDelete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this text?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => documents.delete(any()));
    await tester.tap(at('monthChapterDelete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    verify(() => documents.delete('chapter')).called(1);
    // It is still there, and says why.
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });
}
