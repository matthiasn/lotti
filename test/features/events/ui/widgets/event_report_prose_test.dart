import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/events/ui/widgets/event_report_prose.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  const sourced = DocumentPassage(text: 'We lined up.', sourceIds: ['memo']);
  const invented = DocumentPassage(text: 'It was cold.');

  late List<int> opened;

  Future<Map<String, TextSpan>> pump(
    WidgetTester tester, {
    required bool isDraft,
  }) async {
    opened = [];
    await tester.pumpWidget(
      makeTestableWidget(
        EventReportProse(
          markdown: 'We lined up. It was cold.\n\n**Mine alone.**',
          passages: const [sourced, invented],
          isDraft: isDraft,
          onOpenSentence: opened.add,
        ),
      ),
    );
    final spans = <String, TextSpan>{};
    for (final text in tester.widgetList<RichText>(
      find.descendant(
        of: find.byType(EventReportProse),
        matching: find.byType(RichText),
      ),
    )) {
      text.text.visitChildren((span) {
        if (span is TextSpan && span.text != null) spans[span.text!] = span;
        return true;
      });
    }
    return spans;
  }

  testWidgets('a draft underlines what comes from nowhere, and each sentence '
      'opens', (tester) async {
    final spans = await pump(tester, isDraft: true);
    expect(
      spans[invented.text]!.style?.decoration,
      TextDecoration.underline,
    );
    expect(spans[sourced.text]!.style?.decoration, isNull);
    (spans[sourced.text]!.recognizer! as TapGestureRecognizer).onTap!();
    (spans[invented.text]!.recognizer! as TapGestureRecognizer).onTap!();
    expect(opened, hasLength(2));
    expect(opened.first, lessThan(opened.last));
  });

  testWidgets('a sealed one underlines nothing', (tester) async {
    final spans = await pump(tester, isDraft: false);
    expect(spans[invented.text]!.style?.decoration, isNull);
    expect(spans[invented.text]!.recognizer, isNotNull);
  });

  testWidgets("a paragraph of the user's own is markdown and leads "
      'nowhere', (tester) async {
    await pump(tester, isDraft: true);
    expect(
      tester.widget<AgentMarkdownView>(find.byType(AgentMarkdownView)).text,
      '**Mine alone.**',
    );
  });
}
