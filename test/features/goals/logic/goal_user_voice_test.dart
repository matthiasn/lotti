import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:lotti/features/goals/logic/goal_user_voice.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';

void main() {
  GoalCheckInSummary summary(
    String id,
    DateTime at, {
    String happened = 'Walked after lunch.',
    String? committed,
  }) => GoalCheckInSummary(
    id: id,
    sourceEntryId: 'entry-$id',
    recordedAt: at,
    whatHappened: happened,
    committedTo: committed,
  );

  final base = DateTime.utc(2026, 8, 18, 9);

  test('renders nothing when the user has said nothing', () {
    expect(goalUserVoiceEntries(const []), isEmpty);
  });

  test('reads toward the present — oldest first, newest last', () {
    final entries = goalUserVoiceEntries([
      summary('c', base.add(const Duration(hours: 2))),
      summary('a', base),
      summary('b', base.add(const Duration(hours: 1))),
    ]);

    expect(
      entries.map((e) => e['sourceEntryId']),
      ['entry-a', 'entry-b', 'entry-c'],
    );
  });

  test('keeps the date, which is what makes a commitment quotable', () {
    final entries = goalUserVoiceEntries([
      summary('a', base, committed: 'walk after lunch'),
    ]);

    // "You said on Tuesday you would walk after lunch" is only sayable if both
    // of these survive compaction — and `isNotNull` would pass for a wrong
    // field or a changed format, which is exactly what would break the quote.
    expect(
      entries.single['recordedAtLocal'],
      base.toLocal().toIso8601String(),
    );
    expect(entries.single['committedTo'], 'walk after lunch');
  });

  test('omits empty slots rather than emitting nulls into the prompt', () {
    final entries = goalUserVoiceEntries([summary('a', base)]);

    expect(entries.single.containsKey('committedTo'), isFalse);
    expect(entries.single.containsKey('blockers'), isFalse);
    expect(entries.single['whatHappened'], 'Walked after lunch.');
  });

  test('drops the oldest first when the budget binds', () {
    final long = List.filled(80, 'a rather long sentence about walking').join(
      ' ',
    );
    final entries = goalUserVoiceEntries([
      for (var i = 0; i < 6; i++)
        summary('s$i', base.add(Duration(hours: i)), happened: long),
    ], budget: 400);

    expect(entries.length, lessThan(6));
    // Whatever else falls away, the newest must not: a check-in recorded five
    // minutes ago is the one the agent most needs.
    expect(entries.last['sourceEntryId'], 'entry-s5');
  });

  test('the most recent survives even when it alone exceeds the budget', () {
    final huge = List.filled(400, 'words').join(' ');
    final entries = goalUserVoiceEntries([
      summary('old', base),
      summary('new', base.add(const Duration(hours: 1)), happened: huge),
    ], budget: 10);

    expect(entries, hasLength(1));
    expect(entries.single['sourceEntryId'], 'entry-new');
  });

  test('a larger budget never keeps less', () {
    final all = [
      for (var i = 0; i < 8; i++)
        summary('s$i', base.add(Duration(hours: i)), happened: 'a note here'),
    ];

    var previous = 0;
    for (final budget in [10, 50, 200, 1000, 5000]) {
      final kept = goalUserVoiceEntries(all, budget: budget).length;
      expect(kept, greaterThanOrEqualTo(previous));
      previous = kept;
    }
    expect(previous, 8);
  });

  test('the history counts every check-in and spans their local days, '
      'whatever order they arrive in', () {
    expect(goalUserVoiceHistory(const []), isNull);
    expect(
      goalUserVoiceHistory([
        DateTime(2026, 8, 18, 9),
        DateTime(2026, 11, 2, 23, 59),
        DateTime(2025, 12, 31, 0, 1),
      ]),
      {
        'checkIns': 3,
        'firstLocalDay': '2025-12-31',
        'lastLocalDay': '2026-11-02',
      },
    );
  });

  test('a recording without a transcript is counted apart from the '
      'check-ins with words, with when the latest was made', () {
    final first = DateTime(2026, 8, 17, 23, 40);
    final latest = DateTime(2026, 8, 18, 7, 5);

    // Alone: the goal has a check-in, and nothing of it can be read.
    expect(goalUserVoiceHistory(const [], withoutTranscript: [latest, first]), {
      'checkIns': 0,
      'recordingsWithoutTranscript': {
        'count': 2,
        'lastRecordedAtLocal': latest.toIso8601String(),
      },
    });
    // Beside check-ins with words, it never joins their count.
    expect(
      goalUserVoiceHistory(
        [DateTime(2026, 8, 18, 9)],
        withoutTranscript: [first],
      ),
      {
        'checkIns': 1,
        'firstLocalDay': '2026-08-18',
        'lastLocalDay': '2026-08-18',
        'recordingsWithoutTranscript': {
          'count': 1,
          'lastRecordedAtLocal': first.toIso8601String(),
        },
      },
    );
  });

  group("a check-in in the user's own words", () {
    GoalCheckInSummary standIn(String text) => goalOwnWordsCheckIn(
      GoalCheckInSource(entryId: 'audio-1', recordedAt: base, text: text),
      id: 'summary-id',
      sourceDigest: 'digest-of-the-words',
    );

    test('reads as what was said, under the id and digest its summary '
        'would carry', () {
      const said = 'Counted the colony twice and lost track at the ice shelf.';
      final summary = standIn(said);

      expect(summary.id, 'summary-id');
      expect(summary.sourceDigest, 'digest-of-the-words');
      expect(goalUserVoiceEntry(summary), {
        'recordedAtLocal': base.toLocal().toIso8601String(),
        'sourceEntryId': 'audio-1',
        'ownWords': said,
      });
    });

    test('is cut to its budget, so one long recording cannot take the '
        'whole slice', () {
      final long = List.filled(2000, 'waddle').join(' ');
      final words = goalUserVoiceEntry(standIn(long))['ownWords']! as String;

      expect(words, endsWith('…'));
      expect(
        TextChunker.estimateTokens(words),
        lessThanOrEqualTo(goalOwnWordsTokenBudget),
      );
      // Cut, not dropped: most of the budget is the user's words.
      expect(
        TextChunker.estimateTokens(words),
        greaterThan(goalOwnWordsTokenBudget ~/ 2),
      );
    });

    test('a distilled summary keeps its own shape', () {
      final entry = goalUserVoiceEntry(summary('a', base));

      expect(entry['whatHappened'], 'Walked after lunch.');
      expect(entry.containsKey('ownWords'), isFalse);
    });
  });

  group('the days an entry is about', () {
    test('are told as local calendar days when its words name any, and left '
        'out when they name none', () {
      final named = GoalCheckInSummary(
        id: 'a',
        sourceEntryId: 'entry-a',
        recordedAt: base,
        whatHappened: 'Swam on Sunday.',
        aboutDays: [DateTime(2026, 8, 16)],
      );

      expect(goalUserVoiceEntry(named)['aboutLocalDays'], ['2026-08-16']);
      expect(
        goalUserVoiceEntry(summary('b', base)).containsKey('aboutLocalDays'),
        isFalse,
      );
    });

    test('a recording the user filed under a day is about that day, also '
        'when it reaches the coach in its own words', () {
      final standIn = goalOwnWordsCheckIn(
        GoalCheckInSource(
          entryId: 'audio-1',
          recordedAt: base,
          text: 'Did the long swim.',
          filedDay: DateTime.utc(2026, 8, 16),
        ),
        id: 'summary-id',
        sourceDigest: 'digest',
      );

      expect(goalUserVoiceEntry(standIn)['aboutLocalDays'], ['2026-08-16']);
    });

    test('the policy says what they mean', () {
      expect(
        goalUserVoiceInterpretationPolicy,
        allOf(
          contains('aboutLocalDays are the days an entry says it is about'),
          contains('without them it is about the day it was recorded'),
        ),
      );
    });
  });

  test('the interpretation policy states what the voice may not do', () {
    // Without it, a model weighing "I felt great about it" against a measured
    // miss will sometimes pick the feeling.
    expect(
      goalUserVoiceInterpretationPolicy,
      contains('never override deterministic'),
    );
    // And a recording it cannot read yet is neither an empty check-in nor a
    // day without one.
    expect(goalUserVoiceInterpretationPolicy, contains('never call it empty'));
    expect(
      goalUserVoiceInterpretationPolicy,
      contains('never say the user did not check in'),
    );
  });
}
