import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/documents/ui/widgets/document_ask_bar.dart';
import 'package:lotti/features/documents/ui/widgets/document_lines_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../document_flow_bench.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late DocumentFlowBench bench;

  Future<void> show(WidgetTester tester, [DocumentFlowBench? shown]) async {
    bench = shown ?? DocumentFlowBench();
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(bench.build());
    await tester.pumpAndSettle();
  }

  DesignSystemChatInput input(WidgetTester tester) =>
      tester.widget(find.byType(DesignSystemChatInput));

  Future<void> ask(WidgetTester tester, String words) async {
    input(tester).controller.text = words;
    await tester.pump();
    input(tester).onSend!();
    await tester.pump();
  }

  bool isChatOpen(WidgetTester tester) => bench
      .container(tester)
      .read(queryPaneOpenProvider(DocumentFlowBench.scope));

  testWidgets('says which model answers and where the words go', (
    tester,
  ) async {
    await show(tester);
    expect(
      find.descendant(
        of: find.byKey(ModelChoiceKeys.line),
        matching: find.text('Mistral Large 4 · sent to Mistral'),
      ),
      findsOneWidget,
    );
    expect(input(tester).onSend, isNull, reason: 'nothing to send yet');
  });

  testWidgets("a request goes to the document's chat; made as a change, the "
      'user stays on the page', (tester) async {
    await show(tester);
    final field = input(tester).controller;
    bench.answer = () async {
      bench.write('letter', 'Shorter.', author: TaskDocumentAuthor.agent);
      return QueryTurnStatus.idle;
    };

    await ask(tester, ' Make it shorter ');
    await tester.pumpAndSettle();

    expect(bench.calls, ['about letter', 'send Make it shorter']);
    expect(field.text, isEmpty);
    expect(isChatOpen(tester), isFalse);
  });

  testWidgets('a picked line is quoted, goes along with the request, and can '
      'be let go', (tester) async {
    await show(tester);
    final line = find.byKey(DocumentLinesKeys.line(3));
    await tester.tap(line);
    await tester.pumpAndSettle();
    expect(find.byKey(DocumentAskBarKeys.quote), findsOneWidget);

    await tester.tap(find.byKey(DocumentAskBarKeys.letGo));
    await tester.pumpAndSettle();
    expect(find.byKey(DocumentAskBarKeys.quote), findsNothing);

    await tester.tap(line);
    await tester.pumpAndSettle();
    final quoted = find
        .descendant(
          of: find.byKey(DocumentAskBarKeys.quote),
          matching: find.byType(Text),
        )
        .first;
    final words = tester.widget<Text>(quoted).data;
    await ask(tester, 'By Friday');
    await tester.pumpAndSettle();
    expect(bench.calls.last, 'send “$words”\nBy Friday');
  });

  testWidgets('an answer that changed nothing opens the chat it is in', (
    tester,
  ) async {
    await show(tester);
    await ask(tester, 'Who is it to?');
    await tester.pumpAndSettle();
    expect(isChatOpen(tester), isTrue);
  });

  testWidgets('while it is written the bar says by whom, and can stop it; '
      'stopped, the words are back', (tester) async {
    await show(tester);
    final answer = Completer<QueryTurnStatus>();
    bench.answer = () => answer.future;

    await ask(tester, 'Make it shorter');
    await tester.pump();

    expect(input(tester).helperText, contains('Mistral Large 4'));
    expect(input(tester).onSend, isNull);
    input(tester).onStop!();
    expect(bench.calls.last, 'cancel chat');
    answer.complete(QueryTurnStatus.cancelled);
    await tester.pumpAndSettle();

    expect(input(tester).controller.text, 'Make it shorter');
    expect(input(tester).errorText, isNull);
    expect(input(tester).helperText, isNull);
    expect(isChatOpen(tester), isFalse);
  });

  testWidgets('while something said in the chat is being answered, a request '
      'waits: the chat opens and the words stay', (tester) async {
    await show(tester);
    final words = input(tester).controller;
    final answer = Completer<QueryTurnStatus>();
    bench.answer = () => answer.future;
    final chat = bench
        .container(tester)
        .read(queryChatControllerProvider(DocumentFlowBench.chatKey).notifier);
    unawaited(chat.send('chat', text: 'Why two heaters?'));
    await tester.pump();

    await ask(tester, 'Make it shorter');
    await tester.pump(const Duration(milliseconds: 300));

    expect(bench.calls, ['send Why two heaters?', 'about letter']);
    expect(isChatOpen(tester), isTrue);
    expect(words.text, 'Make it shorter');
    expect(
      tester
          .widgetList<DesignSystemChatInput>(find.byType(DesignSystemChatInput))
          .map((field) => field.errorText)
          .nonNulls,
      isEmpty,
    );
    answer.complete(QueryTurnStatus.idle);
    await tester.pumpAndSettle();
  });

  testWidgets('a request that failed says so and gives the words back', (
    tester,
  ) async {
    await show(tester);
    bench.answer = () async => QueryTurnStatus.failed;

    await ask(tester, 'Make it shorter');
    await tester.pumpAndSettle();

    expect(input(tester).controller.text, 'Make it shorter');
    expect(input(tester).errorText, isNotEmpty);
    expect(isChatOpen(tester), isFalse);
  });

  testWidgets('words typed meanwhile stay, after the ones that failed', (
    tester,
  ) async {
    await show(tester);
    final answer = Completer<QueryTurnStatus>();
    bench.answer = () => answer.future;
    await ask(tester, 'Make it shorter');
    input(tester).controller.text = 'Or longer';
    answer.complete(QueryTurnStatus.failed);
    await tester.pumpAndSettle();

    expect(input(tester).controller.text, 'Make it shorter\nOr longer');
  });

  testWidgets(
    'words typed while the chat is looked for are not sent, and stay',
    (
      tester,
    ) async {
      await show(tester);
      final field = input(tester).controller;
      final read = Completer<TaskDocumentEntry?>();
      when(
        () => bench.repository.document('letter'),
      ).thenAnswer((_) => read.future);
      await ask(tester, 'Make it shorter');
      field.text = 'Make it shorter, please';
      read.complete(bench.document('letter'));
      await tester.pumpAndSettle();

      expect(bench.calls, ['about letter', 'send Make it shorter']);
      expect(field.text, ', please');
    },
  );

  testWidgets('a version from another device does not hide a question back', (
    tester,
  ) async {
    await show(tester);
    bench.answer = () async {
      bench.write(
        'letter',
        'Asked for on the phone.',
        author: TaskDocumentAuthor.agent,
        question: 'other',
      );
      return QueryTurnStatus.idle;
    };
    await ask(tester, 'Make it shorter');
    await tester.pumpAndSettle();

    expect(isChatOpen(tester), isTrue);
  });
}
