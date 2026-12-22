import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';

void main() {
  test('a check-in source carries the words and the moment they were said', () {
    final source = GoalCheckInSource(
      entryId: 'audio-1',
      recordedAt: DateTime.utc(2026, 8, 18, 14, 20),
      text: 'Skipped the lunch walk.',
    );

    // The moment matters as much as the words: the agent quotes commitments
    // back by date, so this is the instant the user spoke — not the instant
    // the summary was written.
    expect(source.entryId, 'audio-1');
    expect(source.recordedAt, DateTime.utc(2026, 8, 18, 14, 20));
    expect(source.text, 'Skipped the lunch walk.');
    expect(source.hasWords, isTrue);
  });

  test('two readings of a check-in agree while the words and the day they '
      'were said on stand: what a summary works its days out from', () {
    GoalCheckInSource read({
      String text = 'Walked yesterday.',
      DateTime? recordedAt,
      DateTime? filedDay,
    }) => GoalCheckInSource(
      entryId: 'audio-1',
      recordedAt: recordedAt ?? DateTime(2026, 8, 18, 14, 20),
      text: text,
      filedDay: filedDay,
    );

    expect(read().sameWordsAndDay(read()), isTrue);
    // A new time on the same day leaves "yesterday" where it was, and so
    // does the day it is filed under.
    expect(
      read().sameWordsAndDay(read(recordedAt: DateTime(2026, 8, 18, 23, 59))),
      isTrue,
    );
    expect(
      read().sameWordsAndDay(read(filedDay: DateTime.utc(2026, 8, 17))),
      isTrue,
    );
    expect(read().sameWordsAndDay(read(text: 'Walked today.')), isFalse);
    // The local day, whatever zone the instants are given in: the same
    // evening and the next morning share a UTC date east of Greenwich.
    expect(
      read(recordedAt: DateTime(2026, 8, 18, 23, 30).toUtc()).sameWordsAndDay(
        read(recordedAt: DateTime(2026, 8, 19, 0, 30).toUtc()),
      ),
      isFalse,
    );
    expect(
      read(recordedAt: DateTime(2026, 8, 18, 0, 30).toUtc()).sameWordsAndDay(
        read(recordedAt: DateTime(2026, 8, 18, 23, 30)),
      ),
      isTrue,
    );
    expect(
      read().sameWordsAndDay(read(recordedAt: DateTime(2026, 8, 19, 0, 5))),
      isFalse,
    );
  });

  test('a recording with no transcript yet is a check-in without words', () {
    final source = GoalCheckInSource(
      entryId: 'audio-2',
      recordedAt: DateTime.utc(2026, 8, 18, 14, 25),
      text: '',
    );

    expect(source.hasWords, isFalse);
  });
}
