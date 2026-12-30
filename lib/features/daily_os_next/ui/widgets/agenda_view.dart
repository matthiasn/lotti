import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agenda_order.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_due_tasks_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_events_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_goals_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_task_totals_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// Intent-first projection of the [DraftPlan]: its items as [DayAgendaRow]s
/// on one [DsRowsCard], in the order of the day.
/// How full the day is lives in the page's briefing strip above, shared with
/// the other tabs.
///
/// The list opens on now: when the day starts with two or more finished
/// items, they fold into one summary row ("5 items done", with the time
/// they spanned) that unfolds on a tap, so the item under way and the next
/// one are in view without scrolling. The fold is this view's state, so a
/// reload of the plan keeps it as the user left it.
///
/// With no plan ([hasPlan] false) the body is a "No plan yet" row.
///
/// The groups come in one order on every day: the plan; the day's events with
/// their status ([DayEventsSection]); what is due and not planned
/// ([DayDueTasksSection]); the active goals as they stand ([DayGoalsSection]);
/// and the time spent per task ([DayTaskTotalsCard]). A task or an event the
/// plan has is in the plan only. The day's focus has no card of its own: its
/// plan or due row wears "Focus".
///
/// Under "What's left" ([dayAgendaLeftOnlyProvider]) what is done is not shown
/// in any group.
class AgendaView extends ConsumerStatefulWidget {
  const new({
    required this.draft,
    this.hasPlan = true,
    this.onRenameItem,
    this.header,
    this.onStartCheckIn,
    this.actualBlocks = const [],
    super.key,
  });

  /// Starts the check-in from a day without a plan: what its "No plan yet"
  /// row does on a tap.
  final VoidCallback? onStartCheckIn;

  final DraftPlan draft;

  /// Scrolls in above the list: the page's summary of the day.
  final Widget? header;

  /// The day's recorded sessions, summed per task under the agenda.
  final List<TimeBlock> actualBlocks;

  /// False when the day has no drafted plan (the [draft] is a
  /// synthetic empty aggregate so the surface can still render).
  final bool hasPlan;

  /// Inline rename for standalone agenda items (handoff v2 item 3).
  final void Function(AgendaItem item, String title)? onRenameItem;

  /// The fewest leading finished items worth folding: one finished item is
  /// shown as it is.
  static const int foldDoneFrom = 2;

  @override
  ConsumerState<AgendaView> createState() => _AgendaViewState();
}

class _AgendaViewState extends ConsumerState<AgendaView> {
  bool _showDone = false;

