import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'mock_day_agent.dart';
import 'mock_day_agent_fixtures.dart';

void main() {
  setUpAll(tz_data.initializeTimeZones);

  test('DayAgentCategory has value equality', () {
    expect(
      const DayAgentCategory(id: 'a', name: 'A', colorHex: 'fff'),
      const DayAgentCategory(id: 'a', name: 'A', colorHex: 'fff'),
    );
    expect(
      const DayAgentCategory(id: 'a', name: 'A', colorHex: 'fff'),
      isNot(const DayAgentCategory(id: 'b', name: 'A', colorHex: 'fff')),
    );
  });

  // Lifecycle tools added when the Commit, Shutdown and Tasks corpus
  // screens shipped. Kept as a sibling group (rather than mixed into
  // the main `MockDayAgent` group above) because they need extra
  // latencies zeroed out so no call waits on a scripted delay.
  group('MockDayAgent lifecycle', () {
    late MockDayAgent agent;

    setUp(() {
      agent = MockDayAgent(
        pendingLatency: Duration.zero,
        triageLatency: Duration.zero,
        draftLatency: Duration.zero,
        summarizeLatency: Duration.zero,
      );
    });

    group('renameBlock', () {
      test(
        'renames a standalone block and its derived agenda item in place',
        () async {
          const category = DayAgentCategory(
            id: 'c1',
            name: 'Work',
            colorHex: '5ED4B7',
          );
          final start = DateTime(2026, 5, 25, 12);
          final plan = DraftPlan(
            dayDate: DateTime(2026, 5, 25),
            blocks: [
              TimeBlock(
                id: 'b_standalone',
                title: 'Lunch',
                start: start,
                end: start.add(const Duration(hours: 1)),
                type: TimeBlockType.manual,
                state: TimeBlockState.drafted,
                category: category,
              ),
              TimeBlock(
                id: 'b_linked',
                title: 'Deck work',
                start: start.add(const Duration(hours: 2)),
                end: start.add(const Duration(hours: 3)),
                type: TimeBlockType.ai,
                state: TimeBlockState.drafted,
                category: category,
                taskId: 'task-1',
                reason: 'focus window',
              ),
            ],
            bands: const [],
            capacityMinutes: 480,
            scheduledMinutes: 120,
            agendaItems: const [
              AgendaItem(
                id: 'agenda_b_standalone',
                title: 'Lunch',
                category: category,
                linkedBlockIds: ['b_standalone'],
              ),
              AgendaItem(
                id: 'agenda_task-1',
                title: 'Deck work',
                category: category,
                linkedBlockIds: ['b_linked'],
                taskId: 'task-1',
              ),
            ],
          );

          final renamed = await agent.renameBlock(
            plan: plan,
            blockId: 'b_standalone',
            title: 'Renamed standalone',
          );

          expect(
            renamed.blocks.singleWhere((b) => b.id == 'b_standalone').title,
            'Renamed standalone',
          );
          // Untouched blocks keep their titles.
          expect(
            renamed.blocks.singleWhere((b) => b.id == 'b_linked').title,
            'Deck work',
          );
          // The standalone agenda item derived from the block follows
          // along; the task-linked agenda item stays untouched.
          expect(
            renamed.agendaItems
                .singleWhere((item) => item.id == 'agenda_b_standalone')
                .title,
            'Renamed standalone',
          );
          expect(
            renamed.agendaItems
                .singleWhere((item) => item.id == 'agenda_task-1')
                .title,
            'Deck work',
          );
        },
      );

      test('rejects blank titles and trims persisted ones', () async {
        final plan = scriptedDraftPlan(DateTime(2026, 5, 25));
        final standalone = plan.blocks.firstWhere(
          (b) =>
              (b.taskId == null || b.taskId!.isEmpty) &&
              b.type != TimeBlockType.buffer,
        );

        expect(
          () => agent.renameBlock(
            plan: plan,
            blockId: standalone.id,
            title: '   ',
          ),
          throwsStateError,
        );

        final renamed = await agent.renameBlock(
          plan: plan,
          blockId: standalone.id,
          title: '  Trimmed title  ',
        );
        expect(
          renamed.blocks.singleWhere((b) => b.id == standalone.id).title,
          'Trimmed title',
        );
      });

      test('rejects unknown block ids', () async {
        final plan = scriptedDraftPlan(DateTime(2026, 5, 25));
        expect(
          () => agent.renameBlock(
            plan: plan,
            blockId: 'nope',
            title: 'Renamed',
          ),
          throwsStateError,
        );
      });

      test('rejects task-linked blocks — rename the task instead', () async {
        final plan = scriptedDraftPlan(DateTime(2026, 5, 25));
        final linked = plan.blocks.firstWhere(
          (b) => b.taskId != null && b.taskId!.isNotEmpty,
        );
        expect(
          () => agent.renameBlock(
            plan: plan,
            blockId: linked.id,
            title: 'Renamed',
          ),
          throwsStateError,
        );
      });
    });

    group('editBlock', () {
      const category = DayAgentCategory(
        id: 'c1',
        name: 'Work',
        colorHex: '5ED4B7',
      );

      DraftPlan planWith(
        TimeBlock block, {
        DateTime? dayDate,
        List<TimeBlock> extraBlocks = const [],
        List<AgendaItem> agendaItems = const [],
      }) {
        final blocks = [block, ...extraBlocks];
        return DraftPlan(
          dayDate: dayDate ?? DateTime(2026, 5, 25),
          blocks: blocks,
          bands: const [],
          capacityMinutes: 480,
          scheduledMinutes: blocks.fold(
            0,
            (sum, candidate) => sum + candidate.duration.inMinutes,
          ),
          agendaItems: agendaItems,
        );
      }

      TimeBlock block({
        String id = 'block-1',
        TimeBlockType type = TimeBlockType.ai,
        TimeBlockState state = TimeBlockState.drafted,
        String? taskId,
        DateTime? start,
        DateTime? end,
      }) => TimeBlock(
        id: id,
        title: 'Focus work',
        start: start ?? DateTime(2026, 5, 25, 9),
        end: end ?? DateTime(2026, 5, 25, 10),
        type: type,
        state: state,
        category: category,
        taskId: taskId,
        reason: type == TimeBlockType.ai ? 'Morning focus.' : null,
      );

      test('moves and resizes an editable block', () async {
        final updated = await agent.editBlock(
          plan: planWith(block()),
          blockId: 'block-1',
          start: DateTime(2026, 5, 25, 10, 15),
          end: DateTime(2026, 5, 25, 11, 45),
        );

        expect(updated.blocks.single.start, DateTime(2026, 5, 25, 10, 15));
        expect(updated.blocks.single.end, DateTime(2026, 5, 25, 11, 45));
        expect(updated.scheduledMinutes, 90);
      });

      test('accepts the next local midnight across a DST transition', () async {
        final berlin = tz.getLocation('Europe/Berlin');
        final editable = block(
          start: tz.TZDateTime(berlin, 2024, 10, 27, 22),
          end: tz.TZDateTime(berlin, 2024, 10, 27, 23),
        );
        final updated = await agent.editBlock(
          plan: planWith(
            editable,
            dayDate: tz.TZDateTime(berlin, 2024, 10, 27),
          ),
          blockId: editable.id,
          start: tz.TZDateTime(berlin, 2024, 10, 27, 23),
          end: tz.TZDateTime(berlin, 2024, 10, 28),
        );

        expect(updated.blocks.single.end, tz.TZDateTime(berlin, 2024, 10, 28));
        expect(updated.scheduledMinutes, 60);
      });

      test(
        'updates standalone identity and its agenda projection atomically',
        () async {
          const playful = DayAgentCategory(
            id: 'c2',
            name: 'Penguin Diplomacy',
            colorHex: 'FF8A65',
          );
          final editable = block(id: 'z-edit');
          final dropped = block(
            id: 'dropped',
            state: TimeBlockState.dropped,
            start: DateTime(2026, 5, 25, 8),
            end: DateTime(2026, 5, 25, 9),
          );
          final updated = await agent.editBlock(
            plan: planWith(
              editable,
              extraBlocks: [dropped],
              agendaItems: const [
                AgendaItem(
                  id: 'standalone',
                  title: 'Focus work',
                  category: category,
                  linkedBlockIds: ['z-edit'],
                ),
                AgendaItem(
                  id: 'task-owned',
                  title: 'Task source of truth',
                  category: category,
                  linkedBlockIds: ['z-edit'],
                  taskId: 'task-1',
                ),
              ],
            ),
            blockId: 'z-edit',
            start: DateTime(2026, 5, 25, 8),
            end: DateTime(2026, 5, 25, 10, 30),
            title: '  Audit the emergency fish ledger  ',
            category: playful,
          );

          expect(updated.blocks.map((candidate) => candidate.id), [
            'dropped',
            'z-edit',
          ]);
          expect(updated.blocks.last.title, 'Audit the emergency fish ledger');
          expect(updated.blocks.last.category, playful);
          expect(updated.scheduledMinutes, 150);
          expect(
            updated.agendaItems.first.title,
            'Audit the emergency fish ledger',
          );
          expect(updated.agendaItems.first.category, playful);
          expect(updated.agendaItems.last.title, 'Task source of truth');
          expect(updated.agendaItems.last.category, category);
        },
      );

      test('sorts blocks with equal starts by stable id', () async {
        final updated = await agent.editBlock(
          plan: planWith(
            block(id: 'z-last'),
            extraBlocks: [
              block(
                id: 'a-first',
                start: DateTime(2026, 5, 25, 11),
                end: DateTime(2026, 5, 25, 12),
              ),
            ],
          ),
          blockId: 'z-last',
          start: DateTime(2026, 5, 25, 11),
          end: DateTime(2026, 5, 25, 12, 30),
        );

        expect(updated.blocks.map((candidate) => candidate.id), [
          'a-first',
          'z-last',
        ]);
      });

      test('accepts the UTC plan-day boundary', () async {
        final day = DateTime.utc(2026, 5, 25);
        final updated = await agent.editBlock(
          plan: planWith(
            block(
              start: DateTime.utc(2026, 5, 25, 22),
              end: DateTime.utc(2026, 5, 25, 23),
            ),
            dayDate: day,
          ),
          blockId: 'block-1',
          start: DateTime.utc(2026, 5, 25, 23),
          end: DateTime.utc(2026, 5, 26),
        );

        expect(updated.blocks.single.start, DateTime.utc(2026, 5, 25, 23));
        expect(updated.blocks.single.end, DateTime.utc(2026, 5, 26));
      });

      test('rejects invalid ownership and identity edits', () async {
        final cases =
            <({DraftPlan plan, String? title, DayAgentCategory? category})>[
              (plan: planWith(block()), title: '  ', category: null),
              (
                plan: planWith(block(taskId: 'task-1')),
                title: 'Rename the linked task',
                category: null,
              ),
              (
                plan: planWith(block(taskId: 'task-1')),
                title: null,
                category: const DayAgentCategory(
                  id: 'c2',
                  name: 'Life',
                  colorHex: 'FF8A65',
                ),
              ),
              (
                plan: planWith(block(type: TimeBlockType.buffer)),
                title: 'Rename buffer',
                category: null,
              ),
            ];

        for (final values in cases) {
          await expectLater(
            agent.editBlock(
              plan: values.plan,
              blockId: 'block-1',
              start: DateTime(2026, 5, 25, 9),
              end: DateTime(2026, 5, 25, 10),
              title: values.title,
              category: values.category,
            ),
            throwsStateError,
          );
        }
      });

      test('rejects ranges before and after the plan day', () async {
        final editablePlan = planWith(block());
        final ranges = <({DateTime start, DateTime end})>[
          (
            start: DateTime(2026, 5, 24, 23, 45),
            end: DateTime(2026, 5, 25, 1),
          ),
          (
            start: DateTime(2026, 5, 25, 23, 45),
            end: DateTime(2026, 5, 26, 0, 15),
          ),
        ];

        for (final range in ranges) {
          await expectLater(
            agent.editBlock(
              plan: editablePlan,
              blockId: 'block-1',
              start: range.start,
              end: range.end,
            ),
            throwsStateError,
          );
        }
      });

      test('rejects invalid, calendar-owned, and unknown edits', () async {
        final editablePlan = planWith(block());
        final calendarPlan = planWith(block(type: TimeBlockType.cal));

        expect(
          () => agent.editBlock(
            plan: editablePlan,
            blockId: 'block-1',
            start: DateTime(2026, 5, 25, 10),
            end: DateTime(2026, 5, 25, 10),
          ),
          throwsStateError,
        );
        expect(
          () => agent.editBlock(
            plan: calendarPlan,
            blockId: 'block-1',
            start: DateTime(2026, 5, 25, 10),
            end: DateTime(2026, 5, 25, 11),
          ),
          throwsStateError,
        );
        expect(
          () => agent.editBlock(
            plan: editablePlan,
            blockId: 'missing',
            start: DateTime(2026, 5, 25, 10),
            end: DateTime(2026, 5, 25, 11),
          ),
          throwsStateError,
        );
      });
    });

    test(
      'commitDay flips drafted blocks to committed and the plan state',
      () async {
        final plan = scriptedDraftPlan(DateTime(2026, 5, 25));
        // The freshly-drafted plan is, by construction, drafted.
        expect(plan.state, DayState.drafted);
        expect(
          plan.blocks.any((b) => b.state == TimeBlockState.drafted),
          isTrue,
        );

        final committed = await agent.commitDay(plan);
        expect(committed.state, DayState.committed);
        // No drafted blocks remain — they all transitioned.
        expect(
          committed.blocks.any((b) => b.state == TimeBlockState.drafted),
          isFalse,
        );
        // Real calendar events keep their original state — the
        // prototype's calendar block is already committed.
        expect(
          committed.blocks
              .where((b) => b.type == TimeBlockType.cal)
              .every((b) => b.state == TimeBlockState.committed),
          isTrue,
        );
      },
    );

    test(
      'surfaceShutdownData returns completed + carryover + metrics',
      () async {
        final result = await agent.surfaceShutdownData(
          forDate: DateTime(2026, 5, 25),
        );
        expect(result.completed, isNotEmpty);
        expect(result.carryover, isNotEmpty);
        expect(result.metrics.focusMinutes, greaterThan(0));
        expect(result.metrics.flowSessions, greaterThan(0));
        // Every carryover row is re-placed on the next day by default.
        for (final item in result.carryover) {
          expect(item.suggestedDate, DateTime(2026, 5, 26));
        }
      },
    );

    test('generateTomorrowNote returns a non-empty body', () async {
      final note = await agent.generateTomorrowNote(
        forDate: DateTime(2026, 5, 25),
      );
      expect(note.body, isNotEmpty);
    });

    test(
      'recordReflection + recordCarryoverDecision are side-effect-only',
      () async {
        // These are no-ops in the mock; the test just verifies they
        // complete without throwing — the real agent layer will
        // persist + emit feedback events.
        await agent.recordReflection(
          forDate: DateTime(2026, 5, 25),
          text: 'morning was sharp',
        );
        expect(
          await agent.ensureReflectionEntry(forDate: DateTime(2026, 5, 25)),
          'reflection-2026-5-25',
        );
        await agent.recordCarryoverDecision(
          forDate: DateTime(2026, 5, 25),
          taskId: 't_onboarding_doc',
          action: CarryoverAction.tomorrow,
        );
      },
    );

    test('currentPlanForDate always reports no stored plan', () async {
      expect(await agent.currentPlanForDate(DateTime(2026, 5, 25)), isNull);
    });
  });
}
