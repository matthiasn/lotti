import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/concurrent_content_key.dart';
import 'package:lotti/classes/g_counter.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';

import '../test_data/change_set_factories.dart';
import '../test_data/entity_factories.dart';

/// Agent entities written and synced along histories that can happen, through
/// the real write and receive paths, must leave every device with one row
/// (#5239).
///
/// Three hosts with host-global counters (other entities spend them too) and
/// wall clocks that disagree by minutes. A write is built on the row the host
/// holds, resolved as `AgentSyncService` resolves it
/// ([resolveLocalAgentWrite]) and stamped with the join of both clocks and
/// the host's next counter. Hosts sync the versions written so far in any
/// order ([resolveAgentEntityVersions]). At the end every host, and a device
/// that saw only the first version, receives every version in its own random
/// order, and all of them must hold the same row.
///
/// Hand-picked clocks are easy to get wrong in a way no history produces;
/// generating the histories is what made the bugs of #5230 and #5243 show.
void main() {
  for (final (name, seed, mutations) in _cases) {
    glados.Glados(
      glados.any.intInRange(0, 1 << 30),
      glados.ExploreConfig(numRuns: 120),
    ).test(
      '$name: every device converges on one row, whatever it received when',
      (runSeed) {
        final world = _World(Random(runSeed), seed());
        final steps = 4 + world.rnd.nextInt(10);
        for (var step = 0; step < steps; step++) {
          final host = world.pickHost();
          if (world.sent.isEmpty || world.rnd.nextInt(3) > 0) {
            world.write(host, mutations[world.rnd.nextInt(mutations.length)]);
          } else {
            world.receive(
              host,
              world.sent[world.rnd.nextInt(world.sent.length)],
            );
          }
        }

        final first = world.seed;
        final rows = <String, AgentDomainEntity>{};
        for (final host in [..._hosts, 'fresh']) {
          var held = world.held[host] ?? first;
          for (final version in [...world.sent]..shuffle(world.rnd)) {
            held = resolveAgentEntityVersions(local: held, incoming: version);
          }
          rows[host] = held;
        }

        final reference = rows['fresh']!;
        for (final MapEntry(key: host, value: row) in rows.entries) {
          expect(
            row,
            reference,
            reason:
                '$host diverged in ${_differingFields(row, reference)}; '
                'seed $runSeed',
          );
        }
        // Converging is not enough: a merge that keeps one side's counter
        // converges too, and loses the other's increments.
        nothingLost(reference, world.sent, runSeed);
      },
      tags: 'glados',
    );
  }

  group('regressions found by the property (ADR 0178)', () {
    final t0 = _epoch;
    DateTime at(int minutes) => t0.add(Duration(minutes: minutes));

    test('a snooze made after a day dismissal stays in force when a third '
        'version arrives concurrently', () {
      final base = _nudgeSeed();
      // B dismissed for the day, then snoozed: the snooze clears the
      // dismissal. C saw the banner meanwhile.
      final dismissed = _stamped(
        dismissNudgeBannerForDayEntity(
          nudge: NudgeEntityView.of(base)!,
          now: at(1),
          eventId: 'b-dismiss',
        ),
        {'A': 1, 'B': 2},
      );
      final snoozed = _stamped(
        snoozeNudgeBannerEntity(
          nudge: NudgeEntityView.of(dismissed)!,
          now: at(2),
          until: at(62),
          eventId: 'b-snooze',
        ),
        {'A': 1, 'B': 3},
      );
      final seen = _stamped(
        base.copyWith(
          impressionCount: base.impressionCount.increment('C'),
          updatedAt: at(3),
        ),
        {'A': 1, 'C': 2},
      );

      _expectOneRowInEveryOrder(base, [dismissed, snoozed, seen]);
      final row =
          [dismissed, seen, snoozed].fold<AgentDomainEntity>(
                base,
                (held, v) =>
                    resolveAgentEntityVersions(local: held, incoming: v),
              )
              as GoalNudgeEntity;
      expect(row.dismissedForDayAt, isNull);
      expect(row.snoozedUntil, at(62));
    });

    test('a pause and a resume stamped at one instant leave one lifecycle '
        'on every path', () {
      final base = makeTestIdentity(
        createdAt: t0,
        updatedAt: t0,
        vectorClock: const VectorClock({'A': 1}),
      );
      final paused = _stamped(
        base.copyWith(
          lifecycle: AgentLifecycle.dormant,
          lifecycleUpdatedAt: at(14),
          userStoppedAt: at(14),
          userStopLifecycle: AgentLifecycle.dormant,
          updatedAt: at(14),
        ),
        {'A': 1, 'B': 3},
      );
      final resumed = _stamped(
        base.copyWith(
          lifecycleUpdatedAt: at(14),
          userResumedAt: at(14),
          updatedAt: at(14),
        ),
        {'A': 1, 'C': 4},
      );
      // C writes twice more without changing a decision. A row that merged
      // the pause into the first keeps that write's clock, which does not
      // hold the pause, so the second looks like its successor.
      AgentDomainEntity later(int minutes, int counter) => _stamped(
        (resumed as AgentIdentityEntity).copyWith(
          displayName: 'Renamed $counter',
          updatedAt: at(minutes),
        ),
        {'A': 1, 'C': counter},
      );

      _expectOneRowInEveryOrder(base, [
        paused,
        resumed,
        later(20, 6),
        later(23, 7),
      ]);
    });

    test('two dismissals of different activations leave one row', () {
      final base = _nudgeSeed();
      final rerun = _stamped(
        base.copyWith(
          activationCount: 2,
          activatedAt: at(2),
          updatedAt: at(2),
        ),
        {'A': 1, 'B': 5},
      );
      final dismissedRerun = _stamped(
        (rerun as GoalNudgeEntity).copyWith(
          status: NudgeStatus.dismissed,
          dismissedAt: at(14),
          updatedAt: at(14),
        ),
        {'A': 1, 'B': 7},
      );
      final dismissedFirst = _stamped(
        base.copyWith(
          status: NudgeStatus.dismissed,
          dismissedAt: at(20),
          updatedAt: at(20),
        ),
        {'A': 1, 'C': 4},
      );

      _expectOneRowInEveryOrder(base, [rerun, dismissedRerun, dismissedFirst]);
    });

    test('a successor an older client wrote without the event order keeps '
        "the stored event's order", () {
      final base = _nudgeSeed();
      final snoozed =
          _stamped(
                snoozeNudgeBannerEntity(
                  nudge: NudgeEntityView.of(base)!,
                  now: at(1),
                  until: at(61),
                  eventId: 'b-snooze',
                ),
                {'A': 1, 'B': 2},
              )
              as GoalNudgeEntity;
      // An older client read the row, dropped the field it does not know,
      // and recorded an impression on top: a successor of the snoozed row.
      final rewritten = _stamped(
        snoozed.copyWith(
          snoozeHistory: [
            for (final e in snoozed.snoozeHistory) e.copyWith(order: null),
          ],
          impressionCount: snoozed.impressionCount.increment('C'),
          updatedAt: at(2),
        ),
        {'A': 1, 'B': 2, 'C': 1},
      );

      final row =
          resolveAgentEntityVersions(local: snoozed, incoming: rewritten)
              as GoalNudgeEntity;

      expect(row.snoozeHistory.single.order, 1);
      expect(row.impressionCount.value, 1);
    });

    test('a relationship nudge restores both kinds of stripped event order, '
        'and leaves an event the stored row never had as it is', () {
      final base =
          AgentDomainEntity.relationshipNudge(
                id: 'rn-2',
                agentId: 'agent-1',
                status: NudgeStatus.active,
                brief: const NudgeBrief(
                  headline: 'Write to Ben?',
                  tone: NudgeTone.nudge,
                  animation: NudgeBannerAnimation.pulse,
                ),
                briefDigest: 'digest-2',
                createdAt: t0,
                updatedAt: t0,
                vectorClock: const VectorClock({'A': 1}),
              )
              as RelationshipNudgeEntity;
      final dismissed = dismissNudgeBannerForDayEntity(
        nudge: NudgeEntityView.of(base)!,
        now: at(1),
        eventId: 'b-dismiss',
      );
      final stored =
          _stamped(
                snoozeNudgeBannerEntity(
                  nudge: NudgeEntityView.of(dismissed)!,
                  now: at(2),
                  until: at(62),
                  eventId: 'b-snooze',
                ),
                {'A': 1, 'B': 2},
              )
              as RelationshipNudgeEntity;
      final legacy = stored.snoozeHistory.single.copyWith(
        id: 'legacy',
        order: null,
      );
      // An older client's successor: both events lost their order, and it
      // carries a snooze of its own from before the order existed.
      final rewritten = _stamped(
        stored.copyWith(
          snoozeHistory: [
            for (final e in stored.snoozeHistory) e.copyWith(order: null),
            legacy,
          ],
          dismissalHistory: [
            for (final e in stored.dismissalHistory) e.copyWith(order: null),
            stored.dismissalHistory.single.copyWith(
              id: 'legacy-dismiss',
              order: null,
            ),
          ],
          updatedAt: at(3),
        ),
        {'A': 1, 'B': 2, 'C': 1},
      );

      final row =
          resolveAgentEntityVersions(local: stored, incoming: rewritten)
              as RelationshipNudgeEntity;

      expect(
        {for (final e in row.dismissalHistory) e.id: e.order},
        {'b-dismiss': 1, 'legacy-dismiss': null},
      );
      expect(
        {for (final e in row.snoozeHistory) e.id: e.order},
        {'b-snooze': 2, 'legacy': null},
      );
    });

    test('the stripped order comes back whichever of the rewrite and its '
        'ordered predecessor arrives first', () {
      final base = _nudgeSeed();
      final snoozed =
          _stamped(
                snoozeNudgeBannerEntity(
                  nudge: NudgeEntityView.of(base)!,
                  now: at(1),
                  until: at(61),
                  eventId: 'b-snooze',
                ),
                {'A': 1, 'B': 2},
              )
              as GoalNudgeEntity;
      final rewritten = _stamped(
        snoozed.copyWith(
          snoozeHistory: [
            for (final e in snoozed.snoozeHistory) e.copyWith(order: null),
          ],
          updatedAt: at(2),
        ),
        {'A': 1, 'B': 2, 'C': 1},
      );

      final rewriteFirst =
          [rewritten, snoozed].fold<AgentDomainEntity>(
                base,
                (held, v) =>
                    resolveAgentEntityVersions(local: held, incoming: v),
              )
              as GoalNudgeEntity;

      expect(rewriteFirst.snoozeHistory.single.order, 1);
      _expectOneRowInEveryOrder(base, [snoozed, rewritten]);
    });

    for (final variant in ['goal', 'relationship']) {
      test("$variant nudge: an older client's later snooze stands over an "
          'ordered one that has ended', () {
        // Ordered snooze until 10:00; at 11:00 an older client snoozes until
        // 19:00 without an order (and drops the old event's); meanwhile
        // another device records an impression on the first row.
        final base = variant == 'goal'
            ? _nudgeSeed()
            : AgentDomainEntity.relationshipNudge(
                id: 'rn-3',
                agentId: 'agent-1',
                status: NudgeStatus.active,
                brief: const NudgeBrief(
                  headline: 'Call Cleo?',
                  tone: NudgeTone.nudge,
                  animation: NudgeBannerAnimation.pulse,
                ),
                briefDigest: 'digest-3',
                createdAt: t0,
                updatedAt: t0,
                vectorClock: const VectorClock({'A': 1}),
              );
        final snoozed = _stamped(
          snoozeNudgeBannerEntity(
            nudge: NudgeEntityView.of(base)!,
            now: at(0),
            until: at(60),
            eventId: 'ordered',
          ),
          {'A': 1, 'B': 2},
        );
        final view = NudgeEntityView.of(snoozed)!;
        final ordered = view.snoozeHistory.single;
        final legacy = ordered.copyWith(
          id: 'legacy',
          snoozedAt: at(120),
          snoozedUntil: at(600),
          order: null,
        );
        final rewritten = _stamped(
          view.copyWith(
            snoozedUntil: at(600),
            snoozeHistory: [ordered.copyWith(order: null), legacy],
            updatedAt: at(120),
          ),
          {'A': 1, 'B': 2, 'C': 1},
        );
        final seen = _stamped(
          view.copyWith(
            impressionCount: view.impressionCount.increment('D'),
            updatedAt: at(130),
          ),
          {'A': 1, 'B': 2, 'D': 1},
        );

        _expectOneRowInEveryOrder(base, [snoozed, rewritten, seen]);
        final row = NudgeEntityView.of(
          [snoozed, rewritten, seen].fold<AgentDomainEntity>(
            base,
            (held, v) => resolveAgentEntityVersions(local: held, incoming: v),
          ),
        )!;
        expect(row.snoozedUntil, at(600));
      });
    }

    test('a tie on updatedAt between relationship nudges goes by the '
        "winner's own fields, not by what the merge joins", () {
      RelationshipNudgeEntity relationship(String reason, String host) =>
          AgentDomainEntity.relationshipNudge(
                id: 'rn-1',
                agentId: 'agent-1',
                status: NudgeStatus.active,
                brief: const NudgeBrief(
                  headline: 'Call Ana?',
                  tone: NudgeTone.nudge,
                  animation: NudgeBannerAnimation.pulse,
                ),
                briefDigest: 'digest-1',
                createdAt: t0,
                updatedAt: at(5),
                vectorClock: VectorClock({'A': 1, host: 2}),
                reasonSummary: reason,
                impressionCount: const GCounter.empty().increment(host),
              )
              as RelationshipNudgeEntity;
      final onB = relationship('b', 'B');
      final onC = relationship('c', 'C');

      final bc =
          resolveAgentEntityVersions(local: onB, incoming: onC)
              as RelationshipNudgeEntity;
      final cb =
          resolveAgentEntityVersions(local: onC, incoming: onB)
              as RelationshipNudgeEntity;

      expect(bc, cb);
      expect(bc.reasonSummary, 'c');
      expect(bc.impressionCount.value, 2);
    });
  });
}

