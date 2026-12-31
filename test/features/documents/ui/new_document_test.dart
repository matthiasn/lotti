import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/ui/new_document.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import 'document_flow_bench.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  Future<void> start(
    WidgetTester tester,
    DocumentFlowBench bench, {
    bool byHand = false,
  }) async {
    await tester.pumpWidget(bench.build());
    await tester.pumpAndSettle();
    await (byHand ? writeDocumentByHand : startNewDocument)(
      tester.element(find.byType(TaskDocumentsSection)),
      taskId: DocumentFlowBench.taskId,
    );
    await tester.pumpAndSettle();
  }

  bool isChatOpen(WidgetTester tester, DocumentFlowBench bench) => bench
      .container(tester)
      .read(queryPaneOpenProvider(DocumentFlowBench.scope));

  testWidgets("opens the task's chat on a new document, and makes none yet", (
    tester,
  ) async {
    final bench = DocumentFlowBench(showsSection: true);
    await start(tester, bench);
    expect(bench.calls, ['start New document']);
    expect(isChatOpen(tester, bench), isTrue);
    expect(bench.versions, hasLength(2));
  });

  testWidgets('without an agent on the task, opens an empty document to be '
      'written by hand', (tester) async {
    final bench = DocumentFlowBench(showsSection: true, hasAgent: false);
    await start(tester, bench);
    expect(bench.calls, isEmpty);
    expect(isChatOpen(tester, bench), isFalse);
    expect(bench.versions['new'], isEmpty);
    final editing = bench.container(tester).read(documentEditingProvider)!;
    expect(editing.document.documentId, 'new');
    expect(editing.isNew, isTrue);
  });

  testWidgets('with an agent that cannot be read now, it is written by hand '
      'too', (tester) async {
    final bench = DocumentFlowBench(showsSection: true)
      ..agentError = Exception('database is locked');
    await start(tester, bench);
    expect(bench.calls, isEmpty);
    expect(bench.versions['new'], isEmpty);
  });

  testWidgets('one made for a page that is gone by then is taken away again', (
    tester,
  ) async {
    final bench = DocumentFlowBench(showsSection: true, hasAgent: false);
    await tester.pumpWidget(bench.build());
    await tester.pumpAndSettle();
    final made = Completer<TaskDocumentEntry?>();
    when(
      () => bench.repository.create(
        taskId: any(named: 'taskId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) => made.future);
    final writing = writeDocumentByHand(
      tester.element(find.byType(TaskDocumentsSection)),
      taskId: DocumentFlowBench.taskId,
    );
    await tester.pumpWidget(const SizedBox());
    made.complete(bench.document('note'));
    await writing;
    verify(() => bench.repository.delete('note')).called(1);
  });

  testWidgets('one that could not be made says so and opens nothing', (
    tester,
  ) async {
    final bench = DocumentFlowBench(showsSection: true);
    when(
      () => bench.repository.create(
        taskId: any(named: 'taskId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) async => null);
    await start(tester, bench, byHand: true);
    expect(bench.container(tester).read(documentEditingProvider), isNull);
    expect(find.text("That didn't save — please try again."), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 10));
  });
}
