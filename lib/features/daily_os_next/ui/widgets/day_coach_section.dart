import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_steps_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_goals.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/goals/ui/unified/goal_coach_card.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What today opens on, at the head of the Agenda: the coach's card — the
/// one Goals shows ([CoachCard]) — and under it the goals that ask for
/// something today, as the rows of the goal block catalog.
///
/// Her line is counted, never written by a model: what the goals need
/// ([watchDayBriefingGoals]) and how many tasks are still due. It is on the
/// page every morning without a tap, and "Go through today" under it is the
/// page's one filled button. Nothing is drawn on another day, while the
/// goals are first read, or when there is neither a goal nor a due task.
class DayCoachSection extends ConsumerStatefulWidget {
  const new({required this.date, super.key});

  /// The local day the Agenda shows.
  final DateTime date;

  /// The read-aloud utterance id of [day]'s coach card.
  static String sourceIdFor(DateTime day) =>
      'day-coach:${DateFormat('yyyy-MM-dd').format(day)}';

  @override
  ConsumerState<DayCoachSection> createState() => _DayCoachSectionState();
}

class _DayCoachSectionState extends ConsumerState<DayCoachSection> {
  /// The due tasks last counted, kept while they are read again so her line
  /// does not lose its second sentence on every reload.
  int _due = 0;

  @override
  Widget build(BuildContext context) {
    final day = widget.date;
    final leading = watchDayBriefingGoals(context, ref, day);
    final due = dayOpenDueCountProvider(day);
    _due = ref.watch(due) ?? _due;
    if (leading == null || !leading.resolved) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final messages = context.messages;
    final tasks = _due > 0 ? messages.goalTodaySessionEndTasks(_due) : '';
    final line = [
      leading.line,
      tasks,
    ].where((part) => part.isNotEmpty).join(' ');
    if (line.isEmpty) return const SizedBox.shrink();

    return Padding(
      // Its own gap above, as every group of the Agenda brings.
      padding: EdgeInsets.only(top: tokens.spacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoachCard(
            key: const ValueKey('day_coach_card'),
            sourceId: DayCoachSection.sourceIdFor(day),
            // Dressed as the header's bust is for the day: one companion,
            // however many places show her.
            dressedFor: DayBriefingCompanion.sourceIdFor(day),
            line: line,
            spoken: [
              leading.spoken,
              tasks,
            ].where((part) => part.isNotEmpty).join(' '),
            voice: SummaryReadAloudButton.taskVoice(
              ref,
              context,
              agentId: dailyOsPlannerAgentId,
              taskId: null,
            ),
            // The same session as on Goals; gone once gone through.
            action: GoalTodaySessionButton(
              key: const ValueKey('day_coach_go_through'),
              door: GoalTodayDoor.day,
              entries: leading.entries,
              dueTasks: due,
              primary: true,
            ),
          ),
          if (leading.surface case final surface?) ...[
            SizedBox(height: tokens.spacing.sectionGap),
            DaySectionHeader(label: messages.dailyOsGoalsToday),
            GoalSurfaceView(
              key: const ValueKey('day_coach_goal_blocks'),
              surface: surface,
            ),
          ],
        ],
      ),
    );
  }
}
