import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';

class _GeneratedChangeItemStatuses {
  const _GeneratedChangeItemStatuses(this.statuses);

  final List<ChangeItemStatus> statuses;

  List<ChangeItem> get items => [
    for (var index = 0; index < statuses.length; index++)
      ChangeItem(
        toolName: 'generated_tool',
        args: {'index': index},
        humanSummary: 'Generated item $index',
        status: statuses[index],
      ),
  ];

  ChangeSetStatus get expectedSetStatus {
    final anyResolved = statuses.any(
      (status) => status != ChangeItemStatus.pending,
    );
    if (!anyResolved) return ChangeSetStatus.pending;

    final allResolved = statuses.every(
      (status) => status != ChangeItemStatus.pending,
    );
    return allResolved
        ? ChangeSetStatus.resolved
        : ChangeSetStatus.partiallyResolved;
  }

  @override
  String toString() => '_GeneratedChangeItemStatuses($statuses)';
}

class _GeneratedResolvedAtScenario {
  const _GeneratedResolvedAtScenario({
    required this.status,
    required this.existingStatus,
    required this.existingKind,
  });

  static final now = DateTime(2026, 5, 6, 10);

  final ChangeSetStatus status;
  final ChangeSetStatus existingStatus;

  /// 0: never resolved; 1: resolved before [now]; 2: resolved after [now],
  /// stamped by a clock ahead of this device's.
  final int existingKind;

  DateTime? get existing => switch (existingKind) {
    1 => DateTime(2026, 5, 5, 9),
    2 => DateTime(2026, 5, 7, 9),
    _ => null,
  };

  /// The latest time the set was resolved, which only moves forward.
  DateTime? get expected {
    if (status != ChangeSetStatus.resolved) return existing;
    if (existingStatus == ChangeSetStatus.resolved) return existing ?? now;
    return existingKind == 2
        ? existing!.add(const Duration(microseconds: 1))
        : now;
  }

  @override
  String toString() {
    return '_GeneratedResolvedAtScenario('
        'status: $status, '
        'existingStatus: $existingStatus, '
        'existing: $existing)';
  }
}

extension _AnyChangeSetScenarios on glados.Any {
  glados.Generator<ChangeItemStatus> get changeItemStatus =>
      glados.AnyUtils(this).choose(ChangeItemStatus.values);

  glados.Generator<ChangeSetStatus> get changeSetStatus =>
      glados.AnyUtils(this).choose(ChangeSetStatus.values);

  glados.Generator<_GeneratedChangeItemStatuses> get changeItemStatuses =>
      glados.ListAnys(
            this,
          )
          .listWithLengthInRange(0, 8, changeItemStatus)
          .map(
            _GeneratedChangeItemStatuses.new,
          );

  glados.Generator<_GeneratedResolvedAtScenario> get resolvedAtScenario =>
      glados.CombinableAny(this).combine3(
        changeSetStatus,
        changeSetStatus,
        glados.AnyUtils(this).choose([0, 1, 2]),
        (
          ChangeSetStatus status,
          ChangeSetStatus existingStatus,
          int existingKind,
        ) => _GeneratedResolvedAtScenario(
          status: status,
          existingStatus: existingStatus,
          existingKind: existingKind,
        ),
      );
}