/// Every order of [versions] received on top of [start] leaves one row.
void _expectOneRowInEveryOrder(
  AgentDomainEntity start,
  List<AgentDomainEntity> versions,
) {
  List<List<AgentDomainEntity>> orders(List<AgentDomainEntity> xs) =>
      xs.length <= 1
      ? [xs]
      : [
          for (final x in xs)
            for (final rest in orders([...xs]..remove(x))) [x, ...rest],
        ];
  final rows = {
    for (final order in orders(versions))
      order.fold(
        start,
        (held, v) => resolveAgentEntityVersions(local: held, incoming: v),
      ),
  };
  expect(rows, hasLength(1), reason: 'rows: $rows');
}

AgentDomainEntity _stamped(AgentDomainEntity e, Map<String, int> clock) =>
    e.copyWith(vectorClock: VectorClock(clock));

const _hosts = ['A', 'B', 'C'];

/// The top-level JSON fields in which [a] and [b] differ, to say where two
/// devices diverged.
List<String> _differingFields(AgentDomainEntity a, AgentDomainEntity b) {
  final left = a.toJson();
  final right = b.toJson();
  return [
    for (final key in {...left.keys, ...right.keys})
      if (sortedJsonEncode(left[key]) != sortedJsonEncode(right[key])) key,
  ];
}

