import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/skills/transcript_name_correction_tool.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/transcript_corrections.dart';

void main() {
  /// The tool the proposals ride on; any tool may carry them.
  const tool = 'publish_recording_summary';

  /// Parses against [tool].
  List<TranscriptNameProposal> parse(
    List<ToolCall> calls,
  ) => parseTranscriptNameCorrections(calls, toolName: tool);

  ToolCall call(
    Object? arguments, {
    String name = tool,
  }) => ToolCall(
    id: 'call-1',
    type: 'function',
    function: FunctionCall(
      name: name,
      arguments: arguments is String ? arguments : jsonEncode(arguments),
    ),
  );

  group('parseTranscriptNameCorrections', () {
    test('reads each proposal, trimmed, with its quote, and skips malformed '
        'items', () {
      expect(
        parse([
          call({
            'corrections': [
              {
                'heard': ' Frostbite ',
                'term': 'Frostbeak ',
                'context': ' Frostbite wants ',
              },
              {'heard': 'Kelson', 'term': 'Kjellsen', 'context': '  '},
              {'heard': 'Kelson'},
              'not an object',
              {'heard': 3, 'term': 'Wanja'},
            ],
          }),
        ]),
        [
          (heard: 'Frostbite', term: 'Frostbeak', context: 'Frostbite wants'),
          (heard: 'Kelson', term: 'Kjellsen', context: null),
        ],
      );
    });

    test('is empty — no correction, never an error — for a missing, '
        'foreign or malformed call', () {
      expect(parse(const []), isEmpty);
      expect(
        parse([
          call({'corrections': <Object>[]}, name: 'publish_entry_summary'),
        ]),
        isEmpty,
      );
      expect(parse([call('{not json')]), isEmpty);
      expect(parse([call('[1]')]), isEmpty);
      expect(
        parse([
          call({'corrections': 'none'}),
        ]),
        isEmpty,
      );
    });
  });

  group('proposeNameCorrections', () {
    const terms = ['Commander Pip Frostbeak', 'Frida Kjellsen', 'Wanja', 'Mae'];

    test('replaces the occurrence its quote names, and only that one', () {
      // CodeRabbit review on #4374: one proposal must not rewrite an
      // occurrence the model never looked at.
      final result = proposeNameCorrections(
        'May called me in May.',
        const [(heard: 'May', term: 'Mae', context: 'May called')],
        terms,
      );

      expect(
        acceptingAll('May called me in May.', result),
        'Mae called me in May.',
      );
      expect(proposalsOf(result), [(heard: 'May', term: 'Mae')]);
      expect(result.single.isPending, isTrue);
    });

    test('a quote per occurrence corrects each of them', () {
      final result = proposeNameCorrections(
        'Frostbite called. Later Frostbite wrote, said Frida Kelson.',
        const [
          (heard: 'Frostbite', term: 'Frostbeak', context: 'Frostbite called'),
          (heard: 'Frostbite', term: 'Frostbeak', context: 'Later Frostbite'),
          (
            heard: 'Frida Kelson',
            term: 'Frida Kjellsen',
            context: 'said Frida Kelson',
          ),
        ],
        terms,
      );

      expect(
        acceptingAll(
          'Frostbite called. Later Frostbite wrote, said Frida Kelson.',
          result,
        ),
        'Frostbeak called. Later Frostbeak wrote, said Frida Kjellsen.',
      );
      expect(result, hasLength(3));
    });

    test('without a quote, a word that occurs once is corrected and one '
        'that repeats is left alone', () {
      expect(
        acceptingAll(
          'We met Kjell Sen today.',
          proposeNameCorrections(
            'We met Kjell Sen today.',
            const [(heard: 'Kjell Sen', term: 'Kjellsen', context: null)],
            terms,
          ),
        ),
        'We met Kjellsen today.',
      );
      const repeated = 'May called me in May.';
      expect(
        proposeNameCorrections(
          repeated,
          const [(heard: 'May', term: 'Mae', context: null)],
          terms,
        ),
        isEmpty,
      );
    });

    // The model proposes; the code decides. Each of these would rewrite the
    // transcript in a way the user never asked for.
    for (final (reason, proposal) in [
      (
        'the replacement is not a listed name',
        (heard: 'Door', term: 'Admiral', context: 'Blue Door'),
      ),
      (
        'what it replaces is an ordinary lower-case word',
        (heard: 'frostbite', term: 'Frostbeak', context: 'saw frostbite'),
      ),
      (
        'what it replaces is already a known name',
        (heard: 'Wanja', term: 'Frostbeak', context: 'Wanja saw'),
      ),
      (
        'what it replaces is not in the transcript',
        (heard: 'Kelson', term: 'Kjellsen', context: null),
      ),
      (
        'its quote is not in the transcript',
        (heard: 'Door', term: 'Mae', context: 'Red Door'),
      ),
      (
        'its quote does not contain it',
        (heard: 'Door', term: 'Mae', context: 'The Big Blue'),
      ),
      (
        'what it replaces is a phrase, not a name',
        (
          heard: 'The Big Blue Door',
          term: 'Mae',
          context: 'at The Big Blue Door',
        ),
      ),
      (
        'nothing would change',
        (heard: 'Frostbeak', term: 'Frostbeak', context: 'Pip Frostbeak'),
      ),
    ]) {
      test('is refused when $reason', () {
        const text =
            'Wanja saw frostbite at The Big Blue Door with Pip Frostbeak.';
        final result = proposeNameCorrections(text, [proposal], terms);

        expect(result, isEmpty);
      });
    }

    test('matches whole words only, never inside another word', () {
      final result = proposeNameCorrections(
        'Waddleton and Waddle',
        const [(heard: 'Waddle', term: 'Wanja', context: 'and Waddle')],
        terms,
      );

      expect(
        acceptingAll('Waddleton and Waddle', result),
        'Waddleton and Wanja',
      );
    });
  });

  group('reading and proposing for another tool', () {
    test('parses the proposals another tool carries', () {
      final calls = [
        ToolCall(
          id: 'call-1',
          type: 'function',
          function: FunctionCall(
            name: 'publish_recording_summary',
            arguments: jsonEncode({
              TranscriptNameCorrectionToolArgs.corrections: [
                {
                  TranscriptNameCorrectionToolArgs.heard: 'Cuban Eddies',
                  TranscriptNameCorrectionToolArgs.term: 'Kubernetes',
                  TranscriptNameCorrectionToolArgs.context: 'to Cuban Eddies',
                },
              ],
            }),
          ),
        ),
      ];

      expect(
        parseTranscriptNameCorrections(calls, toolName: 'other_tool'),
        isEmpty,
      );
      expect(
        parseTranscriptNameCorrections(
          calls,
          toolName: 'publish_recording_summary',
        ).single.term,
        'Kubernetes',
      );
    });

    test('a known misheard spelling is replaced in any casing', () {
      final result = proposeNameCorrections(
        'deploy to cuban eddies',
        [(heard: 'cuban eddies', term: 'Kubernetes', context: null)],
        ['Kubernetes'],
        knownMisheard: {
          'Kubernetes': {'cuban eddies'},
        },
      );

      expect(
        acceptingAll('deploy to cuban eddies', result),
        'deploy to Kubernetes',
      );
    });
  });
}
