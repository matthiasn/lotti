import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/features/github/domain/pull_request_write_rule.dart';

import '../pull_request_fixtures.dart';

void main() {
  final restampSeconds = pullRequestRestampAfter.inSeconds;

  bool writes({
    required PullRequestSnapshot observation,
    PullRequestSnapshot? stored,
    bool deleted = false,
  }) => shouldWritePullRequestObservation(
    prEntry(clock: {'a': 1}, snapshot: stored, deleted: deleted),
    observation,
  );

  test('the first observation is always written', () {
    expect(writes(observation: prSnapshot()), isTrue);
  });

  test('a newer, changed observation is written', () {
    expect(
      writes(
        stored: prSnapshot(),
        observation: prSnapshot(
          second: 5,
          checks: PullRequestCheckRollup.failing,
        ),
      ),
      isTrue,
    );
  });

  test(
    'an unchanged observation is not written until the stored stamp is '
    'old: every write notifies the task, and would wake its agent',
    () {
      expect(
        writes(
          stored: prSnapshot(),
          observation: prSnapshot(second: restampSeconds - 1),
        ),
        isFalse,
      );
      expect(
        writes(
          stored: prSnapshot(),
          observation: prSnapshot(second: restampSeconds),
        ),
        isTrue,
      );
    },
  );

  test(
    'a read that brings the opening to a snapshot stored without it is '
    'written at once, though the digest leaves the opening out',
    () {
      final legacy = prSnapshot().copyWith(createdAt: null);
      expect(
        writes(stored: legacy, observation: prSnapshot(second: 5)),
        isTrue,
      );
      // Unknown both times, or known both times: unchanged as before.
      expect(
        writes(
          stored: legacy,
          observation: prSnapshot(second: 5).copyWith(createdAt: null),
        ),
        isFalse,
      );
      expect(
        writes(stored: prSnapshot(), observation: prSnapshot(second: 5)),
        isFalse,
      );
    },
  );

  test(
    'a read that brings the comment counts to a snapshot stored without '
    'them is written at once; a new comment alone waits for the restamp',
    () {
      final counted = prSnapshot(second: 5).copyWith(
        comments: 7,
        reviewComments: 23,
      );
      expect(writes(stored: prSnapshot(), observation: counted), isTrue);
      expect(
        writes(
          stored: prSnapshot().copyWith(comments: 6, reviewComments: 23),
          observation: counted,
        ),
        isFalse,
      );
    },
  );

  test(
    'checks write only where they fail: one more passing or running check '
    'wakes nobody, a failing one does',
    () {
      PullRequestSnapshot at(
        int second,
        PullRequestCheckRollup rollup, {
        int passed = 0,
        int failed = 0,
        int pending = 0,
        List<String> failingNames = const [],
      }) => prSnapshot(second: second, checks: rollup).copyWith(
        checks: PullRequestChecks(
          rollup: rollup,
          total: passed + failed + pending,
          passed: passed,
          failed: failed,
          pending: pending,
          failingNames: failingNames,
        ),
      );

      const running = PullRequestCheckRollup.pending;
      const failing = PullRequestCheckRollup.failing;
      final stored = at(0, running, passed: 30, pending: 3);
      expect(
        writes(
          stored: stored,
          observation: at(5, running, passed: 31, pending: 2),
        ),
        isFalse,
      );
      expect(
        writes(
          stored: stored,
          observation: at(5, PullRequestCheckRollup.passing, passed: 33),
        ),
        isFalse,
      );
      final oneFailing = at(
        5,
        failing,
        passed: 30,
        failed: 1,
        pending: 2,
        failingNames: const ['analyze'],
      );
      expect(writes(stored: stored, observation: oneFailing), isTrue);
      // A second failure is news too.
      expect(
        writes(
          stored: oneFailing,
          observation: at(
            10,
            failing,
            passed: 30,
            failed: 2,
            pending: 1,
            failingNames: const ['analyze', 'test'],
          ),
        ),
        isTrue,
      );
    },
  );

  test('an older or equal observation is never written (GuardNewer)', () {
    final stored = prSnapshot(second: 10, status: PullRequestStatus.merged);
    expect(writes(stored: stored, observation: prSnapshot()), isFalse);
    expect(writes(stored: stored, observation: stored), isFalse);
    // Same second: merged is the later state, so open never replaces it.
    expect(
      writes(stored: stored, observation: prSnapshot(second: 10)),
      isFalse,
    );
  });

  test('an unlinked entry is never written (GuardDeleted)', () {
    expect(
      writes(
        stored: prSnapshot(),
        observation: prSnapshot(second: 5, title: 'Changed'),
        deleted: true,
      ),
      isFalse,
    );
  });
}