/// Checks that the converged [row] kept what every written version in [sent]
/// carried: each G-counter covers every version's (their join), every
/// proposal is still there, and every decided item is still decided.
void nothingLost(
  AgentDomainEntity row,
  List<AgentDomainEntity> sent,
  int runSeed,
) {
  GCounter joined(GCounter Function(AgentDomainEntity) field) =>
      sent.map(field).fold(const GCounter.empty(), (a, b) => a.merge(b));
  final reason = 'lost a write; seed $runSeed';
  switch (row) {
    case final GoalNudgeEntity nudge:
      expect(
        nudge.impressionCount,
        joined((e) => (e as GoalNudgeEntity).impressionCount),
        reason: reason,
      );
      expect(
        nudge.totalVisibleMs,
        joined((e) => (e as GoalNudgeEntity).totalVisibleMs),
        reason: reason,
      );
    case final AgentStateEntity state:
      expect(
        state.wakeCounter,
        joined((e) => (e as AgentStateEntity).wakeCounter),
        reason: reason,
      );
      expect(
        state.dailyWakes,
        joined((e) => (e as AgentStateEntity).dailyWakes),
        reason: reason,
      );
    case final ChangeSetEntity set:
      // Every proposal is still there, carrying the latest change any
      // version made to it: no decision or Undo was dropped.
      final kept = {for (final item in set.items) item.humanSummary: item};
      for (final version in sent.cast<ChangeSetEntity>()) {
        for (final item in version.items) {
          expect(kept.keys, contains(item.humanSummary), reason: reason);
          expect(
            kept[item.humanSummary]!.revision ?? 0,
            greaterThanOrEqualTo(item.revision ?? 0),
            reason: '$reason: a change to ${item.humanSummary}',
          );
        }
      }
    default:
  }
}

