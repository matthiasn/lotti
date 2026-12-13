import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/helpers/generated_prompt_summary.dart';

void main() {
  group('generatedPromptSummary', () {
    test('is the Summary section, without the Prompt that follows', () {
      expect(
        generatedPromptSummary(
          '## Summary\n\nCheck the crosswind limits.\n\n'
          '## Prompt\n\nYou are a launch engineer…',
        ),
        'Check the crosswind limits.',
      );
    });

    test('keeps a summary of several lines whole', () {
      expect(
        generatedPromptSummary(
          '## Summary\nFirst line.\nSecond line.\n\n## Prompt\nBody',
        ),
        'First line.\nSecond line.',
      );
    });

    test('reads the headings whatever their case or spacing', () {
      expect(
        generatedPromptSummary('##summary\nShort.\n##  PROMPT\nBody'),
        'Short.',
      );
    });

    test('with no Prompt section, runs to the end', () {
      expect(
        generatedPromptSummary('## Summary\nOnly a summary.  '),
        'Only a summary.',
      );
    });

    test('a response that did not follow the format gives its first line', () {
      expect(
        generatedPromptSummary('  Just fix the gate.  \nThen paint it.'),
        'Just fix the gate.',
      );
      expect(generatedPromptSummary(''), '');
    });
  });

  test('the section pattern captures the summary alone', () {
    final match = generatedPromptSummarySection.firstMatch(
      '## Summary\nA.\n## Prompt\nB.',
    );
    expect(match!.group(1)!.trim(), 'A.');
  });

  group('generatedPromptBody', () {
    test('keeps inline heading text in an unstructured response', () {
      for (final heading in ['## Document', '## Prompt']) {
        final sentence = 'The required heading is $heading';
        expect(generatedPromptBody(sentence), sentence);
        final paragraph = '$sentence\nFollow it with the text.';
        expect(generatedPromptBody(paragraph), paragraph);
      }
    });

    test('only standalone headings separate the summary and body', () {
      const summary = 'Use ## Document\r\nfor the heading.';
      const response = '## Summary\r\n$summary\r\n  ## Prompt  \r\nWrite it.';
      expect(generatedPromptSummary(response), summary);
      expect(generatedPromptBody(response), 'Write it.');
    });

    test('a trailing body heading without a newline contains no text', () {
      expect(generatedPromptBody('## Summary\nShort.\n\n## Document'), isEmpty);
      expect(generatedPromptBody('## Prompt'), isEmpty);
      expect(generatedPromptBody('## Documentation'), '## Documentation');
      expect(generatedPromptSummary('## Summary\nShort.\n## Prompt'), 'Short.');
    });

    test('is the Prompt section, trimmed, to the end', () {
      expect(
        generatedPromptBody('## Summary\nShort.\n\n## Prompt\n\nDo it.\n'),
        'Do it.',
      );
    });

    test('reads the heading whatever its case or spacing', () {
      expect(generatedPromptBody('##  PROMPT\nBody'), 'Body');
    });

    test(
      "a document skill's Document section is the body, and ends its summary",
      () {
        const response =
            '## Summary\nThe roll-call outcome.\n\n## Document\n# Roll-call\n'
            '\n## Documentation\nAll 37 present.';

        expect(
          generatedPromptBody(response),
          '# Roll-call\n\n## Documentation\nAll 37 present.',
        );
        expect(generatedPromptSummary(response), 'The roll-call outcome.');
      },
    );

    test('a third-level Document or Prompt heading is part of the text', () {
      for (final heading in ['### Document', '### Prompt']) {
        final response = '# Brief\n\n$heading\nBody';
        expect(generatedPromptBody(response), response, reason: heading);
      }
      // Nor does it end a summary early.
      expect(
        generatedPromptSummary(
          '## Summary\nOutcome.\n### Document\nDetail\n\n## Document\nBody',
        ),
        'Outcome.\n### Document\nDetail',
      );
    });

    test('a response without a Prompt section is copied whole', () {
      expect(generatedPromptBody('No sections here.'), 'No sections here.');
    });
  });

  group('generatedDocumentOneLiner', () {
    const response =
        '## One-liner\nNotes from the roll-call.\n\n'
        '## Summary\nWho answered.\n\n## Document\nEvery penguin.';

    test('reads the one-liner up to the next section, and leaves the '
        'summary and the body as they were', () {
      expect(generatedDocumentOneLiner(response), 'Notes from the roll-call.');
      expect(generatedPromptSummary(response), 'Who answered.');
      expect(generatedPromptBody(response), 'Every penguin.');
    });

    test('a "##" inside the sentence does not end it', () {
      expect(
        generatedDocumentOneLiner(
          '## One-liner\nA guide to the ## operator.\n\n## Summary\nS',
        ),
        'A guide to the ## operator.',
      );
    });

    test('is null for a response without one, or with an empty one', () {
      expect(
        generatedDocumentOneLiner('## Summary\nS\n\n## Document\nD'),
        isNull,
      );
      expect(
        generatedDocumentOneLiner('## One-liner\n\n## Summary\nS'),
        isNull,
      );
    });
  });
}
