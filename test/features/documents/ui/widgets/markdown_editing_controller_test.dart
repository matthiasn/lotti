import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_editing_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

TextSelection _at(int offset) => TextSelection.collapsed(offset: offset);

void main() {
  /// [before] and [after] hold the cursor as `¦`.
  (String, TextSelection) read(String marked) {
    final offset = marked.indexOf('¦');
    return (marked.replaceFirst('¦', ''), _at(offset));
  }

  String write(TextEditingValue value) => value.text.replaceRange(
    value.selection.start,
    value.selection.start,
    '¦',
  );

  MarkdownEditingController controller(String marked) {
    final (text, selection) = read(marked);
    final made = MarkdownEditingController(text: text)..selection = selection;
    addTearDown(made.dispose);
    return made;
  }

  group('what is shown', () {
    Future<List<TextSpan>> spans(
      WidgetTester tester,
      MarkdownEditingController controller, {
      bool withComposing = false,
    }) async {
      await tester.pumpWidget(makeTestableWidget(const SizedBox()));
      final span = controller.buildTextSpan(
        context: tester.element(find.byType(SizedBox).last),
        style: const TextStyle(fontSize: 14),
        withComposing: withComposing,
      );
      // The label of an open question stands for one sign.
      return [
        for (final child in span.children!)
          if (child is TextSpan) child else const TextSpan(text: '\uFFFC'),
      ];
    }

    String shown(List<TextSpan> spans) =>
        spans.map((span) => span.text).join().replaceAll('\u200B', '');

    TextSpan holding(List<TextSpan> spans, String words) =>
        spans.firstWhere((span) => span.text!.contains(words));

    testWidgets('signs are out of sight, and what is shown counts exactly as '
        'long as the Markdown it stands for', (tester) async {
      const text =
          '# One\n## Two\n### Three\n\n- a **bold** word\n* star\n1. first\n'
          '> [!question] Who?\nan *italic* and `code`\n'
          '| a | b |\n```\n# not a heading\n```\n';
      final it = MarkdownEditingController(text: text);
      addTearDown(it.dispose);

      final all = await spans(tester, it);

      expect(all.map((span) => span.text).join(), hasLength(text.length));
      expect(
        shown(all),
        'One\nTwo\nThree\n\n• a bold word\n• star\n1. first\n'
        '\uFFFCWho?\nan italic and code\n'
        '| a | b |\n```\n# not a heading\n```\n',
      );
      final tokens = tester.element(find.byType(SizedBox).last).designTokens;
      expect(
        holding(all, 'One').style!.fontSize,
        tokens.typography.styles.heading.heading3.fontSize,
      );
      expect(
        holding(all, 'bold').style!.fontWeight,
        tokens.typography.weight.semiBold,
      );
      expect(holding(all, 'italic').style!.fontStyle, FontStyle.italic);
      expect(holding(all, 'Who?').style!.backgroundColor, isNotNull);
      expect(
        holding(all, '# not a heading').style!.fontFamily,
        isNot(holding(all, 'italic').style!.fontFamily),
      );
    });

    testWidgets('the signs around a word come back while the cursor is in it', (
      tester,
    ) async {
      expect(
        shown(await spans(tester, controller('a **bo¦ld** word'))),
        'a **bold** word',
      );
      expect(
        shown(await spans(tester, controller('a¦ **bold** word'))),
        'a bold word',
      );
    });

    testWidgets('what an input method is composing is underlined, and nothing '
        'is shown twice', (tester) async {
      final it = MarkdownEditingController();
      addTearDown(it.dispose);
      it.value = const TextEditingValue(
        text: '- ice floe',
        selection: TextSelection.collapsed(offset: 10),
        composing: TextRange(start: 6, end: 10),
      );

      final all = await spans(tester, it, withComposing: true);

      expect(shown(all), '• ice floe');
      expect(
        [
          for (final span in all)
            if (span.style?.decoration == TextDecoration.underline) span.text,
        ].join(),
        'floe',
      );
    });
  });

  group('the format row', () {
    for (final (before, after) in [
      ('one\ntw¦o', 'one\n## tw¦o'),
      ('one\n## tw¦o', 'one\ntw¦o'),
      ('- tw¦o', '## tw¦o'),
      ('¦', '## ¦'),
    ]) {
      test('Heading: "$before" → "$after"', () {
        final it = controller(before)..toggleHeading();
        expect(write(it.value), after);
      });
    }

    for (final (before, after) in [
      ('tw¦o', '- tw¦o'),
      ('- tw¦o', 'tw¦o'),
      ('## tw¦o', '- tw¦o'),
      ('2. tw¦o', '- tw¦o'),
    ]) {
      test('List: "$before" → "$after"', () {
        final it = controller(before)..toggleList();
        expect(write(it.value), after);
      });
    }

    test('List takes every line the selection touches', () {
      final it = MarkdownEditingController(text: 'one\ntwo\nthree')
        ..selection = const TextSelection(baseOffset: 1, extentOffset: 5);
      addTearDown(it.dispose);
      it.toggleList();
      expect(it.text, '- one\n- two\nthree');
      it.toggleList();
      expect(it.text, 'one\ntwo\nthree');
    });

    test('List leaves the line the selection only ends in front of', () {
      final it = MarkdownEditingController(text: 'one\ntwo')
        ..selection = const TextSelection(baseOffset: 0, extentOffset: 4);
      addTearDown(it.dispose);
      it.toggleList();
      expect(it.text, '- one\ntwo');
    });

    test('Bold leaves the space around a selection outside', () {
      final it = MarkdownEditingController(text: 'one two')
        ..selection = const TextSelection(baseOffset: 0, extentOffset: 4);
      addTearDown(it.dispose);
      it.toggleBold();
      expect(it.text, '**one** two');
      it.toggleBold();
      expect(it.text, 'one two');
      it
        ..selection = const TextSelection(baseOffset: 3, extentOffset: 4)
        ..toggleBold();
      expect(it.text, 'one two');
    });

    test('Bold takes the word the cursor is in, and gives it back', () {
      final it = controller('two spa¦re heaters')..toggleBold();
      expect(it.text, 'two **spare** heaters');
      expect(it.selection.textInside(it.text), 'spare');
      it.toggleBold();
      expect(it.text, 'two spare heaters');
    });

    test('Bold with nothing there leaves room between the signs', () {
      final it = controller('¦')..toggleBold();
      expect(write(it.value), '**¦**');
    });

    test('Bold never spans lines', () {
      final it = MarkdownEditingController(text: 'one\ntwo')
        ..selection = const TextSelection(baseOffset: 0, extentOffset: 7);
      addTearDown(it.dispose);
      it.toggleBold();
      expect(it.text, 'one\ntwo');
    });
  });

  group('typing', () {
    const formatter = MarkdownTypingFormatter();

    String type(String before, String typed) {
      final (text, selection) = read(before);
      final at = selection.start;
      final backspace = typed == '\b';
      return write(
        formatter.formatEditUpdate(
          TextEditingValue(text: text, selection: selection),
          TextEditingValue(
            text: backspace
                ? text.replaceRange(at - 1, at, '')
                : text.replaceRange(at, at, typed),
            selection: _at(backspace ? at - 1 : at + typed.length),
          ),
        ),
      );
    }

    for (final (name, before, typed, after) in [
      ('Enter goes on with a list', '- one¦', '\n', '- one\n- ¦'),
      ('… and with its numbers', '9. one¦', '\n', '9. one\n10. ¦'),
      ('… keeping its depth', '  * one¦', '\n', '  * one\n  * ¦'),
      ('… also in the middle of an item', '- on¦e', '\n', '- on\n- ¦e'),
      ('… and ends on an empty item', '- one\n- ¦', '\n', '- one\n¦'),
      ('Enter in plain text is just that', 'one¦', '\n', 'one\n¦'),
      ('Enter after a heading starts plain text', '# A¦', '\n', '# A\n¦'),
      ('Backspace takes a heading away', '## ¦Head', '\b', '¦Head'),
      ('Backspace takes an item away', '- ¦one', '\b', '¦one'),
      ('Backspace among words is just that', '- on¦e', '\b', '- o¦e'),
      ('Backspace at the line above joins', 'a\n¦# B', '\b', 'a¦# B'),
      ('words land after signs out of sight', '¦## Head', 'x', '## x¦Head'),
      ('typing in an item is just that', '- on¦', 'e', '- one¦'),
      (
        'Enter in code goes on with no list',
        '```yaml\n- one¦\n```',
        '\n',
        '```yaml\n- one\n¦\n```',
      ),
      (
        'Backspace in code takes one character',
        '```\n## ¦Head\n```',
        '\b',
        '```\n##¦Head\n```',
      ),
      (
        'a shorter fence does not end the code',
        '````\n```\n- one¦\n````',
        '\n',
        '````\n```\n- one\n¦\n````',
      ),
      (
        'after code a list is one again',
        '```\ncode\n```\n- one¦',
        '\n',
        '```\ncode\n```\n- one\n- ¦',
      ),
    ]) {
      test(name, () => expect(type(before, typed), after));
    }

    test('a replaced selection is left alone', () {
      const after = TextEditingValue(
        text: 'x',
        selection: TextSelection.collapsed(offset: 1),
      );
      expect(
        formatter.formatEditUpdate(
          const TextEditingValue(
            text: '# Head',
            selection: TextSelection(baseOffset: 0, extentOffset: 6),
          ),
          after,
        ),
        after,
      );
    });
  });
}