void main() {
  group('ChangeItem', () {
    group('effectKeyIn', () {
      test('is the position when the item names no effect of its own', () {
        const item = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'title': 'Send invites'},
          humanSummary: 'Add checklist item',
        );

        expect(item.effectKeyIn('cs-1', 2), 'cs-1:2');
      });

      test("is a consolidated copy's original key wherever it moves", () {
        const copy = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'title': 'Send invites'},
          humanSummary: 'Add checklist item',
          effectKey: 'cs-0:4',
        );

        expect(copy.effectKeyIn('cs-1', 2), 'cs-0:4');
      });

      test(
        'an Undo gives a new key, derived from the key and the revision it '
        'read, so concurrent Undos agree (ADR 0097)',
        () {
          const item = ChangeItem(
            toolName: 'create_task',
            args: {'title': 'Draft the plan'},
            humanSummary: 'Create task',
            revision: 3,
          );

          final undone = item.undoneIn('cs-1', 2);

          expect(undone.effectKeyIn('cs-1', 2), 'cs-1:2/undone@3');
          expect(
            undone.undoneIn('cs-1', 2).effectKey,
            'cs-1:2/undone@3/undone@3',
          );
          expect(
            const ChangeItem(
              toolName: 'create_task',
              args: {},
              humanSummary: 'Create task',
              effectKey: 'cs-0:4',
            ).undoneIn('cs-1', 2).effectKey,
            'cs-0:4/undone@0',
          );
          // Nothing else of the item changes.
          expect(undone.copyWith(effectKey: null), item);
        },
      );

      test('keeps the target base through the synced row', () {
        const item = ChangeItem(
          toolName: 'update_checklist_item',
          args: {'id': 'item-1', 'isChecked': true},
          humanSummary: 'Check off',
          targetBase: {'isChecked': false, 'isChecked@': null},
        );

        final synced = ChangeItem.fromJson(
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>,
        );

        expect(synced, item);
        expect(synced.targetBase, {'isChecked': false, 'isChecked@': null});
      });

      test('survives the synced row, with the base the proposal saw', () {
        const item = ChangeItem(
          toolName: 'set_task_title',
          args: {'title': 'New'},
          humanSummary: 'Rename',
          effectKey: 'cs-0:1',
          base: {'title': 'Old', 'dueDate': null},
        );

        final synced = ChangeItem.fromJson(
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>,
        );

        expect(synced, item);
        // The fingerprint ignores both: the same proposal from another wake
        // is still recognised as a duplicate.
        expect(
          ChangeItem.fingerprint(synced),
          ChangeItem.fingerprint(
            const ChangeItem(
              toolName: 'set_task_title',
              args: {'title': 'New'},
              humanSummary: 'Rename',
            ),
          ),
        );
      });
    });

    group('displayDuplicateKey', () {
      test('keys two entries given the same text apart', () {
        const first = ChangeItem(
          toolName: 'update_time_entry',
          args: {'entryId': 'entry-1', 'summary': 'Focus block'},
          humanSummary: 'Revise time entry text: "Focus block"',
        );
        const second = ChangeItem(
          toolName: 'update_time_entry',
          args: {'entryId': ' entry-2 ', 'summary': 'Focus block'},
          humanSummary: '  Revise   time entry text: "Focus block"  ',
        );

        const text = 'update_time_entry:revise time entry text: "focus block"';
        expect(ChangeItem.displayDuplicateKey(first), '$text|entry:entry-1');
        expect(ChangeItem.displayDuplicateKey(second), '$text|entry:entry-2');
      });

      test('keys the same hours on two days apart for a new entry', () {
        ChangeItem session(String day) => ChangeItem(
          toolName: 'create_time_entry',
          args: {
            'startTime': '${day}T09:00:00',
            'endTime': '${day}T10:00:00',
            'summary': 'Maintenance',
          },
          humanSummary: 'Time entry 09:00–10:00: "Maintenance"',
        );

        const text = 'create_time_entry:time entry 09:00–10:00: "maintenance"';
        expect(
          ChangeItem.displayDuplicateKey(session('2026-03-16')),
          '$text|start:2026-03-16T09:00:00|end:2026-03-16T10:00:00',
        );
        expect(
          ChangeItem.displayDuplicateKey(session('2026-03-17')),
          '$text|start:2026-03-17T09:00:00|end:2026-03-17T10:00:00',
        );
      });

      test('keys a retired running-timer proposal as its successor', () {
        const legacy = ChangeItem(
          toolName: 'update_running_timer',
          args: {'timerId': 'timer-1'},
          humanSummary: 'Update running timer text: "Focus block"',
        );

        const text =
            'update_time_entry:update running timer text: "focus block"';
        expect(ChangeItem.displayDuplicateKey(legacy), '$text|entry:timer-1');
      });

      test('adds no entry when the target id is unusable', () {
        for (final args in [
          const <String, dynamic>{},
          const {'entryId': '  '},
          const {'entryId': 7},
        ]) {
          expect(
            ChangeItem.displayDuplicateKeyFromParts(
              'update_time_entry',
              'Revise time entry text: "x"',
              args: args,
            ),
            'update_time_entry:revise time entry text: "x"',
            reason: '$args',
          );
        }
      });

      test('keys other tools by their normalized summary alone', () {
        const checklistItem = ChangeItem(
          toolName: 'update_checklist_item',
          // An entryId on another tool names no time entry.
          args: {'id': 'checklist-1', 'isChecked': true, 'entryId': 'e1'},
          humanSummary: '  Check off:   "Review comments"  ',
        );

        expect(
          ChangeItem.displayDuplicateKey(checklistItem),
          'update_checklist_item:check off: "review comments"',
        );
      });
    });

    group('fingerprint', () {
      test('tells apart two proposals that swap values between keys', () {
        // The collection hash summed per-entry hashes, so these collided and
        // the second proposal was dropped as a duplicate.
        expect(
          ChangeItem.fingerprintFromParts('set_task_title', const {
            'title': 'Plan',
            'description': 'Ship',
          }),
          isNot(
            ChangeItem.fingerprintFromParts('set_task_title', const {
              'title': 'Ship',
              'description': 'Plan',
            }),
          ),
        );
      });

      test('is the same for equal args in any key order, and short', () {
        final a = ChangeItem.fingerprintFromParts('add_checklist_item', const {
          'title': 'Plan',
          'checked': false,
        });
        final b = ChangeItem.fingerprintFromParts('add_checklist_item', const {
          'checked': false,
          'title': 'Plan',
        });

        expect(a, b);
        expect(a, matches(RegExp(r'^add_checklist_item:[0-9a-f]{16}$')));
      });

      test('ignores humanSummary and status (only toolName + args matter)', () {
        const a = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'taskId': 't-1', 'title': 'Write tests'},
          humanSummary: 'Add a checklist item',
        );
        const b = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'taskId': 't-1', 'title': 'Write tests'},
          // Different presentation and a resolved status — neither feeds the
          // structural fingerprint, so the fingerprint must still match.
          humanSummary: 'Completely different wording for the same change',
          status: ChangeItemStatus.confirmed,
        );

        expect(ChangeItem.fingerprint(a), ChangeItem.fingerprint(b));
      });

      test('differs when args differ', () {
        const a = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'taskId': 't-1', 'title': 'Write tests'},
          humanSummary: 'Add a checklist item',
        );
        const b = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'taskId': 't-1', 'title': 'Write docs'},
          humanSummary: 'Add a checklist item',
        );

        expect(
          ChangeItem.fingerprint(a),
          isNot(ChangeItem.fingerprint(b)),
        );
      });

      test('differs when toolName differs', () {
        const a = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'taskId': 't-1'},
          humanSummary: 'summary',
        );
        const b = ChangeItem(
          toolName: 'remove_checklist_item',
          args: {'taskId': 't-1'},
          humanSummary: 'summary',
        );

        expect(
          ChangeItem.fingerprint(a),
          isNot(ChangeItem.fingerprint(b)),
        );
      });

      test('is insensitive to arg key ordering (structural hash)', () {
        // Two maps with the same entries in different insertion order must
        // produce the same fingerprint, since dedup keys off semantics, not
        // literal map layout.
        const a = ChangeItem(
          toolName: 'update_estimate',
          args: {'taskId': 't-1', 'minutes': 30},
          humanSummary: 'a',
        );
        const b = ChangeItem(
          toolName: 'update_estimate',
          args: {'minutes': 30, 'taskId': 't-1'},
          humanSummary: 'b',
        );

        expect(ChangeItem.fingerprint(a), ChangeItem.fingerprint(b));
      });

      test(
        'fingerprintFromParts matches fingerprint of an equivalent item',
        () {
          const item = ChangeItem(
            toolName: 'add_checklist_item',
            args: {'taskId': 't-1', 'title': 'Write tests'},
            humanSummary: 'Add a checklist item',
          );

          expect(
            ChangeItem.fingerprintFromParts(item.toolName, item.args),
            ChangeItem.fingerprint(item),
          );
        },
      );
    });

    glados.Glados(
      glados.any.changeItemStatuses,
      glados.ExploreConfig(numRuns: 160),
    ).test('derives set status from generated item states', (scenario) {
      final result = ChangeItem.deriveSetStatus(scenario.items);

      expect(result, scenario.expectedSetStatus, reason: '$scenario');
    }, tags: 'glados');

    glados.Glados(
      glados.any.resolvedAtScenario,
      glados.ExploreConfig(numRuns: 80),
    ).test('derives resolvedAt from generated set status transitions', (
      scenario,
    ) {
      final result = ChangeItem.deriveResolvedAt(
        newStatus: scenario.status,
        existingStatus: scenario.existingStatus,
        existingResolvedAt: scenario.existing,
        now: _GeneratedResolvedAtScenario.now,
      );

      expect(result, scenario.expected, reason: '$scenario');
    }, tags: 'glados');
  });
}