/// What a write changes, given the row the host holds, its wall clock and
/// its name. The result keeps the held row's clock: the write is built on it.
typedef _Mutation =
    AgentDomainEntity Function(
      AgentDomainEntity held,
      DateTime now,
      String host,
    );

final _epoch = DateTime.utc(2026, 9, 1, 12);

class _World {
  _World(this.rnd, this.seed) : held = {for (final h in _hosts) h: seed};

  final Random rnd;
  final AgentDomainEntity seed;
  final Map<String, AgentDomainEntity> held;
  final sent = <AgentDomainEntity>[];
  final Map<String, int> _counters = {for (final h in _hosts) h: 1};
  final _skewMinutes = {'A': 0, 'B': -7, 'C': 5};
  int _tick = 0;

  String pickHost() => _hosts[rnd.nextInt(_hosts.length)];

  DateTime _now(String host) =>
      _epoch.add(Duration(minutes: _tick * 3 + _skewMinutes[host]!));

  void write(String host, _Mutation mutate) {
    _tick++;
    final persisted = held[host]!;
    final write = mutate(persisted, _now(host), host);
    final fields = resolveLocalAgentWrite(persisted: persisted, write: write);
    // Counters are per host, not per entity: other writes spend some.
    _counters[host] = _counters[host]! + 1 + rnd.nextInt(2);
    final clock = VectorClock.merge(write.vectorClock, persisted.vectorClock);
    final stamped = fields.copyWith(
      vectorClock: VectorClock({...clock.vclock, host: _counters[host]!}),
    );
    held[host] = stamped;
    sent.add(stamped);
  }

