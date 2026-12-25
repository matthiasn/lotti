import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/month_biographer_prompt.dart';
import 'package:openai_dart/openai_dart.dart';

ToolCall _call(String name, Object? arguments) => ToolCall(
  id: 'call',
  type: 'function',
  function: FunctionCall(
    name: name,
    arguments: arguments is String ? arguments : jsonEncode(arguments),
  ),
);

void main() {
  String prompt({
    List<String> facts = const ['- Thursday 5: Event: The seals'],
    List<String> notes = const [],
    String? chapter,
    List<MonthTurn> turns = const [],
  }) => monthBiographerPrompt(
    month: 'November 2026',
    languageCode: 'de',
    facts: facts,
    notes: notes,
    earlier: const [(month: 'October 2026', text: 'The ridge.')],
    chapter: chapter,
    turns: turns,
  );

  test('the message holds the month, what came before, and what was said', () {
    final text = prompt(
      notes: ['Cold.'],
      turns: [
        (isUser: false, text: 'What about the seals?'),
        (isUser: true, text: 'Eleven of them.'),
      ],
    );
    expect(
      text,
      startsWith('''
<month name="November 2026">
- Thursday 5: Event: The seals
</month>

<earlier month="October 2026">
The ridge.
</earlier>

<note>
Cold.
</note>

<conversation>
You: What about the seals?
They: Eleven of them.
</conversation>
'''),
    );
    // Four words were said, and twenty more are allowed.
    expect(text, contains('has 24 words at most'));
    expect(text, contains('Language: the one they speak'));
  });

  test('before a word was said the first question is in the language of the '
      'app', () {
    expect(prompt(), endsWith('Language: German'));
    expect(prompt(facts: []), contains('Nothing is recorded.'));
  });

  test('a chapter that is there comes with its length and half of it', () {
    final text = prompt(
      chapter: 'one two three four five six',
      turns: [(isUser: true, text: 'Make it shorter')],
    );
    expect(
      text,
      contains('<chapter>\none two three four five six\n</chapter>'),
    );
    expect(text, contains('has 6 words now'));
    expect(text, contains('it has 3 at most'));
    expect(text, contains('it has 29 at most'));
  });

  test('a chapter may be a little longer than its limit, not much', () {
    expect(isMonthChapterTooLong('word ' * 25, 20), isFalse);
    expect(isMonthChapterTooLong('word ' * 26, 20), isTrue);
    expect(
      monthChapterTooLong('word ' * 26, 20),
      allOf(contains('It has 26 words'), contains('with 20 at most')),
    );
  });

  test('offers only the tools of the turn', () {
    List<String> names({required bool mayAsk, required bool mayWrite}) => [
      for (final it in monthBiographerTools(mayAsk: mayAsk, mayWrite: mayWrite))
        it.function.name,
    ];
    expect(names(mayAsk: true, mayWrite: false), [askAboutMonthToolName]);
    expect(names(mayAsk: false, mayWrite: true), [writeMonthChapterToolName]);
    expect(names(mayAsk: true, mayWrite: true), hasLength(2));
  });

  group('the answer', () {
    MonthBiographerAnswer? parse(
      List<ToolCall> calls, {
      String content = '',
      bool mayAsk = true,
      bool mayWrite = true,
      bool hasChapter = false,
    }) => parseMonthBiographerAnswer(
      calls,
      content,
      mayAsk: mayAsk,
      mayWrite: mayWrite,
      hasChapter: hasChapter,
    );
    final question = _call(askAboutMonthToolName, {'question': ' And then? '});
    ToolCall write(String chapter) => _call(writeMonthChapterToolName, {
      'chapter': chapter,
      'reply': ' There. ',
    });

    test('is a question, through the tool or in plain words', () {
      expect(parse([question])!.question, 'And then?');
      expect(parse([], content: 'And then?')!.question, 'And then?');
    });

    test('is a chapter with a word beside it', () {
      expect(parse([write(' Eleven seals. ')]), (
        question: null,
        chapter: 'Eleven seals.',
        reply: 'There.',
      ));
    });

    test('leaves the chapter as it is when it says nothing new', () {
      expect(parse([write(' ')], hasChapter: true), (
        question: null,
        chapter: null,
        reply: 'There.',
      ));
    });

    for (final (name, answer) in [
      (
        'a question when it may not ask',
        () => parse([question], mayAsk: false),
      ),
      (
        'plain words when it may not ask',
        () => parse([], content: 'Well.', mayAsk: false),
      ),
      (
        'a chapter when it may not write',
        () => parse([write('Seals.')], mayWrite: false),
      ),
      ('nothing at all', () => parse([])),
      ('an empty chapter where there is none', () => parse([write('')])),
      (
        'a speech',
        () => parse([
          _call(askAboutMonthToolName, {'question': 'x' * 401}),
        ]),
      ),
      ('broken arguments', () => parse([_call(askAboutMonthToolName, '{')])),
      ('a list', () => parse([_call(askAboutMonthToolName, '[]')])),
      ('another tool', () => parse([_call('other', {})])),
    ]) {
      test('is none for $name', () => expect(answer(), isNull));
    }
  });
}