  DraftPlan get draft => widget.draft;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final onRenameItem = widget.onRenameItem;
    final hasPlan = widget.hasPlan;
    final ordered = agendaItemsByStart(
      draft.copyWith(agendaItems: watchLiveAgendaItems(ref, draft)),
    );
    final doneRun = ordered
        .takeWhile((e) => e.item.state == AgendaItemState.done)
        .toList();
    final folds = doneRun.length >= AgendaView.foldDoneFrom;
    final leftOnly = ref.watch(dayAgendaLeftOnlyProvider);
    final open = ordered
        .where((e) => e.item.state != AgendaItemState.done)
        .toList();
    final showsPlan = (leftOnly ? open : ordered).isNotEmpty;
    Widget row(({AgendaItem item, DateTime? start}) entry) => _LiveAgendaRow(
      key: ValueKey(entry.item.id),
      item: entry.item,
      date: draft.dayDate,
      start: entry.start,
      plannedMinutes: _plannedMinutesFor(entry.item),
      whyReason: _whyReasonFor(entry.item),
      onTap: _taskTapFor(entry.item),
      onRename: onRenameItem == null
          ? null
          : (title) => onRenameItem(entry.item, title),
    );
    final header = widget.header;
    return SingleChildScrollView(
      physics: Theme.of(context).platform == TargetPlatform.macOS
          ? const _NoOverscrollPhysics()
          : null,
      // Extra bottom inset: the host fades the last stretch at the fold, so
      // the final row must be able to scroll fully clear of the band.
      padding: EdgeInsets.only(bottom: tokens.spacing.step10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?header,
          Padding(
            // step5 horizontal: the agenda shares the page's single left
            // rail with the masthead and the briefing. No top inset: every
            // group below brings its own gap, whichever comes first.
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
            // The page sets the reading column (one for every tab).
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showsPlan || draft.agendaItems.isEmpty && !hasPlan)
                  SizedBox(height: tokens.spacing.sectionGap),
                if (showsPlan)
                  DaySectionHeader(
                    label: context.messages.dailyOsNextTimelinePlanned,
                    summary: context.messages.dailyOsNextAgendaLeftOf(
                      open.length,
                      ordered.length,
                    ),
                  ),
                if (showsPlan)
                  DsRowsCard(
                    rows: [
                      if (leftOnly)
                        ...open.map(row)
                      else if (folds) ...[
                        DayDoneFoldRow(
                          key: const ValueKey('daily_os_agenda_done_run'),
                          count: doneRun.length,
                          time: switch (doneRun.first.start) {
                            final first? => formatClock(context, first),
                            null => '—',
                          },
                          expanded: _showDone,
                          onToggle: () =>
                              setState(() => _showDone = !_showDone),
                        ),
                        if (_showDone) ...doneRun.map(row),
                        ...ordered.skip(doneRun.length).map(row),
                      ] else
                        ...ordered.map(row),
                    ],
                  ),
                // "No plan yet" copy only when there genuinely is no plan;
                // a real plan with zero agenda items keeps just the strip.
                if (draft.agendaItems.isEmpty && !hasPlan) ...[
                  // The same header as a planned day, so the empty row sits
                  // in the page's label-then-card rhythm.
                  DaySectionHeader(
                    label: context.messages.dailyOsNextTimelinePlanned,
                  ),
                  _AgendaEmptyState(onTap: widget.onStartCheckIn),
                ],
                // The day's events, and which are still to be completed.
                DayEventsSection(
                  date: draft.dayDate,
                  plannedEventIds: {
                    for (final item in draft.agendaItems) ?item.eventId,
                  },
                ),
                // What else the day had due, from every category.
                DayDueTasksSection(
                  date: draft.dayDate,
                  hasPlannedItems: draft.agendaItems.isNotEmpty,
                  plannedTaskIds: {
                    for (final item in draft.agendaItems) ?item.taskId,
                  },
                ),
                // The active goals as they stand on the day.
                DayGoalsSection(date: draft.dayDate),
                // Where the day's time went, a total per task; the Activity
                // tab keeps the session-by-session list.
                DayTaskTotalsCard(
                  date: draft.dayDate,
                  blocks: widget.actualBlocks,
                ),
                // The planner's written word on the day, when asked: last,
                // the long form of what the page already shows.
                Padding(
                  padding: EdgeInsets.only(top: tokens.spacing.sectionGap),
                  child: DayBriefingCard(draft: draft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The time the plan gives [item] today: its linked blocks' length, not
  /// the task's whole estimate. Null when it has no block.
  int? _plannedMinutesFor(AgendaItem item) {
    final ids = item.linkedBlockIds.toSet();
    final minutes = [
      for (final block in draft.blocks)
        if (ids.contains(block.id) && block.state != TimeBlockState.dropped)
          block.duration.inMinutes,
    ];
    return minutes.isEmpty ? null : minutes.fold<int>(0, (a, b) => a + b);
  }

  String? _whyReasonFor(AgendaItem item) {
    if (item.linkedBlockIds.isEmpty) return null;
    final firstId = item.linkedBlockIds.first;
    for (final block in draft.blocks) {
      if (block.id == firstId &&
          block.type == TimeBlockType.ai &&
          block.reason != null) {
        return block.reason;
      }
    }
    return null;
  }

  VoidCallback? _taskTapFor(AgendaItem item) {
    final taskId = item.taskId;
    if (taskId == null || taskId.isEmpty) return null;
    return () => beamToNamed('/tasks/$taskId');
  }
}

/// An agenda row that follows its linked task or event: the live category and
/// title and an event's status, or a visible fallback once it is gone.
class _LiveAgendaRow extends ConsumerWidget {
  const new({
    required this.item,
    required this.date,
    required this.start,
    required this.plannedMinutes,
    required this.whyReason,
    required this.onTap,
    required this.onRename,
    super.key,
  });

  final AgendaItem item;
  final DateTime date;
  final DateTime? start;
  final int? plannedMinutes;
  final String? whyReason;
  final VoidCallback? onTap;
  final ValueChanged<String>? onRename;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = watchLiveTaskMetadata(
      ref,
      item.linkedId,
      isEvent: item.eventId != null,
    );
    final eventId = item.eventId;
    // With Events off no page opens an event.
    final onTap =
        eventId != null &&
            (ref.watch(configFlagProvider(enableEventsFlag)).value ?? false)
        ? () => beamToNamed('/events/$eventId')
        : this.onTap;
    return DayAgendaRow(
      item: item.copyWith(
        title: live.hidden ? live.title : null,
        category: live.categoryOr(item.category),
      ),
      start: start,
      plannedMinutes: plannedMinutes,
      displayTitle: live.missing
          ? context.messages.conflictDetailEntryNotFoundTitle
          : live.title,
      eventStatus: live.eventStatus,
      whyReason: live.hidden ? null : whyReason,
      onTap: onTap,
      onRename: onRename,
      focus:
          item.taskId != null &&
          watchDayFocusTaskId(ref.watch, date) == item.taskId,
      untouched: ref.watch(
        dayMissedWorkProvider(
          date,
        ).select((missed) => missed.any((m) => m.taskId == item.taskId)),
      ),
    );
  }
}

/// A day without a plan, on the Agenda: one row on the page's grid saying
/// so, which starts the check-in when tapped. The footer carries the filled
/// action; the day's tracked time follows.
class _AgendaEmptyState extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final onTap = this.onTap;
    // A statement of the day's state, with no time to give; the footer
    // alone says "Start check-in", and this row is the same way in.
    final row = DayRowScaffold(
      time: '',
      leading: Icon(
        LottiIcons.twilight,
        size: tokens.typography.size.caption,
        color: tokens.colors.text.lowEmphasis,
      ),
      trailing: onTap == null
          ? null
          : const DayRowTrailing(icon: LottiIcons.chevronRight),
      child: Text(
        context.messages.dailyOsNextAgendaNoPlanTitle,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.text.highEmphasis,
        ),
      ),
    );
    return DsRowsCard(
      rows: [
        if (onTap == null)
          row
        else
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: const Key('daily_os_agenda_start_check_in'),
              onTap: onTap,
              child: row,
            ),
          ),
      ],
    );
  }
}

/// macOS scrolling without the pull past either end: on a wide window the
/// list would be dragged away from the header standing still above it, as if
/// it were pulled to refresh.
class _NoOverscrollPhysics extends BouncingScrollPhysics {
  const new({super.parent})
    : super(decelerationRate: ScrollDecelerationRate.fast);

  @override
  _NoOverscrollPhysics applyTo(ScrollPhysics? ancestor) =>
      _NoOverscrollPhysics(parent: buildParent(ancestor));

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) =>
      const ClampingScrollPhysics().applyBoundaryConditions(position, value);
}
