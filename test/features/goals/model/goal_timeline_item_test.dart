import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';

void main() {
  final start = DateTime(2026, 8, 18, 9);

  Metadata meta(String id, {required DateTime to}) => Metadata(
    id: id,
    createdAt: start,
    updatedAt: start,
    dateFrom: start,
    dateTo: to,
  );

  group('goalCheckInTimeSpent', () {
    test("is the entry's own span", () {
      final entry = JournalEntry(
        meta: meta('n', to: start.add(const Duration(minutes: 3, seconds: 20))),
        entryText: const EntryText(plainText: 'Walked.'),
      );
      expect(
        goalCheckInTimeSpent(entry),
        const Duration(minutes: 3, seconds: 20),
      );
    });

    test('a span stored backwards is no time, never negative', () {
      final entry = JournalEntry(
        meta: meta('n', to: start.subtract(const Duration(minutes: 2))),
        entryText: const EntryText(plainText: 'Walked.'),
      );
      expect(goalCheckInTimeSpent(entry), Duration.zero);
    });
  });

  group('the day a check-in is about', () {
    JournalAudio audio({DateTime? referencedDay}) => JournalAudio(
      meta: meta('a', to: start.add(const Duration(seconds: 30))),
      data: AudioData(
        dateFrom: start,
        dateTo: start.add(const Duration(seconds: 30)),
        audioFile: 'a.m4a',
        audioDirectory: '/audio/',
        duration: const Duration(seconds: 30),
        referencedDay: referencedDay,
      ),
    );

    test('is the day it was made on when nothing else is filed', () {
      final checkIn = GoalAudioCheckIn(audio());

      expect(checkIn.referencedDay, isNull);
      expect(checkIn.day, DateTime(2026, 8, 18));
      expect(checkIn.backfilled, isFalse);
    });

    test('is the filed calendar day, read by its date and not as an '
        'instant, so no time zone moves it', () {
      final checkIn = GoalAudioCheckIn(
        audio(referencedDay: DateTime.utc(2026, 8, 16)),
      );

      expect(checkIn.referencedDay, DateTime(2026, 8, 16));
      expect(checkIn.day, DateTime(2026, 8, 16));
      expect(checkIn.backfilled, isTrue);
      // When it was made is untouched.
      expect(checkIn.at, start);
    });

    test('filed under the day it was made is not a backfill', () {
      final checkIn = GoalAudioCheckIn(
        audio(referencedDay: DateTime.utc(2026, 8, 18)),
      );

      expect(checkIn.day, DateTime(2026, 8, 18));
      expect(checkIn.backfilled, isFalse);
    });

    test('a written check-in is always on the day it was written', () {
      final written = GoalTextCheckIn(
        JournalEntry(
          meta: meta('t', to: start),
          entryText: const EntryText(plainText: 'Walked.'),
        ),
      );

      expect(written.day, DateTime(2026, 8, 18));
    });

    test('an entry stored before the field existed reads as its own day, '
        'and the field is left out of what is stored', () {
      Map<String, dynamic> stored(JournalAudio entry) =>
          jsonDecode(jsonEncode(entry)) as Map<String, dynamic>;
      final json = stored(audio());

      expect(
        (json['data'] as Map<String, dynamic>).containsKey('referencedDay'),
        isFalse,
      );
      final restored = JournalEntity.fromJson(json) as JournalAudio;
      expect(restored.data.referencedDay, isNull);
      expect(GoalAudioCheckIn(restored).day, DateTime(2026, 8, 18));

      final filed = JournalEntity.fromJson(
        stored(audio(referencedDay: DateTime.utc(2026, 8, 16))),
      ) as JournalAudio;
      expect(filed.data.referencedDay, DateTime.utc(2026, 8, 16));
    });
  });

  test('spoken and written check-ins both report their span', () {
    final audio = JournalAudio(
      meta: meta('a', to: start.add(const Duration(seconds: 95))),
      data: AudioData(
        dateFrom: start,
        dateTo: start.add(const Duration(seconds: 95)),
        audioFile: 'a.m4a',
        audioDirectory: '/audio/',
        duration: const Duration(seconds: 95),
      ),
    );
    final text = JournalEntry(
      meta: meta('t', to: start.add(const Duration(minutes: 4))),
      entryText: const EntryText(plainText: 'Packed the gym bag.'),
    );

    final GoalCheckIn spoken = GoalAudioCheckIn(audio);
    final GoalCheckIn written = GoalTextCheckIn(text);

    expect(spoken.entity, same(audio));
    expect(spoken.timeSpent, const Duration(seconds: 95));
    expect(written.entity, same(text));
    expect(written.timeSpent, const Duration(minutes: 4));
  });
}
