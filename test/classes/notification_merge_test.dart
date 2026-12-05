import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/notification_entity.dart';
import 'package:lotti/classes/notification_merge.dart';
import 'package:lotti/classes/vector_clock.dart';

import 'notification_merge_test_helpers.dart';

void main() {
  group('NotificationMerge', () {
    test('identical content keeps a stable full-snapshot owner', () {
      final first = buildNotification(
        id: 'same-content',
        originatingHostId: 'host-a',
      );
      final second = first.copyWithMeta(
        first.meta.copyWith(originatingHostId: 'host-z'),
      );
      expect(NotificationMerge.mergeFull(first, second), second);
      expect(NotificationMerge.mergeFull(second, first), second);
    });

    test('a version that follows the other wins whatever the wall clocks '
        'say, so a fast-clock peer cannot outrank a later reword', () {
      final template = buildNotification(
        id: 'reworded',
        title: 'Template title',
        updatedAt: DateTime.utc(2026, 5, 17, 23),
        vectorClock: const VectorClock({'fast-host': 1}),
      );
      final reword = buildNotification(
        id: 'reworded',
        title: 'The agent reworded this',
        updatedAt: DateTime.utc(2026, 5, 17, 9),
        vectorClock: const VectorClock({'fast-host': 1, 'agent-host': 1}),
      );

      expect(
        NotificationMerge.mergeFull(template, reword).title,
        'The agent reworded this',
      );
      expect(
        NotificationMerge.mergeFull(reword, template).title,
        'The agent reworded this',
      );
    });

    test('a state patch that arrives before the reword cannot keep the '
        'template words', () {
      final template = buildNotification(
        id: 'state-first',
        title: 'Template title',
        updatedAt: DateTime.utc(2026, 5, 17, 23),
        vectorClock: const VectorClock({'agent-host': 1}),
      );
      final reword = buildNotification(
        id: 'state-first',
        title: 'The agent reworded this',
        updatedAt: DateTime.utc(2026, 5, 17, 9),
        vectorClock: const VectorClock({'agent-host': 2}),
      );
      // The agent host marks the reworded row seen; that patch reaches the
      // peer while the peer still holds the template.
      final seenTemplate = NotificationMerge.mergeState(
        template,
        seenAt: DateTime.utc(2026, 5, 17, 10),
        vectorClock: const VectorClock({'agent-host': 3}),
      );
      expect(
        seenTemplate.meta.contentVectorClock,
        const VectorClock({'agent-host': 1}),
      );

      for (final merged in [
        NotificationMerge.mergeFull(seenTemplate, reword),
        NotificationMerge.mergeFull(reword, seenTemplate),
      ]) {
        expect(merged.title, 'The agent reworded this');
        expect(merged.meta.seenAt, DateTime.utc(2026, 5, 17, 10));
        expect(merged.meta.vectorClock, const VectorClock({'agent-host': 3}));
        expect(
          merged.meta.contentVectorClock,
          const VectorClock({'agent-host': 2}),
        );
      }
    });

    test('a row without a content clock ranks below any with one, whatever '
        'the timestamps say', () {
      final legacy = buildNotification(
        id: 'legacy',
        title: 'Legacy words',
        updatedAt: DateTime.utc(2026, 5, 17, 23),
        vectorClock: const VectorClock({'host-a': 5}),
        legacyContent: true,
      );
      final reword = buildNotification(
        id: 'legacy',
        title: 'Reworded',
        updatedAt: DateTime.utc(2026, 5, 17, 9),
        vectorClock: const VectorClock({'host-a': 1}),
      );

      for (final merged in [
        NotificationMerge.mergeFull(legacy, reword),
        NotificationMerge.mergeFull(reword, legacy),
      ]) {
        expect(merged.title, 'Reworded');
        expect(
          merged.meta.contentVectorClock,
          const VectorClock({'host-a': 1}),
        );
      }
    });

    test('the merge keeps the winning content clock, not a union of both', () {
      final earlier = buildNotification(
        id: 'kept',
        title: 'Earlier',
        updatedAt: DateTime.utc(2026, 5, 17, 9),
        vectorClock: const VectorClock({'host-a': 1}),
      );
      final later = buildNotification(
        id: 'kept',
        title: 'Later',
        updatedAt: DateTime.utc(2026, 5, 17, 10),
        vectorClock: const VectorClock({'host-b': 1}),
      );

      final merged = NotificationMerge.mergeFull(earlier, later);

      expect(merged.title, 'Later');
      expect(merged.meta.contentVectorClock, const VectorClock({'host-b': 1}));
      expect(
        merged.meta.vectorClock,
        const VectorClock({'host-a': 1, 'host-b': 1}),
      );
      expect(NotificationMerge.mergeFull(merged, earlier).title, 'Later');
    });

    test('three versions settle on the same content in every order of '
        'arrival', () {
      // A runs a fast wall clock; B is concurrent with it; C follows A.
      final a = buildNotification(
        id: 'three',
        title: 'A',
        updatedAt: DateTime.utc(2026, 5, 17, 23),
        vectorClock: const VectorClock({'a': 1}),
      );
      final b = buildNotification(
        id: 'three',
        title: 'B',
        updatedAt: DateTime.utc(2026, 5, 17, 12),
        vectorClock: const VectorClock({'b': 1}),
      );
      final c = buildNotification(
        id: 'three',
        title: 'C',
        updatedAt: DateTime.utc(2026, 5, 17, 9),
        vectorClock: const VectorClock({'a': 1, 'c': 1}),
      );
      final orders = [
        [a, b, c],
        [a, c, b],
        [b, a, c],
        [b, c, a],
        [c, a, b],
        [c, b, a],
      ];

      final titles = {
        for (final order in orders)
          NotificationMerge.mergeFull(
            NotificationMerge.mergeFull(order[0], order[1]),
            order[2],
          ).title,
      };

      expect(titles, {'C'});
    });

    test('a malformed content clock ranks like none', () {
      final malformed = buildNotification(
        id: 'malformed',
        title: 'Malformed but later',
        updatedAt: DateTime.utc(2026, 5, 17, 10),
        vectorClock: const VectorClock({'host-a': 1}),
        contentVectorClock: const VectorClock({'host-a': -1}),
      );
      final ordered = buildNotification(
        id: 'malformed',
        title: 'Earlier',
        updatedAt: DateTime.utc(2026, 5, 17, 9),
        vectorClock: const VectorClock({'host-a': 2}),
      );

      expect(NotificationMerge.mergeFull(ordered, malformed).title, 'Earlier');
      expect(NotificationMerge.mergeFull(malformed, ordered).title, 'Earlier');
    });

    test('concurrent versions still fall back to the timestamp', () {
      final earlier = buildNotification(
        id: 'concurrent',
        title: 'Earlier',
        updatedAt: DateTime.utc(2026, 5, 17, 9),
        vectorClock: const VectorClock({'host-a': 1}),
      );
      final later = buildNotification(
        id: 'concurrent',
        title: 'Later',
        updatedAt: DateTime.utc(2026, 5, 17, 10),
        vectorClock: const VectorClock({'host-b': 1}),
      );

      expect(NotificationMerge.mergeFull(earlier, later).title, 'Later');
      expect(NotificationMerge.mergeFull(later, earlier).title, 'Later');
    });

    test('a lifecycle patch cannot change the equal-time content winner '
        '(NotificationReplication ContentConverged)', () {
      final first = buildNotification(
        id: 'content-state-fork',
        title: 'A reminder',
        originatingHostId: 'host-a',
        vectorClock: const VectorClock({'host-a': 1}),
      );
      final second = buildNotification(
        id: first.id,
        title: 'Z reminder',
        originatingHostId: 'host-b',
        vectorClock: const VectorClock({'host-b': 1}),
      );
      final seenAt = DateTime.utc(2026, 5, 17, 10);
      NotificationEntity markSeen(NotificationEntity row) =>
          NotificationMerge.mergeState(
            row,
            seenAt: seenAt,
            originatingHostId: 'host-z',
            vectorClock: const VectorClock({'host-z': 1}),
          );
      final stateThenContent = NotificationMerge.mergeFull(
        markSeen(first),
        second,
      );
      final contentThenState = markSeen(
        NotificationMerge.mergeFull(first, second),
      );
      for (final row in [stateThenContent, contentThenState]) {
        expectContentMatches(row, second);
        expect(row.meta.seenAt, seenAt);
        expect(
          row.meta.vectorClock,
          const VectorClock({'host-a': 1, 'host-b': 1, 'host-z': 1}),
        );
        expectContentMatches(NotificationMerge.mergeFull(row, first), second);
        expectContentMatches(markSeen(row), second);
      }
    });

    test(
      'mergeFull breaks an equal-updatedAt tie on list content the same way '
      'on both devices',
      () {
        NotificationEntity habits(List<String> ids, String host) =>
            NotificationEntity.habitAutoCompleted(
              meta: NotificationMeta(
                id: 'habits-tie',
                createdAt: DateTime.utc(2026, 5, 17, 8),
                updatedAt: DateTime.utc(2026, 5, 17, 9),
                scheduledFor: DateTime.utc(2026, 5, 17, 12),
                vectorClock: VectorClock({host: 1}),
                originatingHostId: host,
              ),
              linkedHabitIds: ids,
              dayKey: '2026-05-17',
              title: 'Habits done',
              body: 'Waddle walk and fish count',
            );
        final local = habits(['habit-fish-count'], 'host-a');
        final remote = habits(['habit-waddle-walk'], 'host-b');

        final onLocal = NotificationMerge.mergeFull(local, remote);
        final onRemote = NotificationMerge.mergeFull(remote, local);

        expect(
          (onLocal as HabitAutoCompletedNotification).linkedHabitIds,
          ['habit-waddle-walk'],
        );
        expect(onRemote, onLocal);
      },
    );

    test('mergeState preserves vector clock when patch clock is null', () {
      final base = buildNotification(
        id: 'state-null-clock',
      );

      final merged = NotificationMerge.mergeState(
        base,
        seenAt: DateTime.utc(2026, 5, 17, 10),
      );

      expect(merged.meta.vectorClock, const VectorClock({'base': 1}));
      expect(merged.meta.seenAt, DateTime.utc(2026, 5, 17, 10));
    });

    glados.Glados(
      glados.any.notificationStateMergeScenario,
      glados.ExploreConfig(numRuns: 160),
    ).test(
      'mergeState keeps earliest state fields and merged clocks',
      (scenario) {
        final firstThenSecond = NotificationMerge.mergeState(
          NotificationMerge.mergeState(
            scenario.base,
            seenAt: scenario.first.seenAt,
            actedOnAt: scenario.first.actedOnAt,
            deletedAt: scenario.first.deletedAt,
            vectorClock: scenario.first.vectorClock,
            originatingHostId: scenario.first.originatingHostId,
          ),
          seenAt: scenario.second.seenAt,
          actedOnAt: scenario.second.actedOnAt,
          deletedAt: scenario.second.deletedAt,
          vectorClock: scenario.second.vectorClock,
          originatingHostId: scenario.second.originatingHostId,
        );
        final secondThenFirst = NotificationMerge.mergeState(
          NotificationMerge.mergeState(
            scenario.base,
            seenAt: scenario.second.seenAt,
            actedOnAt: scenario.second.actedOnAt,
            deletedAt: scenario.second.deletedAt,
            vectorClock: scenario.second.vectorClock,
            originatingHostId: scenario.second.originatingHostId,
          ),
          seenAt: scenario.first.seenAt,
          actedOnAt: scenario.first.actedOnAt,
          deletedAt: scenario.first.deletedAt,
          vectorClock: scenario.first.vectorClock,
          originatingHostId: scenario.first.originatingHostId,
        );
        final firstOnce = NotificationMerge.mergeState(
          scenario.base,
          seenAt: scenario.first.seenAt,
          actedOnAt: scenario.first.actedOnAt,
          deletedAt: scenario.first.deletedAt,
          vectorClock: scenario.first.vectorClock,
          originatingHostId: scenario.first.originatingHostId,
        );
        final firstTwice = NotificationMerge.mergeState(
          firstOnce,
          seenAt: scenario.first.seenAt,
          actedOnAt: scenario.first.actedOnAt,
          deletedAt: scenario.first.deletedAt,
          vectorClock: scenario.first.vectorClock,
          originatingHostId: scenario.first.originatingHostId,
        );

        expectStateAndClock(
          firstThenSecond,
          scenario.expectedSeenAt,
          scenario.expectedActedOnAt,
          scenario.expectedDeletedAt,
          scenario.expectedStateVectorClock,
          reason: '$scenario',
        );
        expectStateAndClock(
          secondThenFirst,
          scenario.expectedSeenAt,
          scenario.expectedActedOnAt,
          scenario.expectedDeletedAt,
          scenario.expectedStateVectorClock,
          reason: '$scenario',
        );
        expectContentMatches(firstThenSecond, scenario.base);
        expectContentMatches(secondThenFirst, scenario.base);
        expect(
          NotificationMerge.same(firstOnce, firstTwice),
          isTrue,
          reason: '$scenario',
        );
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.notificationFullMergeScenario,
      glados.ExploreConfig(numRuns: 180),
    ).test(
      'mergeFull is deterministic and merges independent state',
      (scenario) {
        final forward = NotificationMerge.mergeFull(
          scenario.existing,
          scenario.incoming,
        );
        final reverse = NotificationMerge.mergeFull(
          scenario.incoming,
          scenario.existing,
        );
        final idempotent = NotificationMerge.mergeFull(
          forward,
          scenario.incoming,
        );

        expect(
          NotificationMerge.same(forward, reverse),
          isTrue,
          reason: '$scenario',
        );
        expect(
          NotificationMerge.same(forward, idempotent),
          isTrue,
          reason: '$scenario',
        );
        expectStateAndClock(
          forward,
          scenario.expectedSeenAt,
          scenario.expectedActedOnAt,
          scenario.expectedDeletedAt,
          scenario.expectedFullVectorClock,
          reason: '$scenario',
        );

        final expectedWinner = scenario.expectedContentWinner;
        if (expectedWinner != null) {
          expectContentMatches(forward, expectedWinner);
          expect(
            forward.meta.originatingHostId,
            expectedWinner.meta.originatingHostId,
            reason: '$scenario',
          );
        }
      },
      tags: 'glados',
    );

    test(
      'earliestNonNull returns the same value in either order for one '
      'instant written in UTC and in local time',
      () {
        final utc = DateTime.utc(2026, 5, 17, 9);
        final local = utc.toLocal();

        expect(NotificationMerge.earliestNonNull(utc, local), utc);
        expect(NotificationMerge.earliestNonNull(local, utc), utc);
      },
    );

    group('earliestNonNull — algebraic properties', () {
      DateTime? fromSlot(int slot) =>
          slot == 0 ? null : DateTime.utc(2026, 5, 17, 9, slot % 60);

      glados.Glados2<int, int>(
        glados.IntAnys(glados.any).intInRange(0, 60),
        glados.IntAnys(glados.any).intInRange(0, 60),
        glados.ExploreConfig(numRuns: 150),
      ).test(
        'commutative, idempotent, null-identity, and result-membership',
        (slotA, slotB) {
          final a = fromSlot(slotA);
          final b = fromSlot(slotB);

          final ab = NotificationMerge.earliestNonNull(a, b);
          final ba = NotificationMerge.earliestNonNull(b, a);
          expect(ab, ba, reason: 'commutativity a=$a b=$b');

          expect(NotificationMerge.earliestNonNull(a, a), a, reason: 'idem');
          expect(NotificationMerge.earliestNonNull(a, null), a);
          expect(NotificationMerge.earliestNonNull(null, b), b);

          // Result is always one of the inputs, and ≤ each non-null input.
          expect(ab == a || ab == b, isTrue);
          if (ab != null) {
            if (a != null) expect(ab.isAfter(a), isFalse);
            if (b != null) expect(ab.isAfter(b), isFalse);
          }
        },
        tags: 'glados',
      );

      glados.Glados3<int, int, int>(
        glados.IntAnys(glados.any).intInRange(0, 60),
        glados.IntAnys(glados.any).intInRange(0, 60),
        glados.IntAnys(glados.any).intInRange(0, 60),
        glados.ExploreConfig(numRuns: 150),
      ).test(
        'associative across three operands',
        (slotA, slotB, slotC) {
          final a = fromSlot(slotA);
          final b = fromSlot(slotB);
          final c = fromSlot(slotC);

          expect(
            NotificationMerge.earliestNonNull(
              NotificationMerge.earliestNonNull(a, b),
              c,
            ),
            NotificationMerge.earliestNonNull(
              a,
              NotificationMerge.earliestNonNull(b, c),
            ),
            reason: 'a=$a b=$b c=$c',
          );
        },
        tags: 'glados',
      );
    });
  });
}
