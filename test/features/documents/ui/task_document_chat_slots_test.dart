import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_chat_slots.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import 'document_flow_bench.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late DocumentFlowBench bench;

  Future<void> show(
    WidgetTester tester,
    DocumentFlowBench shown, {
    Size size = const Size(402, 874),
  }) async {
    bench = shown;
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(bench.build(size: size));
    await tester.pumpAndSettle();
  }

  DocumentFlowBench changed({bool showsSection = true}) => DocumentFlowBench(
    showsSection: showsSection,
    isChatOpen: true,
    isChanged: true,
    chat: DocumentFlowBench.changed,
    actionStatus: ChangeItemStatus.confirmed,
  );

  bool isChatOpen(WidgetTester tester) => bench
      .container(tester)
      .read(queryPaneOpenProvider(DocumentFlowBench.scope));

  testWidgets('a change says what it did; seeing it shows the document marked, '
      'and not behind the chat', (tester) async {
    await show(tester, changed());
    expect(
      find.text('It now asks for two spare heaters, by Friday.'),
      findsWidgets,
    );

    await tester.tap(find.byKey(TaskDocumentChatKeys.see));
    await tester.pumpAndSettle();

    expect(
      bench.container(tester).read(documentChangeShownProvider)?.versionId,
      'letter-2',
    );
    expect(find.byType(TaskDocumentPage), findsOneWidget);
    expect(
      find.byKey(TaskDocumentPageKeys.change).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('on the page of that document the chat steps aside for it', (
    tester,
  ) async {
    await show(tester, changed(showsSection: false));
    await tester.tap(find.byKey(TaskDocumentChatKeys.see));
    await tester.pumpAndSettle();
    expect(isChatOpen(tester), isFalse);
    expect(find.byType(TaskDocumentPage), findsOneWidget);
    expect(
      find.byKey(TaskDocumentPageKeys.change).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('Undo takes the change back, and the chat says so', (
    tester,
  ) async {
    await show(tester, changed());
    await tester.tap(find.byKey(TaskDocumentChatKeys.undo));
    await tester.pumpAndSettle();
    final versions = bench.versions['letter']!;
    expect(versions, hasLength(3));
    expect(versions.last.data.markdown, versions.first.data.markdown);
    expect(find.byKey(TaskDocumentChatKeys.undo), findsNothing);
    expect(find.text('Taken back'), findsOneWidget);
  });

  testWidgets('an Undo that could not be stored says so', (tester) async {
    await show(tester, changed());
    when(
      () => bench.repository.restore(
        versionId: any(named: 'versionId'),
        baseVersionId: any(named: 'baseVersionId'),
      ),
    ).thenAnswer(
      (_) async => (status: TaskDocumentWriteStatus.failed, version: null),
    );
    await tester.tap(find.byKey(TaskDocumentChatKeys.undo));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("That didn't save — please try again."), findsOneWidget);
    expect(find.byKey(TaskDocumentChatKeys.undo), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a change with a newer version on top opens the document and '
      'cannot be undone from there', (tester) async {
    await show(tester, changed());
    bench.write('letter', 'Mine.');
    await tester.pumpAndSettle();
    expect(find.byKey(TaskDocumentChatKeys.undo), findsNothing);
    await tester.tap(find.byKey(TaskDocumentChatKeys.see));
    await tester.pumpAndSettle();
    expect(
      bench.container(tester).read(documentChangeShownProvider),
      isNull,
    );
  });

  testWidgets('a document not found yet is not called deleted', (tester) async {
    bench = changed()..versions['letter']!.clear();
    await tester.pumpWidget(
      bench.build(
        extra: [
          taskDocumentProvider(
            DocumentFlowBench.letterKey,
          ).overrideWithValue(null),
          taskDocumentGoneProvider(
            DocumentFlowBench.letterKey,
          ).overrideWithValue(false),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('This document was deleted.'), findsNothing);
    expect(find.byKey(TaskDocumentChatKeys.see), findsNothing);
  });

  testWidgets('a document deleted since says so', (tester) async {
    await show(tester, changed());
    await bench.repository.delete('letter');
    await tester.pumpAndSettle();
    expect(find.byKey(TaskDocumentChatKeys.see), findsNothing);
    expect(find.text('This document was deleted.'), findsWidgets);
  });

  testWidgets('the chat says which document it is about, opens it, and goes '
      'back to the task when that is let go', (tester) async {
    await show(tester, changed());
    expect(
      find.descendant(
        of: find.byKey(TaskDocumentChatKeys.about),
        matching: find.textContaining('Letter to the keeper'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(TaskDocumentChatKeys.letGo));
    await tester.pumpAndSettle();
    expect(bench.calls, ['task']);
  });

  testWidgets('a chat for a new document can still end in writing it by '
      'hand: the chat steps aside for the page', (tester) async {
    await show(
      tester,
      DocumentFlowBench(
        showsSection: true,
        isChatOpen: true,
        chat: DocumentFlowBench.asked.take(1).toList(),
      ),
    );
    await tester.tap(find.byKey(TaskDocumentChatKeys.byHand));
    await tester.pumpAndSettle();
    expect(isChatOpen(tester), isFalse);
    expect(
      bench.container(tester).read(documentEditingProvider)?.isNew,
      isTrue,
    );
  });
}
