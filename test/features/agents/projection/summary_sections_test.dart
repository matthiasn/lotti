import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/projection/summary_sections.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';

void main() {
  /// An entry that entered the log on [day] of March. It was written a
  /// year earlier, which no section may be dated by.
  FoldedSource entry(int day, [String text = 'an ordinary entry']) => (
    source: RenderedSource(
      contentEntryId: 'e$day',
      sourceCreatedAt: DateTime.utc(2025, 3, day),
      content: {'text': text},
    ),
    at: DateTime.utc(2026, 3, day),
  );

  String words(int count, [String word = 'fact']) =>
      List.filled(count, word).join(' ');

  group('foldIntoSections', () {
    test('a fold under the limit extends the open section and remembers '
        'when it began', () async {
      final priors = <String?>[];
      final folded = await foldIntoSections(
        prior: const SummarySections(),
        sources: [entry(1), entry(2)],
        write: ({required sources, priorSummary}) async {
          priors.add(priorSummary);
          return '  The colony chose the north ridge.  ';
        },
      );

      expect(priors, [null]);
      expect(folded.frozen, isEmpty);
      expect(folded.open, 'The colony chose the north ridge.');
      expect(folded.openFrom, DateTime.utc(2026, 3));

      // The next fold hands the open text back and keeps its start.
      final next = await foldIntoSections(
        prior: folded,
        sources: [entry(9)],
        write: ({required sources, priorSummary}) async {
          priors.add(priorSummary);
          return '$priorSummary The move is set for September.';
        },
      );
      expect(priors.last, 'The colony chose the north ridge.');
      expect(next.open, endsWith('September.'));
      expect(next.openFrom, DateTime.utc(2026, 3));
    });

    test('an open section past the limit is frozen with the days it '
        'covers, and the next fold starts a new one from nothing', () async {
      final priors = <String?>[];
      Future<String> write({
        required List<RenderedSource> sources,
        String? priorSummary,
      }) async {
        priors.add(priorSummary);
        return words(priorSummary == null ? 40 : 61);
      }

      final first = await foldIntoSections(
        prior: const SummarySections(),
        sources: [entry(1)],
        write: write,
        freezeWords: 60,
      );
      expect(first.frozen, isEmpty);

      final second = await foldIntoSections(
        prior: first,
        sources: [entry(5), entry(8)],
        write: write,
        freezeWords: 60,
      );
      expect(second.frozen.single.from, DateTime.utc(2026, 3));
      expect(second.frozen.single.to, DateTime.utc(2026, 3, 8));
      expect(second.frozen.single.text, words(61));
      expect(second.open, isEmpty);
      expect(second.openFrom, isNull);

      final third = await foldIntoSections(
        prior: second,
        sources: [entry(12)],
        write: write,
        freezeWords: 60,
      );
      // The frozen section is carried as it is and never handed to the
      // model: the new open section is written from the entries alone.
      expect(priors.last, isNull);
      expect(third.frozen, second.frozen);
      expect(third.openFrom, DateTime.utc(2026, 3, 12));
    });

    test('a fold too large for one call is written a batch at a time, so '
        'its sections freeze as they fill', () async {
      final batches = <int>[];
      // Each entry is about 100 tokens; a batch of 250 takes two of them.
      final sources = [
        for (var day = 1; day <= 6; day++) entry(day, words(75, 'krill')),
      ];

      final folded = await foldIntoSections(
        prior: const SummarySections(),
        sources: sources,
        write: ({required sources, priorSummary}) async {
          batches.add(sources.length);
          return words(priorSummary == null ? 40 : 70);
        },
        freezeWords: 60,
        batchTokens: 250,
      );

      expect(batches, [2, 2, 2]);
      // Batch 1 opens a section, batch 2 fills and freezes it, batch 3
      // opens the next.
      expect(folded.frozen.single.from, DateTime.utc(2026, 3));
      expect(folded.frozen.single.to, DateTime.utc(2026, 3, 4));
      expect(folded.open, words(40));
      expect(folded.openFrom, DateTime.utc(2026, 3, 5));
    });

    test(
      'an oversized event keeps its identity and every character in order',
      () async {
        final original = entry(1, '雪🥝' * 400);
        final parts = <RenderedSource>[];
        await foldIntoSections(
          prior: const SummarySections(),
          sources: [original],
          write: ({required sources, priorSummary}) async {
            parts.addAll(sources);
            return 'ok';
          },
          batchTokens: 50,
        );
        expect(parts.length, greaterThan(1));
        expect(
          parts.map((s) => s.content['text']).join(),
          original.source.content['text'],
        );
        for (final part in parts) {
          expect(part.contentEntryId, original.source.contentEntryId);
          expect(part.sourceCreatedAt, original.source.sourceCreatedAt);
          expect(
            part.content['text'].toString().runes,
            isNot(contains(0xfffd)),
          );
        }
      },
    );

    test('oversized audio uses its transcript and counts duration once', () {
      final transcript = 'ice shelf ' * 120;
      final at = DateTime.utc(2026, 3, 10);
      final source = RenderedSource(
        contentEntryId: 'audio-1',
        sourceCreatedAt: at,
        content: {
          'entryType': 'audio',
          'text': '',
          'audioTranscript': transcript,
          'loggedDuration': '00:17',
        },
      );
      final parts = summaryBatches([
        (source: source, at: at),
      ], 50).expand((batch) => batch).toList();
      expect(parts.length, greaterThan(1));
      expect(parts.map((p) => p.source.content['text']).join(), transcript);
      expect(parts.first.source.content['loggedDuration'], '00:17');
      expect(
        parts.skip(1).map((p) => p.source.content['loggedDuration']),
        everyElement(isNull),
      );
      expect(
        parts.map((p) => p.source.contentEntryId),
        everyElement('audio-1'),
      );
    });

    test(
      'refuses oversized metadata before the writer can replace a checkpoint',
      () async {
        var writes = 0;
        await expectLater(
          foldIntoSections(
            prior: const SummarySections(open: 'previous'),
            sources: [entry(1, '')],
            batchTokens: 1,
            write: ({required sources, priorSummary}) async {
              writes++;
              return 'replacement';
            },
          ),
          throwsStateError,
        );
        expect(writes, 0);
      },
    );

    test('a failed middle part cannot advance coverage', () async {
      const prior = SummarySections(open: 'previous');
      var calls = 0;
      await expectLater(
        foldIntoSections(
          prior: prior,
          sources: [entry(1, words(400))],
          batchTokens: 50,
          write: ({required sources, priorSummary}) async {
            if (++calls == 2) throw StateError('failed');
            return 'part';
          },
        ),
        throwsStateError,
      );
      expect(calls, 2);
      expect(prior.open, 'previous');
    });

    test('a writer that refuses ends the fold with nothing returned', () {
      expect(
        foldIntoSections(
          prior: const SummarySections(open: 'kept'),
          sources: [entry(1)],
          write: ({required sources, priorSummary}) async =>
              throw StateError('summary was cut off at the completion cap'),
        ),
        throwsStateError,
      );
    });
  });

  group('renderSummarySections', () {
    SummarySection section(int month, String text) => SummarySection(
      from: DateTime.utc(2026, month, 2),
      to: DateTime.utc(2026, month, 27),
      text: text,
    );

    test('with nothing frozen the summary is its open text alone', () {
      expect(renderSummarySections(const SummarySections()), isEmpty);
      expect(
        renderSummarySections(
          SummarySections(
            open: '  One running summary.  ',
            openFrom: DateTime.utc(2026, 3),
          ),
        ),
        'One running summary.',
      );
    });

    test('frozen sections read oldest first under their days, then the '
        'open one', () {
      final text = renderSummarySections(
        SummarySections(
          frozen: [section(3, 'March facts.'), section(4, 'April facts.')],
          open: 'May so far.',
          openFrom: DateTime.utc(2026, 5, 4),
        ),
      );

      expect(
        text,
        '[2026-03-02 to 2026-03-27]\n'
        'March facts.\n'
        '\n'
        '[2026-04-02 to 2026-04-27]\n'
        'April facts.\n'
        '\n'
        '[since 2026-05-04]\n'
        'May so far.',
      );
    });

    test('past the budget the oldest sections are left out, and a line '
        'says how many, what days they cover, and how to reach them', () {
      final sections = SummarySections(
        frozen: [
          for (var month = 1; month <= 6; month++)
            section(month, words(300, 'm$month')),
        ],
        open: 'Now.',
        openFrom: DateTime.utc(2026, 7),
      );

      final text = renderSummarySections(sections, shownTokens: 900);

      expect(
        text,
        startsWith(
          '(4 earlier sections of this summary, covering 2026-01-02 to '
          '2026-04-27, are not shown. search_memory reaches everything in '
          'them, by words or by period.)',
        ),
      );
      for (final hidden in ['m1', 'm2', 'm3', 'm4']) {
        expect(text, isNot(contains('$hidden ')));
      }
      expect(text.indexOf('m5 '), lessThan(text.indexOf('m6 ')));
      expect(text, endsWith('[since 2026-07-01]\nNow.'));
      expect(
        TextChunker.estimateTokens(text),
        lessThan(900 + 100),
        reason: 'the shown sections stay within their budget',
      );
    });

    test('the newest frozen section is shown whatever it costs, and one '
        'hidden section is named in the singular', () {
      final text = renderSummarySections(
        SummarySections(
          frozen: [section(1, 'January.'), section(2, words(900))],
        ),
        shownTokens: 10,
      );

      expect(text, contains('(1 earlier section of this summary'));
      expect(text, contains(' is not shown.'));
      expect(text, contains(words(900)));
      expect(text, isNot(contains('January.')));
    });

    test('a section within one day is labelled with that day', () {
      expect(
        renderSummarySections(
          SummarySections(
            frozen: [
              SummarySection(
                from: DateTime.utc(2026, 3, 5, 8),
                to: DateTime.utc(2026, 3, 5, 20),
                text: 'One long day.',
              ),
            ],
          ),
        ),
        '[2026-03-05]\nOne long day.',
      );
    });
  });

  group('SummarySections payload', () {
    test('a payload from before sections is one open section of its text', () {
      final sections = SummarySections.fromPayload(
        const {'summaryText': 'The old running summary.'},
        summaryText: 'The old running summary.',
      );

      expect(sections.frozen, isEmpty);
      expect(sections.open, 'The old running summary.');
      expect(sections.openFrom, isNull);
      expect(renderSummarySections(sections), 'The old running summary.');
    });

    test('sections survive the payload round trip', () {
      final sections = SummarySections(
        frozen: [
          SummarySection(
            from: DateTime.utc(2026, 3, 2),
            to: DateTime.utc(2026, 3, 27),
            text: 'March facts.',
          ),
        ],
        open: 'April so far.',
        openFrom: DateTime.utc(2026, 4, 3),
      );

      expect(
        SummarySections.fromPayload(sections.toPayload(), summaryText: 'x'),
        sections,
      );
      // An empty open section has no start to store.
      expect(
        SummarySections(frozen: sections.frozen).toPayload().containsKey(
          SummarySections.openFromKey,
        ),
        isFalse,
      );
    });

    test('a stored section that is not one is skipped, not fatal', () {
      final sections = SummarySections.fromPayload(
        const {
          SummarySections.frozenKey: [
            'not a map',
            {'from': 'never', 'to': '2026-03-27T00:00:00Z', 'text': 'x'},
            {'from': '2026-03-02T00:00:00Z', 'to': '2026-03-27T00:00:00Z'},
            {
              'from': '2026-03-02T00:00:00Z',
              'to': '2026-03-27T00:00:00Z',
              'text': 'Kept.',
            },
          ],
          SummarySections.openKey: 7,
        },
        summaryText: 'ignored',
      );

      expect(sections.frozen.single.text, 'Kept.');
      expect(sections.open, isEmpty);
    });
  });
}
