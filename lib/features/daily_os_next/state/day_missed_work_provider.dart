import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_missed_blocks.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';

/// An open task whose time on today's plan went by with no time recorded on
/// it: its live title and the last block it had.
typedef DayMissedTask = ({String taskId, String title, TimeBlock block});

/// The [DayMissedTask]s of the local day `date`, in plan order; none on any
/// day but today. What the Agenda marks and the planner chat asks about, as
/// the planner itself is told ([missedTaskIds]).
///
/// Nothing is claimed before the plan, the recorded time and the task have
/// all been read. Reads itself again when the next block ends.
final ProviderFamily<List<DayMissedTask>, DateTime> dayMissedWorkProvider =
    Provider.autoDispose.family<List<DayMissedTask>, DateTime>((ref, date) {
      final now = clock.now();
      if (localDay(date) != localDay(now)) return const [];
      final draft = ref.watch(currentDraftPlanProvider(date)).value;
      if (draft == null) return const [];
      final blocks = [
        for (final block in draft.blocks)
          if (block.state != TimeBlockState.dropped &&
              block.state != TimeBlockState.completed)
            block,
      ];
      final ends = [
        for (final block in blocks)
          if (block.end.isAfter(now)) block.end,
      ]..sort();
      if (ends.isNotEmpty) {
        final timer = Timer(ends.first.difference(now), ref.invalidateSelf);
        ref.onDispose(timer.cancel);
      }
      final recorded = ref.watch(dailyOsActualTimeBlocksProvider(date)).value;
      if (recorded == null || !canResolveLiveTaskMetadata()) return const [];
      final missed = missedTaskIds(
        [for (final block in blocks) (taskId: block.taskId, end: block.end)],
        recordedTaskIds: {for (final block in recorded) ?block.taskId},
        now: now,
      );
      return [
        for (final id in missed)
          if (ref.watch(liveTaskMetadataProvider(id)).value case final live?
              when !live.missing && !live.closed)
            (
              taskId: id,
              title:
                  live.title ??
                  blocks.lastWhere((block) => block.taskId == id).title,
              block: blocks.lastWhere((block) => block.taskId == id),
            ),
      ];
    });