  void receive(String host, AgentDomainEntity version) {
    held[host] = resolveAgentEntityVersions(
      local: held[host]!,
      incoming: version,
    );
  }
}

ChangeItem _proposal(String name) => ChangeItem(
  toolName: 'add_checklist_item',
  args: {'title': name},
  humanSummary: 'Add $name',
);

GoalNudgeEntity _nudgeSeed() =>
    AgentDomainEntity.goalNudge(
          id: 'nudge-1',
          agentId: 'agent-1',
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'Ten minutes on the draft?',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.pulse,
          ),
          briefDigest: 'digest-1',
          createdAt: _epoch,
          updatedAt: _epoch,
          vectorClock: const VectorClock({'A': 1}),
        )
        as GoalNudgeEntity;

final List<(String, AgentDomainEntity Function(), List<_Mutation>)> _cases = [
  (
    'change sets',
    () => makeTestChangeSet(
      items: [_proposal('a'), _proposal('b')],
    ).copyWith(vectorClock: const VectorClock({'A': 1})),
    [
      // A decision on one item.
      (held, now, host) {
        final set = held as ChangeSetEntity;
        final index = now.minute % set.items.length;
        final status = ChangeItemStatus.values[1 + now.second % 3];
        final items = [...set.items];
        if (items[index].status == ChangeItemStatus.pending) {
          items[index] = items[index].withStatus(status);
        }
        return set.copyWith(
          items: items,
          status: ChangeItem.deriveSetStatus(items),
        );
      },
      // The user's Undo of a decision: pending again, under a new effect
      // key (`reopenItem`, ADR 0097).
      (held, now, host) {
        final set = held as ChangeSetEntity;
        final items = [...set.items];
        for (final (index, item) in items.indexed) {
          if (item.status == ChangeItemStatus.confirmed ||
              item.status == ChangeItemStatus.rejected) {
            items[index] = item
                .undoneIn(set.id, index)
                .withStatus(ChangeItemStatus.pending);
            break;
          }
        }
        return set.copyWith(
          items: items,
          status: ChangeItem.deriveSetStatus(items),
        );
      },
      // A wake appends a proposal.
      (held, now, host) {
        final set = held as ChangeSetEntity;
        return set.copyWith(
          items: [
            ...set.items,
            _proposal('$host${now.minute}').appendedAt(
              set.id,
              set.items.length,
            ),
          ],
          status: ChangeSetStatus.pending,
        );
      },
    ],
  ),
  (
    'goal nudges',
    _nudgeSeed,
    [
      // The banner was seen.
      (held, now, host) {
        final nudge = held as GoalNudgeEntity;
        return nudge.copyWith(
          impressionCount: nudge.impressionCount.increment(host),
          totalVisibleMs: nudge.totalVisibleMs.increment(host, 1500),
          // As `NudgeInteractions` records it: never earlier than before.
          lastShownAt:
              nudge.lastShownAt != null && nudge.lastShownAt!.isAfter(now)
              ? nudge.lastShownAt
              : now,
          firstShownAt: nudge.firstShownAt ?? now,
          updatedAt: now,
        );
      },
      // Dismissed for the day, as the banner does it.
      (held, now, host) => dismissNudgeBannerForDayEntity(
        nudge: NudgeEntityView.of(held)!,
        now: now,
        eventId: '$host-dismiss-${now.toIso8601String()}',
      ),
      // The user dismisses the banner shown, or the agent retires it: both
      // only from `active`, as every writer checks.
      (held, now, host) {
        final nudge = held as GoalNudgeEntity;
        if (nudge.status != NudgeStatus.active) {
          return nudge.copyWith(updatedAt: now);
        }
        return now.minute.isEven
            ? nudge.copyWith(
                status: NudgeStatus.dismissed,
                dismissedAt: now,
                updatedAt: now,
              )
            : nudge.copyWith(
                status: NudgeStatus.retired,
                retiredAt: now,
                updatedAt: now,
              );
      },
      // Snoozed for an hour, as the banner does it.
      (held, now, host) => snoozeNudgeBannerEntity(
        nudge: NudgeEntityView.of(held)!,
        now: now,
        until: now.add(const Duration(hours: 1)),
        eventId: '$host-snooze-${now.toIso8601String()}',
      ),
      // The agent re-runs a retired banner as the goal workflow does
      // (`goal_agent_workflow_persistence.dart`); otherwise a bookkeeping
      // write. No writer moves `staleAt` earlier within an activation.
      (held, now, host) {
        final nudge = held as GoalNudgeEntity;
        if (nudge.status != NudgeStatus.retired) {
          return nudge.copyWith(updatedAt: now);
        }
        return nudge.copyWith(
          status: NudgeStatus.active,
          activationCount: nudge.activationCount + 1,
          activatedAt: now,
          staleAt: now.add(const Duration(hours: 72)),
          snoozedUntil: null,
          lastSnoozeDuration: null,
          dismissedForDayAt: null,
          updatedAt: now,
        );
      },
    ],
  ),
  (
    'agent state',
    () => makeTestState(vectorClock: const VectorClock({'A': 1})),
    [
      // A wake ran.
      (held, now, host) {
        final state = held as AgentStateEntity;
        return state.copyWith(
          wakeCounter: state.wakeCounter.increment(host),
          dailyWakes: state.dailyWakes.increment(host),
          lastWakeAt: now,
          consecutiveFailureCount: 0,
          updatedAt: now,
        );
      },
      // A wake failed.
      (held, now, host) {
        final state = held as AgentStateEntity;
        return state.copyWith(
          lastWakeFailedAt: now,
          consecutiveFailureCount: state.consecutiveFailureCount + 1,
          updatedAt: now,
        );
      },
      // The report went stale, or was refreshed.
      (held, now, host) {
        final state = held as AgentStateEntity;
        return now.minute.isEven
            ? state.copyWith(reportStaleAt: now, updatedAt: now)
            : state.copyWith(reportFreshAt: now, updatedAt: now);
      },
    ],
  ),
  (
    'agent identities',
    () => makeTestIdentity(
      createdAt: _epoch,
      updatedAt: _epoch,
      vectorClock: const VectorClock({'A': 1}),
    ),
    [
      // Renamed.
      (held, now, host) {
        final identity = held as AgentIdentityEntity;
        return identity.copyWith(displayName: 'Agent $host', updatedAt: now);
      },
      // Paused or resumed by the user.
      (held, now, host) {
        final identity = held as AgentIdentityEntity;
        final pause = identity.lifecycle == AgentLifecycle.active;
        return identity.copyWith(
          lifecycle: pause ? AgentLifecycle.dormant : AgentLifecycle.active,
          userStoppedAt: pause ? now : identity.userStoppedAt,
          userStopLifecycle: pause
              ? AgentLifecycle.dormant
              : identity.userStopLifecycle,
          userResumedAt: pause ? identity.userResumedAt : now,
          updatedAt: now,
        );
      },
    ],
  ),
];
