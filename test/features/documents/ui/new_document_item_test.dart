import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document_item.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_action_modal.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fallbacks.dart';
import '../../../widget_test_utils.dart';
import 'document_flow_bench.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  const taskId = 'task-1';

  testWidgets(
    'closes the Add sheet and starts a new document in the task chat',
    (tester) async {
      final bench = DocumentFlowBench(showsSection: true);
      await tester.pumpWidget(bench.build());
      await tester.pump();
      final page = tester.element(find.byType(TaskDocumentsSection));
      unawaited(
        ModalUtils.showSinglePageModal<CreateEntryFollowUp>(
          context: page,
          title: 'Add',
          builder: (_) => const NewDocumentItem(taskId),
        ).then((then) => then!(page)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Write a document'), findsOneWidget);
      expect(
        find.text('Say what you need in the chat, or write it yourself.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Write a document'));
      await tester.pumpAndSettle();

      expect(find.byType(NewDocumentItem), findsNothing);
      expect(bench.calls, ['start New document']);
      expect(
        bench
            .container(tester)
            .read(queryPaneOpenProvider(DocumentFlowBench.scope)),
        isTrue,
      );
    },
  );

  Future<void> pumpAction(WidgetTester tester, {required bool enabled}) =>
      tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Consumer(
            builder: (context, ref, _) =>
                newDocumentAction(ref, taskId) ?? const Text('no row'),
          ),
          overrides: [taskDocumentsEnabledProvider.overrideWithValue(enabled)],
        ),
      );

  testWidgets('the task create action offers the row for that task while '
      'task documents are switched on', (tester) async {
    await pumpAction(tester, enabled: true);

    expect(
      tester.widget<NewDocumentItem>(find.byType(NewDocumentItem)).taskId,
      taskId,
    );
  });

  testWidgets('the task create action offers no row while task documents '
      'are switched off', (tester) async {
    await pumpAction(tester, enabled: false);

    expect(find.byType(NewDocumentItem), findsNothing);
    expect(find.text('no row'), findsOneWidget);
  });
}
