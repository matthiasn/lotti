import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';

extension on GoalCheckInSummary {
  GoalCheckInSummary copyWithDigest(String digest) => GoalCheckInSummary(
    id: id,
    sourceEntryId: sourceEntryId,
    recordedAt: recordedAt,
    whatHappened: whatHappened,
    committedTo: committedTo,
    blockers: blockers,
    mood: mood,
    asks: asks,
    sourceDigest: digest,
  );
}

void main() {
  final recordedAt = DateTime.utc(2026, 8, 18, 14, 20);

  GoalCheckInSummary summary({
    String? committedTo = 'take the long route home',
    String? blockers,
    String? mood,
    String? asks,
  }) => GoalCheckInSummary(
    id: 'goal-1:audio-1',
    sourceEntryId: 'audio-1',
    recordedAt: recordedAt,
    whatHappened: 'Skipped the lunch walk.',
    committedTo: committedTo,
    blockers: blockers,
    mood: mood,
    asks: asks,
  );

  group('round trip', () {
    test('survives content encoding with every slot intact', () {
      final original = summary(
        blockers: 'back-to-back calls',
        mood: 'a bit flat',
        asks: 'remind me at four',
      );

      final restored = GoalCheckInSummary.fromContent(
        original.id,
        original.toContent(),
      );

      expect(restored, isNotNull);
      expect(restored!.sourceEntryId, 'audio-1');
      // The date is what makes a commitment quotable back to the user.
      expect(restored.recordedAt, recordedAt);
      expect(restored.whatHappened, 'Skipped the lunch walk.');
      expect(restored.committedTo, 'take the long route home');
      expect(restored.blockers, 'back-to-back calls');
      expect(restored.mood, 'a bit flat');
      expect(restored.asks, 'remind me at four');
    });

    test('keeps absent slots absent rather than inventing them', () {
      final restored = GoalCheckInSummary.fromContent(
        'id',
        summary(committedTo: null).toContent(),
      );

      expect(restored!.committedTo, isNull);
      expect(restored.blockers, isNull);
    });

    test("a stand-in in the user's own words is never stored as one", () {
      final standIn = GoalCheckInSummary(
        id: 'goal-1:audio-1',
        sourceEntryId: 'audio-1',
        recordedAt: recordedAt,
        whatHappened: 'Skipped the lunch walk.',
        ownWords: true,
      );

      // A summary is the distilled record by default; only the wake that
      // builds a stand-in marks it, and the mark does not travel.
      expect(summary().ownWords, isFalse);
      expect(standIn.toContent().containsKey('ownWords'), isFalse);
      expect(
        GoalCheckInSummary.fromContent('id', standIn.toContent())!.ownWords,
        isFalse,
      );
    });
  });

  group('the days a check-in is about', () {
    GoalCheckInSummary about(List<DateTime> days) => GoalCheckInSummary(
      id: 'goal-1:audio-1',
      sourceEntryId: 'audio-1',
      recordedAt: recordedAt,
      whatHappened: 'Walked on Sunday and on Monday.',
      aboutDays: days,
    );

    test('survive storage as calendar days', () {
      final original = about([DateTime(2026, 8, 16), DateTime(2026, 8, 17)]);

      expect(original.toContent()['aboutDays'], ['2026-08-16', '2026-08-17']);
      expect(
        GoalCheckInSummary.fromContent(
          original.id,
          jsonDecode(jsonEncode(original.toContent())) as Map<String, Object?>,
        )!.aboutDays,
        original.aboutDays,
      );
    });

    test('are left out of what is stored when the words name none, and a '
        'summary stored before the field existed reads as naming none', () {
      final content = summary().toContent();

      expect(content.containsKey('aboutDays'), isFalse);
      expect(
        GoalCheckInSummary.fromContent('goal-1:audio-1', content)!.aboutDays,
        isEmpty,
      );
    });

    test('are read once each, oldest first, and anything that is no day is '
        'left out rather than failing the read', () {
      expect(
        goalAboutDays([
          '2026-08-17',
          'yesterday',
          '2026-08-16',
          '2026-08-17',
          '2026-02-31',
          17,
          null,
        ]),
        [DateTime(2026, 8, 16), DateTime(2026, 8, 17)],
      );
      for (final value in <Object?>[
        null,
        '2026-08-17',
        7,
        const <String, Object?>{},
      ]) {
        expect(goalAboutDays(value), isEmpty, reason: '$value');
      }
    });

    test('filedUnder adds the day the check-in is filed under, keeping '
        'every slot and the days its words name', () {
      final original = GoalCheckInSummary(
        id: 'goal-1:audio-1',
        sourceEntryId: 'audio-1',
        recordedAt: recordedAt,
        whatHappened: 'Walked.',
        committedTo: 'walk again',
        blockers: 'rain',
        mood: 'glad',
        asks: 'remind me',
        sourceDigest: 'digest',
        ownWords: true,
        aboutDays: [DateTime(2026, 8, 17)],
      );

      final filed = original.filedUnder(DateTime.utc(2026, 8, 15));

      expect(filed.aboutDays, [DateTime(2026, 8, 15), DateTime(2026, 8, 17)]);
      expect(filed.toContent()..remove('aboutDays'), {
        ...original.toContent()..remove('aboutDays'),
      });
      expect(filed.ownWords, isTrue);
      expect(filed.id, original.id);
    });

    test('filedUnder changes nothing without a filed day, or for a day the '
        'words already name', () {
      final original = about([DateTime(2026, 8, 17)]);

      expect(original.filedUnder(null), same(original));
      expect(original.filedUnder(DateTime.utc(2026, 8, 17)), same(original));
    });
  });

  group('decoding a payload that cannot be trusted', () {
    Map<String, Object?> content({
      Object? source = 'audio-1',
      Object? happened = 'Walked.',
      Object? at = '2026-08-18T14:20:00.000Z',
    }) => <String, Object?>{
      'sourceEntryId': source,
      'whatHappened': happened,
      'recordedAt': at,
    };

    test('a payload with no source entry is refused', () {
      // Without it the summary cannot be traced back to the user's own words,
      // which is the whole contract.
      expect(
        GoalCheckInSummary.fromContent('id', content(source: null)),
        isNull,
      );
      expect(GoalCheckInSummary.fromContent('id', content(source: 42)), isNull);
    });

    test('a payload with no record of what happened is refused', () {
      expect(
        GoalCheckInSummary.fromContent('id', content(happened: null)),
        isNull,
      );
    });

    test('an unparseable date is refused rather than defaulted', () {
      // Defaulting would date a commitment to the epoch and let the agent
      // quote it as if the user had just said it.
      expect(
        GoalCheckInSummary.fromContent('id', content(at: 'not a date')),
        isNull,
      );
      expect(GoalCheckInSummary.fromContent('id', content(at: null)), isNull);
    });

    test('a malformed optional slot is ignored, not thrown', () {
      // These arrive over sync from a peer on a different build. A direct cast
      // threw, and because the workflow reads every summary in one pass that
      // single bad value cost the wake ALL of its user voice.
      final restored = GoalCheckInSummary.fromContent('id', {
        ...content(),
        'committedTo': 42,
        'blockers': <String, Object?>{'unexpected': 'shape'},
      });

      expect(restored, isNotNull);
      expect(restored!.whatHappened, 'Walked.');
      expect(restored.committedTo, isNull);
      expect(restored.blockers, isNull);
    });

    test('a well-formed payload decodes', () {
      expect(GoalCheckInSummary.fromContent('id', content()), isNotNull);
    });

    test('the source fingerprint round-trips', () {
      // It is what tells a re-transcription from a check-in already handled.
      final restored = GoalCheckInSummary.fromContent(
        'id',
        summary().copyWithDigest('abc123').toContent(),
      );
      expect(restored!.sourceDigest, 'abc123');
    });
  });

  group('properties', () {
    final slot = glados.any.choose<String?>([
      null,
      '',
      'Walk the loop.',
      'ü\n"x"',
    ]);
    final instant = glados.any.combine2(
      glados.any.intInRange(0, 3 * 365 * 24 * 60),
      glados.any.bool,
      (int minutes, bool utc) {
        final t = DateTime.utc(2025).add(
          Duration(minutes: minutes, microseconds: minutes * 7 % 1000000),
        );
        return utc ? t : t.toLocal();
      },
    );

    glados.Glados3(
      instant,
      glados.any.combine5(
        slot,
        slot,
        slot,
        slot,
        slot,
        (
          String? committedTo,
          String? blockers,
          String? mood,
          String? asks,
          String? digest,
        ) => [committedTo, blockers, mood, asks, digest],
      ),
      glados.any.choose(['Counted the colony.', '']),
      glados.ExploreConfig(numRuns: 200),
    ).test(
      'fromContent(toContent(s)) restores every field',
      (recordedAt, slots, whatHappened) {
        final original = GoalCheckInSummary(
          id: 'summary-1',
          sourceEntryId: 'entry-1',
          recordedAt: recordedAt,
          whatHappened: whatHappened,
          committedTo: slots[0],
          blockers: slots[1],
          mood: slots[2],
          asks: slots[3],
          sourceDigest: slots[4],
        );
        final wire = jsonDecode(
          jsonEncode(original.toContent()),
        ) as Map<String, Object?>;
        final read = GoalCheckInSummary.fromContent('summary-1', wire)!;

        expect(read.recordedAt, recordedAt);
        expect(read.recordedAt.isUtc, recordedAt.isUtc);
        expect(read.toContent(), original.toContent());
      },
      tags: 'glados',
    );

    // A peer on another build may send any type in any field.
    final junk = glados.any.choose<Object?>([
      null,
      7,
      'text',
      '2026-08-11T10:00:00Z',
      false,
      const <Object?>[],
      const <String, Object?>{},
    ]);
    final key = glados.any.choose([
      'sourceEntryId',
      'recordedAt',
      'whatHappened',
      'committedTo',
      'sourceDigest',
    ]);

    glados.Glados(
      glados.any.map(key, junk),
      glados.ExploreConfig(numRuns: 200),
    ).test(
      'fromContent never throws on malformed content',
      (content) {
        expect(
          () => GoalCheckInSummary.fromContent('summary-1', content),
          returnsNormally,
        );
      },
      tags: 'glados',
    );
  });
}
